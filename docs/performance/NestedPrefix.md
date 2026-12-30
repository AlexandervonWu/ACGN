# Prefix pruning through nested commutative operators

For example, exchanging two bound names can turn an equality over
`x, y` into an equality over `y, x`. Comparing the first operand would
decide too early. Once both equalities have the same sorted children, the
next ordered sibling can decide the result. The visitor can now prove
that tie without building the two reordered trees.

The [production change](../../src/is/fivefivefive/CanDis/core/egraph/SlotCanonicalizer.java)
is confined to the private Slotted prefix checker. It avoids building
losing candidates. Enumeration, rewrites, sort order and the main
Fast and Certified comparison engines are unchanged. The measured
revision is `e955c9d24` against `c62b1dfb6`. The subsequent commits
add diagnostics and results outside the measured path.

## How often the rule applies

The [census](nested-prefix/counts.json) counts a hit once per row when
any eligible mixed-type pass skips at least one construction. The last
two rows overlap the others. The datasets also overlap each other.

| Population | Rows | Mixed competition | Previous hits | New hits |
|---|---:|---:|---:|---:|
| Original scored pairs | 61,598 | 3,431 | 2,043 | 2,477 |
| Additional declarations in representative files | 510,792 | 110,488 | 3,331 | 108,932 |
| Additional declarations weighted by path | 911,713 | 217,683 | 4,625 | 215,384 |
| Of which seven generated modules | 503,810 | 197,718 | 0 | 197,718 |
| Remaining additional occurrences | 407,903 | 19,965 | 4,625 | 17,666 |
| Additional native pair inventory | 94,385 | 4,899 | 3,000 | 3,416 |
| Additional raw-distinct pair inventory | 59,883 | 3,370 | 1,890 | 2,300 |

We verified all 74,319 additional paths, their lengths and hashes. The
48,762 import-safe representatives include the same 581 load failures
covering 599 paths. Every local predicate on loaded files except generated
dollar names is included. The last two rows join those predicate results
to the existing pair inventory. This is a fresh bounded typed Slotted
search audit, independent of Alloy satisfiability. It does not rerun the
historical additional solver or native proof pipeline.

The [decision counts](nested-prefix/decisions.json) include every visit
after the first mapping per mixed traversal. Full scoring supplies the
number of actual strict losses. The middle column disables only recursion
into commutative children and keeps the new immutable header comparisons
and ordered body projection.

| Population | Competitors | Previous skips | Without recursion | Full new rule | Strict losses |
|---|---:|---:|---:|---:|---:|
| Original | 35,025 | 10,657 | 12,205 | 20,990 | 22,568 |
| Additional, path weighted | 6,357,658 | 23,853 | 453,901 | 6,289,524 | 6,331,571 |
| Generated subset | 5,831,880 | 0 | 411,840 | 5,831,880 | 5,831,880 |
| Remaining additional | 525,778 | 23,853 | 42,061 | 457,644 | 499,691 |

Recursion accounts for 8,785 extra original skips and 5,835,623 extra
additional skips. On the generated subset it catches all 5,420,040 cases
that previously stopped at nested inequality or conjunction. See the
[earlier breakdown](mixed-prefix/natural/README.md). The visitor still
scores 1,578 original and 42,047 additional mixed strict losses in full.
It also preserves every tie and improvement. Uniform-type blocks share
the same checker. Their skip counts rose from 35,108 to 61,246 and from
43,747 to 348,234 respectively.

Every new rejection was a strict loss. No earlier rejection disappeared.
Across 687,482 original side visits and 8,339,798 additional representative
visits (15,566,570 weighted), the selected object agreed by identity with
full scoring after every visit. The [prior census comparison](nested-prefix/history.json)
also checked each module, declaration identity, old decision counts,
visits, pass and cap counts, original distance and graph statistics.
Three additional declarations hit the 40,320 cap, covering five occurrences.
These checks establish parity for the specified traversal, including its cap.

## Paired performance controls

[Four order-balanced blocks](nested-prefix/timings.json) compare the
production JARs with separate JVMs in AB, BA, BA, AB order. Each original
pair uses two warmups and the median of three timed comparisons after
parsing and adaptation. Each generated module uses two warmups and the
median of three passes over all its typed inputs. Figures are sums of
thread CPU or allocated bytes across the four blocks, expressed as
percentage changes. Negative values indicate a saving. The CPU range
gives the smallest and largest paired changes across blocks.

