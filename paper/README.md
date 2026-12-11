# CanDis v3.7 Paper

LaTeX sources, tables, figures, and provenance for *Typed Flexible-Arity Slotted E-Graphs: Soundness and an Alloy Case Study*. The manuscript evaluates **CanDis v3.7**—combining typed flexible-arity slotted e-graphs with four Lean 4.35.0-proved relational-algebra rewrite families generalizing **Wang et al. (ABZ 2018, RexGen)**—across the 66,080-file Alloy4Fun corpus, a 5,500-pair controlled capability suite, a 1,080-trial synthetic slot-typing grid, and exhaustive native replay of all 1,894,168 ranked comparisons.

> **Quick links:**
> [Published Combined PDF (`paper-v3.7.pdf`)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf) ·
> [Table & Figure Provenance (`PROVENANCE_NOTE.md`)](PROVENANCE_NOTE.md) ·
> [v3.7 Measured Results](../docs/experimental-results/v3.7/README.md) ·
> [RexGen (ABZ '18) Rule Mapping](../docs/rexgen-relational-rewrites.md)

## Build

From the repository root, with [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live (`latexmk`):

```bash
sh paper/build.sh
```

Outputs `paper/main_compressed.pdf` (main paper), `paper/supplement.pdf` (Appendices A–C), and `paper/full_draft.pdf` (combined manuscript + appendices), running `main_compressed` twice around `supplement` so cross-document `xr` references resolve.

## Manuscript Layout

| Path | Role |
| --- | --- |
| `main_compressed.tex` | Main paper shell (`intro_compressed.tex`, `prelims_compressed.tex`, `foundations_compressed.tex`, `eval_compressed.tex`, `conclusion_compressed.tex`, `ref.bib`) |
| `supplement.tex` | Standalone supplement (`appendix_formal.tex`, `appendix_eval.tex`, `appendixC_vmcai_stage1.tex`) |
| `full_draft.tex` | Combined main paper + Appendices A–C (`\def\FullDraft{1}`) |
| `tables/` | Empirical LaTeX tables (`tab_representation_sizes.tex`, `tab_truth_pools.tex`, `tab_distance_summary.tex`, `tab_natural_ablation.tex`, `tab_capability_benchmark.tex`, `tab_slot_typing.tex`) |
| `figures/` | Ti*k*Z sources and v3.7 PDF plots (`repair-coverage.pdf`, `forms-by-invariant.pdf`, `completion-grid.pdf`, `engine-speedup-surface.pdf`, `wall-speedup-surface.pdf`, `typed-slotted-egraph-figure.pdf`) |
| [`PROVENANCE_NOTE.md`](PROVENANCE_NOTE.md) | Table-by-table, figure-by-figure, and checksum provenance binding the manuscript to `docs/experimental-results/v3.7/` |

## Pinned v3.7 Provenance

- **Measured producer:** `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` (`acgn-experiments.jar` SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`)
- **Headline numbers:** 5,249 / 19,212 correct distinct-AST student–oracle pairs at $d = 0$ (0 / 42,386 incorrect); 4,496 unique reference ASTs → 1,741 structural forms and 1,684 fixed-command components across 181 pools; 1,894,168 / 1,894,168 matched native ranking replays.
- **Full evidence & verifier:** [`docs/experimental-results/v3.7/README.md`](../docs/experimental-results/v3.7/README.md) · [`docs/experimental-results/v3.7/headline/five-stage-headlines.json`](../docs/experimental-results/v3.7/headline/five-stage-headlines.json)
