"""Replay the archived positive and SAT-control modules against the supervised run's JAR."""
import csv
import gzip
import hashlib
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    repo, jar, output = map(Path, sys.argv[1:4])
    output.mkdir()
    data = repo / 'docs/experimental-results/2026-11-25'
    for line in (data/'SHA256SUMS').read_text().splitlines():
        digest, name = line.split('  ', 1)
        if sha256(data/name) != digest:
            raise ValueError(f'Historical seal mismatch: {name}')
    with gzip.open(data/'references.jsonl.gz', 'rt') as stream:
        refs = list(map(json.loads, stream))
    counts = {'SAT':0, 'UNSAT':0}
    ledger = []
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        fixture = tmp / 'challenges.jsonl'
        with fixture.open('w') as sink, gzip.open(data/'pairs.csv.gz', 'rt', newline='') as stream:
            for old in csv.DictReader(stream):
                rules = old['forward'].split('|') if old['forward'] else []
                if old['native'] != 'SAT' and not rules:
                    continue
                left, right = (int(old[side]) for side in ('left','right'))
                a, b = refs[left], refs[right]
                source = a['base'] + '\n' + a['code'] + b['code'] + '\ncheck correct { ' + a['selected'] + ' iff ' + b['selected'] + ' }\n'
                if hashlib.sha256(source.encode()).hexdigest() != old['root_sha256']:
                    raise ValueError(f'Challenge differs from historical evidence: {left},{right}')
                req = dict(pair=[left,right], native=old['native'], rules=rules)
                sink.write(json.dumps(dict(req,source=source)) + '\n')
                ledger.append(dict(req,moduleSha256=old['root_sha256']))
                counts[old['native']] += 1
        if counts != {'SAT':105, 'UNSAT':1234}:
            raise ValueError(f'Incomplete challenge set: {counts}')
        replay = repo/'scripts/proven-rules/tests/PooledReplay.java'
        classes = tmp/'test-classes'
        classes.mkdir()
        deps = os.pathsep.join(map(str, (jar, repo/'lib/*')))
        subprocess.run(['javac','--release','17','-proc:none','-cp',deps,'-d',classes,replay], check=True)
        result = subprocess.run(['java','-ea','-Xmx512m','-XX:ActiveProcessorCount=1','-Dorg.slf4j.simpleLogger.defaultLogLevel=warn',
            '-cp',os.pathsep.join([str(classes),deps]),'is.fivefivefive.CanDis.augmentation.PooledReplay',
            fixture,tmp/'pair.als'], check=True, text=True, stdout=subprocess.PIPE)
        if 'PASS: packaged readers reproduced all 1,234 rule matches and 105 SAT controls.' not in result.stdout:
            raise ValueError('Missing PooledReplay completion')
    (output/'verified-controls.jsonl').write_text(''.join(json.dumps(r,sort_keys=True)+'\n' for r in ledger))
    receipt = dict(matched=counts, total=len(ledger), historicalPairsSha256=sha256(data/'pairs.csv.gz'),
                   jarSha256=sha256(jar), verifierSha256=sha256(replay),
                   controlsSha256=sha256(output/'verified-controls.jsonl'))
    (output/'receipt.json').write_text(json.dumps(receipt,indent=2,sort_keys=True)+'\n')
    print(result.stdout, end='')

if __name__ == '__main__':
    main()
