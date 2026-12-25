# Replaying quantified relations

## Coupling review before implementation

The CLI adapter creates the resolved source declaration, candidate and optional typed rewrite. The checker owns the comparison under legal parameter assignments, reachable facts, overflow policy and time bounds. The first source-only projection is restricted to an unused universal suffix. It cannot justify removing a variable read inside a call, changing an arrow multiplicity or erasing a live sequence.

The new code belongs in the separately compiled checker. It takes resolved expressions as input and must never mutate the module, global names, function bodies, facts, command bounds, structural keys or proof receipts. The comparison must still attempt the direct query first and retain its original error. Keep the existing unused suffix law as the first retry for its supported cases. Distinguish exact reductions, solver configuration retries and sufficient conditions in the result. Only an exact difference can report a counterexample. An inconclusive sufficient-condition query leaves the original comparison open.

### Paired quantifiers

An existential below a conjunction with independent siblings may be pulled across those siblings. The same holds for a universal below a disjunction. Preserve declaration order, including dependencies on earlier choices. Use one shared assignment for both operands, with explicit membership checks or a common declaration domain. Rebind by resolved object identity. An UNSAT result for the pointwise difference implies a pass of the original comparison. A witness to the pointwise difference alone cannot disprove equivalence of two quantified bodies. For instance two existentials can both be true with disjoint witnesses.

### Exact reductions

A nonempty family of admissible relations admits removal of a variable unused both in the matrix and in every later domain. Plain SET domains always admit the empty relation. An unrestricted universal subset test can be decided by the maximal subset for positive inclusion or by the empty subset for negated inclusion. Preserve all remaining declarations, contexts, guards and temporal scopes. Reject unsupported multiplicity and disjointness.

### Context and solver options

Skolem witnesses under an enclosing universal may depend on all enclosing choices. Deeper skolemization changes an encoding parameter of the solver. It does not justify overriding UNSAT facts or treating an uncheckable module as having a model. Any retry must keep the facts, parameter bounds, maximum sequence length, overflow mode, bitwidth and temporal range identical. Record the option used. A failed context cannot produce a positive comparison.

The Lean laws below concern extensional predicates over arbitrary assignments. Java side conditions, tree construction, Alloy translation and bounded solver answers are separate evidence. The regression tests must contain negative as well as positive controls.

### Empty witnesses and conjunctions

A reachable fact may itself contain a positive existential over a subset domain. Before replaying that fact, check syntactically that choosing the empty relation makes its body true. A join with an empty factor, or an intersection with an empty operand, is empty. This check may descend only through supported total relation operations and scopes. The checker must first try the original facts. Retry with equivalent facts only after an actual higher-order refusal and record that retry. No source module is edited.

A conjunction of universal obligations can share a product of assignments. Every assignment space used for this product is inhabited, because the shared variables range over all subsets of typed carriers. Each individual domain restriction stays inside its own universal guard. Independent conjuncts remain in their own side of the comparison. This supports different operand orders. A mismatched pairing can make the stronger test inconclusive.

## Static coupling review for grouped and nested declarations

A second review after the printer repair found two more ways to reach the higher-order boundary. Only the checker helper needs to change. The first retry for unused suffixes, root selection, solver profile and guard producer stay fixed. The new cases are admitted only following a direct refusal. They do not invalidate previously decisive direct solver answers.

* The paired comparison currently requires one name per declaration. Alloy may group several variables under one domain, including arrows with multiplicities. A group without disjointness is a Cartesian power. Expose one slot per resolved variable, preserving order, the same resolved domain expression and the entire membership test at every slot. Refuse grouped disjointness, mutable declarations, private declarations and nonvariables. Retain bounds referring to earlier variables. Apply this decomposition only to matching ALL or SOME layers and only within the pointwise sufficient test. The projection and exact subset-reduction predicates must keep their stricter checks.
* An inner existential may occur under a universal, with a variable used only in positive nonemptiness tests. On a plain SET domain the maximum allowed relation is the bound. If the matrix is monotone under inclusion within that bound, existence is equivalent to testing the bound. Only accept a positive SOME test on the chosen variable or a restriction of that variable by a fixed plain relation, optionally conjoined with repetitions of its exact own membership. Compare the resolved bound by identity and require a single name, no later dependency and no multiplicity-bearing arrows. A local let substitutes the maximal relation without rewriting source names, altering unrelated conjuncts or crossing a temporal boundary. Refuse negative polarity, tests of cardinality one, calls, counting and unsupported operations.

