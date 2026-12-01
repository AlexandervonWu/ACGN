"""Verify source charges and each fixed matrix action modulo the Alloy conjunction's operand order."""
from itertools import permutations, product
from test_dependent_graph_edits import (read_expression, verify_source_actions, verify_projected_guards,
    source_lower_bound, check_actions, tree_paths)
from verify_binder_multiplicity_cohort import require, validate_row

def source_trees(data, quantifier, row, side):
    names,cards,(_,matrix)=data
    op,*children=matrix
    guard_op={'ALL':'NOT_IN','SOME':'IN'}[quantifier]
    guards={names.index(t[1][0]):t for t in children if t[0]==guard_op and t[1][0] in names}
    body=[t for t in children if t not in guards.values()]
    require(len(body) + len(guards) == len(children), 'ambiguous matching guard source')
    issued={g['ordinal']:g for g in row['guardedCarrierMatrixActions'] if g['side']==side}
    require(issued.keys()==guards.keys(), 'uncovered original guard')
    slots=[None]*len(children)
    for i,g in issued.items():
        index=int(g['matrixPath'].rsplit('/',1)[1])
        require(g['matrixPath']==f'$/0/{index}' and 0<=index<len(slots) and slots[index] is None,'invalid guard address')
        slots[index]=guards[i]
    for reordered in permutations(body) if op in ('AND','OR') else [tuple(body)]:
        it=iter(reordered)
        children=tuple(t if t is not None else next(it) for t in slots)
        yield (names,cards,('PREDICATE',(op,*children)))

def verify(expressions, row):
    try:
        verify_source_actions(expressions,row)
        return 'sourceOracle'
    except ValueError as original:
        require('coScopedDeclarationDomains' in row, f'unexpected fixed-presentation source error: {original}')
    left,right=[read_expression(expressions[row[k]]) for k in ('a','b')]
    q=expressions[row['a']].split()[0].upper()
    require(expressions[row['b']].split()[0].upper()==q,'foreign quantifier')
    expected,orders=source_lower_bound(left,right)
    validate_row(row,expected)
    actions=row['fastActions']
    require(actions==row['certifiedActions'],'unequal source programs')
    links=tuple((op['source'],op['target']) for op in actions if op['stage']=='declaration')
    require(links in {tuple(enumerate(choice)) for choice in orders},'selected tuple is not source-minimal')
    for x,y in product(source_trees(left,q,row,'source'),source_trees(right,q,row,'target')):
        try:
            verify_projected_guards(row,(x,y))
            cost=check_actions(actions,x,y,q,dict(tree_paths(x[2])),dict(tree_paths(y[2])),links,projected=True)
        except ValueError:
            continue
        if cost==expected[-1]:
            return 'sourceOracleConjunctOrder'
    raise ValueError(f'ordered actions do not replay any allowed source conjunction order {row["a"]} {row["b"]}')
