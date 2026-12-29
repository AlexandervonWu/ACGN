#!/usr/bin/env python3
"""Extract the v3.8 directed ranking ledger without a positivity or parity filter."""
import argparse, csv, gzip, hashlib, json
from array import array
from bisect import bisect_right, insort
from collections import Counter, defaultdict
from contextlib import contextmanager
from pathlib import Path

HERE = Path(__file__).resolve().parent
ENGINES = ('fast','certified')
SECTIONS = ('questions','incorrectNearest','incorrectWithoutAstDistinctReference','incorrectWithoutReference','incorrectRankingFailures')
STATUS = dict(both='BOTH',under='UNDERCONSTRAINED',over='OVERCONSTRAINED',correct='CORRECT')

def check(test, reason):
    if not test: raise ValueError(reason)

def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for chunk in iter(lambda:f.read(1048576),b''): h.update(chunk)
    return h.hexdigest()

def jdump(path, obj):
    with path.open('x') as f: json.dump(obj,f,sort_keys=True,indent=2); f.write('\n')

def jread(path): return json.loads(path.read_bytes())

def rows(p):
    with (gzip.open(p,'rb') if p.suffix=='.gz' else p.open('rb')) as f:
        yield from map(json.loads, f)

def table(p, delim=','):
    with p.open(newline='') as f: yield from csv.DictReader(f,delimiter=delim)

@contextmanager
def writer(p):
    with p.open('xb') as raw, gzip.GzipFile(fileobj=raw,filename='',mode='wb',mtime=0) as f:
        yield lambda obj:f.write((json.dumps(obj,sort_keys=True,separators=(',',':'))+'\n').encode())

def records(f):
    # Both index.json and Stage 1's results array put each object on its own line(s).
    for line in f:
        s=line.strip()
        if not s: continue
        if s in (']','],'): return
        check(line.startswith('    {'),f'Invalid array entry: {s[:100]}')
        parts=[line]
        if s=='{':
            for line in f:
                parts.append(line)
                if line.startswith('    }'): break
        yield json.loads(''.join(parts).strip().removesuffix(','))
    raise ValueError('Truncated array')

def index_rows(p):
    with p.open() as f:
        header=[]
        for i,section in enumerate(SECTIONS):
            for line in f:
                if line.strip()=='"'+section+'": [': break
                if not i: header.append(line)
                else: check(not line.strip(),'Unexpected field before '+section)
            else: raise ValueError('Missing '+section)
            if not i: yield 'header',json.loads(''.join(header).rstrip().removesuffix(',')+'}')
            for r in records(f): yield section,r
        check(f.read().strip()=='}','Truncated or unexpected index trailer')

def identity(r): return (r['source'],r['operator'],r['sha'])
def group(r): return (r['questionSet'],r['invariantId'])

def catalog(repo,aug,batch):
    # Only the *new* raw files and selectors establish fresh identities.
    skipped={r['relativePath'] for r in table(aug/'ast_identical_predicate_pairs.csv')}
    pairs={}
    if batch is not None:
        with batch.open() as f:
            for line in f:
                if line.strip()=='"results": [': break
            else: raise ValueError('Missing results in '+str(batch))
            for r in records(f):
                p=r['relativePath']
                if r.get('leftPredicate') and r.get('rightPredicate'):
                    check(p not in pairs,'Duplicate stage 1 entry '+p)
                    pairs[p]=(r['leftPredicate'],r['rightPredicate'])
    data=repo/'classified-data'
    found=set(); src={}; fallback=0
    for f in data.rglob('*.als'):
        p=f.relative_to(data).as_posix()
        if p in skipped: found.add(p); continue
        q,b,file=p.split('/')
        if p in pairs: left,right=pairs[p]
        else:
            # v3.8 corpus convention, also checked against emitted selectors below.
            left=file[:-4].rsplit('_',1)[1]; right=left+'c'; fallback+=1
            s=f.read_bytes()
            import re
            for name in (left,right):
                check(re.search(rb'\bpred\s+'+re.escape(name.encode())+rb'\b',s) is not None,
                      'Unknown selector, supply current --batch for '+p)
        src[p]=((q,left),right,STATUS[b],sha(f))
    check(skipped==found,'Unknown paths in AST exclusion list')
    return src,len(skipped),fallback

