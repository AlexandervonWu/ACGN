# Reproduce the v3.8 measurements

The [producer pins](../../../scripts/pipelines/v3.8.env) identify the commit, Java archive and metric versions. The [study receipt](headline/run-receipt.json) identifies the run and the [correction ledger](../../predicate-rules/reclassified.csv) records the 434 files moved out of the correct bin. Reference IDs, exclusions and comparison counts come from the corrected corpus.

The corrected cohort contains 18,778 correct and 42,820 incorrect pairs after excluding 4,482 identical ASTs. Every incorrect pair must have positive structural distance. Of the reclassified pairs, 303 receive a zero under the original check. Counterexamples occur at scope 17 for 241 pairs, at a different bitwidth for two pairs and at a later trace state for 60 pairs. The verifier checks command-scoped results separately from the structural distances.

## Verify the release

Run these commands from the root of a full release checkout. Use Python 3.11.4 or later. The proof and Java tests also need JDK 17 and Lean 4.36.0 through Elan. The development test follows the original examples through the correction ledger.

```bash
python3 -B docs/experimental-results/v3.8/verify.py --repo .
bash scripts/predicate_rules/check.sh --development
```

For the complete temporal check, download the [measured JAR](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/acgn-experiments.jar) and [temporal witness ZIP](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/acgn-v3.8-temporal-witnesses.zip) into one directory. Set `ASSETS` to that directory. This command checks both asset hashes and reads every archived temporal capture.

```bash
python3 -B docs/experimental-results/v3.8/verify.py --repo . --assets "$ASSETS"
```

The [comparison replay](comparison-reduction/README.md) reproduces the oracle comparisons and the ranking analysis separately. The [native replay guide](native/README.md) explains what the compact records establish and how to replay individual comparisons. The [reference audit](reference-scalars/summary.json) counts every unordered pair in each invariant pool. Both audits compare the Fast and Certified scores from independent source preparation.

## Build the measured producer

The remaining blocks use one Bash session on Linux. Start at the release root. Set `ACGN_REPRO_ROOT` to a writable directory outside the checkout with enough room for the source, raw rankings and witnesses. The measured supervisor required 12 GiB of available memory at startup and 6 GiB during execution. It reserved 32 GiB on the results volume and 10 GiB on the control volume. The plotting step uses Matplotlib and NumPy.

```bash
set -euo pipefail
release=$(git rev-parse --show-toplevel)
bundle="$release/docs/experimental-results/v3.8"
code="$bundle/headline/reproduction"
source "$release/scripts/pipelines/v3.8.env"
: "${producer_commit:?}" "${jar_sha256:?}" "${ACGN_REPRO_ROOT:?}"
run=$(mktemp -d "$(realpath "$ACGN_REPRO_ROOT")/acgn-v38.XXXXXXXX")
repo="$run/producer"
git clone --quiet --no-checkout "$release" "$repo"
git -C "$repo" checkout --quiet --detach "$producer_commit"
cd "$repo"
test "$(git rev-parse HEAD:classified-data)" = d6190687c0fae8153d86f8cc398a35adbf7e94c9
test "$(git rev-parse HEAD:synthetic-data/slot-typing-grid)" = 2627b069f2e48599dff1d941dfdd771b8027cc37

unset JAVA_TOOL_OPTIONS JDK_JAVA_OPTIONS _JAVA_OPTIONS CLASSPATH
jdk_bin=$(dirname "$(readlink -f "$(command -v javac)")")
"$jdk_bin/java" -version
"$jdk_bin/javac" -version
cp_deps=$(python3 -B - "$bundle" "$producer_commit" "$jar_sha256" <<'PY'
import hashlib, json, os, sys
from pathlib import Path
root = Path(sys.argv[1]) / "headline"
receipt = json.loads((root / "run-receipt.json").read_bytes())
entries = json.loads((root / "reproduction/dependencies.json").read_bytes())
if (receipt["git"]["commit"], receipt["experimentJar"]["sha256"]) != tuple(sys.argv[2:]):
    raise SystemExit("Producer pins differ from the measured receipt")
if sorted(entries, key=lambda d: d["path"]) != receipt["dependencies"]:
    raise SystemExit("Different runtime dependencies")
for entry in entries:
    path = Path(entry["path"])
    if hashlib.sha256(path.read_bytes()).hexdigest() != entry["sha256"]:
        raise SystemExit(f"Changed dependency {path}")
print(os.pathsep.join(str(Path(d["path"]).resolve()) for d in entries))
PY
)
out="$run/artifacts"
mkdir -p "$out/build" "$run/classes" "$run/tmp" "$run/bin"
git ls-files src | LC_ALL=C sort | grep '\.java$' > "$run/sources.txt"
"$jdk_bin/javac" -J-Xmx512m --release 17 -encoding UTF-8 -cp "$cp_deps" \
  -d "$run/classes" @"$run/sources.txt"
jar="$out/build/acgn-experiments.jar"
"$jdk_bin/jar" --create --file "$jar" --date=2000-01-01T00:00:00Z -C "$run/classes" .
printf '%s  %s\n' "$jar_sha256" "$jar" | sha256sum -c -
```

