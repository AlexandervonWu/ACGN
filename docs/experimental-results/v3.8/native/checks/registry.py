"""Register the candidate native engine separately from the original immutable ranking-score producer."""
import hashlib,json
from pathlib import Path
from verify_inputs import check,sha,jsonfile

CURRENT_UUID=(Path(__file__).resolve().parents[1]/'run-id').read_text().strip()
def select(identity):
    identity=Path(identity); digest=sha(identity); source=jsonfile(identity)
    registry=jsonfile(Path(__file__).with_name('registered.json'))
    check(digest==registry['producerIdentitySha256'],'Unregistered native producer')
    engine=source['engine']; base=source['originalProducer']; fresh=source['freshScoreAuthority']
    check(source['schema']=='acgn-paid-native-candidate-replay-v1' and source['candidateRunId']==registry['uuid']==CURRENT_UUID and engine['role']=='REPAIR_CANDIDATE' and engine['commit']==registry['commit'] and engine['jarSha256']==registry['jar'],'Wrong frozen engine or native UUID')
    check(base['rankingManifestSha256']==source['inputManifestSha256']==registry['cohort'] and base['combinedInputsSha256']==registry['combined'] and source['files']['plans/manifest.json']==registry['plan'],'Frozen ranking input or execution order differs')
    check((base['runId'],base['commit'],base['jarSha256'])==(fresh['runId'],fresh['commit'],fresh['jarSha256'])==(registry['sourceRun'],registry['commit'],registry['jar']) and fresh['combinedInputsSha256']==registry['combined'],'Wrong fresh source or score authority')
    check(fresh['scoreBindingSha256']==registry['scoreBindingSha256'] and fresh['rawAugmenterSha256']==registry['rawAugmenterSha256'] and fresh['completionSha256']==registry['fiveStageCompletionSha256'],'Fresh score input binding changed')
    check(engine['buildReceiptSha256']==registry['build'],'Wrong measured build authority')
    return digest,registry,source
def inspect(w,plans=True):
    digest,expected,src=select(w/'runner-identity.json')
    meta=jsonfile(w/'cohort/manifest.json')
    check(sha(w/'cohort/manifest.json')==expected['cohort'] and meta['measuredRunId']==src['originalProducer']['runId'] and meta['measuredCommit']==src['originalProducer']['commit'] and meta['combinedInputsSha256']==src['originalProducer']['combinedInputsSha256'],'Fresh native cohort identity differs')
    check(meta['rows']==src['rows']>0 and meta['submissions']==src['submissions']==42820 and len(meta['shards'])==src['shards']>0,'Incomplete fixed cohort')
    build=jsonfile(w/src['engine']['buildReceipt']);check(build['git']['commit']==expected['commit'] and build['experimentJar']['sha256']==expected['jar'] and build['status']=='complete' and build['runId']==expected['sourceRun'] and build['git']['dirty'] is False,'Wrong candidate build receipt')
    expected_inputs={'fresh/score-binding.json','fresh/q2-completion.json','engine/candidate.jar','engine/build-receipt.json','plans/manifest.json'}|{str(f.relative_to(w)) for f in (w/'runner').glob('*') if f.is_file()}|{str(f.relative_to(w)) for f in (w/'runner-classes').rglob('*.class')}|{'original-inputs/lib/'+f.name for f in (w/'original-inputs/lib').glob('*.jar')}
    check(expected_inputs==src['files'].keys(),'Additional or missing candidate driver/runtime files')
    for path,h in src['files'].items():check(sha(w/path)==h,'Changed candidate verifier or runtime: '+path)
    if plans:verify_plans(w,meta,expected)
    return meta,src
def verify_plans(w,meta,expected):
    table=jsonfile(w/'plans/manifest.json')
    check(sha(w/'plans/manifest.json')==expected['plan'] and set(table)=={s['id'] for s in meta['shards']}=={p.stem for p in (w/'plans').glob('*.tsv')},'Unregistered/unaccounted execution plan')
    combined=hashlib.sha256();rows=0
    for s in meta['shards']:
        shard=s['id'];job_path=w/'cohort'/s['path'];data=job_path.read_bytes()
        check(hashlib.sha256(data).hexdigest()==s['sha256'],'Original job shard changed')
        original=data.splitlines(keepends=True);plan=w/'plans'/(shard+'.tsv')
        check(sha(plan)==table[shard],'Unregistered execution order')
        seen=bytearray(len(original))
        with plan.open('rb') as stream:
            for line in stream:
                check(line.endswith(b'\n'),'Truncated execution plan')
                raw,token=line[:-1].rsplit(b'\t',1);ordinal=int(token)
                check(0<=ordinal<len(original) and token==str(ordinal).encode() and not seen[ordinal] and raw+b'\n'==original[ordinal],'Non-bijective execution order or changed source/role/distance selector')
                seen[ordinal]=1;rows+=1
        check(all(seen) and len(seen)==s['rows'],'Candidate did not plan every original ordinal')
        combined.update(data)
    check(rows==meta['rows'] and combined.hexdigest()==meta['combinedInputsSha256'],'Incorrect complete candidate input authority')
    return rows
