#!/usr/bin/env python3
"""Independently join the registered native observations, headline scores, and v3.5 commitments."""
import argparse
from array import array
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
from itertools import groupby, islice
import json
from pathlib import Path
import re
import sys
from zipfile import ZipFile


sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parent
TEMPORAL_FILENAME = 'acgn-v3.6-temporal-witnesses.zip'
REGISTRATION = 'f7405b0795a0bd145afef790dcd4b6415623e903878970efea3e0b6c2d4b1ff6'
V35_SUMMARY = 'f132320953f89fb791eeb1f78cd678f37979a41995d8211842175f809355b51f'
HEADLINE = {
    'ranking-scores.jsonl.gz': '66cfcfa5f4897a04efdaedac69eaba03f497cac0d12b11fd828d51163dcf23f8',
    'inputs/references.jsonl.gz': 'a135caa38f3c6720fb5c00581fe4a72808068081c6e2a2d7b4f4e44ed3e51524',
    'paired-comparisons.jsonl.gz': '84c8bcdeab73dd11626c6fafbb0decccc745acba7017c9614c8554ea05d114b7',
    'ast-identical-cross-file.csv': '19935c412c017d3e6ddba468edc3c629bc108c231204e80cc9df841f5f97aace',
    'run-receipt.json': '824f02245b6d3d09e902994f7858a5a1e23a5b827370fcc5c5e31824c846ad48',
}
ROWS, SUBMISSIONS, REFS, POOLS, OMISSIONS, SHARDS = 1894168, 42386, 4496, 181, 21, 1059
MODES = {'FLAT_ACTIONS': ('F', 'ActionCount'), 'TEMPORAL_BLOCK_EFFECTS': ('T', 'BlockCount')}
DIGEST = re.compile('[a-f0-9]{64}')
PROOFS = ('checked', 'sourceCertificatesChecked', 'endpointCorrespondenceChecked',
          'fixedChoiceReplaysChecked', 'nativeSequencesEqual')


def need(condition, message):
    if not condition:
        raise ValueError(message)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def pinned(path, digest):
    raw = path.read_bytes()
    need(sha(raw) == digest, f'SHA-256 mismatch for {path}')
    return raw


def loads(path):
    return json.loads(path.read_bytes())


def gzrows(path):
    with gzip.open(path, 'rb') as stream:
        yield from map(json.loads, stream)


def unique(mapping, key, value):
    need(key not in mapping, f'Duplicate selection {key}')
    mapping[key] = value


def has_digest(value):
    return isinstance(value, str) and DIGEST.fullmatch(value) is not None


def number(value):
    return type(value) is int and value >= 0


