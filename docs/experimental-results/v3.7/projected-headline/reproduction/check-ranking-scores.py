"""Check every paid reference score immediately after the full frozen augmenter exits."""
import hashlib
import json
import sys
from pathlib import Path

repo, artifacts, output = map(Path,sys.argv[1:])
sys.path.insert(0,str(repo/'scripts'))
from verify_historical_pair_coverage import batch_rows, check_rankings

batch = artifacts/'distance_results/diagnostic-operations-distances.json'
index = artifacts/'alloy4fun-augmented/index.json'
incorrect = {r['relativePath'] for r in batch_rows(batch) if r['statusFolder'].upper() != 'CORRECT'}
comparisons = check_rankings(batch_rows(index,'incorrectNearest'), incorrect)
assert comparisons == 1894168 and len(incorrect) == 42386
output.mkdir()
digest = hashlib.sha256()
with index.open('rb') as stream:
    for chunk in iter(lambda: stream.read(8 * 1024 * 1024), b''):
        digest.update(chunk)
report = dict(status='PASS', incorrectModels=len(incorrect), referenceScores=comparisons,
              positiveScoreMismatches=0, referenceIndexSha256=digest.hexdigest())
(output/'rank-score-parity.json').write_text(json.dumps(report,indent=2)+'\n')
print(report)
