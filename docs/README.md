# CanDis documentation

The repository guide explains how to run the experiments, summarizes the v3.4 results, and credits the dataset authors. [Run the experiments](../README.md#run-the-experiments) · [Measured results](../README.md#measured-results) · [Dataset and attribution](../README.md#dataset-and-attribution)

## v3.4 evidence

The five-stage study used source revision `9fadcfbc`. Its release report connects the student–oracle comparisons, repair rankings, ablation, capability tests, and slot-typing measurements to the underlying data. [Measured source](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e) · [Full report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) · [Machine-readable results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/headlines.json)

## Implementation

- [CanDis representations, Java APIs, and experiment runners](../documentation/README.md)
- [Rewrite rules and their side conditions](../documentation/REWRITE_SYSTEM.md)
- [Three-layer canonical repair architecture](three-layer-canonical-repair-architecture.md)
- [Certificate verifier](../certificate-verifier/README.md)

## Historical results and design records

The [experiment diary](experiment-diary.md) preserves the earlier release notes, measurements, and assurance history. The reports below identify the source and run used for each study.

- November 2026 v3 study. [Full report](experimental-results/2026-11-16/README.md) · [Headline data](experimental-results/2026-11-16/headlines.json) · [Release summary and assurance scope](release-v3.md) · [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3)
- Earlier corpus and benchmark reports. [Paired student–oracle comparisons](../distance_results/summary.md) · [Nearest correct references](../alloy4fun-augmented/summary.md) · [Ablation](../egraph_ablation/summary.md) · [Controlled capabilities](../capability_benchmark/REPORT.md)
- Other studies. [Slot-typing ablation](slot-typing-ablation/README.md) · [Repair-learning findings](repair-search/MULTISTEP-ITERATION-ANALYSIS.md)
- Design and verification records. [Historical Fast Rewrite and Certificate-Integrated disagreements](fast-rewrite-certificate-equality-disagreements.md) · [Section 3 assurance audit](section3-repair-audit/README.md) · [Java–Lean refinement](java-lean-refinement/README.md) · [Bounded obligation repairs](obligation-repair/README.md)
