"""Verify the full structural scores and source selectors for all current unordered within-pool pairs."""
import argparse
import collections
import csv
import gzip
import hashlib
import itertools
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parent
DATASET='12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3'
SHARD=384

def check(ok, reason):
    if not ok:raise ValueError(reason)

def sha(file):
    with file.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def digest(data):
    return hashlib.sha256(data).hexdigest()

def read(file):
    return json.loads(file.read_bytes())

def pack(records):
    return ''.join('\t'.join(map(str,row))+'\n' for row in records).encode()

def cohort(repo,new):
    parity=read(new/'ranking-score-parity.json')
    inventory=new/'inputs/references.jsonl.gz'
    check(parity['status']=='PASS' and parity['referencesSha256']==sha(inventory) and parity['positiveScoreMismatches']==0,'Unbound catalog')
    with gzip.open(inventory,'rt') as f: reference_rows=list(map(json.loads,f))
    check(len(reference_rows)==parity['references'],'Reference inventory drift')
    groups=collections.defaultdict(list)
    ids={}
    togroup={}
    sources={}
    with (ROOT/'reference-catalog.tsv').open() as f:
        for row in csv.DictReader(f,delimiter='\t'):
            k=row['source'],row['name']
            i=int(row['referenceId'])
            check(i==len(togroup) and k not in ids,'Repeated or unrecognized reference')
            ids[k]=i
            group=(row['questionSet'],row['invariantId'])
            groups[group].append(i)
            togroup[i]=group
            path=repo/'classified-data'/row['source']
            if path not in sources:sources[path]=sha(path)
            check(sources[path]==row['sourceSha256'],'Reference source drift '+str(k))
            expected=reference_rows[i]
            check(expected==dict(id=i,source=row['source'],sha=row['sourceSha256'],name=row['name'],kind=row['kind'],
                                 operator=row['predicate'],group=list(group)),'Wrong selected predicate '+str(k))
            check(group[0]==row['source'].split('/')[0] and (
                  row['kind']=='oracle' and row['predicate'].lower()==group[1].lower()+'c' or
                  row['kind']=='correct-student' and row['predicate']==group[1] and row['source'].split('/')[1]=='correct'),
                  'Invalid predicate or foreign reference source '+str(k))
    possible={tuple(sorted(k)) for g in groups.values() for k in itertools.combinations(g,2)}
    check(len(groups)==parity['pools']==181 and len(ids)==parity['references'] and len(possible)==parity['referencePairs']>0,'Wrong pool universe')
    def pairs(folder):
        data={}
        seen=set()
        with gzip.open(folder/'correct-pool-pairs.jsonl.gz','rt') as lines:
            for row in map(json.loads,lines):
                oriented=tuple(ids[row[s+'Source'],row[s]] for s in ('left','right'))
                k=tuple(sorted(oriented))
                check(k in possible and k not in seen and togroup[oriented[0]]==(row['questionSet'],row['invariantId']),'Invalid orientated selection '+str(k))
                seen.add(k)
                check(type(row['structuralZero']) is bool,'Missing structural decision')
                data[oriented]=row['structuralZero']
        check(seen==possible,'Incomplete pair assignment')
        return data
    decisions=pairs(new)
    loc={i:n for g in groups.values() for n,i in enumerate(g)}
    ordered=sorted(decisions,key=lambda k:(togroup[k[0]],loc[k[0]]//8,loc[k[1]]//8,k))
    shards={f'pool-{start//SHARD:04d}':ordered[start:start+SHARD] for start in range(0,len(ordered),SHARD)}
    return shards,decisions,togroup

def recount(repo,new):
    identity=read(ROOT/'identity.json')
    check(identity['driver']==sha(ROOT/'PoolScalars.java') and identity['catalog']==sha(ROOT/'reference-catalog.tsv')
          and identity['verifier']==sha(ROOT/'verify.py') and identity['control']==sha(ROOT/'control.json'),'Control drift')
    control=read(ROOT/'control.json')
    check(control['PoolScalars.java']==identity['driver'] and control['verify.py']==identity['verifier']
          and control['audit.py']==identity['supervisor'],'Changed driver or verifier')
    record=identity['engine'];receipt=read(new/'run-receipt.json')
    check(sha(new/'run-receipt.json')==record['receipt'] and receipt['git']==dict(commit=record['commit'],dirty=False)
          and receipt['experimentJar']['sha256']==record['jar'] and receipt['status']=='complete'
          and receipt['runId']==record['runId'] and receipt['dataset']['sha256']==DATASET
          and sha(new/'correct-pool-pairs.jsonl.gz')==record['decisions']
          and sha(new/'ranking-score-parity.json')==record['parity'],'Invalid measurement producer')
    check({d['path']:d['sha256'] for d in receipt['dependencies']}=={d['path']:d['sha256'] for d in identity['dependencies']},'Different runtime dependencies')
    shards,decisions,groups=cohort(repo,new)
    seal=sha(ROOT/'identity.json')
    receipts=read(ROOT/'shard-receipts.json')
    check(set(shards)==set(identity['inputs'])==set(receipts),'Incomplete shard inventories')
    counters=collections.Counter()
    bypool={g:collections.Counter(dict(pairs=0,positive=0,structuralZeros=0,disagreements=0,zeroDecisionErrors=0)) for g in groups.values()}
    examples=[]
    with gzip.open(ROOT/'scores.tsv.gz','rb') as fh:
        for name,batch in shards.items():
            observed=[]
            for expected in batch:
                raw=fh.readline()
                row=tuple(map(int,raw.split()))
                check(len(row)==4 and raw==pack([row]) and row[:2]==expected and min(row[2:])>=0,'Incomplete scalar selection '+str(expected))
                observed.append(row)
                a,b,nf,nc=row
                z=decisions[a,b]
                flags=dict(disagreements=nf!=nc,zeroDecisionErrors=any((x==0)!=z for x in row[2:]))
                if any(flags.values()) and len(examples)<20:examples.append(row)
                for c in (counters,bypool[groups[a]]):
                    c.update(flags)
                    c.update(dict(pairs=1,structuralZeros=int(z),positive=int(not z)))
            inp=digest(pack(batch))
            check(inp==identity['inputs'][name],'Changed selector shard '+name)
            rec=receipts[name]
            check(rec['identity']==seal and rec['version']=='v3.8' and rec['shard']==name and
                  rec['rows']==len(batch) and rec['input']==inp and rec['output']==digest(pack(observed)),
                  'Different scalar ledger '+name)
        check(not fh.readline(),'Additional score rows')
    check(counters['pairs']==len(decisions)==counters['positive']+counters['structuralZeros'] and counters['structuralZeros']==sum(decisions.values()),
          'Different structural partition')
    return dict(schema='acgn-v38-reference-parity-v2',status='VERIFIED' if not examples else 'DISCREPANCY',
                coverage='Both structural distances on every unordered within-pool reference pair in measured source order.',
                identitySha256=seal,receiptSha256=sha(ROOT/'shard-receipts.json'),scoresSha256=sha(ROOT/'scores.tsv.gz'),
                producer=record,shards=len(shards),references=len(groups),pools=len(bypool),
                examples=[list(r) for r in examples],byPool=[dict(exercise=k[0],invariant=k[1],**v) for k,v in sorted(bypool.items())],**counters)

if __name__=='__main__':
    flags=argparse.ArgumentParser(description=__doc__)
    flags.add_argument('--repo',required=True,type=Path)
    flags.add_argument('--v38',type=Path)
    a=flags.parse_args()
    root=a.repo/'docs/experimental-results'
    summary=recount(a.repo,a.v38 or root/'v3.8/headline')
    check(summary==read(ROOT/'summary.json') and summary['status']=='VERIFIED','Inconsistent summary or scalar discrepancy')
    print(json.dumps({k:summary[k] for k in ('pairs','positive','structuralZeros','disagreements','zeroDecisionErrors','status')},sort_keys=True))
