#!/usr/bin/env python3
"""Workstation-only serial supervisor; portable experiment entry points stay unchanged."""
import csv
from collections import Counter
import hashlib
import zipfile
import datetime
import json
import os
from pathlib import Path
import shlex
import shutil
import signal
import subprocess
import sys
import time

REPO = Path(os.environ['ACGN_HISTORY_REPO']).resolve()
from settings import HERE, BULK, CLASSPATH, check_mount, sha
EXPERIMENT_STORAGE = BULK.parent
HISTORICAL = Path(__file__).resolve().parent / 'archive-v3.4'
GIB = 1024 ** 3
SEED = '55520260811'
HEAP = json.loads((HERE/'preflight/plan.json').read_text())['natural']['heap']
ARMS = ['raw-egraph', 'raw-egraph-debruijn', 'java-egglog',
        'java-egglog-debruijn', 'slotted-egraph', 'canonical', 'typed-slotted-port-egraph']


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def require(value, message):
    if not value:
        raise RuntimeError(message)


def read_json(path):
    require(path.stat().st_size < 64 * 1024 ** 2, 'Refusing unbounded JSON load: ' + str(path))
    return json.loads(path.read_text())


def summary_field(path, tail=False):
    # These writers place summary at the start (augmenter) or end (batch).
    with path.open('rb') as stream:
        if tail:
            stream.seek(max(0, path.stat().st_size - 4 * 1024 ** 2))
        text = stream.read(4 * 1024 ** 2).decode('utf-8', errors='replace')
    marker = '\n  "summary": '
    require(marker in text, 'Missing bounded top-level summary: ' + str(path))
    return json.JSONDecoder().raw_decode(text.split(marker, 1)[1])[0]


def expect(summary, fields):
    for key, value in fields.items():
        require(summary.get(key) == value, f'{key}: expected {value}, got {summary.get(key)}')


def batch_gate(output):
    summary = summary_field(output / 'diagnostic-operations-distances.json', True)
    expect(summary['nativeOperationReplay'], {'matched': 61598, 'attempted': 61598, 'unchecked': 0, 'mismatches': 0, 'invalidReplay': 0, 'errors': 0})
    expect(summary, {
        'total': 66080, 'successes': 61598, 'skippedIdenticalRawAstPairs': 4482,
        'failures': 0, 'rewardFailures': 0, 'incorrectCanonicalZero': 0, 'inexactAlphaSearches': 0})


def augmenter_gate(output):
    require((output / 'default_correct_pool_counts.json').stat().st_size > 0, 'Missing scoped correct-pool counts')
    require((output / 'default_correct_pool_forms.jsonl').stat().st_size > 0, 'Missing normalized correct-pool forms')
    expect(summary_field(output / 'index.json'), {
        'parsedModels': 61598, 'parseFailures': 0, 'correctModels': 18778, 'incorrectModels': 42820,
        'incorrectModelsWithNearestDistances': 42820, 'rewardSuccesses': 42820,
        'rewardFailures': 0, 'incorrectNearestCertificateIntegratedZeroes': 0,
        'incorrectNearestFastRewriteZeroes': 0, 'referencePoolFailures': 0,
        'incorrectRankingFailures': 0, 'incorrectModelsWithoutCorrectReference': 0})


def arms_gate(output, arms, files=66080, skipped=4482):
    for arm in arms:
        props = dict(line.split('=', 1) for line in
                     (output / arm / 'metrics.properties').read_text().splitlines()
                     if line and not line.startswith('#') and '=' in line)
        expect(props, {'failures': '0', 'files': str(files), 'successes': str(files - skipped),
                       'skippedIdenticalRawAstPairs': str(skipped), 'threads': '16'})
        with (output / arm / 'pairs.csv').open(newline='') as stream:
            for row in csv.DictReader(stream):
                require(row['success'] == 'true', f'{arm}: failed pair {row["relativePath"]}')
                require(not (row['status'] != 'CORRECT' and row['equivalent'] == 'true'),
                        f'{arm}: incorrect equality {row["relativePath"]}')


def semantic_gate(output):
    data = read_json(output / 'semantic_soundness.json')
    require(data['checks'], 'Empty semantic checks')
    require(read_json(output / 'comparison.json')['slottedZeroCoverage']['status'] == 'PASSED', 'Strict slotted zero coverage failed')
    for row in data['checks']:
        require(not row.get('error') and row['outcome'] == 'NO_COUNTEREXAMPLE',
                'Unresolved semantic check: ' + str(row))


