"""Run original Slotted and check all direct pool decisions against the current source inventory."""
import csv,gzip,hashlib,itertools,json,os,subprocess,sys
from pathlib import Path
from collections import defaultdict

def need(ok,msg):
    if not ok:raise ValueError(msg)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def main(repo,art):
    scores=art/'ranking-score-parity'
    inventory=scores/'references.jsonl.gz'
    report=json.loads((scores/'rank-score-parity.json').read_bytes())
    need(sha(inventory)==report['referencesSha256'],'Changed reference inventory')
    groups=defaultdict(list)
    ids={}
    with gzip.open(inventory,'rt') as f:
        for r in map(json.loads,f):
            g=tuple(r['group'])
            ids[g,r['source'],r['name']]=r['id']
            groups[g].append(r['id'])
    expected={p for ids_ in groups.values() for p in itertools.combinations(sorted(ids_),2)}
    need(len(ids)==report['references'] and len(expected)==report['referencePairs'],'Invalid pool census')
    comparison=art/'slotted-reference-pairs.csv.gz'
    cmd=['java','-Xmx1g','-XX:ActiveProcessorCount=3','-cp',f"{art}/build/acgn-experiments.jar:{repo}/lib/*",
         'is.fivefivefive.CanDis.ablation.SlottedReferencePoolReplay',repo/'classified-data',inventory,comparison]
    version=subprocess.check_output(cmd,text=True).strip().splitlines()[-1]
    seen=set();live=set()
    with gzip.open(comparison,'rt',newline='') as f:
        for r in csv.DictReader(f):
            k=tuple(sorted([int(r['left']),int(r['right'])]))
            n=int(r['distance'])
            need(k not in seen and n>=0,'Invalid Slotted pair '+str(k))
            seen.add(k)
            if n==0:live.add(k)
    need(seen==expected,'Incomplete Slotted comparison')
    structural=set();seen.clear()
    with (art/'alloy4fun-augmented/default_correct_pool_equivalences.jsonl').open() as f:
        for r in map(json.loads,f):
            g=r['questionSet'],r['invariantId']
            k=tuple(sorted(ids[g,r[s+'Source'],r[s]] for s in ('left','right')))
            hit=r['scopeStatus']=='FIXED_COMMAND_RULE'
            need(k in expected and k not in seen and type(r['structuralZero']) is bool
                 and r['comparisonVersion']=='fixed-command-source-v2-predicate-rules'
                 and r['equivalent'] is (r['structuralZero'] or hit) and bool(r['rules'])==hit
                 and r['native']==('UNSAT' if hit else 'NOT_RUN'),'Invalid structural comparison '+str(k))
            seen.add(k)
            if r['structuralZero']:structural.add(k)
    need(seen==expected,'Incomplete direct pairs')
    result=dict(cohort=len(expected),liveSlottedZeros=len(live),canonicalZeros=len(structural),
                gainsOverLive=len(structural-live),missingLive=sorted(live-structural),passed=live<=structural,
                slottedVersion=version,inventorySha256=sha(inventory),replaySha256=sha(comparison))
    (art/'slotted-reference-pools.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    print(json.dumps(result))
if __name__=='__main__':main(*map(Path,sys.argv[1:]))