def extract(repo,aug,out,batch):
    out.mkdir()
    src,skipped,fallback=catalog(repo,aug,batch)
    queries={p for p,(_,_,status,_) in src.items() if status!='CORRECT'}
    with writer(out/'queries.jsonl.gz') as emit:
        for p in sorted(queries):
            g,_,status,digest=src[p]
            emit(dict(source=p,operator=g[1],sha=digest,group=g,status=status))
    index=aug/'index.json'
    stream=index_rows(index); _,header=next(stream)
    ref_file=out/'references.jsonl.gz'; ranks=out/'ranking-scores.jsonl.gz'
    check(header['consideredFileCount']==len(src) and header['astIdenticalPredicatePairsExcluded']==skipped
          and header['sourceFileCount']==len(src)+skipped,'Index and input counts differ')
    pools={}; refs={}; seen=set(); aliases=set(); counters=Counter(); issues=[]
    with writer(ref_file) as emit:
        for section,row in stream:
            if section!='questions':
                first=(section,row); break
            g=group(row)
            check(g not in pools and len(row['references'])==row['referenceCount'],'Invalid pool '+str(g))
            pools[g]=set()
            if any(row.get(k) for k in ('parseFailureCount','referenceError','rankingFailureCount')):
                issues.append([section,{k:v for k,v in row.items() if k!='references'}])
            for ref in row['references']:
                name,p,kind=ref['name'],ref['source'],ref['kind']
                check(kind in ('oracle','correct-student') and (g,name) not in aliases,'Unknown or duplicate alias '+name)
                aliases.add((g,name))
                pool,oracle,status,digest=src[p]
                op=oracle if kind=='oracle' else pool[1]
                check(g==pool and (p,op) not in seen and (kind=='oracle' or status=='CORRECT'),'Unbound selector '+p)
                seen.add((p,op)); i=len(refs); refs[g,name,p,kind]=i; pools[g].add(i)
                emit(dict(id=i,name=name,source=p,group=g,kind=kind,operator=op,sha=digest))
        else: first=None
    def refid(g,x): return refs[g,x['referenceName'],x['referenceSource'],x['referenceKind']]
    skip=defaultdict(set)
    for r in table(aug/'ast_identical_cross_file_comparisons.csv'):
        p=r['incorrectPath']; g=group(r); i=refid(g,r)
        check(p in queries and src[p][0]==g and i not in skip[p] and r['rawAstFingerprint'],'Bad exclusion '+p)
        skip[p].add(i)
    exclusions=[dict(source=p,referenceId=i) for p in sorted(skip) for i in sorted(skip[p])]
    jdump(out/'ast-identical-exclusions.json',exclusions)
    seen.clear()
    from itertools import chain
    counters.update(dict.fromkeys(('referenceScores','bothScored','scoreMismatches','positiveScoreMismatches',
                      'armCoverageDifferences','fastScores','certifiedScores','fastZeroScores','certifiedZeroScores',
                      'differentMinimumQueries','differentNearestSetQueries','differentScoreQueries'),0))
    with writer(ranks) as emit, writer(out/'arm-disagreements.jsonl.gz') as disagree:
        for section,r in chain([first] if first else [],stream):
            p=r['relativePath']; g=group(r)
            check(p in queries and g==src[p][0] and r['statusFolder'].upper()==src[p][2],'Unknown query '+p)
            if section!='incorrectNearest':
                issues.append([section,r]); counters[section]+=1; continue
            check(p not in seen and r['leftPredicate']==g[1] and r['rightPredicate']==src[p][1],'Invalid query '+p)
            seen.add(p)
            expected=pools[g]-skip.get(p,set())
            arms=[]
            for engine,key in zip(ENGINES,('LegacyCanonical','Canonical')):
                field=key[0].lower()+key[1:]+'Ranking'; items=r.get(field) or []
                scores={}; prev=None; rank=0
                for pos,x in enumerate(items,1):
                    i=refid(g,x); n=x['distance']
                    check(i not in scores and type(n) is int and n>=0,'Duplicate or invalid distance at '+p)
                    current=(n,x['referenceName'],x['referenceSource'])
                    if not prev or n!=prev[0]: rank=pos
                    check((prev is None or prev<current) and x['rank']==rank,'Inconsistent rank or order '+p)
                    scores[i]=n; prev=current
                check((items[0] if items else None)==r.get('nearest'+key),'Incorrect minimum '+p)
                counters[engine+'Scores']+=len(scores)
                counters[engine+'ZeroScores']+=sum(n==0 for n in scores.values())
                if scores.keys()!=expected:
                    issues.append(['coverage',dict(source=p,engine=engine,missing=sorted(expected-scores.keys()),extra=sorted(scores.keys()-expected))])
                arms.append(scores)
            a,b=arms; ids=sorted(a.keys()|b.keys()); shared=a.keys()&b.keys()
            counters['referenceScores']+=len(ids)
            counters['bothScored']+=len(shared)
            counters['armCoverageDifferences']+=len(ids)-len(shared)
            counters['scoreMismatches']+=sum(a[i]!=b[i] for i in shared)
            counters['positiveScoreMismatches']+=sum(a[i]!=b[i] and min(a[i],b[i])>0 for i in shared)
            if a!=b:
                counters['differentScoreQueries']+=1
                lowA=min(a.values(),default=None); lowB=min(b.values(),default=None)
                counters['differentMinimumQueries']+=lowA!=lowB
                topA=sorted(i for i in a if a[i]==lowA); topB=sorted(i for i in b if b[i]==lowB)
                counters['differentNearestSetQueries']+=topA!=topB
                disagree(dict(source=p,fastNearest=topA,certifiedNearest=topB,fastMinimum=lowA,certifiedMinimum=lowB,
                              differences=[[i,a.get(i),b.get(i)] for i in ids if a.get(i)!=b.get(i)]))
            emit([p,ids,[a.get(i) for i in ids],[b.get(i) for i in ids]])
    check(len(seen)==header['summary']['incorrectModelsWithNearestDistances'],'Inconsistent ranked total')
    for p in sorted(queries-seen): issues.append(['unranked',p])
    jdump(out/'coverage-issues.json',issues)
    candidates=sum(len(pools.get(src[p][0],())) for p in queries)
    report=dict(counters,summary=header['summary'],incorrectModels=len(queries),correctModels=len(src)-len(queries),
                rankedQueries=len(seen),pools=len(pools),references=len(refs),referencePairs=sum(len(v)*(len(v)-1)//2 for v in pools.values()),
                issues=len(issues),selectorsFromCorpusConvention=fallback,astIdenticalExclusions=len(exclusions),
                candidates=candidates,eligible=candidates-len(exclusions),sourceAstExclusions=skipped,
                referenceIndexSha256=sha(index),referencesSha256=sha(ref_file),rankingSha256=sha(ranks),
                queriesSha256=sha(out/'queries.jsonl.gz'),excludedSha256=sha(out/'ast-identical-exclusions.json'),
                stage1Sha256=sha(batch) if batch else None,extractorSha256=sha(Path(__file__)))
    report['status']='REVIEW' if issues or fallback or any(counters[k] for k in ('scoreMismatches','armCoverageDifferences','fastZeroScores','certifiedZeroScores')) else 'PASS'
    jdump(out/'rank-score-parity.json',report)
    print('extracted',out,report['status'],len(seen),counters['referenceScores'],flush=True)

class Ledger:
    """Intern by file/operator/SHA to align rows despite alias or integer-ID drift."""
    def __init__(self,root,intern,old):
        if old:
            cohort=root.parent/'native/cohort'; sources=cohort/'source-catalog.tsv'
            check(sha(sources)==jread(cohort/'score-binding.json')['sourceCatalogSha256'],'Bad published sources')
            self.q={r['source']:(r['source'],r['studentPredicate'],r['sourceSha256'])
                    for r in table(sources,'\t') if r['status']!='CORRECT'}
            refs=root/'inputs/references.jsonl.gz'; skips=cohort/'ast-identical-exclusions.json'
            meta=jread(root/'ranking-score-parity.json')
        else:
            meta=jread(root/'rank-score-parity.json')
            sources=root/'queries.jsonl.gz'; skips=root/'ast-identical-exclusions.json'
            check(sha(sources)==meta['queriesSha256'] and sha(skips)==meta['excludedSha256'],'Bad fresh sources')
            self.q={r['source']:identity(r) for r in rows(sources)}
            refs=root/'references.jsonl.gz'
        ranks=root/'ranking-scores.jsonl.gz'
        check(sha(ranks)==meta['rankingSha256'] and sha(refs)==meta['referencesSha256'],'Bad ledger hash')
        self.hashes={p.name:sha(p) for p in (sources,ranks,refs,skips)}
        self.ref={}; self.ids={}; self.alias={}; self.pool=defaultdict(set)
        for r in rows(refs):
            sid=intern.setdefault(identity(r),len(intern)); g=tuple(r['group'])
            check(sid not in self.ref and r['id'] not in self.ids,'Duplicate reference key')
            self.ref[sid]=r; self.ids[r['id']]=sid; self.alias[g,r['name']]=sid; self.pool[g].add(sid)
        self.skip=defaultdict(set)
        for r in jread(skips):
            self.skip[self.q[r['source']]].add(self.ids[r['referenceId']])
        self.scores={}
        for p,ids,a,b in rows(ranks):
            q=self.q[p]
            check(q not in self.scores and len(ids)==len(a)==len(b) and ids==sorted(set(ids)),'Invalid ledger '+p)
            self.scores[q]=(array('I',(self.ids[i] for i in ids)),array('q',(n if n is not None else -1 for n in a)),
                             array('q',(n if n is not None else -1 for n in b)))
        self.queries=set(self.q.values())

    def eligible(self,q):
        if q not in self.queries: return set()
        return self.pool[q[0].split('/',1)[0],q[1]]-self.skip.get(q,set())

    def arm(self,q,j):
        r=self.scores.get(q)
        return {i:n for i,n in zip(r[0],r[j+1]) if n>=0} if r else {}

def ordered(scores,ref):
    seq=sorted(scores,key=lambda i:(scores[i],ref[i]['name'],ref[i]['source']))
    rank={}; prev=None
    for pos,i in enumerate(seq,1):
        if prev!=scores[i]: last=pos; prev=scores[i]
        rank[i]=last
    return seq,rank

def tie_stats(a,b):
    # Strict inversions exclude either side's ties. Process a whole old tie before insertion.
    def tied(c):
        return sum(n*(n-1)//2 for n in c.values())
    ca=Counter(a.values()); cb=Counter(b.values())
    if a==b: return tied(ca),tied(cb),0,0,0
    joint=Counter((a[i],b[i]) for i in a)
    old=tied(ca); new=tied(cb); same=tied(joint)
    buckets=defaultdict(list)
    for i in a: buckets[a[i]].append(b[i])
    earlier=[]; flips=0
    for k in sorted(buckets):
        for n in buckets[k]: flips+=len(earlier)-bisect_right(earlier,n)
        for n in buckets[k]: insort(earlier,n)
    return old,new,old-same,new-same,flips

def compare_arm(a,b,old,new,eligible):
    # Absolute scores refer to each observed arm. Re-rank on jointly eligible scored IDs for attribution.
    shared=a.keys()&b.keys()&eligible
    seqA,rankA=ordered(a,old.ref); seqB,rankB=ordered(b,new.ref)
    topA={i for i in a if rankA[i]==1}; topB={i for i in b if rankB[i]==1}
    def restrict(x,seq,rank):
        if len(x)==len(shared): return x,seq,rank
        scores={i:x[i] for i in shared}
        return (scores,*ordered(scores,old.ref if x is a else new.ref))
    x,s,r=restrict(a,seqA,rankA); y,t,u=restrict(b,seqB,rankB)
    commonTopA={i for i in x if r[i]==1}; commonTopB={i for i in y if u[i]==1}
    low=min(a.values(),default=None); high=min(b.values(),default=None)
    delta=high-low if a and b else None
    tiesA,tiesB,split,merged,flips=tie_stats(x,y)
    changes={i:y[i]-x[i] for i in shared if x[i]!=y[i]}
    result=dict(oldScores=len(a),newScores=len(b),gainedScores=len(b.keys()-a.keys()),lostScores=len(a.keys()-b.keys()),
        sharedEligibleScores=len(shared),changedScores=len(changes),increases=sum(d>0 for d in changes.values()),
        decreases=sum(d<0 for d in changes.values()),netScoreDelta=sum(changes.values()),
        absoluteScoreDelta=sum(abs(d) for d in changes.values()),zeroGains=sum(y[i]==0 for i in changes),
        zeroLosses=sum(x[i]==0 for i in changes),oldMinimum=low,newMinimum=high,minimumDelta=delta,
        oldNearest=len(topA),newNearest=len(topB),nearestOverlap=len(topA&topB),
        nearestSetChanged=bool(a and b and topA!=topB),nearestDisjoint=bool(a and b and not topA&topB),
        firstChanged=bool(a and b and seqA[0]!=seqB[0]),oldNearestTie=len(topA)>1,newNearestTie=len(topB)>1,
        fullRankChanges=sum(rankA[i]!=rankB[i] for i in shared),fullOrderChanged=bool(a and b and seqA!=seqB),
        sharedMinimumDelta=min(y.values())-min(x.values()) if x else None,
        sharedNearestSetChanged=commonTopA!=commonTopB,sharedNearestDisjoint=bool(shared and not commonTopA&commonTopB),
        sharedFirstChanged=bool(shared and s[0]!=t[0]),sharedRankChanges=sum(r[i]!=u[i] for i in shared),
        sharedOrderChanged=s!=t,sharedPositionChanges=sum(i!=j for i,j in zip(s,t)),
        sharedOldTiedPairs=tiesA,sharedNewTiedPairs=tiesB,sharedTieSplits=split,sharedTieMerges=merged,
        sharedStrictReversals=flips,sharedWeakOrderChanged=bool(split+merged+flips))
    return result,rankA,rankB

def aggregate(total,hist,row):
    total['queries']+=1
    for k,v in row.items():
        if k in ('oldMinimum','newMinimum','minimumDelta','sharedMinimumDelta'):
            if v is None: continue
            hist[k][v]+=1; total[k+'Sum']+=v
            if k.endswith('Delta'):
                total[k+'Comparable']+=1
                total[k+'Decreases']+=v<0
                total[k+'Increases']+=v>0
                total[k+'Unchanged']+=v==0
            continue
        total[k]+=v
        if type(v) is int: total['queriesWith'+k[:1].upper()+k[1:]]+=v!=0

def compare_queries(old,new,out):
    totals={e:Counter() for e in ENGINES}; hists={e:defaultdict(Counter) for e in ENGINES}
    cohort=Counter(); oldQ=old.queries; newQ=new.queries
    with (out/'per-query.csv').open('x',newline='') as f, gzip.open(out/'changed-scores.csv.gz','xt',newline='') as ch, writer(out/'changed-nearest.jsonl.gz') as nearest:
        csv_writer=None; changes=csv.writer(ch)
        changes.writerow(['source','operator','sha','engine','stableReferenceId','oldScore','newScore','oldRank','newRank','oldEligible','newEligible'])
        for q in sorted(oldQ|newQ):
            status='both' if q in oldQ and q in newQ else ('lost' if q in oldQ else 'gained')
            cohort[status+'Queries']+=1
            a=old.eligible(q); b=new.eligible(q); shared=a&b
            x=old.skip.get(q,set()); y=new.skip.get(q,set())
            common=dict(oldEligible=len(a),newEligible=len(b),gainedEligible=len(b-a),lostEligible=len(a-b),
                        sharedEligible=len(shared),oldExcluded=len(x),newExcluded=len(y),gainedExclusions=len(y-x),
                        lostExclusions=len(x-y),sharedExclusions=len(x&y))
            cohort.update(common)
            for j,engine in enumerate(ENGINES):
                left=old.arm(q,j); right=new.arm(q,j)
                stats,ra,rb=compare_arm(left,right,old,new,shared)
                aggregate(totals[engine],hists[engine],stats)
                if stats['changedScores']:
                    hists[engine]['scoreDelta'].update(right[i]-left[i] for i in shared&left.keys()&right.keys() if right[i]!=left[i])
                if stats['firstChanged'] or stats['nearestSetChanged'] or stats['oldMinimum']!=stats['newMinimum']:
                    oldtop=sorted((i for i in ra if ra[i]==1),key=lambda i:old.ref[i]['name'])
                    newtop=sorted((i for i in rb if rb[i]==1),key=lambda i:new.ref[i]['name'])
                    nearest(dict(source=q[0],operator=q[1],sha=q[2],engine=engine,oldNearestStableIds=oldtop,
                                 newNearestStableIds=newtop,oldMinimum=stats['oldMinimum'],newMinimum=stats['newMinimum']))
                row=dict(source=q[0],operator=q[1],sha=q[2],engine=engine,cohort=status,**common,**stats)
                if csv_writer is None:
                    csv_writer=csv.DictWriter(f,fieldnames=row); csv_writer.writeheader()
                csv_writer.writerow(row)
                if left!=right or a!=b:
                    for i in sorted(left.keys()|right.keys()|a|b):
                        if left.get(i)!=right.get(i) or (i in a)!=(i in b):
                            changes.writerow([*q,engine,i,left.get(i),right.get(i),ra.get(i),rb.get(i),i in a,i in b])
    for engine in ENGINES:
        t=totals[engine]; h=hists[engine]
        h['scoreDelta'][0]=t['sharedEligibleScores']-t['changedScores']
        check(sum(h['scoreDelta'].values())==t['sharedEligibleScores'],'Score comparison count drift')
        check(t['sharedOldTiedPairs']-t['sharedTieSplits']==t['sharedNewTiedPairs']-t['sharedTieMerges'],'Inconsistent tie census')
        for k in ('oldMinimum','newMinimum','minimumDelta','sharedMinimumDelta','scoreDelta'):
            n=sum(h[k].values())
            t[k+'Mean']=sum(a*b for a,b in h[k].items())/n if n else None
    return dict(cohort=cohort,engines=totals,histograms=hists)

def ref_id(ledger,g,name,source):
    i=ledger.alias[g,name]
    check(ledger.ref[i]['source']==source,'Reference does not match source '+source)
    return i

def assigned(ledger,forms):
    keys={}
    for r in rows(forms):
        check(hashlib.sha256(r['stableForm'].encode()).hexdigest()==r['digest'],'Invalid form digest')
        for kind in ('structural','canonical'):
            for member in r[kind+'Members']:
                i=ref_id(ledger,group(r),member['name'],member['source'])
                x=keys.setdefault(i,{})
                check(kind not in x and x.setdefault('original',member['digest'])==member['digest'],'Duplicate or inconsistent key')
                x[kind]=r['digest']
    check(keys.keys()==ledger.ref.keys(),'Reference form coverage')
    return keys

def pool_pairs(ledger,path,keys):
    pairs={}
    for r in rows(path):
        a,b=(ref_id(ledger,group(r),r[k],r[k+'Source']) for k in ('left','right'))
        pair=min(a,b),max(a,b)
        check(a!=b and pair not in pairs,'Duplicate pool pair')
        for k,i in [('left',a),('right',b)]:
            for fld in ('Structural','Canonical'):
                check(r[k+fld+'Key']==keys[i].get(fld.lower()),'Inconsistent representative key')
        pairs[pair]=(r['structuralZero'],bool(r['structuralRules']),r['scopeStatus']=='FIXED_COMMAND_RULE',
                     r['equivalent'],r['scopeStatus']=='NO_COMMON_COMMAND',tuple(r['structuralRules']),tuple(r.get('rules',[])))
    check(len(pairs)==sum(len(v)*(len(v)-1)//2 for v in ledger.pool.values()),'Missing reference pairs')
    return pairs

def direct_zeros(ledger,aug,engine):
    suffix,key=('fast_rewrite','legacyCanonicalDistance') if engine=='fast' else ('canonical','canonicalDistance')
    result=set(); path=aug/('correct_ast_diff_'+suffix+'_equiv.json')
    with path.open() as f:
        header=[]
        for line in f:
            if line.strip()=='"pairs": [': break
            header.append(line)
        else: raise ValueError('No pairs '+str(path))
        expected=json.loads(''.join(header).rstrip().removesuffix(',')+'}')['pairCount']
        for r in records(f):
            a,b=(ref_id(ledger,group(r),r[k]['name'],r[k]['source']) for k in ('left','right'))
            pair=min(a,b),max(a,b)
            check(a!=b and pair not in result and r[key]==0 and r['rawAstDistance']>0,'Invalid direct zero')
            result.add(pair)
        check(len(result)==expected and f.read().strip()=='}','Incorrect direct zero count')
    return result

def compare_refs(old,new,headline,old_aug,aug,out):
    a=assigned(old,headline/'correct-pool-forms.jsonl.gz')
    b=assigned(new,aug/'default_correct_pool_forms.jsonl')
    summary=Counter(oldReferences=len(a),newReferences=len(b),sharedReferences=len(a.keys()&b.keys()),
                    gainedReferences=len(b.keys()-a.keys()),lostReferences=len(a.keys()-b.keys()))
    with (out/'reference-map.csv').open('x',newline='') as f:
        w=csv.writer(f); w.writerow(['stableReferenceId','source','operator','sha','oldId','newId','oldName','newName',
                                   'oldOriginal','newOriginal','oldStructural','newStructural','oldCanonical','newCanonical'])
        for i in sorted(a.keys()|b.keys()):
            x,y=old.ref.get(i,{}),new.ref.get(i,{})
            digests=[]
            for k in ('original','structural','canonical'):
                u=a.get(i,{}).get(k); v=b.get(i,{}).get(k)
                digests.extend([u,v])
                summary[k+'DigestChanges']+=bool(x and y and u!=v)
            summary['aliasChanges']+=bool(x and y and x['name']!=y['name'])
            summary['idChanges']+=bool(x and y and x['id']!=y['id'])
            w.writerow([i,*identity(x or y),x.get('id'),y.get('id'),x.get('name'),y.get('name'),*digests])
    with gzip.open(headline/'correct-pool-counts.json.gz','rt') as f: counts_old={group(r):r for r in json.load(f)['pools']}
    counts_new={group(r):r for r in jread(aug/'default_correct_pool_counts.json')['pools']}
    with (out/'per-pool.csv').open('x',newline='') as f:
        names=('references','pairs','structuralClasses','normalizedStructuralClasses','commandScopedComponents','ruleMatches','noCommonCommand')
        w=csv.writer(f)
        w.writerow(['questionSet','invariantId']+[p+'_'+k for k in names for p in ('old','new')])
        for g in sorted(counts_old.keys()|counts_new.keys()):
            row=[]
            for k in names:
                u=counts_old.get(g,{}).get(k); v=counts_new.get(g,{}).get(k)
                row.extend((u,v))
                summary['old_'+k]+=u or 0; summary['new_'+k]+=v or 0; summary['poolsChanged_'+k]+=u!=v
                summary['newUnavailable_'+k]+=v is None
            w.writerow([*g,*row])
    x=pool_pairs(old,headline/'correct-pool-pairs.jsonl.gz',a)
    y=pool_pairs(new,aug/'default_correct_pool_equivalences.jsonl',b)
    oldzero={e:direct_zeros(old,old_aug,e) for e in ENGINES}
    newzero={e:direct_zeros(new,aug,e) for e in ENGINES}
    for tag,z,ps in [('old',oldzero,x),('new',newzero,y)]:
        summary[tag+'DirectZeroEngineDifferences']=len(z['fast']^z['certified'])
        check(all(z[e]<=ps.keys() for e in ENGINES),'Out of scope direct zero')
    summary['sharedPairs']=len(x.keys()&y.keys()); summary['lostPairs']=len(x.keys()-y.keys()); summary['gainedPairs']=len(y.keys()-x.keys())
    flags=('structuralZero','structuralRule','fixedRule','equivalent','noCommonCommand','structuralRules','rules','fastDirectZero','certifiedDirectZero')
    with writer(out/'changed-pool-pairs.jsonl.gz') as emit:
        for pair in sorted(x.keys()|y.keys()):
            u=(*x[pair],*(pair in oldzero[e] for e in ENGINES)) if pair in x else None
            v=(*y[pair],*(pair in newzero[e] for e in ENGINES)) if pair in y else None
            if u!=v: emit(dict(stableReferenceIds=pair,old=dict(zip(flags,u)) if u else None,new=dict(zip(flags,v)) if v else None))
            for tag,flags_now in [('old',u),('new',v)]:
                if flags_now:
                    for k,value in zip(flags,flags_now):
                        if isinstance(value,bool): summary[tag+'_'+k]+=value
            if u and v:
                summary['changedPairDecisionsOrRules']+=u!=v
                for k,m,n in zip(flags,u,v):
                    summary[k+'Changed']+=m!=n
                    if isinstance(m,bool):
                        summary[k+'GainedOnShared']+=n and not m
                        summary[k+'LostOnShared']+=m and not n
                        summary[k+'UnchangedTrue']+=m and n
    return summary

def compare(headline,old_aug,aug,results,out):
    out.mkdir()
    intern={}; old=Ledger(headline,intern,True); new=Ledger(results,intern,False)
    report=compare_queries(old,new,out)
    report['references']=compare_refs(old,new,headline,old_aug,aug,out)
    report.update(oldLedgers=old.hashes,newLedgers=new.hashes,scriptSha256=sha(Path(__file__)),
                  comparison='Stable source, selected predicate and raw SHA-256. Deltas use fresh minus published.',
                  shared='Same query and eligible reference scored by this engine on both sides, reranked on that intersection.',
                  rank='Competition ranks 1,1,3. Presentation order uses distance, emitted alias, source. Weak order ignores presentation differences within ties.')
    jdump(out/'summary.json',report)
    print('compared',out,report['cohort'],{e:report['engines'][e]['changedScores'] for e in ENGINES},flush=True)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo',type=Path,required=True,help='Fresh snapshot root containing classified-data')
    parser.add_argument('--headline',type=Path,required=True,help='Published docs/experimental-results/v3.8/headline')
    parser.add_argument('--aug',type=Path,default=HERE.parents[1]/'artifacts/alloy4fun-augmented')
    parser.add_argument('--old-aug',type=Path,default=Path.home()/'.local/state/acgn-experiments/v3.8-resume/headline/run/artifacts/alloy4fun-augmented')
    parser.add_argument('--batch',type=Path)
    parser.add_argument('--results',type=Path,default=HERE/'results')
    parser.add_argument('--comparison',type=Path,default=HERE/'comparison')
    parser.add_argument('--mode',choices=('extract','compare','both'),default='both')
    a=parser.parse_args()
    if a.mode!='compare': extract(a.repo,a.aug,a.results,a.batch or a.aug.parent/'distance_results/diagnostic-operations-distances.json')
    if a.mode!='extract': compare(a.headline,a.old_aug,a.aug,a.results,a.comparison)

if __name__=='__main__': main()
