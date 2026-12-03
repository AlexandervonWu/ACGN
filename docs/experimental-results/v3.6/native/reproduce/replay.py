#!/usr/bin/env python3
"""Rebuild the published ranking cohort and run both native Java engines on every leaf."""
import argparse
from collections import Counter, defaultdict
from contextlib import nullcontext
import importlib.util
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import uuid
import zipfile


def require(condition, message):
    if not condition:
        raise ValueError(str(message))


def sha(path):
    with path.open('rb') as stream:
        digest = hashlib.sha256()
        for chunk in iter(lambda: stream.read(4 * 1024 * 1024), b''):
            digest.update(chunk)
        return digest.hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def write(path, data):
    with path.open('x') as stream:
        json.dump(data, stream, sort_keys=True, indent=2)
        stream.write('\n')


def catalog(path):
    with path.open() as stream:
        return list(csv.DictReader(stream, delimiter='\t'))


def write_plans(work, native, headline, inputs, identity, create_plan):
    cohort = work/'cohort'
    rel = native/'cohort-manifest.json'
    require(sha(rel) == identity['inputManifestSha256'], 'Cohort checksum mismatch')
    shutil.copyfile(rel, cohort/'manifest.json')
    manifest = read(rel)
    expected = identity['freshScoreAuthority']
    require((manifest['measuredRunId'], manifest['jarSha256'], manifest['measuredCommit']) ==
            (expected['runId'], expected['jarSha256'], expected['commit']), 'Wrong headline')
    require(manifest['rows'] == identity['rows'] == 1894168 and len(manifest['shards']) == 1059,
            'Incomplete released cohort')
    for name, digest in manifest['supportingFiles'].items():
        source = inputs/name
        require(sha(source) == digest, 'Changed catalog '+name)
        shutil.copyfile(source, cohort/name)
    sources = {r['source']: r for r in catalog(cohort/'source-catalog.tsv')}
    references = {int(r['referenceId']): r for r in catalog(cohort/'reference-catalog.tsv')}
    require(len(sources) == manifest['selectedSourceFiles'] and len(references) == manifest['references'],
            'Missing corpus selectors')
    for name, source in sources.items():
        require(sha(work/'original-inputs/classified-data'/name) == source['sourceSha256'], name)
    groups = defaultdict(dict)
    seen = set()
    excluded = set()
    by_pool = defaultdict(set)
    for ref, selected in references.items():
        by_pool[selected['questionSet'], selected['invariantId']].add(ref)
        require(sources[selected['source']]['sourceSha256'] == selected['sourceSha256'],
                'Changed reference hash')
    with gzip.open(headline/'ranking-scores.jsonl.gz','rt') as ranked:
        for name, ids, fast, certified in map(json.loads, ranked):
            source = sources[name]
            pool = (name.split('/')[0], source['studentPredicate'])
            require(name not in seen and source['status'] != 'CORRECT' and ids == sorted(set(ids))
                    and set(ids) <= by_pool[pool] and len(ids) == len(fast) == len(certified)
                    and all(type(n) is int and n >= 0 for n in [*fast,*certified]),
                    'Ineligible or repeated ranking selector '+name)
            seen.add(name)
            excluded.update((name, i) for i in by_pool[pool] - set(ids))
            groups[pool][name] = (ids, fast, certified)
    require(seen == {name for name,r in sources.items() if r['status'] != 'CORRECT'}
            and len(seen) == manifest['submissions'] == 42386, 'Incorrect submission coverage')
    require(excluded == {(r['source'],r['referenceId']) for r in read(cohort/'ast-identical-exclusions.json')}
            and len(excluded) == 21, 'Changed AST-identical exclusions')
    ordered = {pool: iter(sorted(values.items())) for pool, values in groups.items()}
    combined = hashlib.sha256()
    hashes = {}
    for shard in manifest['shards']:
        path = cohort/shard['path']
        rows = 0
        with path.open('xb') as stream:
            students = ordered[tuple(shard['pool'])]
            for _ in range(shard['submissions']):
                name, (ids, fast, certified) = next(students)
                source = sources[name]
                for i, a, b in zip(ids, fast, certified, strict=True):
                    ref = references[i]
                    fields = ['paid',name,source['studentPredicate'],source['sourceSha256'],
                              ref['source'],ref['predicate'],ref['sourceSha256'],str(a)]
                    if a != b:
                        fields.append(str(b))
                    raw = ('\t'.join(fields)+'\n').encode()
                    stream.write(raw)
                    combined.update(raw)
                    rows += 1
        require(rows == shard['rows'] and sha(path) == shard['sha256'], 'Shard drift '+shard['id'])
        hashes[shard['id']] = create_plan(path, work/'plans'/(shard['id']+'.tsv'))
    require(all(next(students, None) is None for students in ordered.values()) and
            combined.hexdigest() == manifest['combinedInputsSha256'] == expected['combinedInputsSha256'],
            'Incomplete native input bindings')
    write(work/'plans/manifest.json',hashes)
    require(sha(work/'plans/manifest.json') == identity['files']['plans/manifest.json'],
            'Execution order differs from published plans')


