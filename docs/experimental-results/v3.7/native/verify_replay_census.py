"""Verify the full 26fc diagnostic union against the final native census, preserving both origins."""
import argparse
from collections import Counter
from contextlib import ExitStack
import csv
import gzip
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile

import verify_comparison as common
from checks.native_commitment import SerializedNumber, check_programs

OLD = '26fca8c6ce90f2090c7338e7acf9085431d1396c'
JAR = 'dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b'
PRIOR_UUID = '522291db-d2cf-4bc0-902b-39f8742790cc'
DIAG_UUID = '295221ff-0fd8-443d-a90b-996be559fd27'
SEED = 'stopped-official'
DIAG = 'diagnostic'
check,read,sha = common.require,common.read,common.sha

def digest(data):
    return hashlib.sha256(data).hexdigest()

def checked_failure(blob, row, left_hash=None, right_hash=None):
    check(sha(blob)==row['incidentSha256'],'Changed original negative evidence')
    with gzip.open(blob,'rt') as stream:
        evidence=json.load(stream,parse_float=SerializedNumber)
    ignored={'shard','incidentPath','incidentSha256'}
    check(evidence['identity']=={k:v for k,v in row.items() if k not in ignored} and
          (left_hash is None or evidence['leftSha256']==left_hash) and
          (right_hash is None or evidence['rightSha256']==right_hash),'Unbound negative evidence')
    program=evidence['nativeComparatorEvidence']
    if row['status']!='WORKER_ERROR':
        check(program and (program['status'],program['reason'])==(row['status'],row['reason']),'Wrong negative status')
        check_programs(program,row)
    if row['status']=='MISMATCH':
        check(program['firstDifference']==row['firstDifference'] and program['endpointCorrespondenceChecked'] is True and
              program['fixedChoiceReplaysChecked'] is True,'Unverified native program difference')
    return evidence

def origins(archive):
    registration=read(archive/'diagnostic-enrollment.json')
    check(sha(archive/'diagnostic-enrollment.json')=='0fb76c314855586b46e5d877338105647ac5978a45022d7927d529630d81341d' and
          sha(archive/'diagnostic-identity.json')=='f3109093ec75ab1b55ceefc6c5e000c89cc0b4654734f115aae1af12996de150' and
          registration['sourceIdentity']=='43705e6cc611fe9d8e64e01214297c4c43a529e368970d1437921980b5d8d714',
          'Wrong registered native diagnostic and its source')
    control=read(archive/'diagnostic-control-hashes.json')
    mappings={'audit.py':'diagnostic-audit.py','run.py':'diagnostic-run.py','diagnostic_supervisor.py':'diagnostic-supervisor.py',
              'start.sh':'diagnostic-start.sh','host.json':'diagnostic-host.json','enrollment.json':'diagnostic-enrollment.json',
              'work/runner-identity.json':'diagnostic-identity.json'}
    check(control=={name:sha(archive/stored) for name,stored in mappings.items()},'Archived diagnostic driver/source hash changed')
    original=read(archive/'original-identity.json');diag=read(archive/'diagnostic-identity.json')
    original_reg=read(archive/'original-registration.json')
    report=read(archive/'diagnostic-summary.json');final=read(archive/'diagnostic-final.json')
    old_cohort=read(archive/'cohort.json')
    check(registration['frozenCommit']==original['engine']['commit']==diag['engine']['commit']==OLD and
          registration['frozenJar']==original['engine']['jarSha256']==diag['engine']['jarSha256']==JAR and
          registration['seedOfficialRunId']==original['candidateRunId']==PRIOR_UUID and
          registration['diagnosticRunId']==diag['candidateRunId']==DIAG_UUID and diag['diagnosticOnly'] is True and
          original['files']==diag['files'] and original['engine']==diag['engine'] and
          registration['sourceIdentity']==sha(archive/'original-identity.json')==original_reg['producerIdentitySha256'] and
          registration['sourceRegistration']==sha(archive/'original-registration.json') and
          registration['originalStopSha256']==sha(archive/'stopped-stage.json') and read(archive/'stopped-stage.json')['state']=='stopped' and
          registration['cohortSha256']==sha(archive/'cohort.json')==original['inputManifestSha256'] and
          registration['plansSha256']==sha(archive/'plans.json')==original['files']['plans/manifest.json'],
          'Invalid origin registration or changed original byte authority')
    check(report['status']==final['status']=='VERIFIED_DIAGNOSTIC_CENSUS' and report['officialStatus']=='STOPPED' and
          report['officialRunId']==PRIOR_UUID and report['diagnosticRunId']==DIAG_UUID and
          report['enrollmentSha256']==sha(archive/'diagnostic-enrollment.json')==diag['diagnosticEnrollmentSha256'] and
          report['registrationSha256']==sha(archive/'diagnostic-identity.json') and
          report['shardBindingsSha256']==sha(archive/'shard-bindings.json') and
          report['failuresSha256']==sha(archive/'all-failures.jsonl.gz') and
          report['producerReceiptSha256']==sha(archive/'diagnostic-producer.json') and final['summarySha256']==sha(archive/'diagnostic-summary.json') and
          old_cohort['measuredCommit']==OLD and old_cohort['measuredRunId']==original['originalProducer']['runId'] and
          (report['officialCompletedShards'],report['officialCompletedRows'],report['newlyReplayedShards'],report['newlyReplayedRows'],report['unionRows'])==
          (333,504359,726,1389809,1894168) and report['officialStatusCounts']=={'MATCHED':504359},'Unbound standalone diagnostic union')
    incident=read(archive/'original-first-incident.json')
    path=archive/'original-incidents'/Path(incident['incidentPath']).name
    checked_failure(path,incident)
    check(sha(path)=='dd56bfe90e38b61c681a941b942974f01cde08a835ab5021a6d4d3b53941b609' and
          (incident['shard'],incident['ordinal'],incident['status'],incident['reason'])==
          ('shard-0305',93,'MISMATCH','CHECKED_NATIVE_ACTIONS_DIFFER'),
          'Original stopped observation changed')
    return registration,report,old_cohort

