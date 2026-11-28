"""Check the exact temporal commitments against native source receipts and the two complete rankings."""
import argparse
import csv
import gzip
import hashlib
import json
import lzma
from collections import defaultdict
from pathlib import Path
import sys
import zipfile

NATIVE = '6429ed50-05e8-488b-a460-413a204b237e'
FIVE = 'b9346c8a-e9f1-49b6-a752-4cf87d686533'
COMMIT = '9fadcfbc974813d947cd1a4991b407d6d638116e'
JAR = '3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec'
PRIOR = '257e07ff3657328ad05a93410b0a6f921fc11cd4652a5d94ee955aa904d64b38'
PRIOR_TABLE = 'cdc7c01f352b9ee15ac29d1d43eefc92f287f12d5ff7ef7d1f35cfcbe3b087bb'
PRIOR_PROOFS = '23ce706bb52380de530181603914271d42f35fb50c9895ca2011ec05f6bf880e'
KNOWN = 'temporal digest differs on historical local-occurrence selection'
FIELDS = ('submission','sourcePredicate','sourceSha256','referenceId','reference','referencePredicate','referenceSha256')
DIFF_FIELDS = ('submission','predicate','sourceSha256','referenceId','reference','referencePredicate','referenceSha256')


def check(condition, message):
    if not condition:
        raise ValueError(message)


def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as stream:
        for chunk in iter(lambda:stream.read(1024 * 1024), b''):
            h.update(chunk)
    return h.hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def table(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f))


def prior(repo):
    release = repo/'docs/experimental-results/exhaustive-ranking-replay'
    temporal = release/'temporal-program-replay'
    sys.path.insert(0,str(temporal))
    import verify_archived_lineages as lineage
    from occurrences import canonical, offset_between, project
    old_table = release/'previously-matched-program-changes.csv'
    check(sha(old_table) == PRIOR_TABLE and sha(release/'repaired/summary.json') == PRIOR, 'Changed prior sources')
    registry = temporal/'archived-lineages.jsonl.gz'
    check(sha(registry) == PRIOR_PROOFS, 'Changed prior exact-offset registry')
    old_rows = table(old_table)
    with gzip.open(registry,'rt') as stream:
        records = {r['index']:r for r in map(json.loads,stream) if r['edition']=='repaired'}
    check(len(old_rows) == len(records) == 196, 'Incomplete prior temporal cohort')
    raw = {}
    wanted = {r['sourceCaptureSha256'] for r in records.values()}
    with lzma.open(temporal/'native-receipts.jsonl.xz','rb') as stream:
        for line in stream:
            digest = hashlib.sha256(line).hexdigest()
            if digest in wanted:
                raw[digest] = line
    check(set(raw) == wanted, 'Missing prior native receipt')
    return old_rows,records,raw,lineage,canonical,offset_between,project


def comparisons(repo, archive, diff):
    m = read(diff/'summary.json')
    new = read(archive/'summary.json')
    check(m['status'] == 'VERIFIED_SOURCE_BINDING' and m['priorSummarySha256'] == PRIOR and
          m['freshSummarySha256'] == sha(archive/'summary.json') and
          m['nativeRunId'] == new['candidateRunId'] == NATIVE and new['sourceRunId'] == FIVE and
          new['measuredCommit'] == COMMIT and new['measuredJarSha256'] == JAR and
          new['status']=='VERIFIED' and m['rows'] == m['freshWithinRunMatched'] == 1894168,
          'Unregistered fresh comparison or incomplete native verdict')
    p = diff/'differences.csv'
    check(sha(p)==m['differenceRowsSha256'], 'Different full-comparison evidence')
    rows = table(p)
    check(len(rows)==m['rawOrderedDifferent'] and m['rawOrderedEqual']+len(rows)==m['rows'],
          'Invalid difference denominator')
    known = {}
    all_keys = set()
    for r in rows:
        key = r['submission'],r['referenceId']
        check(key not in all_keys,'Duplicate comparison difference')
        all_keys.add(key)
        check(sha(repo/'classified-data'/r['submission'])==r['sourceSha256'] and
              sha(repo/'classified-data'/r['reference'])==r['referenceSha256'],'Native source drift')
        if r['classification']==KNOWN:
            check(r['priorMode']==r['freshMode']=='T' and int(r['priorLength'])==int(r['freshLength']) and
                  r['priorSha256']!=r['freshSha256'],'Incorrect temporal-difference classification')
            known[key] = r
    # Reopen the indexed fresh archive and verify each target digest and mode.
    targets=defaultdict(dict)
    for r in rows:
        targets[r['submission']][int(r['referenceId'])] = (r['freshMode'],int(r['freshLength']),r['freshSha256'])
    check(sha(archive/'source-index.tsv.gz')==new['sourceIndexSha256'],'Changed fresh source index')
    offsets=defaultdict(list)
    with gzip.open(archive/'source-index.tsv.gz','rt') as stream:
        for r in csv.DictReader(stream,delimiter='\t'):
            if r['source'] in targets:
                offsets[r['chunk']].append((int(r['uncompressedOffset']),r['source'],int(r['comparisons'])))
    chunks = {c['path']:c for c in new['chunks']}
    verified = set()
    for name,subset in offsets.items():
        chunk=archive/name
        check(name in chunks and chunk.parent==archive and sha(chunk)==chunks[name]['sha256'],'Fresh chunk drift')
        with gzip.open(chunk,'rb') as stream:
            for offset,source,length in sorted(subset):
                stream.seek(offset)
                s,group=json.loads(stream.readline())
                check(s==source and len(group)==length,'Wrong fresh source offset')
                entries={item[0]:tuple(item[1:]) for item in group}
                for i,wanted in targets[source].items():
                    check(entries.get(i)==wanted,'Changed fresh native commitment')
                    verified.add((source,str(i)))
    check(verified==all_keys, 'Missing fresh archive selections')
    return m,rows,known