def prepare(args):
    native, upstream, headline = args.native, args.baseline, args.headline
    official = read(native/'runner-identity.json')
    engine = official['engine']
    require(sha(args.jar) == engine['jarSha256'], 'Supply the JAR with SHA-256 '+engine['jarSha256'])
    workers = args.workers if args.workers is not None else min(official['initialControl']['workers'], len(os.sched_getaffinity(0)))
    require(1 <= workers <= len(os.sched_getaffinity(0)), 'Requested workers exceed the available cores')
    args.output.mkdir(parents=True)
    work = args.output/'run'
    for name in ('original-inputs','runner','runner-classes','engine','plans','cohort/jobs',
                 'logs','results/incidents','results/inflight'):
        (work/name).mkdir(parents=True)
    for subdir in ('classified-data','lib'):
        (work/'original-inputs'/subdir).symlink_to(args.repo/subdir, target_is_directory=True)
    copy_jar = work/engine['jarPath']
    shutil.copyfile(args.jar, copy_jar)
    build = work/engine['buildReceipt']
    with gzip.open(headline/'run-manifest.json.gz','rb') as source, build.open('xb') as stream:
        shutil.copyfileobj(source, stream)
    require(sha(build) == engine['buildReceiptSha256'], 'Changed run manifest')
    manifest = read(build)
    require(manifest['experimentJar']['sha256'] == sha(copy_jar) and
            manifest['git']['commit'] == engine['commit'], 'Wrong measured build')
    source_files = official['files']
    libs = {p.name for p in (args.repo/'lib').glob('*.jar')}
    require(libs == {Path(name).name for name in source_files if name.startswith('original-inputs/lib/')},
            'Wrong library set')
    for lib in libs:
        name = 'original-inputs/lib/'+lib
        require(sha(work/name) == source_files[name], 'Changed dependency '+lib)
    for name, digest in source_files.items():
        if name.startswith('runner/'):
            require(sha(upstream/'reproduce'/name) == digest, 'Changed replay driver '+name)
            shutil.copyfile(upstream/'reproduce'/name, work/name)
    subprocess.run(['javac','--release','17','-encoding','UTF-8','-cp',f"{copy_jar}:{work}/original-inputs/lib/*",
                    '-d',work/'runner-classes',work/'runner/ExhaustiveNativeReplay.java'],check=True)
    sys.path.insert(0,str(work/'runner'))
    from plans import create_plan
    write_plans(work, native, headline, upstream, official, create_plan)
    for name, digest in source_files.items():
        if name.startswith('fresh/'):
            continue
        require(sha(work/name) == digest, 'File differs from measured build '+name)
    actual_files = {name: digest for name, digest in source_files.items() if not name.startswith('fresh/')}
    actual_classes = {str(p.relative_to(work)) for p in (work/'runner-classes').rglob('*.class')}
    require(actual_classes == {n for n in actual_files if n.startswith('runner-classes/')},
            'Unexpected compiled driver classes')
    control = dict(official['initialControl'], workers=workers)
    write(work/'runner-control.json',control)
    reproduction = dict(official, schema='portable-native-ranking-rerun-v1', candidateRunId=str(uuid.uuid4()),
                        reproducedRunId=official['candidateRunId'], initialControl=control, files=actual_files)
    write(work/'runner-identity.json', reproduction)
    # The same three-selector Java calibration as the measured run also tests false acceptance.
    sys.path.insert(0,str(upstream/'reproduce'))
    import smoke
    smoke.ROOT = args.output
    smoke.run()
    from fault_controls import run as run_fault_controls
    controls = run_fault_controls(args.repo)
    write(args.output/'fault-controls.json',controls)
    require(controls['status']=='VERIFIED', 'Fault controls failed')
    write(args.output/'prepared.json',dict(runId=reproduction['candidateRunId'],
          measuredRunId=official['candidateRunId'], identitySha256=sha(work/'runner-identity.json'),
          rows=official['rows'], shards=official['shards'], combinedInputsSha256=official['freshScoreAuthority']['combinedInputsSha256'],
          executionPlansSha256=sha(work/'plans/manifest.json'), jarSha256=sha(copy_jar)))
    print('Prepared', official['rows'], 'rows in',official['shards'],'shards.',flush=True)


