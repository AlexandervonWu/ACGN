# CanDis v3.8.4 paper provenance

The [runtime manifest](../scripts/pipelines/v3.8.4.env) pins the measured Java producer at `ab4f342b`. The [run receipt](../docs/experimental-results/v3.8.4/headline/run-receipt.json) records the full commit, JAR and corpus digests for run `a6cf4981-ede2-4730-8f65-c6450ee810f3`. The measured edition is `slot-reuse`. The paper uses its release label v3.8.4. All five stages ran afresh on the 66,080 files from the [classification review](../docs/predicate-rules/residual-review.md). Excluding 4,482 identical AST pairs left 18,778 correct and 42,820 incorrect submissions.

The [published checksums](../docs/experimental-results/v3.8.4/headline/HEADLINE-SHA256SUMS) cover the portable files. The [export record](../docs/experimental-results/v3.8.4/headline/reproduction/portable-lineage.json) maps measured hashes to published hashes where workstation paths became relative or dependent hashes changed.

## Measurements from v3.8.4

| Paper result | Evidence |
| --- | --- |
| Headline quantities | [Five-stage totals](../docs/experimental-results/v3.8.4/headline/five-stage-headlines.json) and [generated TeX values](tables/study_values.tex) |
| Structural and fixed-command distances | [Paired scores, keys and root rules](../docs/experimental-results/v3.8.4/headline/paired-comparisons.jsonl.gz) and [61,598 matched ordered witnesses](../docs/experimental-results/v3.8.4/headline/paired-native-replays.csv.gz) |
| Fast and Certified ranking scores | [1,849,678 comparisons](../docs/experimental-results/v3.8.4/headline/ranking-scores.jsonl.gz) after [21 cross-file exclusions](../docs/experimental-results/v3.8.4/headline/ast-identical-cross-file.csv) and [score agreement](../docs/experimental-results/v3.8.4/headline/ranking-score-parity.json) |
| Reference forms and invariant panels | [4,323 reference ASTs in 181 pools](../docs/experimental-results/v3.8.4/headline/correct-pools.csv), [forms and members](../docs/experimental-results/v3.8.4/headline/correct-pool-forms.jsonl.gz) and [independent recount](../docs/experimental-results/v3.8.4/headline/independent/ranking.json) |
| Nearest-reference coverage | [Nearest distances](../docs/experimental-results/v3.8.4/headline/nearest-distances.csv.gz) and [coverage by radius](../docs/experimental-results/v3.8.4/headline/repair-coverage.csv) |
| Natural ablation, sizes and timing | [Seven arms](../docs/experimental-results/v3.8.4/headline/natural-seven-arm.json), [bounded checks](../docs/experimental-results/v3.8.4/headline/bounded-natural-checks.json.gz) and [host load](../docs/experimental-results/v3.8.4/load.json) |
| Controlled transformations | [5,500 pairs by family](../docs/experimental-results/v3.8.4/headline/capability.json) and [bounded checks](../docs/experimental-results/v3.8.4/headline/bounded-capability-checks.json) |
| Slot typing | [Natural comparison](../docs/experimental-results/v3.8.4/headline/natural-slot-typing.json) and [synthetic grid](../docs/experimental-results/v3.8.4/headline/synthetic/summary.json). Both arms finished all 540 predicates across 54 cells. |

The [comparison with v3.8.3](../docs/experimental-results/v3.8.4/regression.json) found unchanged paired scores and ordered witnesses, reference forms, rankings and ties. Timings describe the measured runs. The supplementary checks below ran separately from the timed ablations.

The [stage timings](../docs/experimental-results/v3.8.4/load.json) come from [supervisor timestamps](../docs/experimental-results/v3.8.4/load-samples.json.gz). The five-stage interval begins at manifest creation and ends when finalization starts. It grew from 2,179.285 to 2,261.177 seconds while the synthetic stage fell from 120.250 to 86.184 seconds. The [v3.8.3](../docs/experimental-results/v3.8.3/headline/ranking-schedule.json) and [v3.8.4](../docs/experimental-results/v3.8.4/headline/ranking-schedule.json) schedules each record one JVM. The new [scheduler](../docs/experimental-results/v3.8.4/headline/reproduction/rank-schedule.py) required 15 GiB of available memory for [90 seconds](../docs/experimental-results/v3.8.4/headline/reproduction/plan.json). Single runs do not isolate implementation effects.

