"""Sleep until a complete independently verified headline is available, then run and audit the native census."""
from datetime import datetime,timezone
import fcntl
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import tempfile
from admit import ROOT,Q2,ART,BASE,SOURCE,UUID,read,require,sha,freeze


def record(name,data):
    p=ROOT/name;tmp=p.with_suffix('.partial');tmp.write_text(json.dumps(data,sort_keys=True,indent=2)+'\n');os.replace(tmp,p)


def event(state,**extra):
    doc=dict(at=datetime.now(timezone.utc).isoformat(),state=state,pid=os.getpid(),**extra)
    record('watch-state.json',doc)
    with (ROOT/'events.jsonl').open('a') as stream:print(json.dumps(doc,sort_keys=True),file=stream,flush=True)
    print(json.dumps(doc,sort_keys=True),flush=True)


def verify_pins(pin):
    require(pin['nativeRunId']==UUID,'Wrong enrolled census UUID')
    for name,h in pin['controls'].items():require(sha(ROOT/name)==h,'Enrolled native control changed: '+name)


def gates(pin):
    gate_file=Q2/'verification/result.json';receipt_file=Q2/'completion.json';live=Q2/'run/live/status.json'
    while not (gate_file.exists() and receipt_file.exists()):
        require(not (ROOT/'hold').exists(),'Native census held by operator')
        require(not (Q2/'stopped.json').exists() and not (live.exists() and read(live).get('status') in ('STOPPED','FAILED')),'Headline stopped before native release')
        state=subprocess.run(['systemctl','--user','show',pin['headlineUnit'],'--property=ActiveState','--value'],capture_output=True,text=True).stdout.strip()
        require(state not in ('failed','inactive','') or gate_file.exists() and receipt_file.exists(), 'Headline service exited without a complete independent verdict')
        if gate_file.exists():require(read(gate_file).get('status')=='VERIFIED','Independent headline rejected its measurements')
        time.sleep(20)
    manifest,receipt=freeze(pin['commit'],pin['jarSha256']); gate=read(gate_file)
    require(read(live)['status']=='COMPLETE' and gate.get('status')=='VERIFIED','Incomplete headline supervisor or independent scalar verification')
    require((gate['commit'],gate['jarSha256'],gate['runId'],gate['manifestSha256'])==(pin['commit'],pin['jarSha256'],manifest['runId'],sha(ART/'run-manifest.json')),'Independent headline verdict belongs to another build/producer')
    require(isinstance(gate.get('evidence'),dict) and {'natural.json','ranking.json','grid.json','ranking-score-changes.jsonl'}<=gate['evidence'].keys(),'No independently verified headline evidence')
    for name,digest in gate['evidence'].items():
        at=(gate_file.parent/name).resolve();require(at.is_relative_to(Q2.resolve()) and sha(at)==digest,'Unbound headline evidence '+name)
    return gate


def run_checked(args,log,valid=(0,)):
    event('RUNNING_'+log.upper().replace('-','_'),log=log+'.log')
    with (ROOT/(log+'.log')).open('a') as out:
        result=subprocess.run(args,stdout=out,stderr=subprocess.STDOUT,cwd=ROOT,env=dict(os.environ,PYTHONDONTWRITEBYTECODE='1'))
        require(result.returncode in valid,log+' exit '+str(result.returncode))


