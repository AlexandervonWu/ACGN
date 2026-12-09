# Reproduce the v3.7 measurements

Use a full release checkout for the recorded ledgers and a clean checkout of the measured producer for execution. The ordered-repair producer is `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d`. Its independently rebuilt JAR has SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`. The commands read those two values from the headline receipt. The earlier comparison used `68d6a5150883fdabf05f294a6e50e5caa96c6800` and JAR `fee6e6754ff4853a3773d9a7d79d68aa5ffe3573abd24176174c86a3eb7111b7`. The commands below use Bash on Linux and a POSIX filesystem. The measured build used Ubuntu OpenJDK 17.0.21.1+2-1-24.04.1, Python 3.12.3 and a 32-logical-CPU host. The natural stages requested 16 workers and a 6 GiB maximum heap. For a timing comparison record the host, available memory, worker count and heap settings. [Build and corpus identity](headline/run-receipt.json) · [Resource change](verification/heap-incident.json)

The producer declares `canonical-alloy-pipeline-v45-projected-support`, `typed-fast-distance-v53-local-target-block-order` and `certified-fast-rewrite-repair-distance-v36-projected-support`. The earlier projected-column and declaration-replay producers both used `typed-fast-distance-v52-projected-support`. The intermediate control at `28621cc2863742a7bb260411f938510a2987a97f` declared `canonical-alloy-pipeline-v44-actual-support`, `typed-fast-distance-v51-actual-support` and `certified-fast-rewrite-repair-distance-v35-actual-support`. Its paired, ranking, seven-arm, capability and natural slot results remain a comparator. The historical gate stopped the run on ten lost prior structural reference matches before synthetic timing. Its native registration was canceled before enrollment. The shared ablation rule set is `canonical-equivalences-v4-current-universe`. The prepatch run recorded `canonical-alloy-pipeline-v43-rexgen-relations`, `typed-fast-distance-v50-rexgen-relations`, `certified-fast-rewrite-repair-distance-v34-rexgen-relations` and `canonical-equivalences-v3-explicit-laws`, respectively. Inspect the diagnostic JSON header and each arm’s `manifest.json` to compare executions.

## Build the measured JAR

Run from the release repository root. Set `ACGN_REPRO_ROOT` to an existing directory with room for the requested experiment. The synthetic worker checked for 32 GiB of free disk and 6 GiB of available memory before assigning work. The full natural run also needs space for its raw rankings. Each block below continues in the same shell.

```bash
set -euo pipefail
release=$(git rev-parse --show-toplevel)
bundle="$release/docs/experimental-results/v3.7"
: "${ACGN_REPRO_ROOT:?Set this to a directory for the new run}"
run=$(mktemp -d "$(realpath "$ACGN_REPRO_ROOT")/acgn-v37.XXXXXXXX")
repo="$run/producer"
pin=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["git"]["commit"])' "$bundle/headline/run-receipt.json")
jarsha=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["experimentJar"]["sha256"])' "$bundle/headline/run-receipt.json")
git clone --quiet --no-checkout "$release" "$repo"
git -C "$repo" checkout --quiet --detach "$pin"
cd "$repo"
test "$(git rev-parse HEAD:classified-data)" = 7c70211db739ab913d78b030d11d90b58c57df6c
test "$(git rev-parse HEAD:synthetic-data/slot-typing-grid)" = 2627b069f2e48599dff1d941dfdd771b8027cc37

jdk_bin=$(dirname "$(readlink -f "$(command -v javac)")")
"$jdk_bin/javac" -version
"$jdk_bin/java" -version
libs=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar
      json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
deps=("${libs[@]/#/$repo/lib/}")
cp_deps=$(IFS=:; echo "${deps[*]}")
python3 - "$bundle/headline/run-receipt.json" <<'PY'
import hashlib, json, sys
from pathlib import Path
for record in json.loads(Path(sys.argv[1]).read_bytes())["dependencies"]:
    path = Path(record["path"])
    if hashlib.sha256(path.read_bytes()).hexdigest() != record["sha256"]:
        raise SystemExit(f"Changed dependency {path}")
PY
mkdir "$run/classes"
git ls-files 'src/*.java' | LC_ALL=C sort > "$run/sources.txt"
"$jdk_bin/javac" -J-Xmx512m --release 17 -encoding UTF-8 -cp "$cp_deps" \
    -d "$run/classes" @"$run/sources.txt"
