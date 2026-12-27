# Parser-resolved fields and String literals

The additional corpus still had 63 occurrences without a canonical form at
`ab27f62f`. A *satisfiable context* means that the enclosing facts admit an
instance under the checker's bounds. The predicate itself can be false in every
such instance.

| Cause | Satisfiable context | Unsatisfiable context | Repair |
| --- | ---: | ---: | --- |
| A second walk over the field bound failed during module setup | 40 | 12 | [Use the declaration resolved by Alloy](FieldBounds.md) |
| The constant visitor tried to read a quoted string as an integer | 10 | 1 | [Preserve String identity and print escaped text](StringLiterals.md) |

## Focused check

The 50 occurrences in satisfiable contexts represent 26 distinct declarations
when grouped by file content and declaration ordinal. The check retained every
copy and all 27 previously supported siblings across the 13 affected files.
The original and revised checks use scope 3, bitwidth 4, sequence bound 3,
no arithmetic overflow and temporal bounds 1 through 3 where applicable.

| Occurrences | Certified and reparsed | Direct equivalence | Assisted equivalence | Unsatisfiable context |
| --- | ---: | ---: | ---: | ---: |
| Newly supported | 63 | 50 | 0 | 13 |
| Siblings | 27 | 20 | 2 | 5 |

All 90 declarations passed typed witness verification with 3,730 witness
entries. The solver found no difference for each of the 50 new bodies in
satisfiable contexts. The 13 remaining new forms passed structural checks
only. The prior forms, witnesses and verdicts for the 27 siblings were
preserved. These files contain no eligible native comparison pairs.

## Regression tests

Run `bash scripts/check_replay_safety.sh` from the repository root.
`FieldBoundsTest` exercises field lookup and declaration collisions.
`StringLiteralSourceTest` checks round trips and compares native distances
for repeated, distinct, escaped and numeric-looking strings. It also checks
that forged or changed literal evidence fails. [Source agreement](SourceAgreement.md)
records the separate review of the Java source extractors and their readers.

The Lean lemmas model the relevant invariants for arbitrary inputs under their
stated assumptions. The tests check the Java implementation and bounded
replays exercise the concrete corpus. Neither supplies an unbounded Alloy
equivalence proof.
