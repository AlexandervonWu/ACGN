"""Verify native input bytes by reconstructing them from the completed augmenter."""
import argparse
from array import array
import csv
import hashlib
import importlib.util
import itertools
import json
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


def bind(repo, artifacts, baseline):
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
    parser = repo / 'scripts/verify_historical_pair_coverage.py'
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
        for name in ('canonicalRanking', 'legacyCanonicalRanking'):
            by_id = {}
            for candidate in result[name]:
                source = candidate['referenceSource']
                _, predicate = parsing.source_endpoint(inv, (source, candidate['referenceName']))
                number = reference_ids[(group, inv, source, predicate)]
                cost = candidate['distance']
                require(type(cost) is int and cost > 0 and number not in by_id and
                        candidate['referenceKind'] == references[number]['kind'], 'Invalid candidate for ' + path)
                by_id[number] = cost
                alias_differences += candidate['referenceName'] != references[number]['name']
            arms.append(by_id)
        require(arms[0] and arms[0] == arms[1], 'Fresh numerical or selection disagreement for ' + path)
        ordered = sorted(arms[0])
        scores[path] = (left, array('I', ordered), array('I', (arms[0][n] for n in ordered)))
    require(scores.keys() == students and len(students) == 42386, 'Incomplete measured submissions')
    combined = hashlib.sha256()
    total = 0
    for shard in meta['shards']:
        job = inputs / shard['path']
        digest = hashlib.sha256()
        count = 0
        with job.open('rb') as stream:
            for raw_student, rows in itertools.groupby(stream, key=lambda line: line.split(b'\t',2)[1]):
                path = raw_student.decode()
                left, ids, costs = scores.pop(path)
                for actual, number, cost in itertools.zip_longest(rows, ids, costs):
                    require(actual is not None and number is not None and cost is not None, 'Wrong candidate count for ' + path)
                    ref = references[number]
                    reconstructed = ('\t'.join(['paid',path,left,hashes[path],ref['source'],ref['predicate'],
                                                 hashes[ref['source']],str(cost)])+'\n').encode()
                    require(reconstructed == actual, 'Changed selected input at ' + shard['id'] + ':' + str(count))
                    digest.update(reconstructed)
                    combined.update(reconstructed)
                    count += 1
        require(digest.hexdigest() == shard['sha256'] and count == shard['rows'], 'Incorrect original shard ' + shard['id'])
        total += count
    require(not scores and total == meta['rows'] == ROWS and combined.hexdigest() == meta['combinedInputsSha256'],
            'Incomplete reconstructed native cohort')
    return dict(schema='acgn-fresh-native-ranking-score-binding-v1', status='VERIFIED',
                runId=manifest['runId'], commit=manifest['git']['commit'], jarSha256=manifest['experimentJar']['sha256'],
                manifestSha256=sha(manifest_file), rawAugmenterSha256=index_sha, combinedInputsSha256=combined.hexdigest(),
                originalCohortSha256=COHORT_SHA, sourceCatalogSha256=meta['supportingFiles']['source-catalog.tsv'],
                referenceCatalogSha256=meta['supportingFiles']['reference-catalog.tsv'], datasetSha256=meta['dataset']['sha256'],
                datasetTree=meta['dataset']['gitTree'], sourceFilesRehashedPerCopy=len(hashes), references=len(references),
                submissions=len(students), rows=total, shards=len(meta['shards']), pools=meta['pools'],
                aliasDifferencesAcrossBothArms=alias_differences, bothArmNumericDisagreements=0,
                sourcePredicateDistanceOrIdentityChanges=0, checkerSha256=sha(Path(__file__)), parserSha256=sha(parser))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('repo','artifacts','baseline','output'):
        parser.add_argument('--' + key, required=True, type=Path)
    args = parser.parse_args()
    data = bind(args.repo, args.artifacts, args.baseline)
    with args.output.open('x') as stream:
        json.dump(data, stream, sort_keys=True, indent=2)
        stream.write('\n')
