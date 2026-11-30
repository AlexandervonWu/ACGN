"""Verify the 60 changed-score captures against the two public compact archives and signed shard digest."""
import argparse,csv,gzip,hashlib,json,sys
from pathlib import Path
from verify import V34_NATIVE,V34_SCORES,CANONICAL_JSON,catalogs,obj,require,sha


def selected_commitments(folder,targets,summary):
    index=folder/'source-index.tsv.gz'
    require(sha(index)==summary['sourceIndexSha256'],'Unbound native index')
    sources={k[0] for k in targets};confirmed=set();result={}
    with gzip.open(index,'rt') as rows:
        for row in csv.DictReader(rows,delimiter='\t'):
            source=row['source']
            if source not in sources:continue
            name=row['chunk'];chunk=folder/name
            if name not in confirmed:
                rec=next(item for item in summary['chunks'] if item['path']==name)
                require(sha(chunk)==rec['sha256'] and chunk.stat().st_size==rec['bytes'],'Changed native chunk')
                confirmed.add(name)
            with gzip.open(chunk,'rb') as stream:
                stream.seek(int(row['uncompressedOffset']));p,edges=json.loads(stream.readline())
            require(p==source and len(edges)==int(row['comparisons']),'Incorrect native source-index lookup')
            for edge in edges:
                key=p,edge[0]
                if key in targets:
                    require(key not in result,'Duplicate public commitment');result[key]=edge
    require(result.keys()==targets,'Missing recaptured public leaf')
    return result


def selected_scores(path,targets):
    result={};want={p for p,_ in targets}
    with gzip.open(path,'rt') as stream:
        for source,ids,fast,certified in map(json.loads,stream):
            if source not in want:continue
            for n,f,c in zip(ids,fast,certified,strict=True):
                key=source,n
                if key in targets:
                    require(key not in result and type(f) is int and f==c>=0,'Invalid or repeated numerical leaf')
                    result[key]=f
    require(result.keys()==targets,'Missing measured score')
    return result


