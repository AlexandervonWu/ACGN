# Coupling analysis before the temporal replay patches

Static review at v3.8 (9e7c51c8). The scope is three independent edits under
`src/is/fivefivefive/CanDis` and one test. These line references describe the
unmodified tag.

## 1. Shared temporal polarity

- `IRAgent.normalizeTemporalTree` (694–719) calls `NormalForm.pushTemporalNegations`
  once per phase under the existing lifecycle lock, before reachability projection
  and descendant normalization. The other direct callers are saturation tests.
  The separate ablation rewrite system uses its own term-level duals.
- The IFF expansion at `core/NormalForm.java` 3305–3323 copies references into
  both positive and negative positions. The phase owner checks each reference and
  its range in both matrices at 2310–2448. One owner-issued reference identifies
  the whole unary child or ordered binary pair. Dualization at 2450–2610 changes
  the shared children, even when only one of their uses is under NOT.
- Before staging a change, collect reference identities used anywhere outside
  an immediate unary NOT in **either** admitted matrix. Leave those children and
  their NOT nodes intact. Keep the current single commit for negative-only uses.
  The guard must examine all incoming edges including shared leaves. No phase
  duplication, extra slot, new serialized field or rewrite ID is needed.
- `NormalForm.ComparisonPhaseOrder` reads the live matrix for Fast.
  `TheoryAlloyAdapter` 1358–1370 reads the certification matrix. Both consume
  the child operators, so corrected mixed references can change keys, scores,
  native traces and certificate contents. Existing evidence remains tied to
  the original build. The regression must cover both projections and a
  distinguishing pair. Preserve the admitted dual laws of R0-CORE-010 and the
  existing cross-thread and freeze discipline.

## 2. Unused temporal children

- `projectReferencedTemporalChildren` 2067–2116 retains children used by either
  matrix. A simplified truth constant can coexist with a certification-only
  reference. `CanonicalBacktranslator` 101–198 currently appends such children
  as conjuncts to the displayed matrix at both root and nested phases.
- Emit aliases only for the matrix's actual references, keeping each original
  index and binary pair order. A missing live alias still raises an error.
  The printer consumes forms in `VisualizationAnalysisService`, backtranslation
  tests and external callers. The scorer and certificate builder never read
  these strings. No mutation or new serialization state is required.

## 3. True disjuncts

- OR reaches `CanonicalBacktranslator.infix` (317–318, 463–471) and then
  `childFormulaParts` (635–646). The latter removes a printed truth constant
  even for disjunction. The same helper handles calls, arrows and other infixes.
- Retain true operands for OR. The [follow-up branch review](Branches.md)
  extends this to ordered operands as well. Only AND skips true. The intended change is
  limited to emitted text. There is no path back to scoring or canonical keys.

## 4. Regression test

Use the real parser, selected MASG roots, independent preparation, both
distance APIs and bounded reparsing in a standalone Java test. Exercise mixed
and negative-only phases, certification-only children, OR and a live binary
pair. Test-only models must stay independent of dataset paths and experiment
tools. No production imports or runtime dependencies are added by the test.

## Proof boundary

`Temporal.lean` treats the value of each temporal reference at a state as a
Boolean. The trace-level dual identities are separately proved in
`docs/section3-repair-audit/formal/Phase5SourceRules.lean`. Here the question is
whether a shared substitution preserves both matrices under those identities.
The printer proofs concern substitution of unused aliases and the truth table
for disjunction. This is a mathematical model of the guards. Java regression
tests exercise the correspondence to implementation.

## 5. Existing occurrence accounting regression

`scripts/run_distance_parity_tests.sh` runs
`core/TemporalOccurrenceAccountingTest` as a standalone main. Its shared,
binary, separate and scoped fixtures expect the dual operator in **both** uses
of each mixed IFF. Those observations came from the defect above. Replacing
those expectations with the original EVENTUALLY or RELEASES operator preserves
the branch and use counts, and allows an explicit check for one NOT on the two
shared references. The baseline cost, source mutation rejections, typed owner
checks, solver bounds and mutable-time control remain independent. No production
class consumes the diagnostic output or reads the asserted operator names.