Some dependencies expose overlapping package names. Preserve the measured classpath order when a helper requests `lib/*`. This wrapper runs the same JDK for the archived controls, Slotted replay and synthetic grid.

```bash
export ACGN_REPRO_CP="$cp_deps" ACGN_REPRO_JDK_BIN="$jdk_bin"
cat > "$run/bin/ordered-jdk" <<'PY'
#!/usr/bin/env python3
import os, sys
from pathlib import Path
args = sys.argv[1:]
deps = os.environ["ACGN_REPRO_CP"].split(os.pathsep)
for i, flag in enumerate(args[:-1]):
    if flag in ("-cp", "-classpath", "--class-path"):
        paths = []
        for item in args[i + 1].split(os.pathsep):
            if item.endswith("/*"):
                folder = Path(item[:-2])
                if {p.name for p in folder.glob("*.jar")} != {Path(p).name for p in deps}:
                    raise SystemExit(f"Unexpected dependency directory {folder}")
                paths.extend(deps)
            else:
                paths.append(item)
        args[i + 1] = os.pathsep.join(paths)
name = Path(sys.argv[0]).name
os.execv(str(Path(os.environ["ACGN_REPRO_JDK_BIN"]) / name), [name, *args])
PY
chmod +x "$run/bin/ordered-jdk"
ln -s ordered-jdk "$run/bin/java"
ln -s ordered-jdk "$run/bin/javac"
export PATH="$run/bin:$PATH" TMPDIR="$run/tmp" ACGN_EXPERIMENT_JAR="$jar"
export JAVA_TOOL_OPTIONS="-Xmx1g -XX:ActiveProcessorCount=16 -Djava.io.tmpdir=$TMPDIR"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MPLCONFIGDIR="$run/tmp/matplotlib"
```

## Reproduce the five stages

Stage 1 and the calibration controls used the [original plan](stage1-planned-commands.txt). The [original manifest](headline/reproduction/stage1-manifest.json) records the two completed stages at the time of the restart. Its overall status remains `running` because the supervisor had begun Stage 2. The [continuation](headline/run-receipt.json) verifies the original manifest, JAR, commands and output digests, then runs Stage 2 from the first input with a 12 GiB JVM heap and a 16 GiB service limit. Its default heap remains 6 GiB. The instructions below reproduce both stages from scratch with those same per-stage budgets.

The archived positive and SAT controls are a separate calibration set. The driver verifies the archived module hashes and runs the current reader on the original commands. These modules never supply reference IDs or expected distances to the new study.