| Ranking interval in seconds | v3.8.3 | v3.8.4 |
| --- | ---: | ---: |
| Stage start to JVM launch | 2.013 | 92.091 |
| JVM execution | 522.312 | 526.646 |
| JVM exit to next stage | 0.910 | 2.559 |
| Entire ranking stage | 525.235 | 621.297 |

The [engine](figures/engine-time-grid.pdf) and [wall](figures/wall-time-grid.pdf) grids exponentiate the measured [mean log ratios](../docs/experimental-results/v3.8.4/headline/synthetic/plots/surface-data.json) in base ten. Each value is the geometric mean of ten paired timing ratios. The original surface plots remain in the study archive.

The [independent traversal](../docs/performance/SlotReuse.md#full-experiment-and-regression-results) reproduced the [trace](../docs/performance/nested-prefix/trace.csv.gz) of the nested comparison byte for byte. Its 1,080 representation digests agree with the [timed trials](../docs/experimental-results/v3.8.4/headline/synthetic/trials.jsonl.gz) by source path, predicate and arm. The appendix sums passes, visits, rejections and constructions by arm for rows with eight bindings and one or two types.

The [warm controls](../docs/performance/SlotReuse.md#measured-effect) compare [three binaries](../docs/performance/slot-reuse/binaries.json) on the same inputs. The appendix compares C, the measured v3.8.4 producer, with B, the nested comparison before assignment reuse and domain caching. The [twelve synthetic blocks](../docs/performance/slot-reuse/warm.json) time representation construction and the [six natural blocks](../docs/performance/slot-reuse/natural.json) time pair comparison after parsing and adaptation. The percentages use the [means across blocks](../docs/performance/slot-reuse/summary.json) for the typed grid subset and all original pairs respectively.

## Supplementary checks with the v3.8.4 JAR

The [control driver](../docs/experimental-results/v3.8.4/replay_controls.py) uses the original Java readers to check [124,207 unordered reference pairs](../docs/experimental-results/v3.8.4/reference-scalars/summary.json), [4,142 oracle links](../docs/experimental-results/v3.8.4/comparison-reduction/oracle.tsv) and [17 temporal controls](../docs/experimental-results/v3.8.4/temporal-controls/outcomes.tsv). All scalar scores agreed, and the [paper analysis](tables/study_reuse.py) confirmed all 507 additional oracle proofs against the full reference ledger. It recounts [grouping, score reuse and cross-exercise rule use](../docs/experimental-results/v3.8.4/comparison-reduction/summary.json) from the current ranking and paired records.

## Evidence retained from v3.8

Producer `fa0511cb` supplied the [four rule tiers](../docs/experimental-results/v3.8-discovery/tiers.json), [exercise and model exclusions](../docs/experimental-results/v3.8-discovery/transfer.json), [lost-match controls](../docs/experimental-results/v3.8-discovery/losses.json) and [premise inventory](../docs/experimental-results/v3.8-discovery/premises.csv). The [exhaustive ordered ranking replay](../docs/experimental-results/v3.8/native/final-results.json) checked 1,824,409 flat action sequences and 25,269 temporal block comparisons on that producer. The v3.8.4 ranking check establishes agreement of scalar scores. Ordered witness replay in v3.8.4 covers the student–oracle pairs.

## Examples and proof scope

The [station classifier](../classified-data/trainStationNew/correct/6P88zEvRaQqqYv2nB_inv5.als) and [later-state counterexample](../classified-data/trash_ltl/over/hfuDQA43JzDXHLmBe_inv1.als) supply the worked examples. The [Lean refutation](../docs/predicate-rules/proofs/LaterTimeCounterexamples.lean) formalizes the temporal example.

The [residual review](../docs/predicate-rules/residual-review.csv), [directional countermodels](../docs/predicate-rules/reclassification.md), [guarded laws](appendixC_vmcai_stage1.tex), [theorem inventory](../docs/predicate-rules/generated/README.md) and [Lean correspondence](appendix_formal.tex) document how the library was developed. The corpus includes examples used to derive rules, so these results measure coverage on the development corpus. Replay checks execution agreement and leaves verification of the Java frontend and end-to-end repairs open.

See the [build and verification commands](README.md).
