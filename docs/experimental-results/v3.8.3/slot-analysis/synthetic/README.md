# Where slot typing pays off in the v3.8.3 synthetic grid

**Typing won on every one of the 210 predicates with eight to ten bindings and at least three types**, for both engine and process wall time. In the rest of the grid the typed engine lost on 195 of 330 predicates. Those losses have two distinct explanations. On 65 predicates, building the representation was faster with types but the extra adapter time consumed the entire saving. On 130 predicates, both adaptation and representation were slower.

The [analysis](analyze.py) paired all 1,080 successful trials by source and predicate. Each cell has five generated models and two predicate variants per model. Ratios here are geometric means of the ten or more paired untyped/typed times, so a ratio above one favors typing. A loss counts any strictly longer measurement. Of 195 typed engine losses, 157 exceeded 5%. Each arm ran once per predicate. These descriptive counts include timing noise, and the two variants of each model are related.

## Changes by workload

| Bindings | Predicates | Typed engine losses | Engine ratio | Process ratio | Extra adapter ms | Representation saving ms | Net engine saving ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 2–5 | 140 | 103 | 0.88 | 0.98 | 2.88 | 0.40 | −2.41 |
| 6–7 | 130 | 48 | 1.17 | 1.01 | 3.46 | 7.49 | 3.58 |
| 8–10 | 270 | 44 | 10.57 | 3.73 | 3.86 | 485.74 | 481.35 |
| 8–10 with at least 3 types | 210 | 0 | 20.55 | 5.34 | 3.86 | 602.36 | 597.44 |

The last row is a subset of the preceding row. The three time differences are separate medians of within-predicate differences and need not add. The type-aware adapter took longer on all 540 predicates. It extracts the exact type from each variable and creates a textual type key. The untyped adapter uses an empty key. These are fresh JVM costs and can include class loading and compilation.

With one type, the number of candidate renamings does not decrease. All nine one-type cells favored the untyped engine on average. With two types, 71 of 90 predicates favored the untyped engine. With three or more types, the count fell to 44 of 360. The largest difference between formula families was eight losses out of 108 predicates per family. Alpha conversion had 38 losses, Boolean ACI 43, future temporal 38, implication 35 and past temporal 41. Workload size and type mix are more informative than formula family here. The per-cell evidence is in [groups.csv](groups.csv).

## Why two types can still lose

With eight bindings and two balanced types, a single outer exchange block permits 40,320 untyped permutations and 576 typed permutations. Those numbers describe candidate mappings per pass. The time per candidate differs. The untyped search can reject many losing assignments by comparing the sequence of declaration domains before rebuilding and sorting a renamed term. The shortcut requires identical slot types across declarations. The mixed-type block fails that precondition in the typed arm. Every surviving typed mapping then requires the full construction path. This mechanism is visible in the source. The [independent traversal](../probe/counts.csv) counts cheap rejections and full constructions. Timing tests use the unmodified engines.

| Two types | Typed losses / 10 | Engine ratio | Extra adapter ms | Representation saving ms |
| --- | ---: | ---: | ---: | ---: |
| 7 bindings | 10 | 0.67 | 3.66 | −18.64 |
| 8 bindings | 10 | 0.69 | 3.36 | −82.08 |
| 9 bindings | 7 | 0.90 | 3.89 | −30.57 |
| 10 bindings | 0 | 2.29 | 4.33 | 2,044.70 |

For all 450 predicates with multiple types, the typed graph also stored more e-classes, e-nodes and slot-map entries. All three counts matched at one type. A typed variable's type contributes to its shape key, so some previously shared nodes can become distinct. Slot-map entries count stored symmetry permutations and child renamings. They are unsuitable as a proxy for the number of candidates explored. The two arms had identical numbers of rewrites, iterations and rebuilds on all 540 predicates.

## Why the wall gain is smaller

