# Witness construction after callable resolution

The [previous run](README.md) had 728 unchecked occurrences. Witness
construction on the previous build succeeded for 717 and rejected 11
across six representative declarations. The two repairs below allow all
728 to verify. All 1,158 previously checked occurrences also verified
again with their original semantic digests and witness counts.

| Group | Input occurrences | Verified before | Verified after | Witness entries after |
|---|---:|---:|---:|---:|
| Newly checked | 728 | 717 | 728 | 63,100 |
| Previously verified | 1,158 | 1,158 | 1,158 | 51,022 |
| All callable-resolution inputs | 1,886 | 1,875 | 1,886 | 114,122 |

The newly checked group contributes 48,565 entries when each
representative predicate is counted once. The eleven repaired occurrences
contribute 5,584 entries when physical paths are counted. All 1,875 successful
baseline comparisons retained their witness count and digest. No emitted
body changed. Only `concat` changed internal form.

For the 728 newly checked bodies, 618 passed direct bounded comparisons,
19 used assisted checks, and six used structural evidence. The remaining 85
had unsatisfiable contexts. A valid witness in those contexts does not
establish nonvacuous source equivalence. For the 1,158 controls the rerun
covered preparation and witnesses. The previous source verdicts, including
four recursive calls, are separate.

## Coupling review before changing local SUM declarations

[Summands.lean](Summands.lean) proves that retaining the original enumeration
of dependent groups preserves the entire list of values when redundant
membership tests are omitted. This includes repeated values, empty domains,
unused variables, and observers sensitive to order or overflow. Widening the
declaration would invalidate the premise.

The only caller of `NormalForm.localRelDecl` is `localQuantifier`. It retains
the domain as the first child of each declaration node and records
multiplicity on the bound slots. SUM always takes this local path.
`emptyTupleDomainValue` excludes SUM, and unused formula binding elimination
does not remove its slots. Before the fix, `applyDomainConstraints` could conjoin a
copied Boolean membership test with the integer body. The backtranslator's
`guardedSummand` already removes this test for matching singleton declarations.
The certified flat AND constructor correctly rejects that mixed expression.

Suppress only creation of these copies at their local SUM source. Keep nested
constraints, comprehension and formula guards, lifted declarations, numeric
casts, binding identity, and the printer's checks. Affected IR and size can
change. The code path shares no metric or rewrite policy. The whole-class
source-occurrence audit pins NormalForm. The historical P508 contract also
mentions this method and predates the earlier local binding repairs.

## Coupling review before reusing completed local binders

The optional dependent JOIN construction visits leaves before checking all
boundaries. A failed attempt can visit a leaf again through guarded JOIN or
ordinary typed construction. ARROW can also fall back. The regular invocation
memo keys by e-class, names, head and context. Using it for local binders
would conflate different source occurrences. Each local source object owns
one descriptor and coordinate map. Both are consumed by phase-local imports,
lineage mirroring and repair projection. A second construction for the same
source violates the single-owner checks.

[LocalReuse.lean](LocalReuse.lean) checks an occurrence-indexed partial table
over arbitrary sequences of fresh completions and retries. Hits recover the
same environment and payload. A missing completion gives no authority.
The law assumes the builder has already checked the original payload.

Use a private identity map scoped to one adapter builder. Snapshot slot
renaming, typed bindings, context, deferred plans, phase stack and lexical
frames before recursion. Domain-prefix maps grow as slots are introduced.
Plans, phases and frames use object identity, while slots and context have
typed value equality. Only publish after successful construction. Reject
different environments and leave both registration checks intact. No change
to ordinary memoization, graph insertion, fallback admission, endpoint
projection, exported evidence or verification. The source-occurrence audit
pins the whole adapter.

## Coupling review before regression fixtures

The test uses only the existing package-local `SourceReplay.run` entry point.
It prepares complete temporary modules, checks shape, parent and symmetry
entries, records a digest and solves the differences. Parameterized integer
JOINs with different comprehension bodies must yield distinct digests.
SUM tests vary dependence, slot usage and conditionals. The existing
`PrinterDomainsRegressionTest` exercises empty and overflowing arithmetic.
The safety runner compiles the new test with the other source fixtures.
The command line, parser, corpus and production classpath stay unchanged.

## Coupling review before updating the source-occurrence audit

With both laws and `SourceOccurrenceBindings.lean` checked, the prior
extractor rejects precisely the NormalForm and TheoryAlloyAdapter owners.
Review of the javac inputs shows that the SUM condition changes guard
creation only, and a completed local occurrence is reused with the same
scope. The source accessors, identity maps for descriptors and coordinates,
lineage checks and source-transfer checks remain intact. Update only these
two shape and resolved-reference pairs in both the Java extractor and the
independent Python census. Keep all seven owners and the same fixture
observations, negative tests and proof obligations. Fingerprints bind the
reviewed source trees and cannot establish their semantics by themselves.

