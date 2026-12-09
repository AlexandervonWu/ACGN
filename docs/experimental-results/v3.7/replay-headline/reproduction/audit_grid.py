"""Recount the entire synthetic grid from input hashes, isolated worker outputs and held releases."""
import argparse,csv,json,math,statistics
from collections import Counter,defaultdict
from pathlib import Path
import gzip
from audit_common import require,sha,write
def rows(p):
    with (gzip.open(p, 'rt') if p.suffix == '.gz' else p.open()) as stream:yield from map(json.loads,stream)
def sample(vals):
    if not vals:return {'median':None,'p95':None}
    xs=sorted(vals);return {'median':statistics.median(xs),'p95':xs[math.ceil(.95*len(xs))-1]}
def stats(records):
    output={}
    for arm in ('typed','untyped'):
        arm_rows=[r for r in records if r['arm']==arm];n=len(arm_rows);success=[r for r in arm_rows if r['status']=='SUCCESS']
        output[arm]=dict(predicates=n,successes=len(success),failures=n-len(success),notCompleted=0,successRate=len(success)/n if n else None,
            statuses=dict(Counter(r['status'] for r in arm_rows)),runtimeSecondsSuccessful=sample([r['runtimeSeconds'] for r in success]),engineSecondsSuccessful=sample([r['engineNanos']/1e9 for r in success]))
    return output
