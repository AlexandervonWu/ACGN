# Matched release comparisons

## Invariants and their meaning

The starting point is the two published binaries and the corrected corpus, with no producer edits. [ReferenceSelection.first_source](ReferenceSelection.lean) says that changing worker completion order preserves the earliest successful eligible input in each bucket. [StableReads.resolveOnce](StableReads.lean) preserves the ordered evaluation of solutions, including the first error, when the parsed expression is fixed. [PrefixOrder](PrefixOrder.lean) and [SlotReuse](SlotReuse.lean) preserve the first minimum and the capped traversal under the stated hypotheses. These results justify comparing results in source order and checking the entire score and reward arrays. They imply no equality of execution times.

## Which paths changed

Comparing the contents of the JARs at v3.8.3 and v3.8.4 gives six changed class files and one additional class. Two changes are tests. All changed production classes belong to SlotCanonicalizer or SlotPermutationSearch in core/egraph. SlottedEGraph uses them. The canonical arm of EGraphAblationStudy goes through Canonical.prepareTogether and Canonical.distance. The ranker prepares independent terms and also uses CanonicalAlloyPipeline, which builds a separate certified graph. Neither arm has a direct call to the modified search. The natural Slotted arms exercise that search.

## Measurement plan

A is the v3.8.3 release JAR. B is the v3.8.4 release JAR. [The original receipts](../experimental-results/v3.8.4/regression.json) fix the binary and corpus hashes. The original ranking stage includes a 90 s memory admission interval in B. Only the child JVM interval counts here. Worker counts, heap sizes, physical corpus, ordered dependencies, Java installation, temporary directory, output volume and monitoring are shared. Input hashing and output validation take place outside the timer. The measured command uses a fresh JVM each time, with 16 available processors, 16 workers, 6 GiB for Fast and Slotted, and a single 12 GiB JVM with 100 reward instances for ranking. Each ranking JVM follows a fresh memory check. The other CPU estimate subtracts process CPU from host busy ticks and can be slightly negative due to accounting differences.

The [first](matched-releases/fast.json) and [second](matched-releases/fast2.json) Fast series have twelve adjacent pairs in total. The separate [profiling runs](matched-releases/profile.json) have no role in the timings. There are [eight ranking pairs](matched-releases/rank.json) and [eight pairs per natural Slotted arm](matched-releases/slots.json). Each arm has as many AB as BA blocks. No outcome-based exclusions. Compare paired log ratios B/A in each block, with a two-sided 95% Student interval across blocks and both orders shown separately. A confidence interval spanning zero change leaves the sign unresolved. Use elapsed process time as the primary measurement and report CPU, subphases and load as diagnostics. An isolated slow cell or phase warrants an independent check before attributing a regression to code.

The [driver](matched-releases/bench.py) takes a plan and a fresh output name. Its directory holds bin/A.jar and bin/B.jar plus an empty tmp directory. Set BENCH_REPO to the clean v3.8.4 checkout, BENCH_REFERENCE to the full released run's artifacts directory and BENCH_VOLUME to the expected volume UUID and filesystem type separated by a space. Use a dedicated service with the same 15 GiB memory high watermark, 16 GiB maximum and no service swap. Reserve 32 GiB on the output volume. The lightweight trial driver writes to that volume only and checks 4 GiB free on the source device. Run one plan at a time. The raw driver converts the Java metrics ending in Nanos to seconds when copying them into verified.json.

## Secondary checks

The changed production classes are reachable in both Slotted variants. SlotReuse's borrowed assignments are consumed synchronously by SlotCanonicalizer. PrefixOrder allows skipping a strictly worse prefix. Their observable outputs include the sequence of decisions as well as the score. Use two separate screens.

* Split the already verified natural Slotted rows by the previous [nested search census](nested-prefix/groups.csv.gz), joined on the original pair order. Accumulate CPU times within each JVM before computing paired intervals. Only the typed execution was used to define those populations.
* Reuse the released v3.8.3 SlotAudit warm path with exactly the same Java observer on both binaries. Only its Python launcher checks a different JAR digest. The observer measures the actual representation code, checks the source and expected representation digests, and alternates typed and untyped order. It does not enter the separate reflective trace path. Repeat the existing five-shard, 260-predicate design twelve times in balanced orders. Check identical input schedules. Within each block sum the per-predicate medians. Inspect uniform and mixed choices, and small versus expensive cases, separately. Also repeat the constructed Slotted arm on the same 5,500 generated pairs for eight blocks, checking against the released per-row ledger. The release's Java process spent only a few seconds here.

