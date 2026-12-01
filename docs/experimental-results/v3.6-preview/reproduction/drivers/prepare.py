"""Prepare an immutable full five-stage preview run, without launching any experiment."""
import argparse
import datetime
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

kit=Path(__file__).resolve().parent
v35='e618529d7105c8bc0af148062a0972f0f46931e6'
old=Path.home()/'.local/state/acgn-experiments/v3.5-publication-hnGoLAQq/headline/archive-v3.4'
store=Path.home()/'.local/state/acgn-experiments'
hbase='docs/experimental-results/v3.5/headline/'
code=hbase+'reproduction/'
prior=('inputs/references.jsonl.gz','paired-comparisons.jsonl.gz','correct-pool-pairs.jsonl.gz',
       'ablation-distances.csv.gz','ranking-scores.jsonl.gz','run-receipt.json')
drivers=('supervisor.py','run-once.py','replay-controls.py','check-ranking-scores.py','postrun.py')
audits=('audit_common.py','audit_ranking.py','audit_grid.py','audit_natural.py')
exports=('stage_headline.py','classroom_example.py','compare_releases.py')
trees={'classified-data':'7c70211db739ab913d78b030d11d90b58c57df6c',
       'synthetic-data/slot-typing-grid':'2627b069f2e48599dff1d941dfdd771b8027cc37',
       'lib':'a6c234e0069894af84ed0d4d591632d61bd03b0d'}
versions={'is/fivefivefive/CanDis/core/CanonicalDistance.class':b'typed-fast-distance-v49-guarded-co-scopes',
 'is/fivefivefive/CanDis/metric/QuotientRepairDistance.class':b'certified-fast-rewrite-repair-distance-v33-guarded-co-scopes',
 'is/fivefivefive/CanDis/CanonicalAlloyPipeline.class':b'canonical-alloy-pipeline-v42-guarded-image-membership'}

def require(test, message):
    if not test:
        raise ValueError(message)

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def dump(path,value):
    path.write_text(json.dumps(value,indent=2,sort_keys=True)+'\n')

def git(repo,*args):
    return subprocess.check_output(['git','-C',repo,*args])

def historic_blob(repo,path):
    return git(repo,'show',v35+':'+path)

def check_inputs(repo,history):
    for name,value in trees.items():
        require(git(repo,'rev-parse','HEAD:'+name).decode().strip()==value,'Wrong tree: '+name)
    listing=json.loads(historic_blob(repo,code+'historical-inputs.json'))['sha256']
    for name,value in listing.items():
        require(sha(history/name)==value,'Historical input differs: '+name)
    registered=dict(line.split('  ',1)[::-1] for line in historic_blob(repo,hbase+'HEADLINE-SHA256SUMS').decode().splitlines())
    digests={}
    for name in prior:
        digest=hashlib.sha256(historic_blob(repo,hbase+name)).hexdigest()
        require(registered[name]==digest, 'Unsealed v3.5 input '+name)
        digests[name]=digest
    return listing,digests

def check_resources(repo):
    available=next(int(s.split()[1])*1024 for s in Path('/proc/meminfo').read_text().splitlines() if s.startswith('MemAvailable:'))
    out={'at':now(),'hostMemAvailableGiB':round(available/2**30,3),'runFreeGiB':round(shutil.disk_usage(store).free/2**30,3),
      'sourceFreeGiB':round(shutil.disk_usage(repo).free/2**30,3)}
    out['launchResourcesMet']=available >=18*2**30 and out['runFreeGiB']>=32 and out['sourceFreeGiB']>=10
    return out

