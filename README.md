# ACGN / CanDis

CanDis compares Alloy predicates and ranks possible repairs. Its Fast Rewrite and Certificate-Integrated implementations normalize each predicate and compute the edits between it and a reference. A distance of zero means the rewrite rules identify the two predicates. The repository also includes the original Alloy Code Generation Network (ACGN). [Published v3.4 results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md)

## Run the experiments

From the repository root on Linux, with Bash, JDK 17, Git, curl, Python 3, flock and GNU time installed, run

```bash
./scripts/run_experiments_serial.sh
```

The launcher prepares and verifies the measured v3.4 runtime on first use. It runs the student–oracle comparison, reference ranking, seven-arm ablation, and capability benchmark in sequence. Each run gets a fresh directory under `$XDG_STATE_HOME/acgn-experiments` (normally `~/.local/state/acgn-experiments`). The launcher prints the path to `experiment_results_summary.md`. Set `ACGN_RUN_ROOT` to choose a different output directory.

For a smaller run, use `LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh`. To test local source edits, select the workspace build. It uses the eight dependency JARs included in the checkout. [Implementation guide](documentation/README.md) · [Libraries and checksums](lib/README.md)

```bash
ACGN_PIPELINE=workspace ./scripts/run_experiments_serial.sh
```

<a id="measured-results"></a>

## Measured results · v3.4

- **Student–oracle comparisons.** Both implementations gave structural distance zero to 5,137 of 19,212 correct pairs with different syntax trees. These include all 2,228 pairs recognized by the original Slotted e-graph. All 42,386 incorrect pairs had positive distance. [Student–oracle results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md#natural-and-controlled-results)
- **Repair ranking.** The two implementations agreed on all 1,894,168 ordered native ranking replays. Across 181 pools of correct references, they found 19,271 structural zero-distance pairs. [Native replay report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md) · [Reference-pool counts](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/correct-pools.csv)
- **Synthetic runtime.** With 300 seconds per predicate, typed slots completed 530 of 540 predicates and untyped slots completed 442. On the 442 both completed, the ratio of untyped to typed median time was 25.57× for the engine and 4.89× end to end. [Synthetic timing summary](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md)

The published five-stage study also measured slot typing on the natural corpus and synthetic grid. [Measured source](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e) · [Results, measurements and checksums](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) · [Paper (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf)

## Dataset and attribution

The submissions come from Nuno Macedo, Alcino Cunha, and Ana C. R. Paiva’s *Alloy4Fun Dataset for 2022/23*. Ana Jovanovic and Allison Sullivan published the classified student–oracle pairs in *Right or Wrong – Understanding How Users Write Software Models in Alloy*. The 66,080 files used here match their `correct`, `over`, `under`, and `both` categories across all 17 exercise directories. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified benchmark](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification)

Earlier results, release notes, and assurance records are in the [experiment diary](docs/experiment-diary.md).
