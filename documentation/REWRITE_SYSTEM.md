# CanDis Rewrite System

This specification documents the structural equivalence theory used by canonical pipeline v45 in **CanDis v3.7**. It describes how an Alloy predicate is normalized into a temporal tree of prenex normal forms whose matrices are saturated slotted e-graphs, how the **Fast Rewrite IR** and **Certificate-Integrated IR** relate, and where the unconditional rewrite theory stops.

- **Fast Rewrite IR** executes the staged normalization pipeline described below and computes the reference repair distance (`D = D_temporal + D_bindings + D_matrix`).
- **Certificate-Integrated IR** adapts the normalized phases through `TheoryAlloyAdapter` into typed flexible-arity slotted e-graphs (`Seq`, `Bag`, `Set`, `One` ports), admitting A, AC, ACI, binder-orbit, and congruence transitions only with checked evidence. Certificate integration strengthens the fail-closed assurance boundary; it shares the same structural equality relation and repair objective.

The rewrite theory is intentionally incomplete. A structural distance of zero certifies equality under the rules below; semantically equivalent predicates outside these rules retain positive structural distance. Equivalences that depend on a particular Alloy command's bounds or integer bitwidth are handled separately by fixed-command checks rather than unconditional canonical keys ([proven rewrite rules](../docs/proven-rewrite-rules.md)).

The v3.7 release inventory lists the supported equations, their guards and source dispatch paths, including the earlier families. [Canonicalization beyond alpha-renaming and ACI](../docs/experimental-results/v3.7/canonicalization-rewrites.md)

## Bootstrap Theory and Optional Augmentation

For each build, `BootstrapTheoryR0.current()` fixes the starting rewrite theory by hashing the producer, Alloy and parser runtime images, theory identifier, and toolchain metadata. The default canonical pipeline is strictly R0-only. Semantically equivalent pairs with positive structural distance can optionally be inspected by the adaptive augmenter ([design notes](../docs/adaptive-equivalence-augmentation.md)), which requires exact local evidence, guarded anti-unified schemas from multiple witnesses, and independent Alloy/Lean validation while keeping equality admission separate from rewrite orientation.

## Canonical Representation

For an input predicate `P`, normalization constructs a temporal tree of phases:

```text
Canonical(P) = TemporalTree(Phase_0, ..., Phase_n)

Phase_i = (temporal label, parameter bindings, prenex bindings,
           saturated matrix e-graph, child phases)
```

Each prenex binding is stored as a `QuantiVar` tuple:

```text
(slot, source name, quantifier, cardinality, primitive carrier,
 disjointness class, binding path)
```

Canonical equality and distance depend on the canonical slot and descriptor fields (`quantifier`, `cardinality`, `primitive carrier`, `disjointness class`, `binding path`). Positional predicate parameters also retain their declared relational type. Changing a parameter from `U -> U` to `U -> V` costs one declaration edit in both production metrics. Renaming the parameter costs zero. The source name supports diagnostics, backtranslation and human-readable edit paths.

## Ordered 15-Step Pipeline

Rule ordering is part of the specification. `IRAgent` first partitions the temporal skeleton, then normalizes phases parent-first:

1. Build the MASG and translate nodes into `EGraphNode` objects.
2. Partition each temporal operand into its own child `NormalForm`, leaving a temporal reference in the parent matrix.
3. Strip internal `<END>` markers and dangling wrappers.
4. Alpha-normalize every lexical binder into scope-aware canonical slots.
5. Beta-reduce `let` bindings with capture-avoiding substitution.
6. Eliminate formula-level `implies`, `iff`, and Boolean `ite`.
7. Push matrix-local negations into Negation Normal Form (NNF), including atomic and quantifier duals.
8. Prenex eligible formula quantifiers within the current temporal phase.
9. Record the carrier, cardinality and disjointness. Lower a complex quantified domain to a matrix membership guard when its ambient carrier contains the actual domain at that state. Preserve the source range locally when that containment is unknown. A callable parameter declaration contributes its interface metadata.
10. Re-eliminate branch connectives introduced by domain guards and re-run NNF.
11. Flatten and canonicalize associative operators according to their licensed port law.
12. Saturate matrix e-classes to a bounded fixed point and register admissible binder-block swap generators.
13. Push negations across temporal references by dualizing child-phase temporal labels and negating child matrices.
14. Recursively normalize child phases with ancestor bindings in scope.
15. Prune unreachable e-classes after full temporal-tree normalization.

