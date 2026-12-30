# Mixed-type prefix pruning on natural Alloy inputs

**On the original 61,598 scored pairs, 3,431 reached a mixed comparison
and 2,043 skipped at least one construction.** Those 2,043 pairs used
6.1% less comparison CPU in isolation. The time saved was small compared
with parsing costs and normal run-to-run variation.

This study examines the bounded typed Slotted ablation in
[`c62b1dfb6`](../../MixedPrefix.md) against the measured v3.8.3 JAR.
The new bound has no direct effect on the main Fast or Certified
pipelines, native replay or ranking. Only diagnostic copies were
instrumented. The timing runs used unmodified JARs.

## How often the bound runs

An **eligible** predicate has a mixed independent declaration block at
the root after the permitted unary wrappers. This may arise during a
rewrite. **Checked** means at least one traversal actually reached a
second assignment and used the mixed bound. **Pruned** means at least
one strict loss avoided building a tree. Each pair counts once if either
side qualifies, regardless of the number of rewrites or visits.

| Population | Units | Eligible | Checked | Pruned | Pruned share |
| --- | ---: | ---: | ---: | ---: | ---: |
| Original scored pairs | 61,598 | 15,075 | 3,431 | 2,043 | 3.32% |
| Original predicate sides | 123,196 | 18,165 | 3,431 | 2,043 | 1.66% |
| Additional pairs, distinct raw ASTs | 59,883 | 14,352 | 3,370 | 1,890 | 3.16% |
| Additional pairs, all | 94,385 | 18,484 | 4,899 | 3,000 | 3.18% |
| Additional predicate occurrences | 911,713 | 432,996 | 217,683 | 4,625 | 0.51% |
| Additional declarations on representatives | 510,792 | 223,701 | 110,488 | 3,331 | 0.65% |
| Additional occurrences outside the seven large generated modules | 407,903 | 47,416 | 19,965 | 4,625 | 1.13% |

The [counts](counts.json) use the original raw-AST exclusions and the
previous additional-data inventory. The additional pair rows select both
endpoints of each archived pair from the new declaration census. The
declared pairs include 34,502 raw-identical comparisons. No fresh native
verification was needed to identify them. The two corpora overlap.
Of 74,319 additional paths, 59,832 have a byte-identical original file.
Restricting to the remaining paths gives 672,204 predicate occurrences,
214,610 checked and 2,811 pruned (0.42%). Across the 34,553 additional
pairs on those paths, 1,186 pruned (3.43%).

All 74,319 paths, lengths and file hashes matched. Only equal bytes with
no literal `open` shared executions. The 48,762 representatives include
581 load failures covering 599 paths. The census covers all local
predicate declarations on loaded files, including declarations whose
context might be unsatisfiable or invalid for semantic replay. It excludes
compiler-generated dollar names and functions. It checks search behavior,
not satisfiability. The original paired and one-sided counts agreed on
every pair, as did distances and the measured graph counters. All
additional declaration names, ordinals, source lines and arities matched
the previous inventory. The cap was reached on three additional
declarations (five occurrences) and zero original pairs.

## Why most original pairs gain little

* Of the 61,598 pairs, 44,930 never had a mixed exchange block, and
  1,593 had one below a wrapper or another operator that prevented an
  eligible root. In 11,644 more pairs the eligible root never saw a
  second mapping. Each exact type can already have just one target.
* All 3,431 checks at the pair level came from student predicates.
  No oracle side had a competing mixed assignment. In 2,534 of those
  3,431 predicates, every eligible traversal had exactly two mappings.
  The first mapping must always be scored.
* Of 35,025 mixed competitors after the first mapping, 10,657 were
  rejected (3,430 by domains and 7,227 by operands). Full construction
  independently confirmed each rejection. These skips cover 7.88% of
  the 135,171 mixed-root visits and 1.55% of all 687,482 visits. The
  generator still enumerates every mapping. For comparison, [the synthetic grid](../../MixedPrefix.md)
  avoided construction on 94.9% of mixed typed visits.
* [Full comparisons of the retained candidates](retained.json) found
  2,508 better assignments, 9,949 ties and 11,911 further strict losses.
  Among 1,388 checked pairs without a skip, 883 had no strict loss to
  skip under the current rule. The remaining 505 had missed opportunities.
  The most frequent reasons for retaining a strict loss were an implication
  at the body root (4,001), nested equality (2,225), nested conjunction
  (2,165) and nested inequality (1,390). An implication can occur on
  the initial frontier before rewrite expansion.

## Why the additional corpus differs

The seven large generated modules contribute 503,810 occurrences,
including 197,718 that reached the check. **None pruned.** They
account for 90.8% of all additional checked occurrences. They first
become eligible after rewriting. Across these modules every one of the
5,831,880 competing assignments was strictly worse under full scoring.
The prefix scan stopped at nested inequality in 2,710,020 cases, nested
conjunction in 2,710,020 and a differing non-variable atom in 411,840.
These counts include duplicate paths and repeated visits.

