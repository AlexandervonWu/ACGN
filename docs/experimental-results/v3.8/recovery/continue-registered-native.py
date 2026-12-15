"""Start the confirmed fresh study; hand off once from its authenticated completion to the native census."""
from datetime import datetime,timezone
import hashlib,json,os,subprocess,sys,time,tempfile
from pathlib import Path

ROOT=Path(__file__).resolve().parent
HEAD=ROOT/'headline'
def read(p):return json.loads(p.read_bytes())
def sha(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def require(ok,msg):
    if not ok:raise ValueError(msg)
def event(stage,**details):
    with (ROOT/'launch-events.jsonl').open('a') as f:
        print(json.dumps(dict(at=datetime.now(timezone.utc).isoformat(),stage=stage,**details)),file=f)
def status(unit):
    return subprocess.check_output(['systemctl','--user','show',unit,'-p','ActiveState','--value'],text=True).strip()
def completed(h,commit,jar,invocation=None):
    events=[json.loads(x) for x in (h/'service-events.jsonl').read_text().splitlines()]
    last=events[-1]
    req=read(h/'completion.json'); report=read(h/'verification/result.json'); final=read(h/'compact/run-receipt.json')
    freeze=read(h/'preflight/freeze.json')
    require(last['stage']=='COMPLETE' and last['exitCode']==0 and last['commit']==commit and last['jarSha256']==jar
            and last['systemdInvocation']==freeze['systemdInvocation'] and (invocation is None or invocation==last['systemdInvocation'])
            and sha(h/'run/artifacts/run-manifest.json')==req['manifestSha256']==report['manifestSha256']==final['manifestSha256']
            and req['runId']==report['runId']==final['runId'] and req['commit']==report['commit']==final['git']['commit']==commit
            and req['jarSha256']==report['jarSha256']==final['experimentJar']['sha256']==jar and req['exitCode']==0
            and freeze['commit']==commit and req['freezeSha256']==sha(h/'preflight/freeze.json') and report['status']=='VERIFIED'
            and final['status']=='complete' and final['fullManifestVerified'],'Headline evidence differs '+str(h))
    compact=h/'compact'
    subprocess.run(['sha256sum','--check','--quiet','HEADLINE-SHA256SUMS'],cwd=compact,check=True)
    return final
def event_history():
    return [json.loads(line) for line in (ROOT/'launch-events.jsonl').read_text().splitlines()]

def main(commit,jar):
    sealed=read(ROOT/'sealed.json')
    require((commit,jar)==(sealed['commit'],sealed['jarSha256']) and sha(ROOT/'acgn-experiments.jar')==jar and
            all(sha(ROOT/p)==d for p,d in sealed['files'].items()),'Source, JAR or controls changed since seal')
    require(read(ROOT/'native/stage.json')['state']=='stopped','Expected stopped registered native run')
    require(read(ROOT/'native/checks/registered.json')['uuid']==sealed['nativeRunId'],'Different registration')
    require(not any((ROOT/'native/run/results/incidents').iterdir()),'Existing discrepancy')
    require(event_history()[-1]['stage']=='orchestration_stopped','A continuation already exists')
    completed(HEAD,commit,jar)
    review=read(HEAD/'run/artifacts/ranking-score-parity/rank-score-parity.json')
    require(review['status']=='PASS' and review['positiveScoreMismatches']==0 and review['incorrectModels']==42820
            and review['commit']==commit and review['jarSha256']==jar and review['runId']==read(HEAD/'completion.json')['runId']
            and review['referenceScores']>0 and sha(HEAD/'compact/ranking-scores.jsonl.gz')==review['rankingSha256'],'Current scalar verification failed')
    event('verified_current_study',runId=review['runId'],references=review['references'],referencePairs=review['referencePairs'],
          rows=review['referenceScores'],rankingSha256=review['rankingSha256'],discrepancies=0)
    subprocess.run([ROOT/'native/launch-service.sh'],env={**os.environ,'PATH':'/usr/bin:/bin'},check=True)
    event('resumed_native_census',uuid=sealed['nativeRunId'],prefixesSha256=sha(ROOT/'checkpoint-native/prefixes.json'))
    while status('acgn-v38-native-'+sealed['nativeRunId']+'.service') in ('activating','active','deactivating'): time.sleep(15)
    final=ROOT/'native/final-results.json'
    require(final.is_file() and read(final)['status']=='VERIFIED','Fresh native census stopped: '+str(read(ROOT/'native/stage.json')))
    receipt=read(final)
    require(receipt['commit']==commit and receipt['jarSha256']==jar and receipt['nativeRunId']==sealed['nativeRunId']
            and receipt['headlineRunId']==review['runId'] and receipt['orderedWitnesses']==receipt['rows']==review['referenceScores']
            and receipt['nonconforming']==0 and sum(receipt['nativeModes'].values())==receipt['rows']
            and receipt['referencePairs']==review['referencePairs'],'Native census differs from measured cohort')
    event('verified_current_native_census',uuid=sealed['nativeRunId'],finalSha256=sha(final),
          nativeModes=receipt['nativeModes'],rows=receipt['rows'],referencePairs=receipt['referencePairs'])
if __name__=='__main__':
    try:main(*sys.argv[1:])
    except Exception as e:
        event('orchestration_stopped',reason=repr(e));raise
