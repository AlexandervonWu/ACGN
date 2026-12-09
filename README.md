# ACGN / CanDis

CanDis compares Alloy predicates using typed slotted e-graphs. It computes structural equivalence and repair distance, then replays the edits selected by its Fast Rewrite and Certificate-Integrated implementations. The Alloy4Fun evaluation measures agreement, reference rankings, and the effect of slot typing. A positive distance can still occur for semantically equivalent predicates. [Method and experiment guide](documentation/README.md)

<a id="run-the-experiments"></a>

## Run CanDis

On Linux with JDK 17, Python 3, Git and Bash, run the four core stages from the repository root. The same command works on the first run from a fresh `git clone --filter=blob:none` of the default branch.

```sh
./scripts/run_experiments_serial.sh
```

The default runner downloads the v3.6 JAR and verifies its SHA-256. It uses measured source `8361da8f`, canonical pipeline v42, Fast distance v49 and Certified distance v33. Set `ACGN_PIPELINE=workspace` to test local source changes, or select a published version such as `v3.5`. [Runner options](documentation/README.md) · [Five-stage experiment and full native replay](docs/experimental-results/v3.6/README.md)

<a id="measured-results"></a>

The v3.7 workspace adds Lean-checked relational rewrites from RexGen, including closure composition, product projection and guarded containment. [RexGen equations and side conditions](docs/rexgen-relational-rewrites.md) · [Full v3.7 results](docs/experimental-results/v3.7/README.md) · [All canonicalization rules beyond alpha and ACI](docs/experimental-results/v3.7/canonicalization-rewrites.md)

## Measured results · v3.6

- **Full ranking replay.** Fast and Certified matched scores and ordered native edits on **1,894,168/1,894,168** eligible student-to-reference comparisons across 42,386 submissions. Every comparison was checkable. [Replay evidence](docs/experimental-results/v3.6/README.md#native-replay)
- **Canonical forms.** Across 181 correct-reference pools, **4,496 distinct ASTs yielded 1,816 structural forms** (59.6% fewer). Adding verified fixed-command matches gave 1,743 command-scoped components. [Pool results](docs/experimental-results/v3.6/README.md#canonical-forms)
- **Student–oracle pairs.** All 61,598 eligible pairs had matching ordered replays. Both engines scored 5,137 of 19,212 correct pairs at zero and all 42,386 incorrect pairs above zero. [Paired results](docs/experimental-results/v3.6/README.md#five-stage-experiment)
- **Slot typing.** With a 300-second limit, typed slots completed 530 of 540 synthetic predicates and untyped slots completed 442. For the 442 both completed, the untyped-to-typed median time ratio was 24.21× for engine time and 4.98× end to end. [Timing results](docs/experimental-results/v3.6/README.md#five-stage-experiment)

## Data, paper and verification

The 66,080 Alloy4Fun submissions across 17 exercises come from Ana Jovanovic and Allison Sullivan’s classified benchmark. Nuno Macedo, Alcino Cunha and Ana C. R. Paiva published the underlying Alloy4Fun datasets. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Dataset provenance](docs/experimental-results/v3.5/inputs/corpus-provenance.json) · [Measured corpus checksum](docs/experimental-results/v3.6-preview/headline/run-receipt.json)

- [v3.6 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.6/paper-v3.6.pdf) · [Editable sources and build guide](paper/README.md) · [Paper data sources](paper/PROVENANCE_NOTE.md)
- [v3.6 results and verification commands](docs/experimental-results/v3.6/README.md) · [Binder regression cases](docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)
- [Repository documentation](docs/README.md) · [Earlier results and development diary](docs/experiment-diary.md)
