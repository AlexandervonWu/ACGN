"""Recount paired and arm outcomes, including native action checks, from the sealed current cohort."""
import csv
import gzip
import hashlib
import io
import json
import zipfile
from collections import Counter, defaultdict
from audit_common import VERSION, verify_keys, artifacts, read, require, rows, sha

ARMS=('raw-egraph','raw-egraph-debruijn','java-egglog','java-egglog-debruijn',
      'slotted-egraph','canonical','typed-slotted-port-egraph')
SLOTS=('slotted-egraph','slotted-egraph-typed')
FAST,CERT=ARMS[-2:]
STATUSES={'over':'OVERCONSTRAINED','under':'UNDERCONSTRAINED','both':'BOTH','correct':'CORRECT'}

def inputs(repo,m):
    for folder,ext,field in (('classified-data','.als','dataset'),('src','.java','source')):
        root=repo/folder
        files=sorted(p for p in root.rglob('*'+ext) if p.is_file())
        digest=hashlib.sha256()
        size=0
        for path in files:
            data=path.read_bytes()
            size+=len(data)
            digest.update(path.relative_to(root).as_posix().encode()+b'\0'+data+b'\xff')
        require((digest.hexdigest(),size,len(files))==tuple(m[field][k] for k in ('sha256','byteCount','fileCount')),
                'Different source inventory '+folder)
        if field=='dataset':
            corpus={p.relative_to(root).as_posix() for p in files}
    return corpus

def paired(repo,e,h,corpus):
    sources={}
    matrix=Counter()
    zeros=set()
    hits=set()
    rules=Counter()
    sums=Counter()
    applied=Counter()
    joint=Counter()
    witnesses=Counter()
    sizes=defaultdict(Counter)
    averages=dict(averagePredicateBodyLevenshteinDistance='levenshtein',averageRawAstTreeDistance='rawAstDistance',
                  averageDistance='distance',averageCanonicalRepresentativeTreeDistance='representativeTed',
                  averageRawAstSize='rawSize',averageCanonicalFormSize='repairSize',
                  averageCanonicalRepresentativeTreeSize='representativeSize')
    for r,n in zip(rows(e/'paired-comparisons.jsonl.gz'),rows(e/'paired-native-replays.csv.gz'),strict=True):
        p=r['path']
        group,folder,_=p.split('/')
        status=STATUSES[folder]
        d=r['distance']
        require(p not in sources and p in corpus and status==r['status'] and type(d) is int and d>=0,
                'Unclassified or duplicate source '+p)
        sources[p]=(status,r['left'],r['right'],d)
        require((n['path'],n['leftPredicate'],n['rightPredicate'])==(p,r['left'],r['right'])
                and int(n['fastDistance'])==int(n['certifiedDistance'])==d and n['nativeOperationStatus']=='MATCHED'
                and n['nativeOperationReason']=='CHECKED_NATIVE_ACTIONS_EQUAL','Native check mismatch '+p)
        left,right,original=r['leftRootRules'],r['rightRootRules'],r['originalRootWitness']
        require(type(original) is bool and isinstance(left,list) and isinstance(right,list)
                and all(isinstance(rule,str) and rule for rule in left+right),'Invalid rule transcript '+p)
        together=r['jointRootRules']
        require(isinstance(together,list) and all(isinstance(rule,str) and rule for rule in together)
                and (not together or d==0),'Incorrect structural rule witness '+p)
        verify_keys(r,'Structural',d==0)
        joint.update(together)
        applied.update(left+right)
        witnesses.update(jointWithRules=bool(together),leftWithRules=bool(left),rightWithRules=bool(right),eitherWithRules=bool(left or right),
                         originalRootWitnesses=original)
        decision,=r['decisions']
        hit=decision['basis']=='FIXED_COMMAND_RULE'
        require(decision['comparisonVersion']==VERSION and hit==bool(decision['rules'])
                and decision['native']==('UNSAT' if hit else 'NOT_RUN')
                and decision['equivalent'] is (hit or d==0) and decision['comparisonDistance']==(0 if hit else d)
                and decision['basis'] in ('STRUCTURAL_DISTANCE','FIXED_COMMAND_RULE')
                and type(decision['comparisonDistance']) is int and (status=='CORRECT' or d>0),'Invalid command outcome '+p)
        verify_keys(decision,'Canonical',hit or d==0)
        if hit:
            hits.add(p)
            rules.update(decision['rules'])
        if d==0: zeros.add(p)
        matrix[status]+=1
        for name,key in averages.items():
            require(type(r[key]) is int and r[key]>=0,'Missing paired metric '+key)
            sums[name]+=r[key]
        sizes[group,status].update(modelCount=1,totalCanonicalFormSize=r['studentRepairSize'],totalRawAstSize=r['studentRawSize'])
        require(all(type(r[k]) in (int,float) for k in ('candidateReward','groundTruthReward','rewardGap')),
                'Invalid reward '+p)
    skipped=(e/'ast-identical-paths.txt').read_text().splitlines()
    require(len(skipped)==len(set(skipped))==h['astIdentical']==4482 and len(corpus)==66080
            and set(skipped)==corpus-sources.keys(),'Incomplete source inventory')
    # Derive the exception set from the archived development cohort independently.
    ledger=repo/'docs/predicate-rules/reclassified.csv'
    require(sha(ledger)=='707cc94f2053f401226a4c72deb4b82777dff16828c6819555e09058c86fe43e',
            'Correction ledger digest')
    moved=[r['new_path'] for r in rows(ledger)]
    prior={r['path'] for r in rows(ledger.with_name('development.csv.gz')) if r['counterexample_scope']}
    scoped={r['new_path'] for r in rows(ledger) if r['old_path'] not in prior}
    correct={p for p,v in sources.items() if v[0]=='CORRECT'}
    require(len(prior)==131 and len(scoped)==303 and hits-correct==scoped and (hits|zeros)-scoped==correct,
            'Incorrect command matches outside corrected labels or incomplete correct coverage')
    require(len(moved)==len(set(moved))==434 and all(sources[p][0]!='CORRECT' for p in moved),
            'Incorrect reassignment of reviewed models')
    count=len(sources)
    require(count==h['measured']==61598 and matrix==h['statuses'] and matrix['CORRECT']==h['correct']==18778
            and count-matrix['CORRECT']==h['incorrect']==42820 and len(zeros)==h['structuralZeros'],
            'Incorrect student totals')
    require(h['predicateRules']==dict(witnesses,ruleOccurrences=dict(applied),jointRuleOccurrences=dict(joint)),'Root rule totals')
    cmd=h['command']
    require(cmd['eligibleWithCommand']==cmd['commandsEvaluated']==count and cmd.get('matchedPaths',0)==len(hits)
            and cmd.get('matchedCommands',0)==len(hits) and cmd['additionalCorrectPairs']==len((hits & correct)-zeros)
            and rules==cmd['ruleCommandHits'],'Command totals')
    summary=h['pairedSummary']
    native=summary['nativeOperationReplay']
    require(native['attempted']==native['matched']==count and not any(native[k] for k in
            ('unchecked','invalidReplay','errors','mismatches')) and summary['successes']==count
            and not summary['discrepancyFindings']['events'] and not summary['failures'],'Paired failures')
    for name,total in sums.items():
        require(abs(summary[name]-total/count)<=1e-6,'Wrong paired mean '+name)
    groups=summary['representationByProblemClassAndStatus']
    require(len(groups)==len(sizes) and {(g['problemClass'],g['statusFolder']) for g in groups}==sizes.keys(),
            'Representation groups')
    for g in groups:
        require(all(g[k]==v for k,v in sizes[g['problemClass'],g['statusFolder']].items()),'Representation sizes')
    return sources,matrix