class Enrollment:
    def __init__(self, repo, headline, prior):
        self.prior = prior
        self.previous = json.loads(pinned(prior/'summary.json', V35_SUMMARY))
        self.manifest = json.loads(pinned(prior/'cohort-manifest.json', self.previous['inputManifestSha256']))
        self.bindings = json.loads(pinned(prior/'shard-bindings.json', self.previous['shardBindingsSha256']))
        self.plans = json.loads(pinned(prior/'execution-plan-hashes.json', self.previous['executionPlansSha256']))
        need(len(self.bindings) == len(self.manifest['shards']) == len(self.plans) == SHARDS, 'Missing baseline shards')
        for name, digest in self.manifest['supportingFiles'].items():
            pinned(prior/name, digest)
        pinned(prior/'fresh-ranking-scores.jsonl.gz', self.manifest['publishedScoreSha256'])
        for name, digest in HEADLINE.items():
            pinned(headline/name, digest)
        self.headline = loads(headline/'run-receipt.json')
        self.corpus = {}
        dataset = repo/'classified-data'
        root_hash = hashlib.sha256()
        size = 0
        for path in sorted(dataset.rglob('*.als'), key=lambda p: p.relative_to(dataset).as_posix()):
            relative = path.relative_to(dataset).as_posix()
            raw = path.read_bytes()
            root_hash.update(relative.encode() + b'\0' + raw + b'\xff')
            size += len(raw)
            self.corpus[relative] = sha(raw)
        actual = len(self.corpus), size, root_hash.hexdigest()
        baseline = self.manifest['dataset']
        headline_dataset = self.headline['dataset']
        need(actual == (baseline['fileCount'], baseline['bytes'], baseline['sha256'])
             == (headline_dataset['fileCount'], headline_dataset['byteCount'], headline_dataset['sha256']),
             'Corpus count, byte length, or content digest differs')
        self.refs, ref_names = {}, {}
        pools = defaultdict(set)
        for row in gzrows(headline/'inputs/references.jsonl.gz'):
            ref, group = row['id'], tuple(row['group'])
            need(number(ref) and self.corpus[row['source']] == row['sha'], 'Invalid reference identity')
            unique(self.refs, ref, (row['source'], row['operator'], row['sha'], group))
            unique(ref_names, (group, row['name'], row['kind'], row['source']), ref)
            pools[group].add(ref)
        with (prior/'reference-catalog.tsv').open(encoding='utf-8', newline='') as stream:
            ref_ids = set()
            for row in csv.DictReader(stream, delimiter='\t'):
                group = (row['questionSet'], row['invariantId'])
                rid = int(row['referenceId'])
                need(rid not in ref_ids and self.refs[rid] == (row['source'], row['predicate'], row['sourceSha256'], group)
                     and ref_names[group, row['name'], row['kind'], row['source']] == rid, 'Reference catalog changed')
                ref_ids.add(rid)
        self.subs = {}
        for row in gzrows(headline/'paired-comparisons.jsonl.gz'):
            if row['status'] != 'CORRECT':
                unique(self.subs, row['path'], (row['left'], row['right'], row['status']))
        with (prior/'source-catalog.tsv').open(encoding='utf-8', newline='') as stream:
            previous_subs = set()
            for row in csv.DictReader(stream, delimiter='\t'):
                p = row['source']
                need(self.corpus[p] == row['sourceSha256'], f'Source content differs for {p}')
                if row['status'] != 'CORRECT':
                    need(p not in previous_subs and self.subs[p] == (row['studentPredicate'], row['oraclePredicate'], row['status']),
                         f'Source catalog mismatch for {p}')
                    previous_subs.add(p)
        self.omissions = defaultdict(set)
        with (headline/'ast-identical-cross-file.csv').open(encoding='utf-8', newline='') as stream:
            for row in csv.DictReader(stream):
                p = row['incorrectPath']
                group = (row['questionSet'], row['invariantId'])
                rid = ref_names[group, row['referenceName'], row['referenceKind'], row['referenceSource']]
                need(self.group(p) == group and self.subs[p][2] == row['statusFolder'] and bool(row['rawAstFingerprint'])
                     and rid not in self.omissions[p], f'Invalid AST-identical exclusion for {p}')
                self.omissions[p].add(rid)
        cuts = {(p, rid) for p, ids in self.omissions.items() for rid in ids}
        old_cuts = loads(prior/'ast-identical-exclusions.json')
        need(len(cuts) == len(old_cuts) == OMISSIONS and cuts == {(r['source'], r['referenceId']) for r in old_cuts},
             'Different exclusions across editions')
        self.scores = {}
        self.logical = 0
        for p, ids, fast, certified in gzrows(headline/'ranking-scores.jsonl.gz'):
            pool = pools[self.group(p)]
            expected_ids = pool - self.omissions.get(p, set())
            need(ids == sorted(expected_ids) and len(ids) == len(fast) == len(certified)
                 and all(number(x) for x in ids + fast + certified), f'Incorrect ranking pool or scores for {p}')
            unique(self.scores, p, (array('H', ids), array('I', fast), array('I', certified)))
            self.logical += len(pool)
        self.pools = len(pools)
        need(self.logical == ROWS + OMISSIONS and self.pools == POOLS
             and self.scores.keys() == self.subs.keys() == previous_subs and len(self.scores) == SUBMISSIONS
             and set(range(REFS)) == self.refs.keys() == ref_ids, 'Paid ranking population differs')

    def group(self, p):
        return p.split('/', 1)[0], self.subs[p][0]

    def keys(self):
        previous_scores = iter(gzrows(self.prior/'fresh-ranking-scores.jsonl.gz'))
        seen = set()
        for chunk_no, chunk in enumerate(self.previous['chunks']):
            name = f'native-ranking-{chunk_no:03d}.jsonl.gz'
            path = self.prior/name
            need(chunk['path'] == name and path.stat().st_size == chunk['bytes'], 'Invalid v3.5 native chunk')
            pinned(path, chunk['sha256'])
            pairs, submissions = 0, 0
            for p, entries in gzrows(path):
                old_p, old_ids, old_fast, old_cert = next(previous_scores)
                ids, fast, cert = self.scores[p]
                need(p == old_p and p not in seen and list(ids) == old_ids and len(ids) == len(entries) == len(old_fast) == len(old_cert),
                     f'v3.5 commitment/source/score join failed for {p}')
                seen.add(p)
                for i, (rid, mode, length, digest) in enumerate(entries):
                    need(rid == ids[i] and mode in ('F', 'T') and number(length) and has_digest(digest), f'Bad baseline entry for {p}')
                    yield p, rid, fast[i], cert[i], old_fast[i], old_cert[i], mode, length, digest
                pairs += len(ids)
                submissions += 1
            need((pairs, submissions) == (chunk['rows'], chunk['submissions']), 'Incomplete v3.5 chunk')
        need(next(previous_scores, None) is None and seen == self.scores.keys(), 'Historical inventory incomplete')


