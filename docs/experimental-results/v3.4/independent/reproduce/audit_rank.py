"""Bind a fresh full-ranking scalar ledger to original source selectors, bytes and historical native programs."""
import argparse
from array import array
from collections import Counter
import gzip, hashlib, importlib.util, json, subprocess, sys
from pathlib import Path

ARCHIVE_COMMIT='177500afd23b74d3d3695b9c38fb6ad0c0709838'
TREE='7c70211db739ab913d78b030d11d90b58c57df6c'
CORPUS='d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689'
ANCHORS={'references':'a135caa38f3c6720fb5c00581fe4a72808068081c6e2a2d7b4f4e44ed3e51524','paired':'dc99a6ef526998e865c3c1bddd274088aa30faad86e165deaa528f602184bf0c','scores':'5ca73249a44b97f9290a4bd12923802c808fddbf168564daaf8c04d373b14778'}
def require(cond,text):
    if not cond:raise ValueError(text)
def sha(p):
    with p.open('rb') as f:
        digest=hashlib.sha256()
        for chunk in iter(lambda:f.read(1048576),b''):digest.update(chunk)
        return digest.hexdigest()
def put(digest,*values):
    digest.update(json.dumps(values,ensure_ascii=True,separators=(',',':')).encode()+b'\n')
def jsonrows(p):
    with gzip.open(p,'rt') as f: yield from map(json.loads,f)
def write(p,obj):
    temp=p.with_suffix('.new');temp.write_text(json.dumps(obj,sort_keys=True,indent=2)+'\n');temp.replace(p)
def dataset(repo,manifest):
    git=lambda *args:subprocess.check_output(['git','-C',repo,*args])
    commit=manifest['git']['commit']
    require(git('rev-parse',commit+':classified-data').decode().strip()==git('rev-parse',ARCHIVE_COMMIT+':classified-data').decode().strip()==TREE,'Dataset Git tree changed')
    entries=[row.split(b'\t',1) for row in git('ls-tree','-r','-z',TREE).rstrip(b'\0').split(b'\0')]
    hashes={};digest=hashlib.sha256();total=0;paths=set()
    for desc,raw in entries:
        mode,kind,blob=desc.split();relative=raw.decode();require(mode==b'100644' and kind==b'blob' and relative not in paths,'Non-unique source');paths.add(relative)
        data=(repo/'classified-data'/relative).read_bytes()
        require(hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()==blob.decode(),'Changed source '+relative)
        hashes[relative]=hashlib.sha256(data).hexdigest();total+=len(data)
    # Match publication_manifest.py's Path ordering of the actual filesystem tree.
    files=sorted(p for p in (repo/'classified-data').rglob('*.als') if p.is_file())
    require({p.relative_to(repo/'classified-data').as_posix() for p in files}==paths,'Untracked or missing corpus source')
    for p in files:
        rel=p.relative_to(repo/'classified-data').as_posix();digest.update(rel.encode()+b'\0'+p.read_bytes()+b'\xff')
    require((digest.hexdigest(),total,len(hashes))==(CORPUS,30141317,66080),'Incorrect dataset fingerprint')
    require(all(manifest['dataset'][k]==v for k,v in dict(sha256=CORPUS,byteCount=total,fileCount=len(hashes)).items()),'Fresh manifest dataset identity differs')
    return hashes
