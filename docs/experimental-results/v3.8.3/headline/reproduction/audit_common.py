import hashlib,json,re
from pathlib import Path

def require(condition,message):
    if not condition:
        raise ValueError(message)

def sha(path):
    with path.open('rb') as stream:
        h=hashlib.sha256()
        for block in iter(lambda: stream.read(1024*1024),b''):
            h.update(block)
        return h.hexdigest()

def write(path,data):
    path.write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')

import csv
import gzip

VERSION = 'fixed-command-source-v2-predicate-rules'

def read(path):
    with (gzip.open(path,'rt') if path.suffix=='.gz' else path.open()) as f:
        return json.load(f)

def rows(path):
    with (gzip.open(path,'rt',newline='') if path.suffix=='.gz' else path.open(newline='')) as f:
        yield from (csv.DictReader(f) if '.csv' in path.suffixes else map(json.loads,f))

def artifacts(manifest):
    result = {item['path']:item for item in manifest['artifacts']}
    require(len(result)==len(manifest['artifacts']), 'Duplicate artifact')
    return result

def producer(m):
    return dict(runId=m['runId'],commit=m['git']['commit'],jarSha256=m['experimentJar']['sha256'])

def verify_keys(row, kind, equal):
    left,right=(row[side+kind+'Key'] for side in ('left','right'))
    require(all(type(v) is str and re.fullmatch('[0-9a-f]{64}',v) for v in (left,right)),
            'Expected SHA-256 '+kind+' keys')
    if equal is not None:require((left==right)==equal,'Bad '+kind+' equivalence')
    return left,right