def job_line(catalog, item):
    p, rid, fast, cert = item[:4]
    target, op, digest, _ = catalog.refs[rid]
    values = ['paid', p, catalog.subs[p][0], catalog.corpus[p], target, op, digest, str(fast)]
    if fast != cert:
        values.append(str(cert))
    return '\t'.join(values).encode()


def validate_inputs(native, catalog, registration_pin):
    r = json.loads(pinned(native/'registration.json', registration_pin))
    ident = json.loads(pinned(native/'runner-identity.json', r['producerIdentitySha256']))
    manifest = json.loads(pinned(native/'cohort-manifest.json', r['cohort']))
    headline = catalog.headline
    score = ident['freshScoreAuthority']
    commits = {r['commit'], ident['engine']['commit'], score['commit'], manifest['measuredCommit'], headline['git']['commit']}
    jars = {r['jar'], ident['engine']['jarSha256'], score['jarSha256'], manifest['jarSha256'], headline['experimentJar']['sha256']}
    ids = {r['sourceRun'], score['runId'], manifest['measuredRunId'], headline['runId']}
    need(len(commits) == len(jars) == len(ids) == 1 and r['uuid'] == ident['candidateRunId']
         and ident['dataset'] == manifest['dataset'] == catalog.manifest['dataset']
         and r['build'] == ident['engine']['buildReceiptSha256'] == headline['manifestSha256']
         and r['combined'] == manifest['combinedInputsSha256'] == catalog.manifest['combinedInputsSha256']
         and r['freshScoresSha256'] == manifest['publishedScoreSha256'] == catalog.manifest['publishedScoreSha256']
         and manifest['shards'] == catalog.manifest['shards']
         and manifest['supportingFiles'] == catalog.manifest['supportingFiles']
         and r['plan'] == catalog.previous['executionPlansSha256'], 'Registered authorities differ')
    need(r['scoreBindingSha256'] == score['scoreBindingSha256'] == ident['files']['fresh/score-binding.json']
         and r['fiveStageCompletionSha256'] == score['completionSha256'] == ident['files']['fresh/q2-completion.json']
         and r['rawAugmenterSha256'] == score['rawAugmenterSha256'], 'Fresh score chain differs')
    need((ident['rows'], ident['shards'], ident['submissions'], manifest['references'], manifest['pools'])
         == (ROWS, SHARDS, SUBMISSIONS, REFS, POOLS), 'Registered population differs')
    return r


def initial_report(registration, catalog):
    return dict(status='PENDING', nativeRunId=registration['uuid'], measuredCommit=registration['commit'],
                measuredJarSha256=registration['jar'], scoreRunId=registration['sourceRun'],
                rows=0, submissions=len(catalog.subs), references=len(catalog.refs), pools=catalog.pools,
                logicalPairs=catalog.logical, astIdenticalExclusions=OMISSIONS, checked=0, nonconforming=0,
                withinRun=dict(statusCounts=Counter(), fastCertifiedScoreDisagreements=0, fastPublishedScoreChanges=0,
                               certifiedPublishedScoreChanges=0, orderedProgramDisagreements=0, flat=0, temporal=0),
                comparedWithV35=dict(rows=0, literalOrderedCommitments=0, verifiedOccurrenceTranslations=0,
                                     changedFlatPrograms=0, changedTemporalPrograms=0, changedModes=0,
                                     fastScoreChanges=0, certifiedScoreChanges=0, uncomparable=0))