These secondary views reuse data, so intervals are descriptive. Check any candidate slowdown on an independent schedule before drawing a conclusion. Scripts read finished outputs after the measurements. The completion digest, row identity, full ordered reference memberships and parse retry counts are checked separately from elapsed times.

## Candidate schedule

C is the v3.8.5 binary. It uses the Java source from `0b6e624fe`. The [construction review](GraphConstruction.md) documents the invariants, their ordinary meanings and the coupling of each change. The only new state is local to the graph or an immutable factory. No new CLI options, no operator selection changes and no different validation limits are needed. Use four BC/CB blocks per arm for Fast, Certified and ranking, in addition to a separate full five-stage study. Match the release comparison protocol and compare every row with the same v3.8.4 reference. Use one separate profiling run per construction arm to check the mechanism. Keep profiling outside all timing estimates.

## Released Fast and ranking results

The [published studies](../experimental-results/v3.8.4/README.md) had Fast at 44.11 and 44.25 s, and the ranking JVM at 522.31 and 526.65 s. In the old ranking logs, rewards alone moved from 272.774 to 276.478 s. That is 3.704 s of the 4.334 s increase. Ranking the incorrect predicates took 117.195 and 117.814 s. The published [host samples](../experimental-results/v3.8.4/load.json) also show more CPU use by other processes, and the two studies used different storage locations. No single counter separates those effects.

The matched runs used OpenJDK 17.0.21.1 on an AMD Ryzen 9 9950X3D and the physical input tree with SHA-256 `12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3`. Each row below gives arithmetic means in seconds and the paired geometric percentage change. Negative numbers indicate that v3.8.4 was faster. Intervals are approximate, conditional on this host and workload. They treat neighboring block differences as independent.

| Observation | Pairs | v3.8.3 | v3.8.4 | Change | 95% interval |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Fast JVM](matched-releases/fast-results.json) | 12 | 43.789 | 43.999 | +0.48% | −0.21% to +1.17% |
| Fast process CPU | 12 | 660.145 | 664.542 | +0.66% | −0.80% to +2.14% |
| [Ranking JVM](matched-releases/rank-results.json) | 8 | 519.970 | 519.214 | −0.15% | −0.45% to +0.16% |
| Ranking process CPU | 8 | 5,370.299 | 5,359.764 | −0.20% | −0.69% to +0.30% |
| Comparing correct pairs | 8 | 54.693 | 54.830 | +0.26% | −0.88% to +1.41% |
| Ranking incorrect predicates | 8 | 116.078 | 115.519 | −0.48% | −1.09% to +0.13% |
| Computing rewards | 8 | 272.658 | 272.457 | −0.07% | −0.53% to +0.38% |

The ranking regression did not reproduce. The earlier 0.83% increase is outside this paired interval. The 90.01 to 180.02 seconds of idle and memory admission per JVM, corpus hashing and all output checks were outside the timer. Every JVM retained the same 1,849,678 ordered scores, 42,820 reward rows and 607,091 nearest-distance sum. The mean background estimate was 0.043 and 0.019 CPUs during ranking, and 0.128 and 0.140 CPUs during Fast. This supports run-to-run variation as an explanation, without attributing the difference exclusively to CPU contention.

Fast gave the same 61,598 distances on each run, summing to 664,083. The initial estimate leaves a small slowdown possible. Nine of the twelve blocks favored A and the log change was +0.46% in AB and +0.49% in BA. To check that direction independently, schedule [another sixteen pairs](matched-releases/replicate.json) after the candidate study. Report these as a separate replication whatever the outcome. Keep the first interval and avoid selecting the best repeats.

The [independent replication](matched-releases/replicate-results.json) split evenly, eight wins per release. Mean elapsed times were 43.730 s and 43.722 s (−0.02%, interval −0.74% to +0.70%). Engine CPU changed by −0.49% (−1.50% to +0.53%). Elapsed time was +0.65% when A ran first and −0.68% when B ran first. The direction followed order this time. Across both experiments there is no repeatable Fast regression at this resolution. This does not establish an exactly zero effect.

