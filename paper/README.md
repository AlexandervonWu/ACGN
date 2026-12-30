# Certified equivalence discovery in CanDis v3.8.5

[*Typed Flexible-Arity Slotted E-Graphs for Certified Equivalence Discovery in Alloy*](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8.5/paper-v3.8.5.pdf) presents a [discovery and refutation loop](discovery_compressed.tex) and evaluates it on the corrected Alloy corpus. The [v3.8.5 study](../docs/experimental-results/v3.8.5/headline/five-stage-headlines.json) checks ordered repair witnesses for 61,598 student–oracle pairs and compares Fast and Certified scores for 1,849,678 eligible ranking pairs.

The [score analysis](../docs/experimental-results/v3.8.5/comparison-reduction/summary.json) groups 4,323 reference ASTs by 383 independently computed digests. On this corpus, one evaluation per query and digest would reproduce all ranking scores with 107,491 evaluations. Keeping one representative per proof-connected pool raises the nearest score for 12,695 of 42,820 queries.

On the [61,598 natural pairs](tables/tab_runtime.tex), Fast took 38.64 seconds and Certified took 180.62 seconds. The [five stages](../docs/experimental-results/v3.8.5/load.json) took 2,000.248 seconds, down from 2,261.177 in v3.8.4. Separate [paired trials](../docs/performance/GraphConstruction.md) found that JVM elapsed time fell by 12.0% for Fast, 28.5% for Certified and 8.9% for ranking.

On the [synthetic grid](figures/engine-time-grid.pdf) both arms completed all 540 predicates. The ratio of median untyped time to median typed time was 2.72 for the engine and 1.01 for the whole process. The [v3.8.4 controls](../docs/performance/SlotReuse.md#measured-effect) compare the cost of visiting the same assignments with and without reuse.

The [provenance note](PROVENANCE_NOTE.md) separates these measurements from the v3.8 rule tiers, transfer experiments and exhaustive replay of ordered ranking witnesses.

## Build the PDFs

Run all commands from the repository root. The checked-in tables and figures suffice for the build. Use Tectonic 0.17.0 for the release build. The script also supports TeX Live with `latexmk`.

```sh
SOURCE_DATE_EPOCH=1797292800 sh paper/build.sh
```

The script resolves cross-references between the manuscript and supplement and produces `paper/main_compressed.pdf`, `paper/supplement.pdf` and the combined `paper/full_draft.pdf`.

## Check the published data

Use a full checkout with Python 3.12 and GNU `sha256sum`. The [release verifier](../scripts/verify_v385_release.sh) checks the portable study, runtime pins, comparison with v3.8.4, controls, rule use, score reuse and generated tables. The figure check compares PDF bytes and requires Matplotlib 3.10.9 with the bundled DejaVu Sans fonts.

```sh
set -e
study=docs/experimental-results/v3.8.5/headline
bash scripts/verify_v385_release.sh
python3 -B paper/figures/plot_study.py "$study" --check
```

For a fresh replay of the reference and temporal controls, use the [Java 17 instructions](../docs/experimental-results/v3.8.5/README.md) with the measured JAR.

Check the historical v3.8 evidence separately. The archived verifier needs the full Git history.

```sh
set -e
bash scripts/verify_v38_release.sh
for program in tiers reuse premises transfer; do
  python3 -B "docs/experimental-results/v3.8-discovery/$program.py" --check
done
```

## Regenerate the manuscript data

These commands use the published ledgers. The first checks the comparison and rule-use summary. The renderers refresh the tables, in-text quantities and reference figures, then render the engine and wall-time grids and copy the three verified [synthetic plots](../docs/experimental-results/v3.8.5/headline/synthetic/plots/). Run the PDF build again after regeneration.

```sh
set -e
study=docs/experimental-results/v3.8.5/headline
python3 -B paper/tables/study_reuse.py "$study" --check
python3 -B paper/tables/render_study.py "$study"
python3 -B paper/tables/render_evaluation.py "$study"
python3 -B paper/figures/plot_study.py "$study"
```
