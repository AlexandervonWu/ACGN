# CanDis implementation guide

<a id="current-experimental-snapshot"></a>

For the published measurements, use the [v3.4 full-corpus report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md). Its commands, run receipts, and ledgers identify the cohorts and build behind each result. A shorter overview appears in the [repository headline](../README.md#measured-results).

## Run the pinned experiment

From the repository root on Linux, use the serial launcher. It requires Bash, JDK 17, Git, curl, Python 3, flock and GNU time.

```bash
./scripts/run_experiments_serial.sh
```

On first use, the launcher caches the measured experiment JAR and the source, libraries, and stage scripts from revision `9fadcfbc`. It verifies the JAR and library checksums. By default each run writes to a fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments`. It prints the path of the run index, `experiment_results_summary.md`. [Serial launcher](../scripts/run_experiments_serial.sh) · [Runtime preparation](../scripts/prepare_v34_runtime.sh)

For a bounded run, limit both the natural inputs and the number of generated examples per capability family. This example chooses an explicit output directory.

```bash
run_dir=$(mktemp -d)
ACGN_RUN_ROOT="$run_dir" LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

The default reward pool is 100 for the paired and ranking stages. Set `REWARD_POOL=0` for a reward-free structural run. The serial launcher uses up to 16 workers. `THREADS`, `MAX_HEAP`, `DATASET`, and `SEED` are configurable. The published study also ran a synthetic slot-typing grid and a separate exhaustive native ranking replay. Their commands and inputs are recorded with the release. [Five-stage commands](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/planned-commands.txt) · [Native ranking replay](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md)

## Read a run

All paths below are relative to the new run directory. Its index records the selected pipeline, experiment JAR digest, dataset, settings and paths to the four stage summaries.

1. **Paired student–oracle comparison.** `CanonicalBatchTest` compares the predicates supplied together in each model. The launcher selects diagnostic native-operation replay. Read `distance_results/diagnostic-operations-summary.md` for aggregates and `distance_results/diagnostic-operations-distances.json` for per-pair results and replay status.
2. **Repair ranking.** `Alloy4FunAugmenter` groups submissions by exercise and invariant, deduplicates correct references by raw AST, and ranks an incorrect submission against eligible references in its group. See `alloy4fun-augmented/summary.md` and `alloy4fun-augmented/index.json`. The augmenter records paired and cross-file AST identities separately in `ast_identical_predicate_pairs.csv` and `ast_identical_cross_file_comparisons.csv` under the same directory. The two ranking fields are `legacyCanonicalRanking` for Fast Rewrite and `canonicalRanking` for Certificate-Integrated.
3. **Natural ablation.** The suite compares seven arms on the same selected corpus. Start with `egraph_ablation/summary.md` and `egraph_ablation/comparison.json`. Per-arm directories contain pair-level results and manifests. The two rewrite arms are named `canonical` and `typed-slotted-port-egraph`. The five baselines are `raw-egraph`, `raw-egraph-debruijn`, `java-egglog`, `java-egglog-debruijn`, and `slotted-egraph`.
4. **Controlled capability benchmark.** The generator embeds transformation pairs in Alloy models and records their construction and side conditions. Read `capability_benchmark/REPORT.md` and `capability_benchmark/results.json` for recovery by family and arm. The `arms/` subdirectory contains the seven-arm results for the generated corpus.

In the natural ablation, `minimum_distances.csv` aligns the distances across arms for each pair. Each arm's `manifest.json` identifies its dataset, build, settings and output hashes. In the capability study, `metadata.json` records the source predicates, transformations and side conditions. `pair_results.csv` records individual outcomes, and `SOUNDNESS.md` reports bounded Alloy checks.

The published v3.4 stage reports give the matching cohort, command, and results for each comparison. [Paired comparisons](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/canonical-run.md) · [Reference ranking](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/augmenter-run.md) · [Natural ablation](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/seven-arm-run.md) · [Controlled capability](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/capability-run.md) · [Synthetic grid](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md)

## Representation and distance

CanDis parses an Alloy predicate, builds an augmented multigraph, and divides its temporal structure into normal forms. A normal form records a temporal operator, bindings, a matrix expression and its child phases. Bindings carry scope and type information so that renaming a bound variable can preserve equality. Backtranslation emits readable Alloy from these forms. [IR construction](../src/is/fivefivefive/CanDis/ir/IRAgent.java) · [Normal forms](../src/is/fivefivefive/CanDis/core/NormalForm.java) · [Backtranslation](../src/is/fivefivefive/CanDis/CanonicalBacktranslator.java)

Fast Rewrite normalizes the graph and computes edits to temporal structure, declarations and matrix expressions. Certificate-Integrated adapts the normalized input to typed ports and computes repair distance using the allowed binder correspondences and operator laws. For example, conjunction admits reordering and duplicate removal. Operators with ordered operands preserve their order, and bag-valued ports preserve multiplicity. The pipeline exposes tree-edit distance between canonical representatives as a separate API. [Fast Rewrite distance](../src/is/fivefivefive/CanDis/core/CanonicalDistance.java) · [Certificate-Integrated pipeline](../src/is/fivefivefive/CanDis/CanonicalAlloyPipeline.java) · [Quotient repair distance](../src/is/fivefivefive/CanDis/metric/QuotientRepairDistance.java)

A structural distance of zero means the implemented rules identify the two predicates. A positive distance can still occur for semantically equivalent predicates. Some comparisons also have evidence under a particular Alloy command and its bounds. The v3.4 report records those command-specific matches separately. The rules depend on their side conditions. For example, moving a universal quantifier through `always` requires a static domain and the applicable binding and phase checks. [Rewrite rules](REWRITE_SYSTEM.md) · [Rule scopes and command checks](../docs/proven-rewrite-rules.md)

The paired runner checks diagnostic native replay. The published ranking supplement checked ordered actions for flat comparisons and ordered block effects for temporal comparisons. Those results concern the measured inputs and build. The release records the scope of the check independently of public certification. [Replay evidence and comparison modes](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md)

### Bindings and operator laws

A `QuantiVar` records the quantifier, cardinality, carrier type, disjointness class and binding path alongside its slot and source name. Separate `disj` groups retain their own identities. Within an exchangeable declaration block, the following pair illustrates a permitted permutation.

```alloy
all x, y: S | f[x, y]
all x, y: S | f[y, x]
```

For matrix expressions, the law attached to a port determines which changes have zero cost.

- A **set** port can reorder and deduplicate operands. Examples include Boolean conjunction and relational union.
- A **bag** port can reorder operands and retains their multiplicities.
- A **sequence** port retains operand order. Association can also matter for relational join, for example when an interior operand is unary. [JOIN regression](../src/is/fivefivefive/CanDis/CanonicalAlloyPipelineTest.java)

For Fast Rewrite, `Canonical.canonicalFormSize` counts normal forms, their matrix e-graphs and quantified bindings. `Canonical.edits` produces readable edit paths and `Canonical.irTemporalFol` exposes the temporal formulas for inspection. [Fast Rewrite facade](../src/is/fivefivefive/CanDis/Canonical.java)

## Java APIs

When a caller already has two `Multigraph` inputs, it can prepare each once and reuse the prepared objects across comparisons. The following calls select the two implementations explicitly.

```java
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;

var left = Canonical.prepare(leftGraph);
var right = Canonical.prepare(rightGraph);
int fastDistance = Canonical.distance(left, right);
var readableEdits = Canonical.edits(left, right);

var leftTyped = CanonicalAlloyPipeline.prepare(left);
var rightTyped = CanonicalAlloyPipeline.prepare(right);
int certificateIntegratedDistance = CanonicalAlloyPipeline.distance(leftTyped, rightTyped);
```

For callers that already have normalized `List<NormalForm>` inputs, use `CanonicalDistance.prepare` followed by `CanonicalDistance.distance`. For the ablation engines, `AlloyAstTermAdapter.fromPredicate` converts a parser predicate into an `AlloyTerm`, which an engine such as `SlottedEGraph` can compare directly. [Multigraph facade](../src/is/fivefivefive/CanDis/Canonical.java) · [AST adapter](../src/is/fivefivefive/CanDis/adapter/AlloyAstTermAdapter.java) · [Ablation engine interface](../src/is/fivefivefive/CanDis/core/egraph/AblationEngine.java)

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

`CanonicalBacktranslator.predicate` emits predicate text from a normal form or a list of temporal normal forms. The backtranslation tests compile that text with the Alloy parser. [Backtranslation tests](../src/is/fivefivefive/CanDis/CanonicalBacktranslatorTest.java)

## Build and test workspace changes

The workspace build uses JDK 17 and the eight dependency JARs included under `lib/`. Compile the full source tree so the parser overlays and CanDis packages are available together. Put the compiled classes first on the runtime classpath. From the repository root, run the following in Bash. [Libraries and checksums](../lib/README.md)

```bash
python3 scripts/restore_java_artifacts.py
build_dir=$(mktemp -d)
find src -name '*.java' -type f | sort > "$build_dir/sources.txt"
javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$build_dir" @"$build_dir/sources.txt"
java -ea -cp "$build_dir:lib/*" is.fivefivefive.CanDis.DependencyCompatibilityTest
```

To test a local source change through all four serial stages, set the pipeline explicitly. The run index identifies the build and its JAR digest.

```bash
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

To investigate a paired comparison directly with the workspace build, select diagnostic-operation replay and use a fresh output directory. The strict Java entry point requires a public replay witness. The serial launcher's diagnostic mode checks agreement between the native operations.

```bash
batch_dir=$(mktemp -d)
java -cp "$build_dir:lib/*" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data "$batch_dir" --limit 2 --threads 2 --skip-rewards --diagnostic-operations
```

The regression used in CI exercises a known ranking pair through the pinned serial runner, including both seven-arm studies. Give the test a new child directory. [Regression assertions](../scripts/test_serial_v34.py)

```bash
test_dir=$(mktemp -d)
python3 -B scripts/test_serial_v34.py "$test_dir/run"
```

Memory attribution and historical reward analyses have their own inputs, configurations and reports. Earlier guides, tables and development updates retain their original revision and measurement context. [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md) · [Previous implementation guide](https://github.com/AlexandervonWu/ACGN/blob/61f202455437a0d03c5e7957a8c430fcb2a5a4e2/documentation/README.md)
