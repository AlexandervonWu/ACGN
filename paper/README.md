# CanDis v3.7 Paper

The manuscript *Typed Flexible-Arity Slotted E-Graphs: Soundness and an Alloy Case Study* reports the **CanDis v3.7** five-stage Alloy4Fun evaluation, RexGen-generalized relational algebra rewrites with state-relative and actual-value membership guards, synthetic slot-typing grid, and exhaustive native replay.

Across 61,598 eligible distinct-AST student–oracle pairs, both co-maintained implementations recognized 5,249 of 19,212 correct pairs at structural distance zero (0 of 42,386 incorrect). Across 181 invariant pools, 4,496 unique raw ASTs consolidated into 1,741 structural forms and 1,684 fixed-command components. Fast Rewrite and Certificate-Integrated matched scalar scores and ordered native edits on all 1,894,168 eligible student-to-reference comparisons. [Paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf) · [v3.7 measured results](../docs/experimental-results/v3.7/README.md)

## Manuscript sources

- `main_compressed.tex` — main paper (`intro_compressed.tex`, `prelims_compressed.tex`, `foundations_compressed.tex`, `eval_compressed.tex`, `conclusion_compressed.tex`, `ref.bib`)
- `supplement.tex` — standalone supplementary material (`appendix_formal.tex`, `appendix_eval.tex`, `appendixC_vmcai_stage1.tex`)
- `full_draft.tex` — combined paper and appendices build (`\def\FullDraft{1}`)
- `tables/` — LaTeX tables (`tab_representation_sizes.tex`, `tab_truth_pools.tex`, `tab_distance_summary.tex`, `tab_natural_ablation.tex`, `tab_capability_benchmark.tex`, `tab_slot_typing.tex`)
- `figures/` — Ti*k*Z sources and v3.7 PDF plots (`repair-coverage.pdf`, `forms-by-invariant.pdf`, `completion-grid.pdf`, `engine-speedup-surface.pdf`, `wall-speedup-surface.pdf`, `typed-slotted-egraph-figure.pdf`)
- [`PROVENANCE_NOTE.md`](PROVENANCE_NOTE.md) — table-by-table and figure-by-figure provenance binding every reported measurement and checksum to the v3.7 archive

## Build

From the repository root, with [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live (`latexmk`) installed:

```bash
sh paper/build.sh
```

This builds `paper/main_compressed.pdf`, `paper/supplement.pdf`, and `paper/full_draft.pdf` (running `main_compressed` twice around `supplement` so cross-document `xr` references resolve).

## Pinned v3.7 evidence

- **Measured producer revision:** `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (experiment JAR SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`)
- **Full v3.7 results, verifier, and reproduction guide:** [`docs/experimental-results/v3.7/README.md`](../docs/experimental-results/v3.7/README.md) · [`docs/experimental-results/v3.7/reproduction.md`](../docs/experimental-results/v3.7/reproduction.md)
- **Machine-readable five-stage ledger:** [`docs/experimental-results/v3.7/headline/five-stage-headlines.json`](../docs/experimental-results/v3.7/headline/five-stage-headlines.json)
- **Published release PDF:** [`paper-v3.7.pdf`](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf)
