"""Rebuild reference assignments, direct comparisons, components and ranking coverage."""
from collections import Counter, defaultdict
from itertools import combinations
import gzip
import hashlib
import json
import statistics
import re
from audit_common import VERSION, verify_keys, artifacts, producer, read, require, rows, sha

def components(size,edges):
    parent=list(range(size))
    def root(i):
        while i!=parent[i]:
            parent[i]=parent[parent[i]]
            i=parent[i]
        return i
    for a,b in edges: parent[root(a)]=root(b)
    return root

def references(repo,e,sources):
    population=Counter((g,s=='CORRECT') for g,_,s in sources.values())
    pools=defaultdict(list)
    aliases={}
    operators=set()
    catalog=[]
    for ref in rows(e/'inputs/references.jsonl.gz'):
        p=ref['source']
        g,right,status=sources[p]
        k=len(pools[g])
        op=g[1] if k else right
        kind='correct-student' if k else 'oracle'
        alias=g[1]+('_correct_'+str(k-1) if k else '_oracle')
        i=len(catalog)
        require((p,op) not in operators and (status=='CORRECT' or (k==0 and not population[g,True]))
                and ref==dict(source=p,id=i,group=list(g),name=alias,kind=kind,operator=op,
                              sha=sha(repo/'classified-data'/p)),'Invalid source or alias '+str(ref))
        aliases[g,p,alias]=i
        operators.add((p,op))
        pools[g].append(i)
        catalog.append(ref)
    require(len(pools)==181 and pools.keys()=={g for g,_,_ in sources.values()},'Missing question pool')
    return pools,aliases,catalog

def verify_forms(e,pools,aliases,keys):
    """Check that the two emitted partitions use the smallest available prepared representative."""
    forms=set()
    original={}
    membership={kind:{} for kind in keys}
    for form in rows(e/'correct-pool-forms.jsonl.gz'):
        g=form['questionSet'],form['invariantId']
        d=form['digest']
        require(g in pools and (g,d) not in forms and type(form['size']) is int and form['size']>=0
                and hashlib.sha256(form['stableForm'].encode('utf-8')).hexdigest()==d,
                'Unknown, duplicate or incorrectly hashed representative '+str(g))
        forms.add((g,d))
        for kind,members in (('Structural',form['structuralMembers']),('Canonical',form['canonicalMembers'])):
            if not members:
                require(kind=='Canonical','Unused structural representative')
                continue
            choices={}
            for member in members:
                i=aliases[g,member['source'],member['name']]
                candidate=member['size'],member['digest']
                require(type(candidate[0]) is int and candidate[0]>=0 and re.fullmatch('[0-9a-f]{64}',candidate[1])
                        and i not in membership[kind] and original.setdefault(i,candidate)==candidate,
                        'Inconsistent original reference '+str(i))
                choices[member['name']]=candidate
                membership[kind][i]=d
            require(choices[form['representative']]==min(choices.values())==(form['size'],d),
                    'Nonminimal or absent representative '+str(g))
    expected=set(aliases.values())
    for kind,assign in membership.items():
        require(assign.keys()==expected and all(assign[i]==d for i,d in keys[kind].items()),
                'Saved representatives differ from '+kind+' keys')
    return membership

