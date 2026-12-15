# Whole-predicate rewrites in CanDis v3.8

The default comparison first identifies a single fixed Alloy check asserting the equivalence of two closed local predicates. It retains any applicable older rule. On a miss it tries the new rules in both the student–oracle reader and the shared-command reference pool reader. Every hit requires an UNSAT replay of that check with the same effective carrier bounds, bitwidth, temporal frame and rule witness. An UNSAT result alone cannot select a rule.

The result is a command decision. It can set `comparisonDistance` to zero on that pair. Fast and Certified still compute the structural distances used for ranking. The matcher never inserts an equality under an arbitrary binder, combines unrelated commands, or changes structural fingerprints. A connected component of a reference graph is a separate count from direct matches.

## What runs

* [Static patterns](../../scripts/predicate_rules/first/README.md) include 42 guarded rules and 58 families with 501 Lean equivalences. A shared substitution must satisfy the declaration premises for both formulas. Quantifier projections preserve binder identity. Count-to-multiplicity rules use effective carrier bounds, including the stricter signed threshold for positivity.
* [PredicateTheorems](../../src/is/fivefivefive/CanDis/augmentation/rules/PredicateTheorems.java) reconstructs a closed statement in the supported relational and temporal fragment. It numbers signatures and fields by first use, tracks lexical bindings, resolves calls, and emits the required declaration premises. Finite walks use finite Alloy carriers. Ordering needs a resolved total order, and signal coverage needs a matching conjunct in the model facts. Three count statements require exactly four bits. Unsupported expressions or missing premises leave the structural result available.
* [TheoremIndex](../../src/is/fivefivefive/CanDis/augmentation/rules/TheoremIndex.java) contains the SHA-256 keys of 1,354 whole equivalences. Keys cover both propositions and all hypotheses. The [generator](../../scripts/predicate_rules/index.py) reads the Lean declarations and excludes the four existential countermodel statements. No corpus path or correctness label selects a rule.
* [CommandComparison](../../src/is/fivefivefive/CanDis/augmentation/CommandComparison.java) checks every match against Alloy and aborts on a contradiction. Lean checks the propositions. The Java interpretation of resolved Alloy syntax, the extraction of premises, and the solver remain part of the trusted implementation.

## Check the proofs and readers

Run from the repository root with JDK 17, Python 3.10 or newer and Elan's Lean 4.36.0 toolchain installed.

```sh
bash scripts/predicate_rules/check.sh --development
```

The [Lean audit](generated/README.md) includes the generated statements and their supporting lemmas. The optional development pass checks proof selection on the 13,707 misses in the companion study. The [development ledger](development.csv.gz) covers 19,212 paths labeled correct, including 131 counterexample paths. These submissions informed the rules. Results on them measure coverage on the development corpus. The full experiment independently reruns the parser, both distance engines and the native Alloy checks.

The Lean sources and pattern tooling originate in the ACGN-4B rewrite study and are distributed under its [MIT license](LICENSE). The two earlier law modules are retained as standalone dependencies. Source comments in generated files preserve their original generator names and locations.
