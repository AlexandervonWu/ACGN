"""Compare both complete native archives, with source-bound reconstruction for process-local temporal identifiers."""
import argparse
from collections import Counter
import csv
import gzip
import hashlib
import itertools
import json
from pathlib import Path
import sys
import zipfile
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'checks'))
from verify_inputs import check,sha,jsonfile
from occurrences import project,offset_between,archived_label_reconstruction,digest


def entries(directory):
    info=jsonfile(directory/'summary.json')
    check(info['complete'] and info['rows']==1_894_168 and info['submissions']==42_386,'Input archive incomplete')
    for chunk in info['chunks']:
        path=directory/chunk['path'];check(sha(path)==chunk['sha256'],'Changed native compact chunk')
        nr=0;subs=0
        with gzip.open(path,'rt') as stream:
            for name,edges in map(json.loads,stream):
                subs+=1;nr+=len(edges)
                for edge in edges:yield name,edge
        check((nr,subs)==(chunk['rows'],chunk['submissions']),'Unexpected native chunk dimensions')


def compare(run,prior,out):
    new=run/'independent-final';old=prior/'run/independent-final';cohort=run/'cohort'
    check(sha(old/'summary.json')=='0ad52d05cea4b67861f93c8b977f01faf07225691219f5bbcee06a3f89417f8f','Wrong v3.4 native archive')
    scope=prior/'temporal-analysis/verified-temporal';info=jsonfile(scope/'summary.json')
    check(info['freshSummarySha256']==sha(old/'summary.json') and sha(scope/'offsets.json')==info['offsetRecordsSha256'] and sha(scope/'fresh-cold-receipts.zip')==info['freshColdReceiptsSha256'],'Unbound v3.4 temporal occurrence authority')
    with (HERE/'historical-program-rows.csv').open() as f: old_table=list(csv.DictReader(f))
    selected={}
    for rec in jsonfile(scope/'offsets.json'):
        row=old_table[rec['index']];selected[row['submission'],int(row['referenceId'])]=rec,row
    check(len(selected)==196,'Incorrect previous occurrence population')
    counts=Counter();total=0
    out.mkdir()
    def jobs():
        for shard in jsonfile(cohort/'manifest.json')['shards']:
            with (cohort/shard['path']).open() as stream:
                for i,line in enumerate(stream):yield shard['id'],i,line.rstrip('\n').split('\t')
    with zipfile.ZipFile(scope/'fresh-cold-receipts.zip') as receipts,(out/'differences.jsonl').open('x') as changed:
        for old_row,new_row,job in itertools.zip_longest(entries(old),entries(new),jobs()):
            check(old_row is not None and new_row is not None and job is not None,'Different complete denominators')
            source,a=old_row;target,b=new_row;shard,i,cells=job
            check(source==target==cells[1] and a[0]==b[0],'Different ordered reference or submission')
            total+=1
            if a==b:counts['literalSame']+=1;continue
            result=dict(submission=source,referenceId=a[0],shard=shard,ordinal=i,prior=a,current=b)
            if a[1]==b[1]=='T' and a[2]==b[2] and (source,a[0]) in selected:
                rec,row=selected[source,a[0]];check(a[3]==rec['archivedProgramSha256'] and row['sourceSha256']==cells[3] and row['referenceSha256']==cells[6] and row['referencePredicate']==cells[5] and row['sourcePredicate']==cells[2],'Wrong temporal selectors')
                prior_raw=receipts.read(f"{rec['index']:03d}.json")
                check(hashlib.sha256(prior_raw).hexdigest()==rec['sourceCaptureSha256'],'Changed v3.4 cold receipt')
                current_capture=run/'results/temporal-witnesses'/shard/(str(i)+'.json.gz')
                with gzip.open(current_capture,'rb') as f: current_raw=f.read()
                try:
                    prior_obj=project(prior_raw,int(cells[7]),a[2]);new_obj=project(current_raw,int(cells[7]),b[2]);offset=offset_between(prior_obj,new_obj)
                    check(digest(new_obj['program'])==b[3] and digest(archived_label_reconstruction(new_obj['program'],rec['offset']-offset))==a[3],'Historical/current commitment reconstruction failed')
                    result.update(kind='verifiedOccurrenceTranslation',fromNewToV34=rec['offset']-offset,currentReceiptSha256=sha(current_capture))
                except (ValueError,KeyError,TypeError) as error:
                    result.update(kind='differentTemporalProgram',reason=str(error))
            elif a[1]==b[1]=='T':result['kind']='differentTemporalCommitment'
            elif a[1]==b[1]=='F':result['kind']='differentFlatProgram'
            elif b[1]=='!':result['kind']='newNonconforming'
            else:result['kind']='changedNativeModeOrOutcome'
            counts[result['kind']]+=1;print(json.dumps(result,separators=(',',':')),file=changed)
    check(total==sum(counts.values())==1_894_168,'Incomplete comparison')
    summary=dict(rows=total,submissions=42386,identicalSelectors=total,counts=dict(counts),differencesSha256=sha(out/'differences.jsonl'),priorSummarySha256=sha(old/'summary.json'),freshSummarySha256=sha(new/'summary.json'),currentJarSha256=jsonfile(new/'summary.json')['measuredJarSha256'])
    (out/'summary.json').write_text(json.dumps(summary,sort_keys=True,indent=2)+'\n');print(json.dumps(summary,sort_keys=True))

if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__)
    for arg in ('run','prior','output'):a.add_argument(arg,type=Path)
    opt=a.parse_args();compare(opt.run,opt.prior,opt.output)
