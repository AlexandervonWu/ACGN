"""Reconcile source declarations and bounded slot measurements, then count distinct units."""
import csv
import gzip
import hashlib
import json
import sys
from collections import Counter, defaultdict, namedtuple
from pathlib import Path

here = Path(__file__).resolve().parent
work, original, plan, prior, export = map(Path, sys.argv[1:])
big = {527,532,533,534,537,545,546}

def records(file, sep=','):
    with (gzip.open if file.suffix=='.gz' else open)(file, 'rt', newline='') as f:
        yield from csv.DictReader(f, delimiter=sep)

def digest(file):
    return hashlib.sha256(file.read_bytes()).hexdigest()

def tsv(job, kind):
    return records(work/job/(kind+'.tsv'),'\t')

Row = namedtuple('Row', 'barrier passes visits single multi caps anyMixed repeatedMixed mixed mixedInitial prepared mixedVisits commutative domain operand uniformPrepared uniformLost')

def observation(r):
    v = Row(r['barrier'], *(int(r[n]) for n in Row._fields[1:]))
    assert v.single + v.multi == v.passes and v.visits >= v.passes + v.multi
    assert v.mixedInitial <= 1 and v.mixedInitial <= v.mixed <= v.anyMixed
    assert v.commutative <= v.prepared <= v.mixed <= v.passes
    assert v.prepared + v.uniformPrepared <= v.multi
    assert v.mixedVisits >= v.mixed + v.prepared
    assert v.domain + v.operand <= v.mixedVisits - v.mixed
    assert not (v.domain or v.operand) or v.prepared
    return v

def group(sides):
    if any(v.domain or v.operand for v in sides): return 'pruned'
    if any(v.prepared for v in sides): return 'checkedNoLoss'
    if any(v.mixed for v in sides): return 'mixedNoCompetition'
    if any(v.anyMixed for v in sides): return 'mixedBelowRoot'
    return 'noMixedBlock'

totals = defaultdict(Counter)
def count(cohort, sides, weight=1):
    c = totals[cohort]
    c['units'] += weight
    c['sides'] += weight*len(sides)
    c[group(sides)] += weight
    for field in Row._fields[1:]:
        n = sum(getattr(v,field) for v in sides)
        if n:
            c['has_'+field] += weight
            c['total_'+field] += weight*n
    if any(v.domain or v.operand for v in sides) and not any(v.mixedInitial for v in sides):
        c['prunedOnlyAfterRewrite'] += weight
    if group(sides)=='mixedBelowRoot' and len(sides)==1:
        c['barrier_'+sides[0].barrier] += weight

def measure_original():
    study = here.parents[2]/'experimental-results/v3.8.3/headline'
    base = list(records(study/'ablation-distances.csv.gz'))
    paired = {}
    for r in tsv('final-original','pairs'):
        i = int(r.pop('id'))
        assert i not in paired
        paired[i] = r
    seen = defaultdict(dict)
    for r in tsv('final-original','declarations'):
        i,j = int(r['id']),int(r['index'])
        assert j not in seen[i] and j in (0,1)
        assert r['name'] == base[i][('left','right')[j]]
        seen[i][j] = observation(r)
    assert len(base)==len(seen)==len(paired)==61598
    rows = []
    for i,(r,b) in enumerate(zip(records(original),base,strict=True)):
        assert r['relativePath']==b['path'] and r['leftPredicate']==b['left'] and r['rightPredicate']==b['right']
        assert all(r[k]==value for k,value in paired[i].items()), (i,paired[i],r)
        x,y = seen[i][0],seen[i][1]
        count('originalPairs',[x,y])
        count('originalLeft',[x])
        count('originalRight',[y])
        count('originalSides',[x])
        count('originalSides',[y])
        rows.append([i,group([x,y]),x.visits+y.visits,x.mixedVisits+y.mixedVisits,x.mixed+y.mixed,
                     x.prepared+y.prepared,x.domain+y.domain,x.operand+y.operand])
    with gzip.open(export/'original.csv.gz','wt') as f:
        w = csv.writer(f,lineterminator='\n')
        w.writerow('id group visits mixedVisits mixedPasses checks domain operand'.split())
        w.writerows(rows)
    print('original',totals['originalPairs'],flush=True)

