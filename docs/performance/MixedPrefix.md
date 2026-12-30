# Prefix pruning across exact slot types

## Findings against v3.8.3

The prefix check now applies when independent declarations have different
types. Each exact-type partition owns fixed target labels. An assignment
can move a variable to another label within the partition, while the type
at every target stays fixed. The check uses that fact to compare the
ordered domains and, on a tie, the operands. It still visits every mapping.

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
| 7 | 7,776 | 693 | 0.67× | 1.36× | 1.99× |
| 8 | 31,104 | 1,644 | 0.69× | 3.16× | 4.82× |
| 9 | 155,520 | 14,701 | 0.90× | 3.48× | 3.76× |
| 10 | 777,600 | 27,375 | 2.29× | 11.23× | 4.91× |

Across these 40 predicates, typed won 39 comparisons after the patch and
13 before. Over all 450 mixed predicates, the typed engine improved by
1.31× on average and process wall time by 1.10×. Over the full 540, the
number of typed engine wins rose from 345 to 394. Parsing, JVM startup,
and adaptation remain important for small inputs. At one type the two
arms have the same permutation space. With all types distinct the typed
arm has one mapping and cannot skip construction.

The four initial [warm controls](mixed-prefix/warm.csv.gz) compared
20,480 calls on each binary using the same predicate order within a block.
For eight binders and two types, the typed engine improved by 9.64×
relative to the old typed engine. Its advantage over the new untyped
engine was 9.34×. The median across predicates of median representation
allocation fell from 194.87 to 9.07 decimal MB per typed call. The two
ratios have different denominators. The earlier [published warm
control](../experimental-results/v3.8.3/slot-analysis/README.md) used
separate JVMs.

### Natural workload

The [16 interleaved executions](mixed-prefix/repeats.json) reproduced every
non-timing value of the corresponding natural slot arm. Each mean below
covers four JVMs. Engine and parse CPU sum worker times in seconds.

| Version | Arm | Mean wall s | Mean engine CPU s | Mean parse CPU s |
| --- | --- | ---: | ---: | ---: |
| v3.8.3 | Untyped | 19.495 | 13.448 | 149.821 |
| Candidate | Untyped | 19.755 | 13.242 | 151.210 |
| v3.8.3 | Typed | 19.545 | 10.756 | 149.952 |
| Candidate | Typed | 19.382 | 10.689 | 148.805 |

Typed engine CPU fell by 0.6% versus the original typed engine. The
wall-time ranges overlap for each arm. Untyped wall time rose by 1.3%
while its engine CPU fell by 1.5%. None of these small differences
establish a repeatable end-to-end improvement or slowdown. Parsing
dominates, and 45,882 of the 61,598 pairs have at most two source
binders per side.

### Regression coverage

The [five-stage comparison](mixed-prefix/regression.json) used the original
66,080 Alloy4Fun files, with 4,482 identical AST exclusions. All 61,598
native replays matched. There were 18,778 structural zeros on corrected
positives, none among 42,820 negatives, and the paired distance sum was
664,083. All 1,849,678 eligible scores, 42,820 rankings, rewards, ties,
reference memberships and canonical form records agreed. The [separate
reference audit](mixed-prefix/reference-checks.json) checked 124,207
reference-pair scores, 4,142 oracle links and 17 static models with temporal
syntax against the prior controls. All seven natural and seven capability
arms retained their non-timing values. Fast and Certified each recognized
5,500 constructed equivalences. Both natural slot arms retained their
2,228 zeros and all positive distances within each arm. Only JSON key
order differed in 4,597 type-count fields.

The [stage timings](mixed-prefix/load.json) show 43 min 26 s for the
five stages versus 36 min 19 s previously. Other work averaged 11.31
logical CPUs in the paired stage compared with 0.37 before, including
the untimed observer and some local checks. The paired stage took 381 s
longer. It does not call the slot canonicalizer. The timed slot stages
ran later under low background load. The complete synthetic stage took
118.24 s versus 120.25 s. The large speedups on selected predicates
therefore translate to a much smaller saving for the whole grid.

The independent synthetic suite, slot ablation suite, bounded Java checks,
performance proofs and v3.8.3 release verifier passed locally. Native
witness checks here cover the paired comparison. The ranking comparison
checks scores and ordering. The separate Additional Alloy corpus and the
historical exhaustive ranked witness run are outside this study.

Run `python3 -B docs/performance/mixed-prefix/compare.py` to check the
stored measurements and print the paired results. The trial ledger omits
the machine-specific physical source path and retains each input's relative
path and hash. The comparison with the full raw experiments used
[compare_runs.py](../experimental-results/v3.8.3/compare_runs.py).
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

The older P5-11 standalone qualification hashes resolved method bodies.
It already differs from its historical pin on v3.8.3. The archived
qualification is outside the bounded suite. Preserve that pin. The
mixed-prefix edit changes the observed census from 1,535 to 1,543
resolved symbols across the same 162 methods.

## Reproduce the diagnostic and controls

Use the Java tree at `475e580363b428df2e7de01c2da145ab49e6a5bd`, the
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
python3 -B "$WORK/observer/run.py" . "$WORK/candidate.jar" "$WORK/trace" trace --workers 3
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

For the natural control, each letter of U–T–T–U / T–U–U–T is run on both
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
reasonably be attributed to the extra work. The published measurements
for the first candidate are retained in this commit for comparison.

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

The separate diagnostic may prepare eagerly. Its eligibility count
describes the shape of the input, not the number of production allocations.
The first candidate always wins in both schedules. The warm and natural
measurements use the production visitor. Keep the observer Java unchanged.