def restore_shard(original, substitutions, count, expected_hash, name):
    rows=original.splitlines(keepends=True);seen=set()
    for line in substitutions:
        ordinal=json.loads(line)['ordinal']
        check(type(ordinal) is int and 0<=ordinal<len(rows) and ordinal not in seen and line.endswith(b'\n') and line!=rows[ordinal],
              'Invalid sparse replacement '+name)
        rows[ordinal]=line;seen.add(ordinal)
    check(len(rows)==count and digest(b''.join(rows))==expected_hash,'Could not reconstruct previous raw shard '+name)
    return rows,len(seen)

def restored_rows(archive):
    registration,report,cohort=origins(archive)
    bindings=read(archive/'shard-bindings.json');plans=read(archive/'plans.json')
    baseline=common.BASE
    check(sha(baseline/'shard-bindings.json')=='a434879c2bacea56ff377e372dd76b14a030873e0f138f496e143a2063e207f2','Wrong published base')
    history=read(baseline/'shard-bindings.json')
    delta=read(archive/'raw-delta-receipt.json')
    check(delta['rows']==delta['storedRows']+delta['unchangedRawRows']==1894168 and
          delta['v36BindingsSha256']==sha(baseline/'shard-bindings.json') and
          delta['diagnosticAuthoritySha256']==sha(archive/'diagnostic-summary.json'),'Wrong sparse raw inventory')
    for f in ('source-catalog.tsv','reference-catalog.tsv'):check(sha(archive/f)==cohort['supportingFiles'][f],'Changed prior endpoint catalog')
    with (archive/'source-catalog.tsv').open() as f:subjects={r['source']:(r['studentPredicate'],r['sourceSha256']) for r in csv.DictReader(f,delimiter='\t')}
    with (archive/'reference-catalog.tsv').open() as f:refs={(r['source'],r['predicate']):r['sourceSha256'] for r in csv.DictReader(f,delimiter='\t')}
    identities={SEED:registration['sourceIdentity'],DIAG:report['registrationSha256']}
    previous=set(registration['alreadyCompleted']); remaining=set(registration['remainingShards'])
    check(len(previous)==333 and len(remaining)==726 and not previous&remaining and previous|remaining==set(bindings) and
          len(cohort['shards'])==len(history)==len(plans)==1059,'Overlapping or missing native shards')
    counts={SEED:Counter(),DIAG:Counter()}; patches=0
    for first in range(0,len(history),50):
        section=f'rows-{first//50:03d}.zip'
        check(sha(archive/'raw-deltas'/section)==delta['archives'][section],'Changed compressed native patches '+section)
        with ZipFile(baseline/'raw'/section) as base,ZipFile(archive/'raw-deltas'/section) as changes:
            names=set()
            for idx,h in enumerate(history[first:first+50],first):
                name=f'shard-{idx:04d}';b=bindings[name];origin=SEED if name in previous else DIAG
                source=cohort['shards'][idx];receipt_file=name+'.receipt.json';patch_file=name+'.patch'
                receipt_data=changes.read(receipt_file);r=json.loads(receipt_data);names.update((receipt_file,patch_file))
                check(source['id']==h['shard']==r['shard']==name and r['candidateRunId']==(PRIOR_UUID if origin==SEED else DIAG_UUID) and
                      r['identitySha256']==identities[origin] and r['engineCommit']==OLD and r['jarSha256']==JAR and r['inputSha256']==source['sha256'] and
                      r['executionPlanSha256']==plans[name] and r['engineBuildReceiptSha256']==read_cached_manifest(archive) and
                      r['originalScoreRunId']==cohort['measuredRunId'] and
                      b['origin']==origin and b['receiptSha256']==digest(receipt_data) and b['outputSha256']==r['outputSha256'] and
                      b['rows']==source['rows']==r['rows']==h['rows'] and b['statusCounts']==r['statusCounts'],'Unbound native shard '+name)
                if origin==SEED:
                    official=registration['alreadyCompleted'][name]
                    check(official['outputSha256']==b['outputSha256'] and official['receiptSha256']==b['receiptSha256'],'Changed official seed '+name)
                orig=base.read(name+'.jsonl')
                check(digest(orig)==h['resultSha256'],'Changed published base shard '+name)
                with changes.open(patch_file) as substitutions:
                    rows,number=restore_shard(orig,substitutions,b['rows'],b['outputSha256'],name)
                patches+=number; local=Counter();input_hash=hashlib.sha256()
                for ordinal,data in enumerate(rows):
                    row=json.loads(data);check(row['ordinal']==ordinal,'Changed original position')
                    pred,left_hash=subjects[row['left']];right_hash=refs[row['right'],row['rightPredicate']]
                    check((row['kind'],row['leftPredicate'])==('paid',pred),'Changed source role')
                    fields=[row['kind'],row['left'],pred,left_hash,row['right'],row['rightPredicate'],right_hash,str(row['expected'])]
                    if 'expectedCertified' in row:fields.append(str(row['expectedCertified']))
                    input_hash.update(('\t'.join(fields)+'\n').encode())
                    local[row['status']]+=1;yield origin,name,ordinal,row
                check(dict(local)==b['statusCounts'] and input_hash.hexdigest()==r['inputSha256'],'Different original outcomes/enrollment '+name)
                counts[origin].update(local)
            check(len(names)==len(changes.namelist()) and names==set(changes.namelist()),'Extraneous replacement members')
    check(dict(counts[SEED])==report['officialStatusCounts'] and dict(counts[DIAG])==report['diagnosticStatusCounts'] and
          patches==read(archive/'raw-delta-receipt.json')['storedRows'],'Unaccounted outcomes or raw substitutions')

