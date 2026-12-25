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

`BranchExpansion` is a package-private query on the existing graph. The FORBID check inspects arithmetic, comparisons, casts, cardinalities, sums and opaque calls. Call metadata supplies no arithmetic summary. Keeping a call can therefore retain a branch that happens to be total. The traversal deduplicates nodes by identity. It does not cross temporal REF boundaries or provide a complete analysis of definedness. The separate AlloyTerm ablation engine does not participate in this preparation route.

This restriction changes both engines' inputs. It leaves Boolean authority checks, serialization, the modular profile and solver options intact. The [Lean file](Branches.lean) proves when explicit negative occurrences suffice for the classical expansions and gives abstract countermodels without that premise. The theorem for a retained connective assumes equivalent operands. The model makes no claim to formalize the internals of the Alloy translator.

## Test coupling

`EGraphSaturationTest` originally used synthetic opaque calls for both total truth atoms and actual call machinery. The classical expansion fixtures need total atoms under the same profile as their children. They now use a unary multiplicity test on an uninterpreted relation or its join with the argument. The original mutation, cross-thread, scope and polarity assertions are unchanged. Existing malformed-call tests continue to use CALL.

`BranchReplayRegressionTest` compares a real three-by-three relation with its four-bit and six-bit bounds. It requires counterexamples for all three explicit expansions at four bits in FORBID, plus absence of a difference in the wider and modular controls. It also checks a retained opaque call with a true consequent, the emitted formula, key separation and equal positive distances. The nullary call test checks retention only. The actual corpus witness involving a call uses an Int argument and an addition in the callee.
