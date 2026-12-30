"""Recompute the portable comparisons and check cohort and independent evidence."""
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path

import paired
import profile_summary
import strata
import warm

ROOT = Path(__file__).resolve().parent
STUDY = ROOT/'study'
RELEASE = ROOT.parents[1]/'experimental-results/v3.8.4'

def load(path):
    return json.loads(path.read_bytes())

def require(test, reason):
    if not test:
        raise ValueError(reason)

def check_study(report):
    run = report['runs'][1]
    prior = load(RELEASE/'regression.json')
    require(report['runs'][0]==prior['runs'][1], 'Incorrect baseline')
    for key in ['datasetSha256','paired','ranking','referenceLedgers','synthetic']:
        require(report[key]==prior[key],key)
    for key,count in [('egraph_ablation',7),('capability_benchmark/arms',7),('slot-typing-natural',2)]:
        require(len(report[key])==count and report[key].keys()==prior[key].keys(),key)
        for arm,record in report[key].items():
            original=prior[key][arm]
            for field in ['changedValues','rows','zeros','distanceSum']:
                require(record[field]==original[field], (key,arm,field))
            for field in ['wallSeconds','engineCpuSeconds']:
                require(record[field][0]==original[field][1], (key,arm,field))

    audit = STUDY/'independent'
    result = load(audit/'result.json')
    require(set(result['evidence'])=={'grid.json','ranking.json','natural.json'}, 'Audit coverage')
    for name,sha in result['evidence'].items():
        require(hashlib.sha256((audit/name).read_bytes()).hexdigest()==sha,name)
    control = load(STUDY/'reference-checks.json')
    require(control['disagreements']==0 and control['scalarPairs']==124207 and
            control['oracleLinks']==4142 and control['staticTemporalCases']==17,'Reference replay')
    for record in [result,control['producer']]:
        require((record['runId'],record['commit'],record['jarSha256'])==
                (run['runId'],run['commit'],run['jar']), 'Producer mismatch')
    natural = load(audit/'natural.json')
    grid = load(audit/'grid.json')
    rank = load(audit/'ranking.json')
    for item in (result,control,natural,grid,rank):
        require(item['status']=='VERIFIED', 'Unverified audit')
    require(natural['pairedNativeMatched']==61598 and not natural['capabilityInconclusive'],'Native checks')
    require(grid['observations']==1080 and grid['matchedSuccessfulPredicates']==540,'Trial counts')
    require(rank['referenceScores']==1849678 and not rank['numericRankingDisagreements'],'Ranking parity')
    spec=importlib.util.spec_from_file_location('load_report', RELEASE/'load_report.py')
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    samples=json.loads(gzip.decompress((STUDY/'load-samples.json.gz').read_bytes()))
    measured=list(map(module.summarize,samples))
    require(measured==load(STUDY/'load.json') and [m['runId'] for m in measured]==
            [r['runId'] for r in report['runs']], 'Stage timing')

def check_trials(name,pins):
    data=load(ROOT/f'{name}-results.json')
    sides=data['sides']
    expected=[]
    for stem in (['fast','fast2'] if name=='fast' else [name]):
        plan=load(ROOT/f'{stem}.json')
        require(plan['jars']=={s:pins[s] for s in sides} and not plan['profile'],stem)
        expected.extend((stem,i,j,arm,side) for i,(arm,order) in enumerate(plan['blocks'])
                        for j,side in enumerate(order))
    rows=data['rows']
    require([(r['plan'],r['block'],r['position'],r['arm'],r['side']) for r in rows]==expected,name)
    require(paired.summarize(rows,*sides)==data['summary'],name)
    for row in rows:
        rank=row['arm']=='rank'
        require(row['wait']>=(90 if rank else 6),'Insufficient admission')
        if rank:
            require(row['orderedScores']==1849678 and row['rows']==row['rewardRows']==42820
                    and row['nearestDistanceSum']==607091 and len(row['phases'])==7,name)
        else:
            require(row['rows']==(5500 if row['arm']=='capability' else 61598),name)
    if name in ('rank','ranking'):
        members=load(ROOT/f'{name}-membership.json')
        reference=members['reference']
        require(reference['questions']==181 and reference['references']==4323 and reference['retries']==0,name)
        require(members['results']=={f"{p}/{i:02d}-{j}-rank-{s}":reference for p,i,j,a,s in expected},name)
    print(name, len(rows), 'verified processes')

def main():
    report=load(STUDY/'regression.json')
    check_study(report)
    pins={k:r['jar'] for k,r in zip('AB',load(RELEASE/'regression.json')['runs'],strict=True)}
    pins['C']=report['runs'][1]['jar']
    for name in ['fast','rank','slots','capability','graphs','ranking','replicate','controlslots','raw']:
        check_trials(name,pins)
    s=load(ROOT/'strata.json')
    require(s['groupsSha']==strata.census()[1] and s['counts']==strata.COUNTS
            and s['jars']==strata.PLAN['jars'] and strata.summarize(s['rows'])==s['summary'],'Slotted groups')
    schedule=load(ROOT/'warm.json')
    for f in ['warm','primed']:
        data=load(ROOT/f'{f}-results.json')
        require(warm.summarize(data['rows'])==data['summary'],f)
        require(data['summary']['distinct']['count']==70 and
                data['summary']['shortUntyped']['count']==60, 'Synthetic subgroups')
        if f=='primed':
            require(data['jars']==schedule['jars'],'Observer pins')
        else:
            require(all(data['summary'][a]['count']==260 for a in ('typed','untyped')),f)
        expected={(i,j,s) for i,(_,order) in enumerate(schedule['blocks']) for j,s in enumerate(order)}
        for group in data['summary']:
            trials={(r['block'],r['position'],r['side']) for r in data['rows'] if r['group']==group}
            require(trials==expected, (f,group))
    profiles=load(ROOT/'profile-results.json')
    require(profile_summary.shares(profiles['raw'])==profiles['percent'],'Sampling')
    print('Matched summaries and independent checks verified')

if __name__=='__main__':
    main()
