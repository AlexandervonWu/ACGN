# Proven rewrite rules

CanDis v3.8 applies proved rewrites by default. A structural equality may
use the resolved declarations of the input. At the root of a predicate,
the normalizer can also use verified model facts and
the integer profile. An equality that depends on the effective bounds of
a particular Alloy check stays within that check. For example, `#A > 0` and
`some A` can share a representative when the maximum size of `A` is seven
at four bits. At eight atoms the signed count can wrap, so this proof no
longer applies.

The [runtime manifest](../scripts/pipelines/v3.8.env) pins producer
`fa0511cb21a2d136e43d2ee8468a21a1fdbe0e38`. The
[proof inventory](predicate-rules/README.md) describes how the Lean
statements are connected to the Java readers.

## Find a rule

Run these commands from the repository root with JDK 17, Bash and Python 3.

```sh
bash scripts/proven-rules.sh list
bash scripts/proven-rules.sh check classified-data/trainStationNew/both/2j59AQ2mBXJ3HFHRu_inv5.als correct
```

The tab-separated list gives the rule ID, available routes and Lean theorem.
The [whole-predicate catalog](../scripts/predicate_rules/catalog.py) also
gives the guard and pattern pair or theorem file. `SOURCE_NORMALIZATION`
means the law can participate in structural extraction. `FIXED_COMMAND`
means the command reader can report it when the check meets its premises.
Rows with both labels are eligible for either route. Each match still
requires the complete typed formula and all applicable guards.

