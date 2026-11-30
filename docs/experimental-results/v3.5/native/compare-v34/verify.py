"""Recount the complete compact archives and replay every published cross-version temporal explanation."""
import argparse
from array import array
from collections import Counter
import csv
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import sys
import zipfile

ROWS = 1_894_168
SUBMISSIONS = 42_386
V34_NATIVE = '0ad52d05cea4b67861f93c8b977f01faf07225691219f5bbcee06a3f89417f8f'
V34_COHORT = '074fbe5573ccf33de100f85cc14a7d0f33c297271b933401ee061d066da99ff5'
V34_SCORES = 'd2e711efc659f546ba48cf6343989a59adc2dd33ad739d8bc3177428b36dd229'
V34_TRANSPORT = '3f5d1d887b588c9633bab5d3e74d1a139e6f757727f9ec745b9dc02b59422de1'
V34_TABLE = 'cdc7c01f352b9ee15ac29d1d43eefc92f287f12d5ff7ef7d1f35cfcbe3b087bb'
PROJECTION = 'c31a4a416658dbb1273e1f37ce66fb228f7700872bb148fb13a8a56bb77fc9e6'
CANONICAL_JSON = '7e1b99c660cdd98ffa5b294eb7338f81685419949246d930dfe69588766cbc6d'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(path):
    with path.open('rb') as stream:
        digest = hashlib.sha256()
        for block in iter(lambda: stream.read(1024*1024), b''):
            digest.update(block)
        return digest.hexdigest()


def obj(path):
    return json.loads(path.read_bytes())


def json_lines(path):
    with gzip.open(path,'rt') as stream:
        yield from map(json.loads,stream)


def projection(native):
    helper = native/'reproduce/analysis/occurrences.py'
    runtime = native/'reproduce/checks'
    require(sha(helper)==PROJECTION and sha(runtime/'native_commitment.py')==CANONICAL_JSON,
            'Ordered program or source-occurrence verifier changed')
    sys.path.insert(0,str(runtime.resolve()))
    spec = importlib.util.spec_from_file_location('verified_occurrences',helper)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    require(Path(sys.modules['native_commitment'].__file__).resolve()==(runtime/'native_commitment.py').resolve(),
            'Unexpected compact JSON implementation')
    return module


def archive_groups(folder, report):
    seen = set()
    count = 0
    for i,chunk in enumerate(report['chunks']):
        name = f'native-ranking-{i:03d}.jsonl.gz'
        path = folder/name
        require(chunk['path']==name and path.stat().st_size==chunk['bytes'] and sha(path)==chunk['sha256'],
                'Changed native compact chunk '+str(path))
        n = ns = 0
        for source,edges in json_lines(path):
            require(source not in seen and edges,'Duplicate or empty native comparison group')
            seen.add(source)
            for edge in edges:
                require(isinstance(edge,list) and type(edge[0]) is int and edge[1] in ('F','T','!') and
                        len(edge)==(3 if edge[1]=='!' else 4) and re.fullmatch('[0-9a-f]{64}',edge[-1]) and
                        (edge[1]=='!' or type(edge[2]) is int and edge[2]>=0),'Ill-formed native commitment')
            yield source,edges
            n += len(edges)
            ns += 1
        require((n,ns)==(chunk['rows'],chunk['submissions']),'Native compact chunk extent differs')
        count += n
    require(count==report['rows']==ROWS and len(seen)==report['submissions']==SUBMISSIONS and report['complete'] is True,
            'Incomplete native archive')


