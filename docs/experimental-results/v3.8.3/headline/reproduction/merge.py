#!/usr/bin/env python3
"""Merge complete, disjoint question-set outputs in a single pass per artifact."""
import argparse,csv,heapq,json,shutil,os
from contextlib import ExitStack
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from tempfile import TemporaryDirectory
from ranking import HERE, SECTIONS, jread, jdump, check, sha

ART=HERE.parents[1]/'artifacts'
ZFILES=('correct_ast_diff_canonical_equiv.json','correct_ast_diff_fast_rewrite_equiv.json')
CSV=('ast_identical_predicate_pairs.csv','ast_identical_cross_file_comparisons.csv',
     'canonical_reward_points.csv','incorrect_nearest_zero_distances.csv','parse_retries.csv')
STREAMS=('default_correct_pool_equivalences.jsonl','default_correct_pool_forms.jsonl')
COUNTS='default_correct_pool_counts.json'
FILES=('index.json',COUNTS,*STREAMS,*ZFILES,*CSV)
IDX_COUNT=dict(zip(SECTIONS,('groups','incorrectModelsWithNearestDistances','incorrectModelsWithoutAstDistinctReference',
                             'incorrectModelsWithoutCorrectReference','incorrectRankingFailures')))
def header(stream,first):
    lines=[]
    for line in stream:
        if line.strip()=='"'+first+'": [': break
        lines.append(line)
    else: raise ValueError('No '+first+' in '+stream.name)
    return json.loads(''.join(lines).rstrip().removesuffix(',')+'}')

class Part:
    def __init__(self,root,data,expected,claimed):
        self.root=root
        with (root/'index.json').open() as f: self.h=header(f,'questions')
        check(Path(self.h['outputRoot']).resolve()==root.resolve(),'Foreign part output '+str(root))
        src=Path(self.h['inputRoot'])
        self.paths=set()
        for path in src.rglob('*.als'):
            p=path.relative_to(src).as_posix()
            check(p in expected,'Unknown source '+p)
            check((data/p).samefile(path) or sha(data/p)==sha(path),'Changed source '+p)
            self.paths.add(p)
        self.sets={p.split('/',1)[0] for p in self.paths}
        check(self.paths and len(self.paths)==self.h['sourceFileCount'],'Part source census mismatch '+str(root))
        check(not self.sets & claimed,'Overlapping question sets '+str(claimed & self.sets))
        claimed.update(self.sets)
        check(self.h['consideredFileCount']+self.h['astIdenticalPredicatePairsExcluded']==len(self.paths),'Incorrect AST denominator')
        self.groups=set()
        self.counts=Counter()
        self.indexQueries=set()

    def checkpath(self,p,q):
        check(p in self.paths and p.startswith(q+'/'),'Invalid cross-part path '+repr(p))

    def validate(self,section,r):
        q=r['questionSet']
        check(q in self.sets,'Unknown question set '+q)
        g=q,r['invariantId']
        if section=='questions':
            check(g not in self.groups,'Duplicate pool '+repr(g))
            self.groups.add(g)
            for ref in r['references']: self.checkpath(ref['source'],q)
        else: check(g in self.groups,'Missing pool '+repr(g))
        if section=='pairs':
            for side in ('left','right'): self.checkpath(r[side]['source'],q)
        elif section in SECTIONS[1:]:
            p=r['relativePath']; self.checkpath(p,q)
            if section=='incorrectNearest':
                check(p not in self.indexQueries,'Duplicate query '+p)
                self.indexQueries.add(p)
                for k in ('canonicalRanking','legacyCanonicalRanking','rawAstRanking','levenshteinRanking'):
                    for x in r.get(k) or (): self.checkpath(x['referenceSource'],q)
        elif section==STREAMS[0]:
            for side in ('leftSource','rightSource'): self.checkpath(r[side],q)
        elif section==STREAMS[1]:
            for kind in ('canonicalMembers','structuralMembers'):
                for member in r[kind]: self.checkpath(member['source'],q)
        self.counts[section]+=1
        return q

