# Canonical forms and certificates after callable resolution

The [callable run](../CallableResolution.md) at `24022149` resolved 1,886
input occurrences. Eleven still failed to produce a form. Of the previously
emitted forms, 36 had passed source comparison but failed witness checks.
These two groups are disjoint. With duplicate paths counted once they
represent 38 declarations in 23 representative modules. The six duplicate
paths were also prepared and solved separately, giving 29 physical files.

| Failure at the earlier revision | Input occurrences | Change and checked law |
|---|---:|---|
| Parser signature evidence | 4 | [Keep integer subsets distinct from their primitive carrier](Signature.md) |
| Prenex residual increased | 3 | [Keep quantified domain constraints in the retained declaration](Bindings.md) |
| Bound read had a different type | 2 | [Preserve parser evidence on generated integer reads](Bindings.md) |
| Local permutation table exceeded its bound | 2 | [Factor the first slot and enumerate all stabilizer actions](Orbit.md) |
| Dependent JOIN equation | 26 | [Use one parser ancestry for integer columns and check the original typed leaf](Chains.md) |
| Missing owner phase | 8 | [Recover an inherited formal by identity and original position](Origins.md) |
| Duplicated CALL changed support | 1 | [Avoid cloning a bound call into another guard](Bindings.md) |
| Dependent ARROW had stale alternatives | 1 | [Check exhaustive abstract covers over correlated products](Chains.md) |

The signatures, supports and source associations in these proofs are
abstract inputs. Lean checks the local laws and the premises under which
they apply. Java regression tests separately exercise parser identities,
the producer and the verifier. [Source checks](Checks.md) bind the reviewed
Java trees and their references. Run `bash scripts/check_replay_safety.sh`
to check the laws and exercise the regression fixtures with JDK 17 and
Lean 4.35.0.

## What the replay measures

The focused checks use the original model bytes, declaration indices,
formal signatures, ordinal order and original model facts. The
driver prepares the complete module, reparses emitted Alloy, checks the
semantic artifact's shape, parent and symmetry witnesses, and separately
compares each selected body to its original. The bounded solver uses
scope 3, width 4, maximum sequence length 3, overflow forbidden and 1–3
steps for temporal checks. Context satisfiability is checked before
accepting an unsatisfiable difference as evidence of equivalence.

The [primitive boundary](Frontier.md) was exposed by a separate native
pair control. In `inv13`, the additional ancestry established that a JOIN
of unrelated types was empty. Treating this as permission to flatten
three operands changed the certified score from 12 to 10 and broke
endpoint correspondence. The corrected admission keeps the original
binary node at that boundary. The synthetic regression checks matching
and disjoint columns, in both edit directions.

## Focused results

All 47 emitted bodies reparsed in their original modules. The verifier
checked 3,169 witness entries across the 38 distinct declarations. This
counts each shape, parent and symmetry entry once per prepared predicate,
before weighting duplicate files. Repeating the nine records on the
other paths verified 775 further entries with identical preparations. All contexts were satisfiable. The
difference was unsatisfiable directly in 42 cases. Five required the
existing assisted checks, two via open-call interpretations, two via common
quantifier prefixes and one via pointwise relation replay. No case relied on
a vacuous comparison.

Of the 36 previously emitted bodies, 34 kept both their Alloy text and IR.
In `correctness` (70448, ordinal 3) two redundant comprehension guards
disappeared, reducing size from 71 to 31. In `SimmetryBreaking` (70543,
ordinal 3) the order of two union operands changed and size stayed at 56.
Both passed fresh bounded checks. The other 11 bodies had no previous
form to compare.

## Native controls and local checks

The affected modules supplied no eligible native assertion pair. The
separate 1,019 control modules produced 1,431 eligible pairs with 1,480
command checks. All pairs matched both arms' native operations and score
components. The complete native records agreed with the previous callable
run excluding elapsed time, including the corrected `inv13` control and
its two canonical keys. This comparison does not measure release-wide
distances or rankings.

The replay runner checked 31 Lean modules and 21 Java programs. All 54
selected regression programs also passed. A separate historical
`GuardedJoinOccurrenceReplayTest` still failed its fixed scan-cost assertion
at line 77 on both the old and new builds. It is outside those passing counts.
See [the earlier scan-cost observation](../NativeDomainGuards.md).

## Broader comparison and limits

The comparison rebuilt all 14,264 declarations in the same 422 ordinary
representative modules. Previously successful preparations and witness
checks all succeeded again. The run gained 21 forms, including the requested
11, and fixed 22 further witness diagnostics on siblings. Among previously
emitted declarations, 28 changed in text, IR or size. Seventy-six previously
computed semantic digests changed. Evidence is part of these keys, so a
digest can change while the emitted formula stays the same.

A second fresh replay covered 129 additional declarations, selected for
form changes, new forms, repaired certificate diagnostics or changes to
existing digests. Of these, 102 passed directly and three via prefix replay.
The other 24 had unsatisfiable contexts. All 36 additional new or changed
bodies were among the 105 nonvacuous comparisons.

The 102-module batch containing 70537 exhausted its 1,450 MiB Java heap
in witness construction. The results use a complete retry from the same
input with 4,500 MiB and the same solver settings. No prefix from the
first attempt was used.

### Accounting for the original 1,886 input occurrences

The updated ledger has 1,886 canonical forms and reparses. It combines
110 fresh comparisons, 1,670 previous outcomes where the source bytes and emitted
forms were unchanged on re-preparation, and 106 previous outcomes from
seven large modules outside this rerun. In this accounting, 1,497 passed
directly, 31 with assisted checks and ten by structural evidence. The
344 unsatisfiable contexts and four recursive source calls remain separate.
That run verified all 1,158 occurrences for which witnesses were requested.
The [witness follow-up](WitnessRepairs.md) checked the other 728 and
reverified those 1,158 after two producer repairs.

Outside those 1,886, three sibling diagnostics persisted on the same input
and ordinal as the baseline. Two `SimpleProg` predicates (70470 and 70474,
ordinal 5) still parse string literals as numbers during preparation.
`weakly_eq` (70448, ordinal 1) still duplicates a bound call through a
separate let expansion. Its emitted body passed replay. The typed
certificate remains refused. See [the local guard limits](Bindings.md)
for a separate synthetic example involving mandatory lifting.
