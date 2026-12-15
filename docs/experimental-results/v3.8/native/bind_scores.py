"""Build new source-bound jobs from the corrected ranking cohort. No prior aliases or scores."""
from collections import defaultdict
from pathlib import Path
import csv,gzip,hashlib,json,shutil,subprocess

def read(p):return json.loads(p.read_bytes())
def sha(p):
    with p.open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()
def require(ok,reason):
    if not ok:raise ValueError(reason)
def table(p,sep=','):
    with p.open(newline='') as f:yield from csv.DictReader(f,delimiter=sep)
def write(p,x):
    with p.open('x') as f:json.dump(x,f,indent=2,sort_keys=True);f.write('\n')
def lines(p):
    with gzip.open(p,'rt') as f:yield from map(json.loads,f)
def bind(repo,art,output):
    manifest=art/'run-manifest.json'
    m=read(manifest)
    require(m['status']=='complete' and not m['git']['dirty'],'Incomplete source')
    files={r['path']:r['sha256'] for r in m['artifacts']}
    def artifact(name):
        p=art/name
        require(sha(p)==files[name],'Unbound artifact '+name)
        return p
    report=read(artifact('ranking-score-parity/rank-score-parity.json'))
    ref_file=artifact('ranking-score-parity/references.jsonl.gz')
    ranks=artifact('ranking-score-parity/ranking-scores.jsonl.gz')
    index=artifact('alloy4fun-augmented/index.json')
    models=artifact('egraph_ablation/canonical/pairs.csv')
    exclusions=artifact('alloy4fun-augmented/ast_identical_cross_file_comparisons.csv')
    require(report['status']=='PASS' and report['runId']==m['runId'] and report['referencesSha256']==sha(ref_file)
            and report['rankingSha256']==sha(ranks) and report['referenceIndexSha256']==files['alloy4fun-augmented/index.json'],
            'Different score authority')
    output.mkdir();(output/'jobs').mkdir()
    src={};negative=set();corpus=repo/'classified-data'
    with (output/'source-catalog.tsv').open('x',newline='') as f:
        writer=csv.writer(f,delimiter='\t',lineterminator='\n')
        writer.writerow(['source','studentPredicate','oraclePredicate','status','sourceSha256','gitBlob'])
        for r in table(models):
            p=r['relativePath']; status=r['status']
            require(p not in src and r['success']=='true' and r['error']=='' and (corpus/p).resolve().is_relative_to(corpus),'Invalid measured file')
            content=(corpus/p).read_bytes()
            data=hashlib.sha256(content).hexdigest()
            blob=hashlib.sha1(b'blob '+str(len(content)).encode()+b'\0'+content).hexdigest()
            src[p]=(r['leftPredicate'],r['rightPredicate'],status,data)
            writer.writerow([p,*src[p],blob])
            if status!='CORRECT':negative.add(p)
    require(len(src)==61598 and len(negative)==42820,'Wrong source partition')
    refs={};aliases={};pool=defaultdict(set)
    with (output/'reference-catalog.tsv').open('x',newline='') as f:
        writer=csv.writer(f,delimiter='\t',lineterminator='\n')
        writer.writerow(['referenceId','questionSet','invariantId','name','kind','source','predicate','sourceSha256'])
        for r in lines(ref_file):
            i=r['id'];q=tuple(r['group']);p=r['source'];name=r['name'];kind=r['kind']
            l,b,st,h=src[p]
            op=b if kind=='oracle' else l
            require(i==len(refs) and (q,name) not in aliases and h==r['sha'] and q==(p.split('/')[0],l)
                    and op==r['operator'] and (st=='CORRECT' or kind=='oracle'),'Changed selector '+name)
            refs[i]=(p,op,h);aliases[q,name]=i;pool[q].add(i)
            writer.writerow([i,*q,name,kind,p,op,h])
    require(len(refs)==report['references'] and len(pool)==report['pools'] and len(set(refs.values()))==len(refs),'Wrong current references')
    skip=defaultdict(set)
    for r in table(exclusions):
        p=r['incorrectPath'];q=r['questionSet'],r['invariantId']
        i=aliases[q,r['referenceName']]
        require(p in negative and refs[i][0]==r['referenceSource'] and i not in skip[p],'Bad excluded selector')
        skip[p].add(i)
    excluded=[dict(source=p,referenceId=i) for p in sorted(skip) for i in sorted(skip[p])]
    require(len(excluded)==report['astIdenticalExclusions'],'Wrong exclusion tally')
    write(output/'ast-identical-exclusions.json',excluded)
    catalog={n:sha(output/n) for n in ('source-catalog.tsv','reference-catalog.tsv','ast-identical-exclusions.json')}
    max_rows=2048;combined=hashlib.sha256();shards=[];total=0
    group=None;block=[];costs=[];enrolled=set();samples=[]
    def flush():
        if not block:return
        name=f'shard-{len(shards):04d}'; path='jobs/'+name+'.tsv'
        blob=b''.join(block)
        with (output/path).open('xb') as f:f.write(blob)
        shards.append(dict(id=name,path=path,pool=group,rows=len(costs),submissions=len(block),
                           expectedScoreSum=sum(costs),expectedScoreMax=max(costs),sha256=hashlib.sha256(blob).hexdigest()))
        combined.update(blob);block.clear();costs.clear()
    scores=output/'fresh-ranking-scores.jsonl.gz'
    # Keep complete submissions contiguous and each shard within one invariant pool.
    # Group before writing. The headline ranking may be in source rather than pool order.
    from array import array
    grouped=defaultdict(dict)
    for p,ids,fast,cert in lines(ranks):
        q=p.split('/')[0],src[p][0]
        require(p in negative and p not in enrolled and ids==sorted(pool[q]-skip[p]) and len(ids)==len(fast) and
                fast==cert and min(fast)>0 and all(type(n) is int for n in fast+cert),'Invalid scalar input '+p)
        grouped[q][p]=(array('I',ids),array('I',fast),array('I',cert))
        enrolled.add(p)
    require(enrolled==negative,'Missing directed source')
    with scores.open('xb') as f,gzip.GzipFile(filename='',fileobj=f,mode='wb',mtime=0) as out:
        for q in sorted(grouped):
            group=q
            for p,(ids,fast,cert) in sorted(grouped[q].items()):
                if len(costs)+len(ids)>max_rows:flush()
                out.write((json.dumps([p,list(ids),list(fast),list(cert)],separators=(',',':'))+'\n').encode())
                rows=[]
                for i,score in zip(ids,fast,strict=True):
                    rows.append(('\t'.join(('paid',p,src[p][0],src[p][3],*refs[i],str(score)))+'\n').encode())
                    costs.append(score)
                block.append(b''.join(rows));total+=len(ids)
            flush()
    require(total==report['referenceScores']==sum(s['rows'] for s in shards),'Wrong native denominator')
    tree=subprocess.check_output(['git','-C',repo,'rev-parse','HEAD:classified-data'],text=True).strip()
    data=dict(fileCount=m['dataset']['fileCount'],sha256=m['dataset']['sha256'],bytes=m['dataset']['byteCount'],gitTree=tree)
    shared=dict(submissions=len(enrolled),references=len(refs),pools=len(pool),rows=total,jarSha256=m['experimentJar']['sha256'],
                combinedInputsSha256=combined.hexdigest(),astIdenticalExclusions=len(excluded))
    jobs=dict(schema='acgn-current-ranking-inputs-v1',**shared,selectedSourceFiles=len(src),dataset=data,maxShardRows=max_rows,
              shards=shards,releaseCommit=m['git']['commit'],measuredCommit=m['git']['commit'],measuredRunId=m['runId'],
              supportingFiles=catalog,publishedScoreFile=scores.name,publishedScoreSha256=sha(scores))
    write(output/'manifest.json',jobs)
    binding=dict(schema='acgn-current-ranking-score-binding-v1',status='VERIFIED',**shared,runId=m['runId'],commit=m['git']['commit'],
                 manifestSha256=sha(manifest),rawAugmenterSha256=report['referenceIndexSha256'],sourceCatalogSha256=catalog['source-catalog.tsv'],
                 referenceCatalogSha256=catalog['reference-catalog.tsv'],datasetSha256=data['sha256'],datasetTree=tree,
                 sourceFilesRehashedPerCopy=len(src),shards=len(shards),bothArmNumericDisagreements=0,zeroScoreRows=0,
                 freshScoresSha256=sha(scores),headlineScoresSha256=sha(ranks),referenceInventorySha256=sha(ref_file),
                 checkerSha256=sha(Path(__file__)))
    write(output/'score-binding.json',binding)
    return binding
