# Prefix pruning across exact slot types

## Findings against v3.8.3

The prefix check now applies when independent declarations have different
types. Each exact-type partition owns fixed target labels. An assignment
can move a variable to another label within the partition, while the type
at every target stays fixed. The check uses that fact to compare the
ordered domains and, on a tie, the operands. It still visits every mapping.
The visitor prepares the bound only when a second mapping appears. This
avoids an allocation penalty found in the [first version](#single-mapping-follow-up)
when every slot has a distinct type.

The [diagnostic](mixed-prefix/trace.csv.gz) counted 1,057,806 mappings
over 450 mixed typed predicates. The new search constructed 54,342 trees
and rejected 1,003,464 (94.9%). The observer reconstructed **every one**
of those rejections with full renaming and sorting. Each was strictly
worse than the incumbent at that point in the search. All 1,080 grid
frontiers, visit counts, pass counts, incumbent update counts, rewrite
counts and iteration counts matched v3.8.3. The untyped and uniform typed
rows also reproduced the exact construction and rejection counts.

All these mixed typed grid losses were decided on the operands. In the
grid all members of an exact partition have identical domains. The
separate differential tests exercise differing domains within a type and
compare the chosen winner against full scoring.

### Timing

Each row covers ten predicates with two types. The first two ratio columns
show untyped engine time divided by typed engine time on those same
predicates. The final column compares the two typed engines directly.
These are geometric means of paired ratios in fresh JVMs.

| Binders | Typed trees before | Typed trees after | U/T before | U/T after | Typed speedup |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 7 | 7,776 | 693 | 0.67× | 1.38× | 2.01× |
| 8 | 31,104 | 1,644 | 0.69× | 3.32× | 4.84× |
| 9 | 155,520 | 14,701 | 0.90× | 3.17× | 3.93× |
| 10 | 777,600 | 27,375 | 2.29× | 11.15× | 4.85× |

Across these 40 predicates, typed won 39 comparisons after the patch and
13 before. Compared with the previous typed engine, the speedup was 3.69×
for engine time and 2.06× for process wall time. Over all 450 mixed
predicates, the corresponding speedups were 1.34× and 1.11×. Over the full
540, the number of typed engine wins rose from 345 to 402. Parsing, JVM startup,
and adaptation remain important for small inputs. At one type the two
arms have the same permutation space. With all types distinct the typed
arm has one mapping and cannot skip construction.

The four initial [warm controls](mixed-prefix/warm.csv.gz) compared
20,480 calls on each binary using the same predicate order within a block.
For eight binders and two types, the typed engine improved by 9.71×
relative to the old typed engine. Its advantage over the new untyped
engine was 9.59×. The median across predicates of median representation
allocation fell from 195.04 to 9.08 decimal MB per typed call. The two
ratios have different denominators. The earlier [published warm
control](../experimental-results/v3.8.3/slot-analysis/README.md) used
separate JVMs. Eight further blocks with 40,960 measured calls per binary
gave a 9.50× typed speedup on that same cell. Across the 120 warm predicates
with at least two types and at least one repeated type, the speedups were
2.53× and 2.42× in the two sets.

The mixed workload showed a small CPU cost on the 70 uniform predicates.
The ratio of old to new typed engine CPU was 0.980 in the first four
blocks and 0.986 in the next eight. Both binaries visit and construct
the same number of candidates in this group. The groups run in shared
JVMs where the new binary has less construction work before later trials.
In an [isolated run](mixed-prefix/uniform.csv.gz) with a full warmup
pass and no mixed inputs, the typed ratio was 1.007 and the untyped
ratio was 1.001. The small loss did not recur under those conditions.
These measurements cannot separate the effects of warmup and input mix.
With only one type there are no extra permutations to eliminate, and
untyped beat typed on all 70 isolated inputs in both versions.

### Natural workload

The [follow-up census](mixed-prefix/natural/README.md) found actual
mixed-type pruning on 2,043 of 61,598 pairs. It isolates the comparison
cost and checks the same search on the additional Alloy corpus.

The [16 interleaved executions](mixed-prefix/repeats.json) and the
[16-run replication](mixed-prefix/replication.json) reproduced every
non-timing value of the corresponding natural slot arm. Each mean below
covers eight JVMs. Engine and parse CPU sum worker times in seconds.

| Version | Arm | Mean wall s | Mean engine CPU s | Mean parse CPU s |
| --- | --- | ---: | ---: | ---: |
| v3.8.3 | Untyped | 19.673 | 13.367 | 150.886 |
| Candidate | Untyped | 19.906 | 13.398 | 152.799 |
| v3.8.3 | Typed | 19.661 | 11.061 | 151.412 |
| Candidate | Typed | 19.723 | 11.094 | 152.398 |

The typed arm took 1.28% longer in the first set. Its last process
took 20.64 s, with 159.78 s of parse CPU. We repeated the full schedule
and kept both sets. Typed wall time fell by 0.64% in the replication.
Across both sets, mean typed wall time increased by 0.31% and the median
fell from 19.65 s to 19.63 s. There is no clear end-to-end typed gain.
Untyped wall time increased in both sets, by 1.10% and 1.27%. Its mean
engine CPU rose only 0.24% overall and mean parse CPU rose 1.27%.

Within the new binary the typed engine used 17.2% less CPU than the
untyped engine. Two expensive `inv15` pairs account for about 2.05 s of
that 2.30 s saving. Parsing dominates the process, and
[45,882 of 61,598 pairs](../experimental-results/v3.8.3/slot-analysis/natural/README.md)
have at most two source binders per side. With two different types and
only two such binders there is no second assignment to prune.

### Regression coverage

The [five-stage comparison](mixed-prefix/regression.json) used the original
66,080 Alloy4Fun files, with 4,482 identical AST exclusions. Both runs
used the same seed, dependencies, JDK, worker counts and memory budgets
as the [published study](../experimental-results/v3.8.3/README.md).
All 61,598 native replays matched and their decompressed ledger was
byte-identical. There were 18,778 structural zeros on corrected
positives, none among 42,820 negatives, and the paired distance sum was
664,083. All 1,849,678 eligible scores, 42,820 rankings, rewards, ties,
reference memberships and canonical form records agreed. The [separate
reference audit](mixed-prefix/reference-checks.json) checked 124,207
reference-pair scores, 4,142 oracle links and 17 static models with temporal
syntax against the prior controls. All seven natural and seven capability
arms retained their non-timing values. Fast and Certified each recognized
5,500 constructed equivalences. Bounded Alloy checks found no counterexample
on 18,778 natural claims or 29 controlled examples. All check records
agreed after excluding solve time. Both natural slot arms retained their
2,228 zeros and all positive distances within each arm. Only JSON key
order differed in 3,322 type-count fields.

The [stage timings](mixed-prefix/load.json) show 36 min 25 s for the
five stages versus 36 min 19 s previously (+0.26%). Estimated background
work averaged 0.57 logical CPUs over the run compared with 0.24 before.
The paired stage took 872.66 s versus 870.74 s and ranking took 529.17 s
versus 525.24 s. Neither stage invokes the slot canonicalizer.
The synthetic stage took 116.23 s versus 120.25 s. It includes untyped
search, process startup and parsing. The speedup on large mixed blocks
has little effect on overall runtime.

The independent synthetic suite, slot ablation suite, performance proofs
and v3.8.3 release verifier passed locally on the final implementation.
The earlier eager implementation also passed the full bounded Java suite
(113 named steps). The final change was checked with the focused suites
and a fresh five-stage run. See [historical checks](#historical-source-checks)
for an older standalone qualification that fails on both versions. Native
witness checks here cover the paired comparison. The ranking comparison
checks scores and ordering. The separate Additional Alloy corpus and the
historical exhaustive ranked witness run are outside this study.

Run `python3 -B docs/performance/mixed-prefix/compare.py` to check the
stored measurements and print the paired results. The trial ledger omits
the machine-specific physical source path and retains each input's relative
path and hash. The comparison with the full raw experiments used
[compare_runs.py](../experimental-results/v3.8.3/compare_runs.py).
With the complete candidate run available, add `--compact "$COMPACT"`
to the recount command to verify its receipt, trial records, native
replay ledger and bounded checks directly.
The formal model and the separate host-language checks follow below.

## Invariants checked first

Run `lean docs/performance/PrefixOrder.lean` with the pinned Lean toolchain. The
bounded workflow also checks this file. `Aligned.of_partitions` derives
type agreement from a common inventory of encoded block and ordinal pairs.
The encoding must be injective. The order of its strings need not be numeric.
`Aligned.keys` and `mixed_domains` prove that sorted declarations with those
targets compare exactly as their sequences of domains. A shared type does
not imply a shared domain. `projected_leaf` compares a renamed leaf by name
and then by tag. `OperandLoss.sound` strips one equal occurrence at a time
and proves a strict loss for every possible ordering of the operands.
`mixed_winner` combines those declaration and operand cases with first-winner
selection on any finite stream of candidates, including a capped prefix.
`delayed_refines` and `delayed_strict` prove that preparing the bound
on the second mapping preserves the selected object on every finite stream.

The model assumes the host comparator, the validity of the projected
comparisons, and that sorting is a permutation. The checks below relate
these hypotheses to Java. Lean does not check the JVM implementation.

## Static coupling review before patching SlotCanonicalizer

* Only the private PrefixBound inside canonicalizeOnce can suppress a
  construction. Its state belongs to one pass. SlottedEGraph invokes the
  enclosing canonicalizer for bounded comparison and uncapped representation.
  AlloyRewriteSystem shares sortOperands, which must stay unchanged. The
  diagnostic SlotAudit reads prepare, record, loses, domains and incumbent
  reflectively. Preserve these signatures and meanings. Keep the production
  Fast and Certified paths, native verifier and cost model untouched.
* SlotBindingBlocks normalizes independent scalar ALL/SOME declarations.
  Keep the checks for identical declaration headers, one VAR leaf and a
  closed UE/ONE(SIG) per declaration. Keep all wrapper and scope barriers.
  SlotPermutationSearch groups exact slotType strings in a TreeMap, includes
  singleton groups here and assigns distinct @group:block:ordinal names.
  The block index is fixed before iteration. Only the ordinal varies within
  its partition. Do not change mapping enumeration, cap, or visitor lifetime.
* AlloyTerm.renameVariable carries the type. AlloyTerm.compareTo compares
  head, atom, slot type, arity and then children. With the same declaration
  headers and distinct target atoms the sorted declaration order depends only
  on the target strings. The incumbent records those actual positions. Check
  total coverage by rejecting missing and duplicate positions from the fast
  path. For mixed declarations also verify the type at each assigned position
  against the incumbent before looking at domains. Uniform declarations
  already meet this check by construction. A changed type at the same label
  could otherwise outweigh any apparent domain loss.
* The commutative operand scan compares different occurrences, which can have
  different types. For mapped VAR leaves compare the projected atom first,
  then the original tag on equal atoms. Missing names, non-leaves and
  uncertain nested reorderings still require construction. Do not use the
  projected order to sort operands. It proves a loss only when every order
  loses. Ties still reach the full comparator with their provenance.
* No public API, new dependency, cache, compiler input or change of rewrite
  order is required. Check the changed compiler observations separately
  from the recorded historical assurance artifacts.

## Static coupling review before patching SlotBindingBlocksTest

Both the bounded Java suite and the slot ablation runner already execute
this test. Its package can call the existing canonicalize overload directly.
A fresh inert unary wrapper disables the outer-block bound without changing
scoping, normalization, enumeration, operand sorting or equality at a fixed
point. Removing the wrapper yields a differential oracle that constructs
every visited candidate. Use it for both capped and uncapped calls, including
mixed subset domains, repeated operands, scope barriers, free names and
multi-digit partition indices. Check a stream exceeding the cap in bounded
mode. No public switch, reflective access, or production counter is needed.
The separate v3.8.3 observer measures whether pruning actually happens.

## Static coupling review before extending the diagnostic observer

Use a separate copy of the v3.8.3 SlotAudit reader. No release artifact or
measurement class is an edit target. Its trace callback has the current
input, the exact map for this visit and the full winning term. Before
counting a rejected mixed typed candidate, ask the existing rename and
sortCommutative methods to build it and require compareTo against the
current full winner to be positive. This includes unary wrappers. The
extra call creates a new free-name table and sorts freshly allocated
children. It neither changes the mapping nor records a winner. Obtain
the mixed-cell designation from the sealed grid metadata so the check
does not depend on the new guard. Count and reconcile all checked losses
with those reported by the observer. Keep the instrumented reader out
of the timing path. The separate warm protocol calls the original public
representation builder with the unchanged set of measured inputs.

## Historical source checks

The bounded workflow audits the v3.8.3 compact against all Java files
including tests. Use the measured commit recorded in its checksummed
receipt to materialize that source inventory in a temporary directory.
Continue checking the current corpus, reclassification list, released
ledgers and paper tables. The published release and all digests remain
unchanged. With no commit history, the verifier still checks the on-disk
Java inventory against the release receipt.

The archived P5-11 standalone qualification is outside the bounded suite.
On both v3.8.3 and this candidate, `P511LexicalTransportTest` stops at
the same RAW `inbare` assertion for `x in none` before trying the slot arms.
Invoking its source check `P511Entrypoints.inspect` separately also
reports drift from the historical method-body pin on both revisions.
The mixed-prefix changes take the count from 1,535 to 1,546 resolved
symbols across the same 162 methods. The historical pin is unchanged.

## Reproduce the diagnostic and controls

Use the Java tree at `c62b1dfb6ee7b3dcba7e9fc02cbf0cb7aec6c1bd`, the
eight JARs in the v3.8.3 dependency ledger, OpenJDK 17.0.21.1 and Python
3.12. Run from a checkout with the new evidence. The measured Java change
is confined to SlotCanonicalizer and SlotBindingBlocksTest. The original
v3.8.3 JAR must match the published receipt. The candidate driver checks
the exact new binary. Use an empty directory for WORK. Set OLD_JAR to
the release JAR and ORIGINAL to the full v3.8.3 slot-typing-natural output
directory, which contains both pairs.csv files.

```bash
set -euo pipefail
study=docs/experimental-results/v3.8.3
probe=$study/slot-analysis/probe
case_dir=docs/performance/mixed-prefix
mkdir "$WORK"/{classes,observer}
cp "$probe"/{SlotAudit.java,run.py,summarize.py} "$study/slot-analysis/repeat_natural.py" "$WORK/observer/"
patch --batch --fuzz=0 -p1 -d "$WORK/observer" < "$case_dir/observer.patch"
cp=$(python3 -c 'import json,os,sys
print(os.pathsep.join(r["path"] for r in json.load(sys.stdin)))' < "$study/headline/reproduction/dependencies.json")
mapfile -t src < <(find src -name '*.java' -type f | LC_ALL=C sort)
javac --release 17 -encoding UTF-8 -cp "$cp" -d "$WORK/classes" "${src[@]}"
jar --create --file "$WORK/candidate.jar" --date=2026-12-29T00:00:00Z -C "$WORK/classes" .
python3 -B "$WORK/observer/run.py" . "$WORK/candidate.jar" "$WORK/trace" trace --workers 6
cmp "$WORK/trace/trace.csv" <(gzip -dc "$case_dir/trace.csv.gz")
for i in {0..11}; do
    if (( i == 4 )); then
        python3 -B "$WORK/observer/repeat_natural.py" . "$OLD_JAR" "$WORK/candidate.jar" \
            "$ORIGINAL" "$WORK/natural-repeats"
    fi
    order=(baseline candidate)
    if (( i % 4 == 1 || i % 4 == 2 )); then order=(candidate baseline); fi
    for version in "${order[@]}"; do
        driver="$probe/run.py"
        binary=$OLD_JAR
        if [[ $version == candidate ]]; then
            driver="$WORK/observer/run.py"
            binary="$WORK/candidate.jar"
        fi
        python3 -B "$driver" . "$binary" "$WORK/warm-$version$i" warm --workers 5 --replicate "$i"
    done
done
python3 -B "$WORK/observer/repeat_natural.py" . "$OLD_JAR" "$WORK/candidate.jar" \
    "$ORIGINAL" "$WORK/natural-replication"
python3 -B "$case_dir/uniform.py" "$WORK" "$OLD_JAR" "$WORK/candidate.jar"
```

The trace run uses the v3.8.3 input checksums, expected representation
hashes, iteration and rewrite counts. Only this untimed observer constructs
otherwise skipped candidates. The separate warm runs use the same input
order, shard assignment and arm order within a replicate for both binaries.
Two paired warmups per predicate precede 12 pairs for sizes 2–6, six for
size 7 and four for size 8. Each binary covers 260 predicates across four
initial replicates and eight follow-up replicates. Warm engine CPU is the sum of adaptation and representation
for one measured call. Take the median per predicate and arm across all
rounds within each study, then the geometric mean of the paired ratios within a cell.
Each cell contains five related predicate pairs. These timings exclude
parsing, process startup and CPU consumed by other threads.

The [uniform control](mixed-prefix/uniform.py) retains only the 70
single-type predicates in the first eight schedules. It runs both binaries
with the unmodified v3.8.3 warm observer, five JVMs per binary per block.
Each JVM processes its entire filtered schedule twice. Discard the first
pass and keep [all 22,400 measured calls](mixed-prefix/uniform.csv.gz)
from the second, using the same per-predicate warmups as before.

For each natural control, each letter of U–T–T–U / T–U–U–T is run on both
binaries in adjacent JVMs. Reverse the order of the binaries on alternate
pairs within a block and reverse the starting order in the second block.
Both versions use 16 workers, a 6 GiB heap and the same 66,080 files.
Every execution is checked against its own arm in the original study.

## Single-mapping follow-up

The first version at `475e58036` improved nontrivial mixed blocks but
constructed pruning state even if the generator produced only one mapping.
For all-distinct types the median increase in representation allocation
was 3,404 bytes in the first four warm blocks and 3,386 bytes in eight
further blocks. The latter showed a typed engine ratio of 0.922 for the
release divided by the first candidate on those 70 predicates. The
untyped ratio was also lower at 0.950, so only part of the slowdown can
reasonably be attributed to the extra work. Commit `ab0efe9e0` retains
the first candidate's measurements for comparison. Its paired stage
overlapped other CPU-intensive work. The timings above use a complete
fresh run after that work finished.

### Static coupling review before the second SlotCanonicalizer patch

The Lean lemmas delayed_refines and delayed_strict cover initialization
from the exact first candidate, including the disabled-bound case.
SlotPermutationSearch.forEach invokes its visitor serially and synchronously.
There is no concurrent observer, no escaping mutable map, and no prefetch
of the next visit. A local Consumer can own the incumbent and preparation
flag in place of the capturing lambda and single-element array. The first
visit cannot lose. On a second visit, initialize once from the immutable
input and record the existing winner before evaluating the loss. Mark even
an ineligible input prepared to avoid rescanning it. Preserve the empty
stream fallback, visit cap, strict winner test, and recorder on every
subsequent win. Nested partitions can still generate multiple visits when
outer groups are singletons. Avoid inferring the number of visits from
outer types. No change to SlotPermutationSearch, PrefixBound, ordering,
rewrites or consumers is needed.

The separate diagnostic prepares eagerly. Its eligibility count
describes the shape of the input. Production allocations are measured separately.
The first candidate always wins in both schedules. The warm and natural
measurements use the production visitor. Keep the observer Java unchanged.

### Result of delaying the bound

For all-distinct predicates, the final visitor allocated a median of
2,626 fewer bytes per typed call than v3.8.3 in the first four blocks and
818 fewer in the next eight. The corresponding typed CPU ratios were
1.013 and 0.962. Untyped ratios were 1.014 and 0.949. The consistent
improvement in allocation did not give a consistent timing advantage.
