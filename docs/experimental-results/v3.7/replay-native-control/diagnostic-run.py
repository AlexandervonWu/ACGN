"""Independent diagnostic over the unfinished portion of the stopped production census."""
import collections, fcntl, hashlib, json, os, signal, subprocess, sys
from pathlib import Path
import diagnostic_supervisor as runner

D=Path(__file__).resolve().parent
W=D/'work'
load=lambda p:json.loads(p.read_bytes())
E=load(D/'enrollment.json')
OFF=Path(E['officialWorkspace'])
ROOT=OFF.parent
def require(ok,text):
    if not ok:raise ValueError(text)
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def check_reg():
    require(load(ROOT/'stage.json')['state']=='stopped' and sha(ROOT/'stage.json')==E['originalStopSha256'] and
            E['frozenCommit']=='26fca8c6ce90f2090c7338e7acf9085431d1396c' and E['frozenJar']=='dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b' and
            E['diagnosticRunId']!=E['seedOfficialRunId'] and not (ROOT/'final-results.json').exists(),'Wrong stopped producer registration')
    require(sha(OFF/'runner-identity.json')==E['sourceIdentity'] and sha(ROOT/'checks/registered.json')==E['sourceRegistration']
            and sha(OFF/'cohort/manifest.json')==E['cohortSha256'] and sha(OFF/'plans/manifest.json')==E['plansSha256'],'Changed projected evidence')
    pins=load(D/'control-sha256.json');require(all(sha(D/n)==v for n,v in pins.items()),'Changed diagnostic control')
    return E
def official_active():
    # Observe kernel lock ownership without acquiring a lock needed by a measured producer.
    st=(D.parent/'execution.lock').stat();wanted=(os.major(st.st_dev),os.minor(st.st_dev),st.st_ino)
    for line in Path('/proc/locks').read_text().splitlines():
        for word in line.split():
            if word.count(':')==2:
                a,b,i=word.split(':')
                if (int(a,16),int(b,16),int(i))==wanted:return True
    return False
def main():
    check_reg()
    runner.ROOT=W;runner.DATA=W/'original-inputs';runner.ENGINE=W/'engine/candidate.jar'
    runner.COHORT=W/'cohort';runner.RESULTS=W/'results';runner.IDENTITY=W/'runner-identity.json'
    earlier=E['alreadyCompleted'];ordinary=runner.read_receipt
    def receipt(s):
        name=s['id']
        if name not in earlier:return ordinary(s)
        bound=earlier[name];p=OFF/'results'/(name+'.receipt.json');row=load(p)
        require(sha(p)==bound['receiptSha256'] and sha(OFF/'results'/(name+'.jsonl'))==bound['outputSha256'] and
                all(row[k]==v for k,v in bound.items() if k!='receiptSha256') and
                row['identitySha256']==E['sourceIdentity'] and row['inputSha256']==s['sha256'] and row['rows']==s['rows'] and
                row['candidateRunId']==E['seedOfficialRunId'] and row['statusCounts']=={'MATCHED':row['rows']},'Changed original receipt '+name)
        return row
    runner.read_receipt=receipt
    old_order=runner.order
    def order(shards):
        q=list(old_order(shards))
        def priority(s):
            if s['id']=='shard-0305':return 0
            if s['pool']==['productionLineNew','inv2']:return 1
            if s['pool'][0].startswith('productionLine'):return 2
            if s['pool'][0].startswith('classroom'):return 3
            return 4
        return sorted(q,key=priority)
    runner.order=order
    old_settings=runner.settings
    def resource_settings():
        cfg=old_settings()
        if official_active() or (D/'pause-for-measurement').exists():
            cfg['workers']=0
            with runner.LOCK:
                for slot,proc in list(runner.PROCS.items()):
                    if slot not in runner.RETIRED:
                        runner.RETIRED.add(slot);proc.terminate()
        return cfg
    runner.settings=resource_settings
    old_progress=runner.progress
    def progress(s):
        p=old_progress(s);counts=collections.Counter()
        for key,v in runner.COMPLETE.items():
            if key not in earlier:counts.update(v['statusCounts'])
        return dict(p,diagnosticOnly=True,officialOriginalShards=len(earlier),officialOriginalRows=E['completedOfficialRows'],
                    newlyEvaluatedCompletedShards=len(runner.COMPLETE)-len(earlier),newlyEvaluatedCompletedRows=sum(counts.values()),newlyEvaluatedStatusCounts=dict(counts))
    runner.progress=progress
    lock=(W/'supervisor.lock').open('a+');fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    signal.signal(signal.SIGTERM,lambda *_:runner.STOP.set())
    runner.run(load(runner.IDENTITY))
    require((W/'producer-complete.json').is_file(),'Incomplete diagnostic execution')
if __name__=='__main__':main()
