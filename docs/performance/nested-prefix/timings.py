"""Validate membership and pair order, then aggregate within each matched block."""
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median
import csv, gzip, json, sys

work = Path(sys.argv[1])
out = work/'summary'
with gzip.open(out/'groups.csv.gz','rt') as f:
    groups = list(csv.DictReader(f))
with (work/'original.tsv').open() as f:
    paths = [line.split('\t')[1] for line in f]
assert len(groups)==len(paths)==len(set(paths))==61598
assert all(int(r['id'])==i for i,r in enumerate(groups))
data = {'original':[], 'generated':[], 'formDigests':{}}
# A same-skips comparison may never call PrefixBound.loses.
entered = set()
with (work/'final-original/declarations.tsv').open() as f:
    for r in csv.DictReader(f, delimiter='\t'):
        if int(r['prepared']) or int(r['uniformPrepared']): entered.add(int(r['id']))
for i,g in enumerate(groups):
    if g['class']=='sameSkips':
        g['class']='sameSkipsChecked' if i in entered else 'noChecks'
    else: assert i in entered
data['pairs']=Counter(r['class'] for r in groups)
assert (work/'control.log').read_text().endswith('Finished\n')
for block in range(4):
    for version in (0,1):
        counts = defaultdict(Counter)
        seen = set()
        for shard in range(8):
            base = work/'control'/f'{block}-{shard}'
            with base.with_suffix('.tsv').open() as plan, Path(f'{base}-{version}.out').open() as obs:
                for task,line in zip(plan,obs,strict=True):
                    i,ns,allocated = map(int,line.split())
                    key,path,*_ = task.split('\t')
                    assert int(key)==i and paths[i]==path and i not in seen
                    seen.add(i)
                    counts[groups[i]['class']].update(cpuNs=ns,bytes=allocated)
        assert len(seen)==61598
        data['original'].append(dict(block=block,version=version,groups=counts))
        for module in [527,532]:
            rows = []
            path = work/'generated'/f'{module}-{block}-{version}.tsv'
            for k,line in zip(range(-2,3),path.read_text().splitlines(),strict=True):
                n,ns,allocated,digest = line.split()
                assert int(n)==k and len(digest)==64
                assert data['formDigests'].setdefault(module,digest)==digest
                if k>=0: rows.append((int(ns),int(allocated)))
            data['generated'].append(dict(block=block,version=version,module=module,
                cpuNs=median(r[0] for r in rows),bytes=median(r[1] for r in rows)))
(out/'timings.json').write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
