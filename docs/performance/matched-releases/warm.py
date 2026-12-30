"""Matched warm representation CPU and bytes from verified v3.8.3 observer schedules."""
from collections import defaultdict
import csv
import hashlib
import json
from pathlib import Path
from statistics import median
import sys

from paired import analyze, collect

def summarize(rows):
    by_group = defaultdict(lambda: defaultdict(dict))
    for r in rows:
        pair=by_group[r['group']][r['block']]
        if r['side'] in pair:
            raise ValueError('Duplicate group block')
        pair[r['side']]=r
    result = {}
    for group, indexed in sorted(by_group.items()):
        blocks=list(indexed.values())
        sizes={p['count'] for b in blocks for p in b.values()}
        if len(sizes)!=1 or len(blocks)!=12:
            raise ValueError('Group sizes differ')
        result[group]=dict(count=sizes.pop(), **{k:analyze(blocks,k,'A','B') for k in ['seconds','bytes','adapter']})
    return result

def digest(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()

def trials(root):
    fixed = {}
    schedules = {}
    for r in collect([root]):
        trial = root/'{block:02d}-{position}-warm-{side}'.format(**r)
        work = trial/'measure'
        if digest(work/'warm.csv')!=r['outputSha'] or digest(trial/'SlotAudit.java')!=r['observer']:
            raise ValueError('Observer or data changed')
        observed=defaultdict(list)
        with (work/'warm.csv').open() as file:
            for w in csv.DictReader(file):
                key=w['source'],w['predicate'],w['arm']
                observed[key].append(tuple(int(w[x]) for x in ('round','order','reprCpuNs','reprBytes','adaptCpuNs')))
                identity=tuple(w[x] for x in ('digest','bindings','types','family'))
                if fixed.setdefault(key,identity)!=identity:
                    raise ValueError('Different representations')
        if fixed.keys()!=observed.keys() or len(observed)!=520 or sum(map(len,observed.values()))!=5120:
            raise ValueError('Missing measurements')
        schedule=[r['observer'],*[digest(work/f'inputs-{i}.tsv') for i in range(5)]]
        groups=defaultdict(list)
        for key,values in sorted(observed.items()):
            arm=key[-1]
            n=int(fixed[key][1])
            expected=12 if n<=6 else 6 if n==7 else 4
            if (sorted(v[0] for v in values)!=list(range(expected)) or
                    sorted(v[1] for v in values)!=[0]*(expected//2)+[1]*(expected//2)):
                raise ValueError('Missing round or unequal order')
            schedule.append([(v[0],v[1]) for v in values])
            labels=[arm]
            if arm=='typed':
                labels.append('uniform' if fixed[key][2]=='1' else 'mixed')
            labels.append(labels[-1]+('Small' if n<=5 else 'Large'))
            if arm=='typed' and int(fixed[key][2])==n:
                labels.append('distinct')
            if arm=='untyped' and n<=4 and int(fixed[key][2])>1:
                labels.append('shortUntyped')
            for label in labels:
                groups[label].append(tuple(median(v[i] for v in values) for i in (2,3,4)))
        if schedules.setdefault(r['block'],schedule)!=schedule:
            raise ValueError('Mismatched schedules')
        for label,group in sorted(groups.items()):
            yield dict(block=r['block'],position=r['position'],side=r['side'],group=label,count=len(group),
                       seconds=sum(x for x,y,z in group)/1e9,bytes=sum(y for x,y,z in group),
                       adapter=sum(z for x,y,z in group)/1e9)

if __name__=='__main__':
    target=Path(sys.argv[1])
    if sys.argv[2]=='--check':
        data=json.loads(target.read_text())
        if summarize(data['rows'])!=data['summary']:
            raise ValueError('Changed summary')
        print('Verified warm summaries')
    else:
        rows=list(trials(Path(sys.argv[2])))
        with target.open('x') as out:
            json.dump(dict(rows=rows,summary=summarize(rows)),out,sort_keys=True,indent=2)
            out.write('\n')
