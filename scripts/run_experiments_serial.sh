#!/usr/bin/env bash
set -euo pipefail

# Full structural reproduction, deliberately serialized:
#   CanonicalBatchTest -> Alloy4FunAugmenter -> Ablation -> Capability
#
# Environment overrides:
#   ACGN_RUN_ROOT, DATASET, DISTANCE_OUTPUT, AUGMENTED_OUTPUT, ABLATION_OUTPUT,
#   CAPABILITY_OUTPUT, SERIAL_SUMMARY, THREADS, MAX_HEAP, AUGMENTER_HEAP,
#   CAPABILITY_TARGET, SEED, LIMIT, REWARD_POOL.
#   The default uses measured CanDis v3.8.5. Set ACGN_PIPELINE to v3.4, v3.5,
#   v3.6-preview, v3.6, v3.7, v3.8, v3.8.2, v3.8.3, v3.8.4 or workspace to select another release or build local sources.
#   ACGN_EXPERIMENT_JAR selects a caller-provided JAR.
# Rewarder uses 100 instances by default for the first two stages. Set
# REWARD_POOL=0 only for an explicitly reward-free structural smoke run.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR=""

# Keep an explicit global cap unless the caller selects a separate ranking heap.
AUGMENTER_HEAP="${AUGMENTER_HEAP:-${MAX_HEAP:-}}"
MAX_HEAP="${MAX_HEAP:-8g}"
CAPABILITY_TARGET="${CAPABILITY_TARGET:-500}"
SEED="${SEED:-55520260811}"
REWARD_POOL="${REWARD_POOL:-100}"

logical_cores="$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf '1')"
THREADS="${THREADS:-$logical_cores}"
if (( THREADS > 16 )); then
  THREADS=16
fi

reward_args=(--skip-rewards)
if ! [[ "$REWARD_POOL" =~ ^[0-9]+$ ]]; then
  printf 'REWARD_POOL must be a nonnegative integer\n' >&2
  exit 2
fi
if (( REWARD_POOL > 0 )); then
  reward_args=(--reward-pool "$REWARD_POOL")
fi

limit_args=()
if [[ -n "${LIMIT:-}" ]]; then
  if ! [[ "$LIMIT" =~ ^[1-9][0-9]*$ ]]; then
    printf 'LIMIT must be a positive integer\n' >&2
    exit 2
  fi
  limit_args=(--limit "$LIMIT")
fi

stage() {
  printf '\n[%s] %s\n' "$(date --iso-8601=seconds)" "$1"
}

fail() {
  printf 'Serial experiment validation failed: %s\n' "$1" >&2
  exit 1
}

pipeline_root="$ROOT"
measured=false
ordered_classpath=false
canonical_pipeline_version=""
fast_metric_version=""
certified_metric_version=""
rule_set_version=""
comparison_version=""
if [[ -n "${ACGN_EXPERIMENT_JAR:-}" ]]; then
  [[ -z "${ACGN_PIPELINE:-}" ]] || fail "select either ACGN_PIPELINE or ACGN_EXPERIMENT_JAR"
  [[ -f "$ACGN_EXPERIMENT_JAR" ]] || fail "ACGN_EXPERIMENT_JAR is missing: $ACGN_EXPERIMENT_JAR"
  ACGN_EXPERIMENT_JAR="$(realpath -e -- "$ACGN_EXPERIMENT_JAR")"
  pipeline="custom JAR"
else
  pipeline="${ACGN_PIPELINE:-v3.8.5}"
  case "$pipeline" in
    v3.4|v3.5|v3.6-preview|v3.6|v3.7|v3.8|v3.8.2|v3.8.3|v3.8.4|v3.8.5)
      measured=true
      source "$ROOT/scripts/pipelines/$pipeline.env"
      for key in canonical_pipeline_version fast_metric_version certified_metric_version; do
        [[ -n "${!key}" ]] || fail "missing $key pin for $pipeline"
      done
      if [[ "$pipeline" == v3.8 || "$pipeline" == v3.8.2 || "$pipeline" == v3.8.3 || "$pipeline" == v3.8.4 || "$pipeline" == v3.8.5 ]]; then
        ordered_classpath=true
        [[ -n "$comparison_version" ]] || fail "missing command comparison pin for $pipeline"
      fi
      if [[ "$pipeline" == v3.7 ]] || "$ordered_classpath"; then
        [[ -n "$rule_set_version" ]] || fail "missing shared ablation rule set pin for $pipeline"
      fi
      runtime="$("$ROOT/scripts/prepare_measured_runtime.sh" "$pipeline")"
      pipeline_root="$runtime/source"
      ACGN_EXPERIMENT_JAR="$runtime/acgn-experiments.jar"
      ;;
    workspace) ;;
    *) fail "unknown ACGN_PIPELINE '$pipeline' (expected v3.4, v3.5, v3.6-preview, v3.6, v3.7, v3.8, v3.8.2, v3.8.3, v3.8.4, v3.8.5 or workspace)" ;;
  esac
