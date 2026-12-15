"""Independently reconstruct the full paid cohort and check every source, reference identity, and expected score."""
import argparse,bisect,collections,csv,gzip,hashlib,json,sys
from array import array
from pathlib import Path
def check(condition,message):
    if not condition:raise ValueError(message)
def sha(path):
    with path.open('rb') as f:
        h=hashlib.sha256()
        for block in iter(lambda:f.read(1048576),b''):h.update(block)
    return h.hexdigest()
def jrows(path):
    with gzip.open(path,'rt') as f:yield from map(json.loads,f)
def tsv(path):
    with path.open(newline='') as f: yield from csv.DictReader(f,delimiter='\t')
def jsonfile(path):
    return json.loads(path.read_bytes())
def atomic(path,obj):
    tmp=path.with_suffix(path.suffix+'.tmp');tmp.write_text(json.dumps(obj,indent=2,sort_keys=True)+'\n');tmp.replace(path)