Prenexing is strictly phase-local except for the guarded source rule `R0-BIND-003`, which runs before alpha-renaming to rewrite `all x: S | always P[x]` to `always (all x: S | P[x])` only when the parser authenticates `S` as a static signature, each binding has multiplicity `one`, and the `always` phase is unshared ([proven rewrite rules](../docs/proven-rewrite-rules.md)). Descendant phases may reference ancestor slots without lifting quantifiers across temporal boundaries.

Moving a quantifier across a Boolean connective can require proof that its carrier is inhabited. The measured implementation checks the enclosing declaration’s parsed source binding. In six Alloy4Fun submissions this check kept an existential inside an implication. [Measured effects on ranking](../docs/experimental-results/v3.5/ranking-changes/README.md) · [Source-aligned multiplicity edits](../docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)

## Structural Rewrites

### Alpha normalization

Every lexical binder receives a fresh internal slot prior to substitution or prenexing. Variable occurrences resolve against lexical scope so shadowed source names stay distinct. The resulting `_qN` slot and binding-path De Bruijn key are independent of source spelling:

```alloy
all x: S | P[x]
all y: S | P[y]
```

produce identical canonical bindings and matrix shapes.

### `let` beta reduction

```text
let x = E | P[x]  ->  P[E]
```

Substitution is capture-avoiding; inner `let`, quantifier, comprehension, predicate, and function binders shadow outer bindings.

### Branch connective elimination

Executed before prenexing so negative polarity in implication antecedents or `ite` conditions propagates into quantifiers:

```text
A implies B          ->  (not A) or B
A iff B              ->  ((not A) or B) and ((not B) or A)
if A then B else C   ->  (A and B) or ((not A) and C)
```

The `ite` rule applies exclusively to formula-valued conditionals; expression-valued conditionals are left intact.

## Negation Normal Form

### Boolean rules

```text
not (not A)          ->  A
not (A and B)        ->  (not A) or (not B)
not (A or B)         ->  (not A) and (not B)
not true             ->  false
not false            ->  true
```

De Morgan rules generalize across flexible-arity child lists.

### Atomic duals

| Operator | Negated dual |
| --- | --- |
| `=` | `!=` |
| `!=` | `=` |
| `>` | `<=` |
| `>=` | `<` |
| `<` | `>=` |
| `<=` | `>` |
| `in` | `not in` |
| `not in` | `in` |
| unary `some` | unary `no` |
| unary `no` | unary `some` |

Parser opcodes `NOT_GT`, `NOT_GTE`, `NOT_LT`, and `NOT_LTE` reduce to the matching positive comparison when surrounding negation is absorbed.

### Temporal duals

```text
not always A             ->  eventually (not A)
not eventually A         ->  always (not A)
not historically A       ->  once (not A)
not once A               ->  historically (not A)
not (A until B)          ->  (not A) releases (not B)
not (A releases B)       ->  (not A) until (not B)
not (A since B)          ->  (not A) triggered (not B)
not (A triggered B)      ->  (not A) since (not B)
```

Binary temporal operands are represented as paired child phases (e.g., `UNTILL` and `UNTILR`) and recombined during distance computation and backtranslation. `BEFORE` and `AFTER` are not given an unsupported negation dual.

## Quantifier Rules

### Negation duals

```text
not (all x: S | P)    ->  some x: S | not P
not (some x: S | P)   ->  all x: S | not P
not (no x: S | P)     ->  some x: S | P
not (one x: S | P)    ->  notone x: S | P
not (lone x: S | P)   ->  notlone x: S | P
no x: S | P           ->  all x: S | not P
```

`NOTONE` and `NOTLONE` are internal `QuantiVar` quantifiers whose negations return `ONE` and `LONE`, respectively; absorbing negation into `ONE`, `LONE`, `NOTONE`, or `NOTLONE` leaves the matrix unnegated.

### Phase-local prenexing

After branch elimination and NNF, prenexable formula quantifiers lift to the current temporal phase's binding prefix (`SUM` and `COMPREHENSION` remain local expression binders). For $x \notin \mathrm{FV}(Q)$:

```text
(some x: S | P) and Q  <=>  some x: S | (P and Q)
(all x: S | P) or Q    <=>  all x: S | (P or Q)
```