fi
if "$ordered_classpath"; then
  AUGMENTER_HEAP="${AUGMENTER_HEAP:-12g}"
else
  AUGMENTER_HEAP="${AUGMENTER_HEAP:-$MAX_HEAP}"
fi
# Resolve caller paths before changing to the pipeline revision.
DATASET="$(realpath -e -- "${DATASET:-$pipeline_root/classified-data}")"
if [[ -z "${ACGN_RUN_ROOT:-}" ]] && [[ -z "${DISTANCE_OUTPUT:-}" || -z "${AUGMENTED_OUTPUT:-}" ||
      -z "${ABLATION_OUTPUT:-}" || -z "${CAPABILITY_OUTPUT:-}" || -z "${SERIAL_SUMMARY:-}" ]]; then
  runs_dir="${XDG_STATE_HOME:-$HOME/.local/state}/acgn-experiments"
  mkdir -p -- "$runs_dir"
  ACGN_RUN_ROOT="$(mktemp -d "$runs_dir/serial.XXXXXXXX")"
fi
DISTANCE_OUTPUT="$(realpath -m -- "${DISTANCE_OUTPUT:-$ACGN_RUN_ROOT/distance_results}")"
AUGMENTED_OUTPUT="$(realpath -m -- "${AUGMENTED_OUTPUT:-$ACGN_RUN_ROOT/alloy4fun-augmented}")"
ABLATION_OUTPUT="$(realpath -m -- "${ABLATION_OUTPUT:-$ACGN_RUN_ROOT/egraph_ablation}")"
CAPABILITY_OUTPUT="$(realpath -m -- "${CAPABILITY_OUTPUT:-$ACGN_RUN_ROOT/capability_benchmark}")"
SERIAL_SUMMARY="$(realpath -m -- "${SERIAL_SUMMARY:-$ACGN_RUN_ROOT/experiment_results_summary.md}")"
BATCH_JSON="$DISTANCE_OUTPUT/diagnostic-operations-distances.json"
BATCH_REPORT="$DISTANCE_OUTPUT/diagnostic-operations-summary.md"

for output in "$DISTANCE_OUTPUT" "$AUGMENTED_OUTPUT" "$ABLATION_OUTPUT" "$CAPABILITY_OUTPUT"; do
  mkdir -p -- "$output"
  first_entry="$(find "$output" -mindepth 1 -maxdepth 1 -print -quit)"
  [[ -z "$first_entry" ]] || fail "use a fresh output directory: $output"
done
[[ ! -e "$SERIAL_SUMMARY" ]] || fail "summary already exists: $SERIAL_SUMMARY"
stage "Serial experiment output index: $SERIAL_SUMMARY"

require_file() {
  [[ -s "$1" ]] || fail "missing or empty artifact: $1"
}

require_text() {
  local path="$1"
  local expected="$2"
  require_file "$path"
  grep -Fq -- "$expected" "$path" \
    || fail "$path does not contain required marker: $expected"
}

require_zero() {
  grep -Fxq -- "- $2: 0" "$1" || fail "expected zero for '$2' in $1"
}

validate_ablation_manifest() {
  require_file "$1"
  require_text "${1%/*}/typed-slotted-port-egraph/manifest.json" "\"canonicalPipelineVersion\": \"$canonical_version\""
  if "$measured"; then
    python3 - "$1" "$producer_commit" "$source_sha256" "$pipeline" "$rule_set_version" <<'PY'
import json
from pathlib import Path
import sys

path = Path(sys.argv[1])
manifest = json.loads(path.read_bytes())
if (manifest["gitSha"] != sys.argv[2] or manifest["dirtyTree"] is not False
        or manifest["javaSourceSha256"] != sys.argv[3]):
    sys.exit(f"{path} does not identify the clean {sys.argv[4]} pipeline")
expected_rules = sys.argv[5]
if expected_rules:
    comparison = path.with_name("comparison.json")
    if (manifest["ruleSetVersion"] != expected_rules
            or json.loads(comparison.read_bytes())["sharedBaselineRuleSet"] != expected_rules):
        sys.exit(f"{path.parent} does not report the pinned rule set {expected_rules}")
PY
  fi
}

