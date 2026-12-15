"""Seal the completed local controls once, before admission. No experiment is started."""
from pathlib import Path
import ast,hashlib,json
from settings import HERE,check,sha
seal=HERE/'preflight/driver-hashes.json'
check(not (HERE/'preflight/freeze.json').exists(),'Cannot change a frozen run')
items=[*HERE.glob('*.py'),*HERE.glob('*.sh'),HERE/'bin/jdk-driver',HERE/'PooledReplay.java',*HERE.glob('export/*.py'),*HERE.glob('verification/*.py'),*HERE.glob('preflight/*.json')]
items=[p for p in items if p.name not in ('driver-hashes.json','freeze.json')]
for p in items:
    if p.suffix=='.py' or p.name=='jdk-driver':ast.parse(p.read_text())
seal.write_text(json.dumps({str(p.relative_to(HERE)):sha(p) for p in sorted(items)},sort_keys=True,indent=2)+'\n')