def compare(archive,manifest,folder,engines,comparison,roster,columns=None,families=None,peaks=None):
    stats={r['engine']:r for r in comparison['runs']}
    require(len(stats)==len(comparison['runs']) and set(stats)==set(engines),'Wrong engines '+folder)
    totals={}
    positives=defaultdict(set)
    fast={}
    for arm in engines:
        name=f'{folder}/{arm}/pairs.csv'
        data=archive.read(name)
        digest=hashlib.sha256(data).hexdigest()
        require(digest==manifest[name]['sha256'] and len(data)==manifest[name]['sizeBytes'],'Changed '+name)
        seen=set()
        zeros=Counter()
        pop=Counter()
        distance=0
        peak=-1
        for r in csv.DictReader(io.TextIOWrapper(io.BytesIO(data),newline='')):
            p=r['relativePath']
            key=(r['status'],r['leftPredicate'],r['rightPredicate'])
            group=p.split('/')[0]
            d=int(r['distance'])
            require(p not in seen and group==r['problemClass'] and not r['error'] and r['success']=='true' and d>=0
                    and r['equivalent']==str(d==0).lower() and (d>0 or key[0]=='CORRECT'),'Invalid arm row '+p)
            if families is not None:
                require(group in families and key[0]=='CORRECT','Unexpected generated group')
                if arm==engines[0]: roster[p]=key
                pop[group]+=1
            require(roster[p][:3]==key,'Substituted selector '+p)
            if columns is not None:
                require(d==int(columns[p][arm]),'Invalid arm score '+p)
                if arm in (FAST,CERT):require(d==roster[p][3],'Paired disagreement '+p)
            if arm==FAST: fast[p]=d
            if arm==CERT: require(d==fast[p],'Arm distance discrepancy '+p)
            seen.add(p)
            distance+=d
            if d==0:
                zeros[group]+=1
                positives[p].add(arm)
            if int(r['totalNanos'])>peak:
                peak=int(r['totalNanos'])
                slowest=p
        count=len(seen)
        stat=stats[arm]
        require(seen==roster.keys() and count==stat['eligiblePairs']==stat['successes']
                and sum(zeros.values())==stat['equivalentPairs']==stat['correctEquivalentPairs']
                and stat['incorrectEquivalentPairs']==stat['failures']==0 and distance==stat['totalDistance'],
                'Incomplete run '+name)
        if peaks is not None:
            require(peaks[arm]==dict(path=slowest,totalNanos=peak,pairsSha256=digest),'Incorrect maximum '+arm)
        if families is not None:
            require(count==5500 and len(pop)==11,'Capability count')
            for group,f in families.items():
                result=f['arms'][arm]
                require(pop[group]==result['evaluated']==500 and not result['errors'] and zeros[group]==result['zero']
                        and (arm not in (FAST,CERT) or zeros[group]==500),'Capability result '+group)
        totals[arm]=dict(pairs=count,correctZeros=sum(zeros.values()),distanceSum=distance)
    return totals,positives

