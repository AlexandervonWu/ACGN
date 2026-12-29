# Where slot typing saves time

Type information restricts the possible renamings. Its benefit depends on the number of interchangeable variables, how those variables split across types, and how cheaply untyped search can reject an assignment. This investigation compares the two Slotted arms in v3.8.3. The Fast and Certified pipelines serve a different comparison.

## Why fewer permutations can still take longer

The [search](source.md) visits every admissible mapping. Visiting one can be cheap. Building the renamed expression, sorting the declarations and comparing the body costs more. The current early rejection test requires the same slot type across an exchange block. The untyped arm erases these tags while keeping the declaration domains. It can still recognize a losing domain sequence. When the domains tie, it can sometimes reject the projected operands as well. In mixed-type blocks the typed arm takes the full construction path for each admissible mapping.

| Bindings and types | Untyped visits | Typed visits | Untyped trees built | Typed trees built | Original engine ratio | Warm CPU ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 7 and 2 | 272,160 | 7,776 | 515 | 7,776 | 0.67 | 0.51 |
| 8 and 1 | 2,177,280 | 2,177,280 | 580 | 580 | 0.90 | 0.97 |
| 8 and 2 | 2,177,280 | 31,104 | 1,028 | 31,104 | 0.69 | 0.81 |
| 8 and 3 | 2,177,280 | 3,888 | 824 | 3,888 | 2.67 | 5.70 |
| 8 and 8 | 2,177,280 | 54 | 685 | 54 | 4.89 | 54.41 |
| 9 and 2 | 19,595,520 | 155,520 | 1,096 | 155,520 | 0.90 | — |
| 10 and 2 | 195,955,200 | 777,600 | 4,487 | 777,600 | 2.29 | — |

Each row sums 54 canonicalization passes over ten predicates. Ratios are geometric means of untyped time divided by typed time across those predicates. Ratios above one favor typing. The [counts](probe/counts.csv) come from an independent traversal of the measured search. The [original times](synthetic/groups.csv) include adaptation and representation in fresh JVMs. The warm column uses per-predicate medians of main-thread CPU time in a separate, order-balanced test with the same parsed input. The two clocks answer different questions.

With eight bindings and two types, the typed search reduces 8! assignments to 4! × 4! per pass. Across the cell, untyped search rejected 2,139,818 candidates by domain order and 36,434 by operand order. Typed search visited 70 times fewer candidates but fully built about 30 times as many trees. Its representation phase allocated a median 194.7 MB per predicate versus 94.2 MB in the warm control. These are bytes allocated on the calling thread, including memory later reclaimed. The four warm CPU ratios ranged from 0.80 to 0.86. With three types the number of typed assignments falls to 3! × 3! × 2! per pass. At that point, the cost of visiting every untyped assignment dominates. At ten bindings even two balanced types suffice.

## Why the headline ratio is smaller

* **Fixed costs.** The [grid](synthetic/README.md) has 540 matched predicates. Computing exact types in the adapter took longer on all 540. For two to five bindings the paired median adapter cost rose by 2.88 ms, while the median representation saving was 0.40 ms. Of 195 engine losses, 65 come from adaptation absorbing a representation win. In 130 the representation itself also took longer. Type checks and graph bookkeeping remain even when there is only one type.
* **Clock boundaries.** The ratio of the two median engine times is 3.40. End-to-end it is 1.24. Fresh JVM launch, parsing, output and the supervisor's polling intervals affect the second number. Small wall-time differences deserve caution. For 657 of 1,080 observations, elapsed time rounds to 164 or 200 ms. For eight to ten bindings with at least three types, typed wins all 210 pairs on both clocks.
* **Change since v3.8.2.** Restricting to the 442 predicates that finished in both arms of both releases, untyped engine time improved by a geometric mean factor of 10.30 versus 1.34 for typed. The previous deadline excluded most ten-binding cases from this comparison. On all 1,080 current trials the observer reproduced each measured frontier digest and rewrite counts. The smaller relative advantage reflects a substantially faster untyped baseline on the shared cohort.
* **Natural corpus.** In the [natural ablation](natural/README.md) 45,882 of 61,598 pairs have at most two source binders on each side. Exact typing costs 0.818 extra worker CPU seconds in adaptation and saves 3.176 in comparison. Two cases account for 86.8% of the net engine saving. Measured worker parser elapsed time increased by 10.75 s in total while engine elapsed fell by 2.53 s. The resulting process difference was 0.55 s across 16 workers. The parser runs before type selection. That observation cannot establish that typing caused the parser delay.

