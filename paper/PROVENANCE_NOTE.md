# CanDis v3.7 Paper Provenance

Every empirical number, table, and figure in the manuscript traces directly to the clean-tree build of producer commit `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (canonical pipeline `canonical-alloy-pipeline-v45-projected-support`, Fast metric `typed-fast-distance-v53-local-target-block-order`, Certified metric `certified-fast-rewrite-repair-distance-v36-projected-support`, shared ablation rules `canonical-equivalences-v4-current-universe`).

> **Quick links:**
> [v3.7 Release Evidence](../docs/experimental-results/v3.7/README.md) ·
> [Five-Stage Receipt](../docs/experimental-results/v3.7/headline/run-receipt.json) ·
> [Manuscript Shell](main_compressed.tex) ·
> [RexGen (ABZ '18) Mapping](../docs/rexgen-relational-rewrites.md)

## 1. Experiment & Artifact Identities

| Artifact | Verified Identifier |
| --- | --- |
| **Measured producer commit** | `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (Java source tree SHA-256 `54c35a80a204ff4828a7e7e56cd33eeb86f612a929bc81dcb3e86c50526f412b`) |
| **Measured JAR (`acgn-experiments.jar`)** | SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a` (5,337,932 B) |
| **Classified Alloy4Fun corpus** | SHA-256 `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689` (66,080 files, 30,141,317 B) |
| **Five-stage headline run** | UUID `924ec356-e39a-478d-8393-5ab1934518eb` (16 workers, 6 GiB JVM heap, reward pool 100, seed `55520260811`); `five-stage-headlines.json` SHA-256 `331bf5c347e8609457b995d078db66c82630eb607327e9222d3aec96c1a6797a` |
| **Matched natural slot-typing run** | UUID `1ac89768-633f-4162-8525-b7e50d81de69` (16 workers, 6 GiB JVM heap) |
| **Synthetic slot-typing grid** | UUID `759bc7e1-8127-4dd7-b628-e18824269029`; source manifest SHA-256 `a885e298da79170aea98384cda15d85673ff760ec177c16fa52e9de2dfc3206c`; uncompressed `trials.jsonl` SHA-256 `0ab50765ef08180d5844379d8393e49243608556759e783b69e459214106c5b2` |
| **Exhaustive native census** | UUID `02bd99f9-da49-4a68-9f2f-2f1c13bfd304`; cohort manifest SHA-256 `63edeeca4f967bb2632a5b3d7e32259e5e31a6074e3fcb85cde8d31ac2f2812e` (1,059 shards, 1,894,168 matched witnesses) |
| **Temporal witness archive (`acgn-v3.7-temporal-witnesses.zip`)** | SHA-256 `0453da2c060a272367c857d2b008ab3f37063a69fe525468844faa5068779e60` (412,199,201 B, 26,673 temporal captures) |

## 2. Table & Figure Sources

| Paper Element | Authoritative v3.7 Data File(s) |
| --- | --- |
| Natural effectiveness & 7-arm runtime/memory tables | [Headline ledger](../docs/experimental-results/v3.7/headline/five-stage-headlines.json) (`armStats`) · [Seven-arm ledger](../docs/experimental-results/v3.7/headline/natural-seven-arm.json) |
| Truth-pool consolidation table & 3 per-invariant panels | [Per-pool CSV](../docs/experimental-results/v3.7/headline/correct-pools.csv) · [All 181 pools vs. v3.6](../docs/experimental-results/v3.7/comparison-v3.6/all-invariant-pools.csv) |
| Representation sizes, distance distributions & coverage curve | [Headline ledger](../docs/experimental-results/v3.7/headline/five-stage-headlines.json) (`pairedSummary`, `nearest`) · [Coverage CSV](../docs/experimental-results/v3.7/headline/repair-coverage.csv) |
| Controlled capabilities, bounded Alloy checks & classroom example | [Capability](../docs/experimental-results/v3.7/headline/capability.json) · [Bounded capability checks](../docs/experimental-results/v3.7/headline/bounded-capability-checks.json) · [Bounded natural checks](../docs/experimental-results/v3.7/headline/bounded-natural-checks.json.gz) · [Classroom example](../docs/experimental-results/v3.7/headline/classroom-example.json) |
| Matched natural slot typing | [Natural slot-typing ledger](../docs/experimental-results/v3.7/headline/natural-slot-typing.json) |
| Synthetic slot-typing table & completion/speedup plots | [Summary Markdown](../docs/experimental-results/v3.7/headline/synthetic/summary.md) · [Summary JSON](../docs/experimental-results/v3.7/headline/synthetic/summary.json) · [Plots](../docs/experimental-results/v3.7/headline/synthetic/plots/) |
| Exhaustive native replay & v3.6 → v3.7 relational-algebra diff | [Final results](../docs/experimental-results/v3.7/native/final-results.json) · [Independent recount](../docs/experimental-results/v3.7/native/independent/summary.json) · [Scalar comparison vs. v3.6](../docs/experimental-results/v3.7/comparison-v3.6/results.json) · [Native comparison vs. v3.6](../docs/experimental-results/v3.7/native/comparison-v3.6/summary.json) · [Temporal witness metadata](../docs/experimental-results/v3.7/native/temporal-witnesses.json) |
| Relational-algebra rewrites (Wang et al., ABZ 2018) & guards | [RexGen catalog & Table 1/2 coverage](../docs/rexgen-relational-rewrites.md) · [Canonicalization beyond alpha & ACI](../docs/experimental-results/v3.7/canonicalization-rewrites.md) · [Traceability register](../docs/section3-repair-audit/rewrite-rule-traceability.tsv) |

## 3. Empirical Figure Checksums (`paper/figures/`)

| Figure PDF | SHA-256 |
| --- | --- |
| `forms-by-invariant.pdf` | `38d25125ad89532432d2fc77057ea7ad3889d6e7d78beaff37adfa1481812483` |
| `repair-coverage.pdf` | `a5a289f2e59f08578f5abcf6aa8832ec91637bd5817d0f7f06b64dfe9690bd08` |
| `completion-grid.pdf` | `055be14179d416391d8b0bdbd946b290270be712378beca44d349d09f99da86e` |
| `engine-speedup-surface.pdf` | `c9923833aa974fec55d633cd0ee4538dc0f62d0f0acf6c21b0f2181efb025a35` |
| `wall-speedup-surface.pdf` | `e6d51c41fa94d2c3e1cf1246866b9a541d996b3a1f2d8cde3c2e814f62b02be4` |

## 4. Formal Verification & External Attribution

- **Formal proofs:** Appendix A maps the four core e-graph theorems to the Lean 4.33.0 audit (`paper-claims/formal/`, 146 active units, standard foundational axioms only) and records the Lean 4.35.0 co-scope binder model plus the five v3.7 relational-algebra and guard modules (`RelationalAlgebra.lean`, `RelativeRelation.lean`, `RexGenClosure.lean`, `RexGenJoins.lean`, `RexGenSets.lean`: 66 distinct Lean declarations across 11 compiled rewrite-register modules, 69 traceability rows, 89 bounded Java test entry points). [Historical theorem snapshot](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8) · [Lean compilation log](../docs/experimental-results/v3.7/verification/lean.log) · [Bounded Java test log](../docs/experimental-results/v3.7/verification/bounded-java.log.gz)
- **Literature & datasets cited in manuscript:**
  - *Alloy4Fun Dataset for 2022/23* (Macedo, Cunha, Paiva; [DOI: 10.5281/zenodo.8123547](https://doi.org/10.5281/zenodo.8123547)) and student classifications (Jovanovic & Sullivan, SEFM 2024; [DOI: 10.1007/978-3-031-77382-2_18](https://doi.org/10.1007/978-3-031-77382-2_18)).
  - *Systematic Generation of Non-Equivalent Expressions for Relational Algebra* (Wang, Sullivan, Koukoutos, Marinov, Khurshid, ABZ 2018; [DOI: 10.1007/978-3-319-91271-4_8](https://doi.org/10.1007/978-3-319-91271-4_8)) — source of the relational-algebra pruning rules and containment tests generalized in v3.7 (`paper/ref.bib`, `wang2018rexgen`).
