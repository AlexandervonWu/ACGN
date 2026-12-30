"""Run serial matched release comparisons with fresh JVMs and full output checks."""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import json
import os
import re
import resource
import shutil
import subprocess
import sys
import threading
import time

base = Path(__file__).resolve().parent
repo = Path(os.environ['BENCH_REPO'])
ref = Path(os.environ['BENCH_REFERENCE'])
study = repo / 'docs/experimental-results/v3.8.4'
sys.path.insert(0, str(study))
from compare_runs import compare, objects, records, require, table, load

GiB = 1 << 30
def digest(f):
    with f.open('rb') as src:
        return hashlib.file_digest(src, 'sha256').hexdigest()

def save(f,obj):
    with f.open('x') as out:
        json.dump(obj,out,indent=2,sort_keys=True)
        out.write('\n')

def now():
    return datetime.now(timezone.utc).isoformat(timespec='milliseconds')

def mount():
    data = subprocess.check_output(['findmnt','-nro','UUID,FSTYPE','-T',base], text=True)
    require(data.split()==os.environ['BENCH_VOLUME'].split(), 'storage device changed')

def sample():
    cpu = [int(x) for x in Path('/proc/stat').read_text().splitlines()[0].split()[1:]]
    mem = int(re.search(r'MemAvailable:\s+(\d+)',Path('/proc/meminfo').read_text())[1])
    return dict(t=time.monotonic(), busy=sum(cpu[i] for i in (0,1,2,5,6))/os.sysconf('SC_CLK_TCK'),
                availableGiB=mem/(1<<20), ioWait=cpu[4]/os.sysconf('SC_CLK_TCK'),
                oom=int(re.search(r'oom_kill (\d+)',Path('/proc/vmstat').read_text())[1]))

def limits(s):
    require(s['availableGiB']>=3 and s['oom']==oom,'host memory reserve')
    require(shutil.disk_usage(base).free>32*GiB and shutil.disk_usage(repo).free>4*GiB,'disk reserve')

def admit(rank):
    mount()
    start=time.monotonic()
    stable=None
    prev=sample()
    while True:
        time.sleep(3)
        cur=sample()
        limits(cur)
        busy=(cur['busy']-prev['busy'])/(cur['t']-prev['t'])
        if cur['availableGiB'] < (15 if rank else 12) or busy>1.0:
            stable=None
        else:
            if stable is None: stable=prev['t']
            if cur['t']-stable >= (90 if rank else 6):
                return cur['t']-start
        prev=cur

def validate_corpus(data):
    h=hashlib.sha256()
    files=sorted(data.rglob('*.als'))
    for f in files:
        h.update(str(f.relative_to(data)).encode()+b'\x00'+f.read_bytes()+b'\xff')
    require(len(files)==66080 and h.hexdigest()==cohort['sha256'], 'changed cohort')
    return h.hexdigest()

def rank_check(folder):
    actual=folder/'index.json'
    known=ref/'alloy4fun-augmented'
    def header(f):
        with f.open() as src:
            body=''
            for line in src:
                if line.strip()=='"questions": [':
                    return json.loads(body.rstrip().rstrip(',')+'}')
                body+=line
                require(len(body)<16000,'ranking header')
    old,new=map(header,(known/'index.json',actual))
    for k in ('inputRoot','generatedAt','outputRoot'):
        old.pop(k)
        new.pop(k)
    require(old==new,'ranking summary')
    result=compare(objects(known/'index.json','incorrectNearest'),objects(actual,'incorrectNearest'),42820,'rank')
    for name in ['ast_identical_predicate_pairs.csv','ast_identical_cross_file_comparisons.csv',
                 'canonical_reward_points.csv','incorrect_nearest_zero_distances.csv']:
        require(list(table(known/name))==list(table(folder/name)),name)
    for name in ['default_correct_pool_equivalences.jsonl','default_correct_pool_forms.jsonl']:
        require(all(x==y for x,y in zip(records(known/name),records(folder/name),strict=True)),name)
    require(load(known/'default_correct_pool_counts.json')==load(folder/'default_correct_pool_counts.json'),'pool counts')
    return dict(result,outputSha=digest(actual),referenceZeros=new['summary']['correctPoolCertificateIntegratedEquivalentPairs'],
                rewardRows=new['summary']['rewardSuccesses'])

def verify(folder,engine):
    if engine=='rank':
        phase=re.findall(r'^\[Alloy4FunAugmenter\] (.+) completed in ([\d.]+) s', (folder/'run.log').read_text(),re.M)
        require(len(phase)==7,'missing ranking phases')
        return dict(phases={k:float(v) for k,v in phase},**rank_check(folder))
    job='slot-typing-natural' if engine in ('slotted-egraph-typed','slotted-egraph') else 'egraph_ablation'
    gold=ref/job/engine/'pairs.csv'
    metrics=dict(l.split('=',1) for l in (folder/'metrics.properties').read_text().splitlines() if '=' in l and not l.startswith('#'))
    require(metrics['successes']=='61598' and metrics['failures']=='0' and metrics['logicalProcessors']=='16',engine)
    result=compare(table(gold),table(folder/'pairs.csv'),61598,'arm')
    return dict(result,outputSha=digest(folder/'pairs.csv'),
                **{k:int(v)/1e9 for k,v in metrics.items() if k in ['wallNanos','parseCpuNanos','engineCpuNanos','totalCpuNanos']})

