"""Group main-thread JFR samples by the nearest Slotted stack frame."""
from pathlib import Path
import gzip, json, sys
from collections import Counter
data=json.load(gzip.open(sys.argv[1]))
cpu,alloc=Counter(),Counter()
for e in data['recording']['events']:
    v=e['values']
    if (v.get('sampledThread') or v.get('eventThread') or {}).get('javaName')!='main': continue
    frames=(v.get('stackTrace') or {}).get('frames',[])
    k='other'
    for f in frames:
        m=f['method']
        owner=m['type']['name'].split('/')[-1]
        if owner.startswith(('SlotPermutationSearch','SlotCanonicalizer')):
            k=owner+'.'+m['name']
            break
    if e['type']=='jdk.ExecutionSample': cpu[k]+=1
    if e['type']=='jdk.ObjectAllocationSample': alloc[k]+=v['weight']
print(json.dumps(dict(samples=cpu,sampledBytes=alloc),indent=2,sort_keys=True))
