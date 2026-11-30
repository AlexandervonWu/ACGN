"""Stage the portable native ledger, checker, input table and cross-version evidence from a completed census."""
import gzip
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from zipfile import ZipFile,ZIP_STORED
from bind_scores import read,require,sha
ROOT=Path(__file__).resolve().parent


def main():
    run=ROOT/'run';audit=run/'independent-final';cross=ROOT/'v34-comparison';result=read(ROOT/'final-results.json')
    require(sha(audit/'summary.json')==result['summarySha256'] and sha(cross/'summary.json')==result['v34ComparisonSha256'],'Unbound completion')
    out=ROOT/'compact'
    if out.exists():
        require(sha(out/'summary.json')==result['summarySha256'] and sha(out/'compare-v34/summary.json')==result['v34ComparisonSha256'],'Different existing publication')
        return
    with tempfile.TemporaryDirectory(dir=ROOT,prefix='staging-publication-') as tmp:
        stage=Path(tmp)/'native';shutil.copytree(audit,stage)
        copies=[(run/'runner-identity.json','runner-identity.json'),(run/'producer-complete.json','producer-complete.json'),(ROOT/'checks/registered.json','registration.json'),
                (ROOT/'cohort/manifest.json','cohort-manifest.json'),(run/'fresh/score-binding.json','score-binding.json'),(run/'fresh/q2-completion.json','q2-completion.json'),
                (run/'fresh/input-recount.json','independent-input-recount.json'),(ROOT/'fault-controls.json','fault-controls.json'),(ROOT/'measured-driver-control/outcome.json','driver-control.json'),(ROOT/'final-results.json','final-results.json')]
        for name in ('source-catalog.tsv','reference-catalog.tsv','fresh-ranking-scores.jsonl.gz','score-changes.tsv'):
            copies.append((ROOT/'cohort'/name,name))
        for src,name in copies:shutil.copy2(src,stage/name)
        shutil.copytree(cross,stage/'compare-v34')
        repro=stage/'reproduce';repro.mkdir()
        for name in ('checks','runner','lib','reachability','analysis'):
            shutil.copytree(ROOT/name,repro/name,ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
        for name in ('bind_scores.py','admit.py','watch.py','enroll_watch.py','smoke.py','package_native.py','run-id'):
            shutil.copy2(ROOT/name,repro/name)
        proof_zip=stage/'compare-v34/changed-temporal-witnesses.zip'
        with ZipFile(proof_zip,'x',ZIP_STORED) as archive, (cross/'differences.jsonl').open() as stream:
            for row in map(json.loads,stream):
                if row['current'][1]!='T':continue
                name=row['shard']+'/'+str(row['ordinal'])+'.json.gz';src=run/'results/temporal-witnesses'/name
                require(src.is_file() and ('currentReceiptSha256' not in row or sha(src)==row['currentReceiptSha256']),'Missing temporal change receipt')
                archive.write(src,name)
        cmd=[sys.executable,'-B',repro/'checks/verify_compact.py',stage,ROOT.parent/'source',stage/'cohort-manifest.json',stage/'runner-identity.json']
        process=subprocess.run(cmd,capture_output=True,text=True)
        require(process.returncode in (0,2) and json.loads(process.stdout)['status']==result['status'],f'Packaged native verification failed: {process.stderr}')
        (stage/'portable-verification.json').write_text(json.dumps(json.loads(process.stdout),indent=2,sort_keys=True)+'\n')
        lines=[f'{sha(path)}  {path.relative_to(stage)}' for path in sorted(stage.rglob('*')) if path.is_file()]
        (stage/'SHA256SUMS').write_text('\n'.join(lines)+'\n');stage.rename(out)
    print(json.dumps({'export':str(out),'rows':result['rows'],'status':result['status'],'checksums':sha(out/'SHA256SUMS')},sort_keys=True))

if __name__=='__main__':main()
