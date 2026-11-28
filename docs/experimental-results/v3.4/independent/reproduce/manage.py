"""Stage source-bound reviews at genuine stage boundaries, enroll the native producer, and publish the postclosure audit."""
import argparse,datetime,fcntl,hashlib,json,shutil,subprocess,sys,tempfile
from pathlib import Path
from audit_rank import sha,write,require
D=Path(__file__).resolve().parent;Q=D.parent;R=Q/'source';ART=Q/'run/artifacts';N=Q.parent/'v3.4-ranking-native-6429ed50-05e8-488b-a460-413a204b237e';W=N/'run';V=D/'native-verifier'
EXPECTED=('9fadcfbc974813d947cd1a4991b407d6d638116e','3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec','b9346c8a-e9f1-49b6-a752-4cf87d686533','6429ed50-05e8-488b-a460-413a204b237e')
def j(p):return json.loads(p.read_bytes())
def command(*args):subprocess.run(['/usr/bin/python3','-B',*map(str,args)],check=True)
def copies(origin,target,names):
    target.mkdir(exist_ok=True,parents=True)
    for n in names:shutil.copy2(origin/n,target/n)
def measured():
    require(j(Q/'completion.json')['status']=='COMPLETE' and j(Q/'run/live/status.json')['status']=='COMPLETE' and j(ART/'run-manifest.json')['status']=='complete' and sha(ART/'run-manifest.json')==j(Q/'completion.json')['manifestSha256'],'Five timed stages are incomplete')
def stage2():
    file=D/'ranking-scores.json'
    with (D/'stage2-source-index.lock').open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX)
        if not file.exists():command(D/'audit_rank.py',R,ART,file)
    x=j(file);require((x['freshCommit'],x['freshJarSha256'],x['freshRunId'])==EXPECTED[:3] and sha(ART/'alloy4fun-augmented/index.json')==x['rawAugmenterBytesSha256'],'Fresh stage 2 receipt does not match raw output')
def stages():
    measured()
    if (D/'five-stage-signoff.json').exists():return
    command(R/'scripts/publication_manifest.py','verify','--manifest',ART/'run-manifest.json','--require-complete')
    stage2();command(D/'audit_natural.py',R,ART,D/'natural.json');command(D/'audit_grid.py',R,ART,D/'synthetic.json');command(D/'build_check.py')
    write(D/'five-stage-signoff.json',dict(status='VERIFIED',runId=EXPECTED[2],commit=EXPECTED[0],jarSha256=EXPECTED[1],completionSha256=sha(Q/'completion.json'),publicationManifestSha256=sha(ART/'run-manifest.json'),evidence={n:sha(D/n) for n in ['natural.json','synthetic.json','ranking-scores.json','measured-builds.json','two-clean-builds.json']}))
def enroll():
    measured();stage2()
    require(sha(N/'registration.json')=='99de458f04328719fc6500423e23a1479d28419e021afe54130577b4604fe70f','Native producer registration changed')
    require(sha(ART/'build/acgn-experiments.jar')==EXPECTED[1],'Wrong measured producer')
    file=D/'checker-registration.json';contract=j(file)
    for name,digest in contract['code'].items():require(sha(D/name)==digest,'Independent checker source changed: '+name)
    command(V/'enroll.py',W,Q,D/'ranking-scores.json')
def finish():
    measured();enroll()
    done=j(W/'producer-complete.json')
    require(done['identitySha256']==sha(W/'runner-identity.json') and done['candidateRunId']==EXPECTED[3] and done['attemptedRows']==done['targetRows']==1894168 and done['completedShards']==1059,'Incomplete native production')
    stages();native=W/'independent-final'
    if not native.exists():command(V/'verify_results.py','--workspace',W,'--output',native)
    res=j(native/'summary.json');require(res['status']=='VERIFIED' and res['complete'] and res['sourceRunId']==EXPECTED[2] and res['checkedOrderedNativeWitnesses']==res['rows']==1894168 and not res['nonconforming'],'New paid native mismatch or incomplete output')
    command(V/'verify_compact.py',native,R,W/'cohort/manifest.json',W/'runner-identity.json')
    target=D/'release-bundle'
    if target.exists():command(target/'verify.py','--repo',R);return
    with tempfile.TemporaryDirectory(dir=D,prefix='publishing-') as tmp:
        out=Path(tmp)/'independent';out.mkdir();nr=out/'native';shutil.copytree(native,nr)
        copies(D,out,['verify.py','ranking-scores.json','natural.json','synthetic.json','five-stage-signoff.json','checker-registration.json'])
        copies(D,out/'reproduce',['audit_rank.py','audit_natural.py','audit_grid.py','build_check.py','manage.py'])
        copies(D,out/'runtime',['two-clean-builds.json','measured-builds.json','verifier-calibration.json'])
        copies(D/'reachability',out/'runtime',['dynamic.json','native-slice.json','callback-slice.json','Symbols.java','slice.py','callbacks.py','dynamic.py'])
        copies(V,nr/'reproduce',[p.name for p in sorted(V.glob('*.py'))]+['registered.json'])
        copies(W,nr,['runner-identity.json','producer-complete.json','launch-admission.json'])
        shutil.copy2(W/'cohort/manifest.json',nr/'cohort-manifest.json');copies(W/'fresh',nr,['score-binding.json','q2-completion.json']);copies(N,nr,['bind_scores.py','registration.json','producer.md','launch_after_measurements.py'])
        shutil.copy2(D/'native-README.md',nr/'README.md');shutil.copy2(D/'bundle-README.md',out/'README.md')
        evidence=['five-stage-signoff.json','runtime/measured-builds.json','ranking-scores.json','natural.json','synthetic.json','native/summary.json','native/score-binding.json','native/reproduce/registered.json']
        write(out/'final.json',dict(status='VERIFIED',sourceCommit=EXPECTED[0],measuredJarSha256=EXPECTED[1],sourceRunId=EXPECTED[2],nativeRunId=EXPECTED[3],evidenceSha256={f:sha(out/f) for f in evidence}))
        write(out/'manifest.json',dict(schema='independent-v3.4-release-v1',files={str(p.relative_to(out)):sha(p) for p in sorted(out.rglob('*')) if p.is_file()}))
        command(out/'verify.py','--repo',R);out.rename(target)
    print('Independent release bundle ready at '+str(target),flush=True)
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('action',choices=('stage2','stages','enroll','finish'));s=a.parse_args()
    with (D/('audit-'+s.action+'.lock')).open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX);globals()[s.action]()
