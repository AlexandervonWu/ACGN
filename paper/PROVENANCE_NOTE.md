# CanDis v3.6 paper provenance

The five-stage headline study first published with v3.6-preview and the exhaustive v3.6 native replay both used the JAR built from `8361da8fe97a4efcc0d932bf553b43f8466f7a26`. The v3.6 release tag at `444c4079f8b67f2d4940ed660662fef755d70487` archives the evidence. The default branch contains the subsequent manuscript revision published as `paper-v3.6.pdf`. [Release manifest](../docs/experimental-results/v3.6/release.json) · [Manuscript sources](main_compressed.tex)

## Experiment identities

| Artifact | Identifier |
| --- | --- |
| Measured JAR | SHA-256 `4e02133f91e5ad398a3f4f2a411e5f514f3faaa8512325a39fc82492855c0fea`, 5,251,799 bytes |
| Classified Alloy4Fun corpus | SHA-256 `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`, 66,080 files |
| Five-stage UUID | `533bfce3-0609-4236-8ebf-f3937a1a6b0b` |
| Five-stage headline ledger | SHA-256 `623062be26a0c40ce99ebbbba9fb8d29a18f624194c760823683abe1d188e40d` |
| Natural slot-typing UUID | `cd1c6727-6741-4633-8ba0-ae7f2cf8002f` |
| Synthetic slot-typing UUID and uncompressed trial ledger | `ee5c55b4-1974-4b8c-b0bc-a6d64567c019`, SHA-256 `85420738e6e6d439d96b7814a052b36bc6ccad84d12ae0cf14069429a1c213fa` |
| Native replay UUID and cohort manifest | `d9996a71-0f68-4af0-96e2-810795b67692`, SHA-256 `0d3c15c33a3f295a361621e71466ada83faeb9e542c3f9fc5146d60ee776f15e` |

The exercises come from Macedo, Cunha and Paiva's *Alloy4Fun Dataset for 2022/23*. The student labels follow Jovanovic and Sullivan's classification. Both sources are cited in the manuscript. [Alloy4Fun dataset](https://doi.org/10.5281/zenodo.8123547) · [Manuscript bibliography](ref.bib)

## Tables and figures

| Paper data | Measurement |
| --- | --- |
| Natural effectiveness and seven-arm resource tables | [Headline ledger](../docs/experimental-results/v3.6-preview/headline/five-stage-headlines.json), `armStats` |
| Pool counts and all three per-invariant panels | [Per-pool counts](../docs/experimental-results/v3.6-preview/headline/correct-pools.csv) |
| Representation sizes, mean distances, coverage table and curve | [Headline ledger](../docs/experimental-results/v3.6-preview/headline/five-stage-headlines.json), `pairedSummary` and `nearest`, and [coverage counts](../docs/experimental-results/v3.6-preview/headline/repair-coverage.csv) |
| Controlled capability, bounded Alloy checks and classroom example | [Capability](../docs/experimental-results/v3.6-preview/headline/capability.json), [bounded capability checks](../docs/experimental-results/v3.6-preview/headline/bounded-capability-checks.json), [bounded natural checks](../docs/experimental-results/v3.6-preview/headline/bounded-natural-checks.json.gz), [classroom example](../docs/experimental-results/v3.6-preview/headline/classroom-example.json) |
| Matched natural slot typing | [Arm statistics and slot census](../docs/experimental-results/v3.6-preview/headline/natural-slot-typing.json) |
| Synthetic slot-typing table and completion/speedup plots | [Trial summary](../docs/experimental-results/v3.6-preview/headline/synthetic/summary.md), [published plots](../docs/experimental-results/v3.6-preview/headline/synthetic/plots/) |
| Directed binder comparisons and previous matches | [Focused study and proof scope](../docs/experimental-results/v3.6-preview/README.md#binder-alignment-and-native-replay) |
| Ranking scores, native witnesses, occurrence IDs and timing | [Scalar comparisons](../docs/experimental-results/v3.6-preview/comparison-v3.5/ranking.json), [ranking timer](../docs/experimental-results/v3.6-preview/ranking-timing.json), [native verification](../docs/experimental-results/v3.6/native/verification.json), [occurrence-ID translations](../docs/experimental-results/v3.6/native/occurrence-translations.jsonl), [replay timer](../docs/experimental-results/v3.6/native/timing.json) |

## Empirical figure checksums

- `forms-by-invariant.pdf` SHA-256 `5ddf41089a630fce0037f31b2c63edadb800629b6bb4a42e421f21c7db5728a9`
- `repair-coverage.pdf` SHA-256 `df2bb3c4a5873c6503b3ac558de29447b01feec7fef3cb64e870e564a639b931`
- `completion-grid.pdf` SHA-256 `027b6376b0a41a18119bd3a8df1b10eb513e8754722d026b10c44b106fb0bb88`
- `engine-speedup-surface.pdf` SHA-256 `1b7139310df1921414468de9f8a91c6124be620d47e27ba673b1374d3abbed40`
- `wall-speedup-surface.pdf` SHA-256 `1ededccfabc9ff6fde484ba2e25bd637ab05d3327bb8ef9e8be7e9283eb30391`

## Formal evidence

Appendix A's main theorem map refers to the Lean 4.33.0 development audited for v3.4. Its v3.6 binder subsection describes the Lean 4.35.0 model of homogeneous co-scopes, including the fixed-map matrix-cost assumption and Java search bounds. [Historical theorem snapshot](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8) · [v3.6 Lean sources, inputs and build logs](../docs/experimental-results/v3.6-preview/lean/)