Scope-aware slots prevent variable capture. On a supported prenex path, the normalizer can use `univ` as a carrier and retain the original domain as a matrix guard. If moving a quantifier across a connective requires an inhabited carrier and the enclosing bindings supply no authenticated witness, the quantifier stays in its original Boolean scope. [Measured example and ordered edits](../docs/experimental-results/v3.5/ranking-changes/README.md)

### Domains, cardinality, empty domains, and disjointness

When a declaration domain is a primitive carrier matching the variable type (e.g., `all x: one Person | P[x]`), carrier and cardinality are stored directly in `QuantiVar` without emitting a redundant membership guard. Complex domains retain a primitive carrier and move membership into the matrix:

```text
all x: D | P     ->  all x: carrier(D) | (x in D implies P)
some x: D | P    ->  some x: carrier(D) | (x in D and P)
```

Empty-domain quantifiers fold before retaining bindings:

```text
all x: none | P   -> true      some x: none | P  -> false
no x: none | P    -> true      one x: none | P   -> false
lone x: none | P  -> true
```

Constant-body quantifiers whose truth value is carrier-independent likewise fold in the shared ablation normalizer (`all x: S | true -> true`, `some x: S | false -> false`, `no x: S | false -> true`, `one x: S | false -> false`, `lone x: S | false -> true`, `notone x: S | false -> true`, `notlone x: S | false -> false`), whereas `some x: S | true` and `all x: S | false` are retained because they depend on whether `S` is nonempty. Each `disj` declaration group receives a distinct positive disjointness-class identifier.

## Flexible-Arity Port Algebra

Operators receive explicit container laws rather than ad-hoc flattening:

| Alloy operation | Algebraic law | Container port |
| --- | --- | --- |
| Formula `and`, `or` | ACI | `SET` (flat) |
| Relational `+`, `&` | ACI | `SET` (flat) |
| Integer `+`, `*` | AC (profile-gated flattening) | `BAG` |
| Relational join `.` | A (typed interior-arity guard $\ge 2$) | `SEQUENCE` |
| Plain relational product `->` | A | `SEQUENCE` |
| `=`, `!=`, `<=>` | C (binary, non-flat) | fixed arity |
| All other operators | structural | fixed arity |

- **`SEQUENCE` (A):** flattens licensed nested occurrences while preserving order. For relational join `.`, flattening requires each interior operand to have retained arity $\ge 2$; an interior unary operand preserves source association ([`DependentChainTheory.java`](../src/is/fivefivefive/CanDis/theory/DependentChainTheory.java)).
- **`BAG` (AC):** flattens where licensed and orders canonically while preserving operand multiplicities. Under signed fixed-bitwidth Alloy arithmetic with overflow rejection, flattening is disallowed unless modular arithmetic is licensed.
- **`SET` (ACI):** flattens, orders canonically, and deduplicates identical e-class invocations.

```text
(A and B) and A       -> SET[AND]{A, B}
(R + S) + R           -> SET[PLUS]{R, S}
(i + j) + i           -> BAG[IPLUS]{i x 2, j}
(A.B).C               -> SEQUENCE[JOIN]{A, B, C}   (when interior arity >= 2)
```

## Bounded Matrix Saturation

After variadic normalization, reachable matrix e-classes saturate to a bounded local fixed point (at most 32 iterations), retaining alternatives within the same e-class.

### Boolean identities, complements, and defensive implication rules

```text
A and A          -> A          A or A           -> A
A and true       -> A          A or false       -> A
A and false      -> false      A or true        -> true
A and not A      -> false      A or not A       -> true
false implies A  -> true       true implies A   -> A
A implies true   -> true       A implies false  -> not A
```

Complement detection matches normalized atomic duals (e.g., `x in S` vs. `x not in S`) over identical e-class invocations.

### Relational identities

```text
x in none        -> false   (when x is proved nonempty, e.g., one/some binding)
x not in none    -> true    (when x is proved nonempty)
none in none     -> true
none not in none -> false
x in univ        -> true    (when x is supported in the current universe)
R + none         -> R       R & none -> none
R + R            -> R       R & R    -> R
```

