#!/usr/bin/env python3
"""Exercise the released auditor using one measured flat row and two source-bound temporal controls."""
import argparse
from copy import deepcopy
import gzip
import hashlib
from itertools import islice
import json
from pathlib import Path
import sys
from zipfile import ZipFile

sys.dont_write_bytecode = True
import verify as v


FLAT = 159
TEMPORAL = 23, 47
OBSERVATIONS = {'cold': '0f9461bc280166b3122c5899fd489c82d60c2a39f7fba1b1cfa3a1b19ea5b5ca',
                'warm': '30d9ca91288c3d53254aab43740c61ae310a3b5a503682b5ee843bc87dce7401'}


def require_rejection(operation, text):
    try:
        operation()
    except ValueError as error:
        v.need(text in str(error), f'Unexpected rejection: {error}')
        return
    raise ValueError('The deliberate mutation was accepted: '+text)


def registered_keys(catalog):
    stream = iter(catalog.keys())
    selected = {}
    for n in range(max(FLAT, TEMPORAL[0])+1):
        rows = list(islice(stream, catalog.manifest['shards'][n]['rows']))
        if n in (FLAT, TEMPORAL[0]):
            selected[n] = rows
    return selected


def flat_controls(native, catalog, reg, keys):
    name = f'shard-{FLAT:04d}'
    with ZipFile(native/'raw'/f'rows-{FLAT//50:03d}.zip') as archive:
        data = archive.read(name+'.jsonl')
        receipt = archive.read(name+'.receipt.json')
    rows = list(map(json.loads, data.splitlines()))
    row = next(row for row in rows if row['sequenceKind'] == 'FLAT_ACTIONS')
    key = keys[row['ordinal']]
    def assess(change):
        modified = dict(row, **change)
        report = v.initial_report(reg, catalog)
        v.check_row(modified, key, catalog, report, lambda *_: False)
        return report
    tested = []
    genuine = assess({})
    v.need(genuine['checked'] == genuine['comparedWithV35']['literalOrderedCommitments'] == 1, 'Expected an unchanged measured flat row')
    tested.append('authentic-flat-match')
    for field in v.PROOFS:
        v.need(assess({field:False})['nonconforming'] == 1, 'Unchecked '+field)
        tested.append('false-'+field)
    for field, value, counter in (
        ('fastDistance',row['fastDistance']+1,'fastPublishedScoreChanges'),
        ('certifiedDistance',row['certifiedDistance']+1,'certifiedPublishedScoreChanges'),
        ('certifiedActionCount',row['certifiedActionCount']+1,'orderedProgramDisagreements'),
        ('certifiedSequenceSha256','0'*64,'orderedProgramDisagreements'),
    ):
        observed = assess({field:value})
        v.need(observed['nonconforming'] == observed['withinRun'][counter] == 1, 'Missed mutation '+field)
        tested.append('altered-'+field)
    shared = assess({'fastSequenceSha256':'0'*64, 'certifiedSequenceSha256':'0'*64})
    v.need(shared['checked'] == shared['comparedWithV35']['changedFlatPrograms'] == 1, 'Shared changed edit missed')
    tested.append('both-arms-identically-altered-flat-program')
    for field, value in [('status','UNCHECKABLE'), ('reason','BAD'), ('fastDistance',True)]:
        v.need(assess({field:value})['nonconforming'] == 1, 'Malformed '+field)
        tested.append('invalid-'+field)
    for field, value in [('leftPredicate',row['leftPredicate']+'x'),('expected',True),('right',row['left'])]:
        require_rejection(lambda: assess({field:value}), 'Native input identity mismatch')
        tested.append('misbound-'+field)
    def shard(raw, stamp):
        return v.checked_shard(FLAT, raw, stamp, keys, catalog, reg, v.initial_report(reg,catalog),
                               lambda *_:False, hashlib.sha256())
    binding = shard(data, receipt)
    v.need(binding == v.loads(native/'shard-bindings.json')[FLAT], 'Chosen raw shard is unbound')
    tested.append('authentic-full-shard')
    meta = json.loads(receipt)
    for field in ('jarSha256','inputSha256','outputSha256','identitySha256','executionPlanSha256'):
        require_rejection(lambda:shard(data, json.dumps(dict(meta, **{field:'0'*64})).encode()), 'Native receipt')
        tested.append('altered-receipt-'+field)
    lines = data.splitlines(keepends=True)
    lines[1] = lines[0]
    duplicated = b''.join(lines)
    require_rejection(lambda:shard(duplicated, json.dumps(dict(meta, outputSha256=v.sha(duplicated))).encode()),
                      'Unordered or missing ordinal')
    tested.append('duplicate-enrolled-ordinal-with-refreshed-output-hash')
    return tested, dict(shard=name, ordinal=row['ordinal'], submission=row['left'], referenceId=key[1], score=key[2],
                        orderedProgramSha256=row['fastSequenceSha256'], shardResultSha256=binding['resultSha256'])


def alter_one_use(value):
    if isinstance(value, dict):
        binding = value.get('localBinding')
        if isinstance(binding, dict) and type(binding.get('sourceOccurrence')) is int and binding['sourceOccurrence'] > 0:
            binding['sourceOccurrence'] += 1
            return True
        return any(alter_one_use(v) for v in value.values())
    if isinstance(value, list):
        return any(alter_one_use(v) for v in value)
    return False


