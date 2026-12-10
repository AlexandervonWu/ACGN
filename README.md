# ACGN / CanDis

**ACGN / CanDis** is a research codebase for Alloy specification canonicalization, structural equivalence analysis, and repair-distance ranking. Its evaluation stack, **CanDis**, translates Alloy predicates into temporal trees of prenex normal forms backed by **typed flexible-arity slotted e-graphs** (combining `Seq`, `Bag`, and `Set` container ports with typed open-term slot maps). The repository also retains the original **Alloy Code Generation Network (ACGN)** graph, generation, learning, and instance-pool reward implementation.

CanDis separates three distinct layers:

1. **Structural canonical equality ($d = 0$)** under a documented, intentionally incomplete rewrite theory co-maintained across **Fast Rewrite IR** and **Certificate-Integrated IR**—including four RexGen-generalized relational algebra families, state-relative and actual-value membership guards, and projected join-column support. A positive distance can still occur for semantically equivalent predicates.
2. **Repair distance ($d > 0$)** over a normalized repair projection combining ordered temporal tree distance, exact type-compatible binder-orbit matching, and carrier-appropriate matrix matching, with ordered native replay across both implementations.
3. **Command-scoped rules and bounded Alloy checks**, evaluated separately under each exercise's fixed Alloy command and scope bounds so command-dependent equivalences never merge unconditional structural keys.

[Method and implementation guide](documentation/README.md) · [Full v3.7 results and verification](docs/experimental-results/v3.7/README.md) · [Rewrite catalog beyond alpha and ACI](docs/experimental-results/v3.7/canonicalization-rewrites.md)

<a id="run-the-experiments"></a>
<a id="run-candis"></a>

## Run CanDis

On Linux with Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`, run the four core stages from the repository root. The same command works on the first run from a fresh `git clone --filter=blob:none` of the default branch:

```bash
./scripts/run_experiments_serial.sh
```

The default runner downloads the measured **v3.7** JAR (SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`), verifies its checksum, and caches the matching source snapshot (`91d2e4dc`), libraries, and stage scripts under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`. It uses canonical pipeline v45, Fast metric v53, Certified metric v36, and shared ablation rules v4. Outputs write to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`, printing the path to `experiment_results_summary.md`.

For a bounded smoke run or to test local workspace edits (or select an earlier release such as `v3.6`, `v3.5`, or `v3.4`):

