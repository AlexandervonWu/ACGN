#!/usr/bin/env bash
# Use a fresh work directory. Run from the mixed-prefix repository root.
set -euo pipefail
: "${WORK:?}" "${JAR:?}" "${OLD_JAR:?}" "${ADDITIONAL:?}" "${PLAN:?}" "${PRIOR:?}" "${ORIGINAL:?}"
audit=docs/performance/mixed-prefix/natural
study=docs/experimental-results/v3.8.3/headline
core=src/is/fivefivefive/CanDis/core/egraph
mkdir "$WORK"/{final,summary}
cp=$(python3 -B - "$study" "$OLD_JAR" "$JAR" "$audit" <<'PY'
from pathlib import Path
import os,sys,json,hashlib
study,old,new,audit=map(Path,sys.argv[1:])
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert [sha(old),sha(new)]==[r['jar'] for r in json.loads((audit.parent/'regression.json').read_bytes())['runs']]
libs=json.loads((study/'reproduction/dependencies.json').read_bytes())
assert all(sha(Path(f['path']))==f['sha256'] for f in libs)
print(os.pathsep.join(f['path'] for f in libs))
PY
)
python3 -B "$audit/inputs.py" "$PLAN" "$ADDITIONAL" "$ORIGINAL" "$WORK"
python3 -B "$audit/instrument.py" "$core/SlotCanonicalizer.java" "$WORK/final"
javac --release 17 -proc:none -cp "$JAR:$cp" -d "$WORK/final" "$WORK/final/SlotCanonicalizer.java" "$audit/NaturalAudit.java"
python3 -B "$audit/retained.py" "$WORK/final" "$PRIOR" "$WORK/reasons"
javac --release 17 -proc:none -cp "$JAR:$cp" -d "$WORK/reasons" "$WORK/reasons"/*.java

run_slot_census() {
    local job=$1 mode=$2 heap=$3 threads=$4 root=$ADDITIONAL
    local tasks="$WORK/$job.tsv" output="$WORK/$job"
    if [[ $job == original ]]; then root="$PWD/classified-data"; fi
    if [[ $mode == reasons ]]; then
        output="$WORK/detail-$job"
        if [[ $job == ordinary ]]; then tasks="$WORK/reasons/ordinary.tsv"; fi
    elif [[ $job == original || $job == ordinary ]]; then
        output="$WORK/final-$job"
    fi
    java -Xmx"$heap" -Xss3m -XX:ActiveProcessorCount="$threads" -Djava.io.tmpdir="$WORK" \
        -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$WORK/$mode:$JAR:$cp" \
        is.fivefivefive.CanDis.core.egraph.NaturalAudit "$root" "$tasks" "$output" "$job" "$threads"
}
run_slot_census original final 3500m 10
run_slot_census ordinary final 4g 10
run_slot_census giant final 8g 1
run_slot_census large final 4g 1
run_slot_census original reasons 2500m 6
run_slot_census ordinary reasons 3100m 6
run_slot_census giant reasons 8g 1
run_slot_census large reasons 4g 1
python3 -B "$audit/census.py" "$WORK" "$ORIGINAL" "$PLAN" "$PRIOR" "$WORK/summary"
python3 -B "$audit/reconcile.py" "$WORK" "$PLAN" "$WORK/summary"
for file in counts.json retained.json; do
    cmp "$WORK/summary/$file" "$audit/$file"
done
cmp <(gzip -dc "$WORK/summary/original.csv.gz") <(gzip -dc "$audit/original.csv.gz")
python3 -B "$audit/compare_only.py" "$WORK/control" "$ORIGINAL" "$OLD_JAR" "$JAR" | tee "$WORK/control.log"
if [[ -n ${MEASURED:-} ]]; then
    python3 -B "$audit/timing.py" "$WORK" "$MEASURED" "$WORK/summary"
fi
