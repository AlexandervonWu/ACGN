import argparse, functools, gzip, json
from collections import defaultdict, deque
from pathlib import Path
D=Path(__file__).resolve().parent
classes={}; methods={}; edges=defaultdict(set)
with gzip.open(D/'symbols.tsv.gz','rt') as f:
    for line in f:
        x=line.rstrip('\n').split('\t')
        if x[0]=='C':classes[x[1]]=tuple([x[2]]+list(filter(None,x[3].split(','))))
        elif x[0]=='M':methods[x[1]]=int(x[2])
        elif x[0]=='E':edges[x[1]].add(tuple(x[2:]))
@functools.cache
def supers(cl):
    return {cl}|set().union(*(supers(c) for c in classes.get(cl,()) if c!=cl))
bySig=defaultdict(set)
for m in methods:
    cl,n=m.split(' ',1);bySig[n].add(cl)
entry="is/fivefivefive/CanDis/ExhaustiveNativeReplay main([Ljava/lang/String;)V"
reachable={};active=set();pending=deque([(entry,None)]); virtual={};wild=set()
def include_virtual(target,source,new=None):
    c,sig=target.split(' ',1)
    matches=set()
    for kid in bySig.get(sig,()):
        if c not in supers(kid) and kid not in supers(c):continue
        if not new or kid in supers(new) and c in supers(new):matches.add(kid)
    for kid in matches:
        if any(kid in supers(inst) and c in supers(inst) for inst in active):
            pending.append((kid+' '+sig,source))
def activate(c,source):
    if c in active:return
    active.add(c)
    for base in supers(c):
        cl=base+' <clinit>()V'
        if cl in methods:pending.append((cl,source))
    # Cover JSON's generic bean/record getters and common JRE-to-domain callbacks upon allocation.
    for base in supers(c):
        for sig in class_sigs.get(base,()):
            name=sig.split('(')[0]
            if (sig.startswith(('get','is')) and '()' in sig or name in {'equals','hashCode','toString','compareTo','compare','iterator','forEach','spliterator','accept','apply','test','get','run','call','writeReplace','readResolve','removeEldestEntry','clone','finalize'} or ('()' in sig and 'java/lang/Record' in supers(c))) and methods[base+' '+sig]&1:
                pending.append((base+' '+sig,source))
    for t,caller in virtual.items():include_virtual(t,caller,c)
class_sigs=defaultdict(list)
for m in methods:
    cc,ns=m.split(' ',1);class_sigs[cc].append(ns)
for root in ['java/lang/String','java/util/HashMap','java/util/LinkedHashMap','java/util/ArrayList']:activate(root,entry)
while pending:
    m,prev=pending.popleft()
    if m in reachable or m not in methods:continue
    reachable[m]=prev;c,sig=m.split(' ',1)
    for op,t in edges.get(m,()):
        if op=='INIT':activate(t,m);continue
        if op=='NAME':continue
        target,ns=t.split(' ',1)
        if op in ('184','H6'):
            for base in supers(target):pending.append((base+' <clinit>()V',m))
        if op in ('185','182','H5','H9'):
            if t not in virtual:
                virtual[t]=m;include_virtual(t,m)
        for base in supers(target):
            pending.append((base+' '+ns,m))
        if target.startswith(('java/lang/reflect','java/util/ServiceLoader')) or (target in {'java/lang/Class','java/lang/ClassLoader'} and ns.startswith(('forName','loadClass','newInstance','getMethod','getDeclared'))):wild.add((m,t))
target='kodkod/engine/fol2sat/NestedSet'
outside=sorted({m for m in edges if not m.startswith(target+' ') and any(t.split(' ')[0]==target for _,t in edges[m])})
references=sorted({s.split(' ')[0] for s in outside})
solver=[m for m in sorted(reachable) if m.startswith('kodkod/engine/')];paths={}
for m in solver:
    if m.startswith((target,'kodkod/engine/fol2sat/FOL2BoolTranslator')):
        cur=m;ps=[]
        while cur:ps.append(cur);cur=reachable[cur]
        paths[m]=ps[::-1]
r=dict(entry=entry,classesRead=len(classes),methodsRead=len(methods),reachedMethods=len(reachable),typesActivated=len(active),symbolicDirectStaticCallerClasses=references,solverMethodsReached=solver,pathsToChangedClassOrFOLTranslator=paths,reflectionOrServiceLoaderEdges=[list(t) for t in sorted(wild)])
(D/'callback-slice.json').write_text(json.dumps(r,indent=2)+'\n');print({k:v for k,v in r.items() if k not in ('reflectionOrServiceLoaderEdges','solverMethodsReached','pathsToChangedClassOrFOLTranslator')},'solver',len(solver),'paths',len(paths),'reflection',len(wild))
