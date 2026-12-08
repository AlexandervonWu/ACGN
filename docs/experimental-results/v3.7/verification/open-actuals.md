# Open Alloy arguments before and after the guard repair

Alloy substitutes a predicate’s actual argument into its body. A unary formal declared `one A` can receive `none`. A binary formal declared `B->B` can receive a binary expression whose static type overlaps that product and whose value includes other tuples. Tuple arity still applies. The producer retains the declared parameter type and position separately from the predicate body. [Open-call tests](../../../../src/is/fivefivefive/CanDis/RexGenJoinsTest.java) · [Parameter arity test](../../../../src/is/fivefivefive/CanDis/CanonicalAlloyPipelineTest.java)

Each block is a separate Alloy model. Its first `check` returned **SAT**, a counterexample to the earlier formula. Its second returned **UNSAT**, agreement with the repaired formula at the displayed bounds. SAT4J ran the checks independently of CanDis. Each distance pair below gives Fast Rewrite followed by Certificate-Integrated for the open predicates `p` and `earlier`, first on `68d6a515`, then on `28621cc2`.

## Folding an open membership test

```alloy
sig A {}
pred p[x:one A] { x in none }
pred earlier[x:one A] { some none }
pred repaired[x:one A] { no x }
check { p[none] iff earlier[none] } for 3
check { p[none] iff repaired[none] } for 3
```

The empty argument satisfies `x in none`. The earlier producer folded the test to false and scored `0/0`. The repaired producer emits `no x` and scores `2/2`. Changing the declaration to `some A` gives the same scores and both solver outcomes. [Lean nonempty premise and empty-actual counterexample](../../../section3-repair-audit/formal/RelativeRelation.lean#L59) · [Seven-arm controls](../../../../src/is/fivefivefive/CanDis/ablation/AblationUniverseMembershipTest.java)

For the carrier variant, use `sig B {} var sig A {}` and `pred p[x:B] { x in univ }`. SAT4J finds a counterexample to `check { p[A'+B] iff no none } for 3 but 1..3 steps`: an atom can enter `A` at the next state. Substituting the actual directly, `check { p[A'+B] iff ((A'+B) in univ) } for 3 but 1..3 steps`, gives UNSAT. The repaired producer preserves the membership test. Its score against the open true predicate changes from `0/0` to `3/3`. Replacing `univ` by `B` also gives SAT against true and the same score change. [Lean overlapping-actual counterexample](../../../section3-repair-audit/formal/RelativeRelation.lean#L77)

## Adding a parameter-domain conjunct

```alloy
sig A, B {}
pred p[x:B->B] { no none }
pred earlier[x:B->B] { x in B->B }
pred repaired[x:B->B] { no none }
check { let r = (A+(B-B))->B | p[r] iff earlier[r] } for 3
check { let r = (A+(B-B))->B | p[r] iff repaired[r] } for 3
```

When both signatures are inhabited, `r` contains an `A->B` tuple. The original predicate returns true on that argument. The earlier backtranslation added `x in B->B` to the constant body. The repaired backtranslation is `none = none`. Both versions scored the two open predicates `5/5`; the solver check on the emitted body exposes the error. [Binary callable matrix and native witness](../../../../src/is/fivefivefive/CanDis/RexGenJoinsTest.java)

## Narrowing a quantified domain inside a call

```alloy
var sig A {}
sig B {}
pred p[x:B] { some y:x | y != B }
pred earlier[x:B] { some y:B | y in x and y != B }
pred repaired[x:B] { some y:x | y in x and y != B }
check { let r = A'+(B-B) | p[r] iff earlier[r] } for 3 but 1..3 steps
check { let r = A'+(B-B) | p[r] iff repaired[r] } for 3 but 1..3 steps
```

An atom from `A'` can witness the original existential while the search over `B` misses it. The earlier producer assigned `0/0` and equal certified observations to `p` and `earlier`. Retaining the source domain `x` gives `13/13` and distinct observations. The regression also checks a domain obtained through a function call, a primed signature domain, and the effect of empty actuals on moving `all` across conjunction. [Backtranslation round trips](../../../../src/is/fivefivefive/CanDis/RexGenJoinsTest.java) · [Quantifier lifting guards](../../../../src/is/fivefivefive/CanDis/core/NormalForm.java)