def temporal_archive(args):
    """Check the release asset before accepting a program from a different JVM allocation order."""
    descriptor = read(args.native/'temporal-witnesses.json')
    path = args.temporal_witnesses or args.native/descriptor['asset']
    if not path.exists() and args.temporal_witnesses is None:
        return nullcontext(None)
    require(path.is_file() and path.stat().st_size == descriptor['bytes'] and
            sha(path) == descriptor['sha256'], 'Temporal witness asset has the wrong length or SHA-256')
    archive = zipfile.ZipFile(path)
    entries = archive.infolist()
    if (len(entries) != len(set(archive.namelist())) or len(entries) != descriptor['captures'] or
            sum(entry.file_size for entry in entries) != descriptor['compressedCaptureBytes']):
        archive.close()
        raise ValueError('Temporal witness inventory differs from the release descriptor')
    return archive


def occurrences_helper(baseline):
    script = baseline/'reproduce/analysis/occurrences.py'
    runtime = baseline/'reproduce/checks/native_commitment.py'
    require(sha(script) == 'c31a4a416658dbb1273e1f37ce66fb228f7700872bb148fb13a8a56bb77fc9e6' and
            sha(runtime) == '7e1b99c660cdd98ffa5b294eb7338f81685419949246d930dfe69588766cbc6d',
            'Changed occurrence or native program verifier')
    spec = importlib.util.spec_from_file_location('verified_occurrences', script)
    helper = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(helper)
    require(Path(sys.modules['native_commitment'].__file__).resolve() == runtime.resolve(),
            'Unexpected native program verifier')
    return helper


def verify_translation(helper, before_raw, after_raw, before, after):
    projected = []
    for raw, row in ((before_raw, before), (after_raw, after)):
        projection = helper.project(raw, row['fastDistance'], row['fastBlockCount'])
        require(helper.digest(projection['program']) == row['fastSequenceSha256'] == row['certifiedSequenceSha256'],
                'Temporal capture does not reconstruct its two original committed programs')
        projected.append(projection)
    old, new = projected
    offset = helper.offset_between(old, new)
    require(offset != 0 and helper.offset_between(new, old) == -offset,
            'Temporal programs lack a consistent source-bound occurrence translation')
    for source, target, delta in ((old, after, offset), (new, before, -offset)):
        restored = helper.archived_label_reconstruction(source['program'], delta)
        require(helper.digest(restored) == target['fastSequenceSha256'],
                'Translated temporal program differs from the archived ordered edits')
    return offset


