#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
python3 -B scripts/predicate_rules/index.py
python3 -B scripts/predicate_rules/indexed_alternatives.py
python3 -B scripts/predicate_rules/first/generate.py
python3 -B scripts/predicate_rules/proofs.py
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
jars=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
paths=("${jars[@]/#/$PWD/lib/}")
classpath=$(IFS=:; echo "${paths[*]}")
find src -name '*.java' | LC_ALL=C sort > "$out/sources"
javac -J-Xmx850m --release 17 -encoding UTF-8 -cp "$classpath" -d "$out" @"$out/sources" \
    scripts/predicate_rules/{PredicateRuleTest,ClassifierFormTest,ResidualReviewTest,StructuralSideTest,EscapeTest,NormalizationTest,SideFormTest}.java
java -Xmx750m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" is.fivefivefive.CanDis.NormalizationTest | tail -n 1
python3 -B - <<'PY' | java -Xmx750m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" is.fivefivefive.CanDis.SideFormTest | tail -n 1
import json, sys
sys.path.insert(0, 'scripts/predicate_rules/first')
from controls import test_cases
seen = set()
for request, names in test_cases()[0]:
    for name in names:
        if name not in seen:
            print(json.dumps(dict(request, name=name)))
            seen.add(name)
PY
java -Xmx950m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" is.fivefivefive.CanDis.augmentation.ClassifierFormTest | tail -n 1
java -Xmx1600m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" is.fivefivefive.CanDis.augmentation.ResidualReviewTest | tail -n 1
python3 -B scripts/predicate_rules/test_pool_forms.py "$out"
java -Xmx512m -cp "$out:$classpath" is.fivefivefive.CanDis.augmentation.rules.StructuralSideTest | tail -n 1
java -Xmx512m -cp "$out:$classpath" is.fivefivefive.CanDis.augmentation.rules.EscapeTest
java -Xmx1500m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$out:$classpath" \
    is.fivefivefive.CanDis.augmentation.PredicateRuleTest "$@" | tail -n 2
