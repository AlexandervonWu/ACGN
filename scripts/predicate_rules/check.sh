#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
python3 -B scripts/predicate_rules/index.py
python3 -B scripts/predicate_rules/first/generate.py
python3 -B scripts/predicate_rules/proofs.py
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
jars=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
paths=("${jars[@]/#/$PWD/lib/}")
classpath=$(IFS=:; echo "${paths[*]}")
javac --release 17 -encoding UTF-8 -sourcepath src -cp "$classpath" -d "$out" scripts/predicate_rules/PredicateRuleTest.java
java -Xmx1500m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" \
    is.fivefivefive.CanDis.augmentation.PredicateRuleTest "$@"
