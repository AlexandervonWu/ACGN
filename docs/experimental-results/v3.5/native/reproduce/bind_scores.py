"""Verify native input bytes by reconstructing them from the completed augmenter."""
import argparse
from array import array
import csv
import hashlib
import importlib.util
import itertools
import json
import gzip
import shutil
from pathlib import Path

COHORT_SHA = '074fbe5573ccf33de100f85cc14a7d0f33c297271b933401ee061d066da99ff5'
ROWS = 1_894_168


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(path):
    with path.open('rb') as stream:
        h = hashlib.sha256()
        for data in iter(lambda: stream.read(4 * 1024**2), b''):
            h.update(data)
        return h.hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def tsv(path):
    with path.open(newline='') as stream:
        yield from csv.DictReader(stream, delimiter='\t')


def record(rows, name):
    selected = [r for r in rows if r['path'] == name]
    require(len(selected) == 1, 'Expected one manifest record for ' + name)
    return selected[0]


def source_hashes(repo, old, catalog):
    hashes = {}
    for path, row in catalog.items():
        old_bytes = (old / path).read_bytes()
        new = sha(repo / 'classified-data' / path)
        require(hashlib.sha256(old_bytes).hexdigest() == row['sourceSha256'] == new,
                'Changed original or measured source ' + path)
        original_oid = hashlib.sha1(b'blob ' + str(len(old_bytes)).encode() + b'\0' + old_bytes).hexdigest()
        require(original_oid == row['gitBlob'], 'Source Git blob mismatch ' + path)
        hashes[path] = new
    return hashes