def temporal_controls(native, catalog, key):
    helper = v.Translations(native,catalog).helper
    import native_commitment
    p, rid, score, cert = key[:4]
    target, op, _, _ = catalog.refs[rid]
    views, digests, captures = {}, {}, {}
    folder = native/'controls'
    for label, pin in OBSERVATIONS.items():
        rows = list(map(json.loads, v.pinned(folder/(label+'.jsonl'), pin).splitlines()))
        selected = [rec for rec in rows if rec['ordinal'] == TEMPORAL[1]]
        v.need(len(selected) == 1, 'Missing measured diagnostic row')
        row = selected[0]
        v.need((row['left'],row['leftPredicate'],row['right'],row['rightPredicate'],row['expected'],row['fastDistance'],row['certifiedDistance'])
               == (p,catalog.subs[p][0],target,op,score,score,cert)
               and row['fastBlockCount'] == row['certifiedBlockCount'] == 4
               and row['fastSequenceSha256'] == row['certifiedSequenceSha256'], 'Temporal control was measured on another input')
        zipped = v.pinned(folder/(label+'.json.gz'),row['temporalWitnessSha256'])
        raw = gzip.decompress(zipped)
        native_commitment.check_programs(json.loads(raw, parse_float=native_commitment.SerializedNumber),row)
        views[label] = helper.project(raw,score,4)
        digests[label], captures[label] = row['fastSequenceSha256'], row['temporalWitnessSha256']
    cold, warm = views['cold'], views['warm']
    cd, wd = digests['cold'], digests['warm']
    forward = v.occurrence_translation(helper,cold,warm,cd,wd)
    reverse = v.occurrence_translation(helper,warm,cold,wd,cd)
    v.need((forward,reverse) == (350,-350), 'Expected reciprocal source-occurrence translations')
    # This enrolled row also retained its current original capture in the cross-release evidence.
    with ZipFile(native/'raw/rows-000.zip') as release_archive:
        chunk = release_archive.read('shard-0023.jsonl')
    v.need(v.sha(chunk) == v.loads(native/'shard-bindings.json')[TEMPORAL[0]]['resultSha256'],
           'Calibration row is not bound to the official shard')
    official = json.loads(chunk.splitlines()[TEMPORAL[1]])
    v.need(official['ordinal'] == TEMPORAL[1] and (official['left'],official['right']) == (p,target)
           and official['fastDistance'] == official['certifiedDistance'] == score, 'Wrong official temporal calibration')
    official_gzip = v.pinned(native/'translations/v36-shard-0023-47.json.gz',official['temporalWitnessSha256'])
    official_raw = gzip.decompress(official_gzip)
    native_commitment.check_programs(json.loads(official_raw,parse_float=native_commitment.SerializedNumber),official)
    observed = helper.project(official_raw,score,4)
    official_digest = official['fastSequenceSha256']
    to_cold = v.occurrence_translation(helper,observed,cold,official_digest,cd)
    to_official = v.occurrence_translation(helper,cold,observed,cd,official_digest)
    v.need((to_cold,to_official) == (-487045,487045), 'Official production/cold control translation differs')
    digests['official'] = official_digest
    captures['official'] = official['temporalWitnessSha256']
    changed = deepcopy(warm)
    changed['program'][0][0] = 'changed-component'
    v.need(v.occurrence_translation(helper,cold,changed,cd,helper.digest(changed['program'])) is None,
           'Changed ordered edit accepted as a coordinate translation')
    alias = deepcopy(warm)
    v.need(alter_one_use(alias['program']) and v.occurrence_translation(helper,cold,alias,cd,helper.digest(alias['program'])) is None,
           'One altered local occurrence accepted as a uniform translation')
    require_rejection(lambda:v.occurrence_translation(helper,cold,warm,'0'*64,wd), 'not bound')
    tests = ['two-authentic-temporal-programs','forward-and-reverse-allocator-translation',
             'altered-temporal-edit-with-refreshed-digest','nonuniform-local-occurrence-with-refreshed-digest',
             'unbound-temporal-commitment']
    return tests, dict(shard='shard-0023',ordinal=TEMPORAL[1],submission=p,referenceId=rid,score=score,
                       measuredCaptureSha256=captures,orderedProgramSha256=digests,coldToWarm=forward,warmToCold=reverse,
                       officialToCold=to_cold,coldToOfficial=to_official,warmupShard='shard-0025',warmupOrdinal=308)


def main():
    cmd = argparse.ArgumentParser(description=__doc__)
    cmd.add_argument('--repo',type=Path,default=Path.cwd())
    cmd.add_argument('--native',type=Path,default=Path(__file__).resolve().parent)
    cmd.add_argument('--record',action='store_true',help='Write controls/verification.json')
    args = cmd.parse_args()
    docs = args.repo/'docs/experimental-results'
    cat = v.Enrollment(args.repo,docs/'v3.6-preview/headline',docs/'v3.5/native')
    registration = v.validate_inputs(args.native,cat,v.REGISTRATION)
    keys = registered_keys(cat)
    flat_tests, flat = flat_controls(args.native,cat,registration,keys[FLAT])
    temporal_tests, temporal = temporal_controls(args.native,cat,keys[TEMPORAL[0]][TEMPORAL[1]])
    tests = flat_tests + temporal_tests
    report = dict(status='VERIFIED', measuredJarSha256=registration['jar'], nativeRunId=registration['uuid'],
                  count=len(tests), tests=tests, flat=flat, temporal=temporal)
    receipt = args.native/'controls/verification.json'
    if args.record:
        receipt.write_text(json.dumps(report,sort_keys=True,indent=2)+'\n')
    else:
        v.need(v.loads(receipt)==report, 'Published control result differs')
    print(json.dumps(report,sort_keys=True,indent=2))


if __name__=='__main__':
    main()
