"""Build the reference catalog from this run and check every enrolled directed ranking."""
from collections import Counter, defaultdict
from contextlib import contextmanager
import csv, gzip, hashlib, json, sys
from pathlib import Path

STATUSES={'correct':'CORRECT','over':'OVERCONSTRAINED','under':'UNDERCONSTRAINED','both':'BOTH'}
VERSION='fixed-command-source-v2-predicate-rules'
def check(ok,msg):
    if not ok:raise ValueError(msg)

def sha(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()

def load(path):return json.loads(path.read_bytes())

def table(path):
    with path.open(newline='') as stream:yield from csv.DictReader(stream)

def rows(path,section):
    with path.open() as f:
        for line in f:
            if line.strip()==f'"{section}": [': break
        else:raise ValueError('Missing '+section)
        for line in f:
            if line.strip() in (']','],'):return
            check(line.strip()=='{','Malformed output '+section)
            parts=[line]
            for line in f:
                parts.append(line)
                if line.startswith('    }'):break
            yield json.loads(''.join(parts).strip().rstrip(','))
    raise ValueError('Truncated '+section)

@contextmanager
def writer(path):
    with path.open('xb') as raw,gzip.GzipFile(filename='',fileobj=raw,mode='wb',mtime=0) as f:
        yield lambda x:f.write((json.dumps(x,separators=(',',':'),sort_keys=True)+'\n').encode())

def main(repo,art,out):
    dataset=repo/'classified-data'
    changes=list(table(repo/'docs/predicate-rules/reclassified.csv'))
    moved={r['new_path'] for r in changes}
    check(len(moved)==len(changes)==434,'Wrong number of reclassifications')
    with gzip.open(repo/'docs/predicate-rules/development.csv.gz','rt') as dev:
        originally_accepted={r['path'] for r in csv.DictReader(dev) if not r['counterexample_scope']}
    scoped={r['new_path'] for r in changes if r['old_path'] in originally_accepted}
    check(len(scoped)==303,'Missing counterexample or scoped witness')
    batch=art/'distance_results/diagnostic-operations-distances.json'
    aug=art/'alloy4fun-augmented'
    index=aug/'index.json'
    manifest=load(art/'run-manifest.json')
    students={};negative=set();pop=Counter()
    for r in rows(batch,'results'):
        p=r['relativePath']; sec,bin_,filename=p.split('/')
        status=STATUSES[bin_]
        check((dataset/p).is_file() and status==r['statusFolder'] and p not in students and r['success'] is True
              and r['nativeOperationStatus']=='MATCHED' and r['nativeOperationReason']=='CHECKED_NATIVE_ACTIONS_EQUAL','Bad student '+p)
        left,right=r['leftPredicate'],r['rightPredicate']
        students[p]=(sec,left,right,status)
        pop[(sec,left,status=='CORRECT')]+=1
        n=r['distance']
        check(type(n) is int and n==r['legacyCanonicalDistance'] and n>=0,'Student score mismatch '+p)
        d,=r['commandComparisons']
        hit=d['basis']=='FIXED_COMMAND_RULE'
        check(d['comparisonVersion']==VERSION and hit==bool(d['rules']) and d['native']==('UNSAT' if hit else 'NOT_RUN')
              and d['equivalent'] is (hit or n==0) and d['comparisonDistance']==(0 if hit else n),'Bad decision '+p)
        if status!='CORRECT':
            check(n>0 and hit==(p in scoped),'Incorrect structural zero or changed scoped outcome '+p)
            negative.add(p)
    skipped=[r['relativePath'] for r in table(aug/'ast_identical_predicate_pairs.csv')]
    check(len(students)==61598 and len(negative)==42820 and moved<=negative and len(skipped)==len(set(skipped))==4482
          and not students.keys()&set(skipped) and students.keys()|set(skipped)=={p.relative_to(dataset).as_posix() for p in dataset.rglob('*.als')},
          'Incomplete source census')
    out.mkdir()
    refs={};pools={};keys=set()
    with writer(out/'references.jsonl.gz') as emit:
        for q in rows(index,'questions'):
            g=(q['questionSet'],q['invariantId'])
            check(g not in pools and q['referenceCount']==q['rankingReferenceCount']==len(q['references'])>0 and
                  q['correctCount']==pop[g[0],g[1],True] and q['incorrectCount']==pop[g[0],g[1],False] and
                  not q['parseFailureCount'] and not q['referenceError'] and not q['rankingFailureCount'],'Pool assignment '+str(g))
            pools[g]=set()
            for i,ref in enumerate(q['references']):
                p=ref['source']; section,left,right,status=students[p]
                alias=g[1]+('_oracle' if i==0 else '_correct_'+str(i-1))
                op=right if i==0 else left
                kind='oracle' if i==0 else 'correct-student'
                check((section,left)==g and ref['name']==alias and ref['kind']==kind and
                      (status=='CORRECT' or (i==0 and q['correctCount']==0)) and (p,op) not in keys,
                      'Unbound original selector '+str(ref))
                keys.add((p,op))
                idx=len(refs)
                refs[g,alias,p,kind]=idx
                pools[g].add(idx)
                emit(dict(id=idx,source=p,sha=sha(dataset/p),name=alias,operator=op,kind=kind,group=g))
    check(len(pools)==181 and set(pools)=={(s,l) for s,l,_,_ in students.values()},'Exercise selection differs')
    def refid(g,x):
        return refs[g,x['referenceName'],x['referenceSource'],x['referenceKind']]
    excluded=defaultdict(set)
    for r in table(aug/'ast_identical_cross_file_comparisons.csv'):
        p=r['incorrectPath'];group=r['questionSet'],r['invariantId']
        j=refid(group,r)
        check(p in negative and group==students[p][:2] and j not in excluded[p] and r['rawAstFingerprint'],'Wrong AST exclusion '+p)
        excluded[p].add(j)
    seen=set();total=0
    with writer(out/'ranking-scores.jsonl.gz') as emit:
        for r in rows(index,'incorrectNearest'):
            p=r['relativePath'];g=(r['questionSet'],r['invariantId'])
            check(p in negative and p not in seen and students[p]==(g[0],r['leftPredicate'],r['rightPredicate'],r['statusFolder'].upper())
                  and g[1]==r['leftPredicate'],'Invalid submission '+p)
            seen.add(p)
            selected=sorted(pools[g]-excluded[p])
            check(selected,'Empty ranking '+p)
            arms=[]
            for field in ('legacyCanonicalRanking','canonicalRanking'):
                scores={}
                for x in r[field]:
                    j=refid(g,x);n=x['distance']
                    check(j not in scores and type(n) is int and n>0,'Invalid distance '+p)
                    scores[j]=n
                check(sorted(scores)==selected,'Missing or substituted reference '+p)
                arms.append([scores[j] for j in selected])
            check(arms[0]==arms[1],'Ranking distance mismatch '+p)
            total+=len(selected)
            emit([p,selected,*arms])
    excluded_n=sum(map(len,excluded.values()))
    check(seen==negative and sum(len(pools[students[p][:2]]) for p in negative)==total+excluded_n,'Incomplete ranking')
    report=dict(status='PASS', runId=manifest['runId'],commit=manifest['git']['commit'],jarSha256=manifest['experimentJar']['sha256'],
                incorrectModels=len(negative),correctModels=len(students)-len(negative),pools=len(pools),references=len(refs),
                referencePairs=sum(len(ids)*(len(ids)-1)//2 for ids in pools.values()),referenceScores=total,
                astIdenticalExclusions=excluded_n,positiveScoreMismatches=0,referenceIndexSha256=sha(index),
                referencesSha256=sha(out/'references.jsonl.gz'),rankingSha256=sha(out/'ranking-scores.jsonl.gz'))
    (out/'rank-score-parity.json').write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
    print(json.dumps(report),flush=True)
if __name__=='__main__':main(*map(Path,sys.argv[1:]))
