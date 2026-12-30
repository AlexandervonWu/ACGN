"""Separate gains from recursion, ordered bodies and immutable headers."""
from collections import Counter, defaultdict
from pathlib import Path
import csv, gzip, json, sys

here = Path(__file__).resolve().parent
base = here.parent/'mixed-prefix/natural'
work, plan = map(Path, sys.argv[1:])
out = work/'summary'
before = json.loads((base/'counts.json').read_text())
after = json.loads((out/'counts.json').read_text())
retained = json.loads((base/'retained.json').read_text())
assert before.keys() == after.keys()
mutable = {'pruned', 'checkedNoLoss', 'prunedOnlyAfterRewrite', 'total_operand', 'has_operand',
           'total_uniformLost', 'has_uniformLost'}
for cohort, old in before.items():
    new = after[cohort]
    for field in (old.keys() | new.keys()) - mutable:
        assert old.get(field) == new.get(field), (cohort, field)
    for field in ('pruned', 'total_operand', 'total_uniformLost'):
        assert old.get(field, 0) <= new.get(field, 0)
weights = Counter(r['rep'] for r in map(json.loads, plan.read_text().splitlines()))
totals, pairs = defaultdict(Counter), defaultdict(Counter)
def decisions(r):
    c = Counter({k:int(r[k]) for k in ('oldMixed','flatMixed','strictMixed','tiesMixed',
          'oldUniform','flatUniform','strictUniform','tiesUniform','passes','visits')})
    c['competitors'] = int(r['mixedVisits'])-int(r['mixed'])
    c['newMixed'] = int(r['domain']) + int(r['operand'])
    c['newUniform'] = int(r['uniformLost'])
    c['winsMixed'] = c['competitors']-c['tiesMixed']-c['strictMixed']
    assert c['winsMixed'] >= 0
    for suffix in ['Mixed','Uniform']:
        assert 0 <= c['old'+suffix] <= c['flat'+suffix] <= c['new'+suffix] <= c['strict'+suffix]
        c['recursive'+suffix] = c['new'+suffix]-c['flat'+suffix]
        c['otherGain'+suffix] = c['flat'+suffix]-c['old'+suffix]
        c['missed'+suffix] = c['strict'+suffix]-c['new'+suffix]
    return c
def add(cohort, c, weight=1):
    t = totals[cohort]
    t['units'] += weight
    for k,v in c.items():
        if v:
            t[k] += weight*v
            if k.endswith(('Mixed','Uniform')): t['has_'+k] += weight
    if c['strictMixed'] and not c['newMixed']: t['unprunedWithLoss'] += weight
    if c['competitors'] and not c['strictMixed']: t['noStrictLoss'] += weight
    if c['newMixed'] and not c['oldMixed']: t['firstSkipMixed'] += weight

for job in ('final-original','final-ordinary','large','giant'):
    with (work/job/'declarations.tsv').open() as f:
        for r in csv.DictReader(f, delimiter='\t'):
            i = int(r['id'])
            c = decisions(r)
            if job == 'final-original':
                pairs[i].update(c)
                add('originalSides', c)
            else:
                add('additionalRepresentatives', c)
                add('additionalOccurrences', c, weights[i])
                add('ordinaryOccurrences' if job == 'final-ordinary' else 'generatedOccurrences', c, weights[i])
                if job != 'final-ordinary': add('module'+str(i), c)
with (out/'groups.csv.gz').open('wb') as raw, gzip.open(raw, 'wt') as f:
    w = csv.writer(f, lineterminator='\n')
    w.writerow(['id','class','addedMixed','addedUniform'])
    for i in range(61598):
        c = pairs.pop(i)
        add('originalPairs', c)
        dm, du = c['newMixed']-c['oldMixed'], c['newUniform']-c['oldUniform']
        group = ('nestedMixed' if c['recursiveMixed'] else 'otherMixed' if dm else
                 'newUniform' if du else 'sameSkips')
        w.writerow([i,group,dm,du])
assert not pairs
for cohort,t in totals.items():
    if cohort not in before: continue
    a,b = before[cohort], after[cohort]
    assert t['units'] == b['units'] and t['passes']==b['total_passes'] and t['visits']==b['total_visits']
    for tag,u in [('old',a),('new',b)]:
        assert t[tag+'Mixed'] == u.get('total_domain',0)+u.get('total_operand',0)
        assert t[tag+'Uniform'] == u.get('total_uniformLost',0)
        assert t['has_'+tag+'Mixed'] == u.get('pruned',0)
    if cohort in retained:
        r = retained[cohort]
        assert t['competitors']==r['comparisons'] and t['oldMixed']==r['pruned']
        assert t['strictMixed']==r['loss']+r['pruned'] and t['tiesMixed']==r.get('tie',0)
        assert t['winsMixed']==r.get('win',0)
(out/'decisions.json').write_text(json.dumps(totals, indent=2, sort_keys=True)+'\n')
