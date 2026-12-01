"""Replay the 382 frozen directions from a clean CanDis producer checkout with JDK 17."""
import argparse
import hashlib
import json
from pathlib import Path
import sys
import subprocess

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--repo',required=True,type=Path)
p.add_argument('--classes',type=Path)
p.add_argument('--output',type=Path)
p.add_argument('--captured',type=Path,help='Verify original enrollment captures under a named external run')
opts=p.parse_args()
root=Path(__file__).resolve().parent
sys.path[:0]=[str(opts.repo.resolve()/'scripts'),str(opts.repo.resolve()/'scripts/binder-multiplicity')]
from rotation_source import verify as verify_source
from verify_binder_multiplicity_cohort import checked_rows,native_program,validate_row,run,require

def sha(blob):
    return hashlib.sha256(blob).hexdigest()

inventory=json.loads((root/'inventory.json').read_bytes())
uncleared=scores=preserved=total=0
for name,m in inventory.items():
    d=root/name
    endpoints=(d/'endpoints.json').read_bytes()
    pair_data=(d/'pairs.tsv').read_bytes()
    baseline=(d/'v48.jsonl').read_bytes()
    require((sha(endpoints),sha(pair_data),sha(baseline))==(m['endpoints'],m['pairs'],m['prior']),'Enrollment hash '+name)
    pairs=[tuple(line.split('\t')) for line in pair_data.decode().splitlines()]
    old={tuple(x['pair']):x for line in baseline.splitlines() if (x:=json.loads(line))}
    require(len(pairs)==len(old)==m['directions'] and set(pairs)==old.keys(),'Endpoint enrollment '+name)
    if opts.captured:
        out=opts.captured/name if name in ('rotations-112','renamed-32') else opts.captured.with_name(opts.captured.name+'-'+name)
    else:
        require(opts.classes and opts.output, 'Provide --classes and --output for a new run')
        out=opts.output/name
        run(out,opts.classes,1,endpoints,pairs)
    source_expressions=json.loads(endpoints)
    costs={}
    for key,row in checked_rows(out,pairs,m['endpoints'],m['pairs']):
        total+=1
        validate_row(row,None)
        if name in ('rotations-112','renamed-32'):
            verify_source(source_expressions,row)
        costs[key]=row['fast']
        prev=old[key]
        require(row['fast']==row['certified'] and row['status']=='MATCHED',f'Unresolved {name} {key}')
        if prev['status']=='MATCHED':
            require(row['fast']==prev['fast']==prev['certified'] and sha(native_program(key,row))==prev['programSha256'],f'Changed prior match {name} {key}')
            preserved+=1
        else:
            uncleared+=1
        scores+=prev['fast']!=prev['certified']
    if name=='siblings':
        subprocess.run([sys.executable,'-B',root/'sibling_source.py',opts.repo.resolve(),out],check=True)
    require(all(v==costs[k[::-1]] for k,v in costs.items()),'Unequal reverse scalar '+name)
    print(f'{name}: {len(costs)} directions MATCHED',flush=True)
require((total,preserved,uncleared,scores)==(382,280,102,14),'Wrong previous/current inventory')
print(json.dumps(dict(directions=total,matched=total,priorMatchedPreserved=preserved,previouslyUnmatched=uncleared,previousScalarDisagreements=scores,currentScalarDisagreements=0)))
