"""Join timing and allocation observations to the prefix decisions for each original pair."""
from collections import defaultdict, Counter
from pathlib import Path
import json, hashlib, sys, gzip, csv

here = Path(__file__).resolve().parent
work, measured, export = map(Path, sys.argv[1:])
with gzip.open(export/'original.csv.gz','rt') as f:
    ids = list(csv.DictReader(f))
with gzip.open(here.parents[2]/'experimental-results/v3.8.3/headline/ablation-distances.csv.gz','rt') as f:
    names = [r['path'] for r in csv.DictReader(f)]
assert len(ids)==len(names)==len(set(names))==61598
groups = []
for i,r in enumerate(ids):
    assert int(r['id'])==i
    groups.append(r['group'])
assert len(set(groups))==5
results = {'pairs':dict(Counter(groups))}
orig = []
for base,ledger in [('natural-repeats','repeats.json'),('natural-replication','replication.json')]:
    rows = json.loads((here.parent/ledger).read_text())
    for r in rows:
        if r['arm']!='slotted-egraph-typed': continue
        path = measured/base/str(r['i'])/'pairs.csv'
        assert hashlib.sha256(path.read_bytes()).hexdigest()==r['digest']
        counts = defaultdict(Counter)
        with path.open() as f:
            table=csv.reader(f)
            header=next(table)
            col=[header.index(k) for k in ('relativePath','comparisonCpuNanos','adapterCpuNanos','engineCpuNanos')]
            for i,(row,name) in enumerate(zip(table,names,strict=True)):
                assert row[col[0]]==name
                c=counts[groups[i]]
                c['comparisonNs']+=int(row[col[1]])
                c['adapterNs']+=int(row[col[2]])
                c['engineNs']+=int(row[col[3]])
        for field in ('comparison','adapter','engine'):
            assert sum(c[field+'Ns'] for c in counts.values())==round(r[field+'CpuSeconds']*1e9)
        orig.append({'series':ledger,'index':r['i'],'jar':r['jar'],'byGroup':dict(counts)})
results['natural']=orig
print('Typed controls verified',len(orig),flush=True)
if not (work/'control.log').read_text().endswith('Finished\n'):
    raise SystemExit('Comparison controls still running')
isolated=[]
for block in range(4):
    for version in (0,1):
        counts = defaultdict(Counter)
        seen=set()
        for shard in range(8):
            folder=work/'control'
            with (folder/f'{block}-{shard}.tsv').open() as plan, (folder/f'{block}-{shard}-{version}.out').open() as data:
                for task,row in zip(plan,data,strict=True):
                    i,ns,allocated=map(int,row.split())
                    key,path,*rest=task.split('\t')
                    assert int(key)==i and names[i]==path and i not in seen
                    seen.add(i)
                    counts[groups[i]]['comparisonNs']+=ns
                    counts[groups[i]]['comparisonBytes']+=allocated
        assert len(seen)==61598
        isolated.append({'block':block,'version':version,'byGroup':dict(counts)})
results['isolated']=isolated
(export/'typed-breakdown.json').write_text(json.dumps(results,indent=2,sort_keys=True)+'\n')
