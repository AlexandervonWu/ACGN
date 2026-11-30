"""Exercise the registered binary, flat/temporal commitment capture and deliberate numerical binding failure."""
import csv
import gzip
import itertools
import json
from pathlib import Path
import subprocess
import sys
import tempfile
from admit import ROOT,read,require,sha
sys.path.insert(0,str(ROOT/'checks'))
from native_commitment import check_programs,SerializedNumber
from verify_results import check_native


def run():
    work=ROOT/'run';cohort=work/'cohort';meta=read(cohort/'manifest.json');ident=read(work/'runner-identity.json')
    # Published v3.4 natural selectors. The fresh measured cohort provides current expectations for both.
    witnesses={0:('classroom_fol/both/Kg37MjZDPoxN9eFY3_inv1.als',0,'FLAT_ACTIONS'),31952:('classroom_fol/both/CmHAJ4BDWAgoyfKzt_inv15.als',94,'TEMPORAL_BLOCK_EFFECTS')}
    with (cohort/'reference-catalog.tsv').open() as stream:
        catalog={int(r['referenceId']):(r['source'],r['predicate']) for r in csv.DictReader(stream,delimiter='\t')}
    offset=0;selected=[]
    for shard in meta['shards']:
        for pos,(path,ref,kind) in witnesses.items():
            if not offset<=pos<offset+shard['rows']:continue
            with (cohort/shard['path']).open() as stream:cells=next(itertools.islice(stream,pos-offset,None)).rstrip('\n').split('\t')
            require(cells[1]==path and tuple(cells[4:6])==catalog[ref],'Smoke selector moved')
            selected.append((kind,cells))
        offset+=shard['rows']
        if len(selected)==2:break
    items=[(kind,cells.copy()) for kind,cells in selected]
    # A distinct measured Certified score must prevent an otherwise valid positive observation.
    items.append(('INJECTED_ARM_BINDING',selected[0][1][:8]+[str(int(selected[0][1][7])+1)]))
    out=ROOT/'measured-driver-control'
    if out.exists():
        prior=read(out/'outcome.json'); require(prior['producerIdentitySha256']==sha(work/'runner-identity.json'),'Foreign driver calibration');return
    with tempfile.TemporaryDirectory(dir=ROOT,prefix='native-control-') as temp:
        dest=Path(temp)/'control';dest.mkdir();(dest/'inflight').mkdir();(dest/'incidents').mkdir()
        plan=dest/'control.tsv';plan.write_text(''.join('\t'.join([*cells,str(i)])+'\n' for i,(kind,cells) in enumerate(items)))
        classpath=f'{work}/runner-classes:{work}/engine/candidate.jar:{work}/original-inputs/lib/*'
        command=['java','-Xms160m','-Xmx400m','-XX:+UseParallelGC','-XX:ParallelGCThreads=1','-XX:ActiveProcessorCount=1','-cp',classpath,'is.fivefivefive.CanDis.ExhaustiveNativeReplay',str(work/'original-inputs/classified-data'),str(dest),'2']
        proc=subprocess.run(command,input=f'control\t{plan}\t0\n',text=True,capture_output=True,check=True)
        require(json.loads(proc.stdout)['rows']==3,'Incomplete driver control')
        with (dest/'inflight/control.jsonl').open() as stream:rows=list(map(json.loads,stream))
        for row,(kind,cells) in zip(rows,items,strict=True):
            require(row['left']==cells[1] and row['right']==cells[4] and row['fastDistance']==int(cells[7]) and row['certifiedDistance']==int(cells[7]),'Control score/selector differs from fresh source')
            if kind=='INJECTED_ARM_BINDING':
                require(row['checked'] is False and not check_native(row,int(cells[7])) and row['expectedCertified']==int(cells[8]) and sha(dest/row['incidentPath'])==row['incidentSha256'],'Mismatched measured scores accepted')
                continue
            require(row['sequenceKind']==kind and row['checked'] is True and check_native(row,int(cells[7])),'Native flat/temporal control did not reconstruct')
            if kind=='TEMPORAL_BLOCK_EFFECTS':
                file=dest/'temporal-witnesses/control/1.json.gz';require(sha(file)==row['temporalWitnessSha256'],'Temporal witness lost')
                with gzip.open(file,'rt') as f:check_programs(json.load(f,parse_float=SerializedNumber),row)
        result=dict(status='VERIFIED',producerIdentitySha256=sha(work/'runner-identity.json'),measuredJarSha256=ident['engine']['jarSha256'],nativeRunId=ident['candidateRunId'],controls=[k for k,_ in items],correctFlatAndTemporal=2,wrongDualArmBindingRejected=1,controlRowsSha256=sha(dest/'inflight/control.jsonl'))
        (dest/'outcome.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n');dest.rename(out)
    print(json.dumps(result,sort_keys=True))

if __name__=='__main__':run()