[All sixteen membership audits](matched-releases/rank-membership.json) matched the ordered contents of the 181 questions and 4,323 reference entries. Every parse retry ledger was empty.

## Natural Slotted results

Both Slotted arms reduced engine CPU in every block. The [JVM records](matched-releases/slots-results.json) show why the benefit is hard to see in elapsed time. The parse workers alone accumulated about 149 s of CPU per run, whereas the engine used about 11 to 13 s. The untyped JVM took 19.375 and 19.395 s on average (+0.10%, interval −1.90% to +2.14%). The typed JVM took 19.259 and 19.242 s (−0.10%, interval −1.26% to +1.08%). The corresponding engine CPU changes were −4.68% (−6.75% to −2.55%) and −2.88% (−4.56% to −1.17%). All 32 runs had unchanged outputs across 61,598 pairs.

The [CPU breakdown](matched-releases/strata.json) measures comparison work alone. The labels refer to opportunities in the earlier typed census. The untyped column measures the same inputs regardless of which search decisions were made there.

| Earlier typed decision | Rows | Untyped change | Typed change |
| --- | ---: | ---: | ---: |
| Unchanged skip count | 56,302 | −3.03% | −0.82% |
| New uniform pruning | 3,594 | −17.87% | −16.84% |
| Nested mixed | 1,386 | −13.40% | −11.39% |
| Other mixed | 316 | −7.73% | −7.78% |
| All three groups with new skips | 5,296 | −15.53% | −14.34% |
| Whole population | 61,598 | −4.77% | −3.13% |

The 5,296 inputs with additional typed skips saved about 0.24 s of the 0.30 s typed comparison CPU reduction. In the remaining 56,302, the typed interval spans −2.60% to +0.99%. The measurements support concentrated gains with no clear slowdown in the unchanged group.

## Synthetic scheduling control

For the [constructed Slotted runs](matched-releases/capability-results.json) the JVM elapsed change was −0.47% (−1.67% to +0.75%). The original engine CPU difference of +6.7% became +0.73% (−3.68% to +5.34%) across eight pairs. The [warm grid](matched-releases/warm-results.json) showed lower total representation CPU in both modes. Within it the typed all-distinct population looked slower. This subgroup was identified after looking at the data. Use a separate run to test it.

The [assignment law](SlotReuse.lean) requires all first assignments to be written, and [delayed selection](PrefixOrder.lean) returns the sole candidate without needing a bound. In the released trace, each of the 70 selected typed cases with as many distinct types as bindings has exactly one visit per pass. In `SlotCanonicalizer.canonicalizeOnce`, preparation is guarded by an existing best object, so these cases never prepare or evaluate a prefix bound in v3.8.4. The old implementation prepared and declined a mixed block. Both implementations still rename, sort, add nodes and run the same rules. Untyped passes on these inputs can visit many candidates. A difference in typed times under the mixed schedule cannot by itself be attributed to pruning.

The external SlotAudit warm loop at v3.8.3 acts directly on the measured JAR. For a row with zero measured rounds, the unchanged observer still verifies both untimed rounds for both arms. Use this to prime the same JVM before measurement. The observer checks the source digest and the representation from each actual call. Its thread CPU timers separate the unchanged adapter from representation. The driver selects the two subgroups and changes input order, warmup, repetition counts and launch schedule. No changes to the observer, producer or release cohort.

Use twelve independent balanced pairs, serial fresh one-processor JVMs with the same affinity, flags, corpus, order and initial arm parity within each pair. Alternate parity independently of release order. Prime the 60 small cases (two to four bindings with at least two types) for 16 untimed passes and the 40 remaining all-distinct cases for two untimed passes. Retain the two untimed rounds of the measured visit itself. Check the original 70 typed all-distinct and 60 small untyped populations separately. Measure the adapter alongside them to diagnose timing shifts outside search. Use medians within each predicate followed by sums across the specified population. Compare log ratios across JVM pairs. This is a check of the workload sensitivity of those two subgroups. The original mixed workload remains a valid observation in its own right.

### Mixed and isolated measurements

