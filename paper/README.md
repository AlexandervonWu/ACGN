# CanDis v3.8 paper

[Combined PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/paper-v3.8.pdf) · [Study and verifier](../docs/experimental-results/v3.8/README.md) · [Data sources](PROVENANCE_NOTE.md)

*Typed Flexible-Arity Slotted E-Graphs: Soundness and a Rewrite Engine for Alloy* develops a formal model of open terms and a guarded rewrite engine. We ask how few comparisons suffice to group equivalent predicates, how often structural equality agrees with the corrected Alloy4Fun labels, and which groups preserve repair scores. The [comparison replay](../docs/experimental-results/v3.8/comparison-reduction/README.md) separates these questions. The [normalization appendix](appendix_v38.tex) explains which proofs apply to structural forms and which require the exercise command.

## Build the PDFs

From the repository root, use [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live with `latexmk`.

```sh
SOURCE_DATE_EPOCH=1797292800 sh paper/build.sh
```

The release uses Tectonic 0.17.0 and the fixed build timestamp above. The script runs each TeX pass in a separate process to avoid an intermittent crash after BibTeX.

The build creates the main paper (`paper/main_compressed.pdf`), the supplement (`paper/supplement.pdf`), and their combined version (`paper/full_draft.pdf`). It runs the main document twice to resolve cross-references to the supplement. The checked-in tables and plots are sufficient for this build.

## Check the data

Run the following from the root of the v3.8 tag or its extracted results and paper archives with Python 3.12 and Matplotlib 3.10.9. The figure checks compare rendered PDF bytes and depend on the plotting library and fonts.

```sh
study=docs/experimental-results/v3.8/headline
python3 -B docs/experimental-results/v3.8/verify.py --repo .
python3 -B paper/tables/render_study.py "$study" --check
python3 -B paper/tables/render_evaluation.py "$study" --check
python3 -B paper/figures/plot_study.py "$study" --check
```

To refresh the generated tables, manuscript quantities, and reference plots, omit `--check` from the three rendering commands. The three synthetic plots come directly from the study's [plot directory](../docs/experimental-results/v3.8/headline/synthetic/plots/).