A quantified declaration of multiplicity `one` or `some` can establish nonemptiness. A callable may receive an empty actual argument even with a `one` formal. It may also receive a value that overlaps the declared signature and extends beyond it. Carrier and multiplicity rewrites must establish their premises for the actual value. A mutable signature’s next-state atoms or a captured binder from an earlier state can be outside the current `univ`. [State-relative membership laws and counterexamples](../docs/section3-repair-audit/formal/RelativeRelation.lean) · [Source-level regressions](../src/is/fivefivefive/CanDis/AlloySourceRuleRegressionTest.java)

### Boolean and relational lattice normalization

Absorption operates as a local submultiset rewrite on flexible-arity containers, removing only the absorbed dual-container sibling while retaining unrelated siblings:

```text
A and (A or B)  -> A        X and A and (A or B) and Y  -> X and A and Y
A or (A and B)  -> A
R & (R + S)     -> R        X + R + (R & S) + Y         -> X + R + Y
R + (R & S)     -> R
```

Distributivity is oriented strictly toward factoring so repeated saturation cannot oscillate:

```text
(A and B) or (A and C)  ->  A and (B or C)
(R & S) + (R & T)       ->  R & (S + T)
```

See the [variadic absorption incident audit](../docs/section3-repair-audit/p0-variadic-absorption-incident.md) for the exact soundness guards.

### Parser-authenticated restriction, composition, and subset laws

When parser-authenticated exact occurrence types validate every source and constructed node, CanDis applies endpoint-preserving restriction, join-boundary, empty-binary-relation, identity, and lattice-adjunction rules:

```text
univ <: R    -> R       Carrier <: R -> R   (exact typing proves no narrowing)
R :> univ    -> R       R :> Carrier -> R   (exact typing proves no narrowing)
none <: R    -> none    R :> none    -> none
D <: none    -> none    none :> C    -> none

(D <: R).S   -> D <: (R.S)    (arity(R) >= 2)
R.(S :> C)   -> (R.S) :> C    (arity(S) >= 2)
(R :> M).S   -> R.(M <: S)
(M <: R1).S  -> R1.(M <: S)   (arity(R1) = 1)
R.(S1 :> M)  -> R.(M <: S1)   (arity(S1) = 1)
R1 :> M      -> M <: R1       (arity(R1) = 1)
```