| Workload | Size | CPU | Block range | Allocated bytes |
|---|---:|---:|---:|---:|
| All original pairs | 61,598 | −2.00% | −3.85 to −0.57% | −3.16% |
| Any extra skip | 5,296 | −14.28% | −15.89 to −12.98% | −16.80% |
| Of which recursive mixed gains | 1,386 | −9.91% | −12.10 to −8.77% | −12.54% |
| Checked, unchanged skip count | 3,865 | +1.86% | −0.44 to +3.52% | +0.03% |
| No active check | 52,437 | +0.94% | −0.87 to +2.32% | +0.04% |
| Crowdfunding, module 527 | 4,177 predicates | −15.16% | −18.81 to −9.49% | −24.07% |
| EPXCrowdsale, module 532 | 5,202 predicates | −39.75% | −40.70 to −39.12% | −42.97% |

The control group that never called the checker also slowed slightly.
The extra scan can cost time when it proves no loss, but these four
blocks do not isolate the small difference from JVM variation. Large
repeated bags can require quadratic sibling scans at a level. The two
generated controls are the smallest by predicate count and their output
digests matched across all trials. Their times do not estimate the whole
additional corpus. These are isolated CPU measurements, excluding file
loading, parsing and the other stages of the full study.

## Full five-stage regression

The [comparison](nested-prefix/regression.json) uses clean, pinned builds
of both versions with the same 66,080 input files. The new run is
`d346ad0e-8652-4bdf-9e72-2a8c709a1713`. An earlier attempt stopped when
available host memory fell below 3 GiB during ranking. The fresh study
restarted from the first stage. Admission to ranking required 90 seconds
with at least 15 GiB available. One 12 GiB JVM processed the whole cohort,
starting with 15.50 GiB available. The new producer and experiment state
were on the same external volume as the results. The previous producer
was on internal storage.

* All 61,598 native replays matched. The exported replay CSVs matched
  byte for byte after decompression. Pair distances, the 18,778 zero
  verdicts and the 303 command-only zeros were unchanged.
* All 42,820 ranking rows and their 1,849,678 ordered scores matched.
  The 4,323 reference records, 181 pool form records, 124,207 equivalence
  decisions and reward points agreed. [Independent replay](nested-prefix/reference-checks.json)
  gave zero scalar disagreements. The 4,142 oracle links and 17 temporal
  controls also matched.
* The seven natural arms, seven capability arms and two slot typing arms
  agreed on every non-timing value. The typed natural arm reordered 1,670
  JSON map fields. No map entry changed. On the targeted 5,500 generated
  equivalences, Slotted, Fast and Certified each recognized 5,500.
* [Bounded controls and trace comparison](nested-prefix/checks.json)
  matched 18,778 natural claims, four probes and 29 capability checks.
  All [1,080 synthetic observations](nested-prefix/trials.jsonl.gz)
  succeeded with identical representation hashes and graph counters.
  The [independent trace](nested-prefix/trace.csv.gz) preserved visits
  and winner counts. Full scoring verified all 1,003,480 skipped mixed
  typed assignments, 16 more than before. The uniform and untyped grid
  checks compare outputs and traversal counts without reconstructing
  billions of skips individually.

In the [host measurements](nested-prefix/load.json), the two slot arms
together took 42.33 and 42.35 seconds. Typed engine CPU fell from 10.68
to 10.19 seconds, while typed wall time went from 19.35 to 19.50
seconds. Untyped engine CPU fell from 13.26 to 12.85 seconds and wall
time from 19.75 to 19.45 seconds. The entire run increased from 2,185 to
2,313 seconds. That interval includes roughly 105 seconds of waiting
before ranking. The synthetic stage took 118.23 seconds versus 116.23.
The CPU controls above exclude admission, file I/O and parsing.

## Synthetic timing regression

A [12-block warm control](nested-prefix/grid-warm.json) repeated the
previous 260-predicate subset from the 540-predicate grid. It alternated
the JAR order in AB, BA, BA, AB cycles. Within each block the two JARs
ran the same shard schedules. Both arms used the same number of timed
rounds per predicate. Summing per-predicate medians over blocks gives
**1.04% more typed representation CPU** (higher in 11 of 12 blocks)
and 3.59% fewer allocated bytes. Untyped CPU fell 0.11% and allocation
fell 1.18%. This is a throughput tradeoff for the synthetic grid.
The separate original-corpus controls saw lower CPU in all four blocks.

The [breakdown](nested-prefix/grid-slices.json) explains why the
synthetic result differs. The original mixed bound already skipped
1,003,464 of 1,057,806 mixed typed visits. Only the two companion
predicates in `grid0078` gain any new mixed skips. Their warm CPU fell
12.61%. The 188 other warm mixed cases have the same skip counts and
used 2.57% more CPU. Together the 190 mixed cases used 2.42% more.

