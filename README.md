# ACGN / CanDis

**CanDis** (developed in the ACGN repository) canonicalizes Alloy 6 specifications into temporal trees of prenex normal forms backed by **typed flexible-arity slotted e-graphs** (`Seq`, `Bag`, and `Set` ports combined with typed open-term slot maps). It computes both structural equivalence under the resolved model and structural repair distance, while keeping the original **Alloy Code Generation Network (ACGN)** graph, generation, learning, and reward codebase intact.

> **Start here:**
> [CanDis v3.8.5](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.8.5) ·
> [Quick Start](#quick-start) ·
> [Replay repairs in v3.8.1](#replay-repairs-in-v381) ·
> [Whole-predicate rules in v3.8](#predicate-normalization-in-v38) ·
> [Measured results](#v385-study) ·
> [Implementation Guide](documentation/README.md) ·
> [v3.8 review](docs/predicate-rules/residual-review.md)

---

## Replay repairs in v3.8.1

The [repair guide](docs/replay-safety/README.md) separates changes to canonical forms from changes to printed Alloy and replay. Rebuild prepared forms from source when comparing versions. The serial runner now defaults to [v3.8.5](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.8.5). Use `ACGN_PIPELINE=workspace` with that runner to evaluate this checkout.

The [additional-data audit](docs/replay-safety/Additional.md) retained all prior passes and recovered all three failed native replays. It reports the solver bounds, assisted verdicts and exclusions separately.

To compare each local predicate with its independently prepared Alloy expression, run the [source checker](docs/replay-safety/SourceReplay.md) from the checkout with Java 17. It writes one JSON record per input file. Check the individual results for counterexamples, unsupported inputs and vacuous contexts.

```sh
./scripts/run_source_replay.sh model.als > replay.jsonl
./scripts/check_replay_safety.sh
```

The second command also requires Lean. Checker retries record the original solver refusal. The [native producer repairs](docs/replay-safety/NativeDomainGuards.md) preserve binding types and proof locations before verification.

<a id="whats-new-in-v38"></a>

## Predicate normalization in v3.8

CanDis now gives equivalent predicates a shared canonical form in the context where their proof applies. The [whole-predicate catalog](docs/predicate-rules/README.md) covers 42 guarded rules, 501 variants across 58 families, 1,354 indexed equivalences, and five additional static laws. The reader excludes countermodel statements and checks each theorem’s premises. See the [rewrite specification](documentation/REWRITE_SYSTEM.md) for the underlying binder, container, and relational-algebra rules.

| Context | What the normalizer uses | Output |
| --- | --- | --- |
| Structural comparison | Resolved declarations, verified model facts, typed substitutions and retained roots | A structural key for each endpoint and a pairwise repair score |
| Fixed exercise command | Applicable facts, width, and scope, with a native Alloy replay of every proposed match | A shared command key when the proof applies |
| Retrieval | A query and references prepared independently, with no oracle-assisted query reduction | Fast and Certified scores for every eligible reference |
| Invariant pool | Transitive closure of structural edges, then the extra edges available in a common command | A stored representative and membership list for each class |

For example, four-bit signed arithmetic allows `#A > 0` to become `some A` when the carrier has at most seven atoms. A count of eight can wrap, so that step requires the bound. The [Lean audit and reader checks](docs/predicate-rules/README.md#check-the-proofs-and-readers) cover both the applicable case and a wider counterexample.

The [corrected classification](docs/predicate-rules/reclassification.md) moves 434 submissions with counterexamples out of the correct bin. Directional witnesses support 157 underconstrained, 135 overconstrained, and 142 mixed classifications. The [residual review](docs/predicate-rules/residual-review.md) distinguishes disagreements at wider scopes, other integer widths and later observation times. All Alloy source bytes are unchanged.

---

<a id="run-the-experiments"></a>
<a id="run-candis"></a>

## Quick Start

**Requirements (Linux):** Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`. Works on the first run even from a fresh blob-filtered clone (`git clone --filter=blob:none`).

```bash
# 1. Run the pinned v3.8.5 four-stage experiment suite (downloads & verifies measured JAR)
./scripts/run_experiments_serial.sh

# 2. Fast bounded smoke run (100 natural files, 2 pairs per capability family)
ACGN_PIPELINE=v3.8.5 LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh

# 3. Compile and test local workspace edits instead of the published v3.8.5 JAR
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

The default launcher verifies the measured **v3.8.5** JAR (SHA-256 `a2a50755c49c503a80dfc9f06ef81c576fd8a922090533440abf8dfd11c0baaa`, source `0b6e624f`, canonical pipeline v46, Fast v54, Certified v37, ablation rules v5, fixed-command comparison v2), caches the runtime under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`, and writes outputs to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`. Set `ACGN_PIPELINE` to `v3.8.4`, `v3.8.3`, `v3.8.2`, `v3.8`, `v3.7`, `v3.6`, `v3.6-preview`, `v3.5`, `v3.4`, or `workspace` to switch pipelines.

[Runner options and Java APIs](documentation/README.md) · [v3.8.5 runtime pin](scripts/pipelines/v3.8.5.env) · [Libraries and checksums](lib/README.md)

---

<a id="measured-results"></a>

## v3.8.5 study

The [five-stage experiment](docs/experimental-results/v3.8.5/README.md) used the same 66,080 files and budgets as v3.8.4. The [graph construction changes](docs/performance/GraphConstruction.md) preserved all paired distances and native replay records, reference forms, assignments, ties and rewards. All 1,080 synthetic trials completed. The full run took 2,000.25 s, down from 2,261.18 s. Both rankings used one 12 GiB JVM after the same memory check.

In [four matched pairs per task](docs/performance/GraphConstruction.md#candidate-and-directly-matched-results), elapsed time fell 12.0% for Fast, 28.5% for Certified and 8.9% for ranking. These comparisons exclude resource admission and result verification.

Both engines matched **all 18,778 correct pairs** and **none of the 42,820 incorrect pairs** after excluding 4,482 identical ASTs. Of the reclassified submissions, 303 receive a command-scoped zero despite a counterexample at another scope, integer width or trace state. The rules were developed on these models.

The [reference audit](docs/experimental-results/v3.8.5/comparison-reduction/summary.json) compares grouping by proof with grouping by independently prepared digest. All 4,323 references can be grouped within 181 pools using 4,142 oracle links. Grouping by digest preserves all 1,849,678 measured ranking scores with 94.19% fewer scalar evaluations. Keeping one representative per proof-connected pool raises 12,695 nearest scores.

The [paper](paper/README.md) uses the new measured timings and scores. The [four-tier and transfer experiments](docs/experimental-results/v3.8-discovery/README.md) and [ordered witness replay for every ranked pair](docs/experimental-results/v3.8/README.md) use v3.8. The new run verified ordered witnesses for all 61,598 student–oracle pairs. The public end-to-end certificate gate remains blocked. Native diagnostic agreement and Lean proofs of individual laws have separate scopes.

## Verification Commands

The [portable evidence guide](docs/portable-evidence.md) explains relative run paths, historical checksums and Git LFS archives.

The v3.8 source digest includes test fixtures under `src/`. Use a full Git checkout to verify that exact revision alongside current tests. The [release archives](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.8) support a separate offline recount without Git.

```bash
# Recount the current study and verify its paper tables with Python 3.12
bash scripts/verify_v385_release.sh

# Check the archived v3.8 study separately
bash scripts/verify_v38_release.sh

# Rebuild the predicate rules with Lean 4.36.0 and exercise the corpus reader
bash scripts/predicate_rules/check.sh --development

# Run the Lean 4.35.0 rewrite-catalog checks and the bounded Java tests
bash scripts/run_rewrite_rule_lean_checks.sh && bash scripts/run_bounded_ci_java_tests.sh

# Exercise the pinned v3.8.5 serial runner regression
python3 -B scripts/test_serial_runner.py "$(mktemp -d)/run"

# Build the manuscript PDFs (requires Tectonic or TeX Live)
sh paper/build.sh
```

---

## Repository Map

| Path | Contents |
| --- | --- |
| [`src/is/fivefivefive/CanDis/`](src/is/fivefivefive/CanDis/) | Fast Rewrite IR, Certificate-Integrated IR, typed slotted e-graphs, RexGen relational rules (`RexGen*Rules.java`, `RelationalAlgebraRules.java`), repair metric, backtranslator, ablation baselines, and benchmark runners |
| [`src/is/fivefivefive/ACGN/`](src/is/fivefivefive/ACGN/) | Original ACGN multigraph, generation, learning, and instance-pool reward codebase |
| [`paper-claims/formal/`](paper-claims/formal/) | Core Lean formalization of typed flexible-arity slotted e-graphs (146 audited units in `TypedSlottedEGraphsPaper/`, standard foundational axioms only) |
| [`docs/section3-repair-audit/formal/`](docs/section3-repair-audit/formal/) | Lean 4.35.0 modules for RexGen relational algebra (`RelationalAlgebra.lean`, `RelativeRelation.lean`, `RexGenClosure.lean`, `RexGenJoins.lean`, `RexGenSets.lean`), source rewrites, command-scoped rules, and binder/replay models |
| [`certificate-verifier/`](certificate-verifier/README.md) | Standalone certificate verifier for support contraction, collisions, symmetries, rebuilding, and container laws |
| [`paper/`](paper/README.md) | Editable v3.8.5 LaTeX manuscript, supplement, tables, figures, build script, and [provenance note](paper/PROVENANCE_NOTE.md) |
| [`documentation/`](documentation/README.md) | [Implementation & runner guide](documentation/README.md) and [rewrite-system specification](documentation/REWRITE_SYSTEM.md) |
| [`docs/`](docs/README.md) | [Documentation index](docs/README.md), [v3.8.5 results](docs/experimental-results/v3.8.5/README.md), [RexGen rewrites](docs/rexgen-relational-rewrites.md), [proven command-scoped rules](docs/proven-rewrite-rules.md), and [experiment diary](docs/experiment-diary.md) |
| [`classified-data/`](classified-data/) | 66,080 classified Alloy4Fun student–oracle files across 17 exercises and 181 invariant pools |
| [`lib/`](lib/README.md) | Eight pinned runtime and compilation dependency JARs with SHA-256 digests |
| [`scripts/`](scripts/) | Pinned serial runner, measured runtime preparation, Lean/Java CI suites, and command-scoped rule CLI |

---

## Paper, Datasets & Citations

- [v3.8.5 paper PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8.5/paper-v3.8.5.pdf) · [Revised manuscript and build guide](paper/README.md) · [Paper provenance note](paper/PROVENANCE_NOTE.md) · [Original v3.8 release PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/paper-v3.8.pdf)
- **Relational-algebra theory:** Kaiyuan Wang, Allison Sullivan, Manos Koukoutos, Darko Marinov, and Sarfraz Khurshid, *Systematic Generation of Non-Equivalent Expressions for Relational Algebra* (ABZ 2018, LNCS 10817, pp. 105–120). [Published chapter](https://doi.org/10.1007/978-3-319-91271-4_8) · [Rule-by-rule CanDis mapping](docs/rexgen-relational-rewrites.md)
- **Alloy4Fun corpus & novice classifications:** 66,080 submissions across 17 exercises from Ana Jovanovic and Allison Sullivan (*Right or Wrong – Understanding How Users Write Software Models in Alloy*, SEFM 2024), built on Nuno Macedo, Alcino Cunha, and Ana C. R. Paiva's *Alloy4Fun Dataset for 2022/23*. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Dataset provenance](docs/experimental-results/v3.5/inputs/corpus-provenance.json) · [v3.7 corpus receipt](docs/experimental-results/v3.7/headline/run-receipt.json)
- **Navigation:** [Documentation index](docs/README.md) · [v3.8 release results](docs/experimental-results/v3.8/README.md) · [Binder regression cases](docs/distance-parity-20261107/BINDER_MULTIPLICITY.md) · [Experiment diary](docs/experiment-diary.md)