def run(repo,art):
    grid=repo/'synthetic-data/slot-typing-grid';source=json.loads((grid/'manifest.json').read_bytes());s=art/'slot-typing-synthetic';m=json.loads((s/'manifest.json').read_bytes())
    expected={}
    for r in source['pairs']:
        p=grid/r['path'];require(sha(p)==r['sha256'],'Changed synthetic file '+str(p))
        for role in ('predicate','reference'):
            for arm in ('typed','untyped'):
                k=(r['path'],r[role],arm);require(k not in expected,'Repeated synthetic selection')
                expected[k]=(r['sha256'],r['family'],r['outerBindingsPerPredicate'],r['outerTypeCount'])
    require(len(expected)==1080 and len(source['pairs'])==270 and source['gridCells']==54,'Incomplete factorial inputs')
    require((m['workers'],m['heap'],m['timeoutSeconds'],m['seed'],m['datasetManifestSha256'],m['complete'],m['dirtyTree'])==(8,'768m',300,20261107,sha(grid/'manifest.json'),True,False),'Different synthetic execution protocol')
    scheduled={r['id']:r for r in m['trials']};require(len(scheduled)==len(m['trials'])==1080,'Incomplete synthetic plan')
    oldfile=repo/'docs/experimental-results/v3.4/synthetic/trials.jsonl.gz'
    old={(r['path'],r['predicate'],r['arm']):r for r in rows(oldfile)};require(set(old)==set(expected),'Earlier benchmark selectors differ')
    raw=list(rows(s/'trials.jsonl'));seen=set();gridcount=Counter();moves=Counter();delta=[];representations=Counter();success={}
    for r in raw:
        k=(r['path'],r['predicate'],r['arm']);arm=k[2];require(k not in seen and k in expected and r['predicateKey']==r['path']+'#'+r['predicate'],'Unexpected predicate/arm result');seen.add(k)
        require((r['sourceSha256'],r['family'],r['bindings'],r['types'])==expected[k] and r['sourceSha256']==old[k]['sourceSha256'],'Wrong source/factor assignment')
        phase=scheduled[r['id']]; require(all(phase.get(key)==r[key] for key in ('arm','bindings','types','predicate','predicateKey','sourceSha256','family','path')),'Run differs from scheduled leaf')
        st=r['status'];prior=old[k]['status'];require(st in ('SUCCESS','TIMEOUT') and type(r['runtimeSeconds']) in (int,float) and r['runtimeSeconds']>0,'Unfinished/error trial '+str(k))
        d=s/'trials'/r['id'];require((d/'process.log').is_file(),'Missing terminal log')
        if st=='SUCCESS':
            pl=json.loads((d/'result.json').read_bytes());require(pl['schema']=='slot-synthetic-v1' and pl['status']=='SUCCESS' and r['exitCode']==0 and all(pl.get(field)==r[field] for field in ('arm','predicate','source','parseNanos','adaptNanos','representationNanos','engineNanos','totalNanos','representationSha256','eclasses','enodes','iterations','slotMappings')),'Worker receipt differs from census')
            rep=(d/pl['representationFile']).resolve();require(rep.parent==d.resolve() and sha(rep)==r['representationSha256'],'Fresh representation bytes changed')
            success[k]=r
        else:require(r['runtimeSeconds']>=300 and 'lastPhase' in r,'Unbound right-censoring '+str(k))
        gridcount[arm,r['bindings'],r['types']]+=1;moves[arm,prior,st]+=1
        if st!=prior:delta.append(dict(path=k[0],predicate=k[1],arm=arm,before=prior,after=st,sourceSha256=r['sourceSha256']))
        if st==prior=='SUCCESS':representations[arm,'same' if old[k].get('representationSha256')==r['representationSha256'] else 'different']+=1
    require(seen==set(expected) and gridcount==Counter({(arm,n,t):10 for arm in ('typed','untyped') for n in range(2,11) for t in range(1,n+1)}),'Incomplete measured grid')
    rpt=json.loads((s/'summary.json').read_bytes());require(rpt['all']==stats(raw),'All-observations statistics differ')
    paired={k[:2] for k in success if (*k[:2],'typed') in success and (*k[:2],'untyped') in success}
    require(rpt['matchedSuccessful']==stats([r for r in raw if (r['path'],r['predicate']) in paired]),'Outcome-matched times differ')
    for fname,key in (('family','byFamily'),('bindings','byBindingCount')):
        require(rpt[key]=={str(v):stats([r for r in raw if r[fname]==v]) for v in {r[fname] for r in raw}},'Stratified medians differ')
    figures=art/'slot-typing-figures'
    needed={'README.md','cells.csv','surface-data.json'}|{f+'.'+ext for f in ('completion-grid','wall-speedup-surface','engine-speedup-surface') for ext in ('pdf','png')}
    require(needed<={f.name for f in figures.iterdir() if f.is_file()},'Missing synthetic figure artifacts')
    with (figures/'cells.csv').open() as f:cells=list(csv.DictReader(f));require(len(cells)==54,'Missing plotted grid cells')
    v=json.loads((s/'validation.json').read_bytes());require(v['schema']=='slot-typing-grid-v1' and v['checkedPairs']==270 and v['failures']==0 and v['repositoryAstAdapterChecked'] is True and v['datasetHash']==source['filesSha256'] and len(v['rows'])==270,'Incomplete original/AST-adapter validation')
    return dict(status='VERIFIED',sourceCommit=m['gitSha'],gridRunId=m['runId'],seed=m['seed'],workers=8,heap='768m',timeoutSeconds=300,sourcePairs=270,predicates=540,cells=54,observations=1080,observationsPerCellPerArm=10,current=rpt['all'],matchedSuccessfulPredicates=len(paired),currentMatchedArmStatistics=rpt['matchedSuccessful'],priorTrialsSha256=sha(oldfile),freshTrialsSha256=sha(s/'trials.jsonl'),validationSha256=sha(s/'validation.json'),priorToFreshTransitions=[dict(arm=a,before=b,after=c,rows=n) for (a,b,c),n in sorted(moves.items())],commonSuccessfulRepresentationCommitments=[dict(arm=a,shaComparison=b,count=n) for (a,b),n in sorted(representations.items())],individualTimeoutOutcomeChanges=delta,figureHashes={name:sha(figures/name) for name in sorted(needed)})
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('repo',type=Path);a.add_argument('artifacts',type=Path);a.add_argument('output',type=Path);v=a.parse_args();write(v.output,run(v.repo.resolve(),v.artifacts.resolve()))
