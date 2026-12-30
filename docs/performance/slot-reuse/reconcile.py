"""Match full per-input raw observer output independent of worker completion order."""
from pathlib import Path
import gzip, hashlib, json, sys

before,after=map(Path,sys.argv[1:])
study=Path(__file__).resolve().parent.parent/'nested-prefix'
result={}
for job in ('final-original','final-ordinary','giant','large'):
    counts=result[job]={}
    for kind in ('modules','declarations','pairs'):
        def rows(root):
            with (root/job/(kind+'.tsv')).open('rb') as f:
                header=next(f)
                lines={}
                for line in f:
                    key=tuple(line.split(b'\t',2)[:2 if kind=='declarations' else 1])
                    assert key not in lines
                    lines[key]=line
                return [header]+[lines[k] for k in sorted(lines)]
        a,b=rows(before),rows(after)
        assert a==b, (job,kind)
        counts[kind]=dict(rows=len(a)-1,sha256=hashlib.sha256(b''.join(a)).hexdigest())
for name in ['counts.json','decisions.json','original.csv.gz','groups.csv.gz']:
    def read(p): return gzip.decompress(p.read_bytes()) if p.suffix=='.gz' else p.read_bytes()
    assert read(study/name)==read(after/'summary'/name),name
(after/'summary/parity.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
