"""Reconstruct the UTC boundaries of the full-corpus native replay from its original receipts."""
import argparse
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import zipfile

EPOCH = datetime(1970, 1, 1, tzinfo=timezone.utc)
WORKER = re.compile(r'run/logs/worker-[0-9]+-[0-9]+-([0-9]+)\.log')
SHARD = re.compile(r'run/results/(shard-[0-9]{4})\.receipt\.json')


def require(ok, message):
    if not ok:
        raise ValueError(str(message))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def nanos(text):
    delta = datetime.fromisoformat(text.replace('Z','+00:00')) - EPOCH
    return (delta.days*86400+delta.seconds)*10**9 + delta.microseconds*1000


def utc(ns):
    seconds, fraction = divmod(ns, 10**9)
    stamp = datetime.fromtimestamp(seconds, timezone.utc).strftime('%Y-%m-%dT%H:%M:%S')
    return f'{stamp}.{fraction:09d}Z'


def interval(start, end):
    require(end >= start, 'Inverted time interval')
    return dict(startedAt=utc(start), endedAt=utc(end), elapsedNanoseconds=end-start,
                elapsedSeconds=(end-start)/10**9)


def recount(archive_path):
    with zipfile.ZipFile(archive_path) as archive:
        files = archive.namelist()
        require(len(files)==len(set(files)), 'Duplicate input in the timing archive')
        def obj(name):
            return json.loads(archive.read(name))
        enrollment = obj('enrollment.json')
        for key, expected in enrollment['controls'].items():
            require(digest(archive.read(key))==expected,'Changed enrolled control '+key)
        start = obj('timing-sources/systemd-start.json')
        end = obj('timing-sources/systemd-end.json')
        require(end['invocationId']==start['InvocationID'] and end['unit']==start['unit'] and
                end['startEpochMicroseconds']==start['startEpochMicroseconds'] and end['execMainStatus']==0 and
                end['result']=='success' and end['state']=='inactive', 'Systemd receipt failed')
        service_start = start['startEpochMicroseconds']*1000
        service_end = end['endEpochMicroseconds']*1000
        worker_files = sorted((int(m[1]),p) for p in files if (m:=WORKER.fullmatch(p)))
        require(worker_files,'Missing worker launch timestamps')
        first_worker, first_log = worker_files[0]
        snapshots = list(map(json.loads,archive.read('events.jsonl').splitlines()))
        states = [s['state'] for s in snapshots]
        require(states==['binding','fresh-input-recount','measured-control','negative-controls','native-supervisor',
                         'producer-complete','independent-full','independent-compact','native-census-verified'],
                'Incomplete or repeated execution stages')
        event_times = [nanos(s['at']) for s in snapshots]
        require(event_times==sorted(event_times) and service_start<=event_times[0] and
                event_times[4]<=first_worker and event_times[-1]<=service_end,'Inconsistent event timestamps')
        prepared = obj('run/fresh/input-recount.json')
        registration = obj('checks/registered.json')
        identity = obj('run/runner-identity.json')
        measured = obj('measured-driver-control/outcome.json')
        faults = obj('fault-controls.json')
        producer = obj('run/producer-complete.json')
        summary = obj('run/independent-final/summary.json')
        result = obj('final-results.json')
        pin = digest(archive.read('run/runner-identity.json'))
        count = 1894168
        require(pin==registration['producerIdentitySha256']==measured['producerIdentitySha256']==producer['identitySha256']
                and measured['correctFlatAndTemporal']==2 and measured['wrongDualArmBindingRejected']==1 and
                faults['status']=='VERIFIED' and faults['historicalNonmatchesRejected']==386 and
                faults['rejectedInjectedCorruptions']=={'flat':24,'temporal':25} and
                prepared['status']==summary['status']==result['status']=='VERIFIED' and
                prepared['rows']==summary['checkedOrderedNativeWitnesses']==producer['attemptedRows']==result['rows']==count
                and producer['completedShardStatusCounts']=={'MATCHED':count} and result['nonconforming']==0 and
                enrollment['nativeRunId']==producer['candidateRunId']==measured['nativeRunId']==result['nativeRunId'] and
                enrollment['jarSha256']==identity['engine']['jarSha256']==summary['measuredJarSha256'] and
                enrollment['commit']==identity['engine']['commit']==summary['measuredCommit'],'Output identity mismatch')
        for path, field in [('run/independent-final/summary.json','summarySha256'),('run/fresh/input-recount.json','inputRecountSha256'),
                            ('run/producer-complete.json','producerCompletionSha256')]:
            require(digest(archive.read(path))==result[field],'Unbound final receipt '+path)
        require(digest(archive.read('run/independent-final/shard-bindings.json'))==summary['shardBindingsSha256'],
                'Shard binding inventory differs')
        bindings={b['shard']:b['receiptSha256'] for b in obj('run/independent-final/shard-bindings.json')}
        windows=[]
        for name in files:
            m=SHARD.fullmatch(name)
            if m:
                raw=archive.read(name)
                rec=json.loads(raw)
                require(digest(raw)==bindings.pop(m[1]) and rec['shard']==m[1] and rec['identitySha256']==pin,
                        'Unbound worker timing '+name)
                windows.append((nanos(rec['startedAt']),nanos(rec['finishedAt']),rec['shard']))
        require(not bindings and len(windows)==producer['completedShards']==1059,'Missing shard timing receipts')
        first_shard, _, first_id=min(windows)
        _, last_shard, last_id=max(windows,key=lambda w:w[1])
        producer_end=nanos(producer['at'])
        require(first_worker<=first_shard<=last_shard<=producer_end<=event_times[5],'Invalid native replay boundary')
        anchors=['enrollment.json','events.jsonl','stage.json','fault-controls.json','checks/registered.json',
                 'run/fresh/input-recount.json','run/fresh/score-binding.json','measured-driver-control/outcome.json',
                 'run/runner-identity.json','run/producer-complete.json','run/independent-final/summary.json',
                 'run/independent-final/shard-bindings.json','final-results.json',
                 'timing-sources/systemd-start.json','timing-sources/systemd-end.json']
        return dict(schema='native-replay-measured-timing-v1',nativeRunId=result['nativeRunId'],
                    headlineRunId=result['headlineRunId'],commit=result['commit'],jarSha256=result['jarSha256'],
                    rows=count,shards=len(windows),unit=start['unit'],systemdInvocationId=end['invocationId'],
                    preflight=interval(service_start,first_worker),nativeReplay=interval(first_worker,producer_end),
                    postVerification=interval(producer_end,event_times[-1]),service=interval(service_start,service_end),
                    serviceMonotonicElapsedMicroseconds=end['endMonotonicMicroseconds']-end['startMonotonicMicroseconds'],
                    firstWorkerLog=first_log,firstShard=dict(shard=first_id,startedAt=utc(first_shard)),
                    lastShard=dict(shard=last_id,finishedAt=utc(last_shard)),finalVerificationAt=utc(event_times[-1]),
                    workerProcesses=len(worker_files),boundaries={
                      'nativeReplay':'Creation of the first worker launch log immediately before Java startup through the complete supervisor producer snapshot.',
                      'service':'Systemd main process start through exit, including input reconstruction, controls and post-run verification.'},
                    evidence={name:digest(archive.read(name)) for name in anchors},
                    evidenceArchive=dict(file=archive_path.name,bytes=archive_path.stat().st_size,
                                         sha256=digest(archive_path.read_bytes())))