def raw_array(f):
    # Preserve Java's complete row bytes including order within references, ties and number formatting.
    for line in f:
        if line.strip() in (']','],'): return
        if not line.strip(): continue
        check(line.startswith('    {'),'Bad row '+line[:140])
        buf=[line]
        if line.strip()=='{':
            for line in f:
                buf.append(line)
                if line.startswith('    }'): break
        yield ''.join(buf).rstrip().removesuffix(',')
    raise ValueError('Truncated JSON array '+f.name)

def stream_rows(part,section,stream):
    last=''
    for raw in stream:
        q=part.validate(section,json.loads(raw))
        check(q>=last,'Not sorted by question set in '+str(part.root)+'/'+section)
        last=q
        yield q,raw

def ordered(streams):
    # One part owns each full question set. heapq.merge is stable within it.
    for _,raw in heapq.merge(*streams,key=lambda x:x[0]): yield raw

def merged_header(headers,data,out,sections):
    h=headers[0].copy()
    is_index=sections==SECTIONS
    totals=['sourceFileCount','astIdenticalPredicatePairsExcluded','consideredFileCount'] if is_index else ['pairCount']
    varying={'generatedAt','inputRoot','outputRoot','summary',*totals}
    for x in headers:
        check(h.keys()==x.keys() and all(x[k]==h[k] for k in h if k not in varying),'Different producer settings')
    h.update(inputRoot=str(data.resolve()),outputRoot=str(out.resolve()),generatedAt=datetime.now(timezone.utc).isoformat())
    for k in totals: h[k]=sum(x[k] for x in headers)
    if is_index:
        summaries=[x['summary'] for x in headers]
        check(all(x.keys()==summaries[0].keys() for x in summaries),'Different summary schema')
        # These averages are rounded at emission. Never invent a combined value.
        h['summary']={k:None if k.startswith('average') else sum(s[k] for s in summaries) for k in summaries[0]}
    return h

def arrays(parts,name,sections,data,dest,tmp):
    with ExitStack() as st:
        streams=[st.enter_context((p.root/name).open()) for p in parts]
        heads=[header(f,sections[0]) for f in streams]
        h=merged_header(heads,data,dest,sections)
        w=st.enter_context((tmp/name).open('x'))
        w.write(json.dumps(h,ensure_ascii=False,indent=2).rstrip().removesuffix('}').rstrip())
        for index,section in enumerate(sections):
            if index:
                for f in streams:
                    check(next(f).strip()=='"'+section+'": [','Section order mismatch '+section)
            w.write(',\n  "'+section+'": [\n')
            first=True
            for raw in ordered([stream_rows(p,section,raw_array(f)) for p,f in zip(parts,streams)]):
                if not first: w.write(',\n')
                w.write(raw); first=False
            w.write('\n  ]')
            for p,x in zip(parts,heads):
                expected=x['pairCount'] if section=='pairs' else x['summary'][IDX_COUNT[section]]
                check(p.counts[section]==expected,'Incorrect count for '+section+' at '+str(p.root))
                if section=='pairs': p.counts[name]=p.counts.pop(section,0)
        w.write('\n}\n')
        for f in streams: check(f.read().strip()=='}','Bad JSON trailer '+f.name)

