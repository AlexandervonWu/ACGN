"""Start the fresh native producer once the designated five-stage experiment is sealed."""
import argparse
import ctypes
from datetime import datetime, timezone
import fcntl
import hashlib
import json
import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import tempfile
import time

from bind_scores import COHORT_SHA, bind, read, require, sha

ROOT = Path(__file__).resolve().parent
Q2 = ROOT.parent / 'v3.4-five-stage-repaired-62tdbh4r'
BASELINE = ROOT.parent / 'all-ranking-traces-zHOYRIEP'
RUN_ID = '6429ed50-05e8-488b-a460-413a204b237e'
FIVE_ID = 'b9346c8a-e9f1-49b6-a752-4cf87d686533'
COMMIT = '9fadcfbc974813d947cd1a4991b407d6d638116e'
JAR = '3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec'
IDENTITY = '0c23e986f55c3c1e4816465668f8e51e936f6c546875727035af0e28ff3a186d'
PLAN = '7455a1437326f595d46008ea601583eb2eb10ed4fa4736bbc6ecf52aa6aec861'
REPLAY = Path('docs/experimental-results/exhaustive-ranking-replay/reproduce/repaired-runner')
EXPECTED_STAGES = {'canonical-batch','augmenter','semantic','capability-report','slot-typing-natural','slot-typing-synthetic'}
UNIT = 'acgn-ranking-candidate-' + RUN_ID + '.service'
ART = Q2 / 'run/artifacts'
REPO = Q2 / 'source'
OUT = ROOT / 'run'


def stamp():
    return datetime.now(timezone.utc).isoformat()


def atomic(path, document):
    tmp = path.with_name(path.name + '.pending')
    with tmp.open('w') as stream:
        json.dump(document, stream, indent=2, sort_keys=True)
        stream.write('\n')
        stream.flush()
        os.fsync(stream.fileno())
    tmp.replace(path)


def freeze():
    reg = read(ROOT/'registration.json')
    for name, digest in reg['controlHashes'].items():
        require(sha(ROOT/name) == digest, 'Changed registered producer control: ' + name)
    require((reg['runId'],reg['fiveStageRunId'],reg['engineCommit'],reg['engineJarSha256']) ==
            (RUN_ID,FIVE_ID,COMMIT,JAR), 'Unexpected registered engine')
    return reg


class Watch:
    """Use Linux inotify only for creation/rename events and periodic timeouts."""
    def __init__(self, *paths):
        self.lib = ctypes.CDLL(None, use_errno=True)
        self.fd = self.lib.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
        require(self.fd >= 0, 'inotify_init1 failed')
        for p in paths:
            require(self.lib.inotify_add_watch(self.fd,os.fsencode(p),0x80 | 0x100) >= 0,
                    'Cannot watch ' + str(p))

    def wait(self, seconds):
        if select.select([self.fd], [], [], seconds)[0]:
            os.read(self.fd, 256 * 1024)

    def close(self):
        os.close(self.fd)


def wait_for_q2():
    w = Watch(Q2, ROOT)
    try:
        while not (Q2/'completion.json').exists():
            require(not (ROOT/'hold').exists(), 'Launch held by operator')
            require(not (Q2/'stopped.json').exists(), 'Five-stage measurement stopped. See Q2/stopped.json')
            w.wait(None)
    finally:
        w.close()


def verify_q2():
    require(not (ROOT/'hold').exists() and not (Q2/'stopped.json').exists(), 'Stopped or held')
    gate = read(Q2/'completion.json')
    mpath = ART/'run-manifest.json'
    m = read(mpath)
    require(gate['status'] == gate['result'] == read(Q2/'run/live/status.json')['status'] == 'COMPLETE',
            'Missing natural/synthetic completion seals')
    require(gate['runId'] == m['runId'] == FIVE_ID and gate['commit'] == m['git']['commit'] == COMMIT,
            'Gate belongs to another run or revision')
    require(m['identitySha256'] == IDENTITY and not m['git']['dirty'] and m['status'] == 'complete' and
            gate['manifestSha256'] == sha(mpath), 'Mismatched or incomplete final publication manifest')
    require(EXPECTED_STAGES <= {s['name'] for s in m['stages']}, 'Missing required measurement')
    require(sha(ART/'build/acgn-experiments.jar') == m['experimentJar']['sha256'] == JAR,
            'Measured JAR drift')
    require(len(m['dependencies']) == len(list((BASELINE/'frozen/lib').glob('*.jar'))), 'Dependency count drift')
    for lib in m['dependencies']:
        require(sha(REPO/lib['path']) == lib['sha256'] == sha(BASELINE/'frozen'/lib['path']),
                'Measured native dependency drift ' + lib['path'])
    return gate


