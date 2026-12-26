# Source bindings after guarding JOIN reassociation

## Static coupling review before the extractor update

The [general Lean proofs](../../replay-safety/CallableResolution.lean) of
`reassociate` and `guarded_sound` precede the producer and tooling changes.
The comparison copy of a right-nested JOIN reads the middle term's arity.
That read requires a relation or a typed empty relation. The helper
`isExactRelation` checks exactly those two cases and excludes nulls. When
that check fails, `FastComparison.leftAssociateJoin` returns the existing
JOIN. The width threshold, all four typed join computations and the
comparison of original and rotated types remain in place.

`SourceOccurrenceBindingsExtractor` uses javac to check the entire
`EGraphNode` class. Replacing one null test with a call changes both the
attributed class shape and the resolved symbol list. The fifth-five
Python plugin independently checks the same two fingerprints. Update only
that pair in each consumer. Keep the seven owner names, row schema,
source-content encoding, occurrence commitments, verifier and control
censuses fixed. No additional helper anchor is needed because
`isExactRelation` is in the same class. The separate CALL extractor
checks selected methods in this class, outside the comparison helper.

## Focused comparison with v3.8.2 at `d680f6a5`

On JDK 17.0.21.1 the original extractor accepted the baseline and rejected
only `EGraphNode` on the guarded producer. The revised extractor accepted
all seven classes. In a separate copy with only the original null test
restored, it reported both original `EGraphNode` hashes and exited 1 with
`UNMODELED_SOURCE`, leaving no TSV. The Python plugin rejected the old
shape, old bindings and old pair independently.

| Artifact | SHA-256 |
| --- | --- |
| Seven source records before | `12915806d9ac3170f6f5520f4a1e9f4533ad4f98ef765c543572c94be6873000` |
| Seven source records after | `c6a7f109f0eab2caca92b4f37430d7127ea7303c0af0b0c8237e50a3872fb33f` |
| 171 source-occurrence observations on both builds | `823699184401598b732d5aa5e2f5bc4af3a08f92e74fc14165a4f353b64b132b` |

The Java fixture passed 22 checks. Lean 4.35.0 checked the 21 general
source-binding theorems and 189 generated assertions. All 16 negative
replays failed on the expected false propositions. The source-binding
and fifth-five runner Python suites passed 28 and 17 tests respectively.
The 68 CALL source records were unchanged by the JOIN guard. This report
covers the focused checks only.