Both natural arms agree on the 2,228 zero pairs. They assign different positive distances to 7,969 pairs, consistently in v3.8.2 and v3.8.3. Switching to the faster arm on a per-input basis would therefore change the metric.

## Repeating the natural comparison

We repeated the entire natural slot experiment in eight fresh JVMs, first U–T–T–U and then T–U–U–T, where U is untyped and T is typed. Each used 16 workers, a 6 GiB heap and the same 66,080 files. Every non-timing value matched the corresponding arm of the original study on all 61,598 measured pairs per run.

| Mean over four executions | Untyped | Typed |
| --- | ---: | ---: |
| Process elapsed, seconds | 19.409 | 19.347 |
| Engine CPU, worker seconds | 13.183 | 10.774 |
| Adapter CPU, worker seconds | 0.495 | 1.145 |
| Comparison CPU, worker seconds | 12.652 | 9.592 |
| Parse CPU, worker seconds | 148.863 | 148.674 |
| Engine CPU in the two largest original savings, seconds | 2.006 | 0.006 |

The [repeats](repeats.json) reproduce the engine saving (18.3%) but the direction of the small elapsed-time difference reverses. Untyped process times ranged from 19.10 to 19.84 seconds and typed from 19.15 to 19.50. The two inputs identified in the original run account for 83.0% of the net saving in repeated engine CPU. Process time includes the whole command, while the CPU measures sum worker-thread counters. Process and host accounting use different sampling clocks. The signed residual in `otherCPUs` can be slightly negative and is too small here to measure background load reliably.

## How the checks work

The [independent counter](probe/SlotAudit.java) walks the original permutation iterator, prefix tests, rename, sorting and rewrite functions. It checks construction plus rejection counts, equality of final representation digests and the number of rewrites and rounds. It uses private methods only in the counting mode. See the [dependency review](probe/coupling.md). The synthetic generator builds one independent exchange block. The script verifies the number of visits across all passes against the expected balanced block sizes. The graph statistic named `slotMappings` counts stored graph entries and does not count search visits.

The warm experiment uses the measured JAR directly. It calls the adapter and representation builder in both orders on the same parsed predicate. Each block discards two paired iterations per input and measures 12 for sizes 2–6, six for size 7 and four for size 8. Four JVM batches with different input orders each covered all 140 predicates at sizes 2–5 and the one-, two-, three- and all-distinct-type cells for sizes 6–8. All 20,480 measured calls matched their expected digests. Timing excludes parsing, hashing and process launch. Thread CPU excludes other JVM threads such as GC workers. The warm protocol reduces launch effects and still includes JIT variability. Repeated calls on the same predicate are dependent observations.

For a future optimization, the most promising search change is to compare the ordered domains of a mixed block under a proven fixed correspondence between each target label and its type. The current single-type proof does not justify dropping the guard. A separate candidate is to reuse type descriptors within one adaptation. Any change needs a proof of the required invariant, a dependency review and a differential check on forms and distances. This investigation leaves the engine unchanged.

## Reproduction

Use a full v3.8.3 checkout, Python 3.12 and JDK 17. Set `JAR` to the measured JAR. The reader validates the JAR, library and source digests. Each worker process has a 300-second external deadline. Use fresh output directories.

```bash
set -eu
study=docs/experimental-results/v3.8.3
probe=$study/slot-analysis/probe
work=$(mktemp -d)
python3 -B "$probe/summarize.py" --check "$study/headline"
python3 -B "$probe/run.py" . "$JAR" "$work/counts" trace --workers 6
cmp "$probe/trace.csv" "$work/counts/trace.csv"
for index in 0 1 2 3; do
  python3 -B "$probe/run.py" . "$JAR" "$work/warm-$index" warm --workers 5 --replicate "$index"
done
```

To repeat the natural check, set `ORIGINAL` to the original full `slot-typing-natural` output directory. The [driver](repeat_natural.py) runs on Linux with cgroup v2 and checks each arm against its original CSV.

```bash
python3 -B "$study/slot-analysis/repeat_natural.py" . "$JAR" "$ORIGINAL" "$work/natural"
```

Timing observations vary between runs. The [natural](natural/README.md) and [synthetic](synthetic/README.md) reports give commands for separate recounts from the published compact. The prior-release comparison additionally requires the original idle v3.8.2 compact.
