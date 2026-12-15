# Checking the whole-predicate proofs

Run this command at the repository root with Python 3.10 or later and
Elan's Lean 4.36.0 toolchain installed. It works offline and builds in
fresh temporary directories.

```sh
python3 -B scripts/predicate_rules/proofs.py
```

The [checker](../../../scripts/predicate_rules/proofs.py) compiles all 38
modules here and in [proofs](../proofs) with warnings as errors. It replays
each module with `leanchecker`, inspects transitive axiom dependencies and
compares the source and declaration digests with [audit.json](audit.json).
The 2,012 named theorems include supporting lemmas and countermodels.
The audit covers 5,282 declarations including compiler-generated auxiliaries.
It permits only `Classical.choice`, `Quot.sound` and `propext` as axiom
dependencies. Two generated constructor-index implementations in
`SideRules` have no axiom dependencies and are the only allowed unsafe
runtime helpers. Five source controls and two compiled controls test rejection
of proof escapes and local axioms.

## Looking up a whole-predicate statement

Search for `theorem r` followed by the full SHA-256 key. The digest covers
the UTF-8 text after the theorem name and its separating space up to the
space before `:= by`. It includes the hypotheses, both formulas and line
breaks. The checker verifies that each statement has the expected key and
role in the [development ledger](../development.csv.gz).

| Modules | Distinct statements | Development paths |
| --- | ---: | ---: |
| `Statements*.lean` | 1,158 | 2,908 |
| [Continuation](Continuation.lean) | 87 | 246 |
| [OrderedPairs](OrderedPairs.lean) | 28 | 81 |
| [Products](Products.lean) | 2 | 6 |
| [OpenCertificates](../proofs/OpenCertificates.lean) without arithmetic | 76 | 96 |
| OpenCertificates with four-bit arithmetic | 3 | 3 |
| OpenCertificates countermodels | 4 | 7 |

The first four rows contain the complete Lean sources emitted by the
ACGN-4B residual, continuation, ordering and product proof generators.
The residual statements are sorted by digest in batches of 72. Each file's
suffix gives the zero-based offset of its first statement. All 20 generated
source digests agree with their original proof receipts.

The audit checks generalized headers against the original keys. It checks 12 [arbitrary-time proofs](../proofs/PastPatterns.lean) and three [width generalizations](../proofs/GeneralCount.lean). It separately checks 21 [refutations of arbitrary-time extensions](../proofs/LaterTimeCounterexamples.lean). These refutations preserve the underlying laws at time zero.

Only the 1,354 indexed equivalences can justify positive matches through this index. The four
existential refutations give counterexamples to proposed equivalences.
The proofs establish the translated statements under their hypotheses.
The mapping from Alloy syntax and command context to Lean, including
checks of those hypotheses, remains a separate implementation obligation.
