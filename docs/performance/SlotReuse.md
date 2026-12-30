# Reusing slot assignments during canonicalization

The [nested rule](NestedPrefix.md) kept the right winner, but its
typed synthetic representation CPU rose 1.04% in the earlier matched
test. Two changes remove work paid on every assignment. The canonicalizer
reads a reusable map and overwrites only the part that changed. A
prepared checker also skips domain projection when each exact slot type
determines a single domain in that block. Ordinary snapshot consumers and
the fallback for different domains within one type keep their old behavior.

## Measured effect

[Three pinned binaries](slot-reuse/binaries.json) ran in all six JVM
orders. A is the pre-nested implementation `c62b1dfb6`, B the nested
implementation `e955c9d24`, C the combined change `ab4f342b4`.
The earlier slowdown reproduced in the new controls. B used 1.00% more
typed CPU than A. C used 43.33% less than A and 43.89% less than B.

### Synthetic control

[Warm measurements](slot-reuse/warm.json) on the same 260 predicates
used twelve balanced blocks. The five shards in each block had identical
inputs, warmups, order, repetitions and output digests across binaries.
Each column in milliseconds is the mean across blocks of summed
per-predicate medians for thread CPU in representation construction.
A win means less CPU than B on that entire block.

| Group | A ms | B ms | C ms | CPU vs B | Allocation vs B | Wins |
|---|---:|---:|---:|---:|---:|---:|
| Typed | 1,349.50 | 1,362.95 | 764.71 | −43.89% | −69.22% | 12/12 |
| Mixed typed | 118.73 | 120.51 | 107.18 | −11.06% | −5.93% | 12/12 |
| Uniform typed | 1,230.77 | 1,242.44 | 657.52 | −47.08% | −91.58% | 12/12 |
| Uniform typed, eight binders | 1,061.86 | 1,079.44 | 560.49 | −48.08% | −96.78% | 12/12 |
| Untyped | 2,540.55 | 2,542.18 | 1,691.51 | −33.46% | −87.42% | 12/12 |

The ten uniform eight-binder predicates account for most of the original
cost. In one traversal per predicate the nested checker still sees
2,177,280 assignments and builds just 279 candidates. It cannot save
much more by rejecting additional candidates.

A [focused profile](slot-reuse/profile.json) isolated these ten inputs
in both arms. Each trace used two warmups and six measured rounds per
arm. Flight Recorder attributed 14.39 GB of sampled main-thread
allocation to the visitor out of 15.04 GB including warmups and setup.
The table uses direct thread counters for the 120 measured calls only.
The intermediate JAR came from `dd10d8459`. These single profile runs
help identify costs. The twelve matched blocks above measure the net
change independently.

| Implementation | CPU seconds | Allocated GB |
|---|---:|---:|
| Nested | 12.055 | 11.222 |
| Reusable assignments | 11.596 | 0.358 |
| Reuse plus fixed domains | 6.915 | 0.353 |

Reusing the map eliminated most allocation. Repeated domain projection
still dominated many visits. For example, a block with eight declarations
over one signature always has the same sorted declaration prefix. Checking
that property once eliminates all later per-slot lookups and comparisons
for that prefix. The same argument works on mixed blocks as long as the
domain is constant separately within each type. An erased type that puts
two different signatures in one partition still needs the full scan.

### Natural controls

[Original comparisons and generated modules](slot-reuse/natural.json)
used six balanced blocks and the same uninstrumented drivers, two warmups
and three measured rounds as the nested study. Groups are fixed by the
original A to B decision counts. Values exclude parsing and adaptation.