def check_row(row, item, catalog, report, translate):
    p, rid, fast, cert, old_fast, old_cert, old_mode, old_length, old_digest = item
    target, role, _, _ = catalog.refs[rid]
    need((row['kind'], row['left'], row['leftPredicate'], row['right'], row['rightPredicate'], row['expected'])
         == ('paid', p, catalog.subs[p][0], target, role, fast)
         and number(row['expected']) and (('expectedCertified' not in row) if fast == cert
              else number(row.get('expectedCertified')) and row['expectedCertified'] == cert), f'Native input identity mismatch for {p} / {rid}')
    report['rows'] += 1
    w = report['withinRun']
    prev = report['comparedWithV35']
    prev['rows'] += 1
    w['statusCounts'][row['status']] += 1
    f, c = row.get('fastDistance'), row.get('certifiedDistance')
    valid_scores = number(f) and number(c)
    w['fastCertifiedScoreDisagreements'] += not valid_scores or f != c
    w['fastPublishedScoreChanges'] += not number(f) or f != fast
    w['certifiedPublishedScoreChanges'] += not number(c) or c != cert
    prev['fastScoreChanges'] += not number(f) or f != old_fast
    prev['certifiedScoreChanges'] += not number(c) or c != old_cert
    mode, field = MODES.get(row.get('sequenceKind'), ('?', ''))
    length, digest = row.get('fast'+field), row.get('fastSequenceSha256')
    ordered = (mode != '?' and number(length) and number(row.get('certified'+field))
               and length == row['certified'+field] and has_digest(digest)
               and digest == row.get('certifiedSequenceSha256') and row.get('nativeSequencesEqual') is True
               and (mode != 'T' or (row.get('orderedBlockEffectsEqual') is True and has_digest(row.get('temporalWitnessSha256')))))
    w['orderedProgramDisagreements'] += not ordered
    good = (row['status'] == 'MATCHED' and row.get('reason') == 'CHECKED_NATIVE_ACTIONS_EQUAL'
            and all(row.get(k) is True for k in PROOFS) and ordered and valid_scores and f == c == fast == cert)
    if not good:
        report['nonconforming'] += 1
        prev['uncomparable'] += 1
        return
    report['checked'] += 1
    w['flat' if mode == 'F' else 'temporal'] += 1
    if mode != old_mode:
        prev['changedModes'] += 1
    elif (length, digest) == (old_length, old_digest):
        prev['literalOrderedCommitments'] += 1
    elif mode == 'F':
        prev['changedFlatPrograms'] += 1
    elif length == old_length and translate(row, item):
        prev['verifiedOccurrenceTranslations'] += 1
    else:
        prev['changedTemporalPrograms'] += 1


