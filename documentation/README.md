# CanDis Implementation Guide

<a id="current-experimental-snapshot"></a>

This guide documents how to run the pinned **CanDis v3.4** experiments, read their outputs, call the CanDis Java APIs directly, and build or test workspace changes. For the published v3.4 numbers, see the [repository headline](../README.md#measured-results) and the [full v3.4 report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md).

## Run the Pinned v3.4 Experiment

From the repository root on Linux (requiring Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`), run:

```bash
./scripts/run_experiments_serial.sh
```

On first use, the launcher caches the measured v3.4 experiment JAR (`3a6d8a1c2bcb385d859acdc8dcc3ef293ddcb437032b823480561f4a5146ddec`) together with the matching source snapshot, dependency JARs, and stage scripts from revision `9fadcfbc`, verifying their identities before execution. The canonical engine in that release is `canonical-alloy-pipeline-v42-guarded-image-membership`. The launcher prints the version loaded from the selected JAR. Each run records it in `experiment_results_summary.md` and in the paired and ranking JSON field `canonicalPipelineVersion`. By default, outputs go to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`.

References: [Serial launcher](../scripts/run_experiments_serial.sh) · [Runtime preparation](../scripts/prepare_v34_runtime.sh)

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
| `ACGN_PIPELINE` | pinned v3.4 runtime | Set `workspace` to compile and run local source edits |
| `ACGN_EXPERIMENT_JAR` | cached v3.4 JAR | Run an explicit JAR with this checkout's `lib/*` |
| `LIMIT` | unset (full corpus) | Positive maximum number of natural files to process |
| `CAPABILITY_TARGET` | `500` | Pairs generated per capability family (11 families total) |
| `REWARD_POOL` | `100` | Instance-pool size for stages 1–2 (`0` disables solver rewards) |
| `THREADS` | min(logical CPUs, 16) | Worker thread count |
| `MAX_HEAP` | `8g` | JVM `-Xmx` heap cap |
| `DATASET` | `classified-data` | Path to a classified Alloy corpus |
| `SEED` | `55520260811` | PRNG seed for deterministic benchmark generation |

The published v3.4 study also executed a 1,080-trial synthetic slot-typing grid (`1ded0756-4e92-4245-8560-8df6b23e7d88`), a matched natural slot-typing run (`45683477-9f1f-463e-ba3b-3516ba21ebe9`), and an exhaustive 1,894,168-pair native ranking replay (`6429ed50-05e8-488b-a460-413a204b237e`). Their exact commands are preserved in the release archive: [Five-stage commands](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/planned-commands.txt) · [Native ranking replay](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md).

## Reading a Run Directory

Paths below are relative to `ACGN_RUN_ROOT`. The top-level `experiment_results_summary.md` records the selected pipeline, JAR SHA-256, dataset, settings, and links to all four stage summaries:

1. **Paired student–oracle comparison (`distance_results/`).** `CanonicalBatchTest` evaluates each student predicate against its paired oracle with diagnostic native-operation replay enabled (`--diagnostic-operations`). Inspect `diagnostic-operations-summary.md` for aggregate counts/distances and `diagnostic-operations-distances.json` for per-pair records and replay status. Any replay disagreement stops the stage and writes `parity-incident.json`.
2. **Full-reference repair ranking (`alloy4fun-augmented/`).** `Alloy4FunAugmenter` groups submissions by exercise and invariant (181 pools), deduplicates correct references by raw AST (4,315 student references + 181 oracles = 4,496 references), and ranks every incorrect submission against all eligible references in its pool. Inspect `summary.md` and `index.json`. Paired and cross-file raw-AST identities are recorded separately in `ast_identical_predicate_pairs.csv` and `ast_identical_cross_file_comparisons.csv`. Ranking entries expose `legacyCanonicalRanking` (Fast Rewrite IR) and `canonicalRanking` (Certificate-Integrated IR).
3. **Seven-arm natural ablation (`egraph_ablation/`).** `EGraphAblationSuite` runs each arm in a fresh JVM process on the same corpus: five baselines (`raw-egraph`, `raw-egraph-debruijn`, `java-egglog`, `java-egglog-debruijn`, `slotted-egraph`) and the two CanDis paths (`canonical` and `typed-slotted-port-egraph`). Start with `summary.md`, `comparison.json`, and `minimum_distances.csv`; per-arm subdirectories store pair-level outputs and `manifest.json`.
4. **Controlled capability benchmark (`capability_benchmark/`).** Generates 11 transformation families embedded in Alloy models (`metadata.json`, `pair_results.csv`, `SOUNDNESS.md`) and evaluates all seven arms (`arms/`). Read `REPORT.md` and `results.json` for recovery rates by family and arm.

Published v3.4 stage reports:
[Paired comparisons](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/canonical-run.md) ·
[Reference ranking](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/augmenter-run.md) ·
[Natural ablation](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/seven-arm-run.md) ·
[Controlled capability](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/capability-run.md) ·
[Natural slot typing](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/slot-typing-run.md) ·
[Synthetic grid](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md)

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

Stage 1 checks diagnostic native-operation replay on every eligible student–oracle comparison. The v3.4 native ranking supplement separately checked ordered flat action sequences (1,867,495 pairs) and ordered temporal block-effect sequences (26,673 pairs) across all 1,894,168 ranked pairs on the measured build. These empirical checks apply to the measured inputs and build and are documented separately from general public certification. [Native replay evidence](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md)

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

The Java sources in this checkout implement v42 and include the default branch's subsequent source-evidence checks. The workspace launcher compiles those sources and the ablation manifests record the current checkout. The no-override launcher uses the exact published JAR for reproducing the v3.4 measurement.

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
# Exercise both the measured JAR and a fresh workspace build on the same ranking witness
test_dir=$(mktemp -d)
python3 -B scripts/test_serial_v34.py "$test_dir/run"

# Run the legacy distance parity suite against the checksum-verified v3.4 engine.
# Omit the flag to run the same fixtures against a fresh workspace build.
./scripts/run_distance_parity_tests.sh --measured-v34

# Verify README measured results against pinned v3.4 headlines.json
python3 scripts/render_v34_headlines.py

# Run command-scoped rule controls and Lean checks
bash scripts/proven-rules/test.sh
```

The published v3.4 run uses the measured v42 JAR with Fast metric v38. Workspace Fast metric v45 and Certified repair metric v30 have a focused regression for binder edits and complete sampled rankings. [Binder multiplicity results and reproduction](../docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)

References: [Libraries and checksums](../lib/README.md) · [Serial regression assertions](../scripts/test_serial_v34.py) · [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md)
