"""Record independent full-denominator checks against the frozen five-stage artifacts."""
from pathlib import Path
import datetime,hashlib,json,subprocess,sys
q=Path(__file__).resolve().parent
art=q/'run/artifacts'
v=q/'verification'
prior=q/'archive-v3.4'
receipt=json.loads((q/'completion.json').read_bytes())
manifest=art/'run-manifest.json'
m=json.loads(manifest.read_bytes())
def sha(path):
    with path.open('rb') as handle:return hashlib.file_digest(handle,'sha256').hexdigest()
if receipt['status']!='COMPLETE' or receipt['manifestSha256']!=sha(manifest) or receipt['jarSha256']!=m['experimentJar']['sha256'] or receipt['commit']!=m['git']['commit'] or receipt['runId']!=m['runId']:raise ValueError('Producer identity mismatch')
for name,hash_ in json.loads((q/'preflight/independent-checks.json').read_bytes()).items():
    if sha(v/name)!=hash_:raise ValueError('Changed verifier '+name)
for label in ('natural','ranking','grid'):
    path=v/(label+'.json')
    subprocess.run([sys.executable,'-B',v/('audit_'+label+'.py'),prior,art,path],check=True)
    report=json.loads(path.read_bytes())
    if report['status']!='VERIFIED':raise ValueError('Incomplete '+label)
independent={name:sha(v/name) for name in ('natural.json','ranking.json','grid.json','ranking-score-changes.jsonl')}
out=v/'result.json'
temp=out.with_suffix('.pending')
with temp.open('x') as sink:
    json.dump(dict(status='VERIFIED',commit=receipt['commit'],runId=receipt['runId'],jarSha256=receipt['jarSha256'],manifestSha256=receipt['manifestSha256'],evidence=independent,completedAt=datetime.datetime.now(datetime.timezone.utc).isoformat()),sink,indent=2,sort_keys=True)
    sink.write('\n')
temp.replace(out)
