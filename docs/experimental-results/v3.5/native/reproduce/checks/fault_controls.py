"""Reject missing checks, scalar drift, latent block divergence and malformed digest evidence."""
import argparse,gzip,json
from pathlib import Path
from verify_results import check_native
from verify_inputs import atomic,check,sha
def run(repo):
    root=repo/'docs/experimental-results/exhaustive-ranking-replay'
    # Fixed prior real checked action/block object pairs calibrate the parser; they are never enqueued as current results.
    d=Path(__file__).resolve().parents[1]/'reachability'
    positive={}
    for kind in ('flat','temporal'):
        o=json.loads((d/(kind+'-evidence.json')).read_bytes())
        a=o['diagnostic']['fast']['distance'];b=o['diagnostic']['certified']['distance'];temporal=kind=='temporal'
        r=dict(status=o['status'],reason=o['reason'],endpointCorrespondenceChecked=o['endpointCorrespondenceChecked'],fixedChoiceReplaysChecked=o['fixedChoiceReplaysChecked'],sourceCertificatesChecked=o['sourceCertificatesChecked'],nativeSequencesEqual=True,sequenceKind='TEMPORAL_BLOCK_EFFECTS' if temporal else 'FLAT_ACTIONS',fastDistance=a,certifiedDistance=b)
        import hashlib
        k='Blocks' if temporal else 'Actions'
        evidence=o['fast'+k]
        if temporal:evidence=[[x['component'],x['effect']] for x in evidence]
        # Both equality and this JSON serialization are only calibration of the raw acceptance predicates.
        h=hashlib.sha256(json.dumps(evidence,sort_keys=True,separators=(',',':')).encode()).hexdigest()
        for arm in ('fast','certified'):
            r[arm+'SequenceSha256']=h;r[arm+('BlockCount' if temporal else 'ActionCount')]=len(o[arm+k])
        if temporal:r['orderedBlockEffectsEqual']=True
        check(check_native(r,a),'Valid witness rejected')
        tests=0
        for field in tuple(r):
            rr=dict(r);del rr[field];check(not check_native(rr,a),'Missing positive attestation accepted: '+field);tests+=1
        for field in ('sourceCertificatesChecked','fixedChoiceReplaysChecked','nativeSequencesEqual','endpointCorrespondenceChecked'):
            rr=dict(r);rr[field]=1;check(not check_native(rr,a),'Nonboolean checking flag accepted');tests+=1
        for field in ('fastDistance','certifiedDistance'):
            for err in (a+1,True):
                rr=dict(r);rr[field]=err;check(not check_native(rr,a),'Changed/invalid scalar accepted');tests+=1
        rr=dict(r);rr['certifiedSequenceSha256']='0'*64;check(not check_native(rr,a),'Different sequence accepted');tests+=1
        rr=dict(r);rr['firstDifference']=0;check(not check_native(rr,a),'Witness disagreement accepted');tests+=1
        rr=dict(r,expectedCertified=a+1);check(not check_native(rr,a),'Divergent measured numerical arms accepted');tests+=1
        positive[kind]=tests
    f=d/'historical-nonmatches.jsonl.gz'
    with gzip.open(f,'rt') as stream:historical=[json.loads(line)['observation'] for line in stream]
    check(len(historical)==386 and all(not check_native(r,r['expected']) for r in historical),'Historical divergent rows accepted as matches')
    return dict(status='VERIFIED',genuineExampleKinds=list(positive),rejectedInjectedCorruptions=positive,historicalNonmatchesRejected=len(historical),historicalNonmatchingSha256=sha(f))
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('repo',type=Path);a.add_argument('output',type=Path);p=a.parse_args()
    atomic(p.output,run(p.repo.resolve()))
