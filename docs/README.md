# CanDis Documentation Index

CanDis v3.6 uses the measured JAR from source `8361da8f` for the five-stage Alloy4Fun study and the full native replay of 1,894,168 ranked pairs. The five-stage results are archived with v3.6-preview, which measured the same JAR. Across 181 invariant pools, both engines grouped 4,496 AST-distinct correct references into 1,816 structural canonical forms. Verified fixed-command matches yielded 1,743 command-scoped components. [Official v3.6 results and census verification](experimental-results/v3.6/README.md) · [Reference-pool counts](experimental-results/v3.6-preview/headline/correct-pools.csv)

- [Run the default experiment](../documentation/README.md#run-the-pinned-v36-experiment) · [Five-stage measurements](experimental-results/v3.6-preview/headline/five-stage-headlines.json)
- [Paired student–oracle comparisons](experimental-results/v3.6-preview/headline/canonical-run.md) · [Reference ranking](experimental-results/v3.6-preview/headline/augmenter-run.md) · [Focused binder replays and Lean proof scope](experimental-results/v3.6-preview/README.md#binder-alignment-and-native-replay)
- [Natural ablation](experimental-results/v3.6-preview/headline/seven-arm-run.md) · [Controlled capability](experimental-results/v3.6-preview/headline/capability-run.md) · [Natural slot typing](experimental-results/v3.6-preview/headline/slot-typing-run.md) · [Synthetic grid](experimental-results/v3.6-preview/headline/synthetic/summary.md)

## Paper and Formal Verification

- [v3.6 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.6/paper-v3.6.pdf) · [Editable sources and build guide](../paper/README.md) · [Data behind the paper’s tables and figures](../paper/PROVENANCE_NOTE.md)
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

The experiment diary links earlier measurements and assurance studies with their original commits. [Experiment diary](experiment-diary.md)

- [v3.5 experiment report and native census](experimental-results/v3.5/README.md) · [v3.5 headline data](experimental-results/v3.5/headlines.json) · [v3.5 checksums](experimental-results/v3.5/SHA256SUMS)
- [v3.4 experiment report](experimental-results/v3.4/README.md) · [v3.6-preview report and verifier](experimental-results/v3.6-preview/README.md)
- **November 2026 v3 study:** [Full report](experimental-results/2026-11-16/README.md) · [Headline data](experimental-results/2026-11-16/headlines.json) · [Release summary and assurance scope](release-v3.md) · [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3)
- **Earlier corpus and benchmark reports:** [Paired student–oracle comparisons](../distance_results/summary.md) · [Nearest correct references](../alloy4fun-augmented/summary.md) · [Ablation](../egraph_ablation/summary.md) · [Controlled capabilities](../capability_benchmark/REPORT.md)
- **Focused studies:** [Slot-typing ablation](slot-typing-ablation/README.md) · [Repair-learning findings](repair-search/MULTISTEP-ITERATION-ANALYSIS.md)
- **Assurance and refinement records:** [Section 3 assurance audit](section3-repair-audit/README.md) · [Java–Lean refinement](java-lean-refinement/README.md) · [Bounded obligation repairs](obligation-repair/README.md) · [Historical Fast Rewrite vs. Certificate-Integrated disagreements](fast-rewrite-certificate-equality-disagreements.md)
