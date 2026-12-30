"""Recount the portable original pair ledger and validate aggregate tables."""
import csv
import gzip
import json
from collections import Counter
from pathlib import Path
from statistics import mean

if not __debug__:
    raise SystemExit('Run with assertions enabled')
here = Path(__file__).resolve().parent
read = lambda name: json.loads((here/name).read_bytes())
counts = read('counts.json')
outcomes = read('retained.json')
times = read('typed-breakdown.json')
stages = ['noMixedBlock','mixedBelowRoot','mixedNoCompetition','checkedNoLoss','pruned']
print('Cohort | units | eligible | competed | pruned | trees avoided')
for key,s in counts.items():
    c = Counter(s)
    if key=='fileCounts':
        assert c==dict(paths=74319,representatives=48762,parseFailures=599,failedRepresentatives=581)
        continue
    assert c['units']==sum(c[n] for n in stages)
    assert c['has_prepared']==c['pruned']+c['checkedNoLoss']
    assert c['has_mixed']==c['has_prepared']+c['mixedNoCompetition']
    assert c['has_anyMixed']==c['has_mixed']+c['mixedBelowRoot']
    assert c['total_passes']==c['total_single']+c['total_multi']
    assert c['has_mixedInitial']<=c['has_mixed']
    skipped = c['total_operand']+c['total_domain']
    print(key,c['units'],c['has_mixed'],c['has_prepared'],c['pruned'],skipped)
    if key in outcomes:
        r = Counter(outcomes[key])
        assert r['checkedSides']==c['has_prepared'] and r['prunedSides']==c['pruned']
        assert r['noSkipMissed']+r['noSkipNoLoss']==c['checkedNoLoss']
        assert r['pruned']==skipped
        assert r['comparisons']==c['total_mixedVisits']-c['total_mixed']
        assert r['comparisons']==r['pruned']+r['win']+r['tie']+r['loss']
        for outcome in ('win','tie','loss'):
            assert r[outcome]==sum(n for k,n in r.items() if k.startswith(outcome+'/'))
for ledger in (counts,outcomes):
    assert Counter(ledger['generatedOccurrences'])+Counter(ledger['ordinaryOccurrences'])==ledger['additionalOccurrences']
assert counts['additionalPairOccurrences']['units']==94385
assert counts['additionalOccurrences']['units']==911713
assert counts['additionalRepresentatives']['units']==510792
with gzip.open(here/'original.csv.gz','rt') as f:
    rows = list(csv.DictReader(f))
assert len(rows)==61598
n = counts['originalPairs']
assert Counter(r['group'] for r in rows)==times['pairs']=={k:n[k] for k in stages}
for i,r in enumerate(rows):
    assert int(r['id'])==i
    assert (int(r['domain'])+int(r['operand'])>0)==(r['group']=='pruned')
    assert int(r['checks'])<=int(r['mixedPasses'])<=int(r['mixedVisits'])<=int(r['visits'])
for field,key in zip(('visits','mixedVisits','mixedPasses','checks','domain','operand'),
                     ('visits','mixedVisits','mixed','prepared','domain','operand'),strict=True):
    assert sum(int(r[field]) for r in rows)==n['total_'+key]
jars = [s['jar'] for s in read('../regression.json')['runs']]
for kind in ('natural','isolated'):
    observations=times[kind]
    if kind=='natural':
        expected=[(file,r) for file in ('repeats.json','replication.json')
                  for r in read('../'+file) if r['arm']=='slotted-egraph-typed']
        for z,(name,r) in zip(observations,expected,strict=True):
            assert (z['series'],z['index'],z['jar'])==(name,r['i'],r['jar'])
            for stat in ('adapter','engine','comparison'):
                assert sum(v[stat+'Ns'] for v in z['byGroup'].values())==round(r[stat+'CpuSeconds']*1e9)
    else:
        assert [(z['block'],z['version']) for z in observations]==[(b,v) for b in range(4) for v in (0,1)]
    for metric in ('comparisonNs','comparisonBytes') if kind=='isolated' else ('comparisonNs',):
        print(kind,metric,'in millions, v3.8.3, candidate, relative change, faster or smaller blocks')
        for group in stages+['all']:
            a,b=([sum(v[metric] for k,v in row['byGroup'].items() if group in (k,'all'))/1e6
                  for row in observations if (row.get('version')==i if kind=='isolated' else row['jar']==jars[i])]
                 for i in (0,1))
            print(group,round(mean(a),3), round(mean(b),3), f'{mean(b)/mean(a)-1:+.2%}',
                  sum(y<x for x,y in zip(a,b,strict=True)), 'of',len(a))
