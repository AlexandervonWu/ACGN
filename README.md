# ACGN / CanDis

**ACGN / CanDis** is a research codebase for Alloy specification canonicalization, structural equivalence analysis, and repair-distance ranking. Its evaluation stack, **CanDis**, translates Alloy predicates into temporal trees of prenex normal forms backed by **typed flexible-arity slotted e-graphs** (combining `Seq`, `Bag`, and `Set` container ports with typed open-term slot maps). The repository also retains the original **Alloy Code Generation Network (ACGN)** graph, learning, and instance-pool reward implementation.

CanDis separates three distinct layers:

1. **Structural canonical equality ($d = 0$)** under a documented, intentionally incomplete rewrite theory (`Fast Rewrite IR` and `Certificate-Integrated IR`). A structural distance of zero means the implemented rewrite rules identify the two predicates; positive distance can still occur for semantically equivalent predicates.
2. **Repair distance ($d > 0$)** computed over a normalized repair projection—combining ordered temporal tree distance, exact type-compatible binder-orbit matching, and carrier-appropriate matrix matching—rather than tree edit distance on arbitrary canonical representatives.
3. **Command-scoped rules and bounded Alloy checks**, evaluated separately under the exercise's fixed Alloy command and scope bounds so command-dependent equivalences never pollute unconditional structural keys.

For the complete v3.4 empirical archive, checksums, and verifier, see the [published v3.4 results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) and [local v3.4 evidence index](docs/experimental-results/v3.4/README.md).

## Run the experiments

From the repository root on Linux, with Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time` installed, run:

```bash
./scripts/run_experiments_serial.sh
```

CanDis **v3.4** uses canonical pipeline **v42** (`canonical-alloy-pipeline-v42-guarded-image-membership`). The default launcher verifies and caches the measured JAR from `9fadcfbc` (SHA-256 `3a6d8a1c...46ddec`) under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`. It prints the loaded engine version at startup and records it in the run summary. It then runs the four core stages:

1. Student–oracle paired comparison (`CanonicalBatchTest` with diagnostic native-operation replay)
2. Full-reference repair ranking (`Alloy4FunAugmenter`)
3. Seven-arm natural-corpus ablation (`EGraphAblationSuite`)
4. Controlled 11-family capability benchmark (`CapabilityBenchmark`)

Each run writes to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments` and prints the path to `experiment_results_summary.md`. Set `ACGN_RUN_ROOT` to choose a different output directory.

For a quick bounded run:

```bash
LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

To build v42 from this checkout and test local source edits against the eight preserved dependency JARs in `lib/`, select the workspace build:

```bash
ACGN_PIPELINE=workspace ./scripts/run_experiments_serial.sh
```

See the [implementation guide](documentation/README.md) for all environment overrides, Java APIs, and manual build/test commands, and [libraries and checksums](lib/README.md) for the pinned dependency inventory.

<a id="measured-results"></a>

## Measured results · v3.4

- **Student–oracle comparisons.** Both implementations gave structural distance zero to 5,137 of 19,212 correct pairs with different syntax trees. These include all 2,228 pairs recognized by the original Slotted e-graph. All 42,386 incorrect pairs had positive distance. [Student–oracle results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md#natural-and-controlled-results)
- **Repair ranking.** The two implementations agreed on all 1,894,168 ordered native ranking replays. Across 181 pools of correct references, they found 19,271 structural zero-distance pairs. [Native replay report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md) · [Reference-pool counts](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/correct-pools.csv)
- **Synthetic runtime.** With 300 seconds per predicate, typed slots completed 530 of 540 predicates and untyped slots completed 442. On the 442 both completed, the ratio of untyped to typed median time was 25.57× for the engine and 4.89× end to end. [Synthetic timing summary](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md)

The published five-stage study also measured slot typing on the natural corpus and synthetic grid. [Measured source](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e) · [Results, measurements and checksums](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) · [Paper (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf)

## Repository guide

| Path | Contents |
| --- | --- |
| [`src/is/fivefivefive/CanDis/`](src/is/fivefivefive/CanDis/) | CanDis Fast Rewrite IR, Certificate-Integrated IR, typed slotted e-graphs, repair metric, backtranslator, ablation baselines, and benchmark runners |
| [`src/is/fivefivefive/ACGN/`](src/is/fivefivefive/ACGN/) | Original ACGN multigraph, generation, learning, and instance-pool reward implementation |
| [`paper-claims/formal/`](paper-claims/formal/) | Lean 4.33.0 formalization of typed flexible-arity slotted e-graphs (146 active mapped units, standard foundational axioms only) |
| [`certificate-verifier/`](certificate-verifier/README.md) | Independent certificate verifier for support contraction, collisions, symmetries, rebuilding, and container laws |
| [`paper/`](paper/README.md) | Editable v3.4 LaTeX manuscript, supplement, tables, figures, build script, and [provenance note](paper/PROVENANCE_NOTE.md) |
| [`documentation/`](documentation/README.md) | [Implementation guide](documentation/README.md) and [rewrite-system specification](documentation/REWRITE_SYSTEM.md) |
| [`docs/`](docs/README.md) | [Documentation index](docs/README.md), [proven command-scoped rules](docs/proven-rewrite-rules.md), [architecture](docs/three-layer-canonical-repair-architecture.md), and [experiment diary](docs/experiment-diary.md) |
| [`classified-data/`](classified-data/) | 66,080 classified Alloy4Fun student–oracle files across 17 exercises and 181 invariant pools |
| [`lib/`](lib/README.md) | Eight pinned runtime and compilation dependency JARs with SHA-256 digests |
| [`scripts/`](scripts/) | Pinned v3.4 serial runner, runtime preparation, headline validator, CI regressions, and command-scoped rule CLI |

## Verification and reproducibility

- **Headline-to-ledger consistency:** `python3 scripts/render_v34_headlines.py` checks that `docs/experimental-results/v3.4/headlines.json` matches its published SHA-256 and that the measured-results section above is synchronized.
- **Serial regression.** `python3 -B scripts/test_serial_v34.py "$(mktemp -d)/run"` checks a known ranking pair and both seven-arm studies with the measured v3.4 JAR and a fresh v42 workspace build.
- **Command-scoped rules:** `bash scripts/proven-rules.sh list` lists the fixed-command rule families and `bash scripts/proven-rules/test.sh` runs source controls and Lean verification checks.
- **Paper build:** `sh paper/build.sh` compiles `main_compressed.pdf`, `supplement.pdf`, and `full_draft.pdf` with Tectonic or TeX Live (`latexmk`).

## Dataset and attribution

The submissions come from Nuno Macedo, Alcino Cunha, and Ana C. R. Paiva’s *Alloy4Fun Dataset for 2022/23*. Ana Jovanovic and Allison Sullivan published the classified student–oracle pairs in *Right or Wrong – Understanding How Users Write Software Models in Alloy*. The 66,080 files used here match their `correct`, `over`, `under`, and `both` categories across all 17 exercise directories. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified benchmark](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification)

Earlier results, release notes, and assurance records are archived in the [experiment diary](docs/experiment-diary.md).
