"""Run the original augmenter or serial, disjoint question sets with the same roster."""
import sys,subprocess,json,os,datetime,hashlib
from pathlib import Path
from settings import HERE, REPO, BULK, memory_available, GIB, sha
from merge import merge
def read(f):return json.loads(f.read_bytes())
def write(f,obj):
 with f.open('x') as sink:json.dump(obj,sink,sort_keys=True,indent=2);sink.write('\n')
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def main(template):
 assert __debug__ and template[-4:]==['--threads','16','--reward-pool','100'] and template[1]=='-Xmx12g'
 data,out=map(Path,template[-6:-4])
 art=out.parent
 assert data==REPO/'classified-data' and out==BULK/'artifacts/alloy4fun-augmented'
 cfg=read(HERE/'preflight/plan.json')['rankingSchedule']
 m=read(art/'run-manifest.json')
 assert {k:m['dataset'][k] for k in ('sha256','fileCount','byteCount')}=={k:read(HERE/'preflight/cohort.json')[k] for k in ('sha256','fileCount','byteCount')}
 full=sum(cfg['groups'],[])
 assert sorted(d.name for d in data.iterdir())==full
 free=memory_available()/GIB
 import time
 ready=None
 while True:
  if free<cfg['monolithicAvailableGiB']:
   ready=None
  elif ready is None:
   ready=time.monotonic()
  elif time.monotonic()-ready>=cfg['stableSeconds']:
   break
  print(now(),'Waiting for sustained full ranking memory budget',free,flush=True)
  time.sleep(15)
  free=memory_available()/GIB
 split=False
 groups=cfg['groups'] if split else [full]
 todo=[];paths=[]
 base=HERE/'work/ranking-inputs'
 outputs=BULK/'ranking-parts'
 if split:base.mkdir();outputs.mkdir()
 for i,g in enumerate(groups):
  c=template.copy()
  if split:
   src=base/str(i)/'classified-data'
   dst=outputs/str(i)
   for d in g:
    for f in (data/d).rglob('*.als'):
     dest=src/f.relative_to(data)
     dest.parent.mkdir(parents=True,exist_ok=True)
     os.link(f,dest)
   paths.append(dst)
   c[1]='-Xmx'+cfg['partitionHeap']
   c[-6:-4]=[str(src),str(dst)]
  todo.append(c)
 h=hashlib.sha256();count=0
 for c in todo:
  root=Path(c[-6])
  for f in sorted(root.rglob('*.als')):
   p=f.relative_to(root)
   assert f.samefile(data/p)
   h.update(str(p).encode()+b'\0'+f.read_bytes()+b'\xff'); count+=1
 assert count==66080 and h.hexdigest()==m['dataset']['sha256']
 record=dict(start=now(),runId=m['runId'],initialMemoryGiB=free,split=split,groups=groups,commands=todo,files=count,sourceSha256=h.hexdigest(),stages=[])
 write(BULK/'scheduled-rankings.json',record)
 for i,c in enumerate(todo):
  start=now()
  print(start,groups[i],c,flush=True)
  subprocess.run(c,check=True)
  record['stages'].append(dict(start=start,end=now(),indexSha256=sha(Path(c[-5])/'index.json')))
 if split:
  merge(REPO,paths,out)
  record['mergeSha256']=sha(out/'merge-receipt.json')
  with (out/'summary.md').open('x') as f:
   f.write('# Complete reference rankings\n\nAll 66,080 source files ran in disjoint question sets. The full-cohort means are computed from the merged row ledger in five-stage-headlines.json.\n')
   for g,path in zip(groups,paths):
    f.write('\n## '+', '.join(g)+'\n\n'+(path/'summary.md').read_text()+'\n')
 record['end']=now()
 write(art/'ranking-schedule.json',record)
if __name__=='__main__':main(sys.argv[1:])
