# CanDis v3.6 paper

The manuscript *Typed Flexible-Arity Slotted E-Graphs: Soundness and an Alloy Case Study* reports the v3.6 Alloy4Fun study. Across 181 invariant pools, 4,496 AST-distinct correct references yielded 1,816 structural forms and 1,743 components under the fixed exercise commands. Fast Rewrite and Certificate-Integrated matched scores and ordered edits on all 1,894,168 enrolled student-to-reference comparisons. [Paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.6/paper-v3.6.pdf) · [Measured results](../docs/experimental-results/v3.6/README.md)

The working manuscript describes the v3.7 RexGen rule families in the background and Appendix C. The main evaluation uses v3.6. Appendix C reports the v3.7 counts on the same pools, with 1,741 structural forms and 1,684 command-scoped groups. The separate v3.7 results include the full rewrite inventory and the corresponding experiment. [RexGen coverage](../docs/rexgen-relational-rewrites.md) · [v3.7 release results](../docs/experimental-results/v3.7/README.md)

## Manuscript sources

- [Main paper](main_compressed.tex) includes the formal construction and Alloy evaluation.
- [Supplement](supplement.tex) contains the theorem mappings, detailed experiment tables, per-invariant figures, and reproduction identifiers.
- [Combined manuscript](full_draft.tex) builds the main paper and all appendices in a single PDF.
- [Measurement provenance](PROVENANCE_NOTE.md) identifies the sources, ledgers and figure checksums used in the paper.

The updated manuscript sources are on the repository's default branch. The original v3.6 tag identifies the released experiment, and the combined paper is a release asset. [Editable sources](main_compressed.tex) · [Original release snapshot](https://github.com/AlexandervonWu/ACGN/tree/v3.6)

## Build

From the repository root, run the following with Tectonic or TeX Live with `latexmk` installed.

```sh
sh paper/build.sh
```

This produces `paper/main_compressed.pdf`, `paper/supplement.pdf` and `paper/full_draft.pdf`. The build resolves cross-references between the paper and the standalone supplement.

The release PDF was built with Tectonic 0.17.0 and the original v3.6 release commit's timestamp. Use the v3.6 manuscript sources at commit `721f28bb` and the same timestamp to reproduce the released PDF bytes with that toolchain.

```sh
SOURCE_DATE_EPOCH=1796316197 sh paper/build.sh
```
