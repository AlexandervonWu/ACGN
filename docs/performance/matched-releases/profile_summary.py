"""Extract inclusive JFR shares from profile.py exports in release, candidate order."""
import json
from pathlib import Path
import sys

METHODS = [
    'FormulaShape.toString',
    'RankedRules.unify',
    'TypedSlottedPortEGraph.checkInvariants',
    'TypedSlottedPortEGraph.validatePortInvocationsState',
    'TypedSlottedPortEGraph$ShapeExpectation.check',
    'AlloyOperatorPolicy.forShape -> ArityPolicy.exact',
    'TypedSlottedPortEGraph.checkInvariants -> EffectiveShapeCollisionCertificate.orientShapeEquation',
]

def extract(path):
    report = {}
    for event,data in json.loads(path.read_bytes()).items():
        weight = data['total']['weight']
        if sum(data['nearest'].values())!=weight or weight<=0:
            raise ValueError('JFR totals differ')
        selected = {}
        for method in METHODS:
            field = 'callers' if ' -> ' in method else 'inclusive'
            selected[method] = data[field].get(method,0)
        report[event]=dict(data['total'],included=selected)
    return report

def shares(raw):
    return {arm:{side:{event:{key:round(100*v/d['weight'],3) for key,v in d['included'].items()}
                       for event,d in report.items()} for side,report in pair.items()} for arm,pair in raw.items()}

if __name__=='__main__':
    target=Path(sys.argv[1])
    if sys.argv[2]=='--check':
        data=json.loads(target.read_bytes())
        if shares(data['raw'])!=data['percent']:
            raise ValueError('Profile share mismatch')
        print('Recomputed JFR shares')
    else:
        inputs=iter(map(Path,sys.argv[2:]))
        raw={arm:{side:extract(next(inputs)) for side in 'BC'} for arm in ('Fast','Certified')}
        if list(inputs):
            raise ValueError('Unexpected arguments')
        with target.open('x') as f:
            json.dump(dict(raw=raw,percent=shares(raw)),f,indent=2,sort_keys=True)
            f.write('\n')
