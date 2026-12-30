"""Summarize matched CPU and allocation block totals against both baselines."""
from pathlib import Path
import json

here=Path(__file__).resolve().parent
def summarize(ns, size):
    assert len(ns)==len(size) and len(ns) in (6,12)
    result=dict(blocks=len(ns),cpuMs={s:sum(b[s] for b in ns)/len(ns)/1e6 for s in 'abc'})
    for baseline in 'ab':
        def percent(rows): return 100*(sum(r['c'] for r in rows)/sum(r[baseline] for r in rows)-1)
        differences=[percent([r]) for r in ns]
        result[baseline]=dict(cpu=percent(ns),bytes=percent(size),wins=sum(t<0 for t in differences),
                              low=min(differences),high=max(differences))
    return result

warm=json.loads((here/'warm.json').read_bytes())
summary={'grid':{},'natural':{}}
for k in ('typed','mixed','mixedUnchanged','mixedGained','uniform','uniformN8','untyped'):
    def metric(key):
        return [{s:r[k][s+key] for s in 'abc'} for r in warm]
    summary['grid'][k]=summarize(metric('Ns'),metric('Bytes'))
if (here/'natural.json').is_file():
    data=json.loads((here/'natural.json').read_bytes())
    for k in ['all','gained',*data['groups'],527,532]:
        def metric(field):
            rows=[{} for _ in data['order']]
            for r in data['original'] if isinstance(k,str) else data['modules']:
                if isinstance(k,str):
                    value=sum(v[field] for g,v in r['groups'].items() if k=='all' or k==g or
                              (k=='gained' and g!='sameSkips'))
                elif k==r['module']: value=r[field]
                else: continue
                assert r['side'] not in rows[r['block']]
                rows[r['block']][r['side']]=value
            return rows
        summary['natural'][str(k)]=summarize(metric('ns'),metric('bytes'))
for category,groups in summary.items():
    for k,r in groups.items():
        print(category, k, 'ms', *(round(r['cpuMs'][s],2) for s in 'abc'),
              *[(round(r[s]['cpu'],2),round(r[s]['bytes'],2),r[s]['wins']) for s in 'ab'])
if summary['natural']:
    (here/'summary.json').write_text(json.dumps(summary,indent=2,sort_keys=True)+'\n')
