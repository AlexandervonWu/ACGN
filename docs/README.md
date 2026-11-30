# CanDis Documentation Index

This index organizes the v3.4 empirical evidence, paper and formalization records, implementation guides, and historical archive. For quickstart commands, measured headlines, and dataset attribution, start at the [repository README](../README.md).

## v3.4 Evidence and Provenance

The v3.4 five-stage evaluation measured source commit `9fadcfbc974813d947cd1a4991b407d6d638116e` across all 66,080 Alloy4Fun files (run `b9346c8a-e9f1-49b6-a752-4cf87d686533`), a fresh 1,080-trial synthetic slot-typing grid (run `1ded0756-4e92-4245-8560-8df6b23e7d88`), and an exhaustive 1,894,168-pair native ranking replay supplement (run `6429ed50-05e8-488b-a460-413a204b237e`).

- [Local v3.4 evidence summary](experimental-results/v3.4/README.md) · [Pinned machine-readable headlines](experimental-results/v3.4/headlines.json)
- [Published v3.4 full report (`9551f35d`)](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) · [SHA-256 checksums](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/SHA256SUMS) · [Measured source (`9fadcfbc`)](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e)
- [Stage reports](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md#natural-and-controlled-results):
  [Paired comparisons](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/canonical-run.md) ·
  [Reference ranking](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/augmenter-run.md) ·
  [Natural ablation](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/seven-arm-run.md) ·
  [Controlled capability](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/capability-run.md) ·
  [Natural slot typing](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/slot-typing-run.md) ·
  [Synthetic grid](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md) ·
  [Exhaustive native replay](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md)

## Paper and Formal Verification

- [v3.4 paper sources and build guide](../paper/README.md) · [Paper provenance map](../paper/PROVENANCE_NOTE.md) · [Published v3.4 PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf)
- [Lean 4.33.0 formal development](../paper-claims/formal/) (`TypedSlottedEGraphsPaper/`, 146 active mapped units, zero `sorry`, standard axioms only)
- [Proven rewrite rules and fixed-command checks](proven-rewrite-rules.md)
- [Independent certificate verifier](../certificate-verifier/README.md)

## Implementation and Architecture

- [CanDis implementation guide, Java APIs, and experiment runners](../documentation/README.md)
- [CanDis rewrite-system specification](../documentation/REWRITE_SYSTEM.md)
- [Three-layer canonical repair architecture](three-layer-canonical-repair-architecture.md)
- [Adaptive equivalence augmentation design](adaptive-equivalence-augmentation.md)
- [Pinned dependency JARs and checksums](../lib/README.md)

## Historical Results and Design Records

Earlier release notes, measurements, and assurance studies remain preserved with their original commit and run context. See the [experiment diary](experiment-diary.md) for the chronological record.

- **November 2026 v3 study:** [Full report](experimental-results/2026-11-16/README.md) · [Headline data](experimental-results/2026-11-16/headlines.json) · [Release summary and assurance scope](release-v3.md) · [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3)
- **Earlier corpus and benchmark reports:** [Paired student–oracle comparisons](../distance_results/summary.md) · [Nearest correct references](../alloy4fun-augmented/summary.md) · [Ablation](../egraph_ablation/summary.md) · [Controlled capabilities](../capability_benchmark/REPORT.md)
- **Focused studies:** [Slot-typing ablation](slot-typing-ablation/README.md) · [Repair-learning findings](repair-search/MULTISTEP-ITERATION-ANALYSIS.md)
- **Assurance and refinement records:** [Section 3 assurance audit](section3-repair-audit/README.md) · [Java–Lean refinement](java-lean-refinement/README.md) · [Bounded obligation repairs](obligation-repair/README.md) · [Historical Fast Rewrite vs. Certificate-Integrated disagreements](fast-rewrite-certificate-equality-disagreements.md)