jar="$run/acgn-experiments.jar"
"$jdk_bin/jar" --create --file "$jar" --date=2000-01-01T00:00:00Z -C "$run/classes" .
printf '%s  %s\n' "$jarsha" "$jar" | sha256sum -c -
```

The library order above is also the order used for execution. Several JARs expose overlapping Java package names. Shell glob order or the JVM's enumeration of `lib/*` can select different classes. The synthetic runner copies its libraries and uses a wildcard when it recompiles the producer. The following small wrapper supplies the measured order for both `javac` and `java` when that runner invokes them.

```bash
export ACGN_REPRO_CP="$cp_deps" ACGN_REPRO_JDK_BIN="$jdk_bin"
mkdir "$run/bin" "$run/tmp"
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
export PATH="$run/bin:$PATH" TMPDIR="$run/tmp"
export JAVA_TOOL_OPTIONS="-Xmx1g -XX:ActiveProcessorCount=16 -Djava.io.tmpdir=$TMPDIR"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MPLCONFIGDIR="$run/tmp/matplotlib"
```

## Natural, capability and synthetic stages

The first two commands generate the canonical distances and the full reference ranking. The third runs the seven-arm natural ablation, followed by its Alloy semantic checks. The fourth stage generates the capability cohort, checks one model per subtype, runs the seven arms and builds its report using the natural results. The fifth stage runs the two natural slot-typing arms and the 1,080-trial synthetic grid. Use the output paths below for the raw per-pair scores, commands and timing data. [Natural and synthetic results](README.md) · [Pipeline classes](../../../src/is/fivefivefive/CanDis) · [Synthetic runner](../../../scripts/run_slot_typing_synthetic.py)

```bash
out="$run/artifacts"
mkdir "$out"
dataset="$repo/classified-data"
package=is.fivefivefive.CanDis
seed=55520260811
natural=(java -Xmx6g -XX:+ExitOnOutOfMemoryError -cp "$jar:$cp_deps")
suite="$package.EGraphAblationSuite"
ablation="$out/egraph_ablation"
capability="$out/capability_benchmark"
"${natural[@]}" "$package.CanonicalBatchTest" "$dataset" "$out/distance_results" \
    --threads 16 --reward-pool 100 --diagnostic-operations
"${natural[@]}" "$package.Alloy4FunAugmenter" "$dataset" "$out/alloy4fun-augmented" \
    --threads 16 --reward-pool 100
"${natural[@]}" "$suite" --input "$dataset" --output "$ablation" --threads 16 --max-heap 6g --seed "$seed"
"${natural[@]}" "$package.EGraphSemanticSoundnessCheck" --input "$dataset" --results "$ablation" --threads 16
"${natural[@]}" "$package.CapabilityBenchmark" --generate --dataset "$dataset" \
    --output "$capability" --target 500 --seed "$seed"
"${natural[@]}" "$package.CapabilitySoundnessCheck" --root "$capability" --per-subtype 1
"${natural[@]}" "$suite" --input "$capability/models" --output "$capability/arms" \
    --threads 16 --max-heap 6g --seed "$seed"
"${natural[@]}" "$package.CapabilityBenchmark" --report --dataset "$dataset" --output "$capability" \
    --natural "$ablation" --target 500 --seed "$seed"
"${natural[@]}" "$suite" --slot-typing --input "$dataset" --output "$out/slot-typing-natural" \
    --threads 16 --max-heap 6g --seed "$seed"
python3 -B "$repo/scripts/run_slot_typing_synthetic.py" --dataset "$repo/synthetic-data/slot-typing-grid" \
    --output "$out/slot-typing-synthetic" --workers 8 --heap 768m --timeout-seconds 300 \
    --seed 20261107 --min-available-gib 6 --min-free-disk-gib 32
python3 -B "$repo/scripts/plot_slot_typing_grid.py" --run "$out/slot-typing-synthetic" \
    --output "$out/slot-typing-figures"
```

Plotting uses Matplotlib and NumPy. The measured study also ran historical rank witnesses, score parity, slotted reference-pool checks and manifest verification alongside these producers. The published receipt lists the commands and their artifact bindings. To check the full published scalar, cohort and native evidence from the release checkout, run `python3 -B "$bundle/verify.py" --repo "$release"`. [Release bundle verifier](verify.py) · [Headline verifier](headline/verify_headline.py)

## Reproduce a native shard

The native cohort contains 1,059 shards of directed student-to-reference comparisons. The measured worker and plan builder have SHA-256 `d6eaa295c5351d82fe2c159d20f61f523fec671b4f02443a5102c8c65afed711` and `ef1fe12e9193e754960bfe96bf452dcab454c277b8e6fbb51f84de04bfb08922`, respectively. Their sources are shared with the v3.5 release. The v3.7 replay helper reconstructs a shard's original submission and reference roles from the v3.6 raw ledger, uses v3.7 scores and catalog source hashes, and checks the resulting input and execution-plan hashes against the v3.7 registration. A selected ordinal runs only after these two full-shard checks. [Native worker](../v3.5/native/reproduce/runner/ExhaustiveNativeReplay.java) · [Plan builder](../v3.5/native/reproduce/runner/plans.py) · [Shard replay](native/replay_shard.py)

```bash
unset JAVA_TOOL_OPTIONS
python3 -B "$bundle/native/replay_shard.py" 0 "$run/native-one" \
    --jar "$jar" --repo "$repo" --ordinal 0
python3 -B "$bundle/native/replay_shard.py" 0 "$run/native-shard-0000" \
    --jar "$jar" --repo "$repo"
```

The worker parses the hashed Alloy sources and checks both engines' endpoint correspondence, certificates, replay, distances and ordered native programs. The helper compares the results with the recorded v3.7 mode, program length and both engines' committed digest. Isolated JVMs can allocate different temporal occurrence IDs. For a temporal shard, supply `--witnesses /path/to/v37-temporal-witnesses`, a directory or zip of `shard-NNNN/ORDINAL.json.gz` members. A changed digest is accepted only when a single nonzero shift agrees with both endpoint ownership tables, all other effects agree, and translating in both directions reproduces the original digests. The full census used up to 29 workers, each initially configured with a 160 MiB initial heap, a 400 MiB maximum heap and a two-reference cache. Shard replay uses one worker. [Occurrence comparison](native/verify_comparison.py)

As a bounded control, the one-row procedure was run with the prepatch v3.7 JAR on historical shard 0000, ordinal 0, using the v3.6 score ledger. Both arms measured 3 and reproduced the ordered flat digest `f4b6d5294622b29fd5ee8a2a11f6cff5daeb9bdf033f0ba01f2bcd1d7f707999`. Changing only the expected Certified score to 4 produced `checked=false` and a native incident. The two independently measured programs still agreed on distance 3.

## Verify the historical comparisons

Run the portable verifier from a release checkout with Git and Python 3.11.4 or newer. The headline and native producer receipts must identify the same corrected commit, JAR and headline run. The verifier compares four earlier scalar cohorts. The published v3.6 study, prepatch v3.7 study at `68d6a515`, and projected-support study at `4c472e5b` completed all five stages. The intermediate study at `28621cc2` completed its natural enrollment and stopped at its historical retention gate. It reconstructs each run’s pinned source from Git and authenticates its shared corpus and libraries against that run’s receipt. It also checks every one of the twelve prepatch reference matches lost at the intermediate commit against the projected-support outcome. Each comparison includes every direct student score, within-pool structural zero, pool size and ordered ranking score. The arm review checks seven natural arms, all seven capability arms, both natural slot-typing arms and 132,032 Slotted reference pairs for each comparator. The completed v3.6, prepatch and projected-support studies supply the 1,080 synthetic trials per comparison. The intermediate receipt records zero synthetic trials. Every arm’s archived CSV is checked against its producer’s full manifest before the verifier recounts score changes and lost zeros. [Portable verifier](verify.py) · [Arm review verifier](verify_arms.py)

```bash
python3 -B "$bundle/verify.py" --repo "$release"
python3 -B "$bundle/verify.py" --repo "$release" \
    --v36-witnesses /path/to/v36-temporal-witnesses.zip \
    --v37-witnesses /path/to/v37-temporal-witnesses
```

The first invocation verifies the full scalar enumeration and both engines’ ordered commitments from the portable bundle. The second additionally recomputes the classifications for temporal commitments that changed, using source-bound occurrence tables in the original captures. Each input may be a directory or a zip whose members are named `shard-NNNN/ORDINAL.json.gz`. Both release receipts record the archive digests. The corrected asset is `acgn-v3.7-temporal-witnesses.zip`. Its members are the exact bytes from the measured producer’s `run/results/temporal-witnesses` directory. [Corrected capture receipt](native/temporal-witnesses.json) [Historical capture receipt](../v3.6/native/temporal-witnesses.json) · [Native comparison verifier](native/verify_comparison.py)

To check a historical source in isolation, use the same release verifier on the archived compact. It runs `git archive` at the recorded full commit for the Java sources, original Slotted control and synthetic grid. It verifies the shared classified corpus and dependency bytes against that commit’s measurement receipt. The prepatch command executes its original immutable five-stage checker. The intermediate command verifies the completed stages and the retained historical failure. [Intermediate control and reference matches](intermediate-control/README.md)

```bash
python3 -B "$bundle/verify.py" --repo "$release" --historical-headline "$bundle/prepatch-headline"
python3 -B "$bundle/verify.py" --repo "$release" --historical-headline "$bundle/intermediate-headline"
```

## Reproduce the replay correction controls

The projected-support comparator used commit `4c472e5b4b7e58bc9a10dcf69fb8d039902598aa` and JAR SHA-256 `7ba80c7e05dd831b4ebaed0b6c57d0e3821bbe7f5da273499c996bafd3d04da8`. The declaration-replay comparator used commit `26fca8c6ce90f2090c7338e7acf9085431d1396c` and JAR SHA-256 `dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b`. Its completed natural experiment provides an independent baseline for the change in ordered repairs. Distinct commit, JAR, natural run ID and native UUID identify each observation. The five stages were enrolled independently under each binary. The comparison checks recorded student decisions, within-pool structural and scoped decisions, all 1,894,168 directed Fast and Certified rankings, historical native checks and 592,882 scalar arm observations. Timings and success/timeout transitions are retained for every synthetic run. The raw natural stage manifests remain distinct. The release contains the compact scalar ledgers and compressed timing-bearing arm CSVs. Identical compact files share Git objects. [Same-score verifier](projected_scores.py) · [Projected-support comparison](comparison-projected/same-scores.json) · [Declaration-replay comparison](comparison-replay/same-scores.json)

The projected native producer stopped after two `MISSING_DECLARATIONSLICE` incident records. Its complete shard receipts cover 211,789 MATCHED rows. Unfinished shards have no completion credit. The release keeps the original complete rows and receipts in a compressed archive and compares both ordered program commitments with the corrected census. The release includes the exact older captures for every reported occurrence translation, for the projected run, the 333 completed 26fc official shards and the separate 726-shard 26fc diagnostic. Each original file is checked against the historical raw row and both ordered program commitments. The capture receipt lists the byte sizes, digests and member counts of the deterministic ZIP segments, including zero counts for origins without exceptions. Supply the final witness ZIP to reconstruct both sides of these comparisons. [Historical exception capture receipts](native/historical-temporal/receipt.json) · [Capture verifier](native/historical_captures.py) · [Previous registration](projected-control/receipt.json) · [Partial-shard verification](native/verify_projected.py)

```bash
python3 -B "$bundle/verify.py" --repo "$release" --historical-headline "$bundle/projected-headline"
python3 -B "$bundle/verify.py" --repo "$release" --historical-headline "$bundle/replay-headline"
python3 -B "$bundle/verify.py" --repo "$release" \
    --v37-witnesses /path/to/acgn-v3.7-temporal-witnesses.zip
```

At `26fca8c6`, a separate 5,634-case diagnostic covers all 1,702 directed selectors of shard 1017, the first, middle and last ordinal of every other shard, 169 binder-focused selections, and 650 stratified historical score changes. Overlap is counted once. The stored plans retain the original score, endpoint source hashes, predicate roles, and a map to the prior shard and ordinal. The verifier authenticates the source hashes, original ordinals and all four selection strata against the historical raw selectors and scalar ledgers. The final census checker compares both ordered programs to each assay result. Any nonliteral temporal change requires both source-bound occurrence tables to reconstruct each other’s program digest. The archive retains the two captures for each such change. Four worker JVMs with a 400 MiB heap each can run the six diagnostic batches. The controls have no enrollment credit in the final census. [Diagnostic selector receipt](verification/replay-diagnostic/registration.json) · [Source-bound native controls](verification/native-replay-controls/README.md)

```bash
python3 -B "$bundle/native/replay_diagnostic.py" verify "$bundle"
# Build this historical JAR using the replay-headline/run-receipt.json pins in the build procedure above.
: "${JAR_26FC:?Set to the 26fca8c6 historical JAR}"
python3 -B "$bundle/native/replay_diagnostic.py" run "$bundle" "$repo" "$JAR_26FC" "$run/replay-diagnostic" --workers 4
```

The 17,073-pair preflight of the ordered-repair producer includes the 5,634 selectors above. Its archive preserves each original corpus ordinal and both ordered-program commitments. A second control covers the entire `productionLineNew/inv2` comparison cohort. Both can be checked from the release checkout. [Ordered-repair preflight](verification/ordered-repair-preflight/README.md) · [Production-line controls](verification/target-block-controls/README.md)