## Coupling review before refreshing the CALL operand audit

After checking `CallAuthorityTransitions.lean` and `LocalReuse.lean`,
the original CALL extractor rejects exactly `adapter-operands`, the
five-argument `TheoryAlloyAdapter.Builder.buildOperand`. The new branch
requires a declaration-bearing local binder. Its opcode test excludes CALL.
A binder inside an argument is built in order, then reused only on an
identical source visit and identical scope. The first completed construction
already registered all nested CALL occurrences. The argument loop, CALL
metadata, occurrence registration, typed operator and lowered port order are
unchanged. Update just this pair of method fingerprints in the extractor
and `third_call_replays.py`, keeping the complete 68-object census and its
`lowerArgs` mapping. Check the validation and dynamic traces against the
previous bytes, with rejection of stale fields and altered sources.

## Occurrence selection and replay

The baseline is `4358c02c`. Select all 728 rows marked `not requested` in the
1,886-row callable-resolution ledger. The occurrence key is the physical
input ID and zero-based predicate ordinal. Verify the original path, SHA-256,
name, line and arity against that ledger. Counting representatives instead
of physical paths gives 598 predicates in 226 modules. The physical check
visits 258 paths.

The original driver builds the complete regular module before selecting
predicates at their original ordinal. For the seven large representative
modules and their seven additional paths, repeat the previously qualified
visitor selections with the same surrounding control predicates. Enable
witness construction for every selection. Count each top-level shape and
parent certificate, and each member of each symmetry list, after recursive
verification by `CertificateVerifier.verify`. A digest alone is insufficient.
These are in-process checks of the semantic artifact. They do not test
standalone certificate serialization or independent import.

Source replay is separate. It checks reparsing, parameter correspondence,
the original context and a difference query with scope 3, width 4, sequence
limit 3 and overflow forbidden. Temporal checks use 1–3 steps. Check all 622
ordinary occurrences, including duplicates, against the same emitted
candidates. The other 106 use direct comparisons in the large-file sessions.
The two builds must agree on every emitted body and parameter map before
reusing a query input. Retain the established structural and assisted
methods. Twelve expensive cases use the decomposed checks directly.
Do not infer equivalence from an inconsistent context.

The ten adder occurrences (four `halfAdder`, six `fullAdder`) come from
five representative declarations. They have the same form before and after
repair and passed direct bounded source comparisons. The other failure is
`concat` (70391, ordinal 0). Its size goes from 105 to 99. Its normalized
integer summand is the cardinality term itself. Its emitted Alloy text is
unchanged. The assisted source comparison and the witness check both
succeed.

The separate native check covers 422 affected ordinary modules and 1,019
control modules. The former have no eligible pairs. The latter yield 1,431
pairs and 1,480 commands. All pairs match, including components. Excluding
elapsed time, every module result equals its prior record.

Run `bash scripts/check_replay_safety.sh` for the 33 Lean files and 22
regression entry points. Six small predicates in `LocalWitnessReplayTest`
include five cases rejected on the prior build and a primitive SUM control.
The broader suite exercises 54 programs, including the dependent-chain
tests which require execution from a Git checkout. The source-binding
audit retains byte-identical fixture observations, checks the seven owners,
regenerates 189 replay theorems and rejects stale fingerprints.
The final Git worktree pass ran all 54 programs successfully in one
selection. All 99 Python tests in the four affected audit suites passed.

The CALL audit preserves the 91 trace observations and the validation
trace. Both sets of mutation controls rejected the altered sources, including
the missing scope check and missing slot renaming. The audit checks the
correspondence assumptions separately from the Lean laws.

## Resource limits and reproducibility

Time limits and failed JVM attempts contribute no verdicts. The five
declarations of module 1063 ran separately with longer limits. Three
`positionRelations` occurrences required more time for binder permutation.
The two largest `catalog` bodies used a 6,120 MiB Java heap after the first
smaller attempt spent most of its final minute collecting garbage. No
automorphism bound, proof policy, solver scope or certificate check was
relaxed. The results concern this callable-resolution cohort and the
separate native controls. They do not measure full-corpus distances or
rankings.

| Local artifact | SHA-256 |
|---|---|
| Baseline JAR | `c5bfd6d1e900ec67b9abe4f894f1bd6836f1cb54411ad16e103411e1b0b1c7a9` |
| Patched JAR | `2f8dd9ba2bff5ccf2660b0c4d40755814c19a285a8ef76a84433afc6fa80624e` |
| 728-row ledger | `c3ba777e70f50f2661bbaf69dff2be0657ce8b458e59cb314878929a0a8bc550` |
| 1,886-row ledger | `2e5bf00d7497a645d1e9bdd3d35d7e905a05b0204b9ebf7dfbeb5dd49a38467b` |
