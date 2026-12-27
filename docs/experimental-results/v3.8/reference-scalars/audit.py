"""Measure both structural distances on every current reference pair after the full native audit."""
import collections
from datetime import datetime,timezone
import fcntl
import gzip
import json
import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import time
from verify import ROOT,DATASET,read,check,sha,digest,pack,cohort,recount
OFFICIAL=ROOT.parent/'v3.8-resume'
REPO=Path(os.environ.get('ACGN_HISTORY_REPO', ROOT.parents[3])).resolve()
MOUNT=Path(os.environ.get('ACGN_HISTORY_MOUNT', REPO.parent/'storage')).resolve()
BULK=MOUNT/'experiments'/ROOT.name
NEW_HEAD=OFFICIAL/'headline/compact'
MAX_WORKERS=10
BUDGETS=((650,16),(1200,4),(2100,2))
ENV=dict(os.environ,PATH='/usr/bin:/bin')
for key in ('JAVA_TOOL_OPTIONS','_JAVA_OPTIONS','JDK_JAVA_OPTIONS','CLASSPATH'): ENV.pop(key,None)
GIB=1024**3

def now():
    return datetime.now(timezone.utc).isoformat()

def write(path,obj):
    data=(json.dumps(obj,indent=2,sort_keys=True)+'\n').encode()
    if path.exists():
        check(path.read_bytes()==data,'Conflicting receipt '+str(path))
    else:
        with path.open('xb') as f:f.write(data)

def status(stage,**fields):
    value=dict(stage=stage,at=now(),**fields)
    tmp=ROOT/'progress.tmp'
    tmp.write_text(json.dumps(value,indent=2)+'\n')
    tmp.replace(ROOT/'progress.json')
    print(json.dumps(value),flush=True)

def available():
    return int(next(s for s in Path('/proc/meminfo').read_text().splitlines() if s.startswith('MemAvailable:')).split()[1])*1024/GIB

def mount():
    dev=subprocess.check_output(['findmnt','-n','-o','UUID,FSTYPE,TARGET','--target',BULK],text=True).split()
    check(dev==['0DFB11BC0DFB11BC','ntfs3',str(MOUNT)] and BULK.resolve()==BULK,
          'External storage identity changed')
    check(shutil.disk_usage(BULK).free>=32*GIB and shutil.disk_usage(ROOT).free>=10*GIB,'Insufficient disk reserve')

def validate(commit,jar):
    mount()
    frozen=read(OFFICIAL/'sealed.json')
    check(frozen['commit']==commit and frozen['jarSha256']==jar==sha(OFFICIAL/'acgn-experiments.jar'),
          'Unregistered v3.8 producer')
    check(frozen['cohort']['sha256']==DATASET and all(sha(OFFICIAL/n)==d for n,d in frozen['files'].items()),'Official run changed')
    check(set(read(ROOT/'control.json'))=={'PoolScalars.java','audit.py','verify.py','launch.sh'},'Missing control file')
    check(all(sha(ROOT/n)==h for n,h in read(ROOT/'control.json').items()),'Scalar checker or supervisor changed')
    return frozen

def wait_for_official(commit,jar):
    pin=validate(commit,jar)
    while True:
        path=OFFICIAL/'launch-events.jsonl'
        events=[json.loads(x) for x in path.read_text().splitlines() if x] if path.exists() else []
        last=events[-1]['stage'] if events else 'AWAITING_FIVE_STAGE_START'
        check(last!='orchestration_stopped' and not (OFFICIAL/'headline/stopped.json').exists(),'Official run stopped')
        if last=='verified_current_native_census':
            final=read(OFFICIAL/'native/final-results.json')
            check(events[-1]['finalSha256']==sha(OFFICIAL/'native/final-results.json') and final['rows']==events[-1]['rows']==final['orderedWitnesses']>0 and
                  final['status']=='VERIFIED' and final['nonconforming']==0 and final['nativeRunId']==pin['nativeRunId']
                  and final['commit']==commit and final['jarSha256']==jar,'Missing full native receipt')
            break
        status('WAITING',official=last)
        time.sleep(30)