class Translations:
    """Authenticate original witness files in both editions before testing the single-offset hypothesis."""
    def __init__(self, native, catalog):
        self.native = native
        self.catalog = catalog
        self.previous_rows = {}
        self.files = set()
        self.translated_rows = []
        checks = catalog.prior/'reproduce/checks'
        analysis = catalog.prior/'reproduce/analysis'
        pinned(checks/'native_commitment.py', '7e1b99c660cdd98ffa5b294eb7338f81685419949246d930dfe69588766cbc6d')
        pinned(analysis/'occurrences.py', 'c31a4a416658dbb1273e1f37ce66fb228f7700872bb148fb13a8a56bb77fc9e6')
        sys.path[:0] = [str(checks), str(analysis)]
        import occurrences
        self.helper = occurrences

    def old_row(self, number, ordinal):
        if number not in self.previous_rows:
            self.previous_rows.clear()
            name = f'v35-shard-{number:04d}.jsonl.gz'
            self.files.add(name)
            original = gzip.decompress((self.native/'translations'/name).read_bytes())
            need(sha(original) == self.catalog.bindings[number]['resultSha256'], 'Unauthenticated original v3.5 rows')
            rows = {}
            for line in original.splitlines():
                row = json.loads(line)
                unique(rows, row['ordinal'], row)
            self.previous_rows[number] = rows
        return self.previous_rows[number][ordinal]

    def compare(self, number, now, item):
        previous = self.old_row(number, now['ordinal'])
        previous_fast, previous_cert, length, previous_digest = item[4], item[5], item[7], item[8]
        need(all(previous[k] == now[k] for k in ('kind', 'left', 'leftPredicate', 'right', 'rightPredicate', 'ordinal', 'sequenceKind'))
             and previous['fastDistance'] == previous_fast == previous['certifiedDistance'] == previous_cert
             and previous['fastSequenceSha256'] == previous_digest == previous['certifiedSequenceSha256']
             and previous['fastBlockCount'] == length == previous['certifiedBlockCount'], 'Unbound historical witness')
        projected = []
        for label, row, score, count in (('v35', previous, previous_fast, length), ('v36', now, item[2], now['fastBlockCount'])):
            name = f'{label}-shard-{number:04d}-{now["ordinal"]}.json.gz'
            self.files.add(name)
            raw = gzip.decompress(pinned(self.native/'translations'/name, row['temporalWitnessSha256']))
            view = self.helper.project(raw, score, count)
            need(self.helper.digest(view['program']) == row['fastSequenceSha256'] == row['certifiedSequenceSha256'],
                 'Original arrays do not reproduce both literal commitments')
            projected.append(view)
        new_digest = now['fastSequenceSha256']
        delta = occurrence_translation(self.helper, *projected, previous_digest, new_digest)
        if delta is None:
            return False
        self.translated_rows.append(dict(shard=f'shard-{number:04d}', ordinal=now['ordinal'],
                                         submission=now['left'], studentPredicate=now['leftPredicate'],
                                         referenceId=item[1], reference=now['right'], referencePredicate=now['rightPredicate'],
                                         score=now['fastDistance'], blockCount=now['fastBlockCount'], offsetFromV35=delta,
                                         v35ProgramSha256=previous_digest, v36ProgramSha256=new_digest,
                                         v35CaptureSha256=previous['temporalWitnessSha256'],
                                         v36CaptureSha256=now['temporalWitnessSha256']))
        return True


def occurrence_translation(helper, old, new, old_digest, new_digest):
    need(helper.digest(old['program']) == old_digest and helper.digest(new['program']) == new_digest,
         'Ordered programs are not bound to their recorded digests')
    try:
        delta = helper.offset_between(old, new)
    except ValueError:
        return None
    reconstruct = helper.archived_label_reconstruction
    if (delta != 0 and helper.digest(reconstruct(new['program'], -delta)) == old_digest
            and helper.digest(reconstruct(old['program'], delta)) == new_digest):
        return delta
    return None