For example, in the generated ValidatorAuction constructor transition
(representative 546, declaration 163), four integer variables share a
type alongside an address and a locker. The normalized mixed traversal
visits 24 mappings. Across four such passes, the 92 noninitial mappings
all lose. The observer recorded 46 stops at nested inequality and 46 at
nested conjunction. The current projection conservatively stops when a
child may be reordered. A negative projection can mean either a smaller
operand or uncertainty. Only full construction distinguishes them.

The synthetic predicates expose their comparisons more directly. Across
all additional declarations, only 23,853 of 6,357,658 mixed competitors
were rejected (0.38%). The most promising next investigation for this
corpus is an order-preserving comparison for nested commutative operands.
The body comparator uses local slot keys and a full tie-break. Comparing
children in source order would be unsound. Any new rule needs an order
proof and a cost check. Missed losses alone do not predict a speedup.

## Where the measured time went

All 32 interleaved processes are retained. For the typed arm, five of
eight adjacent JVM comparisons got faster. The mean increased by 61.8 ms
on a 19.66 s baseline (+0.31%). A single difference of +1.048 s in the
first schedule shifted the mean. Leaving that pair out as a sensitivity
check gives −79.2 ms. The untyped increase recurred in seven of eight
comparisons. Untyped never uses the mixed-type check.

| Candidate minus release, average milliseconds | Typed | Untyped |
| --- | ---: | ---: |
| Full process | +61.8 | +233.3 |
| Parse, AST creation and pair selection | +47.5 | +209.5 |
| Engine, including adaptation | +1.8 | +2.4 |
| Remaining parallel loop | +0.4 | +16.6 |
| Outside the loop | +12.0 | +4.8 |

[Worker accounting](occupancy.py) divides summed elapsed task intervals
by 16 workers. The remainder includes skipped files and idle capacity.
The components include waits and add to the wall time up to rounding.
They locate the change but cannot identify a JVM, scheduling or GC cause.
The engine occupied about 3.65% of typed process capacity. Descriptive
95% paired t intervals for the wall differences are −324 to +448 ms
typed and +9 to +457 ms untyped. The eight pairs per arm come from two
fixed schedules on one host.

Joining the [per-pair decisions](original.csv.gz) to all 16 unmodified
typed processes shows real work in checks that never prune. The 2,043
benefiting pairs saved 49.9 ms of summed comparison CPU. The 1,388
checked without a skip used 27.1 ms more, increasing in all eight pairs
of JVMs. Across pairs that actually used the mixed bound, comparison CPU
therefore fell by 22.7 ms. The groups that never used it rose by 65.3 ms
in aggregate. These are worker CPU sums, distinct from wall time.

An additional [comparison-only control](typed-breakdown.json) used
unmodified JARs, the same 61,598 typed inputs and four paired schedules.
Each version ran eight single-processor JVMs per schedule with a 768 MiB
heap and serial GC. After two warmups on each parsed input, take the
median of three thread CPU and allocated-byte samples separately. Sum
the medians by group, then average the four schedules. Every invocation
verified the expected distance and graph counters. The controls ran while
two large additional files finished parsing, so use the paired measurements
as a diagnostic. There is no additional-corpus timing claim.

| Group | Pairs | Comparison CPU before, ms | After, ms | CPU change | Allocation change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pruned | 2,043 | 535.1 | 502.5 | −6.09% | −9.00% |
| Checked without a skip | 1,388 | 460.7 | 465.4 | +1.02% | +0.13% |
| Mixed root without competition | 11,644 | 1,247.8 | 1,230.4 | −1.39% | −0.39% |
| Mixed below root | 1,593 | 368.4 | 365.7 | −0.74% | −0.07% |
| No mixed block | 44,930 | 3,805.9 | 3,772.7 | −0.87% | −0.08% |
| All | 61,598 | 6,417.9 | 6,336.7 | −1.26% | −0.82% |

Pruned inputs saved CPU and allocation in all four isolated schedules.
The full isolated workload saved CPU in three of four. This comparison
includes the changed visitor and delayed initialization as well as mixed
pruning. The strongest opportunity for the original end-to-end workload
is still parsing and AST preparation.

## Static coupling review before adding the diagnostic

The timing runs must continue to use the two unmodified JARs. The count
run can compile a separate copy of SlotCanonicalizer ahead of the candidate
JAR. Its only diagnostic links are a per-thread accumulator and read-only
observations inside canonicalizeOnce. The generator visits mappings
synchronously. Keep the same first-winner logic, prepare site, scope,
bounded eight-pass fixed point and 40,320 mapping cap. Inspect shape after
each traversal using a fresh bound, separately from the bound the visitor
actually prepared. Do not keep the map beyond its callback. On a rejected
mixed assignment, an independent full rename and sort with that map can
validate the strict loss against the same incumbent without recording it.
Reconstruct the domain or operand reason using the populated scratch slots.

