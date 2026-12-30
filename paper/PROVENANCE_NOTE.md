# CanDis v3.8.5 paper provenance

The [runtime manifest](../scripts/pipelines/v3.8.5.env) pins the measured Java producer at `0b6e624f`. The [run receipt](../docs/experimental-results/v3.8.5/headline/run-receipt.json) records the full commit, JAR and corpus digests for run `39442537-ba6a-4d8b-b959-59d38dee3c42`. The measured edition is `graph-build`. The paper uses its release label v3.8.5. All five stages ran afresh on the 66,080 files from the [classification review](../docs/predicate-rules/residual-review.md). Excluding 4,482 identical AST pairs left 18,778 correct and 42,820 incorrect submissions.

The [published checksums](../docs/experimental-results/v3.8.5/headline/HEADLINE-SHA256SUMS) cover the portable files. The [export record](../docs/experimental-results/v3.8.5/headline/reproduction/portable-lineage.json) maps measured hashes to published hashes where workstation paths became relative or dependent hashes changed.

## Measurements from v3.8.5

| Paper result | Evidence |
| --- | --- |
| Headline quantities | [Five-stage totals](../docs/experimental-results/v3.8.5/headline/five-stage-headlines.json) and [generated TeX values](tables/study_values.tex) |
| Structural and fixed-command distances | [Paired scores, keys and root rules](../docs/experimental-results/v3.8.5/headline/paired-comparisons.jsonl.gz) and [61,598 matched ordered witnesses](../docs/experimental-results/v3.8.5/headline/paired-native-replays.csv.gz) |
| Fast and Certified ranking scores | [1,849,678 comparisons](../docs/experimental-results/v3.8.5/headline/ranking-scores.jsonl.gz) after [21 cross-file exclusions](../docs/experimental-results/v3.8.5/headline/ast-identical-cross-file.csv) and [score agreement](../docs/experimental-results/v3.8.5/headline/ranking-score-parity.json) |
| Reference forms and invariant panels | [4,323 reference ASTs in 181 pools](../docs/experimental-results/v3.8.5/headline/correct-pools.csv), [forms and members](../docs/experimental-results/v3.8.5/headline/correct-pool-forms.jsonl.gz) and [independent recount](../docs/experimental-results/v3.8.5/headline/independent/ranking.json) |
| Nearest-reference coverage | [Nearest distances](../docs/experimental-results/v3.8.5/headline/nearest-distances.csv.gz) and [coverage by radius](../docs/experimental-results/v3.8.5/headline/repair-coverage.csv) |
| Natural ablation, sizes and timing | [Seven arms](../docs/experimental-results/v3.8.5/headline/natural-seven-arm.json), [bounded checks](../docs/experimental-results/v3.8.5/headline/bounded-natural-checks.json.gz) and [host load](../docs/experimental-results/v3.8.5/load.json) |
| Controlled transformations | [5,500 pairs by family](../docs/experimental-results/v3.8.5/headline/capability.json) and [bounded checks](../docs/experimental-results/v3.8.5/headline/bounded-capability-checks.json) |
| Slot typing | [Natural comparison](../docs/experimental-results/v3.8.5/headline/natural-slot-typing.json) and [synthetic grid](../docs/experimental-results/v3.8.5/headline/synthetic/summary.json). Both arms finished all 540 predicates across 54 cells. |

The [comparison with v3.8.4](../docs/experimental-results/v3.8.5/regression.json) found unchanged paired scores and ordered witnesses, reference forms, rankings and ties. Timings describe the measured runs. The supplementary checks below ran separately from the timed ablations.

The [stage timings](../docs/experimental-results/v3.8.5/load.json) come from [supervisor timestamps](../docs/experimental-results/v3.8.5/load-samples.json.gz). The interval from manifest creation to the start of finalization fell from 2,261.177 to 2,000.248 seconds (11.54%). The synthetic stage took 86.184 and 86.180 seconds, respectively. The [v3.8.4](../docs/experimental-results/v3.8.4/headline/ranking-schedule.json) and [v3.8.5](../docs/experimental-results/v3.8.5/headline/ranking-schedule.json) schedules each record one JVM. We used its start and end times in `stages[0]` to measure execution. Both runs required [15 GiB of available memory for 90 seconds](../docs/experimental-results/v3.8.5/headline/reproduction/plan.json) before launch. Each interval is rounded independently.

| Ranking interval in seconds | v3.8.4 | v3.8.5 |
| --- | ---: | ---: |
| Stage start to JVM launch | 92.091 | 92.103 |
| JVM execution | 526.646 | 472.931 |
| JVM exit to next stage | 2.559 | 2.118 |
| Entire ranking stage | 621.297 | 567.152 |

