"""Join every current positive rank to the v3.4 archive by group, path and selected predicate."""
from array import array
from collections import Counter
import gzip
import json
import sys
from pathlib import Path

from audit_common import require, sha, write

hist,art,output=map(Path,sys.argv[1:])
sys.path.insert(0,str(hist/'scripts'))
from verify_historical_pair_coverage import source_endpoint,batch_rows

def rows(path):
    with gzip.open(path,'rt') as f:
        yield from map(json.loads,f)

def main():
    baseline=hist/'docs/experimental-results/v3.4'
    references=hist/'docs/experimental-results/2026-11-25/references.jsonl.gz'
    refs={}
    for row in rows(references):
        key=(*row['group'],row['source'],row['operator'])
        require(key not in refs,'Duplicate original reference')
        refs[key]=row['id']
    selectors={r['path']:r['left'] for r in rows(baseline/'paired-comparisons.jsonl.gz') if r['status']!='CORRECT'}
    scores={}
    for path,ids,fast,cert in rows(baseline/'ranking-scores.jsonl.gz'):
        require(fast==cert and ids==sorted(set(ids)) and len(ids)==len(fast) and path not in scores,'Bad historical row '+path)
        scores[path]=array('H',ids),array('I',fast)
    require(scores.keys()==selectors.keys() and len(refs)==4496 and len(scores)==42386,'Incomplete v3.4 ranking')
    index=art/'alloy4fun-augmented/index.json'
    seen=set()
    counts=Counter()
    with (output.parent/'ranking-score-changes.jsonl').open('x') as ledger:
        for row in batch_rows(index,'incorrectNearest'):
            path=row['relativePath']
            require(path not in seen and selectors[path]==row['leftPredicate'],'Wrong/repeated submission '+path)
            seen.add(path)
            g=(row['questionSet'],row['invariantId'])
            expected=dict(zip(*scores[path]))
            current=[]
            for field in ('legacyCanonicalRanking','canonicalRanking'):
                observed={}
                for c in row[field]:
                    label=(c['referenceSource'],c['referenceName'])
                    endpoint=source_endpoint(g[1],label)
                    num=refs[(*g,*endpoint)]
                    value=c['distance']
                    require(num not in observed and type(value) is int and value>0,'Invalid fresh scoring '+path)
                    observed[num]=value
                require(observed.keys()==expected.keys(),'Wrong fresh reference cohort '+path)
                current.append(observed)
            require(current[0]==current[1],'Fast and Integrated scores disagree '+path)
            values=current[0]
            diff=[(n,expected[n],values[n]) for n in expected if values[n]!=expected[n]]
            if diff:
                counts['submissionsWithChangedScores']+=1
                ledger.write(json.dumps(dict(path=path,changes=diff),separators=(',',':'))+'\n')
            def get_min(m):
                best=min(m.values())
                return {k for k,v in m.items() if v==best}
            counts['changedScores']+=len(diff)
            counts['changedBestScore']+=min(expected.values())!=min(values.values())
            counts['changedNearestReferenceSets']+=get_min(expected)!=get_min(values)
            counts['referenceScores']+=len(values)
    require(seen==scores.keys() and counts['referenceScores']==1894168,'Incomplete fresh denominator')
    manifest=json.loads((art/'run-manifest.json').read_bytes())
    write(output,dict(status='VERIFIED',freshRunId=manifest['runId'],freshSource=manifest['git']['commit'],freshJar=manifest['experimentJar']['sha256'],submissions=len(seen),references=len(refs),referenceScores=counts['referenceScores'],changedScores=counts['changedScores'],changedBestScore=counts['changedBestScore'],changedNearestReferenceSets=counts['changedNearestReferenceSets'],submissionsWithChangedScores=counts['submissionsWithChangedScores'],priorScoresSha256=sha(baseline/'ranking-scores.jsonl.gz'),freshIndexSha256=sha(index),changeLedgerSha256=sha(output.parent/'ranking-score-changes.jsonl')))

if __name__=='__main__':
    main()