def tables(parts,tmp):
    def csv_rows(part,reader,name):
        last=''
        for row in reader:
            p=row.get('relativePath',row.get('incorrectPath'))
            q=row.get('questionSet',p.split('/',1)[0])
            part.checkpath(p,q)
            if 'referenceSource' in row: part.checkpath(row['referenceSource'],q)
            check(last<=q,'CSV out of order '+name)
            last=q; part.counts[name]+=1
            yield q,row
    for name in CSV:
        with ExitStack() as st:
            readers=[csv.DictReader(st.enter_context((p.root/name).open(newline=''))) for p in parts]
            fields=readers[0].fieldnames
            check(all(r.fieldnames==fields for r in readers),'CSV headers differ '+name)
            w=csv.DictWriter(st.enter_context((tmp/name).open('x',newline='')),fieldnames=fields,lineterminator='\n')
            w.writeheader()
            w.writerows(ordered([csv_rows(p,r,name) for p,r in zip(parts,readers)]))
    for p in parts:
        check(p.counts[CSV[0]]==p.h['astIdenticalPredicatePairsExcluded'],'AST source count mismatch')
        check(p.counts[CSV[2]]==p.counts['incorrectNearest'],'Reward point count mismatch')

def pools(parts,tmp):
    pools=[]
    for p in parts:
        data=jread(p.root/COUNTS)
        check({(r['questionSet'],r['invariantId']) for r in data['pools']}==p.groups and len(p.groups)==len(data['pools']),'Bad pool count catalog')
        pools.extend(data['pools'])
    counts={'pools':sorted(pools,key=lambda r:(r['questionSet'],r['invariantId']))}
    for k in ('structuralClasses','normalizedStructuralClasses','commandScopedComponents'):
        counts[k]=sum(r[k] for r in pools) if all(r[k] is not None for r in pools) else None
    jdump(tmp/COUNTS,counts)
    for name in STREAMS:
        with ExitStack() as st, (tmp/name).open('x') as out:
            streams=[stream_rows(p,name,st.enter_context((p.root/name).open())) for p in parts]
            out.writelines(ordered(streams))
    check(sum(p.counts[STREAMS[0]] for p in parts)==sum(r['pairs'] for r in pools),'Different pool pair count')
    for p in parts:
        for file in (p.root/'correct').rglob('*.als'):
            rel=file.relative_to(p.root)
            check(rel.parts[1] in p.sets and not (tmp/rel).exists(),'Bad augmented file '+str(rel))
            (tmp/rel).parent.mkdir(exist_ok=True,parents=True)
            shutil.copyfile(file,tmp/rel)

def merge(repo,paths,dest):
    check(not dest.exists(),'Refusing to overwrite '+str(dest))
    data=repo/'classified-data'
    expected={p.relative_to(data).as_posix() for p in data.rglob('*.als')}
    claimed=set()
    parts=[Part(root,data,expected,claimed) for root in paths]
    check(set().union(*(p.paths for p in parts))==expected,'Incomplete source partition')
    print('Validated',len(expected),'sources in',len(claimed),'question sets',flush=True)
    with TemporaryDirectory(dir=dest.parent,prefix='merge-ranking-') as td:
        tmp=Path(td)
        arrays(parts,'index.json',SECTIONS,data,dest,tmp)
        for name in ZFILES: arrays(parts,name,('pairs',),data,dest,tmp)
        tables(parts,tmp)
        pools(parts,tmp)
        info=dict(sources=len(expected),questionSets=sorted(claimed),mergeScriptSha256=sha(Path(__file__)),
                  note='Per-part averages are preserved below. Aggregate average fields are null. Raw index rows and reference arrays retain producer order within complete question sets.',
                  parts=[dict(path=str(p.root),questionSets=sorted(p.sets),counts=p.counts,header=p.h,
                              hashes={n:sha(p.root/n) for n in FILES}) for p in parts],
                  merged={n:sha(tmp/n) for n in FILES})
        jdump(tmp/'merge-receipt.json',info)
        check(not dest.exists(),'Output appeared during merge')
        tmp.rename(dest)
    print('Merged',len(parts),'parts into',dest,flush=True)

if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--repo',type=Path,required=True,help='Snapshot containing classified-data')
    ap.add_argument('--parts',type=Path,nargs='+',default=[ART/'rank-parts'/f'{i:02d}' for i in range(3)])
    ap.add_argument('--out',type=Path,default=ART/'alloy4fun-augmented')
    args=ap.parse_args(); merge(args.repo,args.parts,args.out)
