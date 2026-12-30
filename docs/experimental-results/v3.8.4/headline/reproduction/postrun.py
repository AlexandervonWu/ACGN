"""Independently check the completed producer, verify rows and seal the compact derivatives."""
import datetime
import sys
from pathlib import Path
from settings import REPO

root=Path(__file__).resolve().parent
checks=root/'verification'
sys.path[:0]=[str(checks),str(root/'export')]
from audit_common import artifacts, producer, read, require, sha, write
import audit_natural, audit_ranking, audit_grid
from stage_headline import derive

def main():
    art=root/'run/artifacts'
    manifest=art/'run-manifest.json'
    m=read(manifest)
    completion=read(root/'completion.json')
    identity=dict(producer(m),manifestSha256=sha(manifest))
    require(m['status']=='complete' and m['git']['dirty'] is False and completion['status']=='COMPLETE'
            and all(completion[k]==v for k,v in identity.items()),'Producer identity mismatch')
    for name,digest in read(root/'preflight/independent-checks.json').items():
        require(sha(checks/name)==digest,'Changed verifier '+name)
    for name,item in artifacts(m).items():
        path=art/name
        require(path.resolve().is_relative_to(art.resolve()) and path.stat().st_size==item['sizeBytes']
                and sha(path)==item['sha256'],'Changed artifact '+name)
    derived=checks/'derived'
    derive(REPO,art,derived,completion)
    evidence={}
    for label,report in (('natural',audit_natural.run(REPO,derived)),('ranking',audit_ranking.run(REPO,derived)),
                         ('grid',audit_grid.run(REPO,art))):
        require(report['status']=='VERIFIED','Incomplete '+label)
        if label=='grid': require(report['sourceCommit']==identity['commit'],'Different grid commit')
        path=checks/(label+'.json')
        write(path,report)
        evidence[path.name]=sha(path)
    require(sha(manifest)==identity['manifestSha256'],'Manifest changed')
    inventory={p.relative_to(derived).as_posix():sha(p) for p in derived.rglob('*') if p.is_file()}
    result=dict(status='VERIFIED',**identity,evidence=evidence,derived=inventory,
                completedAt=datetime.datetime.now(datetime.timezone.utc).isoformat())
    pending=checks/'result.pending'
    write(pending,result)
    pending.replace(checks/'result.json')
    print('Verified and sealed',identity['runId'])

if __name__=='__main__':
    main()
