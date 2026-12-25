# Domain guards in native replay

## Static coupling review before the changes

The three refusals have two independent causes. Both edits belong to
`core/NormalForm.java` inside the guard producer. Original sources, selected
pairs, command bounds and verification requirements remain fixed.

### Exact types of generated variables

* `localRelDecl` and `prenexRelDecl` are the two callers of
  `domainConstraint`. Each has already resolved the binder, its aliases,
  parser type and lexical environment. The helper emits a fresh membership
  occurrence, which can become negative during normalization.
* In the failing binary example the source binder and both body occurrences
  have type `User -> Work`. The generated guard alone uses `Work`, because
  `hasSourceBoundDomainEvidence` restricts positive evidence to arity one.
  `NativeOperationComparison.fastHead` detects the mismatch correctly.
* Keep the fresh occurrence, alpha coordinate, original-name and semantic
  alias tests, authenticated module ancestry, and exact occurrence evidence.
  Use this rule at every positive relation arity. Keep the display carrier
  and fallback for missing authority unchanged. No type inference from a
  string, field spelling or arity alone can authorize a new occurrence.
* This affects shared production before the certification snapshot. Both
  Fast and certified matrices, structural keys, costs and cohort rankings
  can observe the exact type and semantic identity. The change does not
  itself repair the separate printer choice of carrier for relation binders.
  Check unary and higher arities, missing authority, another module, wrong
  slot, retained declarations and the existing grouped guard controls.

### Stable relative paths inside generated local guards

* Every prenex pass can visit a retained local declaration. Its generated
  membership guard can therefore occur more than once under the same
  Boolean owner. The declared domain and guard are distinct occurrences.
  The certification snapshot is taken before live ACI sorting and
  idempotence.
* In the two identical temporal models, the retained guard of the first
  local binder contains `(*prox).(t.pos) & Entry`. Sorting the intersection
  moves the guarded JOIN from relative child path `1/0` to `1/1` inside
  the membership. The duplicate proof requires the same relative path
  in both original guards and in the survivor. Its fallback correctly
  refuses to erase an open temporal formula as a closed tautology.
* Order the operands of relational union and intersection in the freshly
  generated **local** guard copy, using the live ACI comparator, before
  assigning original proof paths. Preserve occurrences, duplicates, types
  and the child order of JOIN, difference, products and all binders. Only
  the commutative set policy licenses a permutation. Do not flatten,
  deduplicate or rewrite the original declaration. Outer guards use a
  distinct origin and declaration transport protocol and stay untouched.
* The affected paths go from `localRelDecl` through the pre-ACI
  certification snapshot into `TheoryAlloyAdapter`,
  `GuardedJoinSourceFiber`, `GuardedJoinDuplicateEvidence` and
  `RepairProjection`. Source positions within generated guards can change.
  The live order should already be the ACI order. Check the actual keys,
  costs, ordered native actions and proof inventory, including reversed
  operands, both polarities and distinct source occurrences.
  Keep the verifier, erasure scope, ordered ports, phase boundaries,
  source authority and fixed-choice checks unchanged.

## Proof and verification boundary

[NativeDomainGuards.lean](NativeDomainGuards.lean) models typed binding
reads and local set permutations. It proves the algebraic laws separately
from the Java correspondence tests. It does not prove the whole engine or
accept a replay on the basis of a source equivalence.

## Focused checks

Lean 4.35 checked the file with `-DwarningAsError=true` before the Java
edits. Run `is.fivefivefive.CanDis.NativeDomainGuardReplayTest` on the
compiled Java 17 test classpath. It covers two- and three-column guards,
both membership polarities and both edit directions. The temporal tests
compare all four input orders of two intersections. They require six
original guarded JOIN proofs, two separately verified duplicates, no
tautology erasures and equal ordered temporal block effects.

The stock additional-data comparison harness reproduced three native
failures on two distinct file contents. Reversing just the first
intersection in a diagnostic copy of the temporal model changed the old
verdict to a match. Reversing the second caused the analogous port error.
The repaired producer matched all four orderings and both unchanged
input files. The actual source files gave the following native receipts.

| Input ID | Old native outcome | Fast and certified components after repair, total / temporal / declaration / matrix |
|---|---|---|
| 2341 | Invalid bound occurrence | 10 / 0 / 1 / 9 |
| 56266 | Certified preparation refused | 69 / 2 / 1 / 66 |
| 56269 | Certified preparation refused | 69 / 2 / 1 / 66 |

All three checked source certificates, endpoint correspondence and
fixed-choice replay. Changing an endpoint in the first receipt still
produced `INVALID_REPLAY`. These outcomes concern the ordered native edit
programs. They do not establish logical equivalence of the two predicates.

The new guard test passed 154 checks, the native operation test passed
761 and the native phase test passed 146. Five older stand-alone tests
failed on stock v3.8, the earlier repaired build and this producer.
Four stopped at the same assertion in all three builds. These were
`GroupedDomainEvidenceReplayTest` (disjoint payload),
`GuardedJoinOccurrenceReplayTest` (scan costs),
`GuardedJoinErasureReplayTest` (D3n2 cost) and the heterogeneous mode of
`GuardedJoinRelationalDuplicateTest` (relational duplicate count).

The fifth fixture, `GuardedJoinDuplicateReplayTest`, already failed its
hard-coded owner path on stock v3.8. Its four JOIN proofs accounted for
three live sites and one duplicate. Both repaired builds stop earlier at
the duplicate count. The [branch guard](Branches.md) retains nested
implications around `ordering/gte`, leaving all four JOINs live. The
fixture's original native comparison matched on all three builds, with
distance 43 on stock and 50 on both repaired builds. Replacing the call
with a membership test as a control restored three live sites and one
duplicate on all three builds.

## Reach in the original classified study

A separate logging build counted uses of the two changes during joint
and independent preparation of all 66,080 files, including 4,482 raw
matches. Source paths, hashes and predicate names were reconciled against
the prior study. Neither mode encountered a newly authenticated n-ary
guard. Twelve student predicates reached the local ordering rule in both
modes, three of which actually reordered children. All 12 preserved their
printed text and structural digests in both modes. None of the 4,323
ranking references reached either change.

An uninstrumented producer then repeated all 12 affected student–oracle
comparisons and every eligible directed ranking comparison incident on
these queries. All 12 paired and 333 ranking native comparisons matched.
Both engines reproduced all previous distances. Every paired structural
key, fixed-command key and command decision was unchanged. This verifies
the affected subset of the previous study. The entire ranking was not
recomputed.