def prepare(args):
    repo=args.source.resolve()
    history=args.history.resolve()
    listing,v35inputs=check_inputs(repo,history)
    env=check_resources(repo)
    info={'inputCheck':'VERIFIED','datasetTrees':trees,'registeredHistoryFiles':len(listing),'v35Inputs':v35inputs,'resources':env}
    if args.check_inputs:
        print(json.dumps(info,indent=2))
        return
    commit=args.commit or ''
    jar=args.jar.resolve() if args.jar else None
    require(re.fullmatch(r'[0-9a-f]{40}',commit) and git(repo,'rev-parse','HEAD').decode().strip()==commit and commit!=v35,'Full immutable candidate commit required')
    require(not git(repo,'status','--porcelain','--untracked-files=all'),'Dirty producer checkout')
    require(jar and args.sha256 and sha(jar)==args.sha256,'Wrong candidate JAR or digest')
    with zipfile.ZipFile(jar) as z:
        for name,version in versions.items():
            require(version in z.read(name),'Unexpected metric/pipeline version: '+name)
    require(args.output,'Fresh experiment output directory required')
    dest=args.output.resolve()
    require(store in dest.parents and not dest.exists(), 'Output must be a new dedicated experiment directory')
    dest.mkdir()
    (dest/'source').symlink_to(repo,target_is_directory=True)
    shutil.copyfile(jar,dest/'acgn-experiments.jar')
    h=dest/'headline'
    for d in ('preflight','export','verification','archive-v3.5/inputs','archive-v3.4'):
        (h/d).mkdir(parents=True,exist_ok=True)
    for name in ('docs','scripts'):
        shutil.copytree(history/name,h/'archive-v3.4'/name,ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
    for name in ('classified-data','synthetic-data','lib'):
        (h/'archive-v3.4'/name).symlink_to(repo/name,target_is_directory=True)
    for name in listing:
        require(sha(h/'archive-v3.4'/name)==listing[name],'Copied archive differs: '+name)
    for name in prior:
        (h/'archive-v3.5'/name).write_bytes(historic_blob(repo,hbase+name))
    dump(h/'preflight/v35-inputs.json',v35inputs)
    for n in drivers:
        (h/n).write_bytes(historic_blob(repo,code+n))
    for n in audits:
        (h/'verification'/n).write_bytes(historic_blob(repo,code+n))
    for n in exports:
        (h/'export'/n).write_bytes(historic_blob(repo,code+n))
    (h/'export/verify_headline.py').write_bytes(historic_blob(repo,hbase+'verify_headline.py'))
    for n in ('historical-inputs.json','independent-checks.json'):
        (h/'preflight'/n).write_bytes(historic_blob(repo,code+n))
    plan=json.loads(historic_blob(repo,code+'plan.json'))
    plan.update(schema='acgn-v36-preview-five-stage-schedule-v1',edition='v3.6-preview',
                separateExhaustiveNativeRankingReplay=False, priorScalarComparison='v3.5')
    dump(h/'preflight/plan.json',plan)
    for n in ('start.sh','launch-service.sh','compare_v35.py'):
        shutil.copy2(kit/n,h/n)
    (h/'preflight/candidate.commit').write_text(commit+'\n')
    (h/'preflight/candidate.jar.sha256').write_text(args.sha256+'\n')
    inputs=(*drivers,'start.sh','launch-service.sh','compare_v35.py',
        *('export/'+n for n in (*exports,'verify_headline.py')),
        *('preflight/'+n for n in ('plan.json','v35-inputs.json','candidate.commit','candidate.jar.sha256')))
    dump(h/'preflight/driver-hashes.json',{n:sha(h/n) for n in inputs})
    info.update(commit=commit,jarSha256=args.sha256,headSource=str(repo),edition='v3.6-preview',v35ArchiveCommit=v35,
        separateExhaustiveNativeRankingReplay=False,runDirectory=str(dest),preparedAt=now())
    dump(h/'preflight/prepare.json',info)
    print(json.dumps(info,indent=2))

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--source',type=Path,required=True)
    p.add_argument('--history',type=Path,default=old)
    p.add_argument('--commit')
    p.add_argument('--jar',type=Path)
    p.add_argument('--sha256')
    p.add_argument('--output',type=Path)
    p.add_argument('--check-inputs',action='store_true')
    prepare(p.parse_args())
