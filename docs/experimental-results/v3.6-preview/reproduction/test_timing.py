"""Check the three real timing records and reject independent alterations to their evidence."""
import argparse
import base64
from copy import deepcopy
import gzip
import json
from pathlib import Path
import tempfile

import timing

def require_rejection(label, check):
    try:
        check()
    except ValueError:
        return
    raise AssertionError('Accepted altered evidence: '+label)

def raw_run(run, edition, completed):
    art=run/'artifacts'
    manifest=json.loads((art/'run-manifest.json').read_bytes())
    receipt=(art/timing.SCORES).read_bytes()
    if completed:
        return timing.sealed_anchor(edition,manifest,(art/timing.STATUS).read_bytes(),receipt)
    return timing.producer_anchor(edition,manifest,(run/'live/status.json').read_bytes(),receipt,
                                  timing.digest((run/'live/augmenter.log').read_bytes()))

def corrupted_logs(evidence):
    edition=timing.EDITION
    entry=evidence['completeAugmenterLogs'][edition]
    data=gzip.decompress(base64.b64decode(entry['data']))
    changed=data.replace(b'282.983 s', b'283.983 s')
    assert data!=changed
    entry.update(data=base64.b64encode(gzip.compress(changed,mtime=0)).decode(),sha256=timing.digest(changed))
    row=next(r for r in evidence['runs'] if r['edition']==edition)
    row['augmenterLogSha256']=entry['sha256']
    row['ranking']['seconds']=283.983
    row['ranking']['timerLogLine']['text']=row['ranking']['timerLogLine']['text'].replace('282.983','283.983')

def run(evidence,preview):
    timing.verify_rows(evidence,preview)
    cases=[
        (2,('runId',),'mismatched-run'), (2,('experimentJarSha256',),'0'*64),
        (2,('ranking','workers'),8), (2,('ranking','scoredPairs'),1894169),
        (2,('ranking','seconds'),247.686), (2,('ranking','timerLogLine','lineNumber'),188),
        (2,('ranking','timerLogLine','text'),'[Alloy4FunAugmenter] Ranking incorrect predicates completed in 282.984 s'),
        (2,('fullAugmenter','finishedAtUtc'),'2026-12-01T09:12:46.874026+00:00'),
        (2,('fullAugmenter','seconds'),680.200921), (2,('timerSourceSha256',),'0'*64),
        (2,('rankScoreReceipt','referenceIndexSha256'),'0'*64),
        (0,('ranking','seconds'),243.946), (1,('fullAugmenter','startedAtUtc'),'2026-11-30T12:18:53.679985+00:00'),
        (0,('edition',),'v3.5')
    ]
    for i,path,value in cases:
        changed=deepcopy(evidence)
        storage=changed['runs'][i]
        for key in path[:-1]:
            storage=storage[key]
        storage[path[-1]]=value
        require_rejection(str(path), lambda: timing.verify_rows(changed,preview))
    changed=deepcopy(evidence)
    corrupted_logs(changed)
    require_rejection('self-consistent replacement log',lambda: timing.verify_rows(changed,preview))
    changed=deepcopy(evidence)
    changed['completeAugmenterLogs']['v3.5']=deepcopy(changed['completeAugmenterLogs']['v3.4'])
    require_rejection('log bytes from different release',lambda: timing.verify_rows(changed,preview))
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for name in ('ranking-timing.json','README.md'):
            f=p/name
            f.write_text('present')
            require_rejection('missing release companion to '+name,lambda: timing.verify(p,{}))
            f.unlink()
    return len(cases)+4

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    group=parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--bundle',type=Path,help='Published preview bundle with a final manifest')
    group.add_argument('--live',type=Path,help='Current preview run after rank-score parity; does not claim final-manifest verification')
    parser.add_argument('--evidence',type=Path)
    parser.add_argument('--v34-run',type=Path)
    parser.add_argument('--v35-run',type=Path)
    args=parser.parse_args()
    if args.bundle:
        b=args.bundle
        with gzip.open(b/'headline/run-manifest.json.gz','rb') as f: manifest=json.load(f)
        timing.verify(b,manifest)
        preview=timing.sealed_anchor(timing.EDITION,manifest,(b/'run'/timing.STATUS).read_bytes(),(b/'headline/ranking-score-parity.json').read_bytes())
        evidence=json.loads((b/'ranking-timing.json').read_bytes())
    else:
        if not args.evidence: parser.error('--live needs --evidence')
        preview=raw_run(args.live,timing.EDITION,completed=False)
        evidence=json.loads(args.evidence.read_bytes())
    for label,d in [('v3.4',args.v34_run),('v3.5',args.v35_run)]:
        if d:
            anchor=raw_run(d,label,completed=True)
            assert timing.anchor_sha(anchor)==timing.HISTORICAL[label]
    rejected=run(evidence,preview)
    print('Verified all three actual ranking clocks and rejected',rejected,'altered or incomplete records.')
    print('Preview binding:', 'complete sealed run manifest' if args.bundle else 'current live status, registered scalar receipt and complete augmenter log')

if __name__=='__main__':
    main()