The largest contribution in absolute time comes from the ten uniform
eight-binder predicates. Their aggregate median CPU per block increased
from 1,067.6 to 1,083.4 ms (+1.48%, higher in all 12 blocks). The
visitor still enumerates 2,177,280 assignments. Avoiding 301 more
constructions, from 580 to 279, saves little work relative to that
enumeration. The measurements cannot attribute every timing change
to a particular branch of the compiled JVM code. There is no new
special case to bypass the general rule for this grid.

## Proof before integration

[PrefixOrder.Nested](PrefixOrder.lean) models structural values separately
from the candidate object carrying provenance. The generalized results
were checked with Lean 4.35.0 before changing Java. The proofs depend on
propositional extensionality only.

* The local slot key can tie for distinct structures. The full comparison
  breaks ties. `antisymm` proves antisymmetry of the resulting order.
* `ordered_sound` lifts equal prefixes and a strict decision through ordered
  children. `bag_sound` removes one occurrence at a time. A strict decision
  requires all earlier rows to rule out a smaller or unknown child and
  all remaining candidates to lose at the deciding position.
* `reordered_sound` permits any permutation for strict loss. If the scan
  instead consumes a complete bag of equal occurrences, the two canonical
  lists coincide because both are sorted under the same antisymmetric
  order. An uncertain cross-comparison may disable loss without disabling
  this independent equality proof.
* `projection_sound` composes both cases by induction on arbitrary finite
  depth. Headers include the projected name, type and arity in host order.
  `winner` composes a strict body decision with a tied declaration prefix
  and delayed initialization. The entire first winning object is preserved
  for every finite stream, including capped prefixes.

The model assumes the host structural comparator, correct projection of
headers, and that each commutative child list is sorted by the common
key with its full tie-break. Java correspondence is checked separately.

## Static coupling review before the SlotCanonicalizer patch

The only production edit site is private PrefixBound. SlotPermutationSearch
supplies a synchronous map per visit. SlottedEGraph uses the same search
for bounded comparison and uncapped representation. The shared
sortOperands is also called by AlloyRewriteSystem. Preserve it, localSlotKey,
full rename, compareTo, the 40,320 cap, the eight-pass bound, the actual
winner test and the private observer entry points and fields. No new
cache, rule, dependency, public option or graph state is needed.

AlloyTerm.compareTo orders head, atom, type, arity and children. On an
ordinary node, rename and sort preserve the first four fields, including
a differing atom. A VAR needs a mapped name. An unknown free name still
forces full scoring. Never descend through a binder or declaration.
The unchanged outer scan can use new nested decisions immediately.
An ordered body such as an implication can use the same structural
projection after a domain tie. This does not change rewrite expansion.

Use a separate occurrence mask per nested call. A word handles up to
64 operands, with a separate array for wider lists. No state may alias
the outer consumed array. A negative comparison includes uncertainty.
It permanently disables a strict loss in that frame. An exact match for
every occurrence still proves a tie. Stop on a missing match and never
prune a top-level tie. Do not compare in source order or reuse a local
key computed before inner reordering.

## Static coupling review before the SlotBindingBlocksTest patch

The existing bounded CI and ablation test scripts invoke this standalone
test. Its inert wrapper prevents entry to PrefixBound without altering the
underlying traversal or orientation. Reuse that oracle in both modes.
Exercise a swapped equality that must tie before a decisive ordered
sibling, reversed and repeated occurrences, mixed domains, unbound names,
nested local-key ties, multiple commutative heads, arities either side of
64 and multiple levels of ordered and unordered children. Use only
AlloyTerm builders. No reflection, production switch or solver changes.

## Static coupling review before generating the diagnostic classes

The existing [bounded census](mixed-prefix/natural/NaturalAudit.java)
calls the normal typed Slotted entry points. It accumulates per-thread
counters at canonicalizeOnce and checks the sum of two independent sides
against the real comparison (except for the initial-pass flag). Its
reader uses named columns. Append counters only. Preserve the first
sixteen fields, per-input thread isolation, caps, and module error checks.

The two versions differ only in PrefixBound. Compile a separate observing
copy in a temporary directory, pinned to both source digests. Rename the
previous class and expose only its nested checker within this package.
Also generate a counterfactual checker from the new version by returning
unknown at the recursive commutative call. This isolates gains requiring
recursion from gains possible using just headers and ordered bodies.
Neither helper is used to select the winner. Compare all three decisions
on the same visit before the mutable map changes. Populate incumbents
only from the real winner. Score every visit, including every rejection,
by the unmodified rename, sort and full comparison. Require each skip to
be strictly worse and require object identity with an independent
first-minimum accumulator after each visit. This checks provenance even
where structural equality would hide a changed tie. Run performance
comparisons on unmodified jars, with no diagnostic classes loaded.

