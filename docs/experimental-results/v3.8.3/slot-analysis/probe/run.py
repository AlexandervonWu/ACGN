"""Run an external search observer and separate normal warm JVM measurements."""
import argparse, concurrent.futures, csv, gzip, hashlib, json, os, pathlib, random, subprocess
from pathlib import Path
cli=argparse.ArgumentParser()
cli.add_argument('repo',type=Path)
cli.add_argument('jar',type=Path)
cli.add_argument('work',type=Path)
cli.add_argument('mode',choices=['trace','warm'])
cli.add_argument('--workers',type=int,default=5)
cli.add_argument('--replicate',type=int,default=0)
args=cli.parse_args()
directory=Path(__file__).resolve().parent
repo=args.repo.resolve()
study=repo/'docs/experimental-results/v3.8.3/headline'
root=repo/'synthetic-data/slot-typing-grid'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
jar=args.jar.resolve()
assert sha(jar)==json.loads((study/'run-receipt.json').read_text())['experimentJar']['sha256']
libs=json.loads((study/'reproduction/dependencies.json').read_text())
assert all(sha(repo/f['path'])==f['sha256'] for f in libs)
work=args.work.resolve()
work.mkdir(parents=True)
cp=os.pathsep.join(map(str,[jar,*(repo/f['path'] for f in libs),work]))
subprocess.run(['javac','--release','17','-proc:none','-cp',cp,'-d',work,directory/'SlotAudit.java'],check=True)
trials=study/'synthetic/trials.jsonl.gz'
assert sha(trials)==dict(line.split('  ')[::-1] for line in (study/'HEADLINE-SHA256SUMS').read_text().splitlines())['synthetic/trials.jsonl.gz']
records={}
with gzip.open(trials,'rt') as raw:
    for f in map(json.loads,raw):
        assert f['status']=='SUCCESS'
        records.setdefault(f['predicateKey'],{})[f['arm']]=f
assert len(records)==540
tasks=[]
probes={}
for k,arms in sorted(records.items()):
    u,t=arms['untyped'],arms['typed']
    assert all(u[f]==t[f] for f in ('path','predicate','family','bindings','types','sourceSha256','iterations','rewriteApplications'))
    n,m=u['bindings'],u['types']
    if args.mode=='warm' and not (n<=5 or (m in (1,2,3,n) and 6<=n<=8)): continue
    rounds=12 if n<=6 else 6 if n==7 else 4
    costs=(t['engineNanos']+u['engineNanos'])/1e9
    row=[u['path'],u['predicate'],u['sourceSha256'],u['representationSha256'],t['representationSha256'],u['iterations'],u['rewriteApplications'],rounds]
    tasks.append((costs*(1 if args.mode=='trace' else rounds+2),row))
    probes[u['path'],u['predicate']]=[n,m,u['family'],rounds]
# Close each separate JVM by 300 seconds, even if a single predicate stalls.
count=max(args.workers,round(sum(x[0] for x in tasks)/75))
bins=[[] for _ in range(count)]
load=[0.]*count
for cost,row in sorted(tasks,reverse=True):
    i=load.index(min(load))
    bins[i].append(row)
    load[i]+=cost
print(args.mode,len(tasks),'predicates',count,'shards',max(load),'max prior weight',flush=True)
def worker(i):
    batch=bins[i]
    random.Random(3803+i+100*args.replicate).shuffle(batch)
    p=work/f'inputs-{i}.tsv'
    with p.open('x') as f:
        for r in batch:print(*r,sep='\t',file=f)
    output=work/f'data-{i}.tsv'
    with output.open('x') as out,(work/f'log-{i}.txt').open('x') as log:
        subprocess.run(['java','-XX:ActiveProcessorCount=1','-Xmx768m','-XX:+UseSerialGC',
           '-Dorg.slf4j.simpleLogger.defaultLogLevel=warn','-cp',cp,'is.fivefivefive.CanDis.core.egraph.SlotAudit',
           root,p,'trace' if args.mode=='trace' else str((i+args.replicate)%2)], stdout=out,stderr=log,timeout=300,check=True)
    print('Completed',i,len(batch),flush=True)
    return list(csv.reader(output.read_text().splitlines(),delimiter='\t'))
rows=[]
expected=sum(2*(1 if args.mode=='trace' else meta[-1]) for meta in probes.values())
with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
    for data in pool.map(worker,range(count)): rows+=data
assert len(rows)==expected
is_trace=args.mode=='trace'
extras=['passes','eligible','visited','rejectedDomain','rejectedBody','materialized','newBest'] if is_trace else ['round','order','adaptCpuNs','reprCpuNs','adaptBytes','reprBytes']
seen=set()
with (work/(args.mode+'.csv')).open('x') as out:
    writer=csv.writer(out,lineterminator='\n')
    writer.writerow(['source','predicate','bindings','types','family','arm',*extras,'digest'])
    for row in sorted(rows):
        identity=tuple(row[:3 if is_trace else 4])
        assert identity not in seen
        seen.add(identity)
        writer.writerow([*row[:2],*probes[tuple(row[:2])][:-1],['untyped','typed'][int(row[2])],*row[3:]])
print('Verified',len(rows),'representations',flush=True)
