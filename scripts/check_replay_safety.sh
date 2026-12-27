#!/usr/bin/env bash
# Run the local replay laws and adversarial source/print fixtures.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
for law in Atoms Binders Branches Numeric Temporal LocalDomainSchedule JoinRendering EndpointRendering UnusedRelation \
           UnarySet PrinterDomains NativeDomainGuards RelationReplay QuantifierFamilies OpenCalls SymbolicBounds \
           ReplayComposition ContextTransfer SingletonPrefix CallableResolution \
           callables/ComponentReplay callables/GuardedUniversal callables/OpaqueAC \
           callables/Prefix callables/Projection \
           closure/Signature closure/Orbit closure/Bindings closure/Origins closure/Chains closure/Frontier \
           closure/Summands closure/LocalReuse \
           literals/FieldBounds literals/StringLiterals literals/SourceAgreement; do
    echo "Checking $law.lean"
    "${LEAN_BIN:-lean}" -DwarningAsError=true "docs/replay-safety/$law.lean"
done

work="$(mktemp -d "${TMPDIR:-/tmp}/acgn-replay-safety.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
classes="${1:-}"
if [[ -z "$classes" ]]; then
    classes="$work/classes"
    mkdir -p "$classes"
    mapfile -t sources < <(find src -type f -name '*.java' | sort)
    javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$classes" "${sources[@]}"
fi
for test in AtomicReplayRegressionTest BinderReplayRegressionTest BranchReplayRegressionTest \
            NumericReplayRegressionTest TemporalReplayRegressionTest core.TemporalOccurrenceAccountingTest \
            AmbientJoinReplayRegressionTest CallRenderingRegressionTest \
            UnarySetReplayRegressionTest PrinterDomainsRegressionTest NativeDomainGuardReplayTest \
            FieldBoundsTest; do
    echo "Running $test"
    if ! java -ea -Xmx1g -Djava.io.tmpdir="$work" -Dorg.slf4j.simpleLogger.defaultLogLevel=error \
            -cp "$classes:lib/*" "is.fivefivefive.CanDis.$test" >"$work/log" 2>&1; then
        cat "$work/log" >&2
        exit 1
    fi
    tail -n 1 "$work/log"
done

javac -proc:none --release 17 -encoding UTF-8 -cp "$classes:lib/*" -d "$work" scripts/source-replay/*.java
for test in SourceReplayTest CallableResolutionTest RelationReplayTest OpenCallReplayTest SymbolicBoundsReplayTest \
            SignatureOrbitTest LocalBindingReplayTest LocalWitnessReplayTest TemporalParameterProjectionTest DependentChainSourceTest \
            PrimitiveFrontierTest StringLiteralSourceTest; do
    echo "Running $test"
    java -ea -Xmx1g -Djava.io.tmpdir="$work" -Dorg.slf4j.simpleLogger.defaultLogLevel=error \
        -cp "$work:$classes:lib/*" "is.fivefivefive.CanDis.$test"
done
