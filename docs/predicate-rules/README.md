# Whole-predicate rewrites in CanDis v3.8

The default normalizer extracts a representative for a **closed, resolved predicate**. A theorem may use the declarations of its model. The normalizer also checks time-invariant facts in the resolved model and enforces the integer profile. A carrier cap or an initial-time assumption requires the fixed command path. See the [review of all 476 residual pairs](residual-review.md).

## Which representation to use

* [PredicateNormalizer](../../src/is/fivefivefive/CanDis/augmentation/rules/PredicateNormalizer.java) generates smaller typed alternatives, rebuilds each proposal with fresh binders, and checks the instantiated law and all declaration premises. The 2,812 directed templates cover 1,331 indexed equivalences. Of these, 1,298 work from declarations alone. The other 33 use a total order (29), signal coverage (1), a disjoint inhabited carrier (1) or a positive integer width (2). Templates are proposals. A fresh lookup of the complete proposition authorizes each indexed step. A strict order prevents cycles.
* `Canonical.prepare` joins proof-related nullary predicates in a resolved visitor forest. `Canonical.prepareTogether` exposes the selected roots and the proof identifiers for a pair. Both retain equalities established by the underlying relational and binder normalizer when only one side simplifies. Fast and Certified operate on the selected IR. The batch checks equality of their distances and equality of the two structural keys on every zero.
* `CanonicalAlloyPipeline.normalizeForCommand` returns two canonical values for a specified check ordinal. The remaining 23 indexed laws and the bounded count rules need this contextual path. Every command hit requires a native UNSAT replay of the equivalence check with the same resolved scope, bitwidth, temporal frame and proof witness. An UNSAT result alone cannot select a rule. For example, `#A > 0` and `some A` share a key at a carrier bound of seven with four-bit integers. At eight atoms the count can wrap, so the rule cannot join them.
* Retrieval uses `Canonical.prepareIndependent` for each source so a co-located oracle cannot determine the query representation. Each reference pool then closes its direct equalities and its applicable whole-predicate proofs transitively. The pool exports a structural representative per class, and a command representative only if the whole pool has a common context. A representative is an actual stable form selected by tree size, digest and then the form itself. These keys are local to the selected declarations or pool. Adding another equivalent member can change the selected form.

The implementation does not claim confluence for arbitrary Alloy programs or completeness beyond the registered proof patterns. In particular, an equivalence of entire predicates cannot automatically be substituted beneath an arbitrary binder.

## What runs

* [Tuple classifiers](../../src/is/fivefivefive/CanDis/augmentation/ScopedClassifier.java) first lower to a universal formula over the resolved carrier. This phase runs once before decreasing extraction. The [arm](../section3-repair-audit/formal/AdaptiveClassifierArms.lean), [witness](../section3-repair-audit/formal/AdaptiveFiberWitness.lean) and [projection](../section3-repair-audit/formal/AdaptiveClassifierProjection.lean) lemmas cover comprehension, split directions and distinct incident atoms. Arithmetic tests cannot use this route.

* [EscapeAlternatives](../../src/is/fivefivefive/CanDis/augmentation/rules/EscapeAlternatives.java) covers five additional static laws. Four other laws already follow from relational and Boolean simplification. The change of an absorbed disjunct follows by reducing both expressions to the shared nonemptiness condition.

* [Static patterns](../../scripts/predicate_rules/first/README.md) include 42 guarded rules and 58 families with 501 Lean equivalences. A shared substitution must satisfy the declaration premises for both formulas. Quantifier projections preserve binder identity. Count-to-multiplicity rules use effective carrier bounds, including the stricter signed threshold for positivity.
* [PredicateTheorems](../../src/is/fivefivefive/CanDis/augmentation/rules/PredicateTheorems.java) reconstructs a closed statement in the supported relational and temporal fragment. It numbers signatures and fields by first use, tracks lexical bindings, resolves calls, and emits the required declaration premises. Finite walks use finite Alloy carriers. Ordering needs a resolved total order, and signal coverage needs a matching conjunct in the model facts. The [general count proofs](proofs/GeneralCount.lean) cover two laws at any positive width and one signed test at widths of at least three bits. The latter stays scoped. Unsupported expressions or missing premises leave the structural result available.
* [TheoremIndex](../../src/is/fivefivefive/CanDis/augmentation/rules/TheoremIndex.java) contains the SHA-256 keys of 1,354 whole equivalences. Keys cover both propositions and all hypotheses. The [generator](../../scripts/predicate_rules/index.py) reads the Lean declarations and excludes the four existential countermodel statements. No corpus path or correctness label selects a rule.
* [CommandComparison](../../src/is/fivefivefive/CanDis/augmentation/CommandComparison.java) checks every command match against Alloy and aborts on a contradiction. Lean checks the propositions. The Java interpretation of resolved Alloy syntax, the extraction of premises, and the solver remain part of the trusted implementation.

## Check the proofs and readers

Run from the repository root with JDK 17, Python 3.10 or newer and Elan's Lean 4.36.0 toolchain installed.

```sh
bash scripts/predicate_rules/check.sh --development
```

The [Lean audit](generated/README.md) includes the generated statements and their supporting lemmas. The tests compare stable forms for all 42 side rules and 501 ranked variants. The optional development pass checks proof selection on 13,707 submissions and compares extracted forms for all 1,354 indexed theorems, using each theorem in its supported context. The [development ledger](development.csv.gz) covers 19,212 paths labeled correct, including [434 subsequently reclassified submissions](reclassification.md). These submissions informed the rules. Results on them measure coverage on the development corpus. The targeted [regression test](../../scripts/predicate_rules/ResidualReviewTest.java) compares both engines on all retained residuals and every reclassified file.

The Lean sources and pattern tooling originate in the ACGN-4B rewrite study and are distributed under its [MIT license](LICENSE). The two earlier law modules are retained as standalone dependencies. Source comments in generated files preserve their original generator names and locations.
