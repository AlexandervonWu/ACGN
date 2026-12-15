# CanDis v3.8 study and regression results

The [measured producer](../../../scripts/pipelines/v3.8.env) uses commit `fa0511cb21a2d136e43d2ee8468a21a1fdbe0e38`. The [paper](../../../paper/README.md), [study summary](headline/five-stage-headlines.json) and [run receipt](headline/run-receipt.json) use the same corrected corpus. The [reproduction guide](reproduction.md) gives the build, study and replay commands.

## Pairwise comparison reduction

A [source replay](comparison-reduction/README.md) established the same partition as the exhaustive audit with **4,142 comparisons in place of 124,207** (96.67% fewer). Of these comparisons with the oracle, 3,635 scored zero directly and 507 required a whole-predicate proof valid in the resolved model. No command-only match was used.

The ranking ledger has **107,491** groups of identical scalar scores when grouped by query and initial reference digest. Taking one representative per shared structural component instead raises the minimum score on 12,760 queries. These counts concern grouping and retrospective score reuse. The full regressions still test every enrolled pair.

## Student and oracle pairs

The dataset contains 66,080 files. We excluded 4,482 pairs with identical ASTs before measurement. The paired check prepares both predicates in the same model. Command-specific equality also requires the registered premises and an UNSAT result from the original Alloy check.

| Label | Pairs | Structural zeros | Mean structural | Zeros under the original command | Mean under the original command |
| --- | ---: | ---: | ---: | ---: | ---: |
| Correct | 18,778 | 18,778 | 0.000000 | 18,778 | 0.000000 |
| Incorrect | 42,820 | 0 | 15.392597 | 303 | 15.300490 |
| Total | 61,598 | 18,778 | 10.700201 | 19,081 | 10.636173 |

The [correction ledger](../../predicate-rules/reclassification.md) moves 434 submissions on the strength of 576 directional countermodels. Of those submissions, 157 are underconstrained, 135 overconstrained and 142 exhibit both errors. The 303 scoped zeros among incorrect submissions have counterexamples at scope 17 (241), a different integer width (2), or a later trace state (60). All 434 have positive structural distance. The [review of 476 residuals](../../predicate-rules/residual-review.md) gives the proof or countermodel for each case. The [paired ledger](headline/paired-comparisons.jsonl.gz) records structural keys, direct proof identifiers and command decisions.

## Reference pools and ranking

[All 181 invariant pools](headline/correct-pools.csv) together contain 4,323 distinct reference ASTs. The oracle and the correct submissions contribute references. Independent preparation yields 383 distinct digests within pools and 96,273 direct zero distances among 124,207 unordered reference pairs. Closing these links yields 285 components. The direct zero relation fails transitivity in 73 pools. Adding the model-valid whole-predicate proofs yields **181 structural classes, one per invariant**. The common exercise commands add no further merges. A path through other references can join independently distinct endpoints. The [pool forms](headline/correct-pool-forms.jsonl.gz) and [pair decisions](headline/correct-pool-pairs.jsonl.gz) preserve both interpretations.

For ranking, each query and reference is prepared independently. Excluding 21 cross-file AST identities leaves 1,849,678 eligible comparisons for 42,820 incorrect submissions. The mean distance to the nearest eligible reference is 14.018122 repair units. The mean minimum using raw ASTs is 12.322396 tree edits. The metrics have different units and can select different references. See [coverage by radius](headline/repair-coverage.csv) and [nearest scores](headline/nearest-distances.csv.gz).

## Distance and replay checks

| Cohort | Comparisons | Checked | Discrepancies |
| --- | ---: | --- | ---: |
| [Student to oracle](headline/paired-native-replays.csv.gz) | 61,598 | Fast and Certified distances and native operation replay | 0 |
| [Incorrect submission to eligible reference](native/final-results.json) | 1,849,678 | Both scores and ordered native replay, including 1,824,409 flat action sequences and 25,269 temporal block comparisons | 0 |
| [Unordered reference pairs](reference-scalars/summary.json) | 124,207 | Both scalar scores and agreement with each recorded independent zero decision | 0 |

The [ranking audit](native/README.md) covers the measured student-to-reference direction. The reference-to-reference audit compares scalar distances. A repair's cost and its number of actions can differ. The [recovery record](recovery/README.md) documents the Stage 2 heap change, the original Stage 1 checkpoint and the native replay restart.

## Additional checks

* Both CanDis arms reproduced every paired distance in the [seven-arm ablation](headline/seven-arm-run.md). Alloy found no bounded counterexamples to the 18,778 claimed equalities. We [rechecked 17 warnings in temporal mode](temporal-controls/README.md).
* Both arms recognized all 5,500 controlled transformations across eleven families. The [controlled study](headline/capability-run.md) includes 29 sampled semantic checks.
* In the [synthetic grid](headline/synthetic/summary.json), typed slots completed 530 of 540 predicates within 300 seconds each. Untyped slots completed 442. All 108 remaining arm observations were timeouts. Both arms finished the same 442 predicates.

These submissions informed the [rewrite laws and matching rules](../../predicate-rules/README.md). Recognition measures coverage on this development corpus. The Lean proofs cover their stated propositions. The empirical tests share a parser and normalizer, and the public end-to-end certification gate remains blocked.

## Verification

Use Python 3.12 from the repository root. The first command verifies the repository inventory, original stage bindings, corpus moves, paired and ranking scores, and checked-in replay evidence. The second also reads the measured JAR and all temporal captures in the [release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.8).

```bash
python3 -B docs/experimental-results/v3.8/verify.py --repo .
python3 -B docs/experimental-results/v3.8/verify.py --repo . --assets "$ASSETS" --json
```
