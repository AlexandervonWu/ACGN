# Why typing often costs time on natural Alloy pairs

On the v3.8.3 natural slot ablation, typing saved **17.7% of summed engine CPU** while increasing process time from **19.04 to 19.59 seconds**. These measurements answer different questions. The adapter and comparison use a small fraction of the complete run, and most savings come from very few expensive comparisons.

This analysis compares the two Slotted baselines with the same 24 laws. Fast and Certified use different pipelines. The matched sample has 61,598 structurally distinct raw AST student–oracle pairs from 66,080 files. All 4,482 AST-identical files were parsed and then skipped. Skipped pairs contribute to process times but are absent from the successful per-pair ledger.

## Where the time went

| v3.8.3 measurement, seconds | Untyped | Typed | Typed minus untyped |
| --- | ---: | ---: | ---: |
| Parse and prepare ASTs, worker CPU | 148.387 | 149.444 | +1.058 |
| Adapt to engine terms, worker CPU | 0.485 | 1.303 | +0.818 |
| Compare terms, worker CPU | 12.798 | 9.622 | −3.176 |
| Entire engine, worker CPU | 13.320 | 10.961 | −2.359 |
| Whole successful tasks, worker CPU | 162.476 | 161.113 | −1.364 |
| Entire JVM, user plus system CPU | 206.51 | 204.82 | −1.69 |
| Parse and prepare ASTs, summed task elapsed | 266.009 | 276.760 | +10.751 |
| Entire engine, summed task elapsed | 13.870 | 11.341 | −2.529 |
| Whole successful tasks, summed task elapsed | 280.756 | 288.898 | +8.143 |
| Parallel processing loop, wall | 18.455 | 18.991 | +0.535 |
| Whole process, wall | 19.04 | 19.59 | +0.55 |

The engine includes adaptation and comparison plus their measurement overhead. The whole task additionally includes the parser, AST checks and a post-comparison slot census. The JVM also does work outside these tasks. Each of the 16 workers measures its own intervals. Their elapsed times overlap. The sum of successful task elapsed times divided by the processing loop wall time corresponds to about 15.21 concurrent tasks in each arm. This accounts for the 8.14 extra summed seconds corresponding to roughly 0.54 seconds of loop wall time.

Parsing accounted for 91.3% and 92.8% of successful task CPU respectively. Its elapsed intervals grew by 10.75 seconds, while parser CPU grew by 1.06 seconds. The remainder is elapsed time outside measured thread CPU. The logs do not distinguish waits, JVM pauses and scheduling. The parser executes before the arm-specific conversion. Both studies launched untyped first and typed second in fresh JVMs. These observations cannot establish that typing itself made the parser slower.

## How the search savings are distributed

For each pair use the larger count of source binders in either predicate. This is a coarse screen. The implementation partitions interchangeable variables locally by scope, binder and type. Some source binders cannot exchange at all. The source census includes parameters and lets. The recorded number of interface slot mappings does not count permutations.

| Max source binders | Pairs | v3.8.2 untyped CPU s | v3.8.2 typed CPU s | v3.8.3 untyped CPU s | v3.8.3 typed CPU s |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0–2 | 45,882 | 4.717 | 4.902 | 4.657 | 5.006 |
| 3–5 | 14,595 | 7.906 | 5.104 | 5.248 | 5.305 |
| 6 or more | 1,121 | 6.760 | 0.714 | 3.415 | 0.650 |
| All | 61,598 | 19.383 | 10.719 | 13.320 | 10.961 |

* **Little opportunity.** 74.5% of pairs have at most two binders on either side. On 35,537 pairs neither side has more than one source type. In these source predicates exact types cannot divide an existing binder group into smaller groups. Even the 26,061 pairs with at least one mixed-type predicate need not have a mixed exchange block.
* **A recurring cost.** The typed adapter reads and encodes the exact type of each variable. The graph stores typed slot identities and checks compatible mappings. The typed graph averaged 35.24 nodes instead of 34.31. Adapter CPU grew by 0.818 seconds across the corpus, about 13.3 microseconds per pair. Typed engine CPU exceeded untyped on 39,241 pairs (63.7%), with seven exact ties. Median paired change was +6.51 microseconds. Individual low-latency differences are noisy.
* **A concentrated benefit.** Two large student predicates in `coursesOld/both`, `qYmq7gitNeA9qJSbg_inv15.als` and `nSyGq6eeKWYxE9QzD_inv15.als`, have ten and eleven binders respectively. They saved 1.413 and 0.636 seconds, or 86.8% of the net improvement. Both contain multiple quantified blocks under conjunction. Removing the two largest observed savings as a sensitivity check leaves 11.266 versus 10.955 engine CPU seconds, a 2.76% reduction. The full result includes both cases.
* **A faster untyped baseline.** The untyped arm used 6.062 fewer CPU seconds in v3.8.3. Typed used 0.242 more. Thus the relative advantage of typing shrank from 44.7% to 17.7%. The new prefix comparison can skip constructing a losing renamed tree when an outer exchange block has uniform slot types and simple domains. Erasing types allows this shortcut on some mixed-domain inputs where typed variables have different slot types. The two inv15 cases above lack that simple outer shape initially. The counters do not measure shortcut hits. A controlled comparison is needed for causal attribution.

## Scope and reproducibility

The typed and untyped arms agreed on all 2,228 zero distances. For 6,341 pairs typing raised the positive distance and for 1,628 it lowered it. The same differences occurred in both releases. The ordered semantic row hashes for both arms together are identical across releases after parsing type-count JSON maps and excluding timing fields. The two ablations are distinct representations.

Source at producer `4806008e` under `src/is/fivefivefive/CanDis/`:

* `EGraphAblationStudy.processFile` measures worker phases, and `ablation/SlotCensus.java` counts source declarations.
* `adapter/AlloyAstTermAdapter.java` converts variables. `core/egraph/SlottedEGraph.java` carries typed slot identities, checks colors and compares roots.
* `core/egraph/SlotBindingBlocks.java`, `SlotPermutationSearch.java` and `SlotCanonicalizer.java` define exchange eligibility, type partitions and prefix rejection.

Run from this directory with Python 3.10 or newer. Supply the directory containing the release's `HEADLINE-SHA256SUMS` as `HEADLINE`. The v3.8.2 comparison uses the separate idle run `f460fada-0783-4659-8585-15bb2c545f23`. Both JSON files record the two source CSV hashes. The program verifies the input inventory entries, checks paired paths and cross-checks arm totals. It reads only the compact ledgers.

```bash
python3 -B natural.py "$HEADLINE" --output recount.json
cmp recount.json v3.8.3.json
```
