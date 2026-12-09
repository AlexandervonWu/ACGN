# CanDis v3.7 paper provenance

The five-stage headline study, matched natural slot-typing run, synthetic slot-typing grid, and exhaustive native ranking census reported in the manuscript all used the JAR built from `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (canonical pipeline `canonical-alloy-pipeline-v45-projected-support`, Fast metric `typed-fast-distance-v53-local-target-block-order`, Certified metric `certified-fast-rewrite-repair-distance-v36-projected-support`, shared ablation rules `canonical-equivalences-v4-current-universe`). The v3.7 evidence bundle lives under [`docs/experimental-results/v3.7/`](../docs/experimental-results/v3.7/README.md), and the compiled manuscript is published as `paper-v3.7.pdf`. [Five-stage receipt](../docs/experimental-results/v3.7/headline/run-receipt.json) · [Manuscript sources](main_compressed.tex)

## Experiment identities

| Artifact | Identifier |
| --- | --- |
| Measured producer commit | `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (Java source tree SHA-256 `54c35a80a204ff4828a7e7e56cd33eeb86f612a929bc81dcb3e86c50526f412b`) |
| Measured JAR (`acgn-experiments.jar`) | SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`, 5,337,932 bytes |
| Classified Alloy4Fun corpus | SHA-256 `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`, 66,080 files (30,141,317 bytes) |
| Five-stage UUID | `924ec356-e39a-478d-8393-5ab1934518eb` (16 workers, 6 GiB JVM heap, reward pool 100, seed `55520260811`) |
| Five-stage headline ledger | SHA-256 `331bf5c347e8609457b995d078db66c82630eb607327e9222d3aec96c1a6797a` |
| Natural slot-typing UUID | `1ac89768-633f-4162-8525-b7e50d81de69` (16 workers, 6 GiB JVM heap) |
| Synthetic slot-typing UUID and uncompressed trial ledger | `759bc7e1-8127-4dd7-b628-e18824269029`, source-manifest SHA-256 `a885e298da79170aea98384cda15d85673ff760ec177c16fa52e9de2dfc3206c`, uncompressed `trials.jsonl` SHA-256 `0ab50765ef08180d5844379d8393e49243608556759e783b69e459214106c5b2` |
| Exhaustive native census UUID and cohort manifest | `02bd99f9-da49-4a68-9f2f-2f1c13bfd304`, cohort manifest SHA-256 `63edeeca4f967bb2632a5b3d7e32259e5e31a6074e3fcb85cde8d31ac2f2812e` (1,059 shards, 1,894,168 matched witnesses) |
| Temporal witness archive (`acgn-v3.7-temporal-witnesses.zip`) | SHA-256 `0453da2c060a272367c857d2b008ab3f37063a69fe525468844faa5068779e60`, 412,199,201 bytes (26,673 temporal captures) |

The exercises come from Macedo, Cunha, and Paiva's *Alloy4Fun Dataset for 2022/23*. The student labels follow Jovanovic and Sullivan's classification. Both sources are cited in the manuscript. [Alloy4Fun dataset](https://doi.org/10.5281/zenodo.8123547) · [Manuscript bibliography](ref.bib)

## Tables and figures

| Paper data | Measurement |
| --- | --- |
| Natural effectiveness and seven-arm resource tables | [Headline ledger](../docs/experimental-results/v3.7/headline/five-stage-headlines.json) (`armStats`) and [seven-arm ledger](../docs/experimental-results/v3.7/headline/natural-seven-arm.json) |
| Pool counts and all three per-invariant panels | [Per-pool counts](../docs/experimental-results/v3.7/headline/correct-pools.csv) |
| Representation sizes, mean distances, coverage table and curve | [Headline ledger](../docs/experimental-results/v3.7/headline/five-stage-headlines.json) (`pairedSummary` and `nearest`) and [coverage counts](../docs/experimental-results/v3.7/headline/repair-coverage.csv) |
| Controlled capability, bounded Alloy checks, and classroom example | [Capability](../docs/experimental-results/v3.7/headline/capability.json), [bounded capability checks](../docs/experimental-results/v3.7/headline/bounded-capability-checks.json), [bounded natural checks](../docs/experimental-results/v3.7/headline/bounded-natural-checks.json.gz), [classroom example](../docs/experimental-results/v3.7/headline/classroom-example.json) |
| Matched natural slot typing | [Arm statistics and slot census](../docs/experimental-results/v3.7/headline/natural-slot-typing.json) |
| Synthetic slot-typing table and completion/speedup plots | [Trial summary](../docs/experimental-results/v3.7/headline/synthetic/summary.md), [summary JSON](../docs/experimental-results/v3.7/headline/synthetic/summary.json), [published plots](../docs/experimental-results/v3.7/headline/synthetic/plots/) |
| Exhaustive native census, historical controls, and v3.6 comparison | [Final results](../docs/experimental-results/v3.7/native/final-results.json), [independent recount](../docs/experimental-results/v3.7/native/independent/summary.json), [v3.6 scalar comparison](../docs/experimental-results/v3.7/comparison-v3.6/results.json), [v3.6 native comparison](../docs/experimental-results/v3.7/native/comparison-v3.6/summary.json), [temporal witness metadata](../docs/experimental-results/v3.7/native/temporal-witnesses.json) |
| Relational algebra rewrites, guards, and Lean/Java traceability | [Relational rewrite catalog](../docs/rexgen-relational-rewrites.md), [canonicalization rewrites](../docs/experimental-results/v3.7/canonicalization-rewrites.md), [traceability register](../docs/section3-repair-audit/rewrite-rule-traceability.tsv) |

## Empirical figure checksums

- `forms-by-invariant.pdf` SHA-256 `38d25125ad89532432d2fc77057ea7ad3889d6e7d78beaff37adfa1481812483`
- `repair-coverage.pdf` SHA-256 `a5a289f2e59f08578f5abcf6aa8832ec91637bd5817d0f7f06b64dfe9690bd08`
- `completion-grid.pdf` SHA-256 `055be14179d416391d8b0bdbd946b290270be712378beca44d349d09f99da86e`
- `engine-speedup-surface.pdf` SHA-256 `c9923833aa974fec55d633cd0ee4538dc0f62d0f0acf6c21b0f2181efb025a35`
- `wall-speedup-surface.pdf` SHA-256 `e6d51c41fa94d2c3e1cf1246866b9a541d996b3a1f2d8cde3c2e814f62b02be4`

## Formal evidence

Appendix A's main theorem map refers to the Lean 4.33.0 development audited for v3.4 (146 active mapped units). Its v3.6–v3.7 sections describe the Lean 4.35.0 homogeneous co-scope binder proofs and the five v3.7 relational-rewrite and guard modules (`RelationalAlgebra.lean`, `RelativeRelation.lean`, `RexGenClosure.lean`, `RexGenJoins.lean`, `RexGenSets.lean`: 66 distinct Lean declarations across 11 compiled rewrite-register modules, 69 traceability rows, and 89 bounded Java test entry points). [Historical theorem snapshot](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8) · [v3.7 Lean compilation log](../docs/experimental-results/v3.7/verification/lean.log) · [v3.7 bounded Java test log](../docs/experimental-results/v3.7/verification/bounded-java.log.gz)
