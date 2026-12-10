# CanDis Implementation Guide

<a id="current-experimental-snapshot"></a>

This guide covers the **CanDis v3.7** experiment runner, output layout, architecture, Java APIs, and workspace testing commands. For the complete v3.7 empirical findings and verifier, see the [v3.7 release report](../docs/experimental-results/v3.7/README.md) and [step-by-step reproduction guide](../docs/experimental-results/v3.7/reproduction.md).

## Run the pinned v3.7 experiment

On Linux, run the four core stages from the repository root with Bash, JDK 17, Git, `curl`, Python 3, `flock`, and GNU `time`:

```bash
./scripts/run_experiments_serial.sh
```

The launcher verifies the measured **v3.7** JAR (SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`) and caches the matching source checkout, dependency JARs, and stage scripts from commit `91d2e4dc`. It reuses local Git objects when present and fetches the pinned sparse checkout from GitHub automatically in cold blob-filtered clones. Subsequent runs verify and reuse the cached runtime under `${XDG_CACHE_HOME:-$HOME/.cache}/acgn`.

The default run verifies the canonical pipeline (`canonical-alloy-pipeline-v45-projected-support`), Fast metric (`typed-fast-distance-v53-local-target-block-order`), Certified metric (`certified-fast-rewrite-repair-distance-v36-projected-support`), and shared rules (`canonical-equivalences-v4-current-universe`). The run records these versions, the producer commit, and the JAR digest in `experiment_results_summary.md`. Outputs default to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`.

References: [v3.7 runtime pin](../scripts/pipelines/v3.7.env) · [Serial launcher](../scripts/run_experiments_serial.sh) · [Runtime preparation](../scripts/prepare_measured_runtime.sh)

### Bounded runs and configuration overrides

For a quick bounded run, cap both the natural-corpus file limit and the generated pairs per capability family:

```bash
run_dir=$(mktemp -d)
ACGN_RUN_ROOT="$run_dir" LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

Common environment overrides:

| Variable | Default | Purpose |
| --- | --- | --- |
| `ACGN_RUN_ROOT` | fresh dir under `$XDG_STATE_HOME/acgn-experiments` | Output directory for all four stages and the run index |
| `ACGN_PIPELINE` | `v3.7` | Select a measured release (`v3.4`, `v3.5`, `v3.6-preview`, `v3.6`, or `v3.7`) or `workspace` to compile local edits |
| `ACGN_EXPERIMENT_JAR` | cached v3.7 JAR | Run an explicit JAR with this checkout's `lib/*` |
| `LIMIT` | unset (full corpus) | Positive maximum number of natural files to process |
| `CAPABILITY_TARGET` | `500` | Pairs generated per capability family (11 families total) |
| `REWARD_POOL` | `100` | Instance-pool size for stages 1–2 (`0` disables solver rewards) |
| `THREADS` | min(logical CPUs, 16) | Worker thread count |
| `MAX_HEAP` | `8g` | JVM `-Xmx` heap cap (the published v3.7 natural study used `MAX_HEAP=6g`) |
| `DATASET` | `classified-data` | Path to a classified Alloy corpus |
| `SEED` | `55520260811` | PRNG seed for deterministic benchmark generation |

The complete v3.7 five-stage study adds the matched natural slot-typing ablation (`1ac89768-633f-4162-8525-b7e50d81de69`), the 1,080-trial synthetic slot-typing grid (`759bc7e1-8127-4dd7-b628-e18824269029`), and the independent exhaustive native census of all 1,894,168 ranked pairs (`02bd99f9-da49-4a68-9f2f-2f1c13bfd304`). The published natural stages ran with 16 workers and a 6 GiB heap; record host memory, workers, and heap when comparing wall times. [Full reproduction commands](../docs/experimental-results/v3.7/reproduction.md) · [Resource-change receipt](../docs/experimental-results/v3.7/verification/heap-incident.json)

## Reading a Run Directory

Paths below are relative to `ACGN_RUN_ROOT`. The top-level `experiment_results_summary.md` records the selected pipeline, JAR SHA-256, dataset, settings, and links to all four stage summaries:

1. **Paired student–oracle comparison (`distance_results/`).** `CanonicalBatchTest` evaluates each student predicate against its paired oracle with diagnostic native-operation replay enabled (`--diagnostic-operations`). Inspect `diagnostic-operations-summary.md` for aggregate counts/distances and `diagnostic-operations-distances.json` for per-pair records and replay status. Any replay disagreement stops the stage and writes `parity-incident.json`.
2. **Full-reference repair ranking (`alloy4fun-augmented/`).** `Alloy4FunAugmenter` groups submissions by exercise and invariant (181 pools), deduplicates correct references by raw AST (4,315 student references + 181 oracles = 4,496 references), and ranks every incorrect submission against all eligible references in its pool. Inspect `summary.md` and `index.json`. Paired and cross-file raw-AST identities are recorded separately in `ast_identical_predicate_pairs.csv` and `ast_identical_cross_file_comparisons.csv`. Ranking entries expose `legacyCanonicalRanking` (Fast Rewrite IR) and `canonicalRanking` (Certificate-Integrated IR).
3. **Seven-arm natural ablation (`egraph_ablation/`).** `EGraphAblationSuite` runs each arm in a fresh JVM process on the same corpus: five baselines (`raw-egraph`, `raw-egraph-debruijn`, `java-egglog`, `java-egglog-debruijn`, `slotted-egraph`, sharing `canonical-equivalences-v4-current-universe`) and the two CanDis paths (`canonical` and `typed-slotted-port-egraph`). Start with `summary.md`, `comparison.json`, and `minimum_distances.csv`; per-arm subdirectories store pair-level outputs and `manifest.json`.
4. **Controlled capability benchmark (`capability_benchmark/`).** Generates 11 transformation families embedded in Alloy models (`metadata.json`, `pair_results.csv`, `SOUNDNESS.md`) and evaluates all seven arms (`arms/`). Read `REPORT.md` and `results.json` for recovery rates by family and arm.

Published v3.7 stage reports:
[Paired comparisons](../docs/experimental-results/v3.7/headline/canonical-run.md) ·
[Reference ranking](../docs/experimental-results/v3.7/headline/augmenter-run.md) ·
[Natural ablation](../docs/experimental-results/v3.7/headline/seven-arm-run.md) ·
[Controlled capability](../docs/experimental-results/v3.7/headline/capability-run.md) ·
[Natural slot typing](../docs/experimental-results/v3.7/headline/slot-typing-run.md) ·
[Synthetic grid](../docs/experimental-results/v3.7/headline/synthetic/summary.md)

## Representation and Distance Architecture

CanDis parses an Alloy predicate via the Alloy 6 / AlloyASG parser into a multigraph, partitions temporal operators into a tree of `NormalForm` phases, and normalizes each phase parent-first. Each `NormalForm` holds its temporal label, parameter and prenex `QuantiVar` bindings, saturated matrix e-graph, and child phases. `CanonicalBacktranslator` recovers readable Alloy predicate text from normalized forms.

References: [IR construction](../src/is/fivefivefive/CanDis/ir/IRAgent.java) · [Normal forms](../src/is/fivefivefive/CanDis/core/NormalForm.java) · [Backtranslation](../src/is/fivefivefive/CanDis/CanonicalBacktranslator.java)

### Co-maintained implementations

- **Fast Rewrite IR (`Canonical`, `CanonicalDistance`)** runs the staged temporal, prenex, relational-algebra, and slotted normalization pipeline directly and computes the reference repair distance (`D = D_temporal + D_bindings + D_matrix`).
- **Certificate-Integrated IR (`CanonicalAlloyPipeline`, `QuotientRepairDistance`)** adapts the normalized phases into typed flexible-arity slotted e-graphs (`Seq`, `Bag`, `Set`, `One` ports), enforces in-process transition invariants and congruence rebuilding, and computes repair distance over admitted binder orbits and container laws. Representative tree-edit distance is exposed separately and is not the repair metric.

References: [Fast Rewrite distance](../src/is/fivefivefive/CanDis/core/CanonicalDistance.java) · [Certificate-Integrated pipeline](../src/is/fivefivefive/CanDis/CanonicalAlloyPipeline.java) · [Quotient repair distance](../src/is/fivefivefive/CanDis/metric/QuotientRepairDistance.java)

### Structural equality, RexGen rewrites, and command-scoped rules

A structural distance of zero means the implemented unconditional rewrite theory identifies the two predicates. In v3.7, the unconditional production theory includes four RexGen-generalized relational algebra families (`R0-REL-035`–`R0-REL-038`), guarded by state-relative universe and actual-value membership checks plus projected join-column support. Equivalences that depend on an exercise's specific Alloy command—such as integer bitwidth, carrier scope bounds, or relation multiplicities—are evaluated separately through five fixed-command rule families (`classifier`, `fiber`, `role`, `mixedRole`, `difference`) verified against the recorded Alloy command. Within the unconditional pipeline, `R0-BIND-003` commutes `all` through `always` only when the domain is parser-authenticated as a static signature and all binding and phase guards hold.

References: [Rewrite rules](REWRITE_SYSTEM.md) · [RexGen equations and counterexamples](../docs/rexgen-relational-rewrites.md) · [Command-scoped rules and CLI](../docs/proven-rewrite-rules.md)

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

In the v3.7 five-stage study, both engines produced matching scalar distances and ordered native edits on all 61,598 eligible student–oracle pairs. The independent v3.7 native census replayed all 1,894,168 eligible student-to-reference pairs across 1,059 shards and found zero uncheckable cases, zero score disagreements, and zero ordered-edit disagreements: 1,867,495 flat action programs and 26,673 temporal block programs matched. Replaying two-sided declaration orders from original occurrences and preserving the earliest eligible target block on tied local-binder matrix repairs closed every witness disagreement discovered during v3.7 development. [Paired replay results](../docs/experimental-results/v3.7/headline/canonical-run.md) · [Independent native recount](../docs/experimental-results/v3.7/native/independent/summary.json)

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

The workspace build targets JDK 17 and compiles against the eight dependency JARs in `lib/`. Always compile the full `src/` tree so parser overlays and CanDis packages load together, and put the compiled output directory ahead of `lib/*` on the classpath (for deterministic reproducible JAR builds with overlapping package names, use the explicit library order recorded in the [v3.7 reproduction guide](../docs/experimental-results/v3.7/reproduction.md#build-the-measured-jar)):

```bash
python3 scripts/restore_java_artifacts.py
build_dir=$(mktemp -d)
find src -name '*.java' -type f | sort > "$build_dir/sources.txt"
javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$build_dir" @"$build_dir/sources.txt"
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.DependencyCompatibilityTest
```

### Workspace smoke run through all four stages

The workspace runner compiles the checked-out source; the default runner verifies and runs the published v3.7 release JAR:

```bash
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

### Direct paired invocation with diagnostic replay

```bash
batch_dir=$(mktemp -d)
java -cp "$build_dir:lib/*" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data "$batch_dir" --limit 2 --threads 2 --skip-rewards --diagnostic-operations
```

Omitting `--diagnostic-operations` invokes the strict CLI mode, which requires a public replay witness.

### CI regression and verification commands

```bash
# Exercise the default v3.7 JAR on the ranking witness with a fresh runtime cache
test_dir=$(mktemp -d)
XDG_CACHE_HOME="$test_dir/cache" python3 -B scripts/test_serial_runner.py "$test_dir/run"

# Run the Lean 4.35.0 rewrite catalog checks and all 89 bounded Java test entry points
bash scripts/run_rewrite_rule_lean_checks.sh
bash scripts/run_bounded_ci_java_tests.sh

# Recount the v3.7 five-stage study, arm reviews and exhaustive native replay (Python 3.11+)
python3 -B docs/experimental-results/v3.7/verify.py --repo .

# Run command-scoped rule controls and Lean checks
bash scripts/proven-rules/test.sh
```

CI also runs the four-stage fixture from a fresh, depth-one blob-filtered checkout with an empty cache. The ranking witness must score 14 in both engines, both paired replays must match, and all seven arms must finish in each ablation suite. [CI workflow](../.github/workflows/bounded-ci.yml)

[Libraries and checksums](../lib/README.md) · [Serial regression assertions](../scripts/test_serial_runner.py) · [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md)
