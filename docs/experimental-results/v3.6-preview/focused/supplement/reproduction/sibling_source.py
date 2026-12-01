"""Original-slot minimum and source-matrix replay in all newly projected sibling pairs."""
import json,re,sys
from collections import Counter
from itertools import product,permutations
from pathlib import Path
repo,cap=map(Path,sys.argv[1:]); sys.path[:0]=[str(repo/'scripts'),str(repo/'scripts/binder-multiplicity')]
from test_dependent_graph_edits import read_expression,source_lower_bound,verify_projected_guards,tree_paths,check_actions
from verify_binder_multiplicity_cohort import validate_row,require
def source(expr,side):
    prefix,body=expr.split(' | ')
    q,raw=prefix.split(' ',1)
    refs={};decls=[]
    for idx,item in enumerate(raw.split(',')):
        name,card,term=re.fullmatch(r'(\w+):\s*(set|lone|some|one)\s+(.*)',item.strip()).groups()
        refs[name]=f'{side}{idx}';decls.append(f'{name}:{card} ({term})')
    return read_expression(re.sub(r'\b\w+\b',lambda m:refs.get(m.group(0),m.group(0)),q+' '+','.join(decls)+' | '+body))
def presentations(tree):
    head,*children=tree
    if not children:return {tree}
    result=set()
    for reps in product(*(presentations(c) for c in children)):
        for perm in (permutations(reps) if head in ('AND','EQUALS') else (reps,)):
            result.add((head,*perm))
    return result
e=json.loads((cap/'endpoints.json').read_bytes()); rows=[json.loads(l) for f in cap.glob('rows-*.jsonl') for l in f.open()]
count=Counter()
for row in rows:
    validate_row(row,None)
    if 'coScopedDeclarationDomains' not in row:continue
    a,b=[source(e[row[key]],side) for key,side in (('a','src'),('b','dst'))]
    verify_projected_guards(row,(a,b)); expected,options=source_lower_bound(a,b);validate_row(row,expected)
    actions=row['fastActions']; require(actions==row['certifiedActions'],'actions diverge')
    links=tuple((op['source'],op['target']) for op in actions if op['stage']=='declaration')
    require(links in {tuple(enumerate(choice)) for choice in options},'source lower bound not attained')
    def match(x,y):
        try:
            return check_actions(actions,a,b,'ALL',dict(tree_paths(x)),dict(tree_paths(y)),links,projected=True)==expected[-1]
        except ValueError:return False
    require(any(match(x,y) for x,y in product(presentations(a[2]),presentations(b[2]))),f"wrong original matrix actions {row['a']} {row['b']}")
    count['independentSourceMinimumAndProgram']+=1
count['sourceBoundNativeReplay']=len(rows)
require(count['independentSourceMinimumAndProgram']==22,'expected 22 newly projected sibling directions')
print(count)