from functools import lru_cache
@lru_cache(maxsize=4)
def read_cached_manifest(archive):
    return read(archive/'original-identity.json')['engine']['buildReceiptSha256']

def run(archive, independent, cohort, before_score, after_score, output, roots=None, register=False):
    _,original,_=origins(archive)
    stopped=read(archive/'original-first-incident.json'); stop_recovery=None
    newer=read(independent/'summary.json')
    check(newer['status']=='VERIFIED' and newer['rows']==1894168 and newer['measuredCommit']!=OLD and newer['measuredJarSha256']!=JAR and
          newer['candidateRunId'] not in (DIAG_UUID,PRIOR_UUID),'Expected independent final successor')
    with (cohort/'reference-catalog.tsv').open() as f:refs={int(r['referenceId']):(r['source'],r['predicate']) for r in csv.DictReader(f,delimiter='\t')}
    with (cohort/'source-catalog.tsv').open() as f:subjects={r['source']:r['studentPredicate'] for r in csv.DictReader(f,delimiter='\t')}
    spec=read(cohort/'manifest.json')
    for name in ('reference-catalog.tsv','source-catalog.tsv'):
        check(sha(cohort/name)==spec['supportingFiles'][name],'Foreign target catalog')
    scores=common.scalar_pairs(before_score,after_score); final=common.compact_pairs(independent,newer,scores)
    totals={SEED:Counter(),DIAG:Counter()}; previous_failures=iter(common.records(archive/'all-failures.jsonl.gz'))
    corrections=Counter(); changed=output/'exceptions.jsonl.gz'; manifest=output/'summary.json'
    helper=common.replay.occurrences_helper(common.HISTORY);review=0;exception_count=0;unverified=0
    if register:output.mkdir(exist_ok=False)
    with ExitStack() as stack:
        writer=stack.enter_context(gzip.open(changed,'wt')) if register else None
        recorded=None if register else iter(common.records(changed))
        readers={k:common.witness_reader(stack,v) for k,v in roots.items()} if roots else {}
        for (origin,shard,n,old),(left,rid,old_score,new) in zip(restored_rows(archive),final,strict=True):
            path,pred=refs[rid];score=new['fastDistance']
            check((old['kind'],old['left'],old['leftPredicate'],old['right'],old['rightPredicate'],old['expected'])==
                  ('paid',left,subjects[left],path,pred,old_score) and old_score==score,'Changed endpoint or scalar score')
            identity=dict(origin=origin,shard=shard,ordinal=n,left=left,leftPredicate=subjects[left],right=path,rightPredicate=pred)
            if old['status']!='MATCHED':
                historical=next(previous_failures,None)
                check(origin==DIAG and old['checked'] is False and historical is not None and historical['shard']==shard and
                      all(historical[k]==v for k,v in old.items()) and old['status'] in ('MISMATCH','UNCHECKABLE','INVALID_REPLAY','ERROR','WORKER_ERROR'),
                      'Unregistered historical failure')
                old_blob=archive/'diagnostic-incidents'/Path(old['incidentPath']).name
                checked_failure(old_blob,old,historical['sourceSha256'],historical['targetSha256'])
                state='repaired'+old['status']; prior={k:v for k,v in old.items() if k not in ('kind','ordinal','left','leftPredicate','right','rightPredicate')}
                matches=[a for a in ('fast','certified') if old.get(a+'SequenceSha256')==new['fastSequenceSha256'] and old.get('sequenceKind')==new['sequenceKind']]
                outcome=dict(**identity,category=state,previous=prior,final=new,previousProgramsRetained=matches)
                corrections[','.join(matches) or 'neither']+=1
                if (shard,n)==(stopped['shard'],stopped['ordinal']):
                    keys=('kind','left','leftPredicate','right','rightPredicate','expected','fastDistance','certifiedDistance',
                          'status','reason','firstDifference','fastSequenceSha256','certifiedSequenceSha256')
                    check(all(old[k]==stopped[k] for k in keys),'Diagnostic rerun failed to reproduce the stopped observation')
                    stop_recovery=dict(shard=shard,ordinal=n,final=new,previousProgramsRetained=matches)
            else:
                prior=common.old_arm(old,old_score);state=common.classify(prior,new)
                if state=='literal':totals[origin][state]+=1;continue
                record=None if register else next(recorded,None);offset=None
                if state is None:
                    member=f'{shard}/{n}.json.gz'
                    if readers:
                        before=common.project(helper,readers[origin],member,prior)
                        data=readers['final'](member);new['temporalWitnessSha256']=digest(data)
                        after=common.project(helper,lambda _:data,member,new)
                        state,offset=common.translation(helper,before,after,prior,new)
                    else:
                        check(record and record['category'] in (common.OFFSET,common.OTHER) and common.digest(record['final']['temporalWitnessSha256']),
                              'Unregistered temporal translation')
                        state,offset=record['category'],record['offset'];new['temporalWitnessSha256']=record['final']['temporalWitnessSha256'];unverified+=1
                    check((type(offset) is int and offset!=0) if state==common.OFFSET else offset is None,'Invalid occurrence offset')
                if state!=common.OFFSET:review+=1
                outcome=dict(**identity,category=state,previous=prior,final=new,offset=offset)
            if writer:print(json.dumps(outcome,sort_keys=True,separators=(',',':')),file=writer)
            else:
                if old['status']!='MATCHED':record=next(recorded,None)
                check(record==outcome,'Missing or changed diagnostic/successor exception')
            totals[origin][state]+=1;exception_count+=1
        check(next(previous_failures,None) is None and (register or next(recorded,None) is None),'Extra or omitted exceptions')
    check(stop_recovery is not None,'Original stop not accounted for in the diagnostic/final comparison')
    result=dict(originalStopRecovery=stop_recovery,status='REVIEW_REQUIRED' if review else 'VERIFIED',rows=1894168,officialRows=504359,diagnosticRows=1389809,
                historicalStatusCounts={SEED:original['officialStatusCounts'],DIAG:original['diagnosticStatusCounts']},categories=totals,
                previousFailureRecovery=corrections,exceptions=exception_count,changedPreviouslyMatchedPrograms=review,
                originalRegistrationSha256=sha(archive/'original-registration.json'),diagnosticSummarySha256=sha(archive/'diagnostic-summary.json'),
                currentSummarySha256=sha(independent/'summary.json'),currentRunId=newer['candidateRunId'],currentCommit=newer['measuredCommit'],currentJar=newer['measuredJarSha256'],
                rawDeltaReceiptSha256=sha(archive/'raw-delta-receipt.json'),exceptionsSha256=sha(changed))
    check(sum(totals[SEED].values())==504359 and sum(totals[DIAG].values())==1389809,'Incomplete two-origin comparison')
    if register:manifest.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    else:check(read(manifest)==result,'Different recomputed previous native comparison')
    check(not review,'Changed earlier matching programs require review; see '+str(manifest))
    return dict(rows=result['rows'],status=result['status'],categories=totals,temporalClaimsWithoutWitnesses=unverified)

def verify_bundle(bundle,source_roots=None):
    archive=bundle/'replay-native-control'
    return run(archive,bundle/'native/independent',bundle/'native/cohort',bundle/'replay-headline/ranking-scores.jsonl.gz',
               bundle/'headline/ranking-scores.jsonl.gz',bundle/'comparison-replay-native',source_roots)
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('bundle',type=Path)
    for key in ('prior-official','prior-diagnostic','final'):p.add_argument('--'+key,type=Path)
    a=p.parse_args()
    if bool(a.prior_official)!=bool(a.prior_diagnostic) or (a.prior_official and not a.final):
        p.error('Supply the final witness archive with both explicit historical overrides.')
    roots=None
    if a.final:
        if a.prior_official:
            official,diagnostic=a.prior_official,a.prior_diagnostic
        else:
            import historical_captures
            saved=historical_captures.verify(a.bundle)
            official,diagnostic=saved[SEED],saved[DIAG]
        if a.final.is_file():
            check(sha(a.final)==read(a.bundle/'native/temporal-witnesses.json')['sha256'],'Wrong final witness archive')
        roots={SEED:official,DIAG:diagnostic,'final':a.final}
    print(json.dumps(verify_bundle(a.bundle,roots),sort_keys=True))
