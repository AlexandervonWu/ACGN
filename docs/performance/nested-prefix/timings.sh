#!/usr/bin/env bash
# Use the same paired JARs as the five-stage comparison.
set -euo pipefail
: "${WORK:?}" "${OLD_JAR:?}" "${JAR:?}" "${ORIGINAL:?}" "${ADDITIONAL:?}" "${REGRESSION:?}"
here=docs/performance/nested-prefix
audit=docs/performance/mixed-prefix/natural
cp=$(python3 -B - "$OLD_JAR" "$JAR" "$REGRESSION" <<'PY'
from pathlib import Path
import json, os, hashlib, sys
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()
libs = json.loads(Path('docs/experimental-results/v3.8.3/headline/reproduction/dependencies.json').read_text())
assert all(sha(f['path'])==f['sha256'] for f in libs)
assert list(map(sha,sys.argv[1:3]))==[r['jar'] for r in json.loads(Path(sys.argv[3]).read_text())['runs']]
print(os.pathsep.join(f['path'] for f in libs))
PY
)
# Reuse the existing block design verbatim, changing only the ledger and study location.
sed -e "s|^here=.*|here=Path('$audit').resolve()|" \
    -e "s|here.parent/'regression.json'|Path(os.environ['REGRESSION'])|" \
    "$audit/compare_only.py" > "$WORK/compare_only.py"
python3 -B "$WORK/compare_only.py" "$WORK/control" "$ORIGINAL" "$OLD_JAR" "$JAR" | tee "$WORK/control.log"
mkdir "$WORK/generated"
javac --release 17 -proc:none -cp "$OLD_JAR:$cp" -d "$WORK/generated" "$here/GeneratedControl.java"
for block in 0 1 2 3; do
    order=(0 1)
    if [[ $block == 1 || $block == 2 ]]; then order=(1 0); fi
    for module in 527 532; do
        count=4177
        if [[ $module == 532 ]]; then count=5202; fi
        path=$(awk -F '\t' -v m="$module" '$1==m {print $2}' "$WORK/large.tsv")
        for version in "${order[@]}"; do
            binary=$OLD_JAR
            if [[ $version == 1 ]]; then binary=$JAR; fi
            echo "Generated module $module block $block version $version"
            java -XX:ActiveProcessorCount=1 -XX:+UseSerialGC -Xss3m -Xmx2500m \
                -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$WORK/generated:$binary:$cp" \
                GeneratedControl "$ADDITIONAL/$path" "$count" > "$WORK/generated/$module-$block-$version.tsv"
        done
    done
done
python3 -B "$here/timings.py" "$WORK"