def bind(repo, artifacts, baseline, output):
    """Each emitted TSV row is composed with fresh selectors, source bytes and both-arm scores."""
    inputs = baseline / 'cohort'
    manifest_file = artifacts / 'run-manifest.json'
    manifest = read(manifest_file)
    require(manifest['status'] == 'complete' and manifest['git']['dirty'] is False,
            'Expected closed clean measured publication manifest')
    meta = read(inputs / 'manifest.json')
    require(sha(inputs / 'manifest.json') == COHORT_SHA, 'Original job manifest drift')
    for name, digest in meta['supportingFiles'].items():
        require(sha(inputs / name) == digest, 'Input catalog drift ' + name)
    require(meta['dataset']['sha256'] == manifest['dataset']['sha256'], 'Q2 corpus fingerprint changed')
    aug = artifacts / 'alloy4fun-augmented/index.json'
    index_sha = sha(aug)
    stages = [s for s in manifest['stages'] if s['name'] == 'augmenter']
    require(len(stages) == 1 and record(stages[0]['outputs'], 'index.json')['sha256'] ==
            record(manifest['artifacts'], 'alloy4fun-augmented/index.json')['sha256'] == index_sha,
            'Raw index digest differs from measured augmenter')
    selected = {r['source']:r for r in tsv(inputs / 'source-catalog.tsv')}
    require(len(selected) == meta['selectedSourceFiles'], 'Missing source selections')
    hashes = source_hashes(repo, baseline / 'frozen/classified-data', selected)
    students = {p for p,r in selected.items() if r['status'] != 'CORRECT'}
    reference_ids = {}
    references = {}
    for ref in tsv(inputs / 'reference-catalog.tsv'):
        number = int(ref['referenceId'])
        key = (ref['questionSet'], ref['invariantId'], ref['source'], ref['predicate'])
        require(key not in reference_ids and number not in references and hashes[ref['source']] == ref['sourceSha256'],
                'Ambiguous reference or mismatched reference source')
        reference_ids[key] = number
        references[number] = ref
    require(len(references) == meta['references'] == 4496, 'Incomplete reference inventory')
    parser = Path(__file__).parent / 'lib/verify_historical_pair_coverage.py'
    spec = importlib.util.spec_from_file_location('published_ranking', parser)
    parsing = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(parsing)
    scores = {}
    alias_differences = 0
    for result in parsing.batch_rows(aug, 'incorrectNearest'):
        path, group, inv, left = (result[k] for k in ('relativePath','questionSet','invariantId','leftPredicate'))
        require(path in students and path not in scores and
                (group,left,result['rightPredicate'],result['statusFolder'].upper()) ==
                (path.split('/')[0],selected[path]['studentPredicate'],selected[path]['oraclePredicate'],selected[path]['status']),
                'Incorrect submission or predicate ' + path)
        arms = []
        for name in ('legacyCanonicalRanking', 'canonicalRanking'):
            by_id = {}
            for candidate in result[name]:
                source = candidate['referenceSource']
                _, predicate = parsing.source_endpoint(inv, (source, candidate['referenceName']))
                number = reference_ids[(group, inv, source, predicate)]
                cost = candidate['distance']
                require(type(cost) is int and cost >= 0 and number not in by_id and
                        candidate['referenceKind'] == references[number]['kind'], 'Invalid candidate for ' + path)
                by_id[number] = cost
                alias_differences += candidate['referenceName'] != references[number]['name']
            arms.append(by_id)
        require(arms[0] and arms[0].keys() == arms[1].keys(), 'Reference sets differ between measured arms at ' + path)
        ordered = sorted(arms[0])
        scores[path] = (left, array('I', ordered), *(array('I', (arm[n] for n in ordered)) for arm in arms))
    require(scores.keys() == students and len(students) == 42386, 'Incomplete measured submissions')
    output.mkdir()
    (output/'jobs').mkdir()
    for name in meta['supportingFiles']:
        shutil.copyfile(inputs/name, output/name)
    combined = hashlib.sha256()
    historical = hashlib.sha256()
    total = 0
    fast_changes = certified_changes = disagreements = zero_scores = 0
    shards = []
    with gzip.GzipFile(output/'fresh-ranking-scores.jsonl.gz','wb',mtime=0) as exported, (output/'score-changes.tsv').open('w') as changed:
        changed.write('shard\tordinal\tsubmission\treferenceId\tv34\tfast\tcertified\n')
        for shard in meta['shards']:
            job = inputs / shard['path']
            require(sha(job) == shard['sha256'], 'Historical job changed ' + shard['id'])
            current = hashlib.sha256()
            num = summed = largest = 0
            with job.open('rb') as stream, (output/shard['path']).open('xb') as fresh:
                for raw_student, rows in itertools.groupby(stream, key=lambda line: line.split(b'\t',2)[1]):
                    path = raw_student.decode()
                    left, ids, fast, certified = scores.pop(path)
                    exported.write((json.dumps([path,list(ids),list(fast),list(certified)],separators=(',',':'))+'\n').encode())
                    for actual, number, distance, cert_distance in itertools.zip_longest(rows, ids, fast, certified):
                        require(None not in (actual,number,distance,cert_distance), 'Wrong candidate count for ' + path)
                        ref = references[number]
                        fields = ['paid',path,left,hashes[path],ref['source'],ref['predicate'],hashes[ref['source']]]
                        prefix = ('\t'.join(fields)+'\t').encode()
                        old_head, old_distance = actual.rstrip(b'\n').rsplit(b'\t', 1)
                        require(old_head+b'\t' == prefix, 'Selected endpoint changed at ' + shard['id'] + ':' + str(num))
                        previous = int(old_distance)
                        fresh_row = prefix+str(distance).encode()+(b'\t'+str(cert_distance).encode() if cert_distance != distance else b'')+b'\n'
                        if distance != previous or cert_distance != previous:
                            changed.write(f"{shard['id']}\t{num}\t{path}\t{number}\t{previous}\t{distance}\t{cert_distance}\n")
                        fast_changes += distance != previous
                        certified_changes += cert_distance != previous
                        disagreements += distance != cert_distance
                        zero_scores += distance == 0 or cert_distance == 0
                        fresh.write(fresh_row)
                        historical.update(actual)
                        current.update(fresh_row)
                        combined.update(fresh_row)
                        num += 1
                        summed += distance
                        largest = max(largest, distance)
            require(num == shard['rows'], 'Incorrect native shard count ' + shard['id'])
            shards.append(dict(shard,sha256=current.hexdigest(),expectedScoreMax=largest,expectedScoreSum=summed))
            total += num
    require(not scores and total == meta['rows'] == ROWS and historical.hexdigest() == meta['combinedInputsSha256'],
            'Incomplete reconstructed native cohort')
    result = dict(schema='acgn-fresh-native-ranking-score-binding-v2', status='VERIFIED',
                runId=manifest['runId'], commit=manifest['git']['commit'], jarSha256=manifest['experimentJar']['sha256'],
                manifestSha256=sha(manifest_file), rawAugmenterSha256=index_sha, combinedInputsSha256=combined.hexdigest(),
                originalCohortSha256=COHORT_SHA, originalInputsSha256=historical.hexdigest(),
                sourceCatalogSha256=meta['supportingFiles']['source-catalog.tsv'],
                referenceCatalogSha256=meta['supportingFiles']['reference-catalog.tsv'], datasetSha256=meta['dataset']['sha256'],
                datasetTree=meta['dataset']['gitTree'], sourceFilesRehashedPerCopy=len(hashes), references=len(references),
                submissions=len(students), rows=total, shards=len(shards), pools=meta['pools'],
                aliasDifferencesAcrossBothArms=alias_differences, bothArmNumericDisagreements=disagreements,
                historicalFastScoreChanges=fast_changes, historicalCertifiedScoreChanges=certified_changes,
                zeroScoreRows=zero_scores, sourcePredicateOrIdentityChanges=0,
                freshScoresSha256=sha(output/'fresh-ranking-scores.jsonl.gz'), scoreChangesSha256=sha(output/'score-changes.tsv'),
                checkerSha256=sha(Path(__file__)), parserSha256=sha(parser))
    result_manifest = {k:meta[k] for k in ('dataset','pools','references','rows','submissions','selectedSourceFiles','maxShardRows','supportingFiles')}
    result_manifest.update(schema='acgn-fresh-paid-ranking-inputs-v1',shards=shards,releaseCommit=manifest['git']['commit'],
                           measuredRunId=result['runId'],measuredCommit=result['commit'],jarSha256=result['jarSha256'],
                           combinedInputsSha256=result['combinedInputsSha256'],historicalCohortSha256=COHORT_SHA,
                           publishedScoreFile='fresh-ranking-scores.jsonl.gz',publishedScoreSha256=result['freshScoresSha256'])
    (output/'manifest.json').write_text(json.dumps(result_manifest,indent=2,sort_keys=True)+'\n')
    (output/'score-binding.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    return result