def checked_shard(number_id, raw, receipt_raw, keys, catalog, reg, report, translate, combined, issues=None, captures=None):
    spec = catalog.manifest['shards'][number_id]
    name = f'shard-{number_id:04d}'
    receipt = json.loads(receipt_raw)
    data = raw.splitlines()
    need(len(data) == len(keys) == spec['rows'] == receipt['rows'] and receipt['shard'] == name == spec['id']
         and receipt['candidateRunId'] == reg['uuid'] and receipt['engineCommit'] == reg['commit']
         and receipt['jarSha256'] == reg['jar'] and receipt['engineBuildReceiptSha256'] == reg['build']
         and receipt['originalScoreRunId'] == reg['sourceRun'] and receipt['identitySha256'] == reg['producerIdentitySha256']
         and receipt['inputSha256'] == spec['sha256'] and receipt['outputSha256'] == sha(raw)
         and receipt['executionPlanSha256'] == catalog.plans[name] and receipt['measurement']['shard'] == name
         and receipt['measurement']['rows'] == len(keys) and receipt['measurement']['newRows'] + receipt['resumedRows'] == len(keys),
         f'Native receipt or row extent differs for {name}')
    jobs = [job_line(catalog, key) for key in keys]
    original = b'\n'.join(jobs) + b'\n'
    need(sha(original) == spec['sha256'] and all(catalog.group(item[0]) == tuple(spec['pool']) for item in keys),
         'Cannot reconstruct registered shard input '+name)
    combined.update(original)
    plan = hashlib.sha256()
    # Execution groups four adjacent submissions by reference. The supervisor then
    # publishes the observations sorted by their registered original ordinal.
    groups = [list(rows) for _, rows in groupby(range(len(keys)), key=lambda i: keys[i][0])]
    for start in range(0, len(groups), 4):
        by_reference = defaultdict(list)
        for group in groups[start:start+4]:
            for i in group:
                by_reference[catalog.refs[keys[i][1]][:3]].append(i)
        for ordinals in by_reference.values():
            for i in ordinals:
                plan.update(jobs[i] + b'\t' + str(i).encode() + b'\n')
    counts = Counter()
    for original_ordinal, line in enumerate(data):
        row = json.loads(line)
        i = row['ordinal']
        need(number(i) and i == original_ordinal, f'Unordered or missing ordinal in {name}')
        counts[row['status']] += 1
        if issues is not None:
            affected = report['nonconforming'] + sum(report['comparedWithV35'][k] for k in
                          ('changedFlatPrograms', 'changedTemporalPrograms', 'changedModes', 'fastScoreChanges', 'certifiedScoreChanges'))
        check_row(row, keys[i], catalog, report, translate)
        if captures is not None and row.get('sequenceKind') == 'TEMPORAL_BLOCK_EFFECTS':
            captures.check(name, row)
        if issues is not None:
            after = report['nonconforming'] + sum(report['comparedWithV35'][k] for k in
                      ('changedFlatPrograms', 'changedTemporalPrograms', 'changedModes', 'fastScoreChanges', 'certifiedScoreChanges'))
            if after != affected:
                issues.write(json.dumps(dict(shard=name, referenceId=keys[i][1], previous=keys[i][4:], observation=row), sort_keys=True)+'\n')
    need(counts == receipt['statusCounts'] and plan.hexdigest() == receipt['executionPlanSha256'],
         f'Native results do not cover the registered execution order or status counts for {name}')
    return dict(shard=name, rows=len(keys), inputSha256=sha(original), planSha256=plan.hexdigest(),
                resultSha256=sha(raw), receiptSha256=sha(receipt_raw))


class TemporalCaptures:
    def __init__(self, manifest, asset):
        import native_commitment
        self.checker = native_commitment
        self.manifest = manifest
        self.seen = set()
        self.size = 0
        blob = hashlib.sha256()
        with asset.open('rb') as stream:
            for block in iter(lambda: stream.read(1024*1024), b''):
                blob.update(block)
        need(blob.hexdigest() == manifest['sha256'] and asset.stat().st_size == manifest['bytes'],
             'Temporal witness release asset hash or size differs')
        self.archive = ZipFile(asset)
        self.members = set(self.archive.namelist())
        need(len(self.members) == len(self.archive.infolist()) == manifest['captures'], 'Invalid temporal witness ZIP inventory')
        self.stream = hashlib.sha256()

    def check(self, name, row):
        path = f"{name}/{row['ordinal']}.json.gz"
        need(path in self.members and path not in self.seen, 'Missing or duplicated temporal capture '+path)
        self.seen.add(path)
        compressed = self.archive.read(path)
        need(sha(compressed) == row['temporalWitnessSha256'], 'Changed original temporal witness '+path)
        self.size += len(compressed)
        evidence = json.loads(gzip.decompress(compressed), parse_float=self.checker.SerializedNumber)
        need(evidence['status'] == row['status'] and evidence['reason'] == row['reason']
             and evidence['allNativeEntriesRetained'] is True
             and all(evidence[k] is True for k in ('orderedBlockEffectsEqual', 'sourceCertificatesChecked',
                                                   'endpointCorrespondenceChecked', 'fixedChoiceReplaysChecked'))
             and all(number(evidence['diagnostic'][arm]['distance']) and evidence['diagnostic'][arm]['distance'] == row[arm+'Distance']
                     for arm in ('fast', 'certified')),
             'Temporal diagnostic contradicts raw row '+path)
        self.checker.check_programs(evidence, row)
        self.stream.update(('\t'.join((path, row['temporalWitnessSha256'], row['fastSequenceSha256'],
                                      row['certifiedSequenceSha256']))+'\n').encode())

    def finish(self, count):
        self.archive.close()
        need(self.members == self.seen and len(self.seen) == count == self.manifest['captures']
             and self.size == self.manifest['compressedCaptureBytes'], 'Temporal asset capture coverage differs')
        return dict(status='VERIFIED', captures=count, compressedCaptureBytes=self.size,
                    asset=self.manifest['asset'], assetSha256=self.manifest['sha256'],
                    assetBytes=self.manifest['bytes'], orderedCaptureAndProgramBindingsSha256=self.stream.hexdigest())