The paper reports a ratio of arm medians of 3.40 for engine time (90.83 vs 26.75 ms) and 1.24 for process time (247.62 vs 200.33 ms). The geometric means of the individual ratios are 3.27 and 1.93, respectively. These statistics answer different questions. Median parsing alone was about 82.5 ms per JVM. Median time outside the Java timer was 78.16 ms untyped and 73.88 ms typed. That residual combines process launch, work before the timer, result hashing and writing, shutdown, scheduling and parent observation. It cannot be attributed entirely to JVM startup.

The supervisor waits in windows of up to 200 ms. The POSIX CPython 3.12.3 implementation doubles each sleep from 1 ms up to 50 ms, producing a check near 163 ms and another at the end of the window. This is consistent with 657 of 1,080 wall values rounding to 164 or 200 ms. In 177 pairs the recorded wall difference was below 1 ms. In 106 pairs the engine and wall timers picked different winners. Fine wall-time differences deserve little weight here.

## Comparison with the idle v3.8.2 run

The two studies used the same input manifest, supervisor, seed, scheduling order, eight concurrent isolated JVMs, 768 MiB heap and 300-second per-trial limit. Among the 442 predicates where both arms finished in both runs, the geometric-mean engine speedup for typed over untyped dropped from 14.51 to 1.89. The untyped times improved by 10.30× versus 1.34× for typed on that same subset. In 104 predicates the winner switched from typed to untyped, and 14 switched in the opposite direction. At eight bindings and two types, untyped improved 27.15× and typed improved 1.12×. All ten switched to untyped. This is primarily a faster untyped baseline on the matched subset. The comparison cannot isolate the causal effect of any one code change.

All 108 prior timeouts occurred in representation at ten bindings. Both arms timed out on ten predicates with one type. A further 88 timed out only when untyped. Charging those 88 untyped trials exactly the 300-second limit gives a conservative ratio of 1,034× relative to their completed typed wall times. That figure describes the old deadline budget only. The same 88 now finish with a measured wall ratio of 14.63×. No engine times are imputed for timeouts. The [matched comparison](common.csv) includes only two ten-binding predicates where both arms previously finished. It cannot represent the entire ten-binding grid.

## Traceability and reproduction

The measured producer is `4806008e`. The [summary](summary.json) records the run, trial and inventory digests for both inputs. The script verifies the requested files against fixed inventory hashes, checks planned trial identities, timer identities and candidate comparability, and checks representation digests and graph counters for all 972 previously successful trials. Use Python 3.10 or later from the directory containing this report.

```sh
python3 -B analyze.py "$REPO/docs/experimental-results/v3.8.3/headline" --out current
cmp current/groups.csv groups.csv
```

Add `--baseline "$V382_IDLE_COMPACT"` to reproduce [common.csv](common.csv) and the cross-run part of [summary.json](summary.json) with the original idle v3.8.2 compact. The baseline compact is a separate local input. Columns ending in `SavingMs` use untyped minus typed. Ratios in [common.csv](common.csv) ending in `OldOverNew` plus the arm identifier compare releases within that arm.

Source pointers at the measured revision, relative to `src/is/fivefivefive/CanDis/` unless otherwise indicated:

* `SlotTypingSyntheticWorker.java`, lines 26–54. The engine timer covers adaptation and representation. The output interval includes frontier serialization and the first file write. The total timer stops before hashing and the final JSON write.
* `adapter/AlloyAstTermAdapter.java`, lines 126–135. Exact variable types and the untyped empty key.
* `core/egraph/SlotPermutationSearch.java`, lines 36–71 and 83–101. Type partitioning and permutation visitation.
* `core/egraph/SlotCanonicalizer.java`, lines 114–127, 237–252 and 271–301. Guarded rejection before materializing a renamed candidate.
* `core/egraph/SlottedEGraph.java`, lines 54–76, 152–167 and 559–597. Unbounded synthetic path, slot shapes and stored mapping statistics.
* Repository `scripts/run_slot_typing_synthetic.py`, lines 37–88 and 249–275. External wall timer, deadline polling, shuffled schedule and alternating arm order.
