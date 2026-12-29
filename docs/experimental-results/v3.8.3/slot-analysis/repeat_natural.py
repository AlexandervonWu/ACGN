"""Two order-balanced blocks of the original 16-worker natural slot study."""
import argparse,csv,hashlib,json,os,subprocess,sys,time
from pathlib import Path
from datetime import datetime,timezone
cli=argparse.ArgumentParser()
cli.add_argument('checkout',type=Path)
cli.add_argument('jar',type=Path)
cli.add_argument('original',type=Path,help="Original slot-typing-natural directory")
cli.add_argument('output',type=Path)
args=cli.parse_args()
repo=args.checkout.resolve()
study=repo/'docs/experimental-results/v3.8.3'
sys.path.insert(0,str(study))
from compare_runs import compare,table
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def host():
    return [int(k) for k in Path('/proc/stat').read_text().splitlines()[0].split()[1:9]]
def service():
    path=Path('/sys/fs/cgroup')/Path('/proc/self/cgroup').read_text().strip().split('::')[1].lstrip('/')
    return int(dict(x.split() for x in (path/'cpu.stat').read_text().splitlines())['usage_usec'])
def utc():return datetime.now(timezone.utc).isoformat()
receipt=json.loads((study/'headline/run-receipt.json').read_bytes())
libs=json.loads((study/'headline/reproduction/dependencies.json').read_bytes())
assert sha(args.jar)==receipt['experimentJar']['sha256']
assert all(sha(repo/item['path'])==item['sha256'] for item in libs)
tree=subprocess.check_output(['git','rev-parse','HEAD:classified-data'],cwd=repo,text=True).strip()
assert tree==json.loads((study/'headline/reproduction/cohort.json').read_bytes())['tree']
assert not subprocess.check_output(['git','status','--porcelain','--','classified-data'],cwd=repo)
cp=os.pathsep.join(map(str,[args.jar.resolve(),*(repo/l['path'] for l in libs)]))
base='slotted-egraph'
out=args.output.resolve()
out.mkdir()
results=[]
for i,arm in enumerate('UTTUTUUT'):
    key=base+('-typed' if arm=='T' else '')
    d=out/str(i)
    d.mkdir()
    cmd=['java','-XX:ActiveProcessorCount=16','-Xms32m','-Xmx6g','-cp',cp,
         'is.fivefivefive.CanDis.EGraphAblationStudy','--input',repo/'classified-data',
         '--output',d,'--engine',key,'--threads','16']
    with (d/'run.log').open('xb') as log:
        start=utc()
        a=host()
        s=service()
        begin=time.monotonic()
        subprocess.run(cmd,stdout=log,stderr=subprocess.STDOUT,timeout=300,cwd=repo,check=True)
        wall=time.monotonic()-begin
        cpu=(service()-s)/1e6
        b=host()
    other=(sum(b[j]-a[j] for j in (0,1,2,5,6))/os.sysconf('SC_CLK_TCK')-cpu)/wall
    m=dict(row.split('=',1) for row in (d/'metrics.properties').read_text().splitlines() if not row.startswith('#') and '=' in row)
    assert m['successes']=='61598' and m['failures']=='0' and m['equivalentPairs']=='2228'
    result=dict(i=i,arm=key,started=start,jar=receipt['experimentJar']['sha256'],tree=tree,
                wall=wall,processCPU=cpu,otherCPUs=other,
                **{k:int(m[k])/1e9 for k in ('parseTaskNanos','parseCpuNanos','engineTaskNanos','engineCpuNanos','wallNanos')})
    results.append(result)
    print(i,arm,round(wall,3),round(cpu,3),round(other,3),flush=True)
for r in results:
    p=out/str(r['i'])/'pairs.csv'
    r.update(compare(table(args.original/r['arm']/'pairs.csv'),table(p),61598,'arm'))
    rows=list(table(p))
    r['digest']=sha(p)
    for field in ('adapterCpuNanos','comparisonCpuNanos'):
        r[field]=sum(int(x[field]) for x in rows)/1e9
    r['outlierSeconds']=sum(int(x['engineCpuNanos']) for x in rows if x['relativePath'].split('/')[-1] in
         ('qYmq7gitNeA9qJSbg_inv15.als','nSyGq6eeKWYxE9QzD_inv15.als'))/1e9
    for k in list(r):
        if k.endswith('Nanos'):r[k[:-5]+'Seconds']=r.pop(k)
(out/'repeats.json').write_text(json.dumps(results,indent=2)+'\n')
print('All matching arm values verified.')
