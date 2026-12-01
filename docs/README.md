# CanDis Documentation Index

The v3.6 preview adds alignment for co-scoped dependent declarations. The preview report includes the new five-stage run, every scalar ranking comparison against v3.5, the focused replay results and the scope of the Lean proofs. [v3.6-preview results](experimental-results/v3.6-preview/README.md)

The v3.5 study measured source `b35202f2` on 66,080 classified Alloy4Fun files. It includes the five-stage run `c98d6d3d-b818-4aea-80b7-d2b2732d77ac`, synthetic grid `b8744567-6ad3-467a-866e-6272fbaf4c52` and native census `5f7c348f-ad40-4f9a-bf08-246ff798c783`. [Quickstart and headline results](../README.md#measured-results)

- [v3.5 experiment report and verification](experimental-results/v3.5/README.md) · [Machine-readable results](experimental-results/v3.5/headlines.json) · [SHA-256 checksums](experimental-results/v3.5/SHA256SUMS)
- [Paired comparisons](experimental-results/v3.5/headline/canonical-run.md) · [Reference ranking](experimental-results/v3.5/headline/augmenter-run.md) · [Native replay](experimental-results/v3.5/README.md#native-replay)
- [Natural ablation](experimental-results/v3.5/headline/seven-arm-run.md) · [Controlled capability benchmark](experimental-results/v3.5/headline/capability-run.md) · [Slot typing](experimental-results/v3.5/README.md#slot-typing)

## Paper and Formal Verification

- [v3.5 paper sources and build guide](../paper/README.md) · [Paper provenance map](../paper/PROVENANCE_NOTE.md) · [Published v3.5 PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.5/paper-v3.5.pdf)
- The formal development currently pins Lean 4.35.0. The archived Lean 4.33.0 audit covered 146 active mapped units and recorded their axiom dependencies. [Current toolchain](../paper-claims/formal/lean-toolchain) · [Formal development](../paper-claims/formal/) · [Archived audit](../paper-claims/formal/foundation-impact-report.md)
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