def verify_shard(work, shard, archive, measured_id, identity_digest, check_native, check_programs, number_type,
                 helper, temporal_witnesses):
    name = shard['id']
    jobs = work/'cohort'/shard['path']
    ledger = work/'results'/(name+'.jsonl')
    receipt = read(work/'results'/(name+'.receipt.json'))
    original = json.loads(archive.read(name+'.receipt.json'))
    require(receipt['identitySha256'] == identity_digest and receipt['outputSha256'] == sha(ledger) and
            original['candidateRunId'] == measured_id and original['inputSha256'] == receipt['inputSha256'] ==
            shard['sha256'] == sha(jobs) and original['rows'] == receipt['rows'] == shard['rows'],
            'Unbound result '+name)
    official_bytes = hashlib.sha256()
    modes, comparisons = Counter(), Counter()
    with archive.open(name+'.jsonl') as expected, ledger.open('rb') as actual, jobs.open() as selectors:
        for ordinal, (old, new, job) in enumerate(zip(expected, actual, selectors, strict=True)):
            official_bytes.update(old)
            left, right = json.loads(old), json.loads(new)
            fields = job.rstrip('\n').split('\t')
            require(right['ordinal'] == ordinal and right['checked'] is True and
                    [right[k] for k in ('kind','left','leftPredicate','right','rightPredicate')] ==
                    [fields[i] for i in (0,1,2,4,5)] and right['expected'] == int(fields[7]) and
                    check_native(right, int(fields[7])), f'Unchecked result {name}:{ordinal}')
            mode = right['sequenceKind']
            translated = False
            if mode == 'TEMPORAL_BLOCK_EFFECTS':
                capture = work/'results/temporal-witnesses'/name/(str(ordinal)+'.json.gz')
                require(sha(capture) == right.pop('temporalWitnessSha256'), 'Temporal capture checksum mismatch')
                original_capture_hash = left.pop('temporalWitnessSha256')
                fresh_raw = gzip.decompress(capture.read_bytes())
                proof = json.loads(fresh_raw, parse_float=number_type)
                require(proof['status'] == right['status'] and proof['reason'] == right['reason'] and all(
                        proof.get(flag) is True for flag in ('sourceCertificatesChecked','fixedChoiceReplaysChecked','endpointCorrespondenceChecked')),
                        'Temporal certificate check missing')
                check_programs(proof, right)
                if left['fastSequenceSha256'] != right['fastSequenceSha256']:
                    require(temporal_witnesses is not None,
                            f'At {name}:{ordinal} the temporal occurrence coordinates differ. '
                            'Supply the published asset with verify --temporal-witnesses PATH.')
                    packed = temporal_witnesses.read(f'{name}/{ordinal}.json.gz')
                    require(hashlib.sha256(packed).hexdigest() == original_capture_hash,
                            f'Original temporal witness differs at {name}:{ordinal}')
                    verify_translation(helper, gzip.decompress(packed), fresh_raw, left, right)
                    for field in ('fastSequenceSha256','certifiedSequenceSha256'):
                        del left[field], right[field]
                    translated = True
            require(json.dumps(left, sort_keys=True) == json.dumps(right, sort_keys=True),
                    f'Published scores or ordered edits differ at {name}:{ordinal}')
            modes[mode] += 1
            comparisons['translatedTemporal' if translated else 'literal'] += 1
    require(sum(modes.values()) == shard['rows'] and official_bytes.hexdigest() == original['outputSha256'],
            'Incomplete or changed published rows '+name)
    return modes, comparisons


