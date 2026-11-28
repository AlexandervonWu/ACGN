"""Pin the actual, completed v3.4 source/score experiment and native execution identity before native results."""
import argparse,datetime,hashlib,json,sys
from pathlib import Path
from verify_inputs import atomic,check,sha,jsonfile
from registry import CURRENT_UUID,CURRENT_NATURAL,CURRENT_COMMIT,CURRENT_JAR,COMBINED,PLAN,ORIGINAL_INPUT,inspect
D=Path(__file__).resolve().parent
def run(w,q,model):
    a=q/'run/artifacts'; b=w/'engine/build-receipt.json'
    j=jsonfile(w/'runner-identity.json');fresh=j['freshScoreAuthority'];m=jsonfile(b);score=jsonfile(model)
    check(w.name=='run' and m['status']=='complete' and m['git']=={'commit':CURRENT_COMMIT,'dirty':False} and m['runId']==score['freshRunId']==CURRENT_NATURAL,'Fresh original publication is incomplete or foreign')
    check(score['status']=='VERIFIED' and score['freshCommit']==CURRENT_COMMIT and score['freshJarSha256']==CURRENT_JAR and score['freshBothArmPositiveNumericComparisons']==1894168 and score['allSourcesRehashed']==66080 and not score['sourcePredicateDistanceOrIdentityChanges'],'Independent source/score binding incomplete')
    check(j['candidateRunId']==CURRENT_UUID and j['engine']['jarSha256']==sha(w/'engine/candidate.jar')==sha(a/'build/acgn-experiments.jar')==m['experimentJar']['sha256']==CURRENT_JAR and sha(a/'run-manifest.json')==sha(b)==j['engine']['buildReceiptSha256'],'Foreign measured engine')
    check(fresh['rawAugmenterSha256']==score['rawAugmenterBytesSha256']==sha(a/'alloy4fun-augmented/index.json') and fresh['combinedInputsSha256']==COMBINED,'Native inputs do not correspond to independent enumeration')
    check(sha(w/'fresh/score-binding.json')==j['files']['fresh/score-binding.json']==fresh['scoreBindingSha256'] and sha(w/'fresh/q2-completion.json')==sha(q/'completion.json')==j['files']['fresh/q2-completion.json']==fresh['completionSha256'],'Unbound supplementary input authority')
    previous=jsonfile(q/'source/docs/experimental-results/exhaustive-ranking-replay/receipts/repaired/runner-identity.json')
    selected=lambda rec:{k:v for k,v in rec['files'].items() if k.startswith(('runner/','runner-classes/','original-inputs/lib/'))}
    check(selected(j)==selected(previous),'Producer driver, verifier runtime class or library differs from reviewed public driver')
    check(j['files']['plans/manifest.json']==PLAN and sha(w/'cohort/manifest.json')==ORIGINAL_INPUT,'Wrong historical layout for fresh jobs')
    identity=dict(schema='independent-v3.4-native-registration-v1',nativeRunId=CURRENT_UUID,sourceRunId=CURRENT_NATURAL,commit=CURRENT_COMMIT,jarSha256=CURRENT_JAR,
        producerIdentitySha256=sha(w/'runner-identity.json'),inputManifestSha256=ORIGINAL_INPUT,combinedInputsSha256=COMBINED,executionPlanSha256=PLAN,rawAugmenterSha256=fresh['rawAugmenterSha256'],scoreBindingSha256=fresh['scoreBindingSha256'],fiveStageCompletionSha256=fresh['completionSha256'],completePublicationManifestSha256=sha(b),independentStage2InputsSha256=sha(model),verifiers={p.name:sha(p) for p in sorted(D.glob('*.py'))})
    at=D/'registered.json'
    if at.exists():check(jsonfile(at)==identity,'Refusing registration change')
    else:atomic(at,identity)
    inspect(w,plans=True);return identity
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('workspace',type=Path);a.add_argument('fiveStageRoot',type=Path);a.add_argument('independentRankReceipt',type=Path);s=a.parse_args();print(json.dumps(run(s.workspace.resolve(),s.fiveStageRoot.resolve(),s.independentRankReceipt.resolve()),sort_keys=True))
