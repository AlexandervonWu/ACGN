"""Isolated preflight of the corrected candidate against exact pre-repair projected scalar scores and enrolled selectors."""
import argparse, collections, concurrent.futures, csv, gzip, hashlib, itertools, json, os, subprocess, sys
from pathlib import Path
BASE=Path(__file__).resolve().parent
H=BASE.parent/'v3.7-full-projected-20261208T025839Z'
N=H/'native';WORK=N/'run';PLAN=BASE/'selection'
SOURCE=Path(os.environ.get('ACGN_HISTORY_REPO', BASE.parents[4])).resolve()
sys.path.insert(0,str(N/'checks'))
from registry import inspect,select
from verify_results import check_native,SerializedNumber,check_programs
def read(p):return json.loads(p.read_bytes())
def require(ok,msg):
    if not ok:raise ValueError(msg)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def write(p,data):p.write_text(json.dumps(data,sort_keys=True,indent=2)+'\n')
def jsonrows(p):
    with gzip.open(p,'rt') as f:yield from map(json.loads,f)
def hashtext(s):return hashlib.sha256(s.encode()).hexdigest()
def prepare():
    PLAN.mkdir(exist_ok=False)
    meta,orig=inspect(WORK,plans=False);digest,reg,_=select(WORK/'runner-identity.json')
    require(reg['uuid']=='2498db0f-81a0-4ab5-aafd-0202f85a62fc' and reg['commit']=='4c472e5b4b7e58bc9a10dcf69fb8d039902598aa','Wrong projected inputs')
    held={}
    with (BASE/'held-out.tsv').open() as f:
        for fields in csv.reader(f,delimiter='\t'):
            shard,n,*fields=fields;key=(shard,int(n));require(key not in held,'Duplicate held-out key');held[key]=fields[:8]
    require(len(held)==169,'Held-out study changed')
    ref={(r['source'],r['predicate']):r for r in csv.DictReader((WORK/'cohort/reference-catalog.tsv').open(),delimiter='\t')}
    by_id={int(r['referenceId']):r for r in ref.values()}
    changes=H/'comparison/v3.6-to-v3.7/ranking-score-changes.jsonl.gz'
    strata={}
    for path,ds in jsonrows(changes):
        for i,a,b,c in ds:
            r=by_id[i];require(b==c and a!=b,'Invalid scalar delta')
            # Three comparison dimensions: exercise/pool, magnitude and sign, final score range.
            key=(r['questionSet'],r['invariantId'],max(-8,min(8,b-a)),min(4,b//10))
            token=hashtext(path+'\t'+str(i));old=strata.get(key)
            if old is None or token<old[0]:strata[key]=(token,path,i,b)
    groups=collections.defaultdict(list)
    for k,v in sorted(strata.items(),key=lambda kv:kv[1][0]):groups[k[:2]].append(v)
    chosen=list(itertools.islice((v for row in itertools.zip_longest(*(groups[k] for k in sorted(groups))) for v in row if v),650))
    changed={(p,i):s for _,p,i,s in chosen};original_plans=read(WORK/'plans/manifest.json')
    cache={};counts=collections.Counter(); found=set();source_keys=collections.defaultdict(dict)
    for spec in meta['shards']:
        shard=spec['id'];inp=WORK/'cohort'/spec['path'];plan=WORK/'plans'/(shard+'.tsv')
        require(sha(inp)==spec['sha256'] and sha(plan)==original_plans[shard],'Unbound selector or execution plan')
        inputs=inp.read_bytes().splitlines()
        spread={0,spec['rows']//2,spec['rows']-1}
        for line in plan.read_bytes().splitlines():
            raw,token=line.rsplit(b'\t',1);i=int(token);require(raw==inputs[i],'Selector differs from prior enrolled ordinal')
            cells=raw.decode().split('\t');rid=int(ref[(cells[4],cells[5])]['referenceId'])
            info=[]
            if shard=='shard-1017':info.append('complete-1017')
            elif i in spread:info.append('all-shard-spread')
            key=(shard,i);ck=(cells[1],rid)
            if key in held:require(cells==held[key],'Stratified case moved');info.append('unused-binder-strata')
            if ck in changed:require(int(cells[7])==changed[ck],'Changed-score stratum differs');info.append('changed-v36-score');found.add(ck)
            if not info:continue
            require(len(cells)==8 and key not in cache,'Unequal measured arms or duplicate selector');cache[key]=(cells,info);counts.update(info)
            source_keys[cells[1]][rid]=int(cells[7])
    require(found==changed.keys() and counts['unused-binder-strata']==len(held) and counts['complete-1017']==1702 and
            len({s for s,i in cache})==1059 and all(('shard-1017',i) in cache for i in (81,173,587,679,1139,1553)),'Incomplete diagnostic cohort')
    ledger=H/'headline/compact/ranking-scores.jsonl.gz'
    seen=set()
    for path,ids,fast,cert in jsonrows(ledger):
        if path not in source_keys:continue
        require(path not in seen and fast==cert,'Invalid frozen score'); seen.add(path)
        values=dict(zip(ids,fast,strict=True));require(all(values[rid]==score for rid,score in source_keys[path].items()),'Scalar ledger differs from raw native inputs')
    require(seen==source_keys.keys(),'Incomplete independently checked scalar selectors')
    # Copy the original plan order; new local column numbers map back to each original (shard,ordinal).
    lanes=[[] for _ in range(6)];index=[]
    for j,((s,i),(row,tags)) in enumerate(cache.items()):
        lane=0 if s=='shard-1017' else 1+int(s[-4:])%5
        pos=len(lanes[lane]);lanes[lane].append('\t'.join([*row,str(pos)]));index.append([lane,pos,s,i,tags])
    for ix,row in enumerate(lanes):(PLAN/f'input-{ix}.tsv').write_text('\n'.join(row)+'\n')
    with gzip.open(PLAN/'original-ordinals.jsonl.gz','wt') as f:
        for obj in index:print(json.dumps(obj,separators=(',',':')),file=f)
    reg=dict(status='PLANNED_DIAGNOSTIC_ONLY',orderedQ2Sha256=sha(ledger),projectedRunnerIdentitySha256=digest,sourceControlSha256=sha(Path(__file__)),
       v36RankingDifferencesSha256=sha(changes),heldOutSelectorSha256=sha(BASE/'held-out.tsv'),projectedCommit=reg['commit'],coveredShards=1059,positiveSelectors=len(cache),selectCounts=counts,
       planDigests={p.name:sha(p) for p in PLAN.iterdir()},officialResultImport=False)
    write(PLAN/'registration.json',reg);print(json.dumps(reg))
def run(args):
    reg=read(PLAN/'registration.json')
    require(reg['sourceControlSha256']==sha(Path(__file__)) and all(sha(PLAN/n)==v for n,v in reg['planDigests'].items()),'Diagnostic registration changed')
    require(args.jar.is_file() and sha(args.jar)==args.sha and args.sha!=read(WORK/'runner-identity.json')['engine']['jarSha256'] and args.commit!=reg['projectedCommit'] and subprocess.check_output(['git','-C',SOURCE,'rev-parse','HEAD'],text=True).strip()==args.commit and not subprocess.check_output(['git','-C',SOURCE,'status','--porcelain','--untracked-files=all']),'Wrong corrected JAR/source')
    _,ident=inspect(WORK,plans=False);out=args.output;out.mkdir(exist_ok=False);(out/'inflight').mkdir();(out/'incidents').mkdir()
    cp=os.pathsep.join(map(str,[WORK/'runner-classes',args.jar.resolve(),WORK/'original-inputs/lib/*']))
    cmd=['java','-Xms160m','-Xmx400m','-XX:+UseParallelGC','-XX:ParallelGCThreads=1','-XX:ActiveProcessorCount=1','-XX:+ExitOnOutOfMemoryError','-cp',cp,
         'is.fivefivefive.CanDis.ExhaustiveNativeReplay',str(WORK/'original-inputs/classified-data'),str(out),'2']
    def worker(i):
        proc=subprocess.run(cmd,input=f'diag-{i}\t{PLAN}/input-{i}.tsv\t0\n',text=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
        (out/f'worker-{i}.log').write_text(proc.stderr);require(proc.returncode==0,'Diagnostic JVM failed')
        return json.loads(proc.stdout)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:stats=list(pool.map(worker,range(6)))
    selectors={(j,pos):(s,n,tags) for j,pos,s,n,tags in jsonrows(PLAN/'original-ordinals.jsonl.gz')}
    status=collections.Counter();modes=collections.Counter();by_group=collections.defaultdict(collections.Counter);counts=collections.Counter();bad=[];old_cases={}
    for i in range(6):
        p=out/'inflight'/f'diag-{i}.jsonl'
        with p.open() as f,(PLAN/f'input-{i}.tsv').open() as inp:
            for pos,(r,raw) in enumerate(zip(map(json.loads,f),csv.reader(inp,delimiter='\t'),strict=True)):
                s,n,tags=selectors[i,pos];expected=int(raw[7])
                require(r['ordinal']==pos and r['expected']==expected and all(r[k]==raw[ix] for ix,k in ((0,'kind'),(1,'left'),(2,'leftPredicate'),(4,'right'),(5,'rightPredicate'))),'Output identity differs from expected')
                good=check_native(r,expected) and r['checked'] is True
                status[r['status']]+=1;counts['checked']+=good
                for tag in tags:by_group[tag][r['status']]+=1
                if good:
                    modes[r['sequenceKind']]+=1
                    if r['sequenceKind']=='TEMPORAL_BLOCK_EFFECTS':
                        witness=out/'temporal-witnesses'/f'diag-{i}'/(str(pos)+'.json.gz')
                        require(sha(witness)==r['temporalWitnessSha256'],'Temporal capture hash mismatch')
                        with gzip.open(witness,'rt') as w:check_programs(json.load(w,parse_float=SerializedNumber),r)
                else:bad.append(dict(shard=s,ordinal=n,reason=r['reason'],status=r['status'],expected=expected,fast=r.get('fastDistance'),certified=r.get('certifiedDistance')))
                if s=='shard-1017' and n in (81,173,587,679,1139,1553):old_cases[n]=r
    count=sum(status.values()); require(count==len(selectors)==reg['positiveSelectors'] and len(old_cases)==6,'Incomplete diagnostic run')
    result=dict(status='FAILED_DIAGNOSTIC' if bad else 'VERIFIED_DIAGNOSTIC',officialRows=0,commit=args.commit,jarSha256=args.sha,
       registrationSha256=sha(PLAN/'registration.json'),checked=counts['checked'],rows=count,shardsRepresented=1059,withinCandidateModes=modes,
       byStage=by_group,statusCounts=status,failures=bad,knownOriginalCases=old_cases,measurements=stats,resultSha256={p.name:sha(p) for p in (out/'inflight').glob('*.jsonl')})
    write(out/'summary.json',result);print(json.dumps({k:result[k] for k in ('status','rows','checked','shardsRepresented','statusCounts','failures')}));require(not bad,'Observed diagnostic failures')
if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__);sp=ap.add_subparsers(dest='act',required=True);sp.add_parser('prepare')
    r=sp.add_parser('run');r.add_argument('commit');r.add_argument('jar',type=Path);r.add_argument('sha');r.add_argument('output',type=Path);r.add_argument('--workers',type=int,choices=range(1,7),default=4)
    args=ap.parse_args();prepare() if args.act=='prepare' else run(args)
