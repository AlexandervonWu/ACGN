"""Register the candidate native engine separately from the original immutable ranking-score producer."""
import hashlib,json
from pathlib import Path
from verify_inputs import check,sha,jsonfile

ORIGINAL_INPUT='074fbe5573ccf33de100f85cc14a7d0f33c297271b933401ee061d066da99ff5'
ORIGINAL_RUNNER='a2cf64f0889624b0dc675b73d80f5b34caca2d73c9448b788713463b8abc3f02'
ORIGINAL_JAR='a4c30092d064b8fa39011d888b2a9898a8b5060588e3356bb98e8ba34543217e'
CURRENT_UUID='6429ed50-05e8-488b-a460-413a204b237e'
CURRENT_NATURAL='b9346c8a-e9f1-49b6-a752-4cf87d686533'
CURRENT_COMMIT='9fadcfbc974813d947cd1a4991b407d6d638116e'
CURRENT_JAR='3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec'
PLAN='7455a1437326f595d46008ea601583eb2eb10ed4fa4736bbc6ecf52aa6aec861'
COMBINED='6818cebe040d27d080bd48e3bfdef66a87b8d825b65206e6bc048da88e8017c5'
def select(identity):
    identity=Path(identity);digest=sha(identity);source=jsonfile(identity);registry=jsonfile(Path(__file__).with_name('registered.json'))
    check(digest==registry['producerIdentitySha256'],'Unregistered v3.4 native producer')
    engine=source['engine'];base=source['originalProducer'];fresh=source['freshScoreAuthority']
    check(source['schema']=='acgn-paid-native-candidate-replay-v1' and source['candidateRunId']==CURRENT_UUID and engine['role']=='REPAIR_CANDIDATE' and engine['commit']==CURRENT_COMMIT and engine['jarSha256']==CURRENT_JAR,'Wrong v3.4 engine, native UUID or schema')
    check(base['baselineNativeRunnerIdentitySha256']==ORIGINAL_RUNNER and base['jarSha256']==ORIGINAL_JAR and base['rankingManifestSha256']==source['inputManifestSha256']==ORIGINAL_INPUT and base['combinedInputsSha256']==COMBINED and source['files']['plans/manifest.json']==PLAN,'Original cohort layout differs')
    check((fresh['runId'],fresh['commit'],fresh['jarSha256'],fresh['combinedInputsSha256'])==(CURRENT_NATURAL,CURRENT_COMMIT,CURRENT_JAR,COMBINED),'Wrong fresh score or corpus authority')
    check(fresh['scoreBindingSha256']==registry['scoreBindingSha256'] and fresh['rawAugmenterSha256']==registry['rawAugmenterSha256'] and fresh['completionSha256']==registry['fiveStageCompletionSha256'],'Fresh Q2 input binding changed')
    expected=dict(uuid=CURRENT_UUID,commit=CURRENT_COMMIT,jar=CURRENT_JAR,plan=PLAN,build=registry['completePublicationManifestSha256'])
    check(engine['buildReceiptSha256']==expected['build'],'Wrong clean engine build authority')
    return digest,expected,source
def inspect(w,plans=True):
    digest,expected,src=select(w/'runner-identity.json')
    meta=jsonfile(w/'cohort/manifest.json')
    check(sha(w/'cohort/manifest.json')==ORIGINAL_INPUT and meta['measuredRunId']==src['originalProducer']['runId'] and meta['measuredCommit']==src['originalProducer']['commit'] and meta['combinedInputsSha256']==src['originalProducer']['combinedInputsSha256'],'Original score/leaf digest differs')
    check(meta['rows']==src['rows']==1894168 and meta['submissions']==src['submissions']==42386 and len(meta['shards'])==src['shards']==1059,'Incomplete original/candidate cohorts')
    build=jsonfile(w/src['engine']['buildReceipt']);check(build['git']['commit']==expected['commit'] and build['experimentJar']['sha256']==expected['jar'] and build['status']=='complete' and build['runId']==CURRENT_NATURAL and build['git']['dirty'] is False,'Wrong candidate build or reproducibility receipt')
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
