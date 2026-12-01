# CanDis Implementation Guide

<a id="current-experimental-snapshot"></a>

This guide covers the CanDis v3.5 experiment runner, output files and Java APIs. [Measured results](../README.md#measured-results) · [v3.5 evidence and verification](../docs/experimental-results/v3.5/README.md)

For the v3.6 preview, run `ACGN_PIPELINE=v3.6-preview ./scripts/run_experiments_serial.sh`. This selects the measured v42 canonical pipeline, v49 Fast metric and v33 Certified metric. The preview report includes instructions for reproducing the five-stage study and checking its evidence. [v3.6-preview experiment](../docs/experimental-results/v3.6-preview/README.md)

## Run the pinned v3.5 experiment

From the repository root on Linux (requiring Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`), run:

```bash
./scripts/run_experiments_serial.sh
```

The launcher caches the measured v3.5 JAR (SHA-256 `039197415999c9265a818c9311e72adf9b1bfd98881fe8f62c3588f4438341e8`) and the matching source snapshot, dependencies and stage scripts from `b35202f2`. Each run records the canonical pipeline (v42), Fast metric (v46), Certified metric (v31), commit and JAR digest in `experiment_results_summary.md`. Outputs go under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments` by default.

References: [Serial launcher](../scripts/run_experiments_serial.sh) · [Runtime preparation](../scripts/prepare_measured_runtime.sh)

### Bounded runs and configuration overrides

For a fast smoke run, bound both the natural-corpus file limit and the generated pairs per capability family:

```bash
run_dir=$(mktemp -d)
ACGN_RUN_ROOT="$run_dir" LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

Common environment overrides:

| Variable | Default | Purpose |
| --- | --- | --- |
| `ACGN_RUN_ROOT` | fresh dir under `$XDG_STATE_HOME/acgn-experiments` | Output directory for all four stages and the run index |
| `ACGN_PIPELINE` | `v3.5` | Select a measured release (`v3.4`, `v3.5` or `v3.6-preview`) or `workspace` to test local source edits |
| `ACGN_EXPERIMENT_JAR` | cached v3.5 JAR | Run an explicit JAR with this checkout's `lib/*` |
| `LIMIT` | unset (full corpus) | Positive maximum number of natural files to process |
| `CAPABILITY_TARGET` | `500` | Pairs generated per capability family (11 families total) |
| `REWARD_POOL` | `100` | Instance-pool size for stages 1–2 (`0` disables solver rewards) |
| `THREADS` | min(logical CPUs, 16) | Worker thread count |
| `MAX_HEAP` | `8g` | JVM `-Xmx` heap cap |
| `DATASET` | `classified-data` | Path to a classified Alloy corpus |
| `SEED` | `55520260811` | PRNG seed for deterministic benchmark generation |

Both five-stage studies include the natural slot-typing ablation and 1,080 timed synthetic trials. The v3.5 release also includes a separate native census of all 1,894,168 ranked pairs. [v3.5 study commands](../docs/experimental-results/v3.5/headline/planned-commands.txt) · [v3.5 native replay](../docs/experimental-results/v3.5/README.md#native-replay) · [v3.6-preview coverage](../docs/experimental-results/v3.6-preview/README.md)

## Reading a Run Directory

Paths below are relative to `ACGN_RUN_ROOT`. The top-level `experiment_results_summary.md` records the selected pipeline, JAR SHA-256, dataset, settings, and links to all four stage summaries:

1. **Paired student–oracle comparison (`distance_results/`).** `CanonicalBatchTest` evaluates each student predicate against its paired oracle with diagnostic native-operation replay enabled (`--diagnostic-operations`). Inspect `diagnostic-operations-summary.md` for aggregate counts/distances and `diagnostic-operations-distances.json` for per-pair records and replay status. Any replay disagreement stops the stage and writes `parity-incident.json`.
2. **Full-reference repair ranking (`alloy4fun-augmented/`).** `Alloy4FunAugmenter` groups submissions by exercise and invariant (181 pools), deduplicates correct references by raw AST (4,315 student references + 181 oracles = 4,496 references), and ranks every incorrect submission against all eligible references in its pool. Inspect `summary.md` and `index.json`. Paired and cross-file raw-AST identities are recorded separately in `ast_identical_predicate_pairs.csv` and `ast_identical_cross_file_comparisons.csv`. Ranking entries expose `legacyCanonicalRanking` (Fast Rewrite IR) and `canonicalRanking` (Certificate-Integrated IR).
3. **Seven-arm natural ablation (`egraph_ablation/`).** `EGraphAblationSuite` runs each arm in a fresh JVM process on the same corpus: five baselines (`raw-egraph`, `raw-egraph-debruijn`, `java-egglog`, `java-egglog-debruijn`, `slotted-egraph`) and the two CanDis paths (`canonical` and `typed-slotted-port-egraph`). Start with `summary.md`, `comparison.json`, and `minimum_distances.csv`; per-arm subdirectories store pair-level outputs and `manifest.json`.
4. **Controlled capability benchmark (`capability_benchmark/`).** Generates 11 transformation families embedded in Alloy models (`metadata.json`, `pair_results.csv`, `SOUNDNESS.md`) and evaluates all seven arms (`arms/`). Read `REPORT.md` and `results.json` for recovery rates by family and arm.

Reports from the v3.5 run
[Paired comparisons](../docs/experimental-results/v3.5/headline/canonical-run.md) ·
[Reference ranking](../docs/experimental-results/v3.5/headline/augmenter-run.md) ·
[Natural ablation](../docs/experimental-results/v3.5/headline/seven-arm-run.md) ·
[Controlled capability](../docs/experimental-results/v3.5/headline/capability-run.md) ·
[Natural slot typing](../docs/experimental-results/v3.5/headline/slot-typing-run.md) ·
[Synthetic grid](../docs/experimental-results/v3.5/headline/synthetic/summary.md)

## Representation and Distance Architecture

CanDis parses an Alloy predicate via the Alloy 6 / AlloyASG parser into a multigraph, partitions temporal operators into a tree of `NormalForm` phases, and normalizes each phase parent-first. Each `NormalForm` holds its temporal label, parameter and prenex `QuantiVar` bindings, saturated matrix e-graph, and child phases. `CanonicalBacktranslator` recovers readable Alloy predicate text from normalized forms.

References: [IR construction](../src/is/fivefivefive/CanDis/ir/IRAgent.java) · [Normal forms](../src/is/fivefivefive/CanDis/core/NormalForm.java) · [Backtranslation](../src/is/fivefivefive/CanDis/CanonicalBacktranslator.java)

### Co-maintained implementations

- **Fast Rewrite IR (`Canonical`, `CanonicalDistance`)** runs the staged temporal, prenex, and slotted normalization pipeline directly and computes the reference repair distance (`D = D_temporal + D_bindings + D_matrix`).
- **Certificate-Integrated IR (`CanonicalAlloyPipeline`, `QuotientRepairDistance`)** adapts the normalized phases into typed flexible-arity slotted e-graphs (`Seq`, `Bag`, `Set`, `One` ports), enforces in-process transition invariants and congruence rebuilding, and computes repair distance over admitted binder orbits and container laws. Representative tree-edit distance is exposed separately and is not the repair metric.

References: [Fast Rewrite distance](../src/is/fivefivefive/CanDis/core/CanonicalDistance.java) · [Certificate-Integrated pipeline](../src/is/fivefivefive/CanDis/CanonicalAlloyPipeline.java) · [Quotient repair distance](../src/is/fivefivefive/CanDis/metric/QuotientRepairDistance.java)

### Structural equality vs. command-scoped rules

A structural distance of zero means the implemented unconditional rewrite theory identifies the two predicates. Equivalences that depend on an exercise's Alloy command—such as integer bitwidth, carrier scope bounds, or relation multiplicities—are evaluated separately through five fixed-command rule families (`classifier`, `fiber`, `role`, `mixedRole`, `difference`) verified against the recorded Alloy command. Within the unconditional pipeline, `R0-BIND-003` commutes `all` through `always` only when the domain is parser-authenticated as a static signature and all binding and phase guards hold.

References: [Rewrite rules](REWRITE_SYSTEM.md) · [Command-scoped rules and CLI](../docs/proven-rewrite-rules.md)

### Bindings and container laws

A `QuantiVar` records `(slot, source name, quantifier, cardinality, primitive carrier, disjointness class, binding path)`. Separate `disj` groups preserve distinct disjointness-class identifiers. Within an exchangeable declaration block, compatible adjacent binders can permute at zero cost:

```alloy
all x, y: S | f[x, y]
all x, y: S | f[y, x]
```

In matrix expressions, the container carrier attached to each operator port determines zero-cost structural equivalences:

- **`Set` port (ACI):** reorders and deduplicates operands (e.g., Boolean `and`/`or`, relational `+`/`&`).
- **`Bag` port (AC):** reorders operands while preserving multiplicity (e.g., integer addition and multiplication under licensed profiles).
- **`Seq` port (A or positional):** preserves operand order; relational join `.` flattens only when the typed interior-arity guard holds (interior operands have arity $\ge 2$). [JOIN regression tests](../src/is/fivefivefive/CanDis/CanonicalAlloyPipelineTest.java)

### Diagnostic native replay

The v3.5 native census found matching ordered programs for 1,894,168 of 1,894,168 directed student-to-reference comparisons. The census covers the enrolled corpus and the measured JAR. [Census scope and outcomes](../docs/experimental-results/v3.5/README.md#native-replay)

## Java APIs

Prepare each input `Multigraph` once and reuse the prepared representation across comparisons. Both implementations are selectable explicitly:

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

When working directly with normalized `List<NormalForm>` instances, use `CanonicalDistance.prepare` and `CanonicalDistance.distance`. For the ablation engines, convert a parsed predicate with `AlloyAstTermAdapter.fromPredicate` and compare `AlloyTerm` values through `AblationEngine`:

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

To emit readable Alloy predicate text from a normal form or temporal phase list, call `CanonicalBacktranslator.predicate`.

References: [Multigraph facade](../src/is/fivefivefive/CanDis/Canonical.java) · [AST adapter](../src/is/fivefivefive/CanDis/adapter/AlloyAstTermAdapter.java) · [Ablation engine interface](../src/is/fivefivefive/CanDis/core/egraph/AblationEngine.java) · [Backtranslation tests](../src/is/fivefivefive/CanDis/CanonicalBacktranslatorTest.java)

## Building and Testing Workspace Changes

The workspace build targets JDK 17 and compiles against the eight dependency JARs in `lib/`. Always compile the full `src/` tree so parser overlays and CanDis packages load together, and put the compiled output directory ahead of `lib/*` on the classpath:

```bash
python3 scripts/restore_java_artifacts.py
build_dir=$(mktemp -d)
find src -name '*.java' -type f | sort > "$build_dir/sources.txt"
javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$build_dir" @"$build_dir/sources.txt"
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.DependencyCompatibilityTest
```

### Workspace smoke run through all four stages

The workspace runner compiles the checked-out source. The default runner verifies and uses the v3.5 release JAR. Both retain the v42 canonical pipeline identifier.

```bash
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

### Direct paired invocation with diagnostic replay

```bash
batch_dir=$(mktemp -d)
java -cp "$build_dir:lib/*" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data "$batch_dir" --limit 2 --threads 2 --skip-rewards --diagnostic-operations
```

Note that omitting `--diagnostic-operations` invokes the strict CLI mode, which requires a public replay witness.

### CI regression and headline checks

```bash
# Exercise the measured v3.5 JAR on the ranking witness
test_dir=$(mktemp -d)
python3 -B scripts/test_serial_runner.py "$test_dir/run"

# Run the legacy distance parity suite against the checksum-verified v3.4 engine.
# Omit the flag to run the same fixtures against a fresh workspace build.
./scripts/run_distance_parity_tests.sh --measured-v34

# Verify the current README against the v3.5 results
python3 -B scripts/render_v35_headlines.py

# Run command-scoped rule controls and Lean checks
bash scripts/proven-rules/test.sh
```

Fast v46 and Certified v31 have source-checked regressions for multiplicity edits and same-scope dependent declarations. [Binder regressions and reproduction](../docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)

References: [Libraries and checksums](../lib/README.md) · [Serial regression assertions](../scripts/test_serial_v34.py) · [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md)