def main():
    lock=(ROOT/'watch.lock').open('a+');fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    pin=read(ROOT/'enrollment.json');verify_pins(pin)
    if (ROOT/'final-results.json').exists():
        if not (ROOT/'compact/SHA256SUMS').exists():run_checked([sys.executable,'-B',ROOT/'package_native.py'],'portable-package')
        return
    event('WAITING_FOR_FIVE_STAGES_AND_INDEPENDENT_RANKING',commit=pin['commit'],jarSha256=pin['jarSha256'])
    gate=gates(pin);verify_pins(pin)
    event('FIVE_STAGES_AND_INDEPENDENT_RANKING_VERIFIED',runId=gate['runId'],independentReceiptSha256=sha(Q2/'verification/result.json'))
    run_checked([sys.executable,'-B',ROOT/'admit.py','--commit',pin['commit'],'--jar-sha',pin['jarSha256']],'binding')
    out=ROOT/'run';sys.path.insert(0,str(ROOT/'checks'))
    from verify_fresh_inputs import verify_fresh
    from registry import inspect,select
    identity=select(out/'runner-identity.json')[0];registered=inspect(out,plans=True)[1]
    event('INDEPENDENTLY_BINDING_FRESH_NATIVE_INPUTS',identitySha256=identity)
    # Independently stream the raw augmenter and all 1,894,168 planned inputs before starting a worker.
    independent=verify_fresh(out,BASE)
    record('run/fresh/input-recount.json',independent)
    run_checked([sys.executable,'-B',ROOT/'smoke.py'],'measured-driver-control')
    require(not (ROOT/'hold').exists(),'Native launch held after preparation')
    if not (out/'producer-complete.json').exists():
        run_checked([sys.executable,'-B',out/'runner/supervise.py'],'native-supervisor')
    final=read(out/'producer-complete.json')
    require(final['candidateRunId']==UUID and final['identitySha256']==identity and final['attemptedRows']==final['targetRows']==1894168 and final['completedShards']==1059 and final['pendingShards']==0,'Incomplete native producer')
    event('PRODUCER_COMPLETE',rows=final['attemptedRows'],counts=final['completedShardStatusCounts'])
    archive=out/'independent-final'
    if not archive.exists():
        run_checked([sys.executable,'-B',ROOT/'checks/verify_results.py','--workspace',out],'independent-full',(0,2))
    run_checked([sys.executable,'-B',ROOT/'checks/verify_compact.py',archive,BASE/'frozen',ROOT/'cohort/manifest.json',out/'runner-identity.json'],'independent-compact',(0,2))
    summary=read(archive/'summary.json')
    with (ROOT/'independent-compact.log').open() as stream: compact=json.loads(list(stream)[-1])
    require(compact['status']==summary['status'] and compact['summarySha256']==sha(archive/'summary.json') and compact['rows']==summary['rows'],'Partial or malformed compact verification')
    require(summary['complete'] and summary['status'] in ('VERIFIED','BLOCKED','INFRASTRUCTURE_FAILURE') and summary['rows']==1894168==summary['checkedOrderedNativeWitnesses']+summary['nonconforming'] and summary['measuredCommit']==pin['commit'] and summary['measuredJarSha256']==pin['jarSha256'],'Incomplete verified native publication')
    comparison=ROOT/'v34-comparison'
    prior=BASE.parent/'v3.4-ranking-native-6429ed50-05e8-488b-a460-413a204b237e'
    if not comparison.exists():
        with tempfile.TemporaryDirectory(prefix='comparing-',dir=ROOT) as t:
            staged=Path(t)/'difference'
            run_checked([sys.executable,'-B',ROOT/'analysis/compare.py',out,prior,staged],'public-v34-comparison')
            staged.rename(comparison)
    cross=read(comparison/'summary.json')
    require(cross['rows']==cross['identicalSelectors']==1894168 and cross['freshSummarySha256']==sha(archive/'summary.json'),'Unbound comparison to v3.4')
    record('final-results.json',dict(status=summary['status'],nonconforming=summary['nonconforming'],checked=summary['checkedOrderedNativeWitnesses'],nativeRunId=UUID,headlineRunId=gate['runId'],manifestSha256=gate['manifestSha256'],commit=pin['commit'],jarSha256=pin['jarSha256'],rows=summary['rows'],submissions=summary['submissions'],matchedModes=summary['matchedModes'],summarySha256=sha(archive/'summary.json'),v34ComparisonSha256=sha(comparison/'summary.json'),inputRecountSha256=sha(out/'fresh/input-recount.json'),producerCompletionSha256=sha(out/'producer-complete.json')))
    run_checked([sys.executable,'-B',ROOT/'package_native.py'],'portable-package')
    event('NATIVE_CENSUS_COMPLETE',verdict=summary['status'],rows=summary['rows'],summarySha256=sha(archive/'summary.json'))

if __name__=='__main__':
    try:main()
    except Exception as exc:
        event('STOPPED',error=repr(exc)); raise
