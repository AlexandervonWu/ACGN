"""Compare compact endpoint-identical v3.5 and candidate ledgers without rerunning a metric."""
import gzip
import hashlib
import json
from pathlib import Path
import sys

root=Path(sys.argv[1]).resolve()
fresh=root/'compact'
prior=root/'archive-v3.5'
output=root/'comparison-v3.5'
sys.path.insert(0,str(root/'export'))
from compare_releases import compare

def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def read(path):
    return json.loads(path.read_bytes())

def require(test, error):
    if not test:
        raise ValueError(error)

def jsonl(path):
    with gzip.open(path,'rt') as f:
        yield from map(json.loads,f)

def scores(row):
    path,ids,fast,cert=row
    require(ids==sorted(set(ids)) and len(ids)==len(fast) and fast==cert, path)
    require(all(type(n) is int and n>0 for n in fast), path)
    return path,dict(zip(ids,fast))

def best(m):
    smallest=min(m.values())
    return {key for key,score in m.items() if score==smallest}

def identity(base):
    receipt=read(base/'run-receipt.json')
    return {'runId':receipt['runId'], 'jarSha256':receipt['experimentJar']['sha256'], 'commit':receipt['git']['commit']}

def main():
    require(sha(fresh/'inputs/references.jsonl.gz')==sha(prior/'inputs/references.jsonl.gz'),'Reference ID assignment changed')
    input_hashes=read(root/'preflight/v35-inputs.json')
    for name,digest in input_hashes.items():
        require(sha(prior/name)==digest, 'v3.5 registered input changed: '+name)
    candidate=identity(fresh)
    receipt=read(root/'completion.json')
    require(all(receipt[k]==v for k,v in candidate.items()), 'Compact producer differs from completion')
    stats=compare(prior,fresh,output)
    base_file=prior/'ranking-scores.jsonl.gz'
    new_file=fresh/'ranking-scores.jsonl.gz'
    old={}
    for row in jsonl(base_file):
        path,table=scores(row)
        require(path not in old,'Duplicate historic submission')
        old[path]=table
    total=changed=submissions_with_changes=best_changed=nearest_changed=0
    submitted=0
    ledger=output/'ranking-score-changes.jsonl'
    with ledger.open('x') as out:
        for row in jsonl(new_file):
            path,now=scores(row)
            then=old.pop(path)
            require(now.keys()==then.keys(),'Reference endpoints changed: '+path)
            diffs=[(k,then[k],now[k]) for k in now if now[k]!=then[k]]
            if diffs:
                out.write(json.dumps({'path':path,'changes':diffs},separators=(',',':'))+'\n')
                submissions_with_changes+=1
            submitted+=1
            total+=len(now)
            changed+=len(diffs)
            best_changed+=min(then.values())!=min(now.values())
            nearest_changed+=best(then)!=best(now)
    require(not old and submitted==42386 and total==1894168,'Incomplete full ranking cohort')
    report={'status':'VERIFIED','prior':identity(prior),'current':candidate,'comparisons':total,
            'submissions':submitted,'changedScores':changed,'submissionsWithChangedScores':submissions_with_changes,
            'changedBestScore':best_changed,'changedNearestReferenceSets':nearest_changed,
            'priorScoresSha256':sha(base_file),'currentScoresSha256':sha(new_file),
            'referenceCatalogSha256':sha(fresh/'inputs/references.jsonl.gz'),'changesSha256':sha(ledger),
            'natural':stats,'exhaustiveNativeRankingReplay':'NOT_RUN'}
    (output/'ranking.json').write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
    print(json.dumps({k:report[k] for k in ['status','comparisons','changedScores','changedNearestReferenceSets']}))

if __name__=='__main__':
    main()
