"""Check non-timing fields in independent bounded replays and grid traces."""
from pathlib import Path
import csv, gzip, json, sys
from collections import Counter, defaultdict

before, after, old_trace, new_trace, output = map(Path, sys.argv[1:])
def read(path):
    return gzip.decompress(path.read_bytes()) if path.suffix == '.gz' else path.read_bytes()
def clean(d):
    if isinstance(d, list): return [clean(v) for v in d]
    if isinstance(d, dict): return {k:clean(v) for k,v in d.items() if k != 'solveNanos'}
    return d
result = {}
for file in ['bounded-natural-checks.json.gz', 'bounded-capability-checks.json']:
    a,b = [json.loads(read(p/file)) for p in (before,after)]
    for key in ['checks', 'targetedProbes', 'perSubtype']:
        if key not in a: continue
        assert clean(a[key])==clean(b[key]), (file,key)
        result[file+'/'+key]=len(a[key]) if isinstance(a[key],list) else a[key]
replays = 'paired-native-replays.csv.gz'
assert read(before/replays)==read(after/replays)
result['nativeRows']=len(read(after/replays).splitlines())-1
def trace(file):
    rows = {}
    for r in csv.DictReader(read(file).decode().splitlines()):
        key = (r['source'],r['predicate'],r['arm'])
        assert key not in rows
        rows[key] = r
    assert len(rows)==1080
    return rows
a,b = trace(old_trace),trace(new_trace)
assert a.keys()==b.keys()
totals = defaultdict(Counter)
for k,r in b.items():
    s = a[k]
    assert s.keys()==r.keys()
    assert all(s[f]==r[f] for f in r if f not in {'rejectedBody','materialized','checked'}), k
    assert int(s['materialized'])>=int(r['materialized']), k
    mixed = r['arm']=='typed' and int(r['types'])>1
    c = totals['mixedTyped' if mixed else r['arm']]
    c['predicates']+=1
    c['visited']+=int(r['visited'])
    c['newBest']+=int(r['newBest'])
    for label,row in [('previous',s),('current',r)]:
        losses = int(row['rejectedBody'])+int(row['rejectedDomain'])
        assert losses+int(row['materialized'])==int(row['visited'])
        assert int(row['checked'])==(losses if mixed else 0)
        c[label+'Skipped']+=losses
        c[label+'Checked']+=int(row['checked'])
result['grid'] = totals
output.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