```bash
ACGN_PIPELINE=v3.7 LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

[Runner options and Java APIs](documentation/README.md) · [v3.7 runtime pin](scripts/pipelines/v3.7.env) · [Libraries and checksums](lib/README.md)

<a id="measured-results"></a>

## Measured results · v3.7

- **Student–oracle pairs.** Both implementations assigned structural distance zero to **5,249 of 19,212** correct AST-distinct pairs (27.32%, +112 over v3.6, retaining all 2,228 original Slotted zeros and all 5,137 v3.6 zeros), assigned zero to none of the 42,386 incorrect submissions, and matched ordered native replays on all 61,598 eligible pairs. Verified fixed-command rules recognized 256 additional correct pairs at positive structural distance. [Paired results](docs/experimental-results/v3.7/README.md#natural-corpus)
- **Canonical forms.** Across 181 correct-reference pools (132,032 within-pool pairs and 19,938 direct structural zeros, +667 over v3.6), **4,496 unique raw ASTs yielded 1,741 structural forms** (61.3% fewer, down from 1,816). Adding verified fixed-command matches reduced the count to **1,684 command-scoped components** (down from 1,743). [Pool counts](docs/experimental-results/v3.7/headline/correct-pools.csv) · [All 181 invariant pools vs. v3.6](docs/experimental-results/v3.7/comparison-v3.6/all-invariant-pools.csv)
- **Full ranking and exhaustive native replay.** Fast Rewrite and Certificate-Integrated agreed on every scalar score and ordered native repair across all **1,894,168/1,894,168** eligible student-to-reference comparisons over 42,386 incorrect submissions (1,867,495 flat action programs and 26,673 temporal block programs; zero disagreements, zero uncheckable pairs). Mean nearest-reference distance was 11.476 CanDis edits versus 12.267 raw-AST edits (25,061 versus 23,087 within radius 10). [Independent native recount](docs/experimental-results/v3.7/native/independent/summary.json) · [Ranking comparison with v3.6](docs/experimental-results/v3.7/comparison-v3.6/results.json)
- **Controlled capabilities and slot typing.** Both production engines recognized all **5,500/5,500** controlled transformations across 11 families (versus 3,628 for De Bruijn baselines). With a 300-second deadline per predicate, typed slots completed **530/540** synthetic predicates and untyped slots completed **442/540**; on the 442 jointly completed predicates, the untyped-to-typed median time ratio was **23.38×** for engine time and **4.23×** end to end. [Capability results](docs/experimental-results/v3.7/headline/capability-run.md) · [Synthetic timing summary](docs/experimental-results/v3.7/headline/synthetic/summary.md)
- **Generalized relational rewrites and Lean 4.35.0 proofs.** Four RexGen-inspired relational algebra families reference 66 distinct Lean declarations across 11 compiled modules (69 cataloged rewrite rows, 89 bounded Java test entry points), paired with state-relative universe and callable-actual membership guards and projected join-column support. [RexGen equations and counterexamples](docs/rexgen-relational-rewrites.md) · [Lean and Java traceability](docs/section3-repair-audit/rewrite-rule-traceability.tsv)

## Repository guide

| Path | Contents |
| --- | --- |
| [`src/is/fivefivefive/CanDis/`](src/is/fivefivefive/CanDis/) | Fast Rewrite IR, Certificate-Integrated IR, typed slotted e-graphs, RexGen relational rules, repair metric, backtranslator, ablation baselines, and benchmark runners |
| [`src/is/fivefivefive/ACGN/`](src/is/fivefivefive/ACGN/) | Original ACGN multigraph, generation, learning, and instance-pool reward implementation |
| [`paper-claims/formal/`](paper-claims/formal/) | Core Lean formalization of typed flexible-arity slotted e-graphs (146 audited units in `TypedSlottedEGraphsPaper/`, standard foundational axioms only) |
| [`docs/section3-repair-audit/formal/`](docs/section3-repair-audit/formal/) | Lean 4.35.0 source-rewrite, RexGen relational algebra, state-relative membership, command-scoped rule, and binder/replay models |
| [`certificate-verifier/`](certificate-verifier/README.md) | Independent certificate verifier for support contraction, collisions, symmetries, rebuilding, and container laws |
| [`paper/`](paper/README.md) | Editable v3.7 LaTeX manuscript, supplement, tables, figures, build script, and [provenance note](paper/PROVENANCE_NOTE.md) |
| [`documentation/`](documentation/README.md) | [Implementation guide](documentation/README.md) and [rewrite-system specification](documentation/REWRITE_SYSTEM.md) |
| [`docs/`](docs/README.md) | [Documentation index](docs/README.md), [v3.7 results](docs/experimental-results/v3.7/README.md), [RexGen rewrites](docs/rexgen-relational-rewrites.md), [proven command-scoped rules](docs/proven-rewrite-rules.md), and [experiment diary](docs/experiment-diary.md) |
| [`classified-data/`](classified-data/) | 66,080 classified Alloy4Fun student–oracle files across 17 exercises and 181 invariant pools |
| [`lib/`](lib/README.md) | Eight pinned runtime and compilation dependency JARs with SHA-256 digests |
| [`scripts/`](scripts/) | Pinned serial runner, measured runtime preparation, Lean/Java CI suites, and command-scoped rule CLI |

## Verification and reproducibility

- **Verify the full v3.7 evidence bundle (Python 3.11+):** `python3 -B docs/experimental-results/v3.7/verify.py --repo .`
- **Run Lean 4.35.0 rewrite checks and bounded Java suites:** `bash scripts/run_rewrite_rule_lean_checks.sh && bash scripts/run_bounded_ci_java_tests.sh`
- **Exercise the pinned v3.7 serial runner regression:** `python3 -B scripts/test_serial_runner.py "$(mktemp -d)/run"`
- **Build the manuscript PDFs (Tectonic or TeX Live):** `sh paper/build.sh`

## Data, paper and attribution

The 66,080 Alloy4Fun submissions across 17 exercises come from Ana Jovanovic and Allison Sullivan’s classified benchmark (*Right or Wrong – Understanding How Users Write Software Models in Alloy*). Nuno Macedo, Alcino Cunha, and Ana C. R. Paiva published the underlying *Alloy4Fun Dataset for 2022/23*. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Dataset provenance](docs/experimental-results/v3.5/inputs/corpus-provenance.json) · [v3.7 corpus receipt](docs/experimental-results/v3.7/headline/run-receipt.json)

- [v3.7 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf) · [Editable sources and build guide](paper/README.md) · [Paper provenance note](paper/PROVENANCE_NOTE.md)
- [v3.7 results, reproduction guide and verifier](docs/experimental-results/v3.7/README.md) · [Binder regression cases](docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)
- [Repository documentation index](docs/README.md) · [Earlier results and experiment diary](docs/experiment-diary.md)
