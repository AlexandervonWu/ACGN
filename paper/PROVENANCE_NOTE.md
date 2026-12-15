# CanDis v3.8 paper provenance

The [runtime manifest](../scripts/pipelines/v3.8.env) identifies producer `fa0511cb`. The [paired run](../docs/experimental-results/v3.8/headline/reproduction/stage1-manifest.json) uses the corpus after the [classification review](../docs/predicate-rules/residual-review.md). The [continuation](../docs/experimental-results/v3.8/headline/run-receipt.json) preserves its outputs and restarts ranking with a 12 GiB heap and a 16 GiB service limit.

| Paper material | Evidence |
| --- | --- |
| Abstract, introduction, evaluation, and conclusion | [Study totals](../docs/experimental-results/v3.8/headline/five-stage-headlines.json) and [rendered quantities](tables/study_values.tex) |
| Structural and command-specific distances | [Paired scores, keys, and rule witnesses](../docs/experimental-results/v3.8/headline/paired-comparisons.jsonl.gz) |
| Comparisons and score reuse | [Oracle replay](../docs/experimental-results/v3.8/comparison-reduction/oracle.tsv), [analysis](../docs/experimental-results/v3.8/comparison-reduction/measure.py), and [per-invariant results](../docs/experimental-results/v3.8/comparison-reduction/summary.json) |
| Reference tables and three invariant panels | [All invariant pools](../docs/experimental-results/v3.8/headline/correct-pools.csv) and [independent recount](../docs/experimental-results/v3.8/headline/independent/ranking.json) |
| Nearest-reference coverage | [Nearest distances](../docs/experimental-results/v3.8/headline/nearest-distances.csv.gz) and [coverage by radius](../docs/experimental-results/v3.8/headline/repair-coverage.csv) |
| Natural ablation, representation sizes, and performance | [Seven arms](../docs/experimental-results/v3.8/headline/natural-seven-arm.json) and [bounded checks](../docs/experimental-results/v3.8/headline/bounded-natural-checks.json.gz) |
| Controlled transformations | [Results by family](../docs/experimental-results/v3.8/headline/capability.json) and [bounded checks](../docs/experimental-results/v3.8/headline/bounded-capability-checks.json) |
| Slot typing | [Natural comparison](../docs/experimental-results/v3.8/headline/natural-slot-typing.json) and [synthetic grid](../docs/experimental-results/v3.8/headline/synthetic/summary.json) |
| Ordered traces and within-pool scores | [Paired operations](../docs/experimental-results/v3.8/headline/paired-native-replays.csv.gz), [ranking replay](../docs/experimental-results/v3.8/native/final-results.json), and [pool replay](../docs/experimental-results/v3.8/reference-scalars/summary.json) |
| Formal model and rewrite guards | [Proof correspondence](appendix_formal.tex), [rewrite policy](appendixC_vmcai_stage1.tex), and [whole-predicate audit](../docs/predicate-rules/README.md) |

The predicates used to derive the rewrite inventory are part of the study. The natural results measure coverage on this development corpus. The regression checks compare execution results. They do not establish a proof of the Java frontend or provide independently certified end-to-end repair programs.

See the [build instructions](README.md) for the commands that verify the source data and generated material.
