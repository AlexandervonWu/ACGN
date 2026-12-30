"""Matched B/A log ratios, descriptive order effects and two-sided t intervals."""
from collections import defaultdict
import hashlib
import json
import math
from pathlib import Path
from statistics import mean, stdev
import sys

# Critical values for the planned fixed numbers of independent pairs.
T975 = {3:3.182446305, 5:2.570581836, 7:2.364624252, 11:2.200985160, 15:2.131449546}

def percent(log_change):
    return 100 * math.expm1(log_change)

def analyze(blocks, key, a, b):
    x = [p[a][key] for p in blocks]
    y = [p[b][key] for p in blocks]
    diffs = [math.log(j/i) for i,j in zip(x,y,strict=True)]
    avg = mean(diffs)
    half = T975[len(diffs)-1] * stdev(diffs) / math.sqrt(len(diffs))
    by_order = {s: [d for p,d in zip(blocks,diffs,strict=True) if p[s]['position'] == 0] for s in [a,b]}
    if len(by_order[a]) != len(by_order[b]):
        raise ValueError('Unbalanced block order')
    return dict(means={a:mean(x), b:mean(y)}, pairs=len(blocks),
                percent=percent(avg), lower95=percent(avg-half), upper95=percent(avg+half),
                faster=sum(d<0 for d in diffs), minPercent=percent(min(diffs)), maxPercent=percent(max(diffs)),
                first={s:percent(mean(ds)) for s,ds in by_order.items()})

def summarize(rows,a,b):
    groups = defaultdict(lambda: defaultdict(dict))
    for row in rows:
        if row['status'] or row['errors'] or row['changedValues']:
            raise ValueError('Unverified results')
        pair = groups[row['arm']][row['plan'],row['block']]
        if row['side'] in pair:
            raise ValueError('Duplicate result')
        pair[row['side']] = {**row, **row.get('phases',{})}
    results = {}
    for arm,by_id in groups.items():
        blocks = list(by_id.values())
        for pair in blocks:
            if set(pair)!={a,b} or {r['position'] for r in pair.values()}!={0,1}:
                raise ValueError('Incomplete pair')
        fields = ['elapsed','cpu']
        fields += list(blocks[0][a]['phases']) if arm=='rank' else ['wall','engineCpu','parseCpu']
        results[arm] = {key:analyze(blocks,key,a,b) for key in fields}
        results[arm]['otherCpu'] = {s:mean(p[s]['otherCpu'] for p in blocks) for s in [a,b]}
    return results

def collect(folders):
    environment = None
    for f in folders:
        if not (f/'complete.json').is_file():
            raise ValueError(f'Incomplete measurement {f}')
        manifest = json.loads((f/'manifest.json').read_text())
        if manifest.get('profile'):
            raise ValueError('Do not pool diagnostic runs')
        fixed = {k:v for k,v in manifest.items() if k!='blocks'}
        if environment is not None and fixed != environment:
            raise ValueError('Mismatched run configuration')
        environment = fixed
        raw = (f/'rows.jsonl').read_bytes()
        if hashlib.sha256(raw).hexdigest() != json.loads((f/'complete.json').read_bytes())['sha']:
            raise ValueError(f'Rows changed after completion in {f.name}')
        rows = list(map(json.loads,raw.splitlines()))
        wanted = [(i,j,arm,side) for i,(arm,order) in enumerate(manifest['blocks'])
                  for j,side in enumerate(order)]
        if [(r['block'],r['position'],r['arm'],r['side']) for r in rows]!=wanted:
            raise ValueError('Plan mismatch')
        for r in rows:
            # The driver already converted the JVM counters to seconds.
            yield dict(plan=f.name, **{k.removesuffix('Nanos'):v for k,v in r.items()})

if __name__=='__main__':
    out = Path(sys.argv[1])
    if sys.argv[2]=='--check':
        data=json.loads(out.read_bytes())
        if summarize(data['rows'],*data['sides']) != data['summary']:
            raise ValueError('Timing summary changed')
        print('Recomputed',len(data['rows']),'verified observations')
    else:
        sides=sys.argv[2:4]
        rows=list(collect(map(Path,sys.argv[4:])))
        data=dict(sides=sides,rows=rows,summary=summarize(rows,*sides))
        with out.open('x') as f:
            json.dump(data,f,indent=2,sort_keys=True)
            f.write('\n')
