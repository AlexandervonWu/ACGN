# CanDis Implementation Guide

<a id="current-experimental-snapshot"></a>

This guide covers the **CanDis v3.8.5** runner, its output files and the Java
interfaces for structural and command-scoped normalization.

[Run the experiment](#run-the-pinned-v38-experiment) ·
[Read the output](#reading-a-run-directory) ·
[Understand the representation](#representation-and-distance-architecture) ·
[Use the Java APIs](#java-apis) ·
[Build and test](#building-and-testing-workspace-changes)

See the [v3.8.5 five-stage study](../docs/experimental-results/v3.8.5/README.md)
for the measured corpus, runtime budgets, reference checks and synthetic grid.
The [release verifier](../scripts/verify_v385_release.sh) recounts the
published results and checks the paper tables. The original
[v3.8 reproduction guide](../docs/experimental-results/v3.8/reproduction.md)
also covers the historical exhaustive ranking witness replay.

---

<a id="run-the-pinned-v38-experiment"></a>

## 1. Run the Pinned v3.8.5 Experiment

Run from the repository root on Linux with Bash, JDK 17, Git, `curl`,
Python 3, `flock` and GNU `time`. The serial launcher runs four stages.
A bounded smoke run uses the same producer with smaller inputs.

```bash
# Full serial run
./scripts/run_experiments_serial.sh

# Bounded smoke run
run_dir=$(mktemp -d)
ACGN_RUN_ROOT="$run_dir" LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh
```

The [v3.8.5 manifest](../scripts/pipelines/v3.8.5.env) pins producer commit
`0b6e624fe70fe6300d2d6dec65a414403db85073` and JAR SHA-256
`a2a50755c49c503a80dfc9f06ef81c576fd8a922090533440abf8dfd11c0baaa`.
The [runtime preparation script](../scripts/prepare_measured_runtime.sh)
checks the archive, detached checkout and dependency hashes under
`${XDG_CACHE_HOME:-$HOME/.cache}/acgn`. The
[launcher](../scripts/run_experiments_serial.sh) uses the measured classpath
order and verifies five runtime versions before starting. Use
`ACGN_PIPELINE=v3.8.4` for the preceding release or `ACGN_PIPELINE=v3.8`
for the original study.

| Component | Required version |
| --- | --- |
| Canonical pipeline | `canonical-alloy-pipeline-v46-predicate-rules` |
| Fast distance | `typed-fast-distance-v54-predicate-rules` |
| Certified distance | `certified-fast-rewrite-repair-distance-v37-predicate-rules` |
| Shared ablation rules | `canonical-equivalences-v5-predicate-rules` |
| Source command comparison | `fixed-command-source-v2-predicate-rules` |

### Configuration Overrides

| Variable | Default | Purpose |
| --- | --- | --- |
| `ACGN_RUN_ROOT` | fresh directory under `${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments` | Output files and run index |
| `ACGN_PIPELINE` | `v3.8.5` | Select a supported measured release or `workspace` to compile local edits |
| `ACGN_EXPERIMENT_JAR` | unset | Use a custom JAR and this checkout's libraries. Leave `ACGN_PIPELINE` unset for this mode |
| `LIMIT` | unset | Maximum number of natural files to process |
| `CAPABILITY_TARGET` | `500` | Generated pairs per capability family |
| `REWARD_POOL` | `100` | Instance-pool size for the first two stages. Set to `0` for a reward-free smoke run |
| `THREADS` | logical CPUs, capped at 16 | Worker count |
| `MAX_HEAP` | `8g` | Default JVM heap cap. The study used `6g` outside ranking. An explicit value also caps ranking unless overridden |
| `AUGMENTER_HEAP` | `12g` for v3.8, v3.8.2, v3.8.3, v3.8.4 and v3.8.5 when `MAX_HEAP` is unset | Separate Stage 2 heap. Other pipelines inherit `MAX_HEAP` |
| `DATASET` | producer's `classified-data` | Classified Alloy corpus |
| `SEED` | `55520260811` | Seed for benchmark generation |

The [label corrections](../docs/predicate-rules/reclassification.md) affect
reference selection and ranking membership. Use the producer's own
`classified-data` and the corresponding reference catalog when reproducing
a run. The full study adds natural and synthetic slot-typing trials.
Its regression checks cover ordered native ranking replay and independent
scalar comparisons within reference pools.

---

<a id="reading-a-run-directory"></a>

## 2. Reading a Run Directory

Read `experiment_results_summary.md` under `ACGN_RUN_ROOT` for the
runtime versions, dataset, worker count, heap limit and stage reports.

| Directory | Driver | Main outputs |
| --- | --- | --- |
| `distance_results/` | `CanonicalBatchTest` | `diagnostic-operations-summary.md` and `diagnostic-operations-distances.json` compare each eligible student predicate with its paired oracle |
| `alloy4fun-augmented/` | `Alloy4FunAugmenter` | `summary.md`, `index.json` and `ast_identical_*.csv` describe reference selection and the Fast (`legacyCanonicalRanking`) and Certified (`canonicalRanking`) rankings |
| `egraph_ablation/` | `EGraphAblationSuite` | `summary.md`, `comparison.json` and `minimum_distances.csv` cover the five internal baselines and both CanDis paths |
| `capability_benchmark/` | `CapabilityBenchmark` | `REPORT.md`, `results.json`, `SOUNDNESS.md` and `arms/` cover generated transformations and bounded Alloy checks |

### Paired decisions and reference classes

For a paired source, `distance` measures structural repair after extraction.
`leftRootRules`, `rightRootRules`, `jointRootRules` and `originalRootWitness`
describe the choice of roots. The batch checks that equality of the two
structural keys agrees with zero distance. A `commandComparisons` entry
uses `comparisonDistance` for its own fixed check. A proof hit makes this
value zero. A miss keeps the structural distance. The command result never
changes a ranking score.

In `alloy4fun-augmented/` the following files describe each pool identified
by `questionSet` and `invariantId`.

* `default_correct_pool_equivalences.jsonl` records direct `structuralZero`,
  `structuralRules` and `rules` alongside the two structural and two
  command keys. `equivalent` means a direct zero or a direct command hit.
  Two references can share a representative through other members even
  when their direct decision is false.
* `default_correct_pool_counts.json` reports three partitions.
  `structuralClasses` closes direct zeros. `normalizedStructuralClasses`
  also joins checked structural proofs. `commandScopedComponents` further
  joins command hits. A `NO_COMMON_COMMAND` pair makes the scoped keys
  and component count unavailable for the entire pool. A `NO_RULE_MATCH`
  pair has a common command and adds no command edge.
* `default_correct_pool_forms.jsonl` stores the chosen `stableForm`,
  its SHA-256 digest and the source aliases assigned to it under each
  partition. Selection minimizes representative tree size, then digest,
  then the form itself. Compare these keys only within the same pool and
  context. Adding a reference can change the representative.

---

<a id="representation-and-distance-architecture"></a>

## 3. Representation and Distance Architecture

CanDis parses an Alloy predicate via the Alloy 6 / AlloyASG parser into a multigraph, partitions temporal operators into a tree of `NormalForm` phases, and normalizes each phase parent-first. Each `NormalForm` stores its temporal label, parameter and prenex `QuantiVar` bindings, saturated matrix e-graph, and child phases. `CanonicalBacktranslator` recovers readable Alloy text from normalized forms.

[`IRAgent.java`](../src/is/fivefivefive/CanDis/ir/IRAgent.java) · [`NormalForm.java`](../src/is/fivefivefive/CanDis/core/NormalForm.java) · [`CanonicalBacktranslator.java`](../src/is/fivefivefive/CanDis/CanonicalBacktranslator.java)

### Co-Maintained Implementations

| Implementation | Entry Classes | Role |
| --- | --- | --- |
| **Fast Rewrite IR** | `Canonical`, `CanonicalDistance` | High-throughput staged temporal, prenex, relational-algebra, and slotted normalization plus reference repair distance (`D = D_temporal + D_bindings + D_matrix`) |
| **Certificate-Integrated IR** | `CanonicalAlloyPipeline`, `QuotientRepairDistance` | Adapts normalized phases into typed flexible-arity slotted e-graphs (`Seq`, `Bag`, `Set`, `One` ports) with strict per-transition invariant checks, congruence rebuilding, and bounded finite-unfolding observation |

Representative tree-edit distance is a separate diagnostic baseline. Both repair scores count edits under the selected theory.

### Structural and command-scoped equality

[Whole-predicate normalization](../docs/predicate-rules/README.md)
precedes temporal decomposition for resolved local nullary predicates.
A structural step uses the complete proposition and its declaration
premises. The static Escape, Side and ranked rules require immutable
declarations. Indexed proofs also cover a supported future-only temporal
fragment. A candidate must type-check, satisfy the guards and decrease
under the extraction order. Relational saturation still applies the
[guarded RexGen laws](../docs/rexgen-relational-rewrites.md).
`R0-BIND-003` moves a universal through `always` only when its domain is
static and all binding and phase checks hold.

Rules that need a numeric bound, past-time interpretation at the initial
state, an order or another model fact use a separate command check.
The [rule catalog and guards](../docs/proven-rewrite-rules.md) describe
these conditions and the five specialized command readers. A proposed
command hit must survive native UNSAT replay with the same proof and
effective scope. A structural zero has a witness under the selected
normalization theory. A nonzero score alone cannot prove inequivalence.

[Rewrite-system specification](REWRITE_SYSTEM.md) ·
[Proof catalog and CLI](../docs/proven-rewrite-rules.md)

### Bindings and Container Laws

A `QuantiVar` records `(slot, source name, quantifier, cardinality, primitive carrier, disjointness class, binding path)`. Separate `disj` groups preserve distinct disjointness-class identifiers, and compatible adjacent binders within an exchangeable block permute at zero cost.

```alloy
all x, y: S | f[x, y]
all x, y: S | f[y, x]
```

The container type of a matrix port determines which reorderings preserve its value.

| Container Port | Algebraic Law | Zero-Cost Equivalence | Alloy Examples |
| --- | --- | --- | --- |
| **`Set`** | ACI | Flattens, reorders, deduplicates | Formula `and`/`or`, relational `+`/`&` |
| **`Bag`** | AC | Reordering preserves multiplicity. The profile controls flattening | Integer `+`, `*` |
| **`Seq`** | A / positional | Order is preserved. Join `.` flattens only when interior operands have arity $\ge 2$ | Relational `.`, `->` ([JOIN tests](../src/is/fivefivefive/CanDis/CanonicalAlloyPipelineTest.java)) |

### Diagnostic Native Replay

A scalar distance checks the number of paid repairs. Native replay also
compares the ordered actions or temporal blocks. The serial runner enables
`--diagnostic-operations` for paired sources. Check `nativeOperationStatus`
and `nativeOperationReason` before interpreting the results. The full
[regression procedure](../docs/experimental-results/v3.8/reproduction.md#replay-the-complete-regression-cohorts)
separately checks the directed ranking programs and within-pool scores.

---

<a id="java-apis"></a>

## 4. Java APIs

Use the resolved predicate graphs from `MASGVisitor` with their original
`CompModule`. For paired sources, prepare the roots together so Fast and
Certified receive the same structural representatives.

```java
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;

var roots = Canonical.prepareTogether(leftGraph, rightGraph);
var left = roots.left();
var right = roots.right();
var proofIds = roots.jointRules();
int fastDistance = Canonical.distance(left, right);
var readableEdits = Canonical.edits(left, right);
int size = Canonical.canonicalFormSize(left);
var temporalView = Canonical.irTemporalFol(left);

var leftTyped = CanonicalAlloyPipeline.prepare(left);
var rightTyped = CanonicalAlloyPipeline.prepare(right);
int certifiedDistance = CanonicalAlloyPipeline.distance(leftTyped, rightTyped);
String form = leftTyped.stableForm();
String structuralKey = leftTyped.digest();
```

Choose the preparation method according to which other declarations may
participate in extraction.

| API | Use |
| --- | --- |
| `Canonical.prepare(graph)` | Prepare a root with access to proof-related predicates selected in its resolved visitor forest. `CanonicalAlloyPipeline.prepare(graph)` adapts this result to the typed representation |
| `Canonical.prepareTogether(left, right)` | Select structural roots for a pair. Shared proof edges require a common resolved module. The result exposes the endpoint proofs, joint proof IDs and any retained original witness |
| `Canonical.prepareIndependent(graph)` | Normalize only this endpoint. Use this for directed retrieval so another predicate in the same file cannot choose the representation |
| `Canonical.prepareOriginal(graph)` | Recover the IR member before whole-predicate extraction for replay of a witness that refers to the original declarations |

For a fixed check, use the command's **zero-based ordinal** in the resolved
module. The two predicate graphs must come from that module and the check
must assert their equivalence. `compareSourceCommands` takes local predicate
names without the `this/` prefix. It returns one decision per applicable
check. `normalizeForCommand` selects one of those checks and returns the two
prepared forms in that context. A rule hit chooses the lesser endpoint by
repair-observation size, digest and stable form. On a miss the endpoints
keep their structural forms.

```java
var decisions = CanonicalAlloyPipeline.compareSourceCommands(module, "p", "q");
var scoped = CanonicalAlloyPipeline.normalizeForCommand(leftGraph, rightGraph, ordinal);
boolean sameInCheck = scoped.sameForm();
String scopedForm = scoped.left().stableForm();
```

For normalized `List<NormalForm>` inputs, use `CanonicalDistance.prepare` and `CanonicalDistance.distance`. For internal ablation engines, `AlloyAstTermAdapter.fromPredicate` converts predicates to terms. The following example compares two terms directly.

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

[`Canonical.java`](../src/is/fivefivefive/CanDis/Canonical.java) · [`CanonicalAlloyPipeline.java`](../src/is/fivefivefive/CanDis/CanonicalAlloyPipeline.java) · [`AlloyAstTermAdapter.java`](../src/is/fivefivefive/CanDis/adapter/AlloyAstTermAdapter.java) · [`AblationEngine.java`](../src/is/fivefivefive/CanDis/core/egraph/AblationEngine.java) · [`CanonicalBacktranslatorTest.java`](../src/is/fivefivefive/CanDis/CanonicalBacktranslatorTest.java)

---

<a id="building-and-testing-workspace-changes"></a>

## 5. Building and Testing Workspace Changes

Build with JDK 17 and the producer's dependency order. Several JARs contain
overlapping packages. Download the [v3.8.5 JAR](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8.5/acgn-experiments.jar)
and check it against the [runtime manifest](../scripts/pipelines/v3.8.5.env).

```bash
python3 scripts/restore_java_artifacts.py
build_dir=$(mktemp -d)
jars=(lib/{AlloyASG-Release,slf4j-simple-2.0.20,commons-cli-1.11.0,json-java,slf4j-api-2.0.20,AlloyParser,AlloyASG,alloy}.jar)
deps="$(IFS=:; echo "${jars[*]}")"
find src -name '*.java' -type f | LC_ALL=C sort > "$build_dir/sources.txt"
javac --release 17 -encoding UTF-8 -cp "$deps" -d "$build_dir" @"$build_dir/sources.txt"
java -ea -cp "$build_dir:$deps" is.fivefivefive.CanDis.DependencyCompatibilityTest
```

### Local Smoke Runs & Direct Paired Invocation

```bash
# Four-stage workspace smoke run
ACGN_PIPELINE=workspace LIMIT=100 CAPABILITY_TARGET=2 ./scripts/run_experiments_serial.sh

# Direct paired run with diagnostic native replay (omit --diagnostic-operations for strict mode)
batch_dir=$(mktemp -d)
java -cp "$build_dir:$deps" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data "$batch_dir" --limit 2 --threads 2 --skip-rewards --diagnostic-operations
```

### Verification & CI Regression Commands

```bash
# Cold-cache serial runner check against the live v3.8.5 release JAR
test_dir=$(mktemp -d)
XDG_CACHE_HOME="$test_dir/cache" python3 -B scripts/test_serial_runner.py "$test_dir/run"

# Rewrite obligations and bounded Java controls
bash scripts/run_rewrite_rule_lean_checks.sh
bash scripts/run_bounded_ci_java_tests.sh
bash scripts/proven-rules/test.sh

# Whole-predicate proofs, guards and stable forms with Lean 4.36.0
bash scripts/predicate_rules/check.sh --development

# Recount the v3.8.5 study and check the paper tables
bash scripts/verify_v385_release.sh

# Check the original v3.8 regression cohorts
bash scripts/verify_v38_release.sh
```

The [CI workflow](../.github/workflows/bounded-ci.yml) includes a cold-cache
runner check, manifest validation and checks of v3.8 and v3.8.5 evidence.
To replay the command decisions from the reference sources, run
`bash scripts/proven-rules/replay-default-pool.sh`. For verification of
every archived temporal capture, follow the
[asset instructions](../docs/experimental-results/v3.8/reproduction.md#verify-the-release).

[Libraries and checksums](../lib/README.md) · [Serial regression assertions](../scripts/test_serial_runner.py) · [Memory attribution launcher](../scripts/run_canonical_memory_attribution.sh) · [Experiment diary](../docs/experiment-diary.md)
