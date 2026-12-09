"""Join both directions of each archived witness to fresh native scores by source selectors."""
from collections import Counter
from pathlib import Path
import sys,json
from settings import REPO,sha,check
def run(current):
    baseline=REPO/'docs/experimental-results/v3.6-preview/headline/paid-rank-witnesses-replays.jsonl'
    def indexed(path):
        by_key={}
        with path.open() as source:
            for line in source:
                r=json.loads(line)
                key=tuple(r[f] for f in ('submission','predicate','reference','referencePredicate','direction'))
                check(key not in by_key,'Repeated witness '+str(key))
                check(r['passed'] and r['status']=='MATCHED' and r['fastDistance']==r['certifiedDistance']==r['expected'],'Unverified current or held witness '+str(key))
                by_key[key]=r
        return by_key
    prior,live=indexed(baseline),indexed(current/'native-replays.jsonl')
    check(prior.keys()==live.keys() and len(live)==938,'Witness cohort changed')
    delta=[];counts=Counter()
    for k,now in live.items():
        old=prior[k]
        if old['expected']!=now['expected']:
            delta.append(dict(pair=k,previous=old['expected'],current=now['expected']))
            counts['lower' if now['expected']<old['expected'] else 'higher']+=1
    (current/'comparison-v36.json').write_text(json.dumps(dict(directions=len(live),changes=delta,
        changedDirections=len(delta),movement=dict(counts),previousSha256=sha(baseline),
        currentSha256=sha(current/'native-replays.jsonl')),indent=2)+'\n')
if __name__=='__main__':run(Path(sys.argv[1]))