validate_canonical_batch() {
  local json="$BATCH_JSON"
  local markdown="$BATCH_REPORT"
  require_text "$json" '"diagnosticOnly": true'
  require_text "$json" '"nativeOperationReplay"'
  require_text "$json" "\"canonicalPipelineVersion\": \"$canonical_version\""
  require_zero "$markdown" 'Failures'
  require_zero "$markdown" 'Reward failures'
  require_text "$json" '"certificateIntegratedEngine"'
  require_text "$json" '"fastRewriteEngine"'
  require_text "$json" '"implementationFieldMapping"'
  require_text "$json" '"averageCertificateIntegratedCanonicalDistance"'
  require_text "$json" '"averageFastRewriteCanonicalDistance"'
  require_text "$markdown" 'Certificate-Integrated IR'
  require_text "$markdown" 'Fast Rewrite IR'
}

validate_augmenter() {
  local json="$AUGMENTED_OUTPUT/index.json"
  local markdown="$AUGMENTED_OUTPUT/summary.md"
  require_text "$json" '"certificateIntegratedEngine"'
  require_text "$json" '"fastRewriteEngine"'
  require_text "$json" '"implementationFieldMapping"'
  require_text "$json" '"averageNearestCertificateIntegratedDistance"'
  require_text "$json" '"averageNearestFastRewriteDistance"'
  require_text "$json" "\"canonicalPipelineVersion\": \"$canonical_version\""
  require_text "$markdown" 'Avg nearest Certificate-Integrated IR'
  require_text "$markdown" 'Avg nearest Fast Rewrite IR'
  require_zero "$markdown" 'Parse failures'
  require_zero "$markdown" 'Reference-pool preparation failures'
  require_zero "$markdown" 'Incorrect-predicate ranking failures'
  require_zero "$markdown" 'Reward failures'
  require_file "$AUGMENTED_OUTPUT/correct_ast_diff_canonical_equiv.json"
  require_file "$AUGMENTED_OUTPUT/correct_ast_diff_fast_rewrite_equiv.json"
  require_file "$AUGMENTED_OUTPUT/parse_retries.csv"
}

validate_ablation() {
  local markdown="$ABLATION_OUTPUT/summary.md"
  require_text "$markdown" 'Fast Rewrite IR'
  require_text "$markdown" 'Certificate-Integrated IR'
  require_file "$ABLATION_OUTPUT/canonical/pairs.csv"
  require_file "$ABLATION_OUTPUT/canonical/summary.json"
  require_file "$ABLATION_OUTPUT/typed-slotted-port-egraph/pairs.csv"
  require_file "$ABLATION_OUTPUT/typed-slotted-port-egraph/summary.json"
  require_file "$ABLATION_OUTPUT/comparison.json"
  validate_ablation_manifest "$ABLATION_OUTPUT/run-manifest.json"
}

validate_capability() {
  local report="$CAPABILITY_OUTPUT/REPORT.md"
  local arms="$CAPABILITY_OUTPUT/arms/summary.md"
  require_text "$report" '| canonical |'
  require_text "$report" '| typed-slotted-port-egraph |'
  require_text "$arms" 'Fast Rewrite IR'
  require_text "$arms" 'Certificate-Integrated IR'
  require_file "$CAPABILITY_OUTPUT/arms/canonical/pairs.csv"
  require_file "$CAPABILITY_OUTPUT/arms/typed-slotted-port-egraph/pairs.csv"
  validate_ablation_manifest "$CAPABILITY_OUTPUT/arms/run-manifest.json"
  require_file "$CAPABILITY_OUTPUT/results.json"
}

