"""Recount the stopped projected-support native control against the complete corrected census."""
import csv
import gzip
import hashlib
import json
from collections import Counter
from contextlib import ExitStack
from pathlib import Path
from zipfile import ZipFile

import replay_shard as replay
import verify_comparison as compare

OLD = '4c472e5b4b7e58bc9a10dcf69fb8d039902598aa'
UUID = '2498db0f-81a0-4ab5-aafd-0202f85a62fc'


def verify(bundle, projected_witnesses=None, final_witnesses=None):
    native = bundle/'native'
    source = bundle/'projected-control'
    compact = bundle/'projected-headline'
    note = compare.read(source/'receipt.json')
    final = compare.read(native/'final-results.json')
    comparison = bundle/'comparison-projected-native'
    summary = compare.read(comparison/'summary.json')
    reg = compare.read(source/'registered.json')
    rows = source/'completed-rows.zip'
    check = compare.require
    check(note['uuid']==reg['uuid']==UUID and note['commit']==reg['commit']==OLD and
          final['nativeRunId']!=UUID and final['status']=='VERIFIED' and
          summary['finalReceiptSha256']==compare.sha(native/'final-results.json') and
          summary['previousReceiptSha256']==compare.sha(source/'receipt.json') and
          note['producerIdentitySha256']==reg['producerIdentitySha256']==compare.sha(source/'runner-identity.json'),
          'Wrong completed/partial registration')
    check(note['originalHeadlineManifestSha256']==compare.read(compact/'run-receipt.json')['manifestSha256'] and
          note['originalHeadlineCompactInventorySha256']==compare.sha(compact/'HEADLINE-SHA256SUMS') and
          note['twelveReferenceRestorationSha256']==compare.sha(source/'reference-restoration.json') and
          note['status']=='STOPPED_WITH_143_COMPLETED_SHARDS' and compare.read(source/'stage.json')['state']=='stopped' and
          len(note['incidents'])==2 and set(note['archive']).issubset(p.name for p in source.iterdir()) and
          all(compare.sha(source/name)==d for name,d in note['archive'].items()),
          'Wrong previous native terminal state or supporting registration')
    check(all(note['archive'][Path(k).name]==v for k,v in note['authority'].items()),'Unbound historical authority')
    known = {s['id']:s for s in compare.read(native/'cohort/manifest.json')['shards']}
    planned = compare.read(native/'independent/shard-bindings.json')
    compact_notes = compare.records(source/'completed-commitments.jsonl.gz')
    scores = {}
    with (native/'cohort/reference-catalog.tsv').open() as stream:
        reference_catalog={(r['source'],r['predicate']):r for r in csv.DictReader(stream,delimiter='\t')}
    refs={k:int(r['referenceId']) for k,r in reference_catalog.items()}
    with (native/'cohort/source-catalog.tsv').open() as stream:
        sources={r['source']:r for r in csv.DictReader(stream,delimiter='\t')}
    with ZipFile(rows) as archive:
        expected = {s+suffix for s in note['shards'] for suffix in ('.receipt.json','.jsonl')}
        check(set(archive.namelist())==expected and len(expected)==len(archive.namelist()),'Invalid projected shard archive')
        old_count = 0
        for shard,entry in sorted(note['shards'].items()):
            index = int(shard[6:]); current = planned[index]
            blob = archive.read(shard+'.jsonl'); source_receipt = archive.read(shard+'.receipt.json')
            r = json.loads(source_receipt)
            check(hashlib.sha256(blob).hexdigest()==entry['outputSha256']==r['outputSha256'] and
                  hashlib.sha256(source_receipt).hexdigest()==entry['receiptSha256'] and
                  r['identitySha256']==note['producerIdentitySha256'] and r['candidateRunId']==UUID and r['engineCommit']==OLD and
                  r['engineBuildReceiptSha256']==note['originalHeadlineManifestSha256'] and r['jarSha256']==reg['jar'] and
                  r['shard']==shard==current['shard'] and r['rows']==known[shard]['rows']==current['rows']==entry['rows'] and
                  r['inputSha256']==known[shard]['sha256']==entry['inputSha256'] and r['statusCounts']=={'MATCHED':r['rows']},
                  'Mismatched partial shard '+shard)
            lines = blob.splitlines();check(len(lines)==entry['rows'],'Truncated partial shard')
            inputs=hashlib.sha256()
            for ordinal,line in enumerate(lines):
                row = json.loads(line)
                check(row['ordinal']==ordinal,'Prior ordinal moved')
                left=sources[row['left']];right=reference_catalog[row['right'],row['rightPredicate']]
                check(left['studentPredicate']==row['leftPredicate'] and row['kind']=='paid','Wrong directed role')
                endpoint=(row['kind'],row['left'],row['leftPredicate'],left['sourceSha256'],row['right'],
                          row['rightPredicate'],right['sourceSha256'],str(row['expected']))
                inputs.update(('\t'.join(endpoint)+'\n').encode())
                old_count+=1
                scores.setdefault(row['left'],{})[refs[row['right'],row['rightPredicate']]]=row['expected']
            check(inputs.hexdigest()==r['inputSha256'],'Input ledger is not the receipted historical score/endpoint sequence')
    # Authenticate all source/target selectors and both original scores against the independently checked final cohort.
    # Input SHA-256 in the old receipt binds the same enrollment TSV as the final run.
    check(old_count==sum(note['completeModes'].values())==note['completeRows']==211789 and len(note['shards'])==143,
          'Incomplete projected shard subset')
    for path,ids,fast,cert in compare.records(bundle/'headline/ranking-scores.jsonl.gz'):
        if path not in scores: continue
        values = dict(zip(ids,zip(fast,cert),strict=True))
        check(all(values[k]==(v,v) for k,v in scores[path].items()),'Old score differs from certified scalar authority')
    selected=set(scores)
    incidents={}
    for inc in note['incidents']:
        evidence=json.loads(gzip.decompress((source/inc['file']).read_bytes()))
        ident=evidence['identity']; n=inc['ordinal']; check(inc['shard']=='shard-1017' and n in (81,173) and
           ident['status']=='UNCHECKABLE' and ident['reason']=='MISSING_DECLARATIONSLICE' and
           ident=={k:v for k,v in inc.items() if k not in ('sha256','file','shard')} and compare.sha(source/inc['file'])==inc['sha256'],
           'Wrong projected historical experiment incident')
        a=sources[ident['left']]; b=reference_catalog[ident['right'],ident['rightPredicate']]
        check(ident['expected']==ident['fastDistance']==ident['certifiedDistance']==11 and a['studentPredicate']==ident['leftPredicate'] and
              a['sourceSha256']==evidence['leftSha256'] and b['sourceSha256']==evidence['rightSha256'],'Historical failure uses foreign source or score')
        selected.add(ident['left']);incidents[n]=ident
    fresh=replay.measured_entries(selected,native/'independent')
    def archived_rows():
        with ZipFile(rows) as z:
            for shard in sorted(note['shards']):
                with z.open(shard+'.jsonl') as stream:
                    for ordinal,line in enumerate(stream):
                        yield shard,ordinal,json.loads(line)
    delta_path=comparison/'differences.jsonl.gz';check(compare.sha(delta_path)==summary['differencesSha256'],'Changed native difference table')
    changes=iter(compare.records(delta_path));counts=Counter();modes=Counter()
    helper=compare.replay.occurrences_helper(compare.HISTORY)
    with ExitStack() as stack:
        previous_reader=compare.witness_reader(stack,projected_witnesses) if projected_witnesses else None
        final_reader=compare.witness_reader(stack,final_witnesses) if final_witnesses else None
        for (shard,ordinal,row),packed in zip(archived_rows(),compact_notes,strict=True):
            score=row['expected'];old=compare.old_arm(row,score);modes[old['sequenceKind']]+=1
            key=refs[row['right'],row['rightPredicate']]
            mode,count,digest=fresh[row['left']][key];new=compare.arm({'F':compare.FLAT,'T':compare.TEMP}[mode],score,count,digest)
            authentic=[shard,ordinal,score,old['sequenceKind'],row.get('fastActionCount',row.get('fastBlockCount')),old['fastSequenceSha256']]
            if old['sequenceKind']==compare.TEMP:authentic.append(row['temporalWitnessSha256'])
            check(packed==authentic,'Compact projected evidence differs from receipted raw row')
            tag=compare.classify(old,new)
            if tag=='literal':
                counts[tag]+=1;continue
            ex=next(changes,None)
            check(isinstance(ex,dict) and (ex['shard'],ex['ordinal'],ex['before'],ex['after'])==
                  (shard,ordinal,old['fastSequenceSha256'],new['fastSequenceSha256']), 'Missing or substituted historical native exception')
            if tag is None:
                check(ex['category'] in (compare.OFFSET,compare.OTHER),'Invalid reported temporal verdict')
                if previous_reader and final_reader:
                    member=f'{shard}/{ordinal}.json.gz'
                    a=compare.project(helper,previous_reader,member,old)
                    # The independent compact reveals the program digest and count. Recalculate the final capture against both.
                    data=gzip.decompress(final_reader(member)); b=helper.project(data,score,count)
                    check(helper.digest(b['program'])==digest,'Changed final temporal effect commitment')
                    tag,offset=compare.translation(helper,a,b,old,new)
                    check(offset==ex['offset'],'Temporal shift changed')
                else:tag=ex['category']
            check(tag==ex['category'] and (type(ex['offset']) is int and ex['offset']!=0 if tag==compare.OFFSET else ex['offset'] is None),
                  'Changed historical native verdict')
            counts[tag]+=1
    check(next(changes,None) is None and dict(modes)==note['completeModes'] and dict(counts)==summary['comparedPrograms'] and
          summary['rows']==211789 and summary['completedShards']==143 and summary['status']=='VERIFIED' and
          set(counts)<={'literal',compare.OFFSET},'Wrong historical native outcome counts')
    recovered={}
    for n,row in incidents.items():
        ref=refs[row['right'],row['rightPredicate']];_mode,_count,d=fresh[row['left']][ref]
        recovered[str(n)]={'score':11,'fast':d,'certified':d}
    check(recovered==summary['repairedIncidents'],'New census does not retain exact incident witnesses')
    print(f'Verified 211,789 projected-control commitments and both originally stopped native observations. '
          f'Full source-bound temporal shifts rechecked: {bool(projected_witnesses and final_witnesses)}.')
