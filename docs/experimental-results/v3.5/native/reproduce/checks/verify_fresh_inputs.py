"""Compare both arms of the measured augmenter directly to the replay selectors and leaf scores."""
import csv
import gzip
import hashlib
import itertools
import json
from pathlib import Path
import sys
from verify_inputs import check, sha, jsonfile
from registry import select, ORIGINAL_INPUT


def verify_fresh(workspace, baseline, verify_historical=None):
    _, pin, identity = select(workspace/'runner-identity.json')
    cohort = workspace/'cohort'
    manifest = jsonfile(cohort/'manifest.json')
    binding = jsonfile(workspace/'fresh/score-binding.json')
    check(sha(cohort/'manifest.json') == pin['cohort'] and sha(cohort/'fresh-ranking-scores.jsonl.gz') == pin['freshScoresSha256'], 'Ranking cohort or both-arm table changed')
    check(sha(baseline/'cohort/manifest.json') == ORIGINAL_INPUT == manifest['historicalCohortSha256'], 'Historical sources and layout changed')
    original = jsonfile(baseline/'cohort/manifest.json')
    if verify_historical is not None:
        old_receipt = verify_historical(baseline,baseline/'cohort')
        check(old_receipt['manifestSha256']==ORIGINAL_INPUT and old_receipt['rows']==manifest['rows'] and old_receipt['status']=='VERIFIED','Historical denominator failed independent reconstruction')
    else:
        check(jsonfile(baseline/'cohort/input-recount.json')['manifestSha256']==ORIGINAL_INPUT,'Historical input recount belongs to different cohort')
    check(original['supportingFiles']==manifest['supportingFiles'] and original['dataset']==manifest['dataset'], 'Reference catalogs or source corpus differ')
    for name,digest in original['supportingFiles'].items():
        check(sha(cohort/name)==digest,'Changed copied catalog '+name)
    scores = {}
    with gzip.open(cohort/'fresh-ranking-scores.jsonl.gz','rt') as stream:
        for path,ids,fast,certified in map(json.loads,stream):
            check(path not in scores and ids==sorted(set(ids)) and len(ids)==len(fast)==len(certified) and all(type(x) is int and x>=0 for x in fast+certified),'Malformed fresh score table at '+path)
            scores[path]=dict(zip(ids,zip(fast,certified)))
    ids_by_ref = {}
    with (cohort/'reference-catalog.tsv').open() as stream:
        for row in csv.DictReader(stream,delimiter='\t'):
            key=(row['questionSet'],row['invariantId'],row['source'],row['predicate'])
            check(key not in ids_by_ref,'Duplicate reference identity');ids_by_ref[key]=int(row['referenceId'])
    check(len(ids_by_ref)==4496 and len(scores)==42386,'Wrong independent reference/submission population')
    parserroot=Path(__file__).resolve().parents[1]/'lib'
    sys.path.insert(0,str(parserroot))
    from verify_historical_pair_coverage import batch_rows
    # Read the measured ranking directly; the data table and generated job files are checked against it independently.
    raw=workspace.resolve().parents[1]/'headline/run/artifacts/alloy4fun-augmented/index.json'
    check(sha(raw)==pin['rawAugmenterSha256'],'Augmenter checksum changed since registration')
    checked_paths=set()
    for obj in batch_rows(raw,'incorrectNearest'):
        path=obj['relativePath'];inv=obj['invariantId'];group=obj['questionSet']
        check(path in scores and path not in checked_paths,'Missing or duplicate submission in fresh rank results')
        checked_paths.add(path)
        for axis,component in [('legacyCanonicalRanking',0),('canonicalRanking',1)]:
            seen=set()
            for leaf in obj[axis]:
                display=leaf['referenceName'];oracle=display==inv+'_oracle'
                check(oracle or display.startswith(inv+'_correct_') and display[len(inv+'_correct_'):].isdigit(),'Unknown reference selector '+display)
                reference=ids_by_ref[group,inv,leaf['referenceSource'],inv+'c' if oracle else inv]
                check(reference not in seen and scores[path][reference][component]==leaf['distance'],'Fresh ranking score/identity differs from table')
                seen.add(reference)
            check(seen==scores[path].keys(),'Missing score in one arm')
    check(checked_paths==scores.keys(),'Missing submission in measured system')
    combined=hashlib.sha256();total=0;changed_fast=changed_cert=unequal=zero=0
    for old,shard in zip(original['shards'],manifest['shards'],strict=True):
        check(all(old[k]==shard[k] for k in ('id','path','pool','rows','submissions')),'Changed fixed natural enumeration')
        check(sha(baseline/'cohort'/old['path'])==old['sha256'],'Archived source/hash selectors changed')
        digest=hashlib.sha256();count=summed=largest=0
        with (baseline/'cohort'/old['path']).open('rb') as previous, (cohort/shard['path']).open('rb') as fresh:
            for a,b in itertools.zip_longest(previous,fresh):
                check(a is not None and b is not None and b.endswith(b'\n'),'Truncated ranking shard')
                cells=b[:-1].decode().split('\t');historical=a.rstrip(b'\n').decode().split('\t');cost=int(historical[-1])
                check(len(cells) in (8,9) and cells[:7]==historical[:7],'Selected native endpoints or hashes differ')
                reference=ids_by_ref[(*shard['pool'],cells[4],cells[5])]
                arms=scores[cells[1]].pop(reference)
                check((int(cells[7]),int(cells[-1]))==arms and (len(cells)==8)==(arms[0]==arms[1]),'Fresh native score row differs from both-arm result')
                changed_fast+=arms[0]!=cost;changed_cert+=arms[1]!=cost;unequal+=arms[0]!=arms[1];zero+=0 in arms
                digest.update(b);combined.update(b);count+=1;summed+=arms[0];largest=max(largest,arms[0])
        check((count,summed,largest,digest.hexdigest())==(shard['rows'],shard['expectedScoreSum'],shard['expectedScoreMax'],shard['sha256']),'Fresh shard identity differs')
        total+=count
    check(all(not values for values in scores.values()) and total==manifest['rows']==1894168 and combined.hexdigest()==manifest['combinedInputsSha256']==pin['combined'],'Fresh job ledger does not cover every measured comparison')
    check((changed_fast,changed_cert,unequal,zero)==tuple(binding[k] for k in ('historicalFastScoreChanges','historicalCertifiedScoreChanges','bothArmNumericDisagreements','zeroScoreRows')),'Score difference tally differs')
    return dict(status='VERIFIED',rows=total,submissions=len(checked_paths),references=len(ids_by_ref),rawAugmenterSha256=sha(raw),freshScalarDisagreements=unequal,historicalFastChanges=changed_fast,historicalCertifiedChanges=changed_cert,manifestSha256=pin['cohort'],combinedInputsSha256=pin['combined'],checkerSha256=sha(Path(__file__)),historicalManifestSha256=ORIGINAL_INPUT)