def historical(v34, native):
    old_dir = v34/'independent/native'
    old_tm = v34/'temporal-analysis/verified-temporal'
    score_path = v34/'ranking-scores.jsonl.gz'
    table = native/'reproduce/analysis/historical-program-rows.csv'
    require(sha(old_dir/'summary.json')==V34_NATIVE and sha(old_dir/'cohort-manifest.json')==V34_COHORT and
            sha(score_path)==V34_SCORES and sha(old_tm/'summary.json')==V34_TRANSPORT and sha(table)==V34_TABLE,
            'Wrong historical archive, scores, or temporal sources')
    transport = obj(old_tm/'summary.json')
    offsets = old_tm/'offsets.json'
    captures = old_tm/'fresh-cold-receipts.zip'
    require(sha(offsets)==transport['offsetRecordsSha256'] and sha(captures)==transport['freshColdReceiptsSha256'] and
            transport['freshSummarySha256']==V34_NATIVE,'Unbound historical temporal authorities')
    with table.open() as stream:
        lookup = list(csv.DictReader(stream))
    selected = {}
    for rec in obj(offsets):
        row = lookup[rec['index']]
        key = row['submission'], int(row['referenceId'])
        require(key not in selected,'Repeated historical occurrence proof')
        selected[key] = (rec,row)
    require(len(selected)==transport['knownTemporalCandidates']==196,'Missing historical owner certificates')
    scores = {}
    for path,ids,fast,certified in json_lines(score_path):
        require(path not in scores and ids==sorted(set(ids)) and len(ids)==len(fast)==len(certified) and fast==certified,
                'Invalid historical score leaf')
        scores[path] = array('I',ids),array('I',fast)
    require(len(scores)==SUBMISSIONS,'Historical score population differs')
    return old_dir, captures, selected, scores


def catalogs(native,cohort):
    for name,expected in [('reference-catalog.tsv','d2ffb181e2921e8536db9d2836f22f50a2faf9a22edebf83552ce68bb44bf5b1'),
                          ('source-catalog.tsv','3118c85c60a06c1236d438df2f3d1afb9293deecd22cd4c70798ebc57232f84c')]:
        require(sha(native/name)==cohort['supportingFiles'][name]==expected,'Endpoint selector catalog changed')
    with (native/'source-catalog.tsv').open() as f:
        sources={row['source']:row for row in csv.DictReader(f,delimiter='\t') if row['status']!='CORRECT'}
    with (native/'reference-catalog.tsv').open() as f:
        refs={int(row['referenceId']):row for row in csv.DictReader(f,delimiter='\t')}
    require(len(refs)==4496 and len(sources)==SUBMISSIONS,'Unexpected endpoint inventory')
    return sources,refs


def coordinates(cohort,prior):
    require(cohort['dataset']==prior['dataset'] and cohort['rows']==prior['rows']==ROWS,'Different input corpus')
    for shard,old in zip(cohort['shards'],prior['shards'],strict=True):
        require(all(shard[k]==old[k] for k in ('id','pool','rows','submissions')),'Changed historical extent')
        for ordinal in range(shard['rows']):
            yield shard['id'],ordinal,shard['pool']


def explain(helper,old_zip,new_zip,seen_new,proof,source,ref,shard,i,before,after,prior_score,fresh_fast,fresh_certified):
    kind = 'newNonconforming' if after[1]=='!' else 'changedNativeModeOrOutcome'
    if after[1]=='T':
        name=f'{shard}/{i}.json.gz'
        require(name not in seen_new,'Reused current temporal capture')
        seen_new.add(name)
        compressed = new_zip.read(name)
        current_raw = gzip.decompress(compressed)
        require(fresh_fast==fresh_certified,'Inconsistent measured scores on a declared temporal match')
        current = helper.project(current_raw,fresh_fast,after[2])
        require(helper.digest(current['program'])==after[3],'Current temporal program does not reproduce the published digest')
        if before[1]=='T':
            kind='differentTemporalCommitment'
            if proof is not None and before[2]==after[2]:
                rec,row=proof
                require((row['submission'],row['sourcePredicate'],row['sourceSha256'],row['reference'],row['referencePredicate'],row['referenceSha256'])==
                        (source['source'],source['studentPredicate'],source['sourceSha256'],ref['source'],ref['predicate'],ref['sourceSha256']) and
                        before[3]==rec['archivedProgramSha256'],'Wrong historical source, predicate or temporal commitment')
                old_raw=old_zip.read(f"{rec['index']:03d}.json")
                require(hashlib.sha256(old_raw).hexdigest()==rec['sourceCaptureSha256'],'Wrong v3.4 temporal evidence')
                old=helper.project(old_raw,prior_score,before[2])
                previous=helper.archived_label_reconstruction(old['program'],rec['offset'])
                require(helper.digest(previous)==before[3],'Historical cold capture fails to reconstruct v3.4 commitment')
                try:
                    delta=helper.offset_between(old,current)
                except (ValueError,KeyError,TypeError):
                    return 'differentTemporalProgram',{}
                to_old=rec['offset']-delta
                require(helper.digest(helper.archived_label_reconstruction(current['program'],to_old))==before[3] and
                        helper.digest(helper.archived_label_reconstruction(previous,-to_old))==after[3],
                        'Proposed occurrence correspondence fails bidirectional raw commitment reconstruction')
                return 'verifiedOccurrenceTranslation',dict(fromNewToV34=to_old,currentReceiptSha256=hashlib.sha256(compressed).hexdigest())
    elif before[1]==after[1]=='F':
        kind='differentFlatProgram'
    return kind,{}