See [QuantifierFamilies.lean](QuantifierFamilies.lean). The group proofs peel an arbitrary finite assignment vector under a domain predicate. The matrix can include the entire remaining telescope. The maximal-witness proof is relative to the admissible interval, since the redundant membership guard need only hold on that interval.

### Alternating declarations

Some matrices still contain a quantified relation after exposing one universal block. A separate, sufficient comparison can check a universal block followed by an existential block. The universal guard includes its declaration membership and can also include an explicit membership antecedent. Preserve each dependent inner domain under its enclosing bindings. Expose one row of the two shared products inside the comparison. The inner product is inhabited even for an empty carrier because each choice ranges over all subsets. This matters when the outer guard is false. Require equal numbers and types of slots at both levels, no disjointness and a common quantifier order. Keep the original pointwise test for other forms. A SAT result for this query is still inconclusive. No producer, context or verifier dependency is added.

### General guard transport for a single nested path

The larger rerun also reaches nested universals behind disjunctions or implications, grouped disjoint binders and local names for relation expressions. Repeatedly peeling **one selected branch** is sufficient here. The independent sibling formulas are fixed for each outer environment. Conjunction, disjunction and the consequent of implication act monotonically on the selected branch. Both quantifiers commute with such contexts over an inhabited space of unrestricted choices. Do not descend under negation, into the condition of implication, through a call, into a let definition, or under a comprehension or counting operator. A let body may be traversed while preserving its original binding. Never lift two siblings as a single path.

The previous proposal to handle ordinary groups only is too conservative on an explicitly disjoint group. Splitting such a group without recording disjointness would be incorrect. Keep a simultaneous group guard with the resolved pairwise disjointness predicate, plus the membership and multiplicity of every name. The matrix guard for a group is implication for ALL and conjunction for SOME. The group law allows the same extra joint condition on the vector. For an earlier domain guard to pass a later quantifier, use the same monotone-context law. Check the quantifier kind and covering type slot by slot. An empty relation inhabits every covering slot even when it fails a particular domain guard.

Implement this in a separate script helper using the membership constructor from RelationReplay. Trigger it only on an unresolved direct higher-order refusal, after existing exact and sufficient checks. Reuse the original parameter binding, solver and output evidence. Keep the single-name checks on all exact reductions. The maximal-witness proof above describes an alternative sufficient set of conditions. The nested path method covers restrictions without introducing an extra maximal-witness Java rule.

### Checked extensions for time and uniqueness

* A shared temporal wrapper is a context on truth at trace positions. Accept only matching leading ALWAYS or EVENTUALLY on parameter-free predicates and check the unwrapped quantified difference at **every** reachable state of the original bounded trace. A choice is bound at that state. Temporal operators below the quantifier keep reading that same assignment. A mutable carrier can differ at the next state, so never move a bound through a temporal operation. Keep the checker scope, reachable facts and temporal options unchanged. For a predicate without an outer wrapper, use the same all-states check directly.
* Within the path helper only, a consecutive block can end in grouped singleton declarations. Include them when matching a maximal run of one quantifier kind. If lengths differ, an unused name in an ordinary non-disjoint subset declaration can be omitted if it is absent from the body and every later bound. Such slots have an empty choice in every environment, as in the existing unused-declaration law. Retain all used names and all multiplicity guards.
* A counted binder is distinct. For exactly one unrestricted subset satisfying an independent condition, the condition must hold and the upper bound must be empty. Otherwise either there is no witness or the empty and full subsets are distinct witnesses. Support only the exact one-variable case with total independent membership tests, optionally conjoined with the same membership guard on that variable. Refuse other uses, cardinality bounds, disjointness and uncertain identities. This exact check belongs in the existing reduction traversal, without changing the printer or admitting ONE to the prefix comparison.

### Evidence and negative controls

The producer, context solver and CLI do not read comparison receipts. The comparison checker writes a law identifier for a successful exact reduction, and the tests and comparison audit read it. Record every applied law, including the uniqueness law when appropriate. Keep the unannotated reduction entry point for context handling and unit tests. This change affects diagnostics only. Exercise grouped disjointness, changes to a joint constraint, alternation, uniqueness with an empty and a nonempty carrier, temporal wrappers and a differing later state through the existing comparison API.
