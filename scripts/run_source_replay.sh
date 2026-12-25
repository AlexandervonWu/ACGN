#!/usr/bin/env bash
# Use a v3.8.1 experiment JAR when supplied. Otherwise build the checkout in isolation.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
if (( $# == 0 )); then
    echo "Usage: $0 model.als [model.als ...]" >&2
    exit 2
fi
work=$(mktemp -d "${TMPDIR:-/tmp}/acgn-source-replay.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
libs=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar
      json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
paths=("${libs[@]/#/$root/lib/}")
cp=$(IFS=:; echo "${paths[*]}")
classes="${ACGN_EXPERIMENT_JAR:-}"
if [[ -z "$classes" ]]; then
    classes="$work/classes"
    mkdir "$classes"
    mapfile -t sources < <(find "$root/src" -type f -name '*.java' | LC_ALL=C sort)
    javac -proc:none --release 17 -encoding UTF-8 -cp "$cp" -d "$classes" "${sources[@]}"
elif [[ ! -f "$classes" ]]; then
    echo "Missing ACGN_EXPERIMENT_JAR $classes" >&2
    exit 2
fi
javac -proc:none --release 17 -encoding UTF-8 -cp "$classes:$cp" -d "$work" \
    "$root/scripts/source-replay/"*.java
java -Djava.io.tmpdir="$work" -Dorg.slf4j.simpleLogger.defaultLogLevel=error \
    -cp "$work:$classes:$cp" is.fivefivefive.CanDis.SourceReplay "$@"
