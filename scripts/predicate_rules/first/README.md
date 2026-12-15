# Whole-predicate patterns

These patterns, translations and focused controls are adapted from the
ACGN-4B side-rule study, copyright (c) 2024 N/A, under the
[MIT license](../../../LICENSE). The generated Lean source headers preserve
the original study paths. The templates here are in
[families.txt](families.txt) and [more.txt](more.txt).

Run the following command from the ACGN root with Python 3.10 or newer,
JDK 17 and Lean 4.36.0 installed through elan.

```sh
python3 -B scripts/predicate_rules/first/generate.py
```

The check renders all 42 cases of [SideRules.sound](../../../docs/predicate-rules/proofs/SideRules.lean),
compiles the Java matcher in a temporary directory, and passes the exact
resolved family patterns back to the Lean translator. It compares the
resulting source byte for byte with the two Lean files and checks the
dependencies of all 501 equivalences. It also exercises both orientations
of the matcher and runs independent Alloy checks on positive and negative
fixtures. Use `--write` to refresh the two Java registries after a proof
or template change.

The `SIDE` identifiers name steps in the Lean registry. The `RANKED` and
`MORE` identifiers name a family and a pair of zero-based variant indices.
Variant zero is the family reference. Other indices identify theorems
named `family_index` in [RankedRules](../../../docs/predicate-rules/proofs/RankedRules.lean)
or [MoreRules](../../../docs/predicate-rules/proofs/MoreRules.lean).
The two variant matches share a single substitution and must satisfy all
declaration guards. Membership in one family requires two distinct indices.

The Java extraction of AST shapes, substitutions, binder positions, command
bounds and declaration guards is trusted. Count conversions require the
actual carrier bound to be below the modulus, or below half the modulus
for signed positivity. Boolean combinations of count conversions use
exhaustive truth tables over at most six atoms. The test checks the
generated Boolean equalities in Lean. The static matcher declines mutable
models and temporal formulas. An empty result leaves other comparison
methods available.