The `check` command selects a unique check label, runs Alloy and prints
JSON with predicate names, parsed-source hashes, bitwidth, trace bounds,
native outcome and command rule IDs. The example above uses the original
check named `correct`. A four-bit count can distinguish the two predicates
at a larger scope, with a counterexample in each direction. The
[correction ledger](predicate-rules/reclassified.csv) therefore places
that file in `both`. The command reader can miss an
equality that the structural normalizer already proved. An UNSAT result
alone supplies no rule ID. Use the [Java APIs](../documentation/README.md#java-apis)
to inspect the structural forms and their proof steps.

## Whole-predicate proof routes

| Family | Structural and command | Structural only | Command only |
| --- | ---: | ---: | ---: |
| `ESCAPE` | 0 | 5 | 0 |
| `SIDE` | 31 | 0 | 11 |
| `RANKED` and `MORE` | 501 | 0 | 0 |
| `CLASSIFIER:tuples` | 0 | 1 | 0 |
| Indexed Lean statements | 1,331 | 0 | 23 |

These counts describe proof entries. For the 58 ranked families the
catalog lists each variant against variant zero. A witness such as
`RANKED:fieldDomain:2-3` can join two distinct variants under one common
substitution. The indexed IDs contain the SHA-256 of the complete Lean
original statement, including hypotheses. Four-bit commands keep the three
original `FOUR_BIT_CERTIFICATE` IDs. The catalog also lists the matching
`GENERAL_COUNT` IDs for the generalized proofs. Each pair of IDs counts
once in the table. The four existential countermodels have no rewrite entries.

### Static declarations and pattern guards

The [Escape reader](../src/is/fivefivefive/CanDis/augmentation/rules/EscapeAlternatives.java)
and [static patterns](../scripts/predicate_rules/first/README.md) require
unambiguous, immutable user signatures and fields. Structural matching
rejects temporal facts and uses closed formulas in the supported fragment.
The static command reader additionally requires a fixed, non-temporal
scope. Binder positions and declaration multiplicities must match.

* The five [Escape laws](predicate-rules/proofs/EscapeLaws.lean) exchange
  differences, combine mutual inclusions into equality, absorb an
  existential into nonemptiness, remove a redundant nonemptiness guard on
  a universal, and derive equality from containment. The last step needs
  an inhabited signature (`some` or `one`) contained in a signature of
  size at most one (`lone` or `one`). Per-owner field multiplicities cannot
  supply these premises. The quantified reductions use the same unary
  domain. `P[x]` in the catalog denotes a supported formula with bound
  variable `x`. The reader excludes calls, arithmetic and temporal terms.
  Four other lemmas in the file already follow from Boolean, relational
  or binder normalization. Changing an absorbed disjunct follows by
  reducing both sides to `some A`.
* In [SideRules](../src/is/fivefivefive/CanDis/augmentation/rules/SideRules.java),
  `plain` adds no declaration premise. `single` requires a singleton
  signature, bound atom or product of singletons. `subset` requires
  `B` inside `A`, and `cover` requires both `B` and `C` inside `A`.
  `domain` bounds the field owner by `A`. `endpoints` also bounds its range
  by `B`. `target` requires either `B` or the field range inside `A`.
  These tests use the declared signature hierarchy and field types.
* [RankedRules](../src/is/fivefivefive/CanDis/augmentation/rules/RankedRules.java)
  checks `sub`, `dom` and `ran` against declarations. The guards `first`,
  `middle` and `last` bound the corresponding ternary field columns across
  all type alternatives. `partition:A:B:C` needs two distinct direct
  children `B` and `C` of an abstract `A` with no other children. A fresh
  upper parameter unused on both sides may denote the universe.
* The eleven count patterns require an effective bitwidth `w` from
  two through 32 and a justified upper bound on a unary count. `modulo` requires the
  bound to be strictly below `2^w`. `signed` requires it strictly below
  `2^(w−1)`. Unknown bounds fail the guard. Boolean combinations can use
  an exhaustive truth table over at most six atoms.

* [`CLASSIFIER:tuples`](../src/is/fivefivefive/CanDis/augmentation/ScopedClassifier.java)
  recognizes equivalent tests of membership in a selected subset. Every
  arm must classify the same row or column of the same static binary field
  by the same tuple multiplicity. A witness for distinct tuples can
  establish `not lone`. The reader checks the subset declaration and
  rejects cardinality expressions. The separate `classifier` command
  reader can compare integer thresholds under suitable bounds.

### Indexed statements

[PredicateTheorems](../src/is/fivefivefive/CanDis/augmentation/rules/PredicateTheorems.java)
reconstructs the proposition from the resolved predicates and checks its
full statement against the Lean index in both orientations. Of the
1,354 indexed equivalences, **1,298** need only declarations and the
semantics of Alloy, including its finite carriers. They hold at arbitrary
evaluation times. This group includes [12 past-time
laws](predicate-rules/proofs/PastPatterns.lean) proved for every instant
`k` with the entire history through `k` still available.

Another **33** apply to whole predicates at a model root under the
following conditions. These checks do not require a particular command.

| Statements | Condition |
| ---: | --- |
| 29 | A resolved `totalOrder` fact on the singleton ordering signature supplies the required order. |
| 1 | A matching fact conjunct of the form `all y : S \| one f.y` establishes coverage for a static carrier and a static binary field. |
| 1 | A declared nonempty signature outside a static top-level carrier supplies an atom outside that carrier. A fixed command may also supply an outside atom through a positive integer bitwidth. |
| 2 | The model profile supplies a positive integer width. The [generalized count proofs](predicate-rules/proofs/GeneralCount.lean) account for wraparound at every such width. |

The remaining **23** indexed statements require a fixed check.

* **21** hold only at the initial state. For example, `historically no Green`
  means `no Green` at that state. A later state with no green signal can
  have a green signal in its past. The structural reader requires equivalence
  at arbitrary evaluation times.
* **One** needs an inhabited universe, established by a positive integer bitwidth.
* **One** needs at least three bits for signed comparison with the literal `2`.
  At two bits the literal denotes a negative value, so even a count of zero
  fails the comparison.

## Extraction and replay

[PredicateNormalizer](../src/is/fivefivefive/CanDis/augmentation/rules/PredicateNormalizer.java)
works on closed, local nullary predicates. It rebuilds smaller proposals
with fresh binders, checks types and rechecks the proof. Descent is by
syntax-tree size, then the spelling of the binder-indexed shape. A proof
of two entire predicates does not authorize substitution under arbitrary
binders. Within a resolved visitor forest, `Canonical.prepare` can also
select a representative connected by structural proof steps or retained
IR equalities. `Canonical.prepareTogether` exposes the chosen pair and its
witnesses. Retrieval uses `Canonical.prepareIndependent` for each endpoint
so other predicates in the same file cannot choose the query's form.

The underlying normalization includes the [guarded relational
laws](rexgen-relational-rewrites.md) and `R0-BIND-003`, which moves a
universal through `always` only for a static domain with the required
binding and phase checks.

For a fixed check, [CommandComparison](../src/is/fivefivefive/CanDis/augmentation/CommandComparison.java)
requires an equivalence between two distinct local nullary predicates,
a top-level command and no growable scope. The command reader first tries
`fiber`, `difference`, `role`, `mixedRole` and `classifier` with their
typed source, cardinality and frame guards. If none match, it tries the
static patterns where applicable, then the indexed theorems. A proposed
hit requires native UNSAT and agreement on the rule IDs, carrier bounds,
bitwidth and trace bounds. A contradiction stops the run.

`CanonicalBatchTest` records structural keys, proof steps and the measured
`distance`. Each applicable `commandComparisons` entry reports zero
`comparisonDistance` for a hit and otherwise retains the structural score.
An empty list means there was no applicable check. The
[pool outputs](../documentation/README.md#reading-a-run-directory) keep
direct scores separate from the transitive structural and command classes.
The solver, parser and Java translation of Alloy premises remain trusted
parts of the implementation.

## Verify the implementation

* `bash scripts/predicate_rules/check.sh --development` uses Lean 4.36.0,
  kernel replay and dependency audits for the whole-predicate proofs.
  The Java controls compare the extracted stable forms on resolved inputs.
* `bash scripts/proven-rules/test.sh` exercises the other source readers,
  including negative cases, and checks the supporting Lean modules.
* `bash scripts/run_bounded_ci_java_tests.sh` exercises both default runners.
* `bash scripts/proven-rules/replay-default-pool.sh` checks the sealed v3.8
  inventory, rebinds reference predicates to their source hashes, and
  replays the direct structural and command proof lists and effective
  scopes for every within-pool pair. The [headline verifier](experimental-results/v3.8/headline/verify_headline.py)
  and [regression checks](../scripts/predicate_rules/package_regressions.py)
  cover the published forms, distances and ordered native replay.
