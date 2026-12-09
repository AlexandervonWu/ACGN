# CanDis Documentation Index

CanDis **v3.7** uses the measured JAR built from source `91d2e4dc` (SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`, canonical pipeline v45, Fast metric v53, Certified metric v36, shared ablation rules v4) for the five-stage Alloy4Fun study (`924ec356-e39a-478d-8393-5ab1934518eb`) and exhaustive native replay of all 1,894,168 ranked pairs (`02bd99f9-da49-4a68-9f2f-2f1c13bfd304`). Both engines recognized **5,249 of 19,212** correct AST-distinct student–oracle pairs at structural distance zero (0/42,386 incorrect) and consolidated 4,496 unique correct references across 181 invariant pools into **1,741 structural canonical forms** and **1,684 command-scoped components**.

## v3.7 Results and Reproduction

- [v3.7 full-corpus report and verification](experimental-results/v3.7/README.md) · [Step-by-step reproduction guide](experimental-results/v3.7/reproduction.md) · [Run the pinned v3.7 experiment](../documentation/README.md#run-the-pinned-v37-experiment)
- [Five-stage headline ledger](experimental-results/v3.7/headline/five-stage-headlines.json) · [Reference-pool counts](experimental-results/v3.7/headline/correct-pools.csv) · [All 181 pools vs. v3.6](experimental-results/v3.7/comparison-v3.6/all-invariant-pools.csv) · [Independent native recount](experimental-results/v3.7/native/independent/summary.json)
- Stage reports:
  [Paired comparisons](experimental-results/v3.7/headline/canonical-run.md) ·
  [Reference ranking](experimental-results/v3.7/headline/augmenter-run.md) ·
  [Natural ablation](experimental-results/v3.7/headline/seven-arm-run.md) ·
  [Controlled capability](experimental-results/v3.7/headline/capability-run.md) ·
  [Natural slot typing](experimental-results/v3.7/headline/slot-typing-run.md) ·
  [Synthetic grid](experimental-results/v3.7/headline/synthetic/summary.md)
- Rewrite catalogs and guard evidence:
  [RexGen relational algebra equivalences](rexgen-relational-rewrites.md) ·
  [Canonicalization beyond alpha and ACI](experimental-results/v3.7/canonicalization-rewrites.md) ·
  [Formula equations](experimental-results/v3.7/formula-rewrite-inventory.md) ·
  [Relational equations](experimental-results/v3.7/relational-rewrite-inventory.md)

## Paper and Formal Verification

- [v3.7 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf) · [Editable sources and build guide](../paper/README.md) · [Paper provenance note](../paper/PROVENANCE_NOTE.md)
- The repository pins **Lean 4.35.0** ([`lean-toolchain`](../lean-toolchain)). The rewrite register compiles 11 modules referencing 66 distinct Lean declarations for the four RexGen relational algebra families alongside state-relative membership and projected join-column support; the archived Lean 4.33.0 audit of [`paper-claims/formal/`](../paper-claims/formal/) covers 146 active mapped units over the core e-graph model ([archived audit](../paper-claims/formal/foundation-impact-report.md)).
- [Proven rewrite rules and fixed-command checks](proven-rewrite-rules.md)
- [Independent certificate verifier](../certificate-verifier/README.md)

## Implementation and Architecture

- [CanDis implementation guide, Java APIs, and experiment runners](../documentation/README.md)
- [CanDis rewrite-system specification](../documentation/REWRITE_SYSTEM.md)
- [Three-layer canonical repair architecture](three-layer-canonical-repair-architecture.md)
- [Adaptive equivalence augmentation design](adaptive-equivalence-augmentation.md)
- [Pinned dependency JARs and checksums](../lib/README.md)

## Historical Results and Design Records

Earlier releases, measurements, and assurance studies remain preserved with their original commit and run context. See the [experiment diary](experiment-diary.md) for the chronological record.

- [v3.6 official report and native census](experimental-results/v3.6/README.md) · [v3.6-preview five-stage report](experimental-results/v3.6-preview/README.md)
- [v3.5 experiment report and native census](experimental-results/v3.5/README.md) · [v3.5 headline data](experimental-results/v3.5/headlines.json) · [v3.5 checksums](experimental-results/v3.5/SHA256SUMS)
- [v3.4 experiment report](experimental-results/v3.4/README.md) · [v3.4 headline data](experimental-results/v3.4/headlines.json)
- **November 2026 v3 study:** [Full report](experimental-results/2026-11-16/README.md) · [Headline data](experimental-results/2026-11-16/headlines.json) · [Release summary and assurance scope](release-v3.md) · [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3)
- **Earlier corpus and benchmark reports:** [Paired student–oracle comparisons](../distance_results/summary.md) · [Nearest correct references](../alloy4fun-augmented/summary.md) · [Ablation](../egraph_ablation/summary.md) · [Controlled capabilities](../capability_benchmark/REPORT.md)
- **Focused studies:** [Slot-typing ablation](slot-typing-ablation/README.md) · [Repair-learning findings](repair-search/MULTISTEP-ITERATION-ANALYSIS.md)
- **Assurance and refinement records:** [Section 3 assurance audit](section3-repair-audit/README.md) · [Java–Lean refinement](java-lean-refinement/README.md) · [Bounded obligation repairs](obligation-repair/README.md) · [Historical Fast Rewrite vs. Certificate-Integrated disagreements](fast-rewrite-certificate-equality-disagreements.md)