def execute(cmd,folder):
    env={**os.environ,'JAVA_TOOL_OPTIONS':'-Xmx1g -XX:ActiveProcessorCount=16 -Djava.io.tmpdir='+str(base/'tmp')}
    env.pop('_JAVA_OPTIONS',None)
    env.pop('JDK_JAVA_OPTIONS',None)
    done=threading.Event()
    samples=[]
    errors=[]
    def monitor():
        while not done.wait(3):
            try:
                samples.append(sample())
                limits(samples[-1])
            except Exception as ex:
                errors.append(str(ex))
                if proc.poll() is None:
                    proc.terminate()
                return
    start=now()
    with (folder/'run.log').open('xb') as log:
        prev=resource.getrusage(resource.RUSAGE_CHILDREN)
        initial=sample()
        t0=time.monotonic()
        proc=subprocess.Popen(cmd,env=env,cwd=repo,stdout=log,stderr=subprocess.STDOUT)
        thread=threading.Thread(target=monitor,daemon=True)
        thread.start()
        code=proc.wait()
        duration=time.monotonic()-t0
        last=sample()
        finished=resource.getrusage(resource.RUSAGE_CHILDREN)
        done.set()
        thread.join()
    elapsedCPU=(finished.ru_utime-prev.ru_utime)+(finished.ru_stime-prev.ru_stime)
    s=dict(start=start,stop=now(),elapsed=duration,cpu=elapsedCPU,system=finished.ru_stime-prev.ru_stime,
           otherCpu=(last['busy']-initial['busy']-elapsedCPU)/duration,ioWait=(last['ioWait']-initial['ioWait'])/duration,
           minFreeGiB=min(x['availableGiB'] for x in [initial,*samples,last]),status=code,errors=errors)
    save(folder/'samples.json',[initial,*samples,last])
    save(folder/'execution.json',s)
    require(not errors and code==0,(code,errors))
    return s

def main(plan,run):
    schedule=load(plan)
    target=base/run
    target.mkdir()
    mount()
    require(subprocess.check_output(['git','rev-parse','HEAD:classified-data'],cwd=repo,text=True).strip()==cohort['tree'],'corpus tree')
    data=repo/'classified-data'
    libs=load(study/'headline/reproduction/dependencies.json')
    paths=[repo/x['path'] for x in libs]
    require(all(digest(p)==row['sha256'] for p,row in zip(paths,libs,strict=True)),'library digest')
    releases=load(study/'regression.json')['runs']
    for i,k in enumerate('AB'):
        if k in schedule['jars']:
            require(schedule['jars'][k]==releases[i]['jar'],'release digest')
    identity={**schedule,'harness':digest(Path(__file__)),'data':validate_corpus(data),'dependencies':libs,
              'java':subprocess.check_output(['java','-version'],stderr=subprocess.STDOUT,text=True).strip(),
              'reference':digest(study/'regression.json'),'startupProcessors':16,'rankingPool':100,'workers':16}
    save(target/'manifest.json',identity)
    for n,(arm,order) in enumerate(schedule['blocks']):
        for j,side in enumerate(order):
            folder=target/f'{n:02d}-{j}-{arm}-{side}'
            folder.mkdir()
            jar=base/'bin'/(side+'.jar')
            require(digest(jar)==schedule['jars'][side],side)
            profile=schedule.get('profile',False)
            cmd=['java']
            if profile:
                cmd.append('-XX:StartFlightRecording=settings=profile,filename='+str(folder/'graph.jfr')+',dumponexit=true')
            cp=os.pathsep.join(map(str,[jar,*paths]))
            rank=arm=='rank'
            if rank:
                cmd+=['-Xmx12g','-XX:+ExitOnOutOfMemoryError','-cp',cp,'is.fivefivefive.CanDis.Alloy4FunAugmenter',
                      data,folder,'--threads','16','--reward-pool','100']
            else:
                cmd+=['-Xms32m','-Xmx6g','-cp',cp,'is.fivefivefive.CanDis.EGraphAblationStudy',
                      '--input',data,'--output',folder,'--engine',arm,'--threads','16']
            print(now(),folder.name,'admission',flush=True)
            wait=admit(rank)
            if rank:validate_corpus(data)
            print(now(),folder.name,'starting',flush=True)
            result=execute(cmd,folder)
            result.update(block=n,position=j,arm=arm,side=side,wait=wait)
            print(now(),folder.name,'elapsed',round(result['elapsed'],3),flush=True)
            result.update(verify(folder,arm))
            save(folder/'verified.json',result)
            with (target/'rows.jsonl').open('a') as out:
                print(json.dumps(result,sort_keys=True),file=out)
            print(now(),folder.name,'verified',flush=True)
    save(target/'complete.json',dict(finished=now(),sha=digest(target/'rows.jsonl')))

if __name__=='__main__':
    cohort=load(study/'headline/reproduction/cohort.json')
    oom=sample()['oom']
    main(Path(sys.argv[1]),sys.argv[2])
