"""Run once against the approved immutable source and independently built experiment JAR."""
import datetime
import fcntl
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

q = Path(__file__).resolve().parent
root = q.parent
from settings import REPO, BULK, DEPS, CLASSPATH
source = REPO
jar = root / 'acgn-experiments.jar'
commit, expected_sha = sys.argv[1:]

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def git(*args):
    return subprocess.check_output(['git', '-C', source, *args])

def write(path, data):
    with path.open('x') as stream:
        json.dump(data, stream, sort_keys=True, indent=2)
        stream.write('\n')

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

if __name__ == '__main__':
    require(os.getenv('INVOCATION_ID') and os.getppid() > 1, 'Start through launch-service.sh')
    require(not (q/'run').exists(), 'Existing result directory')
    require(git('rev-parse', 'HEAD').decode().strip() == commit and len(commit) == 40, 'Wrong source commit')
    require(not git('status', '--porcelain', '--untracked-files=all'), 'Dirty source')
    require(sha(jar) == expected_sha, 'Wrong approved JAR')
    natural = git('rev-parse','HEAD:classified-data').decode().strip()
    synthetic = git('rev-parse','HEAD:synthetic-data/slot-typing-grid').decode().strip()
    require(natural == json.loads((q/'preflight/cohort.json').read_bytes())['tree'] and synthetic == '2627b069f2e48599dff1d941dfdd771b8027cc37', 'Corpus tree mismatch')
    registered = json.loads((q/'preflight/historical-inputs.json').read_bytes())
    for name, digest in registered['sha256'].items():
        require(sha(q/'archive-v3.4'/name) == digest, 'Historical input changed: '+name)
    for name, digest in json.loads((q/'preflight/independent-checks.json').read_bytes()).items():
        require(sha(q/'verification'/name)==digest,'Independent checker changed: '+name)
    for name, digest in json.loads((q/'preflight/driver-hashes.json').read_bytes()).items():
        require(sha(q/name)==digest,'Launch/verification driver changed: '+name)
    inputs=[Path(x) for x in ('run-once.py','supervisor.py','replay-controls.py','check-ranking-scores.py','preflight/plan.json','preflight/cohort.json','preflight/historical-inputs.json','preflight/independent-checks.json','preflight/driver-hashes.json')]
    spec=dict(dependencies=DEPS,classpath=CLASSPATH,bulk=str(BULK),mountUUID='0DFB11BC0DFB11BC',commit=commit, gitTree=git('rev-parse','HEAD^{tree}').decode().strip(), source=str(source),
              datasetTree=natural, syntheticTree=synthetic, historyCommit=registered['commit'],
              approvedJarSha256=expected_sha, approvedJar=str(jar), controlHashes={str(p):sha(q/p) for p in inputs},
              systemdInvocation=os.getenv('INVOCATION_ID'), startedAt=now(), cpuSet=sorted(os.sched_getaffinity(0)))
    write(q/'preflight/freeze.json',spec)
    env=dict(os.environ,ACGN_HISTORY_REPO=str(source),ACGN_HISTORY_COMMIT=commit,ACGN_V3_PREFLIGHT=str(q/'preflight'),
             ACGN_APPROVED_JAR=str(jar),PYTHONDONTWRITEBYTECODE='1')
    run = subprocess.run(['/usr/bin/python3','-B',q/'supervisor.py',q/'run'],env=env,cwd=source)
    state= q/'run/live/status.json'
    receipt=dict(commit=commit,jarSha256=expected_sha,freezeSha256=sha(q/'preflight/freeze.json'),
                 startedAt=spec['startedAt'],endedAt=now(),exitCode=run.returncode)
    if run.returncode or not state.is_file() or json.loads(state.read_bytes())['status']!='COMPLETE':
        write(q/'stopped.json',dict(receipt,status='STOPPED'))
        sys.exit(run.returncode or 1)
    manifest=q/'run/artifacts/run-manifest.json'
    write(q/'completion.json',dict(receipt,status='COMPLETE',manifestSha256=sha(manifest),
                                    runId=json.loads(manifest.read_bytes())['runId']))
