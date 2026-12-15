# Certified equivalence discovery in CanDis v3.8

*Typed Flexible-Arity Slotted E-Graphs for Certified Equivalence Discovery in Alloy* pairs compositional canonicalization with a [discovery and refutation loop](discovery_compressed.tex). The [new measurements](../docs/experimental-results/v3.8-discovery/README.md) separate four rule tiers, count cross-exercise reuse and test what happens when the index loses the examples from each exercise. The [v3.8 release PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/paper-v3.8.pdf) contains the combined manuscript and supplement built from this revision.

The [comparison replay](../docs/experimental-results/v3.8/comparison-reduction/README.md) distinguishes grouping equivalent solutions from ranking repairs. Independent preparation compresses 4,323 reference ASTs into 383 digests across 181 pools. Reusing one score per query and digest preserves all 1,849,678 measured scores. Selecting one member of each proof-connected pool raises 12,760 minima. See the [provenance note](PROVENANCE_NOTE.md) for source records.

## Build the PDFs

From the repository root, use [Tectonic](https://tectonic-typesetting.github.io/) or TeX Live with `latexmk`.

```sh
SOURCE_DATE_EPOCH=1797292800 sh paper/build.sh
```

The release uses Tectonic 0.17.0 and the fixed build timestamp above. The script runs each TeX pass in a separate process to avoid an intermittent crash after BibTeX.

The build creates the main paper (`paper/main_compressed.pdf`), the supplement (`paper/supplement.pdf`), and their combined version (`paper/full_draft.pdf`). It runs the main document twice to resolve cross-references to the supplement. The checked-in tables and plots are sufficient for this build.

## Check the data

Run the following in a full checkout of this revision with Python 3.12 and Matplotlib 3.10.9. The release verifier uses the original producer and checks the archived results separately from the new measurements. The figure checks compare rendered PDF bytes and depend on the plotting library and fonts.

```sh
study=docs/experimental-results/v3.8/headline
bash scripts/verify_v38_release.sh
discovery=docs/experimental-results/v3.8-discovery
for program in tiers reuse premises transfer; do
  python3 -B "$discovery/$program.py" --check || exit 1
done
python3 -B paper/tables/render_study.py "$study" --check
python3 -B paper/tables/render_evaluation.py "$study" --check
python3 -B paper/figures/plot_study.py "$study" --check
```

To refresh the generated tables, manuscript quantities, and reference plots, omit `--check` from the three rendering commands. The three synthetic plots come directly from the study's [plot directory](../docs/experimental-results/v3.8/headline/synthetic/plots/).
