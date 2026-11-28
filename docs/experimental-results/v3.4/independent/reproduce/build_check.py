"""Compile the frozen Java tree twice and compare all measured public and synthetic classfile payloads."""
import argparse, hashlib, io, json, os, subprocess, tarfile, tempfile
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZipInfo

D = Path(__file__).resolve().parent
Q = D.parent
REPO = Q/'source'
COMMIT='9fadcfbc974813d947cd1a4991b407d6d638116e'
EARLIER='177500afd23b74d3d3695b9c38fb6ad0c0709838'
HIST=Q.parent/'all-ranking-traces-zHOYRIEP/candidates/final-177500afd23b-d89d3e0a/engine/candidate.jar'
HASH='79e63cd786f7da185185a078ffd7979c036b8034abd1643b5797ae8dd1613bdd'
def check(v,detail):
    if not v:raise ValueError(detail)
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def write(p,record):
    temp=p.with_suffix('.tmp');temp.write_text(json.dumps(record,sort_keys=True,indent=2)+'\n');temp.replace(p)
def classjar(p):
    with ZipFile(p) as z:
        members=[o for o in z.infolist() if o.filename.endswith('.class')];result={o.filename:sha(z.read(o)) for o in members}
        check(len(result)==len(members),'Duplicate Java classfile entry');return result
def tree(p,glob):return {str(q.relative_to(p)):sha(q.read_bytes()) for q in sorted(p.rglob(glob))}
def git(*args):return subprocess.check_output(['git','-C',str(REPO),*args])
def dump(j):return sha(json.dumps(j,sort_keys=True,separators=(',',':')).encode())
def compile_one(run):
    run.mkdir(exist_ok=False)
    content=git('archive',COMMIT,'src','lib')
    with tarfile.open(fileobj=io.BytesIO(content)) as tar:
        for entry in tar:
            check(entry.name.startswith(('src','lib')) and '..' not in Path(entry.name).parts,'Unexpected Git path')
            target=run/entry.name
            if entry.isdir():target.mkdir(parents=True,exist_ok=True)
            else:
                check(entry.isfile(),'Unexpected Git archive member')
                target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(tar.extractfile(entry).read())
    out=run/'classes';out.mkdir()
    srcs=sorted((run/'src').rglob('*.java'))
    with (run/'javac.log').open('wb') as f:
        subprocess.run(['nice','-n','12','javac','-J-Xmx1000m','-J-XX:ActiveProcessorCount=2','--release','17','-encoding','UTF-8','-cp',str(run/'lib/*'),'-d',str(out),*map(str,srcs)],check=True,stdout=f,stderr=subprocess.STDOUT)
    with ZipFile(run/'class-payload.jar','w',compression=ZIP_DEFLATED) as z:
        for p in sorted(out.rglob('*.class')):
            ent=ZipInfo(str(p.relative_to(out)),date_time=(1980,1,1,0,0,0));ent.compress_type=ZIP_DEFLATED;z.writestr(ent,p.read_bytes())
    return dict(classes=tree(out,'*.class'),libraries=tree(run/'lib','*.jar'),sourceSha256=tree(run/'src','*.java'),deterministicClassPayloadSha256=sha((run/'class-payload.jar').read_bytes()),gitArchiveSha256=sha(content))