| Workload | Size | A ms | B ms | C ms | C vs A | C vs B |
|---|---:|---:|---:|---:|---:|---:|
| All original pairs | 61,598 | 5,583.56 | 5,437.47 | 5,461.92 | −2.18% | +0.45% |
| Gained skips | 5,296 | 1,110.03 | 946.68 | 947.81 | −14.61% | +0.12% |
| Recursive mixed gains | 1,386 | 439.67 | 397.01 | 396.30 | −9.87% | −0.18% |
| Unchanged skips | 56,302 | 4,473.53 | 4,490.80 | 4,514.11 | +0.91% | +0.52% |
| Crowdfunding, module 527 | 4,177 | 247.33 | 211.60 | 212.20 | −14.20% | +0.28% |
| EPXCrowdsale, module 532 | 5,202 | 709.09 | 409.68 | 387.80 | −45.31% | −5.34% |

The aggregate advantage over A held in every block on original pairs and
both generated modules. The small differences against B went both ways
on original pairs (−0.71% to +2.19%, three wins), the gained subset
(−1.33% to +1.98%, four wins) and module 527 (−8.75% to +8.06%, two
wins). Module 532 improved in all six. No equivalence margin was set.
These controls support retained gains over A without establishing an
additional speedup for the whole natural workload. The two additional
timing controls cover the two smallest of the seven generated modules.
[Block ranges and allocation changes](slot-reuse/summary.json) are
computed from the same observations.

## Natural correctness checks

The fresh audit checks every mapped assignment. At each eligible step
it demands the same rejection bit as the previous nested checker. On a
cached declaration prefix it independently recomputes the full projection
and requires both a tie and identical ordered domains. It fully constructs
every visited candidate, including skips, and checks identity with the
first full-scoring minimum after every step.

[Every output row matched](slot-reuse/parity.json) the previous audit:
61,598 original pairs, 123,196 side records, 48,762 additional modules
and 510,792 additional local predicate declarations. The complete counts
are [unchanged](nested-prefix/counts.json). The traversal covered 687,482
original visits and 8,339,798 visits on additional representatives.
Including duplicate paths gives 911,713 additional predicate occurrences
and 15,566,570 visits. All 74,319 additional paths matched by size and
digest. The same 581 representatives covering 599 paths failed to load.
Mixed skip counts stayed at 20,990 and 6,289,524 respectively. This is a
bounded typed Slotted audit on loaded predicates. Its additional pair
statistics use the existing inventory. It does not reevaluate historical
additional Alloy solver verdicts.

## Full experiment and regression results

The five-stage run `a6cf4981-ede2-4730-8f65-c6450ee810f3` used the
same 66,080 original files, frozen dependencies and 16 workers. The
ranking stage ran in one 12 GiB JVM after 90 seconds of sustained
availability, starting with 15.66 GiB available. See the comparisons
against [the nested version](slot-reuse/regression.json) and
[the pre-nested baseline](slot-reuse/baseline.json).

* All 61,598 scored pairs matched, including native actions and distances.
  All 18,778 positive pairs retained zero distance. No canonical forms,
  reward points, 42,820 ordered rankings or 1,849,678 scores changed.
* [Independent replay](slot-reuse/reference-checks.json) reproduced the
  124,207 direct reference comparisons, 4,142 oracle links and 17 temporal
  controls. The decompressed native replay CSV matched B exactly.
* Every natural and capability arm retained its results. Slotted, Fast
  and Certified each recognized all 5,500 constructed equivalences. The
  typed slot run differed from B in JSON key order in 10,719 map fields,
  with identical keys and values. [All bounded checks](slot-reuse/checks.json)
  agreed, including 18,778 natural claims, four probes and 29 capability cases.
