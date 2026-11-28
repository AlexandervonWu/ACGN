"""Verify a portable v3.4 independent archive; optionally recompute each measured-stage audit from raw artifacts."""
import argparse,hashlib,json,sys
from pathlib import Path
def require(condition,msg):
    if not condition:raise ValueError(msg)
def sha(path):
    with path.open('rb') as st:
        digest=hashlib.sha256()
        for chunk in iter(lambda:st.read(1024*1024),b''):digest.update(chunk)
        return digest.hexdigest()
def check(d,repo,art):
    pack=json.loads((d/'manifest.json').read_bytes());files={p.relative_to(d).as_posix() for p in d.rglob('*') if p.is_file() and '__pycache__' not in p.parts}
    require(set(pack['files'])==files-{'manifest.json'} and all(sha(d/k)==h for k,h in pack['files'].items()),'Unexpected, missing or changed independent archive file')
    meta=json.loads((d/'final.json').read_bytes());source='9fadcfbc974813d947cd1a4991b407d6d638116e';jar='3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec'
    j=lambda name:json.loads((d/name).read_bytes());n=j('natural.json');g=j('synthetic.json');r=j('ranking-scores.json');b=j('runtime/measured-builds.json')
    require(meta['status']=='VERIFIED' and meta['sourceCommit']==source and meta['measuredJarSha256']==jar and meta['evidenceSha256']=={k:sha(d/k) for k in meta['evidenceSha256']},'Invalid experiment completion')
    require(n['sourceRunId']==r['freshRunId']==meta['sourceRunId'] and n['commit']==r['freshCommit']==b['commit']==g['sourceCommit']==source and n['jarSha256']==r['freshJarSha256']==b['jarSha256']==jar,'Five-stage/replay provenance differs')
    require(n['pairedNativeMatched']==61598 and n['historicalPaidDirections']==938 and n['historicalPaidDirections']==2*469 and n['semanticControlOutcomes']=={'SAT':105,'UNSAT':1234} and n['refPairs']==132032 and n['naturalQuestionPools']==181,'Historic case scope differs')
    require(n['referenceGainsOverSlotted']==n['structuralRefZeros']-n['slottedRefZeros']>0 and n['fixedCommandDirectOnly']<=n['fixedCommandDirect'] and n['structuralClasses']>=n['fixedCommandComponents'],'Structural/fixed comparison differs')
    require(r['freshBothArmPositiveNumericComparisons']==1894168 and r['allSourcesRehashed']==66080 and r['references']==4496 and r['submissions']==42386 and r['sourcePredicateDistanceOrIdentityChanges']==0,'Fresh ranking sources/scalars differ')
    require(g['observations']==1080 and g['predicates']==540 and g['sourcePairs']==270 and g['cells']==54 and g['timeoutSeconds']==300 and all(v['predicates']==540 and v['notCompleted']==0 for v in g['current'].values()),'Incomplete factorial grid')
    native=d/'native';sys.path.insert(0,str(native/'reproduce'))
    from verify_compact import verify
    checked=verify(native,repo,native/'cohort-manifest.json',native/'runner-identity.json')
    require(checked['status']=='VERIFIED' and checked['checked']==checked['rows']==1894168 and checked['nonconforming']==0,'Native census is incomplete or returned a nonmatching witness')
    if art:
        sys.path.insert(0,str(d/'reproduce'));import audit_rank,audit_natural,audit_grid
        require(audit_rank.run(repo,art)==r and audit_natural.run(repo,art)==n and audit_grid.run(repo,art)==g,'Raw stages do not re-create the portable reports')
    return dict(status='VERIFIED',sourceRunId=meta['sourceRunId'],nativeRunId=meta['nativeRunId'],nativePairs=checked['rows'],gridObservations=g['observations'],sourceCommit=source,measuredJarSha256=jar,archiveSha256=sha(d/'manifest.json'))
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--repo',type=Path,required=True);p.add_argument('--raw-artifacts',type=Path);args=p.parse_args();print(json.dumps(check(Path(__file__).resolve().parent,args.repo.resolve(),args.raw_artifacts.resolve() if args.raw_artifacts else None),sort_keys=True))