def run(repo,e):
    m=read(e/'run-manifest.json.gz')
    h=read(e/'five-stage-headlines.json')
    roster,matrix=paired(repo,e,h,inputs(repo,m))
    columns={}
    for r in rows(e/'ablation-distances.csv.gz'):
        p=r['path']
        require(p not in columns and roster[p][:3]==(r['status'],r['left'],r['right']),'Invalid ablation path '+p)
        columns[p]=r
    require(columns.keys()==roster.keys(),'Incomplete ablation table')
    cap=read(e/'capability.json')
    families={f['family']:f for f in cap['families']}
    require(len(families)==len(cap['families'])==11 and cap['pairCount']==h['capabilityPairs']==5500,'Capability design')
    inventory=artifacts(m)
    peaks=read(e/'natural-arm-maxima.json')
    comparison=read(e/'natural-seven-arm.json')
    with zipfile.ZipFile(e/'arms/inputs.zip') as archive:
        require(len(archive.namelist())==16,'Unexpected arm inventory')
        seven,claims=compare(archive,inventory,'egraph_ablation',ARMS,comparison,roster,columns,peaks=peaks)
        slots,slotzeros=compare(archive,inventory,'slot-typing-natural',SLOTS,read(e/'natural-slot-typing.json'),roster)
        generated={}
        capability,_=compare(archive,inventory,'capability_benchmark/arms',ARMS,
                             read(e/'capability-seven-arm.json'),generated,families=families)
    for r in comparison['runs']:
        arm=r['engine']
        require(h['armStats'][arm]==dict(r,maxFileWallSeconds=peaks[arm]['totalNanos']/1e9)
                and seven[arm]['correctZeros']==h['armZeroCounts'][arm],'Arm totals '+arm)
    live={p for p,v in claims.items() if 'slotted-egraph' in v}
    structural={p for p,v in claims.items() if FAST in v}
    require(live=={p for p,v in slotzeros.items() if 'slotted-egraph' in v}
            and len(live-structural)==h['missingStructuralZerosVersusSlotted']==0
            and len(structural-live)==h['additionalStructuralZerosVersusSlotted'],'Slotted coverage')
    sound=read(e/'bounded-natural-checks.json.gz')
    require(sound['claimSourceGitSha']==m['git']['commit'] and len(sound['checks'])==len(claims)==h['naturalSemanticClaims']
            and len(sound['targetedProbes'])==h['rejectedProbes']==4 and all(p['alloyCounterexample']
            and not any(p['mergedByEngine'].values()) and not p.get('error') for p in sound['targetedProbes']),
            'Invalid natural controls')
    for c in sound['checks']:
        p=c['relativePath']
        require(set(c['engines'])==claims.pop(p) and c['outcome']=='NO_COUNTEREXAMPLE' and not c.get('error')
                and (c['status'],c['leftPredicate'],c['rightPredicate'])==roster[p][:3],'Unchecked claim '+p)
    bounded=read(e/'bounded-capability-checks.json')['checks']
    require(len(bounded)==len({c['relativePath'] for c in bounded})==h['capabilityBoundedChecks']>0
            and all(c['relativePath'] in generated and not c['error'] and (not c['solverReportedCounterexample']
                    or c['inconclusive']) for c in bounded),'Incorrect bounded capability controls')
    controls=read(e/'historical-native-controls.json')
    ledger=e/'historical-native-controls.jsonl'
    outcomes=Counter(c['native'] for c in rows(ledger))
    require(controls['jarSha256']==m['experimentJar']['sha256'] and controls['controlsSha256']==sha(ledger)
            and outcomes==controls['matched']==h['nativeCommandOutcomes']=={'SAT':105,'UNSAT':1234}
            and controls['total']==sum(outcomes.values()),'Invalid independent command controls')
    return dict(status='VERIFIED',sourceRunId=m['runId'],commit=m['git']['commit'],jarSha256=m['experimentJar']['sha256'],
                pairedNativeMatched=len(roster),pairedByStatus=dict(matrix),ablation=seven,naturalSlottedTyping=slots,
                capability=capability,capabilityInconclusive=sum(c['inconclusive'] for c in bounded),
                semanticControlOutcomes=dict(outcomes))