def pack(run, output):
    output.mkdir(parents=True,exist_ok=True)
    summary = json.loads((run/'enrollment.json').read_bytes())
    files = {name:run/name for name in summary['controls']}
    names = ['enrollment.json','events.jsonl','stage.json','fault-controls.json','checks/registered.json',
             'run/runner-identity.json','run/runner-control.json','final-results.json','run/producer-complete.json',
             'run/independent-final/summary.json','run/independent-final/shard-bindings.json']
    paths = [*(run/p for p in names),*run.glob('*.log'),*(run/'run/fresh').glob('*.json'),
             *(run/'measured-driver-control').rglob('*'),*(run/'run/logs').glob('worker-*.log'),
             *(run/'run/results').glob('shard-*.receipt.json')]
    files.update({str(p.relative_to(run)):p for p in paths if p.is_file()})
    for name in ('systemd-start.json','systemd-end.json','capture_service_exit.py'):
        files['timing-sources/'+name]=run.parent/'timing-sources'/name
    archive_path=output/'timing-evidence.zip'
    with zipfile.ZipFile(archive_path,'x',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
        for name, src in sorted(files.items()):
            info=zipfile.ZipInfo(name)
            info.compress_type=zipfile.ZIP_DEFLATED
            archive.writestr(info,src.read_bytes())
    result=recount(archive_path)
    with (output/'timing.json').open('x') as file:
        json.dump(result,file,indent=2,sort_keys=True)
        file.write('\n')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    subs=parser.add_subparsers(dest='command',required=True)
    capture=subs.add_parser('pack')
    capture.add_argument('run',type=Path)
    capture.add_argument('output',type=Path)
    verify=subs.add_parser('verify')
    verify.add_argument('native',type=Path)
    args=parser.parse_args()
    if args.command=='pack':
        pack(args.run,args.output)
    else:
        receipt=json.loads((args.native/'timing.json').read_bytes())
        measured=recount(args.native/'timing-evidence.zip')
        require(measured==receipt,'Timing receipt differs from the actual source records')
        identity=args.native/'runner-identity.json'
        require(digest(identity.read_bytes())==measured['evidence']['run/runner-identity.json'],
                'Timing receipt belongs to different published measurements')
        print(json.dumps(dict(nativeReplay=measured['nativeReplay'],service=measured['service'],status='VERIFIED'),sort_keys=True))


if __name__=='__main__':
    main()
