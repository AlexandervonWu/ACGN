# CanDis v3.4 Paper

This directory contains the editable LaTeX sources for **Typed Flexible-Arity Slotted E-Graphs: Soundness and an Alloy Case Study**, pinned cleanly to the **CanDis v3.4** five-stage experiment, synthetic slot-typing grid, and exhaustive native ranking replay.

## Files

- `main_compressed.tex` — main conference paper entry point (`intro_compressed.tex`, `prelims_compressed.tex`, `foundations_compressed.tex`, `eval_compressed.tex`, `conclusion_compressed.tex`, `ref.bib`)
- `supplement.tex` — standalone supplementary material (`appendix_formal.tex`, `appendix_eval.tex`, `appendixC_vmcai_stage1.tex`)
- `full_draft.tex` — combined paper + appendices build (`\def\FullDraft{1}`)
- `tables/` — v3.4 LaTeX tables (`tab_representation_sizes.tex`, `tab_truth_pools.tex`, `tab_distance_summary.tex`, `tab_natural_ablation.tex`, `tab_capability_benchmark.tex`, `tab_slot_typing.tex`)
- `figures/` — Ti*k*Z sources and published v3.4 PDF plots (`repair-coverage.pdf`, `forms-by-invariant.pdf`, `completion-grid.pdf`, `engine-speedup-surface.pdf`, `wall-speedup-surface.pdf`, `typed-slotted-egraph-figure.pdf`)
- [`PROVENANCE_NOTE.md`](PROVENANCE_NOTE.md) — table-by-table and figure-by-figure provenance binding every reported measurement to the v3.4 archive and SHA-256 checksums

## Build

From the repository root, with [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live (`latexmk`) installed:

```bash
sh paper/build.sh
```

This builds `paper/main_compressed.pdf`, `paper/supplement.pdf`, and `paper/full_draft.pdf` (running `main_compressed` twice around `supplement` so cross-document `xr` references resolve).

## Pinned v3.4 Evidence

- **Measured source revision:** [`9fadcfbc974813d947cd1a4991b407d6d638116e`](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e)
- **Published v3.4 data archive & verifier:** [`9551f35d0f011ef1ac2c6382eaf32574d1322ff8`](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md)
- **Local machine-readable headlines:** [`docs/experimental-results/v3.4/headlines.json`](../docs/experimental-results/v3.4/headlines.json)
- **Published release PDF:** [`paper-v3.4.pdf`](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf)