```bash
archive="$run/control-fixtures"
mkdir "$archive"
ln -s "$repo/docs" "$archive/docs"
python3 -B - "$code/historical-inputs.json" "$archive" <<'PYDATA'
import hashlib, json, sys
from pathlib import Path
pins = json.loads(Path(sys.argv[1]).read_bytes())["sha256"]
for name in ("SHA256SUMS", "references.jsonl.gz", "pairs.csv.gz", "summary.json", "question-pools.csv"):
    item = "docs/experimental-results/2026-11-25/" + name
    if hashlib.sha256((Path(sys.argv[2]) / item).read_bytes()).hexdigest() != pins[item]:
        raise SystemExit(f"Changed control {name}")
PYDATA
ln -s "$repo/lib" "$archive/lib"
cp "$code/PooledReplay.java" "$run/PooledReplay.java"
```

The [study plan](headline/reproduction/plan.json) records the budgets. The paired run checks native actions or temporal blocks. The augmenter ranks each incorrect submission, emits the normalized pool forms and records direct structural and command decisions separately. The next stages run the seven natural arms, bounded semantic checks, capability families, natural slot-typing arms and the synthetic grid. The following plan runs the producers with a fresh local manifest. The recorded supervisor and service files in the bundle document the original workstation.

```bash
dataset="$repo/classified-data"
seed=55520260811
manifest="$out/run-manifest.json"
cat > "$run/stages.sh" <<'PLAN'
package=is.fivefivefive.CanDis
natural=(java -Xmx6g -XX:+ExitOnOutOfMemoryError -cp "$jar:$cp_deps")
suite="$package.EGraphAblationSuite"
ablation="$out/egraph_ablation"
capability="$out/capability_benchmark"
python3 -B "$code/replay-controls.py" "$archive" "$jar" "$out/historical-native-controls"
"${natural[@]}" "$package.CanonicalBatchTest" "$dataset" "$out/distance_results" \
  --threads 16 --reward-pool 100 --diagnostic-operations
java -Xmx12g -XX:+ExitOnOutOfMemoryError -cp "$jar:$cp_deps" \
  "$package.Alloy4FunAugmenter" "$dataset" "$out/alloy4fun-augmented" \
  --threads 16 --reward-pool 100
python3 -B "$code/check-ranking-scores.py" "$repo" "$out" "$out/ranking-score-parity"
"${natural[@]}" "$suite" --input "$dataset" --output "$ablation" --threads 16 --max-heap 6g --seed "$seed"
"${natural[@]}" "$package.EGraphSemanticSoundnessCheck" --input "$dataset" --results "$ablation" --threads 16
python3 -B scripts/publication_manifest.py bind-semantic --manifest "$manifest" \
  --results "$ablation" --checker-source src/is/fivefivefive/CanDis/EGraphSemanticSoundnessCheck.java
"${natural[@]}" "$package.CapabilityBenchmark" --generate --dataset "$dataset" \
  --output "$capability" --target 500 --seed "$seed"
"${natural[@]}" "$package.CapabilitySoundnessCheck" --root "$capability" --per-subtype 1
"${natural[@]}" "$suite" --input "$capability/models" --output "$capability/arms" \
  --threads 16 --max-heap 6g --seed "$seed"
"${natural[@]}" "$package.CapabilityBenchmark" --report --dataset "$dataset" --output "$capability" \
  --natural "$ablation" --target 500 --seed "$seed"
"${natural[@]}" "$suite" --slot-typing --input "$dataset" --output "$out/slot-typing-natural" \
  --threads 16 --max-heap 6g --seed "$seed"
python3 -B "$code/check-slotted-reference.py" "$repo" "$out"
python3 -B scripts/run_slot_typing_synthetic.py --dataset "$repo/synthetic-data/slot-typing-grid" \
  --output "$out/slot-typing-synthetic" --workers 8 --heap 768m --timeout-seconds 300 \
  --seed 20261107 --min-available-gib 6 --min-free-disk-gib 32
python3 -B scripts/plot_slot_typing_grid.py --run "$out/slot-typing-synthetic" \
  --output "$out/slot-typing-figures"
PLAN
python3 -B scripts/publication_manifest.py create --manifest "$manifest" --repo "$repo" \
  --dataset "$dataset" --jar "$jar" --commands "$run/stages.sh" --workers 16 --heap 6g \
  --seed "$seed" --capability-target 500 --limit 0 --reward-pool 100
source "$run/stages.sh"
python3 -B scripts/publication_manifest.py finalize --manifest "$manifest"
python3 -B scripts/publication_manifest.py verify --manifest "$manifest" --require-complete
```

