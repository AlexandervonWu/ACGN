#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 [new-output-directory]"
}
if [[ ${1:-} == --help || ${1:-} == -h ]]; then usage; exit 0; fi
if (( $# > 1 )); then usage >&2; exit 2; fi
if (( $# )); then
    mkdir -- "$1"
    work=$(cd -- "$1" && pwd)
else
    work=$(mktemp -d "${TMPDIR:-/tmp}/acgn-focused-binders.XXXXXXXX")
    work=$(cd -- "$work" && pwd)
fi
echo "Focused binder regression output: $work"
cd -- "$(dirname -- "$0")/.."
mkdir "$work/classes"
classpath="$work/classes:$PWD/lib/*"
printf 'stage\tstatus\tseconds\n' > "$work/timing.tsv"

run_stage() {
    local stage=$1 start=$SECONDS
    shift
    if "$@" > "$work/$stage.log" 2>&1; then
        printf '%s\tPASS\t%d\n' "$stage" "$((SECONDS - start))" | tee -a "$work/timing.tsv"
    else
        local status=$?
        printf '%s\tFAIL\t%d\n' "$stage" "$((SECONDS - start))" | tee -a "$work/timing.tsv" >&2
        echo "Failure details in $work/$stage.log" >&2
        exit "$status"
    fi
}

run_stage dependencies python3 -B scripts/restore_java_artifacts.py
mapfile -t sources < <(find src -type f -name '*.java' | LC_ALL=C sort)
sha256sum -- "${sources[@]}" > "$work/sources.sha256"
run_stage compile javac -J-Xmx512m --release 17 -encoding UTF-8 -cp "$PWD/lib/*" -d "$work/classes" "${sources[@]}"
sha256sum --quiet -c "$work/sources.sha256"

tests=(NativeOperationComparisonTest FlatPaidPresentationTest FlatGroupedMultiplicityTest
       TemporalMultiplicityPresentationTest CrossPhaseDeclarationPresentationTest GuardedDomainCarriersTest DependentDeclarationScopeTest GroupedLocalCoScopeTest CallOperandReplayTest)
for test in "${tests[@]}"; do
    args=()
    if [[ $test == NativeOperationComparisonTest ]]; then args+=("$work/native-receipts"); fi
    run_stage "$test" java -ea -Xmx768m -XX:+UseSerialGC -XX:ActiveProcessorCount=2 \
        -Djava.io.tmpdir="$work" -cp "$classpath" "is.fivefivefive.CanDis.$test" "${args[@]}"
done
run_stage dependent-graph-oracle python3 -B scripts/binder-multiplicity/test_dependent_graph_edits.py \
    --classes "$work/classes" --output "$work/dependent-graph-oracle"
run_stage fast-declaration-paths python3 -B scripts/binder-multiplicity/test_fast_declaration_paths.py \
    --classes "$work/classes" --output "$work/fast-declaration-paths"
echo "Passed ${#tests[@]} focused Java tests, the graph oracle and Fast declaration-path regression in ${SECONDS}s. Classes: $work/classes"