def compare_pools(e,h,pools,aliases,catalog,manifest):
    expected={k for ids in pools.values() for k in combinations(ids,2)}
    seen=set()
    structural=set()
    fixed=set()
    unconditional=set()
    structural_rules=Counter()
    keys={'Structural':{},'Canonical':{}}
    matched=Counter()
    rules=Counter()
    digest=hashlib.sha256()
    with gzip.open(e/'correct-pool-pairs.jsonl.gz','rb') as f:
        for line in f:
            digest.update(line)
            r=json.loads(line)
            g=r['questionSet'],r['invariantId']
            pair=tuple(sorted(aliases[g,r[k+'Source'],r[k]] for k in ('left','right')))
            hit=r['scopeStatus']=='FIXED_COMMAND_RULE'
            require(pair in expected and pair not in seen and r['scopeStatus'] in ('FIXED_COMMAND_RULE','NO_RULE_MATCH')
                    and r['comparisonVersion']==VERSION and type(r['structuralZero']) is bool
                    and r['equivalent'] is (r['structuralZero'] or hit) and hit==bool(r['rules'])
                    and r['native']==('UNSAT' if hit else 'NOT_RUN'),'Invalid pair '+str(pair))
            seen.add(pair)
            ruleset=r['structuralRules']
            require(isinstance(ruleset,list) and all(isinstance(rule,str) and rule for rule in ruleset),
                    'Malformed structural rules '+str(pair))
            if ruleset:
                unconditional.add(pair)
                structural_rules.update(ruleset)
            for kind,assignment in keys.items():
                for side,key in zip(('left','right'),verify_keys(r,kind,None)):
                    i=aliases[g,r[side+'Source'],r[side]]
                    require(assignment.setdefault(i,key)==key,'Unstable '+kind+' key at reference '+str(i))
            if hit:
                fixed.add(pair)
                matched[g]+=1
                rules.update(r['rules'])
            if r['structuralZero']:structural.add(pair)
    require(seen==expected and digest.hexdigest()==manifest['alloy4fun-augmented/default_correct_pool_equivalences.jsonl']['sha256'],
            'Missing, reordered or changed raw reference comparisons')
    live=set()
    seen.clear()
    for r in rows(e/'slotted-reference-pairs.csv.gz'):
        pair=tuple(sorted((int(r['left']),int(r['right']))))
        n=int(r['distance'])
        require(pair in expected and pair not in seen and n>=0,'Duplicate or invalid Slotted pair')
        seen.add(pair)
        if n==0:live.add(pair)
    report=read(e/'slotted-reference-pools.json')
    require(seen==expected and h['slottedReferenceZeros']==len(live) and report['slottedVersion']
            and report==dict(cohort=len(expected),liveSlottedZeros=len(live),canonicalZeros=len(structural),
                             gainsOverLive=len(structural-live),missingLive=[list(p) for p in sorted(live-structural)],
                             passed=live<=structural,slottedVersion=report['slottedVersion'],
                             inventorySha256=sha(e/'inputs/references.jsonl.gz'),
                             replaySha256=sha(e/'slotted-reference-pairs.csv.gz')),'Slotted pool coverage')
    keys=verify_forms(e,pools,aliases,keys)
    counts=read(e/'correct-pool-counts.json.gz')
    raw={(r['questionSet'],r['invariantId']):r for r in counts['pools']}
    require(len(raw)==len(counts['pools']) and raw.keys()==pools.keys()
            and all(counts[k]==h['correctPools'][k] for k in ('structuralClasses','normalizedStructuralClasses','commandScopedComponents')),
            'Incorrect raw pool totals')
    find1=components(len(catalog),structural)
    normalized=components(len(catalog),structural|unconditional)
    find2=components(len(catalog),structural|unconditional|fixed)
    reviewed=set()
    totals=Counter()
    for r in rows(e/'correct-pools.csv'):
        g=r['questionSet'],r['invariantId']
        require(g in pools and g not in reviewed and {k:str(v) for k,v in raw[g].items()}==r,
                'Incorrect or missing pool '+str(g))
        reviewed.add(g)
        ids=pools[g]
        n=len(ids)
        first=Counter(find1(i) for i in ids)
        second=Counter(find2(i) for i in ids)
        structural_classes=Counter(normalized(i) for i in ids)
        # A singleton has one class in each partition and no direct pair on which to emit a key.
        for kind,root in (('Structural',normalized),('Canonical',find2)):
            representatives={}
            for i in ids:
                key=keys[kind][i]
                require(representatives.setdefault(root(i),key)==key,'Split '+kind+' class '+str(g))
            require(len(representatives)==len(set(representatives.values())),
                    'Unjustified '+kind+' merge '+str(g))
        expected_row=dict(references=n,pairs=n*(n-1)//2,structuralClasses=len(first),
                          normalizedStructuralClasses=len(structural_classes),commandScopedComponents=len(second),ruleMatches=matched[g],noCommonCommand=0)
        require(all(int(r[k])==v for k,v in expected_row.items()),'Component census '+str(g))
        totals.update(structuralClasses=len(first),fixedCommandComponents=len(second),
                      normalizedStructuralClasses=len(structural_classes),
                      normalizedStructuralImpliedPairs=sum(n*(n-1)//2 for n in structural_classes.values()),
                      structuralImpliedPairs=sum(n*(n-1)//2 for n in first.values()),
                      fixedCommandImpliedPairs=sum(n*(n-1)//2 for n in second.values()))
    require(reviewed==pools.keys() and h['correctPools']==dict(groups=len(pools),references=len(catalog),
            pairs=len(expected),structuralClasses=totals['structuralClasses'],
            normalizedStructuralClasses=totals['normalizedStructuralClasses'],structuralRuleMatches=len(unconditional),
            structuralRulePairHits=dict(structural_rules),commandScopedComponents=totals['fixedCommandComponents'],poolsWithMissingContext=0,
            pairsWithMissingContext=0,matches=len(fixed),rulePairHits=dict(rules),structuralZeros=len(structural)),
            'Pool summary mismatch')
    return dict(refPairs=len(expected),refs=len(catalog),naturalQuestionPools=len(pools),slottedRefZeros=len(live),
                structuralRefZeros=len(structural),referenceGainsOverSlotted=len(structural-live),
                referenceLossesVersusSlotted=[list(k) for k in sorted(live-structural)],fixedCommandDirect=len(fixed),
                structuralRuleMatches=len(unconditional),structuralRulePairHits=dict(structural_rules),
                fixedCommandDirectOnly=len(fixed-structural),**totals)

def run(repo,e):
    m=read(e/'run-manifest.json.gz')
    manifest=artifacts(m)
    h=read(e/'five-stage-headlines.json')
    sources={r['path']:((r['path'].split('/')[0],r['left']),r['right'],r['status'])
             for r in rows(e/'paired-comparisons.jsonl.gz')}
    incorrect={p for p,(_,_,status) in sources.items() if status!='CORRECT'}
    require(len(sources)==61598 and len(incorrect)==42820,'Ranking cohort')
    pools,aliases,catalog=references(repo,e,sources)
    counts=compare_pools(e,h,pools,aliases,catalog,manifest)
    excluded=defaultdict(set)
    for r in rows(e/'ast-identical-cross-file.csv'):
        p=r['incorrectPath']
        g=r['questionSet'],r['invariantId']
        i=aliases[g,r['referenceSource'],r['referenceName']]
        require(p in incorrect and sources[p][0]==g and i not in excluded[p] and r['rawAstFingerprint']
                and r['referenceKind']==catalog[i]['kind'],'Invalid AST exclusion '+p)
        excluded[p].add(i)
    seen=set()
    scores=0
    distances={k:[] for k in ('levenshteinDistance','rawAstDistance','canonicalDistance','legacyCanonicalDistance')}
    relative={k:Counter() for k in distances}
    for (p,ids,fast,cert),r in zip(rows(e/'ranking-scores.jsonl.gz'),rows(e/'nearest-distances.csv.gz'),strict=True):
        g=sources[p][0]
        require(p in incorrect and p not in seen and p==r['path'] and ids==sorted(set(pools[g])-excluded[p])
                and len(fast)==len(ids)>0 and fast==cert and all(type(v) is int and v>0 for v in fast+cert),
                'Missing, unequal or nonpositive ranking '+p)
        require(int(r['canonicalDistance'])==int(r['legacyCanonicalDistance'])==min(fast),'Wrong nearest '+p)
        scores+=len(ids)
        seen.add(p)
        for field,values in distances.items():
            d=int(r[field])
            size=int(r[field.replace('Distance','Size')])
            require(d>=0 and size>=0,'Invalid metric '+field)
            values.append(d)
            for radius in (5,10,20,50):relative[field][str(radius)]+=100*d<=radius*size
    excluded_n=sum(map(len,excluded.values()))
    require(seen==incorrect and scores+excluded_n==sum(len(pools[sources[p][0]]) for p in incorrect),
            'Incomplete ranking coverage')
    report=read(e/'ranking-score-parity.json')
    expected=dict(status='PASS',**producer(m),incorrectModels=len(incorrect),correctModels=len(sources)-len(incorrect),
                  pools=len(pools),references=len(catalog),referencePairs=counts['refPairs'],referenceScores=scores,
                  astIdenticalExclusions=excluded_n,positiveScoreMismatches=0,
                  referenceIndexSha256=manifest['alloy4fun-augmented/index.json']['sha256'],
                  referencesSha256=sha(e/'inputs/references.jsonl.gz'),rankingSha256=sha(e/'ranking-scores.jsonl.gz'))
    require(report==expected,'Ranking producer mismatch')
    nearest=h['nearest']
    require(nearest['submissions']==len(seen) and nearest['comparisons']==scores and not nearest['numericRankingDisagreements']
            and nearest['means']=={k:statistics.mean(v) for k,v in distances.items()}
            and nearest['relativeCoverage']==relative and nearest['coverage']=={
                k:{str(r):sum(n<=r for n in v) for r in (1,2,5,10)} for k,v in distances.items()},'Nearest summary')
    table=list(rows(e/'repair-coverage.csv'))
    require(len(table)==51,'Repair coverage rows')
    for radius,r in enumerate(table):
        require(int(r['radius'])==radius and int(r['allSubmissions'])==len(incorrect)
                and int(r['rawAstWithinRadius'])==sum(n<=radius for n in distances['rawAstDistance'])
                and int(r['canonicalWithinRadius'])==sum(n<=radius for n in distances['canonicalDistance']),
                'Incorrect repair coverage')
    return dict(status='VERIFIED',**producer(m),**counts,referenceScores=scores,submissions=len(seen),
                astIdenticalExclusions=excluded_n,numericRankingDisagreements=0)
