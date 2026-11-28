import csv,gzip,hashlib,json,subprocess
from pathlib import Path
D=Path(__file__).resolve().parent;Q=D.parents[1];R=Q/'source';A=R/'docs/experimental-results';W=Q.parent/'all-ranking-traces-zHOYRIEP'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
current=Q/'run/artifacts/build/acgn-experiments.jar';cp=str(current)+':'+str(R/'lib/*')
data=R/'classified-data';target='kodkod.engine.fol2sat.NestedSet';translator='kodkod.engine.fol2sat.FOL2BoolTranslator'
r={}
jobs=[line.split('\t') for line in (W/'cohort/jobs/shard-0000.tsv').read_text().splitlines()[:1]]
with (A/'exhaustive-ranking-replay/previously-matched-program-changes.csv').open() as f:x=next(csv.DictReader(f))
jobs.append(['paid',x['submission'],x['sourcePredicate'],x['sourceSha256'],x['reference'],x['referencePredicate'],x['referenceSha256'],x['distance']])
def run(tag,main,params):
    log=D/(tag+'-loads.log');o=D/(tag+'-evidence.json');e=D/(tag+'-stderr.log')
    with o.open('wb') as out,e.open('wb') as err:subprocess.run(['nice','-n','15','java','-Xmx450m','-XX:ActiveProcessorCount=2','-Xlog:class+load=info:file='+str(log),'-cp',str(D/'classes')+':'+cp,main,*map(str,params)],stdout=out,stderr=err,check=True)
    loaded=[i.split('class,load] ')[1].split(' source:',1)[0] for i in log.read_text().splitlines() if 'class,load]' in i and ' source:' in i]
    return dict(loadedClasses=len(loaded),containsNestedSet=target in loaded,containsFOL2BoolTranslator=translator in loaded,loadedKodkodEngineClasses=[v for v in loaded if v.startswith('kodkod.engine.')],classLoadingSha256=sha(log),programOutputSha256=sha(o),stderrSha256=sha(e))
(D/'classes').mkdir(exist_ok=True)
src=A/'exhaustive-ranking-replay/reproduce/repaired-audit/EmitNativePrograms.java'
subprocess.run(['javac','--release','17','-cp',cp,'-d',D/'classes',src],check=True)
for tag,job in zip(['flat','temporal'],jobs):
    obs=run(tag,'is.fivefivefive.CanDis.EmitNativePrograms',[data,*job[1:7]]);e=json.loads((D/(tag+'-evidence.json')).read_bytes())
    field='Actions' if tag=='flat' else 'Blocks';f=e['fast'+field];c=e['certified'+field]
    if field=='Blocks':f=[[b['component'],b['effect']] for b in f];c=[[b['component'],b['effect']] for b in c]
    assert f==c and e['reason']=='CHECKED_NATIVE_ACTIONS_EQUAL' and e['diagnostic']['fast']['distance']==e['diagnostic']['certified']['distance']==int(job[7])
    assert not obs['containsNestedSet'] and not obs['containsFOL2BoolTranslator']
    r[tag]=dict(**obs,endpoints=job[1:7],equalProgram=True,score=int(job[7]),count=len(f))
obs=run('positive','is.fivefivefive.ACGN.learn.RewarderConcurrencyTest',[])
assert obs['containsNestedSet'] and obs['containsFOL2BoolTranslator']
r['positive']=obs
(D/'dynamic.json').write_text(json.dumps(dict(jarSha256=sha(current),driverSha256=sha(src),observations=r),indent=2)+'\n')
print([(k,v['containsNestedSet'],v['containsFOL2BoolTranslator']) for k,v in r.items()])