def prepare_run(reg):
    if OUT.exists():
        seal = read(OUT/'launch-admission.json')
        require(seal['candidateRunId'] == RUN_ID and seal['identitySha256'] == sha(OUT/'runner-identity.json') and
                seal['q2CompletionSha256'] == sha(Q2/'completion.json'), 'Existing run is not this admitted producer')
        return
    with tempfile.TemporaryDirectory(prefix='preparing-',dir=ROOT) as tmp:
        stage = Path(tmp)/'candidate'
        binding = bind(REPO, ART, BASELINE)
        require(binding['runId'] == FIVE_ID and binding['commit'] == COMMIT and binding['jarSha256'] == JAR and
                binding['originalCohortSha256'] == COHORT_SHA, 'Wrong score binding')
        for name, digest in reg['publicRunnerFiles'].items():
            require(sha(REPO/REPLAY/name) == digest, 'Public driver drift ' + name)
        cp = subprocess.run([sys.executable, '-B', REPO/REPLAY/'prepare.py','--baseline-root',BASELINE,
                             '--run-root',stage,'--engine-jar',ART/'build/acgn-experiments.jar',
                             '--build-receipt',ART/'run-manifest.json','--engine-commit',COMMIT,
                             '--workers','29','--collector','parallel-one','--initial-heap-mib','160',
                             '--max-heap-mib','400','--min-heap-free-ratio','40','--max-heap-free-ratio','70'],
                            text=True,capture_output=True)
        print(cp.stdout, cp.stderr, flush=True)
        cp.check_returncode()
        require(not any((stage/'results').rglob('*.json*')), 'Fresh replay directory contains prior outcomes')
        fresh = stage/'fresh'
        fresh.mkdir()
        atomic(fresh/'score-binding.json',binding)
        shutil.copyfile(Q2/'completion.json',fresh/'q2-completion.json')
        ipath = stage/'runner-identity.json'
        ident = read(ipath)
        provisional_uuid = ident['candidateRunId']
        require(sha(stage/'plans/manifest.json') == PLAN and ident['engine']['jarSha256'] == JAR and
                ident['engine']['buildReceiptSha256'] == sha(ART/'run-manifest.json') and
                ident['originalProducer']['combinedInputsSha256'] == binding['combinedInputsSha256'],
                'Historical native order or sealed Q2 engine differs')
        for name in ('score-binding.json','q2-completion.json'):
            ident['files']['fresh/'+name] = sha(fresh/name)
        ident['candidateRunId'] = RUN_ID
        ident['freshScoreAuthority'] = {k:binding[k] for k in
                ('runId','commit','jarSha256','rawAugmenterSha256','combinedInputsSha256')}
        ident['freshScoreAuthority'].update(scoreBindingSha256=sha(fresh/'score-binding.json'),
                                            completionSha256=sha(fresh/'q2-completion.json'))
        atomic(ipath, ident)
        require(sha(ART/'run-manifest.json') == binding['manifestSha256'] == read(fresh/'q2-completion.json')['manifestSha256'],
                'Measured manifest or dataset changed during preparation')
        require(not (ROOT/'hold').exists(), 'Launch held after preparation')
        atomic(stage/'launch-admission.json',dict(schema='acgn-v34-native-launch-v1',candidateRunId=RUN_ID,
               unstartedPreparatoryUuid=provisional_uuid,identitySha256=sha(ipath),at=stamp(),
               q2RunId=FIVE_ID,q2CompletionSha256=sha(Q2/'completion.json'),registrationSha256=sha(ROOT/'registration.json')))
        stage.rename(OUT)


def emit(event, **fields):
    record = dict(event=event, at=stamp(), **fields)
    with (ROOT/'monitor.jsonl').open('a') as f:
        print(json.dumps(record,sort_keys=True),file=f,flush=True)
        os.fsync(f.fileno())
    print(json.dumps(record,sort_keys=True),flush=True)


def monitor():
    watch = Watch(OUT,OUT/'results',ROOT)
    seen_incident = False
    next_pulse = time.monotonic() + 1800
    try:
        while True:
            if (OUT/'producer-complete.json').is_file():
                d = read(OUT/'producer-complete.json')
                require(d['candidateRunId'] == RUN_ID and d['identitySha256'] == sha(OUT/'runner-identity.json') and
                        d['attemptedRows'] == d['targetRows'] == 1894168 and d['completedShards'] == 1059,
                        'Invalid producer completion')
                emit('PRODUCER_COMPLETE',rows=d['attemptedRows'],shards=d['completedShards'],
                     statusCounts=d['completedShardStatusCounts'],completionSha256=sha(OUT/'producer-complete.json'))
                return
            incident = OUT/'results/first-incident.json'
            if incident.is_file() and not seen_incident:
                seen_incident = True
                emit('FIRST_INCIDENT',relativePath='run/results/first-incident.json',sha256=sha(incident))
            if time.monotonic() >= next_pulse:
                state = subprocess.check_output(['systemctl','--user','show',UNIT,'--property=ActiveState,SubState,Result'],
                                                text=True).strip().splitlines()
                d = read(OUT/'progress.json') if (OUT/'progress.json').exists() else {}
                emit('HEARTBEAT',service=state,rows=d.get('attemptedRows',0),shards=d.get('completedShards',0),
                     statusCounts=d.get('completedShardStatusCounts'),progressAt=d.get('at'))
                next_pulse = time.monotonic() + 1800
            watch.wait(max(0,next_pulse-time.monotonic()))
    finally:
        watch.close()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--check-gate',action='store_true',help='Check gate without waiting or starting')
    args = p.parse_args()
    reg = freeze()
    if args.check_gate:
        verify_q2()
        return
    with (ROOT/'launch.lock').open('a+') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX | fcntl.LOCK_NB)
        if not OUT.exists():
            wait_for_q2()
        verify_q2()
        prepare_run(reg)
        if not (OUT/'producer-complete.json').is_file():
            require(not (ROOT/'hold').exists(), 'Launch held before native producer')
            subprocess.run(['bash',OUT/'runner/launch.sh'],check=True)
            emit('NATIVE_SERVICE_ACTIVE',candidateRunId=RUN_ID,identitySha256=sha(OUT/'runner-identity.json'))
        monitor()


if __name__ == '__main__':
    try:
        main()
    except Exception as error:
        emit('CONTROL_ERROR',reason=str(error))
        raise