def measure_extra():
    assert digest(plan)=='2acf40b5c449ed9262a9284c535d9d811265fe3c95f1d43383527ad5016e32eb'
    inputs = list(map(json.loads,plan.read_text().splitlines()))
    weights = Counter(r['rep'] for r in inputs)
    corpus = here.parents[3]/'classified-data'
    original_hashes = {digest(f) for f in corpus.rglob('*.als')}
    overlap = {r['id'] for r in inputs if r['sha256'] in original_hashes}
    assert len(overlap)==59832, len(overlap)
    expected = {int(r['representative']):r for r in records(prior/'ordinary/audit/modules.csv.gz')}
    seen, completed, names = {}, set(), {}
    pairfile = prior/'native/pair-comparisons.csv.gz'
    assert digest(pairfile)=='1b620b1b8e95bdf9e4baa3ec05462f40ec88277896a08c154b6fea86a3cd39a5'
    required = {(int(r['id']),r[k]) for r in records(pairfile) for k in ('left','right')}
    for job in ('final-ordinary','large','giant'):
        for m in tsv(job,'modules'):
            i = int(m['id'])
            assert i not in completed
            completed.add(i)
            if i not in big:
                base = expected[i]
                assert weights[i]==int(base['weight']) and inputs[i]['sha256']==base['sha256']
                if base['stage']=='parse':
                    assert m['status']=='parse'
                    totals['fileCounts']['parseFailures'] += weights[i]
                    totals['fileCounts']['failedRepresentatives'] += 1
                    continue
                assert base['stage']=='ok' and int(base['predicates'])==int(m['value'])
            assert m['status']=='OK',m
        for r in tsv(job,'declarations'):
            i,j = int(r['id']),int(r['index'])
            assert (i,j) not in seen
            v = observation(r)
            seen[i,j] = (r['name'],int(r['line']),int(r['arity']))
            k = i,r['name']
            if k in required:
                assert k not in names
                names[k] = v
            count('additionalRepresentatives',[v])
            count('additionalOccurrences',[v],weights[i])
            if i not in overlap:
                count('novelOccurrences',[v],weights[i])
                if i not in big: count('novelOrdinaryOccurrences',[v],weights[i])
            count('generatedOccurrences' if i in big else 'ordinaryOccurrences',[v],weights[i])
    assert completed==set(weights) and len(seen)==510792 and set(names)==required
    for r in records(prior/'ordinary/audit/predicates.csv.gz'):
        i = int(r['representative'])
        assert seen.pop((i,int(r['ordinal'])))==(r['name'],int(r['line']),int(r['arity']))
        assert weights[i]==int(r['weight'])
    for i in big:
        with (prior/'large'/f'{i}.jsonl').open() as f:
            meta = json.loads(next(f))
            assert inputs[i]['sha256']==meta['sha256']
            for block in map(json.loads,f):
                for j,p in enumerate(block['preds'],block['start']):
                    assert seen.pop((i,j))==(p['name'],p['line'],p['arity'])
    assert not seen
    for p in records(pairfile):
        i = int(p['id'])
        assert weights[i]==int(p['weight']) and inputs[i]['path']==p['path']
        pair = [names[i,p[k]] for k in ('left','right')]
        count('additionalPairRepresentatives',pair)
        count('additionalPairOccurrences',pair,weights[i])
        if i not in overlap: count('novelPairs',pair,weights[i])
        if p['rawIdentical']=='False': count('additionalRawDistinctPairs',pair,weights[i])
    totals['fileCounts'].update({'paths':len(inputs),'representatives':len(weights)})
    assert totals['additionalOccurrences']['units']==911713
    assert totals['additionalPairOccurrences']['units']==94385
    print('additional',totals['additionalOccurrences'],flush=True)

measure_original()
measure_extra()
(export/'counts.json').write_text(json.dumps(totals,sort_keys=True,indent=2)+'\n')
