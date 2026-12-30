"""Compare the same pair and module drivers against three pinned binaries."""
import csv, gzip, hashlib, json, os, random, subprocess, sys
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
from statistics import median

here=Path(__file__).resolve().parent
repo=here.parents[2]
prior=here.parent/'nested-prefix'
out, original, additional, manifest, *jars = (Path(p).resolve() for p in sys.argv[1:])
out.mkdir()
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert [sha(p) for p in jars]==[r['jar'] for r in json.loads((here/'binaries.json').read_text())]
libs=json.loads((repo/'docs/experimental-results/v3.8.3/headline/reproduction/dependencies.json').read_text())
assert all(sha(repo/f['path'])==f['sha256'] for f in libs)
cp={k:os.pathsep.join(map(str,[out,jar,*(repo/f['path'] for f in libs)])) for k,jar in zip('abc',jars,strict=True)}
subprocess.run(['javac','--release','17','-proc:none','-cp',cp['a'],'-d',out,
    here.parent/'mixed-prefix/natural/CompareOnly.java',prior/'GeneratedControl.java'],check=True)
fields='relativePath leftPredicate rightPredicate distance eclasses enodes unions rebuilds rewriteApplications iterations slotMappings'.split()
with original.open() as f:
    tasks=['\t'.join([str(i),*(r[k] for k in fields)]) for i,r in enumerate(csv.DictReader(f))]
with gzip.open(prior/'groups.csv.gz','rt') as f:
    groups=list(csv.DictReader(f))
assert len(tasks)==len(groups)==61598 and all(i==int(r['id']) for i,r in enumerate(groups))
assert sha(manifest)=='2acf40b5c449ed9262a9284c535d9d811265fe3c95f1d43383527ad5016e32eb'
files={r['id']:r for r in map(json.loads,manifest.read_text().splitlines()) if r['id'] in (527,532)}
for item in files.values(): assert sha(additional/item['path'])==item['sha256']
plan=['abc','bca','cab','acb','cba','bac']
report={'order':plan,'groups':Counter(r['class'] for r in groups),'original':[],'modules':[],'digests':{}}
java=['java','-XX:ActiveProcessorCount=1','-XX:+UseSerialGC','-Dorg.slf4j.simpleLogger.defaultLogLevel=warn']
def worker(shard):
    src=out/f'{block}-{shard}.tsv'
    result=out/f'{block}-{shard}-{side}.out'
    subprocess.run(java+['-Xmx768m','-cp',cp[side],'CompareOnly',repo/'classified-data',src,result],
                   check=True,timeout=420)
    return result
order=list(range(len(tasks)))
with ThreadPoolExecutor(8) as pool:
    for block,sequence in enumerate(plan):
        random.Random(3803+block).shuffle(order)
        for shard in range(8):
            (out/f'{block}-{shard}.tsv').write_text(''.join(tasks[i]+'\n' for i in order[shard::8]))
        for side in sequence:
            print(datetime.now(timezone.utc),'original',block,side,flush=True)
            counts=defaultdict(Counter)
            for shard,result in enumerate(pool.map(worker,range(8))):
                for i,row in zip(order[shard::8],result.read_text().splitlines(),strict=True):
                    key,ns,size=map(int,row.split())
                    assert key==i
                    counts[groups[i]['class']].update(ns=ns,bytes=size)
            report['original'].append(dict(block=block,side=side,groups=counts))
for block,sequence in enumerate(plan):
    for module,count in ((527,4177),(532,5202)):
        for side in sequence:
            print(datetime.now(timezone.utc),'module',module,block,side,flush=True)
            raw=subprocess.check_output(java+['-Xss3m','-Xmx2500m','-cp',cp[side],'GeneratedControl',
                    additional/files[module]['path'],str(count)],text=True,timeout=240)
            (out/f'{module}-{block}-{side}.tsv').write_text(raw)
            rows=[]
            for i,row in zip(range(-2,3),raw.splitlines(),strict=True):
                n,ns,size,digest=row.split()
                assert int(n)==i and len(digest)==64 and report['digests'].setdefault(module,digest)==digest
                if i>=0: rows.append((int(ns),int(size)))
            report['modules'].append(dict(block=block,module=module,side=side,
                ns=median(r[0] for r in rows),bytes=median(r[1] for r in rows)))
assert {str(k):v for k,v in report['digests'].items()}==json.loads((prior/'timings.json').read_bytes())['formDigests']
(out/'natural.json').write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