def verify(native, headline, prior, repo, registration_pin, issues=None, jar=None, temporal_asset=None, temporal_receipt=None, record_translations=False):
    catalog = Enrollment(repo, headline, prior)
    reg = validate_inputs(native, catalog, registration_pin)
    identity = loads(native/'runner-identity.json')
    build_manifest = gzip.decompress((headline/'run-manifest.json.gz').read_bytes())
    need(sha(build_manifest) == reg['build'], 'Engine build receipt differs')
    build = json.loads(build_manifest)
    need(build['git']['commit'] == reg['commit'] and build['experimentJar']['sha256'] == reg['jar']
         and build['runId'] == reg['sourceRun'], 'Wrong measured engine')
    for name, digest in identity['files'].items():
        if name.startswith('original-inputs/lib/'):
            pinned(repo/'lib'/name.split('/')[-1], digest)
    if jar is not None:
        pinned(jar, reg['jar'])
    bound = json.loads(pinned(native/'score-binding.json', reg['scoreBindingSha256']))
    stage = json.loads(pinned(native/'q2-completion.json', reg['fiveStageCompletionSha256']))
    need(bound['status'] == 'VERIFIED' and stage['status'] == 'COMPLETE' and stage['exitCode'] == 0
         and stage['commit'] == bound['commit'] == reg['commit'] and stage['jarSha256'] == bound['jarSha256'] == reg['jar']
         and stage['runId'] == bound['runId'] == reg['sourceRun'] and bound['combinedInputsSha256'] == reg['combined']
         and bound['manifestSha256'] == reg['build'] and stage['manifestSha256'] == reg['build'], 'Fresh stage/score binding differs')
    report = initial_report(reg, catalog)
    witnesses = Translations(native, catalog)
    asset_info = loads(native/'temporal-witnesses.json')
    need(asset_info['schema'] == 'acgn-native-temporal-witnesses-v1'
         and asset_info['asset'] == TEMPORAL_FILENAME
         and has_digest(asset_info['sha256']), 'Unexpected temporal asset manifest')
    captures = TemporalCaptures(asset_info, temporal_asset) if temporal_asset is not None else None
    keys = iter(catalog.keys())
    combined = hashlib.sha256()
    chunks = (SHARDS + 49)//50
    expected_files = {f'rows-{n:03d}.zip' for n in range(chunks)}
    need({p.name for p in (native/'raw').iterdir()} == expected_files, 'Missing or extra native shard archive')
    bindings = loads(native/'shard-bindings.json')
    need(len(bindings) == SHARDS, 'Incomplete producer bindings')
    for n in range(chunks):
        numbers = range(n*50, min((n+1)*50, SHARDS))
        with ZipFile(native/'raw'/f'rows-{n:03d}.zip') as archive:
            names = [f'shard-{j:04d}{ext}' for j in numbers for ext in ('.jsonl', '.receipt.json')]
            need(sorted(names) == sorted(archive.namelist()), 'Unexpected or duplicate archived shard members')
            for j in numbers:
                name = f'shard-{j:04d}'
                rows = list(islice(keys, catalog.manifest['shards'][j]['rows']))
                def translate(row, item):
                    return witnesses.compare(j, row, item)
                entry = checked_shard(j, archive.read(name+'.jsonl'), archive.read(name+'.receipt.json'),
                                      rows, catalog, reg, report, translate, combined, issues, captures)
                need(entry == bindings[j], 'Independent producer bindings differ for '+name)
    need(next(keys, None) is None and combined.hexdigest() == reg['combined'] and report['rows'] == ROWS,
         'Whole native join differs from registered selectors and scalar scores')
    evidence = native/'translations'
    need(({p.name for p in evidence.iterdir()} if evidence.is_dir() else set()) == witnesses.files,
         'Unexpected or missing translation evidence')
    translation_ledger = native/'occurrence-translations.jsonl'
    if record_translations:
        with translation_ledger.open('w', encoding='utf-8', newline='\n') as stream:
            for entry in witnesses.translated_rows:
                stream.write(json.dumps(entry, sort_keys=True, separators=(',', ':'))+'\n')
    else:
        with translation_ledger.open('rb') as stream:
            need(witnesses.translated_rows == list(map(json.loads, stream)), 'Portable occurrence-translation ledger differs')
    completed = loads(native/'producer-complete.json')
    stats = report['withinRun']
    need(completed['candidateRunId'] == reg['uuid'] and completed['identitySha256'] == reg['producerIdentitySha256']
         and completed['originalScoreRunId'] == reg['sourceRun'] and completed['completedShards'] == SHARDS
         and completed['pendingShards'] == 0 and completed['running'] == []
         and completed['attemptedRows'] == completed['targetRows'] == ROWS
         and completed['completedShardStatusCounts'] == stats['statusCounts'], 'Producer completion differs from raw census')
    need(stats['temporal'] == asset_info['captures'], 'Temporal manifest count differs from native census')
    if captures is not None:
        conclusion = captures.finish(stats['temporal'])
        if temporal_receipt is not None:
            temporal_receipt.write_text(json.dumps(conclusion, indent=2, sort_keys=True)+'\n')
        else:
            need(conclusion == loads(native/'temporal-verification.json'), 'Recorded temporal capture audit differs')
        print(json.dumps(conclusion, sort_keys=True), file=sys.stderr)
    cross = report['comparedWithV35']
    report['status'] = ('VERIFIED' if report['checked'] == ROWS and report['nonconforming'] == 0
                        and cross['literalOrderedCommitments'] + cross['verifiedOccurrenceTranslations'] == ROWS
                        and cross['fastScoreChanges'] == cross['certifiedScoreChanges'] == 0 else 'BLOCKED')
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--native', type=Path, default=ROOT)
    parser.add_argument('--repo', type=Path, default=Path.cwd(), help='ACGN checkout including classified-data and lib')
    parser.add_argument('--headline', type=Path, help='Frozen v3.6-preview headline directory')
    parser.add_argument('--v35', type=Path, help='Published historical native archive (default: checkout)')
    parser.add_argument('--jar', type=Path, help='Also hash the measured experiment JAR')
    parser.add_argument('--registration-sha256', default=REGISTRATION, help='Independent pre-run pin for a fresh reproduction')
    parser.add_argument('--temporal-witnesses', type=Path, help='Also verify both complete ordered block arrays in every original temporal capture')
    parser.add_argument('--temporal-receipt', type=Path, help='Write the supplemental temporal array verification receipt')
    parser.add_argument('--issues', type=Path, help='Write every nonconforming or changed coordinate to a JSONL file')
    parser.add_argument('--record', action='store_true', help='Write verification.json from complete evidence')
    args = parser.parse_args()
    if args.temporal_receipt and not args.temporal_witnesses:
        parser.error('--temporal-receipt requires --temporal-witnesses')
    results = args.repo/'docs/experimental-results'
    issues = args.issues.open('w') if args.issues else None
    try:
        report = verify(args.native, args.headline or results/'v3.6-preview/headline', args.v35 or results/'v3.5/native',
                        args.repo, args.registration_sha256, issues, args.jar, args.temporal_witnesses, args.temporal_receipt, args.record)
    finally:
        if issues is not None:
            issues.close()
    output = json.dumps(report, sort_keys=True, indent=2) + '\n'
    if args.record:
        (args.native/'verification.json').write_text(output)
    else:
        need(report == loads(args.native/'verification.json'), 'Released verification summary differs from independent recount')
    print(output, end='')
    return 0 if report['status'] == 'VERIFIED' else 1


if __name__ == '__main__':
    sys.exit(main())