def verify(repo, archive, diff, package):
    m,rows,known = comparisons(repo, archive, diff)
    old_rows,records,old_raw,lineage,canonical,offset_between,project = prior(repo)
    observations = read(package/'offsets.json')
    check(type(observations) is list,'Expected offset evidence list')
    proven = set()
    with zipfile.ZipFile(package/'fresh-cold-receipts.zip') as captures:
        names=[f'{i:03d}.json' for i,r in enumerate(old_rows) if (r['submission'],r['referenceId']) in known]
        check(len(captures.namelist())==len(names) and set(captures.namelist())==set(names),
              'Foreign or omitted cold source capture')
        for rec in observations:
            idx=rec['index']
            check(type(idx) is int and 0<=idx<len(old_rows) and rec['edition']=='fresh','Unknown source selection')
            old_row=old_rows[idx]
            key=old_row['submission'],old_row['referenceId']
            check(key in known and key not in proven,'Foreign or duplicate temporal reconstruction')
            r=known[key]
            check(tuple(old_row[k] for k in FIELDS)==tuple(r[k] for k in DIFF_FIELDS) and
                  old_row['distance']==r['score'] and old_row['repairedCount']==r['priorLength'] and
                  old_row['repairedProgramSha256']==r['priorSha256'] and records[idx]['side']==r['priorVerifiedLocalOccurrenceEndpoint'],
                  'Incorrect prior/changed source or digest binding')
            historic=old_raw[records[idx]['sourceCaptureSha256']]
            lineage.check_preimage(historic,old_row,records[idx])
            fresh=captures.read(f'{idx:03d}.json')
            a=project(historic,int(r['score']),int(r['priorLength']))
            b=project(fresh,int(r['score']),int(r['freshLength']))
            # The check traverses all effects, action order and both complete owner tables.
            translation=offset_between(a,b)
            check(translation==rec['freshColdOffsetFromPriorCold'], 'Changed source-owner correspondence')
            row=dict(old_row,freshCount=r['freshLength'],freshProgramSha256=r['freshSha256'])
            lineage.check_preimage(fresh,row,rec)
            proven.add(key)
    return dict(schema='acgn-v34-native-temporal-occurrence-comparison-v1',
                status='VERIFIED' if len(proven)==len(rows) else 'BLOCKED',
                nativeRunId=NATIVE,fiveStageRunId=FIVE,measuredCommit=COMMIT,jarSha256=JAR,
                rows=m['rows'],literalRawEqual=m['rawOrderedEqual'],literalRawDifferent=len(rows),
                exactFreshAndPriorReconstructions=len(proven),unexplainedDifferences=len(rows)-len(proven),
                knownTemporalCandidates=len(known),freshSummarySha256=m['freshSummarySha256'],priorSummarySha256=PRIOR,
                comparisonSummarySha256=sha(diff/'summary.json'),differenceRowsSha256=m['differenceRowsSha256'],
                offsetRecordsSha256=sha(package/'offsets.json'),freshColdReceiptsSha256=sha(package/'fresh-cold-receipts.zip'),
                verifierSha256=sha(Path(__file__)),publishedLineageCheckerSha256=sha(Path(lineage.__file__)))


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    for k in ('repo','archive','comparison','package'):
        p.add_argument('--'+k,required=True,type=Path)
    args=p.parse_args()
    result=verify(args.repo.resolve(),args.archive.resolve(),args.comparison.resolve(),args.package.resolve())
    expected=read(args.package/'summary.json')
    check(result==expected,'Published temporal comparison result differs from full recomputation')
    print(json.dumps(result,sort_keys=True,indent=2))
    sys.exit(0 if result['status']=='VERIFIED' else 2)
