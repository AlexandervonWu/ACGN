# CanDis Implementation Guide

<a id="current-experimental-snapshot"></a>

Practical handbook for running **CanDis v3.7**, reading experiment outputs, calling the Java APIs, and developing or testing workspace changes.

> **Contents:**
> [1. Run Pinned v3.7](#run-the-pinned-v37-experiment) ·
> [2. Reading a Run Directory](#reading-a-run-directory) ·
> [3. Representation & Distance Architecture](#representation-and-distance-architecture) ·
> [4. Java APIs](#java-apis) ·
> [5. Building & Testing Local Edits](#building-and-testing-workspace-changes)

For the full v3.7 empirical findings, verifier, and reproduction script commands, see the [v3.7 release report](../docs/experimental-results/v3.7/README.md) and [step-by-step reproduction guide](../docs/experimental-results/v3.7/reproduction.md).

---

<a id="run-the-pinned-v37-experiment"></a>

## 1. Run the Pinned v3.7 Experiment

**Prerequisites (Linux):** Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`. Works out of the box on a fresh `git clone --filter=blob:none`.

```bash
# Full four-stage experiment suite against the published v3.7 JAR
./scripts/run_experiments_serial.sh

# Quick bounded smoke run (100 natural files, 2 pairs per capability family)
run_dir=$(mktemp -d)
ACGN_RUN_ROOT="$run_dir" LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

The launcher verifies the measured **v3.7** JAR (SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`), caches the matching sparse checkout, dependency JARs, and stage scripts from commit `91d2e4dc` under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`, and verifies all four pinned versions—canonical pipeline (`canonical-alloy-pipeline-v45-projected-support`), Fast metric (`typed-fast-distance-v53-local-target-block-order`), Certified metric (`certified-fast-rewrite-repair-distance-v36-projected-support`), and shared ablation rules (`canonical-equivalences-v4-current-universe`)—recording them alongside the producer commit and JAR SHA-256 in `experiment_results_summary.md`. Outputs default to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`.

### Configuration Overrides

| Variable | Default | Purpose |
| --- | --- | --- |
| `ACGN_RUN_ROOT` | fresh dir under `$XDG_STATE_HOME/acgn-experiments` | Output directory for all four stages and the run index |
| `ACGN_PIPELINE` | `v3.7` | Measured release (`v3.4`, `v3.5`, `v3.6-preview`, `v3.6`, `v3.7`) or `workspace` to compile local edits |
| `ACGN_EXPERIMENT_JAR` | cached v3.7 JAR | Run an explicit JAR with this checkout's `lib/*` |
| `LIMIT` | unset (full corpus) | Positive maximum number of natural files to process |
| `CAPABILITY_TARGET` | `500` | Pairs generated per capability family (11 families total) |
| `REWARD_POOL` | `100` | Instance-pool size for stages 1–2 (`0` disables solver rewards) |
| `THREADS` | min(logical CPUs, 16) | Worker thread count |
| `MAX_HEAP` | `8g` | JVM `-Xmx` heap cap (the published v3.7 natural study ran with `MAX_HEAP=6g`) |
| `DATASET` | `classified-data` | Path to a classified Alloy corpus |
| `SEED` | `55520260811` | PRNG seed for deterministic benchmark generation |

> **Full five-stage study + exhaustive native census:** Beyond the four-stage launcher above, the published v3.7 evidence bundle adds the matched natural slot-typing ablation (`1ac89768-633f-4162-8525-b7e50d81de69`), the 1,080-trial synthetic slot-typing grid (`759bc7e1-8127-4dd7-b628-e18824269029`), and the exhaustive native replay of all 1,894,168 ranked pairs (`02bd99f9-da49-4a68-9f2f-2f1c13bfd304`). Record host memory, workers, and heap (`6g` in the published study) when comparing wall times. [Full reproduction commands](../docs/experimental-results/v3.7/reproduction.md) · [Heap receipt](../docs/experimental-results/v3.7/verification/heap-incident.json)

References: [v3.7 runtime pin](../scripts/pipelines/v3.7.env) · [Serial launcher](../scripts/run_experiments_serial.sh) · [Runtime preparation](../scripts/prepare_measured_runtime.sh)

---

<a id="reading-a-run-directory"></a>

## 2. Reading a Run Directory

Paths below are relative to `ACGN_RUN_ROOT`. Start with `experiment_results_summary.md` at the root of the run directory, which links all four stages:

| Stage & Directory | Driver Class | Key Output Files | What It Measures |
| --- | --- | --- | --- |
| **1. Paired comparisons** (`distance_results/`) | `CanonicalBatchTest` | `diagnostic-operations-summary.md`, `diagnostic-operations-distances.json`, `parity-incident.json` (on mismatch) | Student vs. paired oracle across all eligible pairs with diagnostic native-operation replay (`--diagnostic-operations`) |
| **2. Full-reference ranking** (`alloy4fun-augmented/`) | `Alloy4FunAugmenter` | `summary.md`, `index.json`, `ast_identical_*.csv` | Deduplicates correct references across 181 invariant pools (4,315 student + 181 oracles = 4,496) and ranks every incorrect submission under both `legacyCanonicalRanking` (Fast) and `canonicalRanking` (Certified) |
| **3. Seven-arm natural ablation** (`egraph_ablation/`) | `EGraphAblationSuite` | `summary.md`, `comparison.json`, `minimum_distances.csv`, per-arm subdirs | Runs 5 internal baselines (`raw`, `raw+DB`, `java-egglog`, `java-egglog+DB`, `slotted`, sharing `canonical-equivalences-v4-current-universe`) + both CanDis paths in fresh JVMs |
| **4. Controlled capability suite** (`capability_benchmark/`) | `CapabilityBenchmark` | `REPORT.md`, `results.json`, `SOUNDNESS.md`, `arms/` | Evaluates all 7 arms across 11 generated transformation families with bounded Alloy soundness checks |

Published v3.7 stage reports:
[Paired](../docs/experimental-results/v3.7/headline/canonical-run.md) ·
[Ranking](../docs/experimental-results/v3.7/headline/augmenter-run.md) ·
[Seven-arm ablation](../docs/experimental-results/v3.7/headline/seven-arm-run.md) ·
[Capability](../docs/experimental-results/v3.7/headline/capability-run.md) ·
[Natural slot typing](../docs/experimental-results/v3.7/headline/slot-typing-run.md) ·
[Synthetic grid](../docs/experimental-results/v3.7/headline/synthetic/summary.md)

---

<a id="representation-and-distance-architecture"></a>

## 3. Representation and Distance Architecture

CanDis parses an Alloy predicate via the Alloy 6 / AlloyASG parser into a multigraph, partitions temporal operators into a tree of `NormalForm` phases, and normalizes each phase parent-first. Each `NormalForm` stores its temporal label, parameter and prenex `QuantiVar` bindings, saturated matrix e-graph, and child phases. `CanonicalBacktranslator` recovers readable Alloy text from normalized forms.

References: [`IRAgent.java`](../src/is/fivefivefive/CanDis/ir/IRAgent.java) · [`NormalForm.java`](../src/is/fivefivefive/CanDis/core/NormalForm.java) · [`CanonicalBacktranslator.java`](../src/is/fivefivefive/CanDis/CanonicalBacktranslator.java)

### Co-Maintained Implementations

| Implementation | Entry Classes | Role |
| --- | --- | --- |
| **Fast Rewrite IR** | `Canonical`, `CanonicalDistance` | High-throughput staged temporal, prenex, relational-algebra, and slotted normalization plus reference repair distance (`D = D_temporal + D_bindings + D_matrix`) |
| **Certificate-Integrated IR** | `CanonicalAlloyPipeline`, `QuotientRepairDistance` | Adapts normalized phases into typed flexible-arity slotted e-graphs (`Seq`, `Bag`, `Set`, `One` ports) with strict per-transition invariant checks, congruence rebuilding, and bounded finite-unfolding observation |

Representative tree-edit distance is exposed separately as a diagnostic baseline and is not the repair metric.

### Structural Equality, RexGen (ABZ '18) Rewrites, and Command-Scoped Rules

- **Unconditional structural equality ($d = 0$):** Certifies equality under the documented rewrite theory. In **v3.7**, the production theory adds four Lean 4.35.0-proved relational-algebra families (`R0-REL-035`–`R0-REL-038`) generalizing the static pruning equations and syntactic containment tests of **Wang et al. (ABZ 2018, RexGen)**—[DOI: 10.1007/978-3-319-91271-4_8](https://doi.org/10.1007/978-3-319-91271-4_8)—paired with state-relative universe guards, callable actual-argument guards, and projected join-column support. Within the unconditional pipeline, `R0-BIND-003` commutes `all` through `always` only when the domain is parser-authenticated as a static signature and all binding/phase guards hold.
- **Command-scoped rules:** Equivalences that depend on an exercise's specific Alloy command (integer bitwidth, carrier scope bounds, relation multiplicities) are checked separately through five fixed-command rule families (`classifier`, `fiber`, `role`, `mixedRole`, `difference`) verified against the recorded command without merging global e-graph keys.

References: [Rewrite-system specification](REWRITE_SYSTEM.md) · [RexGen ABZ '18 catalog & counterexamples](../docs/rexgen-relational-rewrites.md) · [Command-scoped rules & CLI](../docs/proven-rewrite-rules.md)

### Bindings and Container Laws

A `QuantiVar` records `(slot, source name, quantifier, cardinality, primitive carrier, disjointness class, binding path)`. Separate `disj` groups preserve distinct disjointness-class identifiers, while compatible adjacent binders within an exchangeable block permute at zero cost:

```alloy
all x, y: S | f[x, y]
all x, y: S | f[y, x]
```

Matrix operators attach explicit container carriers to their ports:

| Container Port | Algebraic Law | Zero-Cost Equivalence | Alloy Examples |
| --- | --- | --- | --- |
| **`Set`** | ACI | Flattens, reorders, deduplicates | Formula `and`/`or`, relational `+`/`&` |
| **`Bag`** | AC | Reorders while preserving multiplicity; flattening profile-gated | Integer `+`, `*` |
| **`Seq`** | A / positional | Preserves order; join `.` flattens only when interior operands have arity $\ge 2$ | Relational `.`, `->` ([JOIN tests](../src/is/fivefivefive/CanDis/CanonicalAlloyPipelineTest.java)) |

### Diagnostic Native Replay

In v3.7, Fast Rewrite and Certificate-Integrated produced matching scalar scores and ordered native edits on all **61,598 / 61,598** eligible student–oracle pairs and all **1,894,168 / 1,894,168** ranked student-to-reference pairs across 1,059 shards (1,867,495 flat action programs and 26,673 temporal block programs; 0 disagreements, 0 uncheckable). Reconstructing both original declaration orders and preferring the earliest eligible target block on local-binder ties resolved every witness ambiguity across the corpus. [Paired replay](../docs/experimental-results/v3.7/headline/canonical-run.md) · [Native recount](../docs/experimental-results/v3.7/native/independent/summary.json)

---

<a id="java-apis"></a>

## 4. Java APIs

Prepare each input `Multigraph` once and reuse it across comparisons:

```java
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;

var left = Canonical.prepare(leftGraph);
var right = Canonical.prepare(rightGraph);

// Fast Rewrite IR
int fastDistance = Canonical.distance(left, right);
var readableEdits = Canonical.edits(left, right);
int size = Canonical.canonicalFormSize(left);
var temporalView = Canonical.irTemporalFol(left);

// Certificate-Integrated IR
var leftTyped = CanonicalAlloyPipeline.prepare(left);
var rightTyped = CanonicalAlloyPipeline.prepare(right);
int certifiedDistance = CanonicalAlloyPipeline.distance(leftTyped, rightTyped);
```

For normalized `List<NormalForm>` inputs directly, use `CanonicalDistance.prepare` and `CanonicalDistance.distance`. For internal ablation engines, convert predicates via `AlloyAstTermAdapter.fromPredicate` and call `AblationEngine`:

```java
import is.fivefivefive.CanDis.core.egraph.AblationEngine;
import is.fivefivefive.CanDis.core.egraph.AlloyTerm;
import is.fivefivefive.CanDis.core.egraph.SlottedEGraph;

AlloyTerm a = AlloyTerm.atom("VAR", "a");
AlloyTerm b = AlloyTerm.atom("VAR", "b");
AlloyTerm formula = AlloyTerm.node("BF/AND", a, b);
AlloyTerm permuted = AlloyTerm.node("BF/AND", b, a);
AblationEngine.Result result = new SlottedEGraph().compare(formula, permuted);
```

To emit readable Alloy predicate text from normalized phases, call `CanonicalBacktranslator.predicate`.

References: [`Canonical.java`](../src/is/fivefivefive/CanDis/Canonical.java) · [`AlloyAstTermAdapter.java`](../src/is/fivefivefive/CanDis/adapter/AlloyAstTermAdapter.java) · [`AblationEngine.java`](../src/is/fivefivefive/CanDis/core/egraph/AblationEngine.java) · [`CanonicalBacktranslatorTest.java`](../src/is/fivefivefive/CanDis/CanonicalBacktranslatorTest.java)

---

<a id="building-and-testing-workspace-changes"></a>

## 5. Building and Testing Workspace Changes

Compile the entire `src/` tree under JDK 17 against `lib/*` and place `$build_dir` ahead of `lib/*` on the classpath (for deterministic JAR builds with overlapping package names, follow the explicit library order in the [v3.7 reproduction guide](../docs/experimental-results/v3.7/reproduction.md#build-the-measured-jar)):

```bash
python3 scripts/restore_java_artifacts.py
build_dir=$(mktemp -d)
find src -name '*.java' -type f | sort > "$build_dir/sources.txt"
javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$build_dir" @"$build_dir/sources.txt"
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.DependencyCompatibilityTest
```

### Local Smoke Runs & Direct Paired Invocation

```bash
# Four-stage workspace smoke run
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh

# Direct paired run with diagnostic native replay (omit --diagnostic-operations for strict mode)
batch_dir=$(mktemp -d)
java -cp "$build_dir:lib/*" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data "$batch_dir" --limit 2 --threads 2 --skip-rewards --diagnostic-operations
```

### Verification & CI Regression Commands

```bash
# Cold-cache serial runner check against the live v3.7 release JAR
test_dir=$(mktemp -d)
XDG_CACHE_HOME="$test_dir/cache" python3 -B scripts/test_serial_runner.py "$test_dir/run"

# Lean 4.35.0 rewrite catalog checks (11 modules, 66 decls) and all 89 bounded Java tests
bash scripts/run_rewrite_rule_lean_checks.sh
bash scripts/run_bounded_ci_java_tests.sh

# Full v3.7 evidence bundle verification (Python 3.11+)
python3 -B docs/experimental-results/v3.7/verify.py --repo .

# Command-scoped rule controls and Lean checks
bash scripts/proven-rules/test.sh
```

CI exercises the default runner from a fresh depth-one blob-filtered checkout with an empty cache (`cold-filtered-runner`), checks archived and v3.7 manifests (`manifest-contracts`), and verifies the full v3.7 evidence bundle (`v37-release-evidence`). [CI workflow](../.github/workflows/bounded-ci.yml)

[Libraries and checksums](../lib/README.md) · [Serial regression assertions](../scripts/test_serial_runner.py) · [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md)