def main(initial):
    check(git('rev-parse','HEAD').decode().strip()==COMMIT and git('status','--porcelain','--untracked-files=all')==b'','Frozen checkout changed')
    previous=read(REPO/'docs/experimental-results/exhaustive-ranking-replay/receipts/repaired/runner-identity.json')
    check(previous['engine']['commit']==EARLIER and previous['engine']['jarSha256']==HASH==sha(HIST.read_bytes()),'Historical measured JAR differs')
    if initial:
        a=compile_one(D/'build-a');b=compile_one(D/'build-b')
        check(a==b,'Two independent clean builds differ')
        write(D/'build-inventory.json',a)
        source_diff=git('diff','--name-only',EARLIER,COMMIT,'--','src','lib').decode().splitlines()
        allowed=['lib/README.md','src/is/fivefivefive/ACGN/learn/RewarderConcurrencyTest.java','src/is/fivefivefive/CanDis/core/FastLocalPaidScopeTest.java','src/is/fivefivefive/CanDis/core/RetainedPaidCompletionTest.java','src/kodkod/engine/fol2sat/NestedSet.java']
        check(source_diff==allowed,'Runtime source beyond test controls changed')
        older=classjar(HIST);new=a['classes']
        changed={n:[older.get(n),new.get(n)] for n in sorted(older.keys()|new.keys()) if older.get(n)!=new.get(n)}
        test_owners=[p[4:-5] for p in allowed if p.endswith('Test.java')]
        production={k:v for k,v in changed.items() if not any(k==owner+'.class' or k.startswith(owner+'$') for owner in test_owners)}
        check(set(production)=={'kodkod/engine/fol2sat/NestedSet.class'},'Unexpected production class change')
        with ZipFile(REPO/'lib/alloy.jar') as z: library_original=sha(z.read('kodkod/engine/fol2sat/NestedSet.class'))
        check(sha((REPO/'src/kodkod/engine/fol2sat/NestedSet.java').read_bytes()) == a['sourceSha256']['kodkod/engine/fol2sat/NestedSet.java'],'Overlay source differs')
        libs={p.split('/')[-1]:h for p,h in previous['files'].items() if p.startswith('original-inputs/lib/')}
        check(libs==a['libraries'],'Historical runtime dependencies changed')
        result=dict(status='VERIFIED',git=COMMIT,priorMeasuredCommit=EARLIER,priorMeasuredJar=HASH,cleanBuilds=2,sourceFiles=len(a['sourceSha256']),classes=len(new),priorClasses=len(older),runtimeLibraries=len(libs),twoClassPayloadsSha256=a['deterministicClassPayloadSha256'],classInventorySha256=dump(a['classes']),unchangedClasses=len(set(new)&set(older))-sum(k in older and k in new for k in changed),changedTestOnlyClasses={k:v for k,v in changed.items() if k not in production},productionDifferences={k:[library_original,v[1]] for k,v in production.items()},runtimeLibrariesMatch=True,allUnchangedProductionClassesMatch=True,controlledGitDiff=source_diff,compiler=subprocess.check_output(['javac','-version'],text=True).strip())
        write(D/'two-clean-builds.json',result);print(json.dumps({k:v for k,v in result.items() if k!='changedTestOnlyClasses'}))
    else:
        clean=read(D/'build-inventory.json');r=Q/'run/artifacts';j=r/'build/acgn-experiments.jar';s=r/'slot-typing-synthetic';manifest=read(r/'run-manifest.json');sman=read(s/'manifest.json')
        check(manifest['git']=={'dirty':False,'commit':COMMIT} and sman['gitSha']==COMMIT,'Measured source revision differs')
        check(manifest['experimentJar']['sha256']==sha(j.read_bytes()),'Measured Jar receipt changed')
        payload=classjar(j); syn=tree(s/'classes','*.class')
        check(payload==syn==clean['classes'],'Measured natural and synthetic Java runtime diverges from two clean builds')
        check(clean['libraries']==sman['libraryHashes']==tree(s/'lib','*.jar')==tree(REPO/'lib','*.jar'),'Measured synthetic or natural dependency changed')
        check(sman['sourceHashes']=={'src/'+f:h for f,h in clean['sourceSha256'].items()},'Synthetic source hashes differ')
        result=dict(status='VERIFIED',commit=COMMIT,jarSha256=sha(j.read_bytes()),classInventorySha256=dump(payload),classes=len(payload),syntheticClassInventorySha256=dump(syn),cleanComparison=sha((D/'two-clean-builds.json').read_bytes()),priorMeasuredJar=HASH,allProductionClassBytesExceptNestedSetAndRuntimeLibrariesMatch=True)
        write(D/'measured-builds.json',result);print(json.dumps(result))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--clean-builds',action='store_true');main(p.parse_args().clean_builds)
