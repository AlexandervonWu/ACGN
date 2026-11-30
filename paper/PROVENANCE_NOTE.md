# CanDis v3.5 Paper Provenance

The empirical sections use the v3.5 five-stage measurements and exhaustive native replay.
Appendix A identifies the previously audited v3.4 Lean development and its source revision.

## Experiment identities

| Artifact | Identifier |
| --- | --- |
| Measured source | `b35202f2d84f64f12f9bc03e1992265304151d40` |
| Experiment JAR | SHA-256 `039197415999c9265a818c9311e72adf9b1bfd98881fe8f62c3588f4438341e8`, 5,193,011 bytes |
| Classified Alloy4Fun corpus | SHA-256 `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`, 66,080 files |
| Five-stage UUID | `c98d6d3d-b818-4aea-80b7-d2b2732d77ac` |
| Five-stage headline ledger | SHA-256 `1f378162fb5dcda02d0f69290e120a1274ea8cbfdf48543bd6dff6d568ec8610` |
| Natural slot-typing UUID | `5a26e971-40ad-401f-a9c0-be04f51720fb` |
| Synthetic slot-typing UUID and uncompressed trial ledger | `b8744567-6ad3-467a-866e-6272fbaf4c52`, SHA-256 `4fb9f15746eba8b3924345ee7e84052d374caec6b72d570ba6c7498cab7a1f5e` |
| Native ranking UUID and cohort manifest | `5f7c348f-ad40-4f9a-bf08-246ff798c783`, SHA-256 `768860b3e8281ecea211dd0ff0b0b80a58d4676ba307bd82d49bee71635a0c3c` |

## Tables and figures

The [five-stage files](../docs/experimental-results/v3.5/headline/) contain the natural, capability, ranking, pool and synthetic
measurements. The [native files](../docs/experimental-results/v3.5/native/) contain the two-engine replay receipts and v3.4 comparison.
The [ranking-change controls](../docs/experimental-results/v3.5/ranking-changes/README.md) identify the quantifier-normalization
change responsible for the 60 altered distances in the classroom exercise.
The [wide-binder audit](../docs/experimental-results/v3.5/binder-ranking/README.md) checks the incremental scalar effect
of widening binder alignment across all ranked pairs.
The [release index](../docs/experimental-results/v3.5/) identifies both studies.

| Paper data | Measured input |
| --- | --- |
| Main effectiveness and resource tables, appendix seven-arm ablation | Five-stage ledger `armStats`, `capability.json` |
| Reference-pool totals and all three per-invariant figure panels | `correct-pools.csv` |
| Representation sizes, distance means, radius table and coverage figure | Five-stage ledger `pairedSummary` and `nearest`, `nearest-distances.csv.gz` and `repair-coverage.csv` |
| Capability breakdown and Alloy checks | `capability.json` and `bounded-capability-checks.json` |
| Matched natural slot-typing table | `natural-slot-typing.json` |
| Synthetic slot-typing table and completion/speedup plots | Five-stage ledger `synthetic` and `synthetic/plots/` |
| Classroom fixed-command example | `classroom-example.json` |
| Native witness and hash counts | Native `summary.json`, `score-binding.json` and `compare-v34/summary.json` |

## Empirical figure checksums

- `forms-by-invariant.pdf` SHA-256 `415491e73e23152729be8e90cfcbbf6c47fb16c1f6ffdebb15ea35b31d92cc47`
- `repair-coverage.pdf` SHA-256 `df2bb3c4a5873c6503b3ac558de29447b01feec7fef3cb64e870e564a639b931`
- `completion-grid.pdf` SHA-256 `e982d81f3bb142c5eed5b77fcd79c54fc6ce202632ca354b73e182a04613f78f`
- `engine-speedup-surface.pdf` SHA-256 `9b4fa971e2e9f32b68f66d6c974e155e533452b57de9eecf46081268013ee095`
- `wall-speedup-surface.pdf` SHA-256 `378dc6c872de69d3874d4872cf86ed8305332175f42e1d66fa431cc02f464ed2`

## Historical evidence

The source-rule and witness theorem map points to the previously audited Lean 4.33.0 development
and its original v3.4 source revision. The v3.4 archive documents the stopped Pardinus attempt,
386 earlier tie repairs, and 196 independently reconstructed temporal commitment differences.
[Historical experiment and verification archive](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4)

Build the main paper, supplement and combined draft with `sh paper/build.sh`.