def capability_soundness_gate(output):
    data = read_json(output / 'soundness.json')
    for row in data['checks']:
        require(not row.get('error'), 'Capability solver error: ' + str(row))
        # An explicitly inconclusive temporal static reduction is not a counterexample or proof.
        require(not row.get('solverReportedCounterexample') or row.get('inconclusive'),
                'Capability counterexample: ' + str(row))


def capability_gate(output):
    data = read_json(output / 'results.json')
    expect(data, {'pairCount': 5500})
    for family in data['families']:
        for arm, result in family['arms'].items():
            expect(result, {'errors': 0, 'unexpectedFailures': 0})
            if arm in ('canonical', 'typed-slotted-port-egraph'):
                expect(result, {'falseNegatives': 0, 'evaluated': 500, 'zero': 500})


def synthetic_gate(output):
    data = read_json(output / 'manifest.json')
    require(data['complete'] and len(data['trials']) == 1080, 'Incomplete synthetic grid schedule')
    expect(data, {'workers': 8, 'heap': '768m', 'timeoutSeconds': 300, 'seed': 20261107})
    with (output / 'trials.jsonl').open() as stream:
        rows = [json.loads(line) for line in stream]
    require(len(rows) == 1080 and len({r['id'] for r in rows}) == 1080, 'Missing/duplicate synthetic observations')
    for row in rows:
        require(row['status'] in ('SUCCESS', 'TIMEOUT'), 'Synthetic execution error: ' + str(row))
    scheduled = {r['id']:r for r in data['trials']}
    grid = Counter()
    for row in rows:
        require(all(scheduled[row['id']][k] == row[k] for k in ('arm','predicateKey','sourceSha256','bindings','types')),
                'Frozen synthetic selection differs from recorded trial')
        grid[row['bindings'],row['types'],row['arm']] += 1
    expected = Counter({(n,t,a):10 for n in range(2,11) for t in range(1,n+1) for a in ('typed','untyped')})
    require(grid == expected, 'Incomplete synthetic cell')
    require(data['gitSha'] == os.environ['ACGN_HISTORY_COMMIT'] and not data['dirtyTree'], 'Synthetic source revision changed')
    require(hashlib.sha256((REPO/'synthetic-data/slot-typing-grid/manifest.json').read_bytes()).hexdigest() == data['datasetManifestSha256'], 'Frozen grid changed')
    with zipfile.ZipFile(output.parent/'build/acgn-experiments.jar') as archive:
        classes={name:hashlib.sha256(archive.read(name)).hexdigest() for name in archive.namelist() if name.endswith('.class')}
    require(classes==data['classHashes'], 'Synthetic Java compilation differs from natural-stage classfiles')
    from settings import DEPS
    require(data['libraryHashes']=={Path(row['path']).name:row['sha256'] for row in DEPS}, 'Synthetic library digests changed')
    require(len({r['predicateKey'] for r in rows}) == 540, 'Synthetic predicate denominator')
    expect(read_json(output/'summary.json'), {'complete':True, 'timeoutSeconds':300})


