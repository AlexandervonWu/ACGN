# ACGN / CanDis

**CanDis** (developed in the ACGN repository) canonicalizes Alloy 6 specifications into temporal trees of prenex normal forms backed by **typed flexible-arity slotted e-graphs** (`Seq`, `Bag`, and `Set` ports combined with typed open-term slot maps). It computes both unconditional structural equivalence and structural repair distance, while keeping the original **Alloy Code Generation Network (ACGN)** graph, generation, learning, and reward codebase intact.

> **Start here:**
> [Quick Start](#run-candis) ·
> [What's New in v3.7 (ABZ '18 Relational Algebra)](#whats-new-in-v37) ·
> [Headline Results](#measured-results) ·
> [Implementation Guide](documentation/README.md) ·
> [v3.7 Release Evidence](docs/experimental-results/v3.7/README.md) ·
> [Paper PDF](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf)

---

## How CanDis Separates Equivalence and Repair

CanDis deliberately separates three layers so that command-specific facts never pollute global canonical keys:

| Layer | Question Answered | Mechanism | Assurance Boundary |
| --- | --- | --- | --- |
| **1. Structural equality ($d = 0$)** | Do two predicates normalize to the same canonical form unconditionally? | Staged temporal, prenex, relational-algebra, and slotted e-graph normalization, co-maintained in **Fast Rewrite IR** and **Certificate-Integrated IR** | Intentionally incomplete; $d = 0$ certifies equality under the documented rewrite theory, while $d > 0$ can still hold for semantically equivalent predicates |
| **2. Repair distance ($d > 0$)** | How many structural edits separate an incorrect predicate from a correct reference? | Normalized repair projection combining ordered temporal tree DP, exact type-compatible binder-orbit matching, and carrier-appropriate matrix matching | Exact scalar and ordered native-edit agreement across all 61,598 paired and 1,894,168 ranked Alloy4Fun comparisons |
| **3. Command-scoped checks** | Are two structurally distinct predicates equivalent under a specific exercise command? | Five fixed-command rule families (`classifier`, `fiber`, `role`, `mixedRole`, `difference`) verified per exercise bounds/bitwidth with bounded Alloy SAT checks | Scoped strictly to that exercise's command; never merges global e-graph nodes |

---

<a id="whats-new-in-v37"></a>

## What's New in v3.7: Relational Algebra from RexGen (ABZ '18)

The core theoretical and empirical advance of **v3.7 over v3.6** is lifting the static relational-algebra pruning rules and syntactic containment tests of **Wang et al. (ABZ 2018, RexGen)**—*Systematic Generation of Non-Equivalent Expressions for Relational Algebra*—into **Lean 4.35.0-proved, guarded rewrite rules** inside both normalization and e-class saturation (`R0-REL-035`–`R0-REL-038`).

Where RexGen used those equations to prune bottom-up expression generation and checked them empirically within bounded scopes on 12 models, CanDis generalizes them to arbitrary well-typed open Alloy terms, proves their soundness in Lean 4.35.0, and guards five places where Alloy's temporal and callable semantics refute naive syntactic rules:

1. **Converse of binary join** reverses operands: `~(r.s) = (~s).(~r)` (the same-order form has a Lean counterexample).
2. **Join–intersection factoring** (`A.(r & s) = A.r & A.s`) requires a unary `A` with at most one atom (shared join witness).
3. **State-relative universe support** guards `r.(*r) = ^r` and `A' in univ` against mutable signatures and primed relations whose endpoints leave the current state's universe.
4. **Actual-argument callable guards** prevent `one` formal parameters from implying nonemptiness or containment when Alloy passes `none` or a wider overlapping actual.
5. **Projected join-column support** preserves surviving column bounds across joins even when the opposite selector is an opaque expression.

### Incremental Corpus Impact (v3.6 → v3.7)

| Metric (Alloy4Fun, $n = 61{,}598$ distinct-AST pairs / 181 pools) | v3.6 | v3.7 | Delta |
| --- | ---: | ---: | ---: |
| Correct student–oracle structural zeros (`d = 0`) | 5,137 (26.74%) | **5,249 (27.32%)** | **+112** (0 lost) |
| Incorrect student–oracle false zeros | 0 / 42,386 | **0 / 42,386** | **0** |
| Within-pool direct reference structural zeros (132,032 pairs) | 19,271 | **19,938** | **+667** (0 lost) |
| Structural canonical forms (out of 4,496 unique correct ASTs) | 1,816 | **1,741** | **−75** (43/181 pools) |
| Fixed-command consolidated components | 1,743 | **1,684** | **−59** (26/181 pools) |
| Nearest-reference radius $\le 10$ coverage (42,386 incorrect) | 25,036 | **25,061** | **+25** |
| Lean 4.35.0 rewrite-register declarations / Java test entry points | — | **66 decls (11 modules) / 89 tests** | +5 new Lean modules |

Deep dive: [RexGen ABZ '18 equations, table coverage, and counterexamples](docs/rexgen-relational-rewrites.md) · [All 181 invariant pools (v3.6 vs. v3.7)](docs/experimental-results/v3.7/comparison-v3.6/all-invariant-pools.csv) · [Full rewrite catalog](docs/experimental-results/v3.7/canonicalization-rewrites.md)

---

<a id="run-the-experiments"></a>
<a id="run-candis"></a>

## Quick Start

**Requirements (Linux):** Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`. Works on the first run even from a fresh blob-filtered clone (`git clone --filter=blob:none`).

```bash
# 1. Run the pinned v3.7 four-stage experiment suite (downloads & verifies measured JAR)
./scripts/run_experiments_serial.sh

# 2. Fast bounded smoke run (100 natural files, 2 pairs per capability family)
ACGN_PIPELINE=v3.7 LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh

# 3. Compile and test local workspace edits instead of the published v3.7 JAR
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

The default launcher verifies the measured **v3.7** JAR (SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`, source `91d2e4dc`, canonical pipeline v45, Fast v53, Certified v36, ablation rules v4), caches the runtime under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`, and writes outputs to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`. Set `ACGN_PIPELINE` to `v3.6`, `v3.5`, `v3.4`, or `workspace` to switch pipelines.

[Runner options and Java APIs](documentation/README.md) · [v3.7 runtime pin](scripts/pipelines/v3.7.env) · [Libraries and checksums](lib/README.md)

---

<a id="measured-results"></a>

## Headline Results · v3.7

All measurements below come from the clean-tree build of `91d2e4dc` (`acgn-experiments.jar`, 5,337,932 B) evaluated on the 66,080 classified Alloy4Fun submissions (4,482 AST-identical paired files accounted for separately; 61,598 eligible distinct-AST pairs = 19,212 `CORRECT` + 42,386 incorrect).

| Benchmark | Key v3.7 Finding | Evidence |
| --- | --- | --- |
| **Student–oracle equivalence** | **5,249 / 19,212** correct pairs at $d = 0$ (27.32%; retains all 2,228 Slotted zeros, +3,021 more); **0 / 42,386** false merges; **256** additional correct pairs matched by fixed-command rules; 0 Alloy counterexamples across all 5,249 claims | [Paired report](docs/experimental-results/v3.7/headline/canonical-run.md) |
| **Correct-reference pools** | **4,496** unique raw ASTs across 181 pools (132,032 pairs) consolidated via **19,938** structural zeros into **1,741 structural forms** (−61.3%) and **1,684 fixed-command components** (105 Alloy-SAT counterexamples kept separate) | [Pool CSV](docs/experimental-results/v3.7/headline/correct-pools.csv) |
| **Nearest-reference ranking** | Mean nearest distance drops from **12.267** raw-AST edits to **11.476** CanDis edits; radius $\le 10$ coverage rises from **23,087** to **25,061** across 42,386 incorrect submissions | [Ranking report](docs/experimental-results/v3.7/headline/augmenter-run.md) |
| **Exhaustive native replay** | Fast Rewrite and Certificate-Integrated matched every scalar score and ordered native edit across all **61,598 / 61,598** paired and **1,894,168 / 1,894,168** ranked comparisons (1,867,495 flat + 26,673 temporal across 1,059 shards; 0 disagreements, 0 uncheckable) | [Native recount](docs/experimental-results/v3.7/native/independent/summary.json) |
| **Controlled capabilities** | Both CanDis paths recovered **5,500 / 5,500** generated transformations across 11 families (vs. 3,628 for De Bruijn baselines; 29 bounded Alloy checks, 0 failures) | [Capability report](docs/experimental-results/v3.7/headline/capability-run.md) |
| **Typed vs. untyped slots** | Synthetic grid (300 s deadline): typed completed **530 / 540** vs. **442 / 540** untyped (**450/450** vs. **362/450** for $M>1$), with **23.38×** engine-time and **4.23×** wall-time median ratios on the 442 jointly completed cases; natural-corpus engine CPU fell **45.3%** (20.033 s → 10.960 s) | [Synthetic summary](docs/experimental-results/v3.7/headline/synthetic/summary.md) · [Natural typing](docs/experimental-results/v3.7/headline/slot-typing-run.md) |
| **Runtime & certification cost** | 7-arm full-corpus ablation (16 workers, 6 GiB heap): Fast Rewrite finished in **27.820 s** (1,706.1 MiB RSS); Certificate-Integrated finished in **387.123 s** (6,787.7 MiB RSS; 13.9× wall, 4.0× RSS) | [Seven-arm report](docs/experimental-results/v3.7/headline/seven-arm-run.md) |

---

## Verification Commands

```bash
# Recount and verify the entire v3.7 evidence bundle (requires Python 3.11+)
python3 -B docs/experimental-results/v3.7/verify.py --repo .

# Run the Lean 4.35.0 rewrite-catalog checks and all 89 bounded Java tests
bash scripts/run_rewrite_rule_lean_checks.sh && bash scripts/run_bounded_ci_java_tests.sh

# Exercise the pinned v3.7 serial runner regression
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
| [`paper/`](paper/README.md) | Editable v3.7 LaTeX manuscript, supplement, tables, figures, build script, and [provenance note](paper/PROVENANCE_NOTE.md) |
| [`documentation/`](documentation/README.md) | [Implementation & runner guide](documentation/README.md) and [rewrite-system specification](documentation/REWRITE_SYSTEM.md) |
| [`docs/`](docs/README.md) | [Documentation index](docs/README.md), [v3.7 results](docs/experimental-results/v3.7/README.md), [RexGen rewrites](docs/rexgen-relational-rewrites.md), [proven command-scoped rules](docs/proven-rewrite-rules.md), and [experiment diary](docs/experiment-diary.md) |
| [`classified-data/`](classified-data/) | 66,080 classified Alloy4Fun student–oracle files across 17 exercises and 181 invariant pools |
| [`lib/`](lib/README.md) | Eight pinned runtime and compilation dependency JARs with SHA-256 digests |
| [`scripts/`](scripts/) | Pinned serial runner, measured runtime preparation, Lean/Java CI suites, and command-scoped rule CLI |

---

## Paper, Datasets & Citations

- **Manuscript:** [v3.7 paper and appendices (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.7/paper-v3.7.pdf) · [Editable sources and build guide](paper/README.md) · [Paper provenance note](paper/PROVENANCE_NOTE.md)
- **Relational-algebra theory (v3.7 diff over v3.6):** Kaiyuan Wang, Allison Sullivan, Manos Koukoutos, Darko Marinov, and Sarfraz Khurshid, *Systematic Generation of Non-Equivalent Expressions for Relational Algebra* (ABZ 2018, LNCS 10817, pp. 105–120). [Published chapter](https://doi.org/10.1007/978-3-319-91271-4_8) · [Rule-by-rule CanDis mapping](docs/rexgen-relational-rewrites.md)
- **Alloy4Fun corpus & novice classifications:** 66,080 submissions across 17 exercises from Ana Jovanovic and Allison Sullivan (*Right or Wrong – Understanding How Users Write Software Models in Alloy*, SEFM 2024), built on Nuno Macedo, Alcino Cunha, and Ana C. R. Paiva's *Alloy4Fun Dataset for 2022/23*. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Dataset provenance](docs/experimental-results/v3.5/inputs/corpus-provenance.json) · [v3.7 corpus receipt](docs/experimental-results/v3.7/headline/run-receipt.json)
- **Navigation:** [Documentation index](docs/README.md) · [v3.7 release results](docs/experimental-results/v3.7/README.md) · [Binder regression cases](docs/distance-parity-20261107/BINDER_MULTIPLICITY.md) · [Experiment diary](docs/experiment-diary.md)
