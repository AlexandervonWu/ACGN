"""Independently compare complete reference memberships and parse retry logs."""
import csv
import hashlib
import json
import os
from pathlib import Path
import sys
from paired import collect

sys.path.insert(0, str(Path(os.environ['BENCH_REPO'])/'docs/experimental-results/v3.8.4'))
from compare_runs import objects

def snapshot(folder):
    questions = list(objects(folder/'index.json','questions'))
    refs = sum(len(q['references']) for q in questions)
    if len(questions)!=181 or refs!=4323:
        raise ValueError('Unexpected membership')
    with (folder/'parse_retries.csv').open() as f:
        attempts = list(csv.DictReader(f))
    digest = hashlib.sha256(json.dumps(questions, sort_keys=True).encode()).hexdigest()
    return dict(digest=digest, questions=len(questions), references=refs, retries=len(attempts))

if __name__=='__main__':
    reference = snapshot(Path(sys.argv[1]))
    report = {}
    for folder in map(Path,sys.argv[2:]):
        for row in collect([folder]):
            if row['arm'] != 'rank':
                continue
            name = "{block:02d}-{position}-rank-{side}".format(**row)
            key = folder.name+'/'+name
            if key in report:
                raise ValueError('Duplicate trial '+key)
            report[key] = snapshot(folder/name)
    if not report or any(v['digest']!=reference['digest'] for v in report.values()):
        raise ValueError('Reference metadata differ')
    print(json.dumps(dict(reference=reference, results=report),indent=2,sort_keys=True))
