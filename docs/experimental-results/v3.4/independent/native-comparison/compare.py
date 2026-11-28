"""Compare literal ordered commitments across releases after each within-run check passes."""
import argparse,csv,gzip,hashlib,itertools,json,tempfile
from collections import Counter
from pathlib import Path
CSV=('submission','predicate','sourceSha256','referenceId','reference','referencePredicate','referenceSha256','score','priorMode','priorLength','priorSha256','freshMode','freshLength','freshSha256','priorVerifiedLocalOccurrenceEndpoint','classification')
PRIOR='257e07ff3657328ad05a93410b0a6f921fc11cd4652a5d94ee955aa904d64b38'
def require(x,m):
    if not x:raise ValueError(m)
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1048576),b''):h.update(b)
    return h.hexdigest()
def zr(f):
    with gzip.open(f,'rt') as st:yield from map(json.loads,st)
def rows(root,summary):
    for n,ch in enumerate(summary['chunks']):
        p=root/ch['path'];require(p.name==f'native-ranking-{n:03d}.jsonl.gz' and sha(p)==ch['sha256'],'Changed archive chunk')
        k=0
        for s,gg in zr(p):
            for e in gg:
                k+=1;yield (s,e[0]),e[1:]
        require(k==ch['rows'],'Wrong chunk size')
def main(repo,after,destination):
    exp=repo/'docs/experimental-results';hist=exp/'historical-retention';old=exp/'exhaustive-ranking-replay';prior=old/'repaired'
    oj=json.loads((prior/'summary.json').read_bytes());nj=json.loads((after/'summary.json').read_bytes());require(sha(prior/'summary.json')==PRIOR and oj['status']==nj['status']=='VERIFIED' and oj['checkedOrderedNativeWitnesses']==nj['checkedOrderedNativeWitnesses']==1894168,'Cohort incomplete or foreign')
    require(nj['measuredCommit']=='9fadcfbc974813d947cd1a4991b407d6d638116e' and nj['sourceRunId']=='b9346c8a-e9f1-49b6-a752-4cf87d686533' and nj['candidateRunId']=='6429ed50-05e8-488b-a460-413a204b237e','Wrong v3.4 native cohort')
    refs={x['id']:x for x in zr(exp/'2026-11-25/references.jsonl.gz')};preds={x['path']:x['left'] for x in zr(hist/'paired-comparisons.jsonl.gz')}
    scores={s:dict(zip(ids,fs)) for s,ids,fs,cs in zr(hist/'ranking-scores.jsonl.gz') if fs==cs}
    template={}
    with (old/'previously-matched-program-changes.csv').open(newline='') as s:
        for i,r in enumerate(csv.DictReader(s)): template[i]=(r['submission'],int(r['referenceId']))
    localrows=zr(old/'temporal-program-replay/archived-lineages.jsonl.gz');local={template[int(r['index'])]:r['side'] for r in localrows if r['edition']=='repaired'}
    require(len(local)==196,'Changed historical scope')
    sums=Counter();raw=Counter();total=0;detail=destination/'differences.csv';hashed={}
    with detail.open('w',newline='') as out:
        cw=csv.writer(out,lineterminator='\n');cw.writerow(CSV)
        for a,b in itertools.zip_longest(rows(prior,oj),rows(after,nj)):
            require(a and b and a[0]==b[0],'Missing or reordered native source selection')
            key,v=a;w=b[1];s,i=key;score=scores[s][i];require(len(v)==len(w)==3 and min(v[1],w[1])>=0,'Unchecked archived commitment')
            total+=1
            if v==w:sums['identical']+=1;continue
            if v[0]!=w[0]:reason='comparison mode differs'
            elif v[1]!=w[1]:reason='program length differs'
            elif v[0]=='F':reason='flat native actions hash differs'
            elif key in local:reason='temporal digest differs on historical local-occurrence selection'
            else:reason='temporal digest differs outside historical local-occurrence selections'
            raw[reason]+=1;sums['rawDifferent']+=1
            rr=refs[i];hashed.setdefault(s,sha(repo/'classified-data'/s))
            cw.writerow((s,preds[s],hashed[s],i,rr['source'],rr['operator'],rr['sha'],score,*v,*w,local.get(key,''),reason))
    require(total==1894168 and sum(sums.values())==total,'Incomplete native cross-run join')
    return dict(status='VERIFIED_SOURCE_BINDING',rows=total,rawOrderedEqual=sums['identical'],rawOrderedDifferent=sums['rawDifferent'],differencesByCategory=dict(raw),priorSummarySha256=PRIOR,freshSummarySha256=sha(after/'summary.json'),differenceRowsSha256=sha(detail),priorProvenLocalOccurrenceSelections=196,freshWithinRunMatched=nj['checkedOrderedNativeWitnesses'],nativeRunId=nj['candidateRunId'],scope='Literal across-run program hashes are compared here. Explaining a difference requires its own native evidence.')
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('repo',type=Path);a.add_argument('archive',type=Path);a.add_argument('output',type=Path);v=a.parse_args()
    with tempfile.TemporaryDirectory(dir=v.output) as tmp:
        d=Path(tmp);r=main(v.repo.resolve(),v.archive.resolve(),d);p=d/'summary.json';p.write_text(json.dumps(r,indent=2,sort_keys=True)+'\n')
        for name in ('differences.csv','summary.json'):(d/name).replace(v.output/name)
