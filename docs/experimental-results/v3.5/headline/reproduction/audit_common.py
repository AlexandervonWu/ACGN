import hashlib,json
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
