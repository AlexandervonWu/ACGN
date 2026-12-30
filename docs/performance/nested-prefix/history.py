"""Optional row identity check against the raw mixed-prefix census."""
from pathlib import Path
import csv, json, sys

previous, current = map(Path, sys.argv[1:])
counts = {}
def rows(root, job, kind):
    with (root/job/(kind+'.tsv')).open() as f:
        for row in csv.DictReader(f,delimiter='\t'):
            key = (row['id'],row.get('index'))
            if kind=='declarations':
                if 'oldMixed' in row:
                    assert int(row['oldMixed']) >= int(row['domain'])
                    row['operand'] = str(int(row['oldMixed'])-int(row['domain']))
                    row['uniformLost'] = row['oldUniform']
                row = list(row.items())[:22]
            yield key, row
for job in ('final-original','final-ordinary','large','giant'):
    counts[job]={}
    for kind in ('pairs','modules','declarations'):
        expected = {}
        for key,value in rows(previous,job,kind):
            assert key not in expected
            expected[key] = value
        counts[job][kind] = len(expected)
        for key,value in rows(current,job,kind):
            assert expected.pop(key) == value, (job,kind,key)
        assert not expected
(current/'summary/history.json').write_text(json.dumps(counts,indent=2,sort_keys=True)+'\n')