* All [1,080 synthetic trials](slot-reuse/trials.jsonl.gz) succeeded.
  All representation hashes, iteration and graph counts were unchanged.
  The independent observer's uncompressed trace matched
  [B's trace](nested-prefix/trace.csv.gz) byte for byte, including
  visits, skips, materializations and first-winner update counts.
  It rebuilt all 1,003,480 rejected mixed typed assignments to verify
  strict loss. The uniform and untyped grid checks compare complete
  trace counts and outputs without rebuilding billions of rejected trees.

The [measured synthetic stage](slot-reuse/load.json) took 86.18 seconds,
down from 118.23 seconds with B (27.11% less elapsed time). The entire
five-stage interval through the start of finalization took 2,261 seconds
versus 2,313 seconds. These single-run totals include preparation and
scheduling. Host load is sampled, so a near-zero estimate of other CPU
use can fall just below zero from sampling error.

In the single original workload run the typed arm used 10.54 engine CPU
seconds, up from 10.19 with B and below 10.68 with A. Its wall time fell
from 19.50 to 19.09 seconds versus B. The untyped arm used 12.83 CPU
seconds versus 12.85 and took 19.55 seconds versus 19.45. The paired
controls above provide the repeated comparison. The single run does
not establish a general end-to-end natural speedup.

All five performance Lean files, both slot suites and the v3.8.3 release
verifier passed. The search suite performed 1,307,813 checks, including
exact visitation order against retained snapshots, read-only and
reentrant callbacks, shadowing and the capped prefix. The independent
binding-block suite performed 309 checks.

## Proof before integration

[SlotReuse.lean](SlotReuse.lean) treats an environment as pointwise lookup.
An update preserves every untouched key. The last write to a key eliminates
dependence on its incoming value. Therefore applying a new suffix to the
previous leaf agrees with replaying that leaf's common prefix and the new
suffix from scratch whenever the new suffix covers the old suffix.
`advance` derives coverage from fixed source columns in the changed block
and every inner block. No assumption about target encoding, type count,
or absence of shadowing is necessary.

`initial` includes an empty first assignment. `stream` preserves the whole
state of any synchronous fold on every finite prefix. This includes
retained labels, the first best object and its provenance, rejection
counts and the 40,320 cap. The theorem concerns values observed during
the callback. A client that retains the mutable backing map itself would
violate its assumptions. Java supplies the fixed column order and the
unchanged prefix before each pivot. The proof was checked before the
Java edits with Lean 4.35.0. The only axioms reported were propositional
extensionality and quotient soundness.

## Static coupling review before editing SlotPermutationSearch

The class is package-private. The existing forEach has one production
caller in SlotCanonicalizer, two test classes, and the external grid
observer. SlotPermutationSearchTest.verifyBlockOrder retains the map
objects with visits::add and checks them after traversal. Preserve that
entry point with independent immutable snapshots and keep all existing
callers on it during this patch. Add a separate package-private
forEachBorrowed entry point with a read-only view valid for one callback.
The workspace must be local to the traversal and inaccessible to other
calls, including reentrant calls.

The private nextPermutation has one call site in visit. The pivot search,
swap, suffix reversal, cap test and visitation order need no change.
Returning the pivot instead of a success flag exposes the first index
that can change. The swap and all reversed indices lie at or after the
pivot. A fresh inner level starts at index zero and fills every key.
Block.names is fixed by List.copyOf on a LinkedHashSet and the target
labels are immutable strings. A return across several levels therefore
refreshes all keys of the old suffix before the next leaf is observed.
The snapshot path must fill every index in each new map. There are no
changes to block collection, eligibility, label naming, limits, shared
rewrite operations or persistent state.

## Static coupling review before editing SlotCanonicalizer

Only canonicalizeOnce passes a visitor to the search. Selection.accept
reads names through PrefixBound.loses (including projectedOrder), then
through rename if needed. Both use get on string keys. Recursive rename
uses an independent map for free names. The immutable term stores label
strings. PrefixBound.record stores an immutable winner and rebuilds a
private label index. Neither retains an assignment, view, entry, iterator
or deferred computation. No consumer uses map iteration order. Switch
this one invocation for both bounded comparison and uncapped representation.
The prefix checker, domain array, sort, selection logic and search observer
entry points stay unchanged.

## Static coupling review before editing SlotPermutationSearchTest

The two existing snapshot collectors remain untouched. The standalone
main can compare copied borrowed assignments against retained snapshots
in exact order, including the last capped assignment. Use the existing
declaration builder, a product with shadowed names and a reentrant
callback. Assert that mutation is rejected. No producer dependency on
test code, reflection or timing thresholds is required.

## Static coupling review before adapting the grid observer

The historical SlotAudit trace path independently walks a scoped term,
using reflection for the unchanged PrefixBound, rename and sort methods.
It calls loses and consumes names synchronously without saving the map.
Use the borrowed API for the new trace. Leave the two baseline observers
and all warm timing paths untouched. Check the complete trace against the
previous snapshot trace, including rejection totals and winner counts.
The production artifact never loads the trace observer during measurement.

## Static coupling review before adapting the natural observer

The [prior observer](nested-prefix/instrument.py) pins the whole
SlotCanonicalizer source and scores every visit. At the map-only step, the production change
in this class is the spelling of the traversal call. The final observer
also checks the domain optimization as described below. Leave the instrumented selection, reference
checkers and full scoring unchanged. All reads are synchronous. Use the
same census, matched historical traversal counts and module inventory.
Check each complete row against the nested study separately, since the
older comparison against the pre-nested baseline deliberately removes
some new columns. Neither diagnostic class belongs in the timed JARs.

## Static coupling review before caching invariant domains

The [additional proof](PrefixOrder.lean) establishes fixed_prefix and
cached_domains for every family aligned by label and type whose domain
is a function of type. This condition is checked per traversal. Structural
equality of AlloyTerm agrees with a zero full comparison. For eligible
declarations the payload is a closed ONE of an atomic signature, so its
structure survives rename and sort.

PrefixBound.prepare is private and used by canonicalizeOnce and the
external observers. All callers supply SlotPermutationSearch assignments
of the same scoped, normalized term. scopeDeclaration gives unique bound
names. A normalized exchange block contributes every slot, including
singletons, partitioned by exact type. The immutable target label encodes
block and ordinal. No inner binder can overwrite an outer scoped name.
Labels remain unique on further passes and the declarations have matching
headers. The prior Aligned.of_partitions proof therefore applies to every
candidate of this block. This shortcut relies on the generated mapping
family and must not be used for arbitrary user-supplied maps.

Use one structural check per prepared bound. Compare to the first domain
in a uniform block. For mixed blocks compare to the first observed
domain for each exact tag. A mismatch, including after type erasure,
keeps the full position, type and domain checks. Keep recording the
incumbent, checking unique positions and supplying domains in its actual
sorted order for observers. No change to the body comparison, rejection
test, tie policy, public API or traversal. Recheck all natural decisions
and synthetic traces because this optimization bypasses repeated work.

## Static coupling review before extending the natural observer for fixed domains

The domain optimization also changes the source digest. Use an isolated
copy of the pinned nested instrumentation with the new digest, plus the
unchanged prior private checker from e955c9d24. Require the same skip bit
at every visit. For every domain shortcut require the unoptimized scan to
return zero and reproduce every domain in incumbent order. The diagnostic
scan reuses the private scratch array after the production decision. It
must restore the cached entries before continuing. There is no switch in
the production code. The full-scoring and historical row checks remain
independent of these assertions.

## Reproduction

Build the three revisions in [binaries.json](slot-reuse/binaries.json)
with JDK 17, the [frozen dependency order](../experimental-results/v3.8.3/headline/reproduction/dependencies.json),
sorted sources and the fixed JAR timestamp as in the
[mixed study](MixedPrefix.md). The previous nested observer patch is
reused. Its trace driver for C takes the new borrowed path, while warm
measurements invoke public production representation directly for every
binary. The measured JAR excludes all diagnostic classes.

Use fresh directories and absolute local paths for the environment
variables. Set BASE, NESTED and CANDIDATE to A, B and C respectively.
Use ORIGINAL for the full typed pairs CSV and ADDITIONAL, PLAN and
PRIOR as in the [earlier inventory](mixed-prefix/natural/README.md).
Use PREVIOUS_WORK for the nested raw census. The controls and observer
initially used B's pairs and the paired audit was repeated against C's
fresh pairs after the five-stage experiment.

```bash
set -euo pipefail
study=docs/experimental-results/v3.8.3
nested=docs/performance/nested-prefix
here=docs/performance/slot-reuse
export WORK="$ROOT/census" DRIVERS="$ROOT/drivers" RESULTS="$ROOT/warm"
export JAR="$CANDIDATE"
mkdir -p "$ROOT"/{tool,warm,drivers/{a,b,c}}
cp "$nested"/{census.sh,instrument.py} "$ROOT/tool/"
patch --batch --fuzz=0 -d "$ROOT/tool" -p1 < "$here/observer.patch"
bash "$ROOT/tool/census.sh"
python3 -B "$here/reconcile.py" "$PREVIOUS_WORK" "$WORK"
for side in a b c; do
    driver="$DRIVERS/$side"
    cp "$study"/slot-analysis/probe/{SlotAudit.java,run.py,summarize.py} \
        "$study"/slot-analysis/repeat_natural.py "$driver/"
    patch --batch --fuzz=0 -d "$driver" -p1 < docs/performance/mixed-prefix/observer.patch
    case $side in a) jar=$BASE ;; b) jar=$NESTED ;; c) jar=$CANDIDATE ;; esac
    sed -i "s/$(sha256sum "$BASE"|cut -d' ' -f1)/$(sha256sum "$jar"|cut -d' ' -f1)/" "$driver/run.py"
done
sed -i 's/SlotPermutationSearch.forEach(input/SlotPermutationSearch.forEachBorrowed(input/' "$DRIVERS/c/SlotAudit.java"
python3 -B "$DRIVERS/c/run.py" . "$CANDIDATE" "$ROOT/trace" trace --workers 6
cmp <(gzip -dc "$nested/trace.csv.gz") "$ROOT/trace/trace.csv"
bash "$here/warm.sh"
python3 -B "$here/warm.py" "$RESULTS"
python3 -B "$here/natural.py" "$ROOT/natural" "$ORIGINAL" "$ADDITIONAL" "$PLAN" "$BASE" "$NESTED" "$CANDIDATE"
mkdir "$ROOT/report"
cp "$here/summary.py" "$RESULTS/warm.json" "$ROOT/natural/natural.json" "$ROOT/report/"
python3 -B "$ROOT/report/summary.py"
```

For the diagnostic profile, run the existing warm SlotAudit main on
[the ten N8 inputs](slot-reuse/profile-input.tsv) in order 0, one JVM
per JAR. Use the snapshot observer class on the classpath after the
measured binary and dependencies. Use `-XX:ActiveProcessorCount=1`,
`-Xmx768m`, `-XX:+UseSerialGC` and
`-XX:StartFlightRecording=filename=run.jfr,settings=profile,dumponexit=true`.
Export with `jfr print --json --stack-depth 18 --events jdk.ExecutionSample,jdk.ObjectAllocationSample run.jfr | gzip > run.json.gz`.
Run `python3 -B docs/performance/slot-reuse/profile.py run.json.gz` to
attribute samples. The JVM's representation CPU and allocation readings
are fields 7 and 9 of the ten-field observer output.

The standalone checks are `lean docs/performance/SlotReuse.lean`,
`lean docs/performance/PrefixOrder.lean`,
`bash scripts/run_slot_typing_ablation_tests.sh`,
`bash scripts/run_slot_typing_synthetic_tests.sh` and
`bash scripts/verify_v383_release.sh`. The five-stage and replay
comparison procedures are the [same as for the nested study](NestedPrefix.md#reproduction).
