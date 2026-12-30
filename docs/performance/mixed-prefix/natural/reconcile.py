"""Check the two per-declaration censuses and account for every mixed-root competitor."""
import csv
import json
import sys
from collections import Counter,defaultdict
from pathlib import Path

work, plan, export = map(Path, sys.argv[1:])
weights=Counter(r['rep'] for r in map(json.loads,plan.read_text().splitlines()))
def records(job,file):
    with (work/job/(file+'.tsv')).open() as f:
        yield from csv.DictReader(f,delimiter='\t')

def key(r):
    return int(r['id']), int(r['index'])

def account(bucket, r, outcomes, w):
    n = int(r['mixedVisits']) - int(r['mixed'])
    losses = int(r['domain']) + int(r['operand'])
    assert n==sum(outcomes.values())+losses
    assert (n>0)==(int(r['prepared'])>0)
    if n==0: return
    bucket['checkedSides']+=w
    bucket['comparisons']+=w*n
    bucket['pruned']+=w*losses
    bucket['prunedSides']+=w*(losses>0)
    for reason,count in outcomes.items():
        bucket[reason]+=w*count
        bucket[reason.split('/',1)[0]]+=w*count
    missed=sum(count for reason,count in outcomes.items() if reason.startswith('loss/'))
    if not losses:
        bucket['noSkipMissed' if missed else 'noSkipNoLoss']+=w
    if int(r['mixedVisits'])==2*int(r['mixed']) and r['mixed']==r['prepared']:
        bucket['exactlyTwoEveryTime']+=w

results=defaultdict(Counter)
for job,first in [('original','final-original'),('ordinary','final-ordinary'),('large','large'),('giant','giant')]:
    prior={key(r):r for r in records(first,'declarations')}
    retained=defaultdict(Counter)
    for r in records('detail-'+job,'retained'):
        assert key(r) in prior and int(r['count'])>0
        retained[key(r)][r['reason']]+=int(r['count'])
    for r in records('detail-'+job,'declarations'):
        k=key(r)
        assert prior.pop(k)==r, k
        outcomes=retained.pop(k,{})
        if job=='original':
            account(results['originalSides'],r,outcomes,1)
        else:
            weight=weights[k[0]]
            account(results['additionalRepresentatives'],r,outcomes,1)
            account(results['additionalOccurrences'],r,outcomes,weight)
            account(results['ordinaryOccurrences' if job=='ordinary' else 'generatedOccurrences'],r,outcomes,weight)
    assert not prior and not retained
    print('Verified',job,flush=True)
counts=json.loads((export/'counts.json').read_text())
for cohort,stats in results.items():
    c=counts[cohort]
    assert c['has_prepared']==stats['checkedSides']
    assert c['total_mixedVisits']-c['total_mixed']==stats['comparisons']
    assert c.get('total_domain',0)+c.get('total_operand',0)==stats['pruned']
    assert stats['pruned']+stats['win']+stats['tie']+stats['loss']==stats['comparisons']
(export/'retained.json').write_text(json.dumps(results,sort_keys=True,indent=2)+'\n')