Check that the fresh reference inventory and both directed score arrays agree with the published rows, allowing a different submission order. A new run has its own ID and timings. Each synthetic timeout remains a recorded observation.

```bash
python3 -B - "$bundle/headline" "$out/ranking-score-parity" <<'PY'
import gzip, hashlib, json, sys
from pathlib import Path
published, measured = map(Path, sys.argv[1:])
def ledger(file):
    records = {}
    with gzip.open(file, "rt") as stream:
        for path, ids, fast, certified in map(json.loads, stream):
            if path in records or not ids or len(ids) != len(fast) or fast != certified or min(fast) <= 0:
                raise SystemExit(f"Invalid ranking for {path}")
            records[path] = hashlib.sha256(json.dumps([ids, fast]).encode()).digest()
    return records
with gzip.open(published / "inputs/references.jsonl.gz") as a, gzip.open(measured / "references.jsonl.gz") as b:
    if list(map(json.loads, a)) != list(map(json.loads, b)):
        raise SystemExit("Reference selection changed")
if ledger(published / "ranking-scores.jsonl.gz") != ledger(measured / "ranking-scores.jsonl.gz"):
    raise SystemExit("Directed score mismatch")
print("Verified every directed ranking against the published cohort")
PY
```

## Replay the complete regression cohorts

The [native replay](native/README.md) verifies each source, selected predicate and expected distance before comparing ordered programs. This sequential version uses a fresh JVM per shard. It requires additional space for the extracted temporal files and all replay outputs. The published supervisor ran up to 29 workers and adapted to available memory.

```bash
unset JAVA_TOOL_OPTIONS
python3 -B "$release/scripts/predicate_rules/package_regressions.py" --check \
  --repo "$repo" --jar "$jar" --witnesses "$ASSETS/acgn-v3.8-temporal-witnesses.zip"
mkdir "$run/temporal" "$run/native"
unzip -q "$ASSETS/acgn-v3.8-temporal-witnesses.zip" -d "$run/temporal"
shards=$(python3 -B -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["shards"]))' \
  "$bundle/native/cohort/manifest.json")
for ((i=0; i<shards; i++)); do
  python3 -B "$bundle/native/replay_shard.py" "$i" "$run/native/$i" \
    --repo "$repo" --jar "$jar" --witnesses "$run/temporal"
done
```

The [pool worker](reference-scalars/PoolScalars.java) takes the recorded endpoint IDs and recomputes both structural distances independently. Its output contains the left ID, right ID, Fast score and Certified score. Use the same classpath for compilation and execution. This command uses a single JVM for all reference pairs.

```bash
audit="$bundle/reference-scalars"
mkdir "$run/scalar-classes"
javac --release 17 -encoding UTF-8 -proc:none -cp "$jar:$cp_deps" \
  -d "$run/scalar-classes" "$audit/PoolScalars.java"
gzip -dc "$audit/scores.tsv.gz" | cut -f1,2 > "$run/endpoints.tsv"
printf '%s\t%s\n' "$run/endpoints.tsv" "$run/scalars.tsv" |
  java -Xms120m -Xmx2100m -Dacgn.pool.cache=16 -XX:+UseParallelGC \
    -XX:ParallelGCThreads=1 -XX:ActiveProcessorCount=1 -cp "$run/scalar-classes:$jar:$cp_deps" \
    is.fivefivefive.CanDis.PoolScalars "$dataset" "$audit/reference-catalog.tsv"
gzip -dc "$audit/scores.tsv.gz" | cmp - "$run/scalars.tsv"
```