def verify_rows(args, work, fresh):
    sys.path.insert(0, str(args.baseline/'reproduce/checks'))
    from native_commitment import check_programs, SerializedNumber
    from verify_results import check_native
    cohort = read(work/'cohort/manifest.json')
    identity_digest = sha(work/'runner-identity.json')
    modes, comparisons = Counter(), Counter()
    helper = occurrences_helper(args.baseline)
    with temporal_archive(args) as witnesses:
        for start in range(0, len(cohort['shards']), 50):
            shards = cohort['shards'][start:start+50]
            with zipfile.ZipFile(args.native/'raw'/f'rows-{start//50:03d}.zip') as archive:
                expected_files = {s['id'] + ext for s in shards for ext in ('.jsonl','.receipt.json')}
                require(len(archive.namelist()) == len(expected_files) and set(archive.namelist()) == expected_files,
                        'Unexpected or missing native rows in '+archive.filename)
                for shard in shards:
                    kinds, outcomes = verify_shard(work, shard, archive, fresh['reproducedRunId'], identity_digest,
                                                  check_native, check_programs, SerializedNumber, helper, witnesses)
                    modes.update(kinds)
                    comparisons.update(outcomes)
    require(sum(modes.values()) == sum(comparisons.values()) == cohort['rows'] == 1894168, 'Incomplete rerun')
    return dict(status='VERIFIED',rows=cohort['rows'],modes=dict(modes),nativeRunId=fresh['candidateRunId'],
                measuredRunId=fresh['reproducedRunId'],identitySha256=identity_digest,
                literalMatches=comparisons['literal'],translatedTemporalMatches=comparisons['translatedTemporal'])


def execute(args):
    work=args.output/'run'
    prepared=read(args.output/'prepared.json')
    fresh=read(work/'runner-identity.json')
    require(prepared['identitySha256']==sha(work/'runner-identity.json') and
            fresh['reproducedRunId']==read(args.native/'runner-identity.json')['candidateRunId'], 'Wrong prepared run')
    if args.command=='run':
        require(not (work/'producer-complete.json').exists(),'This run is complete. Use verify to repeat comparison.')
        subprocess.run([sys.executable,'-B',work/'runner/supervise.py'],check=True)
    result=read(work/'producer-complete.json')
    require(result['candidateRunId']==fresh['candidateRunId'] and result['attemptedRows']==fresh['rows'] and
            result['completedShardStatusCounts']=={'MATCHED':fresh['rows']} and result['pendingShards']==0 and
            result['completedShards']==fresh['shards'], 'Incomplete or discrepant native replay. Inspect run/results.')
    verified=verify_rows(args,work,fresh)
    receipt = args.output/'verification.json'
    if receipt.exists():
        require(read(receipt)==verified, 'Saved verification receipt differs from the independent recount')
    else:
        write(receipt,verified)
    print(json.dumps(verified,sort_keys=True))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('command',choices=('prepare','run','verify'))
    parser.add_argument('output',type=Path,help='Fresh workspace for prepare, same workspace for run/verify')
    parser.add_argument('--repo',type=Path,help='Full release checkout (default: current Git working tree)')
    parser.add_argument('--native',type=Path,help='Released native bundle (default: parent of reproduce/)')
    parser.add_argument('--baseline',type=Path,help='v3.5 native directory with the pinned catalogs and Java driver')
    parser.add_argument('--headline',type=Path,help='Released v3.6-preview headline directory')
    parser.add_argument('--temporal-witnesses',type=Path,help='Release asset for comparing temporal occurrence coordinates')
    parser.add_argument('--jar',type=Path,help='Exact measured engine, required for prepare')
    parser.add_argument('--workers',type=int,help='Override the available worker count during prepare')
    args=parser.parse_args()
    if args.command=='prepare' and not args.jar:
        parser.error('prepare requires --jar')
    repo=args.repo or Path(subprocess.check_output(['git','rev-parse','--show-toplevel'],text=True).strip())
    args.repo=repo.resolve()
    results=args.repo/'docs/experimental-results'
    args.native=(args.native or Path(__file__).resolve().parents[1]).resolve()
    args.baseline=(args.baseline or results/'v3.5/native').resolve()
    args.headline=(args.headline or results/'v3.6-preview/headline').resolve()
    args.output=args.output.resolve()
    if args.command=='prepare':
        prepare(args)
    else:
        execute(args)


if __name__=='__main__':
    main()