def prepare(commit,jar):
    validate(commit,jar)
    check(not (ROOT/'identity.json').exists() and not any(BULK.iterdir()),'Choose fresh reference destinations')
    check(subprocess.check_output(['git','-C',REPO,'rev-parse','HEAD'],text=True).strip()==commit and
          not subprocess.check_output(['git','-C',REPO,'status','--porcelain','--untracked-files=all']),'Measured checkout changed')
    final=read(OFFICIAL/'native/final-results.json')
    catalog=OFFICIAL/'native/cohort/reference-catalog.tsv'
    meta=read(OFFICIAL/'native/cohort/manifest.json')
    check(sha(catalog)==meta['supportingFiles']['reference-catalog.tsv'] and meta['rows']==final['rows']
          and meta['measuredRunId']==final['headlineRunId'] and meta['measuredCommit']==commit,'Different current catalog')
    shutil.copyfile(catalog,ROOT/'reference-catalog.tsv')
    shards,decisions,groups=cohort(REPO,NEW_HEAD)
    check(len(decisions)==final['referencePairs'] and len(groups)==final['references'],'Different reference population')
    lib=OFFICIAL/'headline/runtime'
    dependencies=read(OFFICIAL/'headline/preflight/dependencies.json')
    check(all(sha(lib/d['path'])==sha(REPO/d['path'])==d['sha256'] for d in dependencies),'Runtime drift')
    receipt=read(NEW_HEAD/'run-receipt.json')
    check(receipt['git']==dict(commit=commit,dirty=False) and receipt['status']=='complete'
          and receipt['experimentJar']['sha256']==jar==sha(OFFICIAL/'acgn-experiments.jar') and
          receipt['dataset']['sha256']==DATASET and receipt['runId']==final['headlineRunId']
          and receipt['manifestSha256']==final['headlineManifestSha256'],'Incorrect current headline')
    check({d['path']:d['sha256'] for d in receipt['dependencies']}=={d['path']:d['sha256'] for d in dependencies},'Dependency mismatch')
    engine=dict(commit=commit,jar=jar,receipt=sha(NEW_HEAD/'run-receipt.json'),runId=receipt['runId'],
                decisions=sha(NEW_HEAD/'correct-pool-pairs.jsonl.gz'),parity=sha(NEW_HEAD/'ranking-score-parity.json'))
    out=ROOT/'v3.8/classes'
    out.mkdir(parents=True)
    (BULK/'v3.8').mkdir()
    deps=os.pathsep.join([str(OFFICIAL/'acgn-experiments.jar'),*(str(lib/d['path']) for d in dependencies)])
    subprocess.run(['javac','-J-Xmx256m','--release','17','-encoding','UTF-8','-proc:none','-cp',deps,'-d',out,ROOT/'PoolScalars.java'],env=ENV,check=True)
    classes={f.relative_to(out).as_posix():sha(f) for f in out.rglob('*.class')}
    check(len(classes)==4,'Unexpected scalar worker classes')
    cp=str(out)+os.pathsep+deps
    jobs=BULK/'jobs'
    jobs.mkdir()
    for name,rows in shards.items():(jobs/(name+'.tsv')).write_bytes(pack(rows))
    identity=dict(engine=engine,inputs={name:digest(pack(rows)) for name,rows in shards.items()},driver=sha(ROOT/'PoolScalars.java'),catalog=sha(ROOT/'reference-catalog.tsv'),
                  verifier=sha(ROOT/'verify.py'),supervisor=sha(ROOT/'audit.py'),control=sha(ROOT/'control.json'),
                  classes=classes,dependencies=dependencies,budgetsMiBAndCache=BUDGETS,maxWorkers=MAX_WORKERS,started=now(),
                  launchInvocation=os.environ.get('INVOCATION_ID'),
                  nativeReceiptSha256=sha(OFFICIAL/'native/final-results.json'))
    write(ROOT/'identity.json',identity)
    return shards,cp,identity,decisions

def close(proc):
    if proc.poll() is None:
        proc.stdin.close()
        try:proc.wait(timeout=3)
        except subprocess.TimeoutExpired:
            proc.terminate()
            try:proc.wait(timeout=5)
            except subprocess.TimeoutExpired:proc.kill();proc.wait()
    proc.stdout.close()