write_serial_summary() {
  mkdir -p "$(dirname "$SERIAL_SUMMARY")"
  {
    printf '# Serial Experiment Run Summary\n\n'
    printf -- '- Completed at: `%s`\n' "$(date --iso-8601=seconds)"
    printf -- '- Pipeline: `%s`\n' "$pipeline"
    printf -- '- Canonical pipeline version: `%s`\n' "$canonical_version"
    printf -- '- Fast metric version: `%s`\n' "${fast_version:-unreported}"
    printf -- '- Certified metric version: `%s`\n' "${certified_version:-unreported}"
    if "$measured"; then
      printf -- '- Measured source commit: `%s`\n' "$producer_commit"
    fi
    if [[ -n "$rule_set_version" ]]; then
      printf -- '- Shared ablation rule set: `%s`\n' "$rule_set_version"
    fi
    if [[ -n "$comparison_version" ]]; then
      printf -- '- Command comparison version: `%s`\n' "$comparison_version"
    fi
    printf -- '- Experiment JAR SHA-256: `%s`\n' "$jar_sha256"
    printf -- '- Dataset: `%s`\n' "$DATASET"
    printf -- '- Workers: %s\n' "$THREADS"
    printf -- '- JVM heap cap: `%s`\n' "$MAX_HEAP"
    printf -- '- Ranking heap cap: `%s`\n' "$AUGMENTER_HEAP"
    printf -- '- Reward pool size: %s\n' "$REWARD_POOL"
    printf -- '- Paired comparison uses diagnostic native-operation replay. Public certification remains blocked.\n'
    if [[ ${#limit_args[@]} -gt 0 ]]; then
      printf -- '- Predicate-pair/file limit: %s\n' "$LIMIT"
    else
      printf -- '- Predicate-pair/file limit: full corpus\n'
    fi
    printf '\n## Implementations\n\n'
    printf -- '- Fast Rewrite IR: `Canonical` / `CanonicalDistance`; ablation arm `canonical`.\n'
    printf -- '- Certificate-Integrated IR: `CanonicalAlloyPipeline`; ablation arm `typed-slotted-port-egraph`.\n'
    printf -- '- Result: both implementations were present in every applicable machine-readable artifact and Markdown summary.\n'
    printf '\n## Detailed Results\n\n'
    printf '| Experiment | Detailed summary | Machine-readable data |\n'
    printf '| --- | --- | --- |\n'
    printf '| CanonicalBatchTest | `%s` | `%s` |\n' \
      "$BATCH_REPORT" "$BATCH_JSON"
    printf '| Alloy4FunAugmenter | `%s` | `%s` |\n' \
      "$AUGMENTED_OUTPUT/summary.md" "$AUGMENTED_OUTPUT/index.json"
    printf '| Seven-arm ablation | `%s` | `%s` |\n' \
      "$ABLATION_OUTPUT/summary.md" "$ABLATION_OUTPUT/comparison.json"
    printf '| Capability study | `%s` | `%s` |\n' \
      "$CAPABILITY_OUTPUT/REPORT.md" "$CAPABILITY_OUTPUT/results.json"
    printf '\nThe detailed summaries retain each implementation independently; this index does not merge their measurements.\n'
  } > "$SERIAL_SUMMARY"
}

if ! "$measured"; then
  python3 "$ROOT/scripts/restore_java_artifacts.py"
fi
if [[ "$pipeline" == workspace ]]; then
  BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/acgn-serial-experiments.XXXXXX")"
  BUILD_DIR="$(realpath -- "$BUILD_DIR")"
  trap 'rm -rf "$BUILD_DIR"' EXIT
  stage "Compiling experiment classes"
  mkdir "$BUILD_DIR/classes"
  mapfile -t sources < <(find "$ROOT/src" -name '*.java' -type f | sort)
  javac --release 17 -encoding UTF-8 -cp "$ROOT/lib/*" \
    -d "$BUILD_DIR/classes" "${sources[@]}"
  ACGN_EXPERIMENT_JAR="$(realpath "$BUILD_DIR")/acgn-experiments.jar"
  jar --create --file "$ACGN_EXPERIMENT_JAR" -C "$BUILD_DIR/classes" .
fi
export ACGN_EXPERIMENT_JAR
classpath="$ACGN_EXPERIMENT_JAR:$pipeline_root/lib/*"
if "$ordered_classpath"; then
  # Preserve the producer's exact classpath. Several JARs expose overlapping classes.
  libs=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar
        json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
  paths=("${libs[@]/#/$pipeline_root/lib/}")
  classpath="$ACGN_EXPERIMENT_JAR:$(IFS=:; echo "${paths[*]}")"
fi
loaded_constant() {
  javap -classpath "$classpath" -constants "$1" |
    sed -nE "s/^[[:space:]]*(public )?static final java\.lang\.String $2 = \"([^\"]*)\";$/\2/p"
}
canonical_version=$(loaded_constant is.fivefivefive.CanDis.CanonicalAlloyPipeline PIPELINE_VERSION)
fast_version=$(loaded_constant is.fivefivefive.CanDis.core.CanonicalDistance VERSION || true)
certified_version=$(loaded_constant is.fivefivefive.CanDis.metric.QuotientRepairDistance VERSION || true)
[[ -n "$canonical_version" ]] || fail "cannot identify the canonical pipeline in $ACGN_EXPERIMENT_JAR"
if "$measured"; then
  [[ "$canonical_version" == "$canonical_pipeline_version" && "$fast_version" == "$fast_metric_version" &&
     "$certified_version" == "$certified_metric_version" ]] || fail "unexpected engine versions in the $pipeline runtime"
fi
if [[ -n "$rule_set_version" ]]; then
  actual_rules=$(loaded_constant is.fivefivefive.CanDis.core.egraph.AlloyRewriteSystem RULE_SET_VERSION)
  [[ "$actual_rules" == "$rule_set_version" ]] || fail "unexpected shared ablation rule set in the $pipeline runtime: $actual_rules"
fi
if [[ -n "$comparison_version" ]]; then
  actual_comparison=$(loaded_constant is.fivefivefive.CanDis.augmentation.CommandComparison VERSION)
  [[ "$actual_comparison" == "$comparison_version" ]] || fail "unexpected command comparison in the $pipeline runtime: $actual_comparison"
fi
jar_sha256="$(sha256sum < "$ACGN_EXPERIMENT_JAR")"
jar_sha256="${jar_sha256%% *}"
cd -- "$pipeline_root"
stage "Using $pipeline pipeline ($canonical_version, $fast_version, $certified_version, JAR SHA-256 $jar_sha256)"

stage "1/4 CanonicalBatchTest (diagnostic native-operation replay)"
java -Xmx"$MAX_HEAP" -XX:+ExitOnOutOfMemoryError -cp "$classpath" \
  is.fivefivefive.CanDis.CanonicalBatchTest \
  "$DATASET" "$DISTANCE_OUTPUT" \
  --threads "$THREADS" "${reward_args[@]}" "${limit_args[@]}" --diagnostic-operations
validate_canonical_batch

stage "2/4 Alloy4FunAugmenter"
java -Xmx"$AUGMENTER_HEAP" -XX:+ExitOnOutOfMemoryError -cp "$classpath" \
  is.fivefivefive.CanDis.Alloy4FunAugmenter \
  "$DATASET" "$AUGMENTED_OUTPUT" \
  --threads "$THREADS" "${reward_args[@]}" "${limit_args[@]}"
validate_augmenter

if "$ordered_classpath"; then
  # The two immutable producer scripts below both pass a wildcard classpath.
  # Replace just that argument. The arm JVMs inherit java.class.path.
  BUILD_DIR=$(mktemp -d "${TMPDIR:-/tmp}/acgn-serial-java.XXXXXXXX")
  trap 'rm -rf -- "$BUILD_DIR"' EXIT
  ACGN_SERIAL_JAVA=$(type -P java)
  export ACGN_SERIAL_JAVA ACGN_SERIAL_CLASSPATH="$classpath"
  export ACGN_SERIAL_WILDCARD="$ACGN_EXPERIMENT_JAR:$pipeline_root/lib/*"
  cat > "$BUILD_DIR/java" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
args=("$@")
for ((i=1; i<${#args[@]}; i++)); do
  if [[ ${args[i-1]} == -cp && ${args[i]} == "$ACGN_SERIAL_WILDCARD" ]]; then
    args[i]=$ACGN_SERIAL_CLASSPATH
    exec "$ACGN_SERIAL_JAVA" "${args[@]}"
  fi
done
printf 'Unexpected measured producer classpath\n' >&2
exit 1
SH
  chmod +x "$BUILD_DIR/java"
  export PATH="$BUILD_DIR:$PATH"
fi

stage "3/4 Seven-arm ablation"
"$pipeline_root/scripts/run_egraph_ablation.sh" \
  --input "$DATASET" \
  --output "$ABLATION_OUTPUT" \
  --threads "$THREADS" \
  --max-heap "$MAX_HEAP" \
  --seed "$SEED" \
  "${limit_args[@]}"
validate_ablation

stage "4/4 Capability study"
"$pipeline_root/scripts/run_capability_benchmark.sh" \
  --dataset "$DATASET" \
  --output "$CAPABILITY_OUTPUT" \
  --natural "$ABLATION_OUTPUT" \
  --target "$CAPABILITY_TARGET" \
  --threads "$THREADS" \
  --max-heap "$MAX_HEAP" \
  --seed "$SEED"
validate_capability

write_serial_summary
stage "All four experiment stages completed; wrote $SERIAL_SUMMARY"