The synthetic control reuses SlotAudit unchanged. Its reflective access
to prepare, record, loses, domains and the incumbent is unaffected. It
replays the same complete visit stream and reconstructs mixed skips
separately. Keep the expensive uniform synthetic traversal separate from
the exhaustive natural strict-loss audit.

## Static coupling review before the generated-workload timing driver

The existing CompareOnly driver checks original pairs with a public
comparison API. The seven generated additions are a predicate workload
without the matching pair labels. For an isolated timing control use
the two smallest of those modules by declaration count (IDs 527 and
532), fixed from the prior inventory. Parse as in NaturalAudit, adapt
each local predicate once via fromPredicate with types enabled, and time
only public SlottedEGraph.normalForm. ThreadMXBean measures the calling
thread, excluding parsing, adaptation, hashing and GC worker threads.
Use the same class file in separate JVMs with one production JAR at a
time. Check the ordered sequence of complete structural outputs including
slot type via a length-delimited digest. Never use AlloyTerm.toString as
a structural encoding. The driver belongs only to this study. It neither
imports package-private code nor changes either binary, CI or defaults.

## Reproduction

Use JDK 17 and the repository Lean toolchain. Run
`lean docs/performance/PrefixOrder.lean`,
`bash scripts/run_slot_typing_ablation_tests.sh` and
`bash scripts/run_slot_typing_synthetic_tests.sh`. The baseline and
current production JARs come from the two commits in
[regression.json](nested-prefix/regression.json). Build each as in
[the mixed study](MixedPrefix.md) using the frozen dependency order,
sorted sources and the same fixed JAR timestamp. Keep the baseline
Git object `8fd5391c7` for the lockstep comparator. The census checks
the digests of both Java sources and the observer.

Use a fresh directory for `WORK`. Set `JAR` and `OLD_JAR` to those
binaries. Set `ADDITIONAL`, `PLAN`, `PRIOR` and `ORIGINAL` as in
[the prior census](mixed-prefix/natural/README.md), using the current
typed pairs file. The task roster and isolated controls here were
prepared from the prior pairs and rechecked against the fresh pairs.
The timings use independent, uninstrumented classpaths.

```bash
study=docs/experimental-results/v3.8.3
results=docs/performance/nested-prefix
export REGRESSION="$results/regression.json"
bash "$results/census.sh"
bash "$results/timings.sh"
# If the raw previous census is present
python3 -B "$results/history.py" "$PREVIOUS_WORK" "$WORK"
# Supply the two completed experiment artifact directories
python3 -B "$study/compare_runs.py" "$OLD_ARTIFACTS" "$NEW_ARTIFACTS" "$WORK/regression.json"
python3 -B "$study/replay_controls.py" --headline "$NEW_COMPACT" --jar "$JAR" --workers 6 --output "$WORK/controls"
```

For the synthetic observer use the existing mixed study patch in both
directories. The only new substitution is the current JAR digest. Supply
the verified compact exports in `OLD_COMPACT` and `NEW_COMPACT`.

```bash
mixed=docs/performance/mixed-prefix
for side in previous current; do
    dest="$WORK/$side"
    mkdir "$dest"
    cp "$study"/slot-analysis/probe/{SlotAudit.java,run.py,summarize.py} \
       "$study"/slot-analysis/repeat_natural.py "$dest/"
    patch --batch --fuzz=0 -p1 -d "$dest" < "$mixed/observer.patch"
done
sed -i "s/$(sha256sum "$OLD_JAR" | cut -d' ' -f1)/$(sha256sum "$JAR" | cut -d' ' -f1)/" "$WORK/current/run.py"
python3 -B "$WORK/current/run.py" . "$JAR" "$WORK/grid" trace --workers 6
python3 -B "$results/checks.py" "$OLD_COMPACT" "$NEW_COMPACT" \
    "$mixed/trace.csv.gz" "$WORK/grid/trace.csv" "$WORK/checks.json"
mkdir "$WORK/warm"
for i in {0..11}; do
    order='previous current'
    if (( i%4==1 || i%4==2 )); then order='current previous'; fi
    for side in $order; do
        binary=$JAR
        if [[ $side == previous ]]; then binary=$OLD_JAR; fi
        python3 -B "$WORK/$side/run.py" . "$binary" "$WORK/warm/$side$i" warm --workers 5 --replicate "$i"
    done
done
python3 -B "$results/grid.py" "$WORK/warm"
```
