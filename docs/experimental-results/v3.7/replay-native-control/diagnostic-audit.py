"""Independently check a union of complete historical shards and fresh diagnostic observations."""
import collections,gzip,itertools,json,sys,os,tempfile
from pathlib import Path
from run import D,W,OFF,ROOT,E,check_reg,sha,require,load
sys.path.insert(0,str(ROOT/'checks'))
import registry,verify_results as vr

def main():
    check_reg();mc=load(OFF/'cohort/manifest.json');spec=load(W/'runner-identity.json')
    original_selector=registry.select; diagnostic_identity=sha(W/'runner-identity.json');original_identity,reg,old=original_selector(OFF/'runner-identity.json')
    require(original_identity==E['sourceIdentity'] and spec['diagnosticEnrollmentSha256']==sha(D/'enrollment.json') and
            spec['engine']==old['engine'] and spec['files']==old['files'] and spec['freshScoreAuthority']==old['freshScoreAuthority'],'Diagnostic engine/input differs')
    def select(p):
        if p==OFF/'runner-identity.json':return original_selector(p)
        require(p==W/'runner-identity.json' and sha(p)==diagnostic_identity,'Wrong diagnostic identity')
        return diagnostic_identity,dict(reg,uuid=E['diagnosticRunId']),spec
    vr.registered_selection=select
    completed=load(W/'producer-complete.json');earlier=E['alreadyCompleted']
    require(completed['candidateRunId']==E['diagnosticRunId'] and completed['attemptedRows']==completed['targetRows']==1894168 and completed['completedShards']==1059,'Missing diagnostic work')
    history=collections.Counter();fresh=collections.Counter();groups=collections.Counter(); receipts={};reasons=collections.Counter(); hashes=set()
    directory=Path(E['bulkPath'])/'checked-union'
    with tempfile.TemporaryDirectory(dir=directory.parent,prefix='.diagnostic-audit-') as temp:
        stage=Path(temp)/'checked-union';stage.mkdir()
        with gzip.open(stage/'nonmatching.jsonl.gz','wt') as records:
            for s in mc['shards']:
                name=s['id'];h=name in earlier;base=OFF if h else W;rp=base/'results'/(name+'.receipt.json');r=load(rp)
                if h:require(sha(rp)==earlier[name]['receiptSha256'],'Changed previous authority')
                receipts[name]=dict(origin='stopped-official' if h else 'diagnostic',rows=r['rows'],outputSha256=r['outputSha256'],receiptSha256=sha(rp),statusCounts=r['statusCounts'])
                for cells,row,state in vr.native_rows(base,s,r):
                    (history if h else fresh)[state]+=1
                    if state!='MATCHED':
                        require(not h,'Unverified previous success')
                        reasons[(state,row['reason'])]+=1;groups[tuple(s['pool'])]+=1;hashes.add(row['incidentPath'])
                        print(json.dumps(dict(shard=name,sourceSha256=cells[3],targetSha256=cells[6],**row),separators=(',',':')),file=records)
        extra={str(p.relative_to(W/'results')) for p in (W/'results/incidents').glob('*.json.gz')}-hashes
        require(len(earlier)==333 and dict(history)=={'MATCHED':504359} and len(receipts)==1059 and sum(fresh.values())==1389809 and
                dict(history+fresh)==completed['completedShardStatusCounts'],'Diagnostic union totals differ')
        def write(p,v):p.write_text(json.dumps(v,sort_keys=True,indent=2)+'\n')
        write(stage/'shard-bindings.json',receipts)
        report=dict(status='VERIFIED_DIAGNOSTIC_CENSUS',officialStatus='STOPPED',officialRunId=E['seedOfficialRunId'],diagnosticRunId=E['diagnosticRunId'],
           originalCommit=E['frozenCommit'],originalJar=E['frozenJar'],officialCompletedShards=333,officialCompletedRows=504359,newlyReplayedShards=726,
           newlyReplayedRows=sum(fresh.values()),unionRows=sum((history+fresh).values()),officialStatusCounts=dict(history),diagnosticStatusCounts=dict(fresh),
           unionStatusCounts=dict(history+fresh),failureReasons=[[*k,v] for k,v in sorted(reasons.items())],failedPools=[[*k,v] for k,v in sorted(groups.items())],unreferencedDiagnosticIncidentBlobs=sorted(extra),
           enrollmentSha256=sha(D/'enrollment.json'),registrationSha256=diagnostic_identity,officialStageReceiptSha256=sha(ROOT/'stage.json'),
           producerReceiptSha256=sha(W/'producer-complete.json'),shardBindingsSha256=sha(stage/'shard-bindings.json'),failuresSha256=sha(stage/'nonmatching.jsonl.gz'))
        write(stage/'summary.json',report);stage.rename(directory);write(D/'diagnostic-final.json',dict(status=report['status'],summarySha256=sha(directory/'summary.json'),**{k:report[k] for k in ('officialStatusCounts','diagnosticStatusCounts','unionStatusCounts')}))
        print(json.dumps(report,sort_keys=True))
if __name__=='__main__':main()