def verify(native,v34):
    helper=projection(native)
    old_dir,old_capture,selected,old_scores=historical(v34,native)
    old_cohort=obj(old_dir/'cohort-manifest.json')
    old_summary=obj(old_dir/'summary.json')
    new_summary=obj(native/'summary.json')
    reg=obj(native/'registration.json')
    cohort=obj(native/'cohort-manifest.json')
    compare=native/'compare-v34'
    claim=obj(compare/'summary.json')
    fresh_table=native/'fresh-ranking-scores.jsonl.gz'
    require(sha(native/'cohort-manifest.json')==reg['cohort']==new_summary['inputManifestSha256'] and
            sha(fresh_table)==reg['freshScoresSha256']==cohort['publishedScoreSha256'] and
            sha(native/'runner-identity.json')==reg['producerIdentitySha256']==new_summary['producerIdentitySha256'] and
            new_summary['measuredJarSha256']==reg['jar']==claim['currentJarSha256'] and
            new_summary['measuredCommit']==reg['commit'] and new_summary['candidateRunId']==reg['uuid'] and
            cohort['historicalCohortSha256']==V34_COHORT,'Native registration or cohort differs')
    require(claim['priorSummarySha256']==V34_NATIVE and sha(native/'summary.json')==claim['freshSummarySha256'] and
            sha(compare/'differences.jsonl')==claim['differencesSha256'],'Published comparison is not bound to the supplied archives')
    sources,refs=catalogs(native,cohort)
    groups=zip(archive_groups(old_dir,old_summary),archive_groups(native,new_summary),json_lines(fresh_table),strict=True)
    positions=iter(coordinates(cohort,old_cohort))
    by_shard={s['id']:(s,old) for s,old in zip(cohort['shards'],old_cohort['shards'],strict=True)}
    combined_new=hashlib.sha256();combined_old=hashlib.sha256()
    counts=Counter();within=Counter();numerical=Counter()
    captures=compare/'changed-temporal-witnesses.zip'
    seen_new=set();seen_sources=set();examples=[]
    with zipfile.ZipFile(old_capture) as old_zip,zipfile.ZipFile(captures) as new_zip,(compare/'differences.jsonl').open() as changes:
        for (p,old_edges),(q,new_edges),(path,ids,fast,certified) in groups:
            require(p==q==path and p in sources and p not in seen_sources and len(ids)==len(fast)==len(certified),
                    'Wrong source or score group')
            seen_sources.add(p)
            prior_ids,prior_scores=old_scores.pop(p)
            require(ids==list(prior_ids),'Fresh reference pool differs from the published v3.4 pool')
            source=sources[p]
            for a,b,refid,oldcost,f,c in zip(old_edges,new_edges,ids,prior_scores,fast,certified,strict=True):
                require(a[0]==b[0]==refid and a[1] in ('F','T') and type(f) is int and type(c) is int and f>=0 and c>=0,
                        'Wrong directed reference, score, or historical verdict')
                shard,i,pool=next(positions)
                new_shard,old_shard=by_shard[shard]
                ref=refs[refid]
                require(pool==[ref['questionSet'],ref['invariantId']] and p.split('/',1)[0]==pool[0], 'Reference escapes the source pool')
                prefix='\t'.join(['paid',p,source['studentPredicate'],source['sourceSha256'],ref['source'],ref['predicate'],ref['sourceSha256']])+'\t'
                prior_line=(prefix+str(oldcost)+'\n').encode()
                new_line=(prefix+str(f)+('\t'+str(c) if f!=c else '')+'\n').encode()
                if i==0: job_new=hashlib.sha256();job_old=hashlib.sha256()
                job_new.update(new_line);job_old.update(prior_line);combined_new.update(new_line);combined_old.update(prior_line)
                if i+1==new_shard['rows']:
                    require(job_new.hexdigest()==new_shard['sha256'] and job_old.hexdigest()==old_shard['sha256'], 'Source/score inputs differ at '+shard)
                within[b[1]]+=1
                numerical['historicalFastChanges']+=f!=oldcost
                numerical['historicalCertifiedChanges']+=c!=oldcost
                numerical['freshDisagreements']+=f!=c
                if a==b:
                    counts['literalSame']+=1
                    continue
                kind,extra=explain(helper,old_zip,new_zip,seen_new,selected.get((p,refid)),source,ref,shard,i,a,b,oldcost,f,c)
                counts[kind]+=1
                line=changes.readline()
                require(bool(line),'Missing difference at '+p)
                reported=json.loads(line)
                facts=dict(submission=p,referenceId=refid,shard=shard,ordinal=i,prior=a,current=b,kind=kind,**extra)
                require(all(reported.get(k)==value for k,value in facts.items()),'Incorrect published classification or temporal explanation at '+p)
                if kind=='differentTemporalProgram':require(isinstance(reported.get('reason'),str) and reported['reason'],'Missing temporal difference diagnostic')
                if kind!='verifiedOccurrenceTranslation' and len(examples)<3:
                    examples.append(dict(submission=p,studentPredicate=source['studentPredicate'],reference=ref['source'],referencePredicate=ref['predicate'],oldScore=oldcost,newFastScore=f,newCertifiedScore=c,prior=a,current=b,classification=kind))
        require(not changes.readline() and set(new_zip.namelist())==seen_new and len(new_zip.namelist())==len(seen_new),'Unexpected difference or temporal witness')
    require(next(positions,None) is None and not old_scores and len(seen_sources)==claim['submissions']==SUBMISSIONS and
            sum(counts.values())==claim['rows']==claim['identicalSelectors']==ROWS and dict(counts)==claim['counts'],
            'Portable comparison differs from reported coverage or classification counts')
    require(combined_new.hexdigest()==cohort['combinedInputsSha256']==reg['combined'] and combined_old.hexdigest()==old_cohort['combinedInputsSha256'],
            'Complete comparison selectors or scalar scores differ')
    source_bind=obj(native/'score-binding.json')
    require((numerical['historicalFastChanges'],numerical['historicalCertifiedChanges'],numerical['freshDisagreements'])==
            (source_bind['historicalFastScoreChanges'],source_bind['historicalCertifiedScoreChanges'],source_bind['bothArmNumericDisagreements']),
            'Fresh/historical scalar comparison differs from score binding')
    require(within['F']+within['T']==new_summary['checkedOrderedNativeWitnesses'] and within['!']==new_summary['nonconforming'],
            'Independent within-run outcomes differ from their release summary')
    return dict(status='VERIFIED',rows=ROWS,submissions=SUBMISSIONS,currentCommit=new_summary['measuredCommit'],currentJarSha256=reg['jar'],
                currentNativeRunId=reg['uuid'],priorSummarySha256=V34_NATIVE,currentSummarySha256=sha(native/'summary.json'),
                comparisonSummarySha256=sha(compare/'summary.json'),differencesSha256=sha(compare/'differences.jsonl'),
                v34ColdCaptureSha256=sha(old_capture),v35ChangedTemporalWitnessZipSha256=sha(captures),
                reconstructedHistoricalInputSha256=combined_old.hexdigest(),reconstructedFreshInputSha256=combined_new.hexdigest(),
                counts=dict(counts),bidirectionalOccurrenceReconstructions=counts['verifiedOccurrenceTranslation'],withinRunCompactOutcomes=dict(within),
                scalarComparison=dict(numerical),otherDifferenceExamples=examples,portableCheckerSha256=sha(Path(__file__)))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--native',type=Path,default=Path(__file__).resolve().parents[1],help='v3.5 native release directory')
    parser.add_argument('--v34',type=Path,required=True,help='Public docs/experimental-results/v3.4 directory at 9551f35d')
    parser.add_argument('--report',type=Path,help='Write the verified receipt to a new file')
    args=parser.parse_args();result=verify(args.native.resolve(),args.v34.resolve())
    output=json.dumps(result,sort_keys=True,indent=2)+'\n'
    if args.report:
        with args.report.open('x') as stream:stream.write(output)
    print(output,end='')

if __name__=='__main__':main()
