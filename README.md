# ACGN / CanDis

CanDis compares Alloy predicates using typed slotted e-graphs. It computes structural equivalence and repair distance, then replays the edits selected by its Fast Rewrite and Certificate-Integrated implementations. The Alloy4Fun evaluation measures agreement, reference rankings, and the effect of slot typing. A positive distance can still occur for semantically equivalent predicates. [Method and experiment guide](documentation/README.md)

<a id="run-the-experiments"></a>

## Run CanDis

On Linux with JDK 17, Python 3, Git and Bash, run the four core stages from the repository root.

```sh
./scripts/run_experiments_serial.sh
```

The default runner uses the measured v3.5 JAR from `b35202f2` and checks its SHA-256 before execution. The canonical pipeline is v42, with Fast distance v46 and Certified repair distance v31. Set `ACGN_PIPELINE=workspace` to test your source edits or `ACGN_PIPELINE=v3.4` to reproduce the previous release. [Runner options and dependencies](documentation/README.md) · [Five-stage study and exhaustive replay](docs/experimental-results/v3.5/README.md)

Select `ACGN_PIPELINE=v3.6-preview` to run the preview with dependent-binder alignment. Across 181 correct-reference pools, both preview engines reduced **4,496 distinct ASTs to 1,816 structural forms** (59.6% fewer). Adding verified fixed-command matches gave 1,743 command-scoped components. [v3.6-preview results](docs/experimental-results/v3.6-preview/README.md)

<a id="measured-results"></a>

## Measured results · v3.5

- **Student–oracle pairs.** Both engines found structural distance zero on 5,137 of 19,212 correct pairs with different syntax trees. All 42,386 incorrect pairs had positive distance. [Paired results](docs/experimental-results/v3.5/README.md#student-and-reference-results)
- **Repair ranking.** 1,894,168 of 1,894,168 student-to-reference comparisons had matching ordered native replays. Across 181 reference pools, the engines found 19,271 zero-distance pairs. Compared with v3.4, 60 scores changed across 6 submissions. [Replay census](docs/experimental-results/v3.5/README.md#native-replay) · [Ranking changes](docs/experimental-results/v3.5/ranking-changes/README.md)
- **Synthetic runtime.** With 300 seconds per predicate, typed slots completed 530 of 540 and untyped slots completed 442. On the 442 predicates both finished, the ratio of untyped to typed medians was 23.13× for engine time and 4.88× end to end. [Timing results](docs/experimental-results/v3.5/README.md#slot-typing)

## Data, paper and verification

The 66,080 Alloy4Fun submissions across 17 exercises come from Ana Jovanovic and Allison Sullivan’s classified benchmark. Nuno Macedo, Alcino Cunha and Ana C. R. Paiva published the underlying Alloy4Fun datasets. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Input verification](docs/experimental-results/v3.5/inputs/corpus-provenance.json)

- [v3.5 paper (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.5/paper-v3.5.pdf) · [Editable sources and build guide](paper/README.md)
- [Measured results and verification commands](docs/experimental-results/v3.5/README.md) · [Binder regression cases](docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)
- [Repository documentation](docs/README.md) · [Earlier results and development diary](docs/experiment-diary.md)