class Supervisor:
    startup_available_gib = json.loads((HERE/'preflight/plan.json').read_bytes())['resourceGuard']['startupAvailableGiB']

    def require_startup_memory(self, sample):
        require(sample['availableBytes'] >= self.startup_available_gib * GIB,
                f'Need {self.startup_available_gib} GiB host MemAvailable at launch')

    def __init__(self, root):
        self.root = root.resolve()
        check_mount()
        require(self.root == BULK, 'Unexpected bulk root')
        require(not self.root.exists(), 'Run directory already exists')
        self.storage_device = EXPERIMENT_STORAGE.stat().st_dev
        self.memory_start = self.resources()
        self.require_startup_memory(self.memory_start)
        self.root.mkdir(mode=0o700)
        self.live = self.root / 'live'
        self.live.mkdir()
        self.tmp = HERE / 'work/tmp'
        self.tmp.mkdir()
        self.art = self.root / 'artifacts'
        self.art.mkdir()
        shutil.copy2(__file__, self.art / 'supervisor.py')
        preflight = Path(os.environ['ACGN_V3_PREFLIGHT'])
        shutil.copytree(preflight, self.art / 'preflight-logs')
        self.manifest = self.art / 'run-manifest.json'
        self.state = {'startedAt': now(), 'status': 'RUNNING', 'stage': 'initializing', 'stages': [],
                      'workers': 16, 'heap': HEAP, 'rewardPool': 100,
                      'serviceMemoryHighGiB': 15, 'serviceMemoryMaxGiB': 16, 'augmenterHeap': '12g',
                      'hostReserveGiB': 6, 'runVolumeReserveGiB': 32, 'internalReserveGiB': 10,
                      'startupAvailableGiB': self.startup_available_gib,
                      'startupResources': self.memory_start}
        self.env = dict(os.environ, TMPDIR=str(self.tmp), MPLCONFIGDIR=str(self.tmp / 'matplotlib'),
                        PYTHONDONTWRITEBYTECODE='1',
                        JAVA_TOOL_OPTIONS=f'-Xmx1g -XX:ActiveProcessorCount=16 -Djava.io.tmpdir={self.tmp}')
        self.child = None
        self.last_sample = 0
        self.scan_offsets = {}
        self.save()

    def resources(self):
        require(EXPERIMENT_STORAGE.stat().st_dev == self.storage_device, 'Run volume identity changed')
        check_mount()
        mem = dict(line.split(':', 1) for line in Path('/proc/meminfo').read_text().splitlines())
        vm = dict(line.split() for line in Path('/proc/vmstat').read_text().splitlines())
        cgroup_path = Path('/sys/fs/cgroup') / Path('/proc/self/cgroup').read_text().strip().split('::')[-1].lstrip('/')
        cg = {p.name: p.read_text().strip() for name in ('memory.current','memory.peak','memory.swap.current','memory.events') if (p:=cgroup_path/name).is_file()}
        return {'at': now(), 'cgroup':cg, 'availableBytes': int(mem['MemAvailable'].split()[0]) * 1024,
                'oomKills': int(vm['oom_kill']), 'runVolumeFree': shutil.disk_usage(EXPERIMENT_STORAGE).free,
                'internalFree': shutil.disk_usage(REPO).free}

    def guard(self):
        sample = self.resources()
        require(sample['availableBytes'] >= 6 * GIB, 'Host MemAvailable below 6 GiB reserve')
        require(sample['runVolumeFree'] >= 32 * GIB, 'Run volume free space below 32 GiB reserve')
        require(sample['internalFree'] >= 10 * GIB, 'Internal free space below 10 GiB reserve')
        require(sample['oomKills'] == self.memory_start['oomKills'], 'Host OOM kill counter increased')
        self.scan_live_results()
        if time.monotonic() - self.last_sample >= 30:
            sample['stage'] = self.state['stage']
            with (self.live / 'resources.jsonl').open('a') as stream:
                stream.write(json.dumps(sample) + '\n')
            self.last_sample = time.monotonic()
            self.save()

    def scan_live_results(self):
        if self.state['stage'] == 'canonical-batch':
            path = self.art / 'distance_results/diagnostic-operations-distances.partial.json'
            for line in self.new_lines(path):
                field = line.strip().rstrip(',')
                if field.startswith(('"error":', '"rewardError":')):
                    value = json.loads('{' + field + '}')
                    require(not any(value.values()), 'Batch reported failure: ' + str(value))
        if self.state['stage'] == 'slot-typing-synthetic':
            path = self.art / 'slot-typing-synthetic/trials.jsonl'
            for line in self.new_lines(path):
                row = json.loads(line)
                require(row['status'] in ('SUCCESS', 'TIMEOUT'),
                        'Synthetic execution error: ' + str(row))

    def new_lines(self, path):
        if not path.exists():
            return
        with path.open('rb') as stream:
            stream.seek(self.scan_offsets.get(str(path), 0))
            # Bound scanning per poll, retaining incomplete records for the next poll.
            for _ in range(20000):
                start = stream.tell()
                line = stream.readline(1024 * 1024)
                if not line or not line.endswith(b'\n'):
                    self.scan_offsets[str(path)] = start
                    return
                self.scan_offsets[str(path)] = stream.tell()
                yield line.decode('utf-8')

    def save(self):
        self.state['updatedAt'] = now()
        temporary = self.live / 'status.json.tmp'
        temporary.write_text(json.dumps(self.state, indent=2) + '\n')
        temporary.replace(self.live / 'status.json')

    def stop_child(self):
        if self.child is not None and self.child.poll() is None:
            os.killpg(self.child.pid, signal.SIGTERM)
            try:
                self.child.wait(timeout=10)
            except subprocess.TimeoutExpired:
                os.killpg(self.child.pid, signal.SIGKILL)
                self.child.wait()

    def run(self, name, command, gate=None):
        self.guard()
        self.state['stage'] = name
        self.state['command'] = shlex.join(map(str, command))
        self.save()
        print(now(), name, flush=True)
        record = {'name': name, 'command': self.state['command'], 'startedAt': now()}
        with (self.live / (name + '.log')).open('w') as log:
            self.child = subprocess.Popen(list(map(str, command)), cwd=REPO, env=self.env,
                                          stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
            try:
                while self.child.poll() is None:
                    self.guard()
                    time.sleep(2)
                require(self.child.returncode == 0, f'{name} exited {self.child.returncode}; see {log.name}')
            except BaseException:
                self.stop_child()
                raise
        if gate:
            gate()
        record['finishedAt'] = now()
        self.state['stages'].append(record)
        self.save()

    def manifest_command(self, action, *args):
        return ['python3', REPO / 'scripts/publication_manifest.py', action,
                '--manifest', self.manifest, *args]

    def record(self, name, output, command):
        self.run('record-' + name, self.manifest_command('record-stage', '--name', name,
                 '--root', output, '--command', shlex.join(map(str, command))))
        self.run('identity-after-' + name, self.manifest_command('verify'))

    def execute(self):
        require(not subprocess.check_output(['git', 'status', '--porcelain'], cwd=REPO).strip(), 'Dirty worktree')
        require(subprocess.check_output(['git','rev-parse','HEAD'],cwd=REPO,text=True).strip() == os.environ['ACGN_HISTORY_COMMIT'], 'Unexpected source commit')
        build = self.art / 'build'
        build.mkdir()
        original = HERE/'preflight/stage1-manifest.json'
        predecessor = read_json(original)
        plan = read_json(HERE/'preflight/plan.json')
        parent = plan['continuation']
        require(sha(original)==parent['manifestSha256'] and predecessor['runId']==parent['runId']
                and [x['name'] for x in predecessor['stages']]==parent['retainedStages'], 'Wrong checkpoint')
        jar = build / 'acgn-experiments.jar'
        source = Path(predecessor['experimentJar']['path']).parent.parent
        require(sha(source/'run-manifest.json')==sha(original),'Original manifest changed')
        self.run('verify-original', ['python3',REPO/'scripts/publication_manifest.py','verify','--manifest',source/'run-manifest.json'])
        shutil.copyfile(source/'build/acgn-experiments.jar',jar)
        self.env['ACGN_EXPERIMENT_JAR'] = str(jar)
        cg = Path('/sys/fs/cgroup') / Path('/proc/self/cgroup').read_text().strip().split('::')[-1].lstrip('/')
        require(int((cg/'memory.max').read_text())==16*GIB and int((cg/'memory.high').read_text())==15*GIB, 'Wrong service limits')
        for stage in predecessor['stages']:
            src=Path(stage['root'])
            require(src.parent==source and src.name in ('historical-native-controls','distance_results'),'Unexpected parent stage')
            shutil.copytree(src,self.art/src.name)
            for item in stage['outputs']:
                require(sha(self.art/src.name/item['path'])==item['sha256'],'Copied output changed')
        batch_gate(self.art/'distance_results')
        self.state['retained']=parent
        approved = Path(os.environ['ACGN_APPROVED_JAR'])
        require(hashlib.sha256(jar.read_bytes()).digest() == hashlib.sha256(approved.read_bytes()).digest(), 'Rebuilt experiment JAR differs from independently frozen binary')
        dataset = REPO / 'classified-data'
        java = ['java', '-Xmx' + HEAP, '-XX:+ExitOnOutOfMemoryError', '-cp', os.pathsep.join([str(jar), CLASSPATH])]
        package = 'is.fivefivefive.CanDis.'
        distance, augmented, ablation, capability, slots = [self.art / x for x in
            ('distance_results', 'alloy4fun-augmented', 'egraph_ablation', 'capability_benchmark',
             'slot-typing-natural')]
        control_script = self.art / 'replay-controls.py'
        shutil.copy2(Path(__file__).with_name('replay-controls.py'), control_script)
        controls = self.art / 'historical-native-controls'
        ranks = self.art / 'ranking-score-parity'
        rank_script = self.art / 'check-ranking-scores.py'
        shutil.copy2(Path(__file__).with_name('check-ranking-scores.py'), rank_script)
        stages = [
            ('historical-native-controls', ['python3',control_script,HISTORICAL,jar,controls], None, controls),
            ('canonical-batch', java + [package + 'CanonicalBatchTest', dataset, distance,
                '--threads', '16', '--reward-pool', '100', '--diagnostic-operations'], lambda: batch_gate(distance), distance),
            ('augmenter', ['java','-Xmx'+plan['natural']['augmenterHeap'],*java[2:]] + [package + 'Alloy4FunAugmenter', dataset, augmented,
                '--threads', '16', '--reward-pool', '100'], lambda: augmenter_gate(augmented), augmented),
            ('rank-score-parity', ['python3', '-B', rank_script, REPO, self.art, ranks], None, ranks),
            ('ablation', java + [package + 'EGraphAblationSuite', '--input', dataset, '--output', ablation,
                '--threads', '16', '--max-heap', HEAP, '--seed', SEED], lambda: arms_gate(ablation, ARMS), None),
            ('semantic', java + [package + 'EGraphSemanticSoundnessCheck', '--input', dataset,
                '--results', ablation, '--threads', '16'], lambda: semantic_gate(ablation), ablation),
            ('capability-generate', java + [package + 'CapabilityBenchmark', '--generate', '--dataset', dataset,
                '--output', capability, '--target', '500', '--seed', SEED], None, None),
            ('capability-soundness', java + [package + 'CapabilitySoundnessCheck', '--root', capability,
                '--per-subtype', '1'], lambda: capability_soundness_gate(capability), None),
            ('capability-arms', java + [package + 'EGraphAblationSuite', '--input', capability / 'models',
                '--output', capability / 'arms', '--threads', '16', '--max-heap', HEAP, '--seed', SEED],
                lambda: arms_gate(capability / 'arms', ARMS, 5500, 0), None),
            ('capability-report', java + [package + 'CapabilityBenchmark', '--report', '--dataset', dataset,
                '--output', capability, '--natural', ablation, '--target', '500', '--seed', SEED],
                lambda: capability_gate(capability), capability),
            ('slot-typing-natural', java + [package + 'EGraphAblationSuite', '--slot-typing', '--input', dataset,
                '--output', slots, '--threads', '16', '--max-heap', HEAP, '--seed', SEED],
                lambda: arms_gate(slots, ['slotted-egraph', 'slotted-egraph-typed']), slots),
        ]
        stages.append(('slotted-reference-pools', ['python3','-B',HERE/'check-slotted-reference.py',REPO,self.art],None,None))
        synthetic = self.art/'slot-typing-synthetic'
        figures = self.art/'slot-typing-figures'
        stages.append(('slot-typing-synthetic', ['/usr/bin/python3','-B', REPO/'scripts/run_slot_typing_synthetic.py',
            '--dataset',REPO/'synthetic-data/slot-typing-grid','--output',synthetic,'--workers','8','--heap','768m',
            '--timeout-seconds','300','--seed','20261107','--min-available-gib','6','--min-free-disk-gib','32'],lambda: synthetic_gate(synthetic),synthetic))
        stages.append(('synthetic-figures', ['/home/augustus/anaconda3/bin/python3','-B',REPO/'scripts/plot_slot_typing_grid.py',
            '--run',synthetic,'--output',figures],None,figures))
        for index,old in enumerate(predecessor['stages']):
            name, _, gate, output = stages[index]
            require(old['name']==name and Path(old['root']).name==output.name,'Unexpected retained stage')
            stages[index]=(name,shlex.split(old['command']),gate,output)
        commands = self.art / 'planned-commands.txt'
        commands.write_text('\n'.join(shlex.join(map(str, command)) for _, command, _, _ in stages) + '\n')
        self.run('manifest-create', self.manifest_command('create', '--repo', REPO, '--dataset', dataset,
                 '--jar', jar, '--commands', commands, '--workers', '16', '--heap', HEAP, '--seed', SEED,
                 '--capability-target', '500', '--limit', '0', '--reward-pool', '100'))
        current=read_json(self.manifest)
        require(all(current[k]==predecessor[k] for k in ('git','source','dependencies','dataset','configuration'))
                and current['runId']!=predecessor['runId'] and current['experimentJar']['sha256']==predecessor['experimentJar']['sha256'],'Different stage inputs')
        for index, old in enumerate(predecessor['stages']):
            name, command, _, output=stages[index]
            self.record(name,output,command)
            kept=read_json(self.manifest)['stages'][index]
            require(all(kept[k]==old[k] for k in ('name','outputs','command','commandSha256')), 'Parent output or command differs')
        for name, command, gate, output in stages[2:]:
            self.run(name, command, gate)
            if name == 'semantic':
                self.run('bind-semantic', self.manifest_command('bind-semantic', '--results', ablation,
                    '--checker-source', REPO / 'src/is/fivefivefive/CanDis/EGraphSemanticSoundnessCheck.java'))
            if output:
                self.record(name, output, command)
        reports = [(distance / 'diagnostic-operations-summary.md', [distance / 'diagnostic-operations-distances.json']),
                   (augmented / 'summary.md', [augmented / 'index.json', augmented/'default_correct_pool_forms.jsonl',
                                                augmented/'default_correct_pool_counts.json', augmented/'default_correct_pool_equivalences.jsonl']),
                   (ablation / 'summary.md', [ablation / 'comparison.json', ablation / 'run-manifest.json']),
                   (ablation / 'semantic_soundness.md', [ablation / 'semantic_soundness.json']),
                   (capability / 'REPORT.md', [capability / 'results.json', capability / 'arms/run-manifest.json']),
                   (slots / 'summary.md', [slots / 'comparison.json', slots / 'run-manifest.json'])]
        reports.append((self.art/'slotted-reference-pools.json', [self.art/'slotted-reference-pairs.csv.gz',
                augmented/'default_correct_pool_equivalences.jsonl',ranks/'references.jsonl.gz']))
        reports.append((ranks/'rank-score-parity.json', [augmented/'index.json',
                distance/'diagnostic-operations-distances.json',ranks/'references.jsonl.gz',ranks/'ranking-scores.jsonl.gz']))
        reports.append((synthetic/'summary.md',[synthetic/'manifest.json',synthetic/'trials.jsonl',synthetic/'summary.json']))
        reports.append((figures/'README.md',[synthetic/'manifest.json',synthetic/'trials.jsonl',figures/'cells.csv',figures/'surface-data.json']))
        for index, (report, sources) in enumerate(reports):
            args = [part for source in sources for part in ('--source', source)]
            self.run('bind-report-' + str(index), self.manifest_command('bind-report', '--report', report, *args))
        (self.art / 'summary.md').write_text('# Supervised full-corpus run\n\n'
            f'All scheduled stages completed their output gates. Stage 1 retained from {parent["runId"]}. Natural workers: 16. Default heap: {HEAP}. Augmenter heap: 12g. Reward pool: 100.\n'
            'Native solver outcomes use each case’s bounds.\n\n'
            + '\n'.join('- ' + str(output.relative_to(self.art)) for _, _, _, output in stages if output) + '\n')
        shutil.copytree(self.live, self.art / 'supervision-evidence')
        from version_pins import verify
        pins=read_json(HERE/'preflight/plan.json')['versionPins']['candidate']
        observations=verify(self.art,pins)
        (self.art/'verified-versions.json').write_text(json.dumps(observations,sort_keys=True,indent=2)+'\n')
        self.run('manifest-finalize', self.manifest_command('finalize'))
        self.run('manifest-final-verify', self.manifest_command('verify', '--require-complete'))
        self.state['status'] = 'COMPLETE'
        self.save()


def main():
    supervisor = Supervisor(Path(sys.argv[1]))
    def interrupt(signum, frame):
        raise RuntimeError(f'Supervisor interrupted by signal {signum}')
    signal.signal(signal.SIGTERM, interrupt)
    signal.signal(signal.SIGINT, interrupt)
    try:
        supervisor.execute()
    except BaseException as error:
        supervisor.stop_child()
        supervisor.state.update(status='STOPPED', reason=str(error), stoppedAt=now())
        supervisor.save()
        print(f'STOPPED: {error}', flush=True)
        raise


if __name__ == '__main__':
    main()