For an ordered join, each surviving coordinate retains any bound established for that coordinate in every tuple of its supplying operand. This can justify a membership fold or the carrier of a quantified domain even when the other operand is an opaque call. A projection of a primed relation needs evidence that its carrier still contains the projected atoms in the observing state. [Lean column-support laws](../docs/section3-repair-audit/formal/RexGenJoins.lean#L174)

For an authenticated empty binary relation `E`, `~E` and `^E` normalize to typed empty and `*E` normalizes to authenticated `iden`. Certified invocation identity yields `R in R -> true`, `R = R -> true`, `R not in R -> false`, and `R != R -> false`. Equal-arity structural subset proofs and lattice adjunctions normalize:

```text
R in R + S               -> true       R & S in R        -> true
R - S in R               -> true       (D <: R) in R     -> true
(R :> C) in R            -> true
(R1 + ... + Rn) in T     -> (R1 in T) and ... and (Rn in T)
R in (T1 & ... & Tn)     -> (R in T1) and ... and (R in Tn)
(R1 + ... + Rn) not in T -> (R1 not in T) or ... or (Rn not in T)
R not in (T1 & ... & Tn) -> (R not in T1) or ... or (R not in Tn)
```

Removing a restriction to `univ` requires support in the current universe. A mutable signature can justify a restriction only at the state for which its bound is known.

The unsound converses (`R in S + T` or `R & S in T` splitting into disjunctions) are never admitted.

### Relational algebra from RexGen

CanDis v3.7 applies four additional production families during typed normalization and e-class saturation. They generalize the set, product, join and path equations in Wang et al. For example, `(^r).(^r)` and `(^r).r` both normalize to `r.(^r)`, which describes paths of length at least two. For any binary `s`, `*((*r)-s)` and `*((^r)-s)` agree because the inner closures differ only on the current identity. The catalog lists the type, endpoint and witness premises for every covered rule. [Published chapter](https://doi.org/10.1007/978-3-319-91271-4_8) · [Equations and table coverage](../docs/rexgen-relational-rewrites.md)

## Slotted E-Graph Equivalence

Matrix e-nodes store child invocations `EClassRef(classId, slotRenaming)` rather than embedded child trees. `RenamedIdUnionFind` composes slot renamings during class merges, and each e-class tracks a finite `SlotPermutationGroup` generated by admissible adjacent-binder swaps (matching quantifier, cardinality, primitive carrier, disjointness class, and dependencies). Effective slot supports are recomputed after every rewrite so simplifications like `A or not A -> true` contract unused slots automatically.

## Canonical Invariants and Repair Distance

After normalizing a well-formed predicate:

- no internal `<END>` wrapper remains;
- formula-valued `let`, `implies`, `iff`, and Boolean `ite` are eliminated;
- prenexed formula bindings live in phase-local `QuantiVar` lists (`SUM` and `COMPREHENSION` stay local);
- surviving negations sit only above irreducible or unsupported atoms;
- source variable names do not affect canonical equality, and separate `disj` groups remain distinct;
- `SET` deduplicates, `BAG` preserves multiplicity, and `SEQUENCE` preserves order.

`CanonicalDistance` evaluates `D = D_temporal + D_bindings + D_matrix`. Alpha-renaming and every rule above have zero cost; unmatched temporal phases, binder edits (insertion, deletion, or descriptor change), and unmatched matrix nodes contribute positive cost.

## Implementation Map

- Pipeline driver: [`IRAgent.java`](../src/is/fivefivefive/CanDis/ir/IRAgent.java)
- Phase normalization and prenexing: [`NormalForm.java`](../src/is/fivefivefive/CanDis/core/NormalForm.java)
- Slotted e-nodes and local saturation: [`EGraphNode.java`](../src/is/fivefivefive/CanDis/core/EGraphNode.java)
- Binding descriptors: [`QuantiVar.java`](../src/is/fivefivefive/CanDis/core/QuantiVar.java)
- Renamed-ID union-find: [`RenamedIdUnionFind.java`](../src/is/fivefivefive/CanDis/core/RenamedIdUnionFind.java)
- Slot symmetry groups: [`SlotPermutationGroup.java`](../src/is/fivefivefive/CanDis/core/SlotPermutationGroup.java)
- Shared ablation rule set (`canonical-equivalences-v4-current-universe`): [`AlloyRewriteSystem.java`](../src/is/fivefivefive/CanDis/core/egraph/AlloyRewriteSystem.java)
- Repair distance: [`CanonicalDistance.java`](../src/is/fivefivefive/CanDis/core/CanonicalDistance.java)
- Certificate-Integrated pipeline: [`CanonicalAlloyPipeline.java`](../src/is/fivefivefive/CanDis/CanonicalAlloyPipeline.java)

## Rewrite-Rule Traceability and Assurance Boundary

[`docs/section3-repair-audit/rewrite-rule-traceability.tsv`](../docs/section3-repair-audit/rewrite-rule-traceability.tsv) catalogs **69 rows** (all 24 rules exported by the shared ablation rewrite system plus 45 production-only rules), linking each rule ID to Lean theorem/lemma names, `@LeanVerifiedRewrite`-annotated Java methods, and regression tests. `RewriteRuleTraceability` verifies annotation/catalog consistency, checks that Lean references resolve to theorems or lemmas without forbidden proof escapes, and verifies parity between the 24 bootstrap rows and `JavaEgglog.ruleNames()`. Claim-level obligations are tracked separately in [`requirements-traceability.tsv`](../docs/section3-repair-audit/requirements-traceability.tsv) and checked by `Section3AssuranceTraceability`.

Finite dispatch-table models additionally check parser-alias and negated-comparison switches (with `EGraphNode.dualOf` checked over its narrower ordinary-comparison slice). Neither catalog connectivity nor table parity constitutes a general Java-to-Lean bytecode refinement proof; open refinement diagnostics remain documented in the audit records.

## Executable Regression Suites

After compiling `src/` into `$build_dir` as shown in the [implementation guide](README.md#building-and-testing-workspace-changes):

```bash
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.EGraphSaturationTest
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.ablation.EGraphAblationTest
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.CanonicalBacktranslatorTest
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.AlloySourceRuleRegressionTest
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.RewriteRuleTraceability .
```

## Scope of the Rewrite Theory

CanDis is a structural canonicalizer and repair-distance engine, not a complete Alloy theorem prover. It does not synthesize arbitrary relational-algebra proofs, general transitive-closure identities, or user-defined predicate unfoldings. Unsupported operators remain structural, and bounded Alloy model checking provides separate semantic validation.
