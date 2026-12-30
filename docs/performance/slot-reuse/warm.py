"""Check equal schedules and outputs, and aggregate CPU and allocations by block."""
from pathlib import Path
from collections import defaultdict, Counter
from statistics import median
import csv, gzip, sys, json

work = Path(sys.argv[1])
study = Path(__file__).resolve().parent.parent
def trace(root):
    with gzip.open(study/root/'trace.csv.gz','rt') as f:
        return {(r['source'],r['predicate'],r['arm']):r for r in csv.DictReader(f)}
a,b = trace('mixed-prefix'), trace('nested-prefix')
assert len(a)==len(b)==1080 and a.keys()==b.keys()
blocks = []
for i in range(12):
    observations = {}
    for side in 'abc':
        folder = work/f'{side}{i}'
        for j in range(5):
            p = f'inputs-{j}.tsv'
            assert (folder/p).read_bytes()==(work/f'a{i}'/p).read_bytes()
        values = defaultdict(list)
        with (folder/'warm.csv').open() as f:
            for r in csv.DictReader(f):
                key = (r['source'],r['predicate'],r['arm'])
                assert all(r[k]==a[key][k]==b[key][k] for k in ('digest','bindings','types','family'))
                values[key].append(tuple(int(r[k]) for k in ('round','order','reprCpuNs','reprBytes')))
        assert len(values)==520 and sum(map(len,values.values()))==5120
        observations[side]=values
    assert observations['a'].keys()==observations['b'].keys()==observations['c'].keys()
    block = defaultdict(Counter)
    for key,rows in observations['a'].items():
        n = int(a[key]['bindings'])
        size = 12 if n<=6 else 6 if n==7 else 4
        assert len(rows)==size and {r[0] for r in rows}==set(range(size))
        assert sum(r[1] for r in rows)*2==size
        group = key[-1]
        tags = [group]
        if group=='typed':
            kind = 'uniform' if a[key]['types']=='1' else 'mixed'
            tags.extend([kind,kind+'N'+str(n)])
            if kind=='mixed':
                tags.append('mixedGained' if a[key]['materialized']!=b[key]['materialized'] else 'mixedUnchanged')
        for tag in tags:
            c = block[tag]
            c['predicates']+=1
            for side in 'abc':
                vals = observations[side][key]
                assert [r[:2] for r in vals]==[r[:2] for r in rows]
                c[side+'Ns']+=median(r[2] for r in vals)
                c[side+'Bytes']+=median(r[3] for r in vals)
    blocks.append(block)
(work/'warm.json').write_text(json.dumps(blocks,indent=2,sort_keys=True)+'\n')
