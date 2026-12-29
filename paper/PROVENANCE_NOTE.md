# CanDis v3.8.3 paper provenance

The [runtime manifest](../scripts/pipelines/v3.8.3.env) pins the measured Java producer at `4806008e`. The [run receipt](../docs/experimental-results/v3.8.3/headline/run-receipt.json) records the full commit, JAR and corpus digests for run `c418e744-d8b1-44fe-8b4f-dbfa1bc4e703`. All five stages ran afresh on the 66,080 files from the [classification review](../docs/predicate-rules/residual-review.md). Excluding 4,482 identical AST pairs left 18,778 correct and 42,820 incorrect submissions.

The [published checksums](../docs/experimental-results/v3.8.3/headline/HEADLINE-SHA256SUMS) cover the portable files. The [export record](../docs/experimental-results/v3.8.3/headline/reproduction/portable-lineage.json) maps measured hashes to published hashes where workstation paths became relative or dependent hashes changed.

## Measurements from v3.8.3

| Paper result | Evidence |
| --- | --- |
| Headline quantities | [Five-stage totals](../docs/experimental-results/v3.8.3/headline/five-stage-headlines.json) and [generated TeX values](tables/study_values.tex) |
| Structural and fixed-command distances | [Paired scores, keys and root rules](../docs/experimental-results/v3.8.3/headline/paired-comparisons.jsonl.gz) and [61,598 matched ordered witnesses](../docs/experimental-results/v3.8.3/headline/paired-native-replays.csv.gz) |
| Fast and Certified ranking scores | [1,849,678 comparisons](../docs/experimental-results/v3.8.3/headline/ranking-scores.jsonl.gz) after [21 cross-file exclusions](../docs/experimental-results/v3.8.3/headline/ast-identical-cross-file.csv) and [score agreement](../docs/experimental-results/v3.8.3/headline/ranking-score-parity.json) |
| Reference forms and invariant panels | [4,323 reference ASTs in 181 pools](../docs/experimental-results/v3.8.3/headline/correct-pools.csv), [forms and members](../docs/experimental-results/v3.8.3/headline/correct-pool-forms.jsonl.gz) and [independent recount](../docs/experimental-results/v3.8.3/headline/independent/ranking.json) |
| Nearest-reference coverage | [Nearest distances](../docs/experimental-results/v3.8.3/headline/nearest-distances.csv.gz) and [coverage by radius](../docs/experimental-results/v3.8.3/headline/repair-coverage.csv) |
| Natural ablation, sizes and timing | [Seven arms](../docs/experimental-results/v3.8.3/headline/natural-seven-arm.json), [bounded checks](../docs/experimental-results/v3.8.3/headline/bounded-natural-checks.json.gz) and [host load](../docs/experimental-results/v3.8.3/load.json) |
| Controlled transformations | [5,500 pairs by family](../docs/experimental-results/v3.8.3/headline/capability.json) and [bounded checks](../docs/experimental-results/v3.8.3/headline/bounded-capability-checks.json) |
| Slot typing | [Natural comparison](../docs/experimental-results/v3.8.3/headline/natural-slot-typing.json) and [synthetic grid](../docs/experimental-results/v3.8.3/headline/synthetic/summary.json). Both arms finished all 540 predicates across 54 cells. |

The [comparison with v3.8.2](../docs/experimental-results/v3.8.3/regression.json) found unchanged paired scores and ordered witnesses, reference forms, rankings and ties. Timings describe the measured runs. The supplementary checks below ran separately from the timed ablations.

The [engine](figures/engine-time-grid.pdf) and [wall](figures/wall-time-grid.pdf) grids exponentiate the measured [mean log ratios](../docs/experimental-results/v3.8.3/headline/synthetic/plots/surface-data.json) in base ten. Each value is the geometric mean of ten paired timing ratios. The original surface plots remain in the study archive.

The [search investigation](../docs/experimental-results/v3.8.3/slot-analysis/README.md) provides the [construction counts](../docs/experimental-results/v3.8.3/slot-analysis/probe/counts.csv) for the two-type comparison in the appendix. These observations are separate from the timed run.

## Supplementary checks with the v3.8.3 JAR

The [control driver](../docs/experimental-results/v3.8.3/replay_controls.py) uses the original Java readers to check [124,207 unordered reference pairs](../docs/experimental-results/v3.8.3/reference-scalars/summary.json), [4,142 oracle links](../docs/experimental-results/v3.8.3/comparison-reduction/oracle.tsv) and [17 temporal controls](../docs/experimental-results/v3.8.3/temporal-controls/outcomes.tsv). All scalar scores agreed, and the [paper analysis](tables/study_reuse.py) confirmed all 507 additional oracle proofs against the full reference ledger. It recounts [grouping, score reuse and cross-exercise rule use](../docs/experimental-results/v3.8.3/comparison-reduction/summary.json) from the current ranking and paired records.

## Evidence retained from v3.8

Producer `fa0511cb` supplied the [four rule tiers](../docs/experimental-results/v3.8-discovery/tiers.json), [exercise and model exclusions](../docs/experimental-results/v3.8-discovery/transfer.json), [lost-match controls](../docs/experimental-results/v3.8-discovery/losses.json) and [premise inventory](../docs/experimental-results/v3.8-discovery/premises.csv). The [exhaustive ordered ranking replay](../docs/experimental-results/v3.8/native/final-results.json) checked 1,824,409 flat action sequences and 25,269 temporal block comparisons on that producer. The v3.8.3 ranking check establishes agreement of scalar scores. Ordered witness replay in v3.8.3 covers the student–oracle pairs.

## Examples and proof scope

The [station classifier](../classified-data/trainStationNew/correct/6P88zEvRaQqqYv2nB_inv5.als) and [later-state counterexample](../classified-data/trash_ltl/over/hfuDQA43JzDXHLmBe_inv1.als) supply the worked examples. The [Lean refutation](../docs/predicate-rules/proofs/LaterTimeCounterexamples.lean) formalizes the temporal example.

The [residual review](../docs/predicate-rules/residual-review.csv), [directional countermodels](../docs/predicate-rules/reclassification.md), [guarded laws](appendixC_vmcai_stage1.tex), [theorem inventory](../docs/predicate-rules/generated/README.md) and [Lean correspondence](appendix_formal.tex) document how the library was developed. The corpus includes examples used to derive rules, so these results measure coverage on the development corpus. Replay checks execution agreement and leaves verification of the Java frontend and end-to-end repairs open.

See the [build and verification commands](README.md).
