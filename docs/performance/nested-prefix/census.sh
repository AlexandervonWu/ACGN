#!/usr/bin/env bash
# Run from the repository root using a fresh WORK location and the measured jar.
set -euo pipefail
: "${WORK:?}" "${JAR:?}" "${ADDITIONAL:?}" "${PLAN:?}" "${PRIOR:?}" "${ORIGINAL:?}"
audit=docs/performance/mixed-prefix/natural
here=docs/performance/nested-prefix
cp=$(python3 -B - "$JAR" <<'PY'
from pathlib import Path
import hashlib, json, os, sys
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()
assert sha(sys.argv[1]) == '6097b660b3da9516722b5d565313e2748a07b423d19e6d9f7f5c6cbe962cebb3'
libs = json.loads(Path('docs/experimental-results/v3.8.3/headline/reproduction/dependencies.json').read_text())
assert all(sha(f['path'])==f['sha256'] for f in libs)
print(os.pathsep.join(f['path'] for f in libs))
PY
)
prepare_census() {
    mkdir -p "$WORK"/{build,summary}
    python3 -B "$here/instrument.py" "$WORK/build"
    javac --release 17 -proc:none -cp "$JAR:$cp" -d "$WORK/build" "$WORK/build/"*.java
    python3 -B "$audit/inputs.py" "$PLAN" "$ADDITIONAL" "$ORIGINAL" "$WORK"
}
run_census() {
    local job=$1 heap=$2 threads=$3 root=$ADDITIONAL output=$1
    if [[ $job == original ]]; then root="$PWD/classified-data"; fi
    if [[ $job == original || $job == ordinary ]]; then output="final-$job"; fi
    java -Xmx"$heap" -Xss3m -XX:ActiveProcessorCount="$threads" -Djava.io.tmpdir="$WORK" \
        -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$WORK/build:$JAR:$cp" \
        is.fivefivefive.CanDis.core.egraph.NaturalAudit "$root" "$WORK/$job.tsv" "$WORK/$output" "$job" "$threads"
}
summarize_census() {
    python3 -B "$audit/census.py" "$WORK" "$ORIGINAL" "$PLAN" "$PRIOR" "$WORK/summary"
    python3 -B "$here/decisions.py" "$WORK" "$PLAN"
}
case "${1:-all}" in
    prepare) prepare_census ;;
    original) run_census original 3500m 10 ;;
    ordinary) run_census ordinary 4g 10 ;;
    giant) run_census giant 8g 1 ;;
    large) run_census large 4g 1 ;;
    summary) summarize_census ;;
    all)
        prepare_census
        run_census original 3500m 10
        run_census ordinary 4g 10
        run_census giant 8g 1
        run_census large 4g 1
        summarize_census ;;
    *) exit 2 ;;
esac
