"""Bind scores from the completed measurement to a new native census. Never starts native workers."""
import argparse
from datetime import datetime, timezone
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from bind_scores import bind, read, require, sha

ROOT = Path(__file__).resolve().parent
Q2 = ROOT.parent/'headline'
ART = Q2/'run/artifacts'
BASE = ROOT.parent.parent/'all-ranking-traces-zHOYRIEP'
SOURCE = ROOT.parent/'source'
UUID = (ROOT/'run-id').read_text().strip()


def write_json(path, obj):
    with path.open('x') as stream:
        json.dump(obj,stream,indent=2,sort_keys=True)
        stream.write('\n')


def freeze(commit, jar_sha):
    manifest = read(ART/'run-manifest.json')
    completion = read(Q2/'completion.json')
    require(completion['status']=='COMPLETE' and completion['exitCode']==0 and completion['commit']==manifest['git']['commit']==commit and manifest['git']['dirty'] is False, 'Headline inputs are incomplete or belong to a different revision')
    require(sha(ART/'run-manifest.json')==completion['manifestSha256'] and completion['runId']==manifest['runId'], 'Five-stage completion or run identifier mismatch')
    required={'canonical-batch','augmenter','rank-score-parity','historical-rank-witnesses','semantic','capability-report','slot-typing-natural','historical-coverage','slot-typing-synthetic','synthetic-figures','historical-native-controls'}
    require(len(manifest['stages'])==len({s['name'] for s in manifest['stages']}) and required<={s['name'] for s in manifest['stages']}, 'Incomplete measured stages in final manifest')
    approved=ROOT.parent/'acgn-experiments.jar'
    require(sha(ART/'build/acgn-experiments.jar')==sha(approved)==jar_sha==manifest['experimentJar']['sha256']==completion['jarSha256'], 'Measured JAR differs from the frozen two-build artifact')
    require(subprocess.check_output(['git','-C',SOURCE,'rev-parse','HEAD'],text=True).strip()==commit and not subprocess.check_output(['git','-C',SOURCE,'status','--porcelain','--untracked-files=no']), 'Dirty or foreign source snapshot')
    for dep in manifest['dependencies']:
        require(sha(SOURCE/dep['path'])==dep['sha256']==sha(BASE/'frozen'/dep['path']),'Measured library changed: '+dep['path'])
    require(set(dep['path'] for dep in manifest['dependencies'])=={'lib/'+p.name for p in (BASE/'frozen/lib').glob('*.jar')},'Dependency set differs')
    return manifest,completion


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--commit',required=True);parser.add_argument('--jar-sha',required=True)
    args=parser.parse_args(); lock=(ROOT/'admission.lock').open('a+');fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    manifest,completion=freeze(args.commit,args.jar_sha)
    registration=ROOT/'checks/registered.json';output=ROOT/'run'
    if registration.is_file():
        pin=read(registration)
        require(pin['uuid']==UUID and pin['sourceRun']==manifest['runId'] and pin['commit']==args.commit and pin['jar']==args.jar_sha and pin['producerIdentitySha256']==sha(output/'runner-identity.json') and pin['build']==sha(ART/'run-manifest.json'),'Existing census belongs to different measured inputs')
        print('Census previously admitted with identical measured inputs',flush=True)
        return
    cohort=ROOT/'cohort'
    if not cohort.is_dir():
        with tempfile.TemporaryDirectory(dir=ROOT,prefix='preparing-inputs-') as t:
            new=Path(t)/'cohort';bind(SOURCE,ART,BASE,new);new.rename(cohort)
    binding=read(cohort/'score-binding.json')
    require((binding['runId'],binding['commit'],binding['jarSha256'],binding['manifestSha256'])==(manifest['runId'],args.commit,args.jar_sha,completion['manifestSha256']),'Foreign fresh cohort')
    if not output.is_dir():
        with tempfile.TemporaryDirectory(dir=ROOT,prefix='preparing-run-') as t:
            stage=Path(t)/'run'
            subprocess.run([sys.executable,'-B',ROOT/'runner/prepare.py','--baseline-root',BASE,'--fresh-cohort',cohort,
                            '--run-root',stage,'--engine-jar',ART/'build/acgn-experiments.jar','--build-receipt',ART/'run-manifest.json',
                            '--engine-commit',args.commit,'--workers','29','--initial-heap-mib','160','--max-heap-mib','400',
                            '--collector','parallel-one','--min-heap-free-ratio','40','--max-heap-free-ratio','70'],check=True)
            fresh=stage/'fresh';fresh.mkdir()
            shutil.copyfile(Q2/'completion.json',fresh/'q2-completion.json')
            shutil.copyfile(cohort/'score-binding.json',fresh/'score-binding.json')
            identity_file=stage/'runner-identity.json';ident=read(identity_file)
            ident['candidateRunId']=UUID
            for name in ('q2-completion.json','score-binding.json'):
                ident['files']['fresh/'+name]=sha(fresh/name)
            ident['freshScoreAuthority']={k:binding[k] for k in ('runId','commit','jarSha256','rawAugmenterSha256','combinedInputsSha256')}
            ident['freshScoreAuthority'].update(scoreBindingSha256=sha(fresh/'score-binding.json'),completionSha256=sha(fresh/'q2-completion.json'))
            identity_file.write_text(json.dumps(ident,indent=2,sort_keys=True)+'\n');stage.rename(output)
    require(not list((output/'results').rglob('*.json*')),'Unregistered results already present')
    fresh=read(output/'runner-identity.json')['freshScoreAuthority']
    require(fresh['runId']==manifest['runId'] and fresh['commit']==args.commit and fresh['jarSha256']==args.jar_sha and fresh['rawAugmenterSha256']==binding['rawAugmenterSha256'], 'Fresh native execution identity differs')
    controls={'admit.py','bind_scores.py','run-id'}|{str(p.relative_to(ROOT)) for directory in ('checks','lib','runner') for p in (ROOT/directory).iterdir() if p.is_file() and p.suffix in ('.py','.java','.sh')}
    reg=dict(schema='independent-v3.5-native-registration-v1',uuid=UUID,sourceRun=manifest['runId'],commit=args.commit,jar=args.jar_sha,
             producerIdentitySha256=sha(output/'runner-identity.json'),cohort=sha(cohort/'manifest.json'),combined=binding['combinedInputsSha256'],
             plan=sha(output/'plans/manifest.json'),build=completion['manifestSha256'],freshScoresSha256=binding['freshScoresSha256'],
             scoreBindingSha256=fresh['scoreBindingSha256'],rawAugmenterSha256=fresh['rawAugmenterSha256'],fiveStageCompletionSha256=fresh['completionSha256'],
             controls={key:sha(ROOT/key) for key in sorted(controls)},registeredAt=datetime.now(timezone.utc).isoformat())
    write_json(registration,reg)
    print(json.dumps(reg,sort_keys=True),flush=True)

if __name__=='__main__':main()
