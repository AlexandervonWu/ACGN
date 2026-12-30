"""Reconcile the additional path inventory and emit one task per import-safe representative."""
from pathlib import Path
import hashlib, csv, sys, json
from collections import Counter

plan, root, original, out = map(Path, sys.argv[1:])
sha = lambda b: hashlib.sha256(b).hexdigest()
assert sha(plan.read_bytes()) == '2acf40b5c449ed9262a9284c535d9d811265fe3c95f1d43383527ad5016e32eb'
rows = list(map(json.loads, plan.read_text().splitlines()))
weights = Counter(r['rep'] for r in rows)
assert len(rows) == 74319 and len(weights) == 48762
with (out/'original.tsv').open('x') as f, original.open() as source:
    samples = list(csv.DictReader(source))
    assert len(samples) == 61598
    for i, r in enumerate(samples):
        print(i, r['relativePath'], r['leftPredicate'], r['rightPredicate'], sep='\t', file=f)
representatives = [r for r in rows if r['id'] == r['rep']]
for kind, test in [('giant',lambda i: i==546), ('large',lambda i: i in {527,532,533,534,537,545}),
                   ('ordinary',lambda i:i not in {527,532,533,534,537,545,546})]:
    with (out/(kind+'.tsv')).open('x') as f:
        for r in representatives:
            if test(r['id']):
                assert '\t' not in r['path'] and '\n' not in r['path']
                print(r['id'],r['path'],weights[r['id']],sep='\t',file=f)
print('Ready',flush=True)
paths = sorted(p.relative_to(root) for p in root.rglob('*') if p.suffix.lower()=='.als' and p.is_file())
seen = {}
for i,(p,r) in enumerate(zip(paths,rows,strict=True)):
    assert r['path']==str(p) and r['id']==i
    raw=(root/p).read_bytes()
    digest=sha(raw)
    assert (len(raw),digest)==(r['bytes'],r['sha256']), p
    first=seen.setdefault(digest,i)
    assert r['rep']==(i if b'open' in raw else first)
print(len(paths),len(seen),len(weights),'verified',flush=True)