def verify(native,v34,ranking_changes,receipt):
    b=obj(receipt);current=obj(native/'summary.json');cohort=obj(native/'cohort-manifest.json');reg=obj(native/'registration.json')
    require(b['freshCensusSha256']==sha(native/'summary.json') and b['priorCensusSha256']==sha(v34/'independent/native/summary.json')==V34_NATIVE and
            b['freshProducerIdentitySha256']==current['producerIdentitySha256']==reg['producerIdentitySha256'] and
            b['freshManifestSha256']==current['inputManifestSha256']==sha(native/'cohort-manifest.json') and
            b['freshAugmenterSha256']==reg['rawAugmenterSha256'],'Native receipt points to different completed censuses')
    require(b['freshPublishedShardBindingsSha256']==sha(native/'shard-bindings.json')==current['shardBindingsSha256'] and
            b['freshChangedLeafSetSha256']==sha(native/'score-changes.tsv') and b['pairFileSha256']==sha(ranking_changes/'pairs.tsv') and
            b['freshRankingTableSha256']==sha(native/'fresh-ranking-scores.jsonl.gz')==reg['freshScoresSha256'] and
            b['priorScoreTableSha256']==sha(v34/'ranking-scores.jsonl.gz')==V34_SCORES,'Wrong published score or selector source')
    runtime=native/'reproduce/checks';require(sha(runtime/'native_commitment.py')==CANONICAL_JSON,'Canonical action serializer changed')
    sys.path.insert(0,str(runtime.resolve()))
    from native_commitment import SerializedNumber,canonical
    sources,refs=catalogs(native,cohort)
    with (ranking_changes/'pairs.tsv').open() as f: pairs={(r[1],int(r[0])):r for r in csv.reader(f,delimiter='\t')}
    with (native/'score-changes.tsv').open() as f: changed={(r['submission'],int(r['referenceId'])):r for r in csv.DictReader(f,delimiter='\t')}
    target=pairs.keys();leaves={(r['submission'],r['referenceId']):r for r in b['leaves']}
    require(target==changed.keys()==leaves.keys() and len(target)==len(b['leaves'])==b['rows']==60,'Wrong set of changed native leaves')
    before=selected_commitments(v34/'independent/native',target,obj(v34/'independent/native/summary.json'))
    after=selected_commitments(native,target,current)
    old_scores=selected_scores(v34/'ranking-scores.jsonl.gz',target);new_scores=selected_scores(native/'fresh-ranking-scores.jsonl.gz',target)
    shard_table={r['shard']:r for r in obj(native/'shard-bindings.json')}
    require(set(b['signedShards'])=={r['shard'] for r in changed.values()},'Incomplete signed shard selection')
    for shard,raw in b['signedShards'].items():
        public=shard_table[shard]
        require(raw['producerIdentitySha256']==current['producerIdentitySha256'] and (raw['inputSha256'],raw['nativeOutputSha256'],raw['shardReceiptSha256'])==
                (public['inputSha256'],public['resultSha256'],public['receiptSha256']),'Raw shard is not bound to public native archive')
    for key,fields in pairs.items():
        leaf=leaves[key];source=sources[key[0]];ref=refs[key[1]];change=changed[key]
        require(fields[1:7]==[key[0],source['studentPredicate'],source['sourceSha256'],ref['source'],ref['predicate'],ref['sourceSha256']]==
                [leaf[k] for k in ('submission','sourcePredicate','sourceSha256','reference','referencePredicate','referenceSha256')], 'Diagnostic endpoints differ')
        require((leaf['shard'],leaf['ordinal'])==(change['shard'],int(change['ordinal'])) and
                int(fields[7])==int(change['v34'])==old_scores[key] and int(fields[8])==int(change['fast'])==int(change['certified'])==new_scores[key], 'Incorrect score or original ordinal')
    for label,path,program,costs,complete in [('v34','v34','v34Program','v34Components',before),('prior','prior-v45','priorProgram','priorComponents',None),('current','v35','v35Program','v35Components',after)]:
        archive=ranking_changes/'traces'/(path+'.jsonl.gz');require(sha(archive)==b['captureSha256'][label],'Unexpected diagnostic evidence '+label)
        seen=set()
        with gzip.open(archive,'rt') as stream:
            for xml in stream:
                row=json.loads(xml,parse_float=SerializedNumber);key=(row['source'],row['ref']);ev=row['evidence'];leaf=leaves[key]
                require(key not in seen and row['status']==ev['status']=='MATCHED' and ev['reason']=='CHECKED_NATIVE_ACTIONS_EQUAL' and
                        all(ev.get(k) is True for k in ('fixedChoiceReplaysChecked','sourceCertificatesChecked','endpointCorrespondenceChecked')),'Unverified recapture '+label)
                seen.add(key);expected=leaf[costs]
                for arm in ('fast','certified'):
                    diagnostic=ev['diagnostic'][arm]
                    require(set(expected)=={'distance','temporalDistance','quantifierDistance','matrixDistance'} and
                            all(diagnostic[k]==v for k,v in expected.items()) and expected['distance']==row[arm]==sum(v for k,v in expected.items() if k!='distance'),'Incorrect component receipt')
                    actions=ev[arm+'Actions'];commit=hashlib.sha256(canonical(actions).encode('utf-8',errors='replace')).hexdigest()
                    require(ev[arm+'ActionCount']==len(actions) and [key[1],'F',len(actions),commit]==leaf[program] and
                            (complete is None or complete[key]==leaf[program]),'Native selected edits do not match their release commitment')
                if label=='v34':require(expected['distance']==old_scores[key],'v3.4 scalar differs')
                if label=='current':require(expected['distance']==new_scores[key],'v3.5 scalar differs')
        require(seen==target,'Incomplete capture file '+label)
    require(b['signedFreshRows']==b['freshCompactRows']==b['historicalCompactMatches']==len(target) and
            b['counts']['v34VsV35ChangedPrograms']==sum(before[k]!=after[k] for k in target) and
            b['counts']['v45VsV46SameProgramsAndComponents']==sum(r['priorProgram']==r['v35Program'] and r['priorComponents']==r['v35Components'] for r in leaves.values()),'Incorrect published counts')
    return dict(status='VERIFIED',changedRows=len(target),historicalNativeCommitments=len(before),freshNativeCommitments=len(after),priorDiagnostics=len(target),
                sourceSubmissions=len({p for p,n in target}),referenceIds=len({n for p,n in target}),signedShardReceiptSha256={k:v['shardReceiptSha256'] for k,v in b['signedShards'].items()},
                signedCensusBindingSha256=sha(receipt),v34NativeSummarySha256=V34_NATIVE,v35NativeSummarySha256=sha(native/'summary.json'),checkerSha256=sha(Path(__file__)))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--native',type=Path,default=Path(__file__).resolve().parents[1]);parser.add_argument('--v34',type=Path,required=True)
    parser.add_argument('--ranking-changes',type=Path,required=True);parser.add_argument('--binding',type=Path,required=True);parser.add_argument('--report',type=Path)
    args=parser.parse_args();result=verify(args.native.resolve(),args.v34.resolve(),args.ranking_changes.resolve(),args.binding.resolve());text=json.dumps(result,sort_keys=True,indent=2)+'\n'
    if args.report:
        with args.report.open('x') as stream:stream.write(text)
    print(text,end='')
