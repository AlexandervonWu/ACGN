#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
# Bind the source catalog, membership and pair decisions to one measured run.
(
    cd docs/experimental-results/v3.8/headline
    for file in inputs/references.jsonl.gz correct-pool-{forms.jsonl,pairs.jsonl,counts.json}.gz; do
        awk -v name="$file" '$2 == name { count++ } END { exit count != 1 }' HEADLINE-SHA256SUMS ||
            { echo "Missing or duplicate sealed input: $file" >&2; exit 1; }
    done
    sha256sum --check --strict --quiet HEADLINE-SHA256SUMS
)
python3 scripts/restore_java_artifacts.py
# Use the same production parser and dependency order as the measured runner.
jars=(lib/{AlloyASG-Release,slf4j-simple-2.0.20,commons-cli-1.11.0,json-java,slf4j-api-2.0.20,AlloyParser,AlloyASG,alloy}.jar)
deps="$(IFS=:; echo "${jars[*]}")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
javac --release 17 -proc:none -encoding UTF-8 -sourcepath src -cp "$deps" -d "$tmp" \
    scripts/proven-rules/tests/DefaultPoolReplay.java
java -ea -Xmx1g -XX:ActiveProcessorCount=2 -Dorg.slf4j.simpleLogger.defaultLogLevel=warn \
    -cp "$tmp:$deps" is.fivefivefive.CanDis.augmentation.DefaultPoolReplay