def run(repo,art):
    manifest=json.loads((art/'run-manifest.json').read_bytes())
    hashes=dataset(repo,manifest)
    result=repo/'docs/experimental-results'; hist=result/'historical-retention'; archive=result/'exhaustive-ranking-replay/repaired'
    p={'references':result/'2026-11-25/references.jsonl.gz','paired':hist/'paired-comparisons.jsonl.gz','scores':hist/'ranking-scores.jsonl.gz'}
    require({k:sha(v) for k,v in p.items()}==ANCHORS,'Published inputs do not match independent SHA-256 anchors')
    spec=importlib.util.spec_from_file_location('floor',repo/'scripts/verify_historical_pair_coverage.py');floor=importlib.util.module_from_spec(spec);spec.loader.exec_module(floor)
    sys.path.insert(0,str(archive.parent/'reproduce'))
    from compare_censuses import open_archive,program
    summary,incidents=open_archive(archive);require(summary['status']=='VERIFIED' and not incidents and summary['checkedOrderedNativeWitnesses']==1894168,'Incomplete historical native evidence')
    refs={};numbers={}
    for r in jsonrows(p['references']):
        id=r['id'];source,op=r['source'],r['operator'];key=(*r['group'],source,op)
        require(id not in refs and key not in numbers and hashes[source]==r['sha'],'Reference source/selector changed')
        refs[id]=r;numbers[key]=id
    selectors={r['path']:r['left'] for r in jsonrows(p['paired']) if r['status']!='CORRECT'}
    scores={}
    for path,ids,oldFast,oldCert in jsonrows(p['scores']):
        require(path not in scores and ids==sorted(set(ids)) and len(ids)==len(oldFast) and oldFast==oldCert and all(type(x) is int and x>0 for x in oldFast),'Malformed recorded score: '+path)
        scores[path]=(array('H',ids),array('I',oldFast))
    require(len(refs)==4496 and len(selectors)==42386 and scores.keys()==selectors.keys(),'Historical selections incomplete')
    seen=set();numeric=0;renamed=0;joined=hashlib.sha256()
    index=art/'alloy4fun-augmented/index.json'
    for r in floor.batch_rows(index,'incorrectNearest'):
        path,inv=r['relativePath'],r['invariantId'];require(path in selectors and path not in seen and (selectors[path],path.split('/')[0])==(r['leftPredicate'],r['questionSet']),'Foreign/repeated ranking source '+path);seen.add(path)
        expected=dict(zip(*scores[path]))
        for field in ('legacyCanonicalRanking','canonicalRanking'):
            obs={}
            for candidate in r[field]:
                op=floor.source_endpoint(inv,(candidate['referenceSource'],candidate['referenceName']))[1]
                id=numbers[r['questionSet'],inv,candidate['referenceSource'],op]
                require(id not in obs and candidate['referenceKind']==refs[id]['kind'],'Malformed reference on '+path)
                value=candidate['distance'];require(type(value) is int and value>0,'Unpaid ranking '+path)
                obs[id]=value;renamed+=candidate['referenceName']!=refs[id]['name']
            require(obs==expected,field+' score/source drift for '+path)
        numeric+=len(expected)
    require(seen==set(scores) and numeric==1894168,'Fresh rank rows incomplete')
    modes=Counter();counts=Counter();seen.clear();aggregate=0
    for number,part in enumerate(summary['chunks']):
        f=archive/part['path'];require(f.name==f'native-ranking-{number:03d}.jsonl.gz' and sha(f)==part['sha256'],'Native chunk changed')
        inpart=0
        for path,group in jsonrows(f):
            require(path in scores and path not in seen,'Repeated/foreign native source '+path);seen.add(path)
            keys,values=scores[path];require([e[0] for e in group]==list(keys),'Native reference cohort changed '+path)
            for entry,value in zip(group,values):
                id=entry[0];mode,count,digest=program(entry,None,'certified');require(count>=0,'Negative program length')
                rr=refs[id];put(joined,path,selectors[path],hashes[path],id,rr['source'],rr['operator'],rr['sha'],value,mode,count,digest)
                inpart+=1;aggregate+=value;modes[mode]+=1;counts[mode]+=count
        require(inpart==part['rows'],'Native chunk denominator differs')
    require(seen==set(scores) and sum(modes.values())==numeric and modes['T']==26673,'Native census incomplete')
    return dict(status='VERIFIED',freshCommit=manifest['git']['commit'],freshRunId=manifest['runId'],freshJarSha256=manifest['experimentJar']['sha256'],datasetSha256=CORPUS,datasetTree=TREE,allSourcesRehashed=len(hashes),references=len(refs),submissions=len(scores),freshBothArmPositiveNumericComparisons=numeric,sourcePredicateDistanceOrIdentityChanges=0,regeneratedReferenceAliasDifferencesBothArms=renamed,sumOfPositiveDistances=aggregate,historicalNativeCommit=ARCHIVE_COMMIT,historicalNativeRunId=summary['candidateRunId'],historicalNativePerSourcePrograms=dict(modes),historicalOperationCounts=dict(counts),sourceSelectionScoreProgramBindingSha256=joined.hexdigest(),historicalNativeSummarySha256=sha(archive/'summary.json'),archivedSourceTableHashes=ANCHORS,rawAugmenterBytesSha256=sha(index),freshNativeFullRankingReplayedByThisAudit=False)
if __name__=='__main__':
    a=argparse.ArgumentParser(description=__doc__);a.add_argument('repo',type=Path);a.add_argument('artifacts',type=Path);a.add_argument('output',type=Path)
    args=a.parse_args();write(args.output,run(args.repo.resolve(),args.artifacts.resolve()))
