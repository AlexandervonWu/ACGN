# CALL source checks for parser-selected declarations

The baseline is v3.8.2 at `d680f6a5`. The [general Lean model](../../replay-safety/CallableResolution.lean)
was checked first with Lean 4.35.0. It assumes a parser-selected declaration
and ordered arguments. The source checks below constrain the Java paths
that supply that evidence.

## Static coupling review before the extractor change

The third-five runner compiles `CallAuthorityTransitionsExtractor` with
`JoinGuardExtractor` and invokes the CALL extractor on the producer source
tree under JDK 17. In the baseline it checks 43 source objects. A resolved
helper reference identifies its signature and owner but cannot detect
a change inside the helper. The declaration adapter, collision handling,
original call and argument checks, imported owner lookup and exact forest
selection therefore need explicit anchors at the methods making those
decisions. Retain separate AST and resolved-symbol fingerprints and use
the exact first parameter type to distinguish overloaded selectors.

The only consumer of the source rows is the independent, fixed census in
`scripts/third_call_replays.py`. Keep the same seven fields and require every
registered record exactly once. The plugin's 91 observed CALL occurrences
and the generated Lean assertions concern the original arity, authority,
consumption and ordered-argument fixtures. Their census is independent of
the number of Java source anchors. The separate `CallValidationExtractor`
inspects the argument validation loop and the two IR traversal methods.
Their interfaces do not depend on declaration selection.

These changes affect the bounded CI checks. They leave the runtime, proof
inputs, source replay driver and historical results untouched. The checks
do not establish general refinement of the Java compiler or Alloy parser.

### Registration plan

The original extractor rejects exactly five existing anchors on the candidate.
`declaration-index` installs the per-visit catalogs. `declaration-register`
checks wrapper identity and constructs refined keys. `declaration-alias` allows
different keys to share a spelling. `declaration-resolve` selects the sealed
local declaration or delegates to checked import resolution. `import-resolve`
recognizes a nonempty qualified path. The other 38 baseline records stay
fixed.

Register 25 additional objects so that a changed decision inside a helper
cannot pass merely by preserving its method signature.

| Objects | Boundary |
| --- | --- |
| 4 in `ModelUnit` | Declaration map, tree construction, parser owner and declaration lookup |
| 6 in `ResolvedCallOrigins` | Two identity maps, capture, sealing, original call and ordered argument checks |
| 5 for local declarations | Visitor identity map, formal type refinement, root construction, exact `Func` lookup and the descriptor key |
| 1 in `IRAgent` | Lookup of the original declaration when rebuilding a normalized root |
| 9 for imports | Checked import, catalog cache and construction, open edge, framing, path, legacy prefix and identity, ledger membership |

The existing imported-arity mutation now lands in `requireResolvedImport`.
Include that method explicitly so the mutation continues to fail with
`UNMODELED_SOURCE`. Retain the fixed ledger and all eleven existing
source controls. The `arity` field uses −1 for a field initializer and
the formal count for a method or constructor.

## Focused comparison before the inspection change

JDK 17.0.21.1 and Lean 4.35.0 were used on both sides of the comparison.

| Output | Baseline | Candidate |
| --- | --- | --- |
| Registered source objects | 43 | 68 |
| Source TSV SHA-256 | `69319c7aa388ddc434643bc179d10d250a15936a9629a964fbab15400c12eda4` | `86785afb11f636e42ead3e35e9c6a34ff0264f86c360e842f3a0065d2a7727be` |
| Observed CALL occurrences | 91 | 91 |
| Observation TSV SHA-256 | `72cfe86f67c3cd462020f55a39243a5a1c1fe23e0ce8130cb5f9a1769dd5c907` | Same bytes |
| Argument traversal TSV SHA-256 | `d793cc0135cef5bb7b9860e3e2115a19b2f151a91511243595995c02799f6177` | Same bytes |

The candidate passed 4,487 transition checks, 441 rejection controls,
161 extraction checks and the P115 admission suite. The raw ledger still
admits 20 of the 45 enumerated library declarations. The new compiled
import path is separate from that lookup. Lean checked 23 CALL theorems
and the 91 generated replays. All 13 invalid replay controls failed on
their false propositions. The encoder rejected every one-row omission and
all ten individual substitutions of the superseded shape or binding hashes.

Run the Python suites in separate processes as in CI. The CALL suite passed
21 tests and the third-five runner passed 33. A combined process leaves
the real CALL plugin imported while the runner checks synthetic snapshots.
The import guard rejects that combination on both revisions.

All eleven registered source mutations compiled and triggered
`UNMODELED_SOURCE`, leaving no accepted TSV. Six additional diagnostic
mutations had the same outcome. They reversed the formal vector, collapsed
the slot ordinal, skipped argument identity, skipped owner membership,
ignored module arguments and used observed import arity. These six checks
were run on isolated copies outside the CI mutation census.

This comparison covers the CALL slice of the third-five checks. The
corpus replay and the complete two-build CI run are separate evaluations.

## Static coupling review before updating the inspection checks

The generalized `inspect_local` and `inspect_foreign` proofs separate
a declaration recorded on its own tree from the evidence a consumer may
use. In the endpoint fixture a visitor inspects a tree from a different
`CompModule`. The local identity table must still record that tree's
declarations. The exact `getForestId(Func)` accessor must withhold its
result when the visitor's parser module and the tree disagree.

Only `declaration-register` and `declaration-forest` change in the 68-object
candidate. The former now records the original declaration unconditionally
after the wrapper checks. The latter checks the module before consulting
the identity table. Occurrence matching, imported ownership, source-backed
predicate roots and endpoint evidence retain their own guards. Refresh
the two specific pairs in the Java and Python checkers. Preserve the
resolved `Func` overload selector and the other 66 fingerprints.

### Inspection results

The final 68-row CALL source TSV has SHA-256
`77abca9b0568ded4ccc42f41d7a31cdd662853377b06a78d9f5367b1820fd2b2`.
The old extractor reported only those two methods and produced no TSV.
The updated encoder rejected a stale shape, a stale binding and the old
pair separately for each method. All 91 CALL observations and all three
argument traversal records still match the baseline byte for byte.

The endpoint regression suite passed 1,285 checks. An isolated inspection
probe compiled the same module twice. It tested a parameterized predicate
and a nullary predicate across all combinations of the visitor module,
tree module and lookup declaration's module. Name lookup worked in all
16 cases. Exact lookup returned an ID only when all three modules agreed.

The transition, extraction and P115 suites passed again, along with
both Python suites, 23 general Lean theorems, 91 generated assertions and
13 Lean rejection controls. The seven source-binding records and 171
observations in the [guarded JOIN checks](../fifth-five/guarded-join-pins.md)
also matched the preceding guarded build byte for byte.

All 17 earlier Java mutation controls passed again. Two further controls
independently restored the previous registration and exact selector
logic in isolated source copies. Each produced only the expected stale
fingerprint pair and no accepted TSV.
