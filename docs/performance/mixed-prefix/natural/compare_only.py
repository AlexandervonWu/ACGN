"""Run matched JVMs over all original typed comparisons, outside the instrumented class path."""
import csv, json, hashlib, random, subprocess, sys, os
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path

here=Path(__file__).resolve().parent
repo=here.parents[3]
out, original, old, new=map(Path,sys.argv[1:])
out=out.resolve()
out.mkdir()
sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
ledger=json.loads((here.parent/'regression.json').read_text())
libs=json.loads((repo/'docs/experimental-results/v3.8.3/headline/reproduction/dependencies.json').read_text())
assert all(sha(repo/init['path'])==init['sha256'] for init in libs)
assert [sha(old),sha(new)]==[r['jar'] for r in ledger['runs']]
def classpath(jar):
    return os.pathsep.join(map(str,[out,jar,*(repo/f['path'] for f in libs)]))
subprocess.run(['javac','--release','17','-proc:none','-cp',classpath(old),'-d',out,here/'CompareOnly.java'],check=True)
fields='relativePath leftPredicate rightPredicate distance eclasses enodes unions rebuilds rewriteApplications iterations slotMappings'.split()
with original.open() as f:
    rows=['\t'.join([str(i),*(r[k] for k in fields)]) for i,r in enumerate(csv.DictReader(f))]
assert len(rows)==61598
def worker(shard):
    p=out/f'{block}-{shard}.tsv'
    path=out/f'{block}-{shard}-{version}.out'
    subprocess.run(['java','-XX:ActiveProcessorCount=1','-Xmx768m','-XX:+UseSerialGC',
        '-Dorg.slf4j.simpleLogger.defaultLogLevel=warn','-cp',classpath((old,new)[version]),
        'CompareOnly',repo/'classified-data',p,path],check=True,timeout=420)
    assert len(path.read_text().splitlines())==len(rows[shard::8])
with ThreadPoolExecutor(8) as pool:
    for block in range(4):
        random.Random(3803+block).shuffle(rows)
        for shard in range(8):
            (out/f'{block}-{shard}.tsv').write_text('\n'.join(rows[shard::8])+'\n')
        for version in ((0,1) if block in (0,3) else (1,0)):
            print(datetime.now(timezone.utc),'block',block,'version',version,flush=True)
            list(pool.map(worker,range(8)))
print('Finished',flush=True)
