"""Recount candidate construction and warm paired timings for each covered grid cell."""
from collections import defaultdict
from pathlib import Path
import statistics as st
import csv
import math
import gzip
import io
import json
import sys

base=Path(__file__).resolve().parent
def rows(p):
    with (base/p).open() as f: yield from csv.DictReader(f)

def geom(l):
    return round(st.geometric_mean(l),4)

def mid(l):
    return round(st.median(l),4)

data={}
for r in rows('trace.csv'):
    n,m=int(r['bindings']),int(r['types'])
    typed=r['arm']=='typed'
    k=(n,m,r['predicate'],typed)
    assert k not in data
    d={v:int(r[v]) for v in ['passes','eligible','visited','rejectedDomain','rejectedBody','materialized','newBest']}
    assert d['visited']==d['rejectedDomain']+d['rejectedBody']+d['materialized']
    assert d['materialized']>=d['newBest']>=d['passes']>0
    assert d['eligible']==(0 if typed and m>1 else d['passes'])
    sizes=[n//m+(i<n%m) for i in range(m)]
    potential=math.prod(map(math.factorial,sizes)) if typed else math.factorial(n)
    assert d['visited']==potential*d['passes'],(k,potential,d)
    data[k]=dict(d,digest=r['digest'])
assert len(data)==1080
timings=defaultdict(dict)
for block,f in enumerate(['warm.csv','warm-1.csv','warm-2.csv','warm-3.csv']):
    for r in rows(f):
        n,m=int(r['bindings']),int(r['types'])
        k=(n,m,r['predicate'],r['arm']=='typed')
        assert data[k]['digest']==r['digest']
        t=block,int(r['round'])
        assert t not in timings[k]
        timings[k][t]={v:int(r[v]) for v in ('adaptCpuNs','reprCpuNs','adaptBytes','reprBytes','order')}
assert len(timings)==520
results=[]
for n in range(2,11):
    for m in range(1,n+1):
        d=dict(bindings=n,types=m)
        for typed,prefix in [(False,'U'),(True,'T')]:
            cohort={k:v for k,v in data.items() if k[:2]==(n,m) and k[-1]==typed}
            assert len(cohort)==10
            for key in ['passes','visited','rejectedDomain','rejectedBody','materialized','newBest']:
                d[prefix+key]=sum(r[key] for r in cohort.values())
            if next(iter(cohort)) in timings:
                for key in ['adaptCpuNs','reprCpuNs','adaptBytes','reprBytes']:
                    d[prefix+key]=mid(st.median(r[key] for r in timings[k].values()) for k in cohort)
        if 'UadaptCpuNs' in d:
            ratios=[]
            perblock=[[] for _ in range(4)]
            for k in cohort:
                u,t=timings[(*k[:-1],False)],timings[k]
                assert u.keys()==t.keys() and len(u)==4*(12 if n<=6 else 6 if n==7 else 4)
                assert all(u[i]['order']+t[i]['order']==1 for i in u)
                assert sum(x['order'] for x in t.values())*2==len(t)
                def median(a,b=None):
                    return st.median(r['reprCpuNs']+r['adaptCpuNs'] for (j,_),r in a.items() if b is None or j==b)
                ratios.append(median(u)/median(t))
                for b in range(4):perblock[b].append(median(u,b)/median(t,b))
            d['warmCpuRatio']=geom(ratios)
            d['warmTypedWins']=sum(r>1 for r in ratios)
            d['blockMin']=min(map(geom,perblock))
            d['blockMax']=max(map(geom,perblock))
        results.append(d)
with io.StringIO() as out:
    writer=csv.DictWriter(out,fieldnames=list(results[0]),lineterminator='\n')
    writer.writeheader()
    writer.writerows(results)
    generated=out.getvalue().encode()
if len(sys.argv)==3 and sys.argv[1]=='--check':
    sealed=Path(sys.argv[2])/'synthetic/trials.jsonl.gz'
    with gzip.open(sealed,'rt') as f:
        expected={(r['bindings'],r['types'],r['predicate'],r['arm']=='typed'):r['representationSha256'] for r in map(json.loads,f)}
    assert {k:r['digest'] for k,r in data.items()}==expected
    assert (base/'counts.csv').read_bytes()==generated
    print('Verified all candidate counts and paired timing summaries against their source rows.')
    sys.exit(0)
assert len(sys.argv)==1
(base/'counts.csv').write_bytes(generated)
for d in results:
    n,m=d['bindings'],d['types']
    if (n,m) in {(4,1),(5,2),(6,2),(7,2),(8,1),(8,2),(8,3),(8,8),(9,2),(10,2),(10,10)}:
        print(n,m,*[d[k] for k in ['Upasses','Tpasses','Uvisited','Tvisited','Umaterialized','Tmaterialized']],
              *[d.get(k,'-') for k in ['warmCpuRatio','warmTypedWins','blockMin','blockMax']])
print(sum(len(a) for a in timings.values()),'measured calls',len(data),'counted frontiers')
