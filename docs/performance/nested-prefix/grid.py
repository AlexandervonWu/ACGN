"""Recount warm grid controls on the same two binaries and order-balanced blocks."""
from pathlib import Path
from collections import defaultdict, Counter
from statistics import median
import csv, gzip, sys, json

root = Path(sys.argv[1])
here = Path(__file__).resolve().parent
def built(path):
    with gzip.open(path,'rt') as f:
        return {(r['source'],r['predicate'],r['arm'],r['digest']):int(r['materialized'])
                for r in csv.DictReader(f)}
old, new = built(here.parent/'mixed-prefix/trace.csv.gz'), built(here/'trace.csv.gz')
assert old.keys()==new.keys()
blocks, slices = [], []
for block in range(12):
    runs = []
    for side in ('previous','current'):
        folder = root/f'{side}{block}'
        if side=='current':
            for shard in range(5):
                path = f'inputs-{shard}.tsv'
                assert (folder/path).read_bytes()==(root/f'previous{block}'/path).read_bytes()
        values = defaultdict(list)
        with (folder/'warm.csv').open() as f:
            for row in csv.DictReader(f):
                key = tuple(row[k] for k in ('source','predicate','bindings','types','arm','digest'))
                values[key].append((int(row['round']),int(row['order']),int(row['reprCpuNs']),int(row['reprBytes'])))
        assert len(values)==520
        runs.append(values)
    a,b = runs
    assert a.keys()==b.keys()
    data = defaultdict(Counter)
    split = defaultdict(Counter)
    for key in a:
        rows = a[key],b[key]
        rounds = 12 if int(key[2])<=6 else 6 if int(key[2])==7 else 4
        assert {r[0] for r in rows[0]}==set(range(rounds))
        assert [r[:2] for r in rows[0]]==[r[:2] for r in rows[1]]
        assert len(rows[0])==rounds and sum(r[1] for r in rows[0])*2==rounds
        group = key[4] if key[4]=='untyped' or int(key[3])==1 else 'mixedTyped'
        identity = (key[0],key[1],key[4],key[5])
        gain = old[identity] > new[identity]
        label = group + ('MoreSkips' if gain else 'SameSkips')
        for c in (data[group],split[label],split[group+'N'+key[2]]):
            c['predicates']+=1
            c['rounds']+=rounds
            for i,version in enumerate(['previous','current']):
                c[version+'CpuNs']+=median(r[2] for r in rows[i])
                c[version+'Bytes']+=median(r[3] for r in rows[i])
    blocks.append(data)
    slices.append(split)
(root/'grid-slices.json').write_text(json.dumps(slices,indent=2,sort_keys=True)+'\n')
(root/'grid-warm.json').write_text(json.dumps(blocks,indent=2,sort_keys=True)+'\n')