Across the 260 selected predicates the [five-shard comparison](matched-releases/warm-results.json) reduced total representation CPU by 58.60% typed (interval −59.15% to −58.06%) and 33.11% untyped (−34.16% to −32.05%). Summed median allocated bytes fell by 89.09% and 87.54% respectively. These are observer measurements per representation on a subset. The published grid covers all 540 predicates per arm and includes more work.

The following entries give means across blocks of summed medians in **milliseconds of CPU**. The [serial control](matched-releases/primed-results.json) measured exactly the two subgroups selected from the initial screen.

| Cases and schedule | v3.8.3 | v3.8.4 | Change | 95% interval |
| --- | ---: | ---: | ---: | ---: |
| 70 typed, all distinct, mixed schedule | 17.373 | 18.580 | +6.79% | +2.99% to +10.74% |
| Same typed inputs, primed serial | 9.432 | 9.244 | −1.99% | −3.39% to −0.57% |
| 60 small untyped, mixed schedule | 11.579 | 12.419 | +7.36% | +2.93% to +11.99% |
| Same untyped inputs, primed serial | 6.606 | 6.561 | −0.67% | −2.13% to +0.81% |

The slowdowns in the mixed schedule matter for that schedule. The unchanged adapter also slowed there, by 19.08% and 7.47%. In the serial control its intervals both included zero. Each of the 24 serial processes validated all 2,040 measured representations as well as the warmups. The typed comparison used 0.64% fewer allocated bytes and the untyped one 2.63% fewer. A persistent per-representation penalty did not reproduce. Different compilation histories and scheduling are plausible, but the control changed warmup, concurrency, affinity and workload mix together. It cannot single out a cause. There is no new special case for singleton permutations in the graph candidate.

## Reproduction

From a full checkout, `python3 -B docs/performance/matched-releases/verify.py` verifies the retained summaries without launching any JVM. Raw reruns use the two [released](../experimental-results/v3.8.4/regression.json) experiment JARs and the candidate in [GraphConstruction.md](GraphConstruction.md). Build the candidate from its clean checkout, with Java 17.0.21.1, in the order below. Set `OUT` to a new external work area and copy the A and B JARs to `bin` there. The dated archive makes the build deterministic on this JDK.

```bash
mkdir -p "$OUT"/{bin,classes,tmp}
cp=$(python3 -c 'import json,os; print(os.pathsep.join(d["path"] for d in json.load(open("docs/experimental-results/v3.8.4/headline/reproduction/dependencies.json"))))')
mapfile -t sources < <(find src -type f -name '*.java' | LC_ALL=C sort)
javac -J-XX:ActiveProcessorCount=4 --release 17 -encoding UTF-8 -cp "$cp" -d "$OUT/classes" "${sources[@]}"
jar --create --file "$OUT/bin/C.jar" --date=2026-12-29T00:00:00Z -C "$OUT/classes" .
```

Copy the plans and drivers from `docs/performance/matched-releases` beside `bin`, set the three BENCH variables described above, and use a clean JDK environment. Run the following commands serially from the work area. The measurements on this host ran inside memory-limited services. The full five-stage study ran separately after `graphs` and before the constructed controls.

```bash
for id in fast profile fast2 rank slots graphs; do python3 -B bench.py "$id.json" "$id"; done
for id in capability warm; do python3 -B screen.py "$id.json" "$id"; done
for id in ranking sampling replicate; do python3 -B bench.py "$id.json" "$id"; done
python3 -B screen.py raw.json raw
python3 -B bench.py controlslots.json controlslots
python3 -B primed.py primed "$CPU"
```

Set CPU to a single available logical processor for the primed trials (6 on the measured machine). For each series run `paired.py OUT.json A B DIRECTORY` or `paired.py OUT.json B C DIRECTORY` as appropriate. Supply both `fast fast2` after the side letters for the first Fast series. Run `questions.py REFERENCE/alloy4fun-augmented DIRECTORY` for each ranking directory and `warm.py OUT.json warm` for the mixed grid. Run `strata.py OUT.json PATH_TO_SLOTS` from its source location for access to the original census. For each profiling JVM use `profile.py RECORDING.jfr` and redirect its output to a file. The input order for `profile_summary.py OUT.json` is Fast B, Fast C, Certified B, Certified C. The early warm launcher attempted to pre-create the observer's work directory. It stopped before starting Java. The corrected driver used a fresh child directory and all planned blocks were rerun.
