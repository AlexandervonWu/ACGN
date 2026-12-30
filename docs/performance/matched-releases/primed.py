"""Repeat two exploratory grid subgroups with serial JVMs and an untimed prefix."""
from collections import defaultdict
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import random
from statistics import median
import subprocess
import sys

from warm import summarize

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def grid(repo):
    study = repo/'docs/experimental-results/v3.8.3/headline'
    raw = study/'synthetic/trials.jsonl.gz'
    checks = {line.split('  ')[1]:line.split('  ')[0] for line in (study/'HEADLINE-SHA256SUMS').read_text().splitlines()}
    if sha(raw)!=checks['synthetic/trials.jsonl.gz']:
        raise ValueError('Grid receipt')
    records = defaultdict(dict)
    with gzip.open(raw,'rt') as f:
        for r in map(json.loads,f):
            n,m=r['bindings'],r['types']
            if n<=8 and (n==m or (n<=4 and m>=2)):
                records[r['path'],r['predicate']][r['arm']] = r
    if len(records)!=100:
        raise ValueError('Cohort size')
    return records

def inputs(records,block):
    rng = random.Random(38410+block)
    keys=sorted(records)
    rows=[]
    def visit(k,rounds):
        u,t = records[k]['untyped'],records[k]['typed']
        rows.append([*k,u['sourceSha256'],u['representationSha256'],t['representationSha256'],
                     u['iterations'],u['rewriteApplications'],rounds])
    for i in range(16):
        rng.shuffle(keys)
        for k in keys:
            if i<2 or records[k]['typed']['bindings']<=4:
                visit(k,0)
    rng.shuffle(keys)
    for k in keys:
        visit(k,12 if records[k]['typed']['bindings']<=5 else 6)
    return rows

def reduce_trial(file,records,plan,block,position,side,parity):
    expected = [(tuple(r[:2]),j,i,r[3+((i+j+parity)%2)])
                for r in plan for j in range(r[-1]) for i in range(2)]
    values=defaultdict(list)
    with file.open() as f:
        for (k,j,i,digest),row in zip(expected,csv.reader(f,delimiter='\t'),strict=True):
            arm=(i+j+parity)%2
            if (tuple(row[:2])!=k or list(map(int,row[2:5]))!=[arm,j,i]
                    or row[9]!=digest or len(row)!=10):
                raise ValueError(f'Unexpected trial output {k} {j}')
            r=records[k]['typed']
            if arm==1 and r['bindings']==r['types']:
                group='distinct'
            elif arm==0 and r['bindings']<=4:
                group='shortUntyped'
            else:
                continue
            values[group,k].append(tuple(int(row[q]) for q in (6,8,5)))
    for group,count in [('distinct',70),('shortUntyped',60)]:
        cases=[v for (label,k),v in values.items() if label==group]
        if len(cases)!=count:
            raise ValueError(group)
        timing=[sum(median(v[i] for v in case) for case in cases) for i in range(3)]
        yield dict(block=block,position=position,side=side,group=group,count=count,seconds=timing[0]/1e9,
                   bytes=timing[1],adapter=timing[2]/1e9,parity=parity,outputSha=sha(file))

def run(out,cpu):
    import bench
    bench.oom=bench.sample()['oom']
    bench.mount()
    repo=bench.repo
    study=repo/'docs/experimental-results/v3.8.3'
    probe=study/'slot-analysis/probe/SlotAudit.java'
    plan=bench.load(bench.base/'warm.json')
    libs=bench.load(study/'headline/reproduction/dependencies.json')
    jars={s:bench.base/'bin'/(s+'.jar') for s in 'AB'}
    for k,jar in jars.items():
        bench.require(sha(jar)==plan['jars'][k],k)
    for p in libs:
        bench.require(sha(repo/p['path'])==p['sha256'],p['path'])
    records=grid(repo)
    out.mkdir()
    cp=os.pathsep.join([*(str(repo/p['path']) for p in libs),str(out)])
    subprocess.run(['javac','--release','17','-proc:none','-cp',str(jars['A'])+os.pathsep+cp,
                    '-d',out,probe],check=True)
    rows=[]
    for block,(_,order) in enumerate(plan['blocks']):
        parity=block%2
        schedule=inputs(records,block)
        source=out/f'input-{block}.tsv'
        with source.open('x') as f:
            for row in schedule:
                print(*row,sep='\t',file=f)
        for position,side in enumerate(order):
            bench.admit(False)
            print(bench.now(),block,side,'starting',flush=True)
            file=out/f'{block}-{side}.tsv'
            cmd=['taskset','-c',str(cpu),'java','-XX:ActiveProcessorCount=1','-Xmx768m','-XX:+UseSerialGC',
                 '-Dorg.slf4j.simpleLogger.defaultLogLevel=warn','-cp',str(jars[side])+os.pathsep+cp,
                 'is.fivefivefive.CanDis.core.egraph.SlotAudit',repo/'synthetic-data/slot-typing-grid',
                 source,str(parity)]
            with file.open('xb') as dst, file.with_suffix('.log').open('xb') as log:
                subprocess.run(cmd,stdout=dst,stderr=log,timeout=300,check=True)
            rows.extend(reduce_trial(file,records,schedule,block,position,side,parity))
            print(bench.now(),block,side,'verified',flush=True)
    bench.save(out/'results.json',dict(rows=rows,summary=summarize(rows),cpu=cpu,jars=plan['jars'],observer=sha(probe)))

if __name__=='__main__':
    run(Path(sys.argv[1]),int(sys.argv[2]))
