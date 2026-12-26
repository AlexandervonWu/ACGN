# Conditional expansion under overflow checks

Static coupling review against v3.8 at `9e7c51c8`. The 25 original witnesses were reproducible by expanding branches on the resolved Alloy source alone. With modular arithmetic at the same four-bit bound, the differences disappeared. Larger bitwidths by themselves do not establish that arithmetic is total.

## Places that can expand a branch

| Site | Dependency and decision |
|---|---|
| `NormalForm.rewriteBranchConnectives` | Called before, between and after prenex passes. Retain implication, equivalence and Boolean conditional nodes whose operands may overflow. |
| `NormalForm.toNNF` | Can re-expand all three. Reuse its retained-node path, including a surrounding negation where needed. |
| `NormalForm.prenexWithBoundaryAllowance` | Can expand an equivalence or inject negative polarity into an antecedent. Process the operands in their own scopes using the existing opaque path. |
| `EGraphNode.saturateOnce` | Has a second implication rewrite after the certification snapshot. Apply the same condition to keep the live and certification matrices consistent. |
| `CanonicalBacktranslator.childFormulaParts` | Serves infix operators, calls and ordered operands. Only a conjunction can discard true by this identity. In particular a retained implication with a true consequent must keep it. |

`BranchExpansion` is a package-private query on the existing graph. The FORBID check inspects arithmetic, comparisons, casts, cardinalities, sums and opaque calls. A [resolved local predicate](CallExpansion.md) can carry evidence that its body and every dependency are free of arithmetic. Other calls stay opaque. The traversal deduplicates nodes by identity. It does not cross temporal REF boundaries or provide a complete analysis of definedness. The separate AlloyTerm ablation engine does not participate in this preparation route.

This restriction changes both engines' inputs. It leaves Boolean authority checks, serialization, the modular profile and solver options intact. The [Lean file](Branches.lean) proves when explicit negative occurrences suffice for the classical expansions and gives abstract countermodels without that premise. The theorem for a retained connective assumes equivalent operands. The model makes no claim to formalize the internals of the Alloy translator.

## Test coupling

`EGraphSaturationTest` originally used synthetic opaque calls for both total truth atoms and actual call machinery. The classical expansion fixtures need total atoms under the same profile as their children. They now use a unary multiplicity test on an uninterpreted relation or its join with the argument. The original mutation, cross-thread, scope and polarity assertions are unchanged. Existing malformed-call tests continue to use CALL.

`BranchReplayRegressionTest` compares a real three-by-three relation with its four-bit and six-bit bounds. It requires counterexamples for all three explicit expansions at four bits in FORBID, plus absence of a difference in the wider and modular controls. It also checks a retained opaque call with a true consequent, the emitted formula, key separation and equal positive distances. Call controls require recovery of zero distance for safe branches in both engines. They require retention for direct and transitive arithmetic, unexamined calls, recursive bodies and hidden temporal operands. The actual corpus witness involving a call uses an Int argument and an addition in the callee.

## Which operators survive normalization?

Under the default profile, a purely relational `some A implies some B` still becomes `no A or some B`. Equivalence between those operands becomes `(no A or some B) and (no B or some A)`. In v3.8.1 the presence of any call kept the connective. For example, given `pred helper { some A }`, the follow-up can expand both `helper[] implies some B` and `helper[] iff some B`. The expanded formulas still call `helper`. If its body is `#r > 0`, the guard retains the connective.

This restriction affects the prepared structure and can affect distances. In the Lean model, `implies_total` requires a complement only for the antecedent. The Java guard checks both sides. For `iff_total`, both sides must have complements. The current implementation deliberately leaves some safe expansions unused.

A direct comparison of the two JARs illustrates the tradeoff. With `sig A { r: set A }`, a scope of three permits nine tuples in `r`, while the largest positive signed four-bit integer is seven. With overflow forbidden, Alloy found differences between `#r > 0 implies no A` and its v3.8 expansion, and likewise for `(#r > 0) iff (no A)`. Both retained forms passed at the same bounds. The controls in `BranchReplayRegressionTest` also check wider integers and modular arithmetic.

## Historical comparison of v3.8 and v3.8.1

These observations precede the call expansion fix. In the matched additional dataset, consider only declarations that parsed after printing in both builds, had the same resolved source text, and used no whole-predicate rule in either build. Count source bodies with exactly one occurrence of the specified operator and none of the other. Exclude string literals and if-then-else expressions from the source and both outputs. These are counts by path, including copies. An absent operator can reflect either expansion or simplification.

| Source operator | Eligible bodies | In the printed v3.8 result | In the printed candidate result |
|---|---:|---:|---:|
| `implies` | 17,741 | 0 | 1,299 |
| `iff` | 5,741 | 0 | 4,104 |

Of the 4,104 retained equivalences, 3,215 resolved source bodies were simply an equivalence between two named local predicates. This explains why call-heavy models exhibit many retained equivalences.
