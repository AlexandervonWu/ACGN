# CanDis v3.5 Paper

This directory contains the editable LaTeX sources for **Typed Flexible-Arity Slotted E-Graphs: Soundness and an Alloy Case Study**, pinned cleanly to the **CanDis v3.5** five-stage experiment, synthetic slot-typing grid, and exhaustive native ranking replay.

## Files

- `main_compressed.tex` — main conference paper entry point (`intro_compressed.tex`, `prelims_compressed.tex`, `foundations_compressed.tex`, `eval_compressed.tex`, `conclusion_compressed.tex`, `ref.bib`)
- `supplement.tex` — standalone supplementary material (`appendix_formal.tex`, `appendix_eval.tex`, `appendixC_vmcai_stage1.tex`)
- `full_draft.tex` — combined paper + appendices build (`\def\FullDraft{1}`)
- `tables/` — v3.5 LaTeX tables (`tab_representation_sizes.tex`, `tab_truth_pools.tex`, `tab_distance_summary.tex`, `tab_natural_ablation.tex`, `tab_capability_benchmark.tex`, `tab_slot_typing.tex`)
- `figures/` — Ti*k*Z sources and published v3.5 PDF plots (`repair-coverage.pdf`, `forms-by-invariant.pdf`, `completion-grid.pdf`, `engine-speedup-surface.pdf`, `wall-speedup-surface.pdf`, `typed-slotted-egraph-figure.pdf`)
- [`PROVENANCE_NOTE.md`](PROVENANCE_NOTE.md) — table-by-table and figure-by-figure provenance binding every reported measurement to the v3.5 archive and SHA-256 checksums

## Build

From the repository root, with [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live (`latexmk`) installed:

```bash
sh paper/build.sh
```

This builds `paper/main_compressed.pdf`, `paper/supplement.pdf`, and `paper/full_draft.pdf` (running `main_compressed` twice around `supplement` so cross-document `xr` references resolve).

## Pinned v3.5 Evidence

The [release results index](../docs/experimental-results/v3.5/) binds both studies to source revision
`b35202f2d84f64f12f9bc03e1992265304151d40` and JAR SHA-256 `039197415999c9265a818c9311e72adf9b1bfd98881fe8f62c3588f4438341e8`.
The [combined paper PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.5/paper-v3.5.pdf) includes the main paper and appendices.