def run(version,shards,classpath,identity,decisions):
    output=BULK/version
    sealed=sha(ROOT/'identity.json')
    # Split expensive temporal and declaration-heavy exercises across JVMs, preserving every original pair's orientation.
    todo=collections.deque(sorted(shards,key=lambda name:(-len(shards[name]),name)))
    workers={}
    active={}
    receipts={}
    attempts=collections.Counter()
    completed=0
    last_update=last_launch=last_retire=0
    active_log=(ROOT/version/'workers.log').open('a')
    def dispatch(worker):
        nonlocal last_launch
        name=todo[0]
        idx=attempts[name]
        heap,cache=BUDGETS[idx]
        if worker is None:
            if time.monotonic()-last_launch<1.0 or available()<8.5+heap/1024:return False
            command=['java','-Xms120m',f'-Xmx{heap}m',f'-Dacgn.pool.cache={cache}','-XX:+UseParallelGC','-XX:ParallelGCThreads=1',
                     '-XX:ActiveProcessorCount=1','-XX:+ExitOnOutOfMemoryError','-cp',classpath,
                     'is.fivefivefive.CanDis.PoolScalars',str(REPO/'classified-data'),str(ROOT/'reference-catalog.tsv')]
            worker=subprocess.Popen(command,env=ENV,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=active_log,text=True,bufsize=1)
            workers[worker]=idx
            last_launch=time.monotonic()
        elif workers[worker]!=idx or available()<8:
            close(worker)
            del workers[worker]
            return False
        source=BULK/'jobs'/(name+'.tsv')
        check(sha(source)==identity['inputs'][name],'Changed scalar input')
        path=output/(name+'.'+str(time.time_ns())+'.pending')
        active[worker]=(todo.popleft(),path,now())
        worker.stdin.write(str(source)+'\t'+str(path)+'\n')
        worker.stdin.flush()
        return True
    try:
        while todo or active:
            elapsed=time.monotonic()
            if elapsed-last_update>15:
                mount()
                status('MEASURING',version=version,completeShards=len(receipts),rows=completed,total=len(decisions),
                       workers=len(workers),availableGiB=round(available(),2))
                last_update=elapsed
            if available()<7.0 and active and elapsed-last_retire>3:
                worker=next(reversed(active))
                name,path,stamp=active.pop(worker)
                worker.terminate()
                close(worker)
                del workers[worker]
                todo.appendleft(name)
                last_retire=elapsed
                print(now(),'Retiring scalar worker on host memory pressure',version,name,flush=True)
                continue
            if todo and len(workers)<MAX_WORKERS:dispatch(None)
            if not active:
                time.sleep(1)
                continue
            wait={worker.stdout:worker for worker in active}
            ready,_,_=select.select(list(wait),[],[],1)
            for stream in ready:
                worker=wait[stream]
                name,path,stamp=active.pop(worker)
                ack=stream.readline().strip()
                if not ack:
                    close(worker)
                    del workers[worker]
                    attempts[name]+=1
                    check(attempts[name]<len(BUDGETS),'Repeated scalar worker failure '+version+' '+name)
                    todo.appendleft(name)
                    print(now(),'Repeating complete shard with higher heap',version,name,flush=True)
                    continue
                rows=shards[name]
                check(ack==str(len(rows)),'Partial shard acknowledgment')
                data=path.read_bytes()
                records=[tuple(map(int,line.split())) for line in data.splitlines()]
                check(len(records)==len(rows) and all(len(r)==4 and r[:2]==expected and min(r[2:])>=0
                     for r,expected in zip(records,rows,strict=True)) and data==pack(records),'Different scalar output')
                for a,b,fast,cert in records:
                    check(fast==cert and (fast==0)==decisions[a,b],f'Pool discrepancy {name} {a} {b} Fast={fast} Certified={cert} structuralZero={decisions[a,b]}')
                dest=output/(name+'.tsv')
                path.rename(dest)
                rec=dict(identity=sealed,shard=name,version=version,input=identity['inputs'][name],output=digest(data),
                         rows=len(rows),budgetMiBAndCache=BUDGETS[workers[worker]],started=stamp,ended=now())
                write(dest.with_suffix('.json'),rec)
                receipts[name]=rec
                completed+=len(rows)
                if todo:dispatch(worker)
                else:close(worker);del workers[worker]
    finally:
        for worker in workers:close(worker)
        active_log.close()
    check(len(receipts)==len(shards) and completed==len(decisions),'Incomplete version census')
    return receipts

def merge(shards,receipts):
    write(ROOT/'shard-receipts.json',receipts)
    with (ROOT/'scores.tsv.gz').open('xb') as raw,gzip.GzipFile(filename='',fileobj=raw,mode='wb',mtime=0) as out:
        for name,rows in shards.items():
            blob=(BULK/'v3.8'/(name+'.tsv')).read_bytes()
            check(digest(blob)==receipts[name]['output'],'Changed scalar shard')
            out.write(blob)
    summary=recount(REPO,NEW_HEAD)
    write(ROOT/'summary.json',summary)
    check(summary['status']=='VERIFIED','Within-pool scalar discrepancy')
    subprocess.run([sys.executable,'-B',ROOT/'verify.py','--repo',REPO,'--v38',NEW_HEAD],check=True)
    status('VERIFIED',rows=summary['pairs'],positive=summary['positive'],structuralZeros=summary['structuralZeros'],
           summarySha256=sha(ROOT/'summary.json'))

def main(commit,jar):
    check(os.environ.get('INVOCATION_ID'),'Use launch.sh')
    with (ROOT/'audit.lock').open('a') as lock,(ROOT.parent/'execution.lock').open('a') as global_lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        wait_for_official(commit,jar)
        fcntl.flock(global_lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        while available()<12:
            status('WAITING_FOR_MEMORY',availableGiB=available())
            time.sleep(20)
        shards,cp,identity,decisions=prepare(commit,jar)
        receipts=run('v3.8',shards,cp,identity,decisions)
        validate(commit,jar)
        merge(shards,receipts)

if __name__=='__main__':
    try:main(*sys.argv[1:])
    except Exception as exc:
        status('STOPPED',error=repr(exc))
        raise