The [matched comparisons](../docs/performance/GraphConstruction.md) used four pairs of fresh JVMs per task, with each version first twice. They compared v3.8.4 (B) and v3.8.5 (C) on the same inputs. The timer excluded admission waits and output verification. The geometric means of the paired ratios C/B show reductions of [12.01% for Fast and 28.55% for Certified](../docs/performance/matched-releases/graphs-results.json) and [8.91% for ranking](../docs/performance/matched-releases/ranking-results.json). These trials ran separately from the five stages.

The [engine](figures/engine-time-grid.pdf) and [wall](figures/wall-time-grid.pdf) grids exponentiate the measured [mean log ratios](../docs/experimental-results/v3.8.5/headline/synthetic/plots/surface-data.json) in base ten. Each value is the geometric mean of ten paired timing ratios. The original surface plots remain in the study archive.

## Earlier slot controls from v3.8.4

The [independent traversal](../docs/performance/SlotReuse.md#full-experiment-and-regression-results) reproduced the [trace](../docs/performance/nested-prefix/trace.csv.gz) of the nested comparison byte for byte. Its 1,080 representation digests agree with the [v3.8.5 timed trials](../docs/experimental-results/v3.8.5/headline/synthetic/trials.jsonl.gz) by source path, predicate and arm. The appendix sums passes, visits, rejections and constructions by arm for rows with eight bindings and one or two types.

The [warm controls](../docs/performance/SlotReuse.md#measured-effect) compare [three binaries](../docs/performance/slot-reuse/binaries.json) on the same inputs. In this earlier study C denotes v3.8.4 and B denotes the nested comparison before assignment reuse and domain caching. The [twelve synthetic blocks](../docs/performance/slot-reuse/warm.json) time representation construction and the [six natural blocks](../docs/performance/slot-reuse/natural.json) time pair comparison after parsing and adaptation. The percentages use the [means across blocks](../docs/performance/slot-reuse/summary.json) for the typed grid subset and all original pairs respectively.

## Supplementary checks with the v3.8.5 JAR

The [control driver](../docs/experimental-results/v3.8.5/replay_controls.py) uses the original Java readers to check [124,207 unordered reference pairs](../docs/experimental-results/v3.8.5/reference-scalars/summary.json), [4,142 oracle links](../docs/experimental-results/v3.8.5/comparison-reduction/oracle.tsv) and [17 temporal controls](../docs/experimental-results/v3.8.5/temporal-controls/outcomes.tsv). All scalar scores agreed, and the [paper analysis](tables/study_reuse.py) confirmed all 507 additional oracle proofs against the full reference ledger. It recounts [grouping, score reuse and cross-exercise rule use](../docs/experimental-results/v3.8.5/comparison-reduction/summary.json) from the current ranking and paired records.

## Evidence retained from v3.8

Producer `fa0511cb` supplied the [four rule tiers](../docs/experimental-results/v3.8-discovery/tiers.json), [exercise and model exclusions](../docs/experimental-results/v3.8-discovery/transfer.json), [lost-match controls](../docs/experimental-results/v3.8-discovery/losses.json) and [premise inventory](../docs/experimental-results/v3.8-discovery/premises.csv). The [exhaustive ordered ranking replay](../docs/experimental-results/v3.8/native/final-results.json) checked 1,824,409 flat action sequences and 25,269 temporal block comparisons on that producer. The v3.8.5 ranking check establishes agreement of scalar scores. Ordered witness replay in v3.8.5 covers the student–oracle pairs.

## Examples and proof scope

The [station classifier](../classified-data/trainStationNew/correct/6P88zEvRaQqqYv2nB_inv5.als) and [later-state counterexample](../classified-data/trash_ltl/over/hfuDQA43JzDXHLmBe_inv1.als) supply the worked examples. The [Lean refutation](../docs/predicate-rules/proofs/LaterTimeCounterexamples.lean) formalizes the temporal example.

The [residual review](../docs/predicate-rules/residual-review.csv), [directional countermodels](../docs/predicate-rules/reclassification.md), [guarded laws](appendixC_vmcai_stage1.tex), [theorem inventory](../docs/predicate-rules/generated/README.md) and [Lean correspondence](appendix_formal.tex) document how the library was developed. The corpus includes examples used to derive rules, so these results measure coverage on the development corpus. Replay checks execution agreement and leaves verification of the Java frontend and end-to-end repairs open.

See the [build and verification commands](README.md).