Use the complete typed predicate including parameters. Preserve each
parser session. Parameter declarations add children to PREDICATE and
prevent unary unwrapping. A normalized exchange block anywhere is a
broader condition than an eligible root. A mixed root can have no second
mapping. A nested partition can also contribute permutations. Use observed
visits rather than estimates from the source type census or graph slots.

SlottedEGraph.normalForm follows each side's bounded search. The two sides
of compare have separate frontiers, with the same 32 rewrite iterations
and 50,000-node limit. A side that stops there cannot trigger any more
canonicalizations while the other continues. Cross-check the two side
counts against the full compare and its results against the measured
original arm. For additional predicates without a partner, use the same
bounded normalForm and retain declaration index, name, line and arity.
Source replay counts local predicates excluding names containing a dollar
sign. It does not require a synthetic partner. Fast and Certified do not
call this prefix check. No production class, rule, proof or JAR is changed.

### Scope of the pair cross-check

The first diagnostic attempt compared every count as an additive event.
The initial mixed indicator is specific to the first pass of one
accumulator. The combined traversal begins with the left predicate, so
its indicator must equal the left initial indicator. Every other numeric
counter must equal the sum of both sides. Only this assertion in the
original-pair reader changes. No effect on either side observation, the
additional reader, the prefix code or the measured builds.

### Static coupling review before the isolated comparison control

Use the unmodified JAR for each version in a separate JVM. Never put
the count observer in this classpath. The original results identify
the exact left and right name chosen by findPredicatePair, which keeps
the last predicate of each name. Parse the same files with AlloyUtil
and ModelUnit. Adapt each full predicate to immutable typed terms
once. SlottedEGraph.compare creates a new graph per invocation, never
rewrites its arguments and does not use state from previous calls.
Repeat it on the same typed inputs with fresh instances, verifying
every distance and graph observation. The per-thread CPU and allocation
measurements exclude parse, adaptation and result checks. Use matching
shard orders and balanced binary order. This isolates a comparison cost
that can be hidden by parse throughput. It cannot establish process wall
time or assign time specifically to the visitor inside comparison.

### Static coupling review before classifying retained alternatives

A second, separate diagnostic can observe the return paths of
PrefixBound.loses for mixed roots, including conservative fallbacks.
The domain comparison precedes the body check. A negative projectedOrder
can be a genuinely smaller head or leaf, a missing name or a structure
whose final order is unknown. Revisit only the first negative comparison
to label that path, using the same pure projection and a read-only
map. No return value or decision changes. At the comparator immediately
after construction, both the full candidate and the old incumbent are
available before recording the next winner. Compare them again to count
wins, ties and strict losses that the bound could not prove. Retain the
original traversal and counters and compare them field by field with the
first observer. Use separate process outputs. No effects on timing runs.

## Verification and reproduction

From the repository root, run the following checks with Python 3.12.

```bash
audit=docs/performance/mixed-prefix/natural
python3 -B "$audit/check.py"
python3 -B "$audit/occupancy.py"
```

[check.py](check.py) checks the population and decision totals, recounts
[original.csv.gz](original.csv.gz) in the zero-based row order of the
[release ablation ledger](../../../experimental-results/v3.8.3/headline/ablation-distances.csv.gz),
and matches the timing breakdown to the original JVM records. In the
pair ledger, `checks` counts passes with a competing mixed assignment.
The number of individual comparisons is `mixedVisits - mixedPasses`.
The group `checkedNoLoss` means no loss proved at the prefix. Some of
those candidates lose when fully scored. In [retained.json](retained.json),
`loss` counts only those missed strict losses. The count fields prefixed
with `has_` count units with at least one event. Fields prefixed with
`total_` count all events including repeated traversals. Missing
aggregate counters have value zero.

The complete source recount needs the unabridged experiment files.
[reproduce.sh](reproduce.sh) runs both observers, compares the resulting
counts, and runs a new isolated timing control. It expects these environment
variables and a full Java 17 checkout with the v3.8.3 libraries.

| Variable | Input |
| --- | --- |
| WORK | Empty directory for fresh outputs |
| OLD_JAR and JAR | Measured release and mixed-prefix binaries from [regression.json](../regression.json) |
| ORIGINAL | Candidate slot-typing-natural/slotted-egraph-typed/pairs.csv |
| ADDITIONAL | Additional-Alloy-Data root |
| PLAN | Original additional-data plan.jsonl with id, rep, path, bytes and sha256 |
| PRIOR | v3.8.2 audit root containing ordinary/audit, large and native |
| MEASURED | Optional archive of natural-repeats and natural-replication for the original timing join |

The stored counts came from independent JVMs for ordinary files and the
seven large modules. The reproduction script runs these sequentially to
limit memory. The two diagnostic traversals agreed on every emitted
declaration counter. For the second traversal only files known to contain
predicates were needed. Each measured JAR is checked by digest. Source
code for the counter lives outside the production classpath.
