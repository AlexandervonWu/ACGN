"""Check or replay the 5,634-case diagnostic against the frozen selector, source and scalar authorities."""
import argparse
import concurrent.futures
import csv
import gzip
import hashlib
import json
import itertools
from collections import Counter, defaultdict
from pathlib import Path
from zipfile import ZipFile

import replay_shard
import verify_comparison as check

SHA = 'dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b'
COMMIT = '26fca8c6ce90f2090c7338e7acf9085431d1396c'
FAILURES = {81,173,587,679,1139,1553}


def validate_row(row, cells):
    score=int(cells[7])
    check.require(row['ordinal']==int(cells[8]) and
                  (row['kind'],row['left'],row['leftPredicate'],row['right'],row['rightPredicate'])
                  ==(cells[0],cells[1],cells[2],cells[4],cells[5]),'Diagnostic endpoint substituted')
    return check.old_arm(row,score)


def verify(bundle):
    archive=bundle/'verification/replay-diagnostic'
    registration=check.read(archive/'registration.json')
    summary=check.read(archive/'summary.json')
    check.require(summary['status']=='VERIFIED_DIAGNOSTIC' and summary['officialRows']==0 and
                  summary['commit']==COMMIT and summary['jarSha256']==SHA and summary['rows']==summary['checked']==5634 and
                  summary['statusCounts']=={'MATCHED':5634} and summary['failures']==[] and
                  summary['registrationSha256']==check.sha(archive/'registration.json') and
                  registration['status']=='PLANNED_DIAGNOSTIC_ONLY' and registration['officialResultImport'] is False and
                  registration['coveredShards']==1059 and registration['projectedRunnerIdentitySha256']==check.sha(bundle/'projected-control/runner-identity.json'),
                  'Wrong standalone diagnostic receipt')
    check.require(check.sha(archive/'measured-preflight.py')==registration['sourceControlSha256'] and
                  check.sha(archive/'held-out.tsv')==registration['heldOutSelectorSha256'] and
                  check.sha(bundle/'projected-headline/ranking-scores.jsonl.gz')==registration['orderedQ2Sha256'] and
                  all(check.sha(archive/n)==v for n,v in registration['planDigests'].items()),'Changed diagnostic selectors or original ledger')
    source={r['source']:r for r in replay_shard.table(bundle/'native/cohort/source-catalog.tsv')}
    refs={(r['source'],r['predicate']):r for r in replay_shard.table(bundle/'native/cohort/reference-catalog.tsv')}
    cohorts={}; endpoints=defaultdict(dict); totals=Counter();modes=Counter();cases={}
    for lane,pos,shard,ordinal,tags in check.records(archive/'original-ordinals.jsonl.gz'):
        key=(shard,ordinal)
        check.require(key not in cohorts,'Duplicate diagnostic key')
        cohorts[key]=(lane,pos,tags);totals.update(tags)
    check.require(len(cohorts)==5634 and len({s for s,i in cohorts})==1059 and totals==registration['selectCounts'] and
                  set(i for s,i in cohorts if s=='shard-1017')==set(range(1702)),'Incomplete selector cohort')
    plans=[]; keys={}
    for index in range(6):
        with (archive/f'input-{index}.tsv').open() as stream:plans.append(list(csv.reader(stream,delimiter='\t')))
    for key,(lane,pos,tags) in cohorts.items():
        row=plans[lane][pos];left,right=source[row[1]],refs[row[4],row[5]]
        check.require((lane,pos) not in keys and len(row)==9 and row[0]=='paid' and int(row[8])==pos and
                      left['studentPredicate']==row[2] and left['sourceSha256']==row[3] and right['sourceSha256']==row[6],
                      'Changed source or predicate ownership')
        keys[lane,pos]=key;endpoints[row[1]][int(right['referenceId'])]=int(row[7])
    check.require(len(keys)==sum(map(len,plans)),'Unregistered diagnostic plan member')
    # Read the selected original raw rows at each position, binding the ordinal to the published pre-existing layout.
    seen=set()
    for shard,n,row in check.raw_pairs(check.read(check.BASE/'shard-bindings.json')):
        if (shard,n) not in cohorts:continue
        lane,pos,_=cohorts[shard,n];fields=plans[lane][pos];seen.add((shard,n))
        check.require(tuple(row[k] for k in ('kind','left','leftPredicate','right','rightPredicate'))==
                      tuple(fields[i] for i in (0,1,2,4,5)), 'Wrong historical directed selector')
    check.require(seen==cohorts.keys(),'Expected original shard position absent')
    held={}
    with (archive/'held-out.tsv').open() as stream:
        for shard,n,*columns in csv.reader(stream,delimiter='\t'):
            k=shard,int(n);check.require(k not in held,'Duplicate held-out control');held[k]=columns[:8]
    check.require(len(held)==169 and sum(k[0]!='shard-1017' for k in held)==114,'Different held-out families')
    layout={r['id']:r['rows'] for r in check.read(bundle/'native/cohort/manifest.json')['shards']}
    spread={(shard,n) for shard,total in layout.items() if shard!='shard-1017' for n in (0,total//2,total-1)}
    by_id={int(r['referenceId']):r for r in refs.values()}
    strata={}
    for before,after in zip(check.records(check.RESULTS/'v3.6-preview/headline/ranking-scores.jsonl.gz'),
                            check.records(bundle/'projected-headline/ranking-scores.jsonl.gz'),strict=True):
        path,old_ids,old_fast,old_cert=before;new_path,ids,fast,cert=after
        check.require((path,old_ids,old_fast,fast)==(new_path,ids,old_cert,cert),'Different scalar cohort/arms')
        for rid,x,y in zip(ids,old_fast,fast,strict=True):
            if x==y:continue
            ref=by_id[rid];key=(ref['questionSet'],ref['invariantId'],max(-8,min(8,y-x)),min(4,y//10))
            token=hashlib.sha256((path+'\t'+str(rid)).encode()).hexdigest()
            if key not in strata or token<strata[key][0]:strata[key]=(token,path,rid,y)
    groups=defaultdict(list)
    for k,v in sorted(strata.items(),key=lambda kv:kv[1][0]):groups[k[:2]].append(v)
    selected=itertools.islice((v for row in itertools.zip_longest(*(groups[k] for k in sorted(groups))) for v in row if v),650)
    changed={(path,rid):score for _,path,rid,score in selected}
    for key,(lane,pos,tags) in cohorts.items():
        fields=plans[lane][pos];rid=int(refs[fields[4],fields[5]]['referenceId'])
        expected=[]
        if key[0]=='shard-1017':expected.append('complete-1017')
        elif key in spread:expected.append('all-shard-spread')
        if key in held:
            check.require(held[key]==fields[:-1],'Held-out endpoint changed');expected.append('unused-binder-strata')
        selected_score=changed.get((fields[1],rid))
        if selected_score is not None:
            check.require(selected_score==int(fields[7]),'Changed-score case drift');expected.append('changed-v36-score')
        check.require(expected==tags and expected,'Wrong diagnostic selection stratum')
    check.require({'complete-1017':1702,'all-shard-spread':3174,'unused-binder-strata':169,'changed-v36-score':650}==dict(totals),
                  'Different deterministic diagnostic strata')
    for version in ('projected-headline','headline'):
        seen=set()
        for path,ids,fast,cert in check.records(bundle/version/'ranking-scores.jsonl.gz'):
            if path not in endpoints:continue
            values=dict(zip(ids,zip(fast,cert,strict=True),strict=True));seen.add(path)
            check.require(all(values[rid]==(n,n) for rid,n in endpoints[path].items()),'Wrong assigned directed score')
        check.require(seen==endpoints.keys(),'Missing registered score')
    with ZipFile(archive/'observations.zip') as results:
        for lane,plan in enumerate(plans):
            name=f'diag-{lane}.jsonl';raw=results.read(name)
            check.require(hashlib.sha256(raw).hexdigest()==summary['resultSha256'][name], 'Changed diagnostic output')
            for pos,(line,cells) in enumerate(zip(raw.splitlines(),plan,strict=True)):
                row=json.loads(line);mode=validate_row(row,cells)['sequenceKind'];modes[mode]+=1
                shard,n=keys[lane,pos]
                if shard=='shard-1017' and n in FAILURES:cases[str(n)]=row
    check.require(summary['knownOriginalCases']==cases and len(cases)==6 and dict(modes)==summary['withinCandidateModes'],
                  'Wrong diagnostic outcome/commitment counts')
    return archive,plans


def compare_official(bundle, archive, plans, capture_roots=None):
    """Require the same native scores, mode and ordered program on all diagnostic endpoints."""
    from contextlib import ExitStack
    from zipfile import ZipInfo, ZIP_STORED
    folder=bundle/'native/independent'
    census=check.read(folder/'summary.json')
    final=check.read(bundle/'native/final-results.json')
    measured=check.read(bundle/'headline/run-receipt.json')
    assay=check.read(archive/'summary.json')
    check.require((assay['commit'],assay['jarSha256'])==(COMMIT,SHA) and
                  census['status']==final['status']=='VERIFIED' and census['rows']==final['rows']==1894168 and
                  census['measuredCommit']==final['commit']==measured['git']['commit'] and
                  census['measuredJarSha256']==final['jarSha256']==measured['experimentJar']['sha256'] and
                  census['candidateRunId']==final['nativeRunId'] and final['headlineRunId']==measured['runId'] and
                  final['summarySha256']==check.sha(folder/'summary.json'),'Wrong official census')
    enrolled={(lane,pos):(shard,n) for lane,pos,shard,n,_ in check.records(archive/'original-ordinals.jsonl.gz')}
    selected={row[1] for plan in plans for row in plan}
    observed=replay_shard.measured_entries(selected, folder)
    refs={(r['source'],r['predicate']):int(r['referenceId']) for r in replay_shard.table(bundle/'native/cohort/reference-catalog.tsv')}
    helper=check.replay.occurrences_helper(check.HISTORY)
    path=archive/'temporal-translation-captures.zip'
    stats=Counter(); captured=set(); exceptions=[]
    with ExitStack() as stack:
        sparse=stack.enter_context(ZipFile(path,'w' if capture_roots else 'r'))
        controls=stack.enter_context(ZipFile(archive/'observations.zip'))
        for lane,plan in enumerate(plans):
            with controls.open(f'diag-{lane}.jsonl') as stream:
                for pos,(line,cells) in enumerate(zip(stream,plan,strict=True)):
                    row=json.loads(line);before=validate_row(row,cells)
                    ref=refs[cells[4],cells[5]]; mode,count,program=observed[cells[1]][ref]
                    after=check.arm({'T':check.TEMP,'F':check.FLAT}[mode],int(cells[7]),count,program)
                    shard,ordinal=enrolled[lane,pos]
                    state=check.classify(before,after)
                    if state is None:
                        fn=[f'diag-{lane}/{pos}.json.gz',f'{shard}/{ordinal}.json.gz']
                        projections=[]
                        for idx,(name,side) in enumerate(zip(fn,(before,after),strict=True)):
                            key=('diagnostic/' if idx==0 else 'official/')+name
                            if capture_roots:
                                blob=(capture_roots[idx]/name).read_bytes()
                                info=ZipInfo(key,date_time=(2000,1,1,0,0,0));info.compress_type=ZIP_STORED;info.external_attr=0o100644<<16
                                sparse.writestr(info,blob)
                            else:blob=sparse.read(key)
                            captured.add(key)
                            if idx:side['temporalWitnessSha256']=hashlib.sha256(blob).hexdigest()
                            projections.append(check.project(helper,lambda _:blob,key,side))
                        state,offset=check.translation(helper,*projections,before,after)
                        exceptions.append(dict(shard=shard,ordinal=ordinal,offset=offset,diagnostic=before['fastSequenceSha256'],official=program,
                                               captureSha256=[before['temporalWitnessSha256'],after['temporalWitnessSha256']]))
                    check.require(state in ('literal',check.OFFSET),f'Official ordered native program changed at {shard}/{ordinal}: {state}')
                    stats[state]+=1
        check.require(len(sparse.namelist())==len(captured) and set(sparse.namelist())==captured,'Incomplete sparse capture inventory')
    result=dict(status='VERIFIED',rows=sum(stats.values()),officialNativeId=final['nativeRunId'],officialSummarySha256=final['summarySha256'],
                diagnosticSummarySha256=check.sha(archive/'summary.json'),categories=dict(stats),temporalExceptions=exceptions,
                sparseWitnessSha256=check.sha(path))
    receipt=archive/'final-census-comparison.json'
    check.require(result['rows']==5634,'Incomplete diagnostic/census overlap')
    if capture_roots:receipt.write_text(json.dumps(result,sort_keys=True,indent=2)+'\n')
    else:check.require(check.read(receipt)==result,'Diagnostic/census comparison differs')
    return result


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    commands=ap.add_subparsers(dest='action',required=True)
    commands.add_parser('verify').add_argument('bundle',type=Path)
    seal=commands.add_parser('bind');seal.add_argument('bundle',type=Path);seal.add_argument('diagnostic_witnesses',type=Path);seal.add_argument('official_witnesses',type=Path)
    replay=commands.add_parser('run')
    for n in ('bundle','repo','jar','output'):replay.add_argument(n,type=Path)
    replay.add_argument('--workers',type=int,choices=range(1,7),default=4)
    args=ap.parse_args()
    archive,plans=verify(args.bundle.resolve())
    compare_official(args.bundle.resolve(),archive,plans,
                     (args.diagnostic_witnesses,args.official_witnesses) if args.action=='bind' else None)
    if args.action=='run':
        check.require(check.sha(args.jar)==SHA,'Wrong corrected JAR');args.output.mkdir()
        def work(lane):
            name=f'diag-{lane}';out=args.output/name;out.mkdir()
            result=replay_shard.run_worker(args.repo.resolve(),args.jar.resolve(),out,name,archive/f'input-{lane}.tsv')
            with (out/'inflight'/(name+'.jsonl')).open() as stream:
                for actual,fields in zip(map(json.loads,stream),plans[lane],strict=True):validate_row(actual,fields)
            check.require(result['rows']==len(plans[lane]),'Incomplete replay')
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:list(pool.map(work,range(6)))
    print('Verified 5,634 checked standalone diagnostic observations across 1,059 shards, including six historical refusals.')
if __name__=='__main__':main()
