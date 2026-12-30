# CanDis Documentation Index

The default runner uses [v3.8.5 producer `0b6e624f`](../scripts/pipelines/v3.8.5.env). The v3.8 study used [producer `fa0511cb`](../scripts/pipelines/v3.8.env). The [whole-predicate normalizer](predicate-rules/README.md) checks declarations and the required model facts. The [targeted review](predicate-rules/residual-review.md) records the structural equalities and counterexamples found after stopping the study.

## Quick Navigation by Goal

| If you want to… | Start here |
| --- | --- |
| **Run the pinned v3.8.5 experiments or use the Java APIs** | [CanDis Implementation & Runner Guide](../documentation/README.md) |
| **Understand what changed from v3.6 → v3.7 (ABZ '18 RexGen rules)** | [RexGen Relational Algebra Equivalences](rexgen-relational-rewrites.md) |
| **Inspect or verify the v3.8 corpus & native-replay results** | [v3.8 Release Report & Verifier](experimental-results/v3.8/README.md) · [Reproduction Guide](experimental-results/v3.8/reproduction.md) |
| **Read the full canonicalization specification** | [Rewrite-System Specification](../documentation/REWRITE_SYSTEM.md) · [Catalog Beyond Alpha & ACI](experimental-results/v3.7/canonicalization-rewrites.md) |
| **Read or build the manuscript & appendices** | [Paper PDF (v3.8.5)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8.5/paper-v3.8.5.pdf) · [Paper Build Guide](../paper/README.md) · [Provenance Note](../paper/PROVENANCE_NOTE.md) |

---

## 1. v3.8.5 Results and Reproduction

The [current results](experimental-results/v3.8.5/README.md) cover all five stages, the [comparison with v3.8.4](experimental-results/v3.8.5/regression.json) and the [paper tables](../paper/README.md). Run `bash scripts/verify_v385_release.sh` from the repository root. The [graph construction study](performance/GraphConstruction.md) reports matched JVM times and explains how the proofs apply to each Java change. The [v3.8.4 study](experimental-results/v3.8.4/README.md) and [slot performance analysis](performance/SlotReuse.md) remain available.

### v3.8 archive

The [release report](experimental-results/v3.8/README.md) separates structural zeros, additional command matches and reference components. The [reproduction guide](experimental-results/v3.8/reproduction.md) covers the five stages and two additional regressions. The [verifier](experimental-results/v3.8/verify.py) recomputes the measurements on the corrected corpus and checks the scalar and ordered replay evidence.

### v3.7 baseline

Five-stage Alloy4Fun study (`924ec356-e39a-478d-8393-5ab1934518eb`) + exhaustive native replay of all 1,894,168 ranked pairs (`02bd99f9-da49-4a68-9f2f-2f1c13bfd304`): **5,249 / 19,212** correct student–oracle structural zeros (0 / 42,386 incorrect) and **1,741** structural forms / **1,684** fixed-command components across 181 pools.

- **Overview & verification:** [Release report](experimental-results/v3.7/README.md) · [Step-by-step reproduction](experimental-results/v3.7/reproduction.md) · [Five-stage headline JSON](experimental-results/v3.7/headline/five-stage-headlines.json) · [Independent native recount](experimental-results/v3.7/native/independent/summary.json)
- **v3.6 → v3.7 comparison:** [Scalar & ranking diff](experimental-results/v3.7/comparison-v3.6/results.json) · [All 181 invariant pools](experimental-results/v3.7/comparison-v3.6/all-invariant-pools.csv) · [Native program diff](experimental-results/v3.7/native/comparison-v3.6/summary.json)
- **Per-stage reports:**
  [Paired comparisons](experimental-results/v3.7/headline/canonical-run.md) ·
  [Reference ranking](experimental-results/v3.7/headline/augmenter-run.md) ·
  [Seven-arm ablation](experimental-results/v3.7/headline/seven-arm-run.md) ·
  [Controlled capability](experimental-results/v3.7/headline/capability-run.md) ·
  [Natural slot typing](experimental-results/v3.7/headline/slot-typing-run.md) ·
  [Synthetic slot-typing grid](experimental-results/v3.7/headline/synthetic/summary.md)

---

## 2. Relational Algebra (ABZ '18) & Rewrite Catalogs

CanDis v3.7 generalizes the static relational-algebra pruning rules and syntactic containment tests of Wang et al. (*Systematic Generation of Non-Equivalent Expressions for Relational Algebra*, ABZ 2018, [DOI](https://doi.org/10.1007/978-3-319-91271-4_8)) into four Lean 4.35.0-proved production families (`R0-REL-035`–`R0-REL-038`) with state-relative, callable-actual, and projected-column guards.

- [RexGen (ABZ '18) equations, Table 1/2 coverage, and counterexamples](rexgen-relational-rewrites.md)
- [Canonicalization beyond alpha-renaming and ACI](experimental-results/v3.7/canonicalization-rewrites.md)
- [Formula rewrite inventory](experimental-results/v3.7/formula-rewrite-inventory.md) · [Relational rewrite inventory](experimental-results/v3.7/relational-rewrite-inventory.md)
- [Rewrite-rule Lean & Java traceability register (69 rows)](section3-repair-audit/rewrite-rule-traceability.tsv)
- [Command-scoped rules and fixed-command CLI](proven-rewrite-rules.md)

---

## 3. Paper & Formal Verification

- **Manuscript:** [v3.8 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/paper-v3.8.pdf) · [Editable LaTeX sources](../paper/README.md) · [Table/figure provenance note](../paper/PROVENANCE_NOTE.md)
- **Core e-graph Lean 4.33.0 audit:** [`paper-claims/formal/`](../paper-claims/formal/) covers 146 active mapped units over the abstract typed flexible-arity slotted e-graph model using Lean's standard foundational axioms only ([archived audit](../paper-claims/formal/foundation-impact-report.md)).
- **Rewrite-register Lean 4.35.0 gate:** [`lean-toolchain`](../lean-toolchain) pins Lean 4.35.0 and compiles 11 rewrite modules referencing 66 distinct Lean declarations for `R0-REL-035`–`R0-REL-038`, state-relative universe membership, callable actuals, and projected join-column support ([`verification/lean.log`](experimental-results/v3.7/verification/lean.log)).
- **Standalone certificate checker:** [Independent certificate verifier](../certificate-verifier/README.md)

---

## 4. Architecture & Implementation

- [Implementation guide, runner options, and Java APIs](../documentation/README.md)
- [Rewrite-system specification](../documentation/REWRITE_SYSTEM.md)
- [Three-layer canonical repair architecture](three-layer-canonical-repair-architecture.md)
- [Adaptive equivalence augmentation design](adaptive-equivalence-augmentation.md)
- [Pinned dependency JARs and checksums](../lib/README.md)

---

## 5. Historical Archive & Assurance Records

Earlier releases and focused studies remain preserved with their original commit and run context. See the [experiment diary](experiment-diary.md) for the chronological log.

| Era / Study | Links |
| --- | --- |
| **v3.6 (co-scoped binder alignment)** | [v3.6 report & native census](experimental-results/v3.6/README.md) · [v3.6-preview five-stage report](experimental-results/v3.6-preview/README.md) |
| **v3.5 (guarded prenex & native census)** | [v3.5 report](experimental-results/v3.5/README.md) · [Headlines](experimental-results/v3.5/headlines.json) · [Checksums](experimental-results/v3.5/SHA256SUMS) |
| **v3.4 (baseline publication snapshot)** | [v3.4 report](experimental-results/v3.4/README.md) · [Headlines](experimental-results/v3.4/headlines.json) |
| **v3 (Nov 2026 study)** | [Full report](experimental-results/2026-11-16/README.md) · [Headlines](experimental-results/2026-11-16/headlines.json) · [Assurance summary](release-v3.md) · [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3) |
| **Focused studies** | [Slot-typing ablation](slot-typing-ablation/README.md) · [Repair-learning analysis](repair-search/MULTISTEP-ITERATION-ANALYSIS.md) · [Binder multiplicity regressions](distance-parity-20261107/BINDER_MULTIPLICITY.md) |
| **Assurance & refinement** | [Section 3 assurance audit](section3-repair-audit/README.md) · [Java–Lean refinement](java-lean-refinement/README.md) · [Bounded obligation repairs](obligation-repair/README.md) · [Historical engine disagreements](fast-rewrite-certificate-equality-disagreements.md) |
| **Legacy corpus summaries** | [Paired comparisons](../distance_results/summary.md) · [Nearest references](../alloy4fun-augmented/summary.md) · [Ablation](../egraph_ablation/summary.md) · [Capabilities](../capability_benchmark/REPORT.md) |
