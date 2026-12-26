#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mode=${1---workspace}
if (( $# > 1 )) || [[ $mode != --workspace && $mode != --measured-v34 ]]; then
    echo "Usage: $0 [--workspace|--measured-v34]" >&2
    exit 2
fi
BUILD_DIR="$(mktemp -d "${TMPDIR:-/tmp}/acgn-distance-parity.XXXXXX")"
trap 'rm -rf "$BUILD_DIR"' EXIT
lean docs/distance-parity-20261107/IncidentLaws.lean
lean docs/distance-parity-20261107/UnionMinimum.lean
lean docs/distance-parity-20261107/SingletonComposition.lean
lean docs/distance-parity-20261107/FlatExposure.lean
lean docs/distance-parity-20261107/AugmentedPrelude.lean
lean docs/distance-parity-20261107/MatrixReplay.lean
lean docs/distance-parity-20261107/DeclarationReplay.lean
lean docs/distance-parity-20261107/TemporalReplay.lean
lean docs/distance-parity-20261107/LocalDomainOperand.lean
lean docs/distance-parity-20261107/IncidentReplay.lean
lean docs/distance-parity-20261107/DiagnosticScanMode.lean
lean docs/distance-parity-20261107/GuardedJoinRotation.lean
lean docs/distance-parity-20261107/ShorterReplayBoundary.lean
lean docs/distance-parity-20261107/ClosedTemporalPhase.lean
lean docs/distance-parity-20261107/FastProductGeometry.lean
lean docs/distance-parity-20261107/TemporalOccurrenceAccounting.lean
lean docs/distance-parity-20261107/InjectiveVariableFallback.lean
lean docs/distance-parity-20261107/PaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/MixedPaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/LocalPaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/LonePaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/GroupedPaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/CertifiedDeclarationOrbit.lean
lean docs/distance-parity-20261107/OnePaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/BoundVariableCorrespondence.lean
lean docs/distance-parity-20261107/NestedPaidDeclaration.lean
lean docs/distance-parity-20261107/ScopedPaidAdmission.lean
lean docs/distance-parity-20261107/JointDeclarationMatrixReplay.lean
lean docs/distance-parity-20261107/UnobservedDeclarationCompletion.lean
lean docs/distance-parity-20261107/RetainedScopePaidCompletion.lean
lean docs/distance-parity-20261107/NativeOperationGate.lean
lean docs/distance-parity-20261107/ScopeBlockTieOrder.lean
lean docs/distance-parity-20261107/RetainedExistentialAdmission.lean
lean docs/distance-parity-20261107/RetainedPaidCandidateUnion.lean
lean docs/distance-parity-20261107/GroupedPaidOrbit.lean
lean docs/distance-parity-20261107/SeparatePrefixExchange.lean
lean docs/distance-parity-20261107/MixedRetainedAdmission.lean
lean docs/distance-parity-20261107/CertifiedSetEncounterOrder.lean
lean docs/distance-parity-20261107/GuardedJoinSourceFiber.lean
lean docs/distance-parity-20261107/DisjointPaidDeclarationAlignment.lean
lean docs/distance-parity-20261107/EmptyBindingEvidence.lean
lean docs/distance-parity-20261107/DomainVariableEvidence.lean
lean docs/distance-parity-20261107/ClosedCallPaidAlignment.lean
lean docs/distance-parity-20261107/RetainedDifferenceDomain.lean
lean docs/distance-parity-20261107/GroupedRetainedScope.lean
lean docs/distance-parity-20261107/BoundCallAdmission.lean
lean docs/distance-parity-20261107/GroupedOnePaidAdmission.lean
lean docs/distance-parity-20261107/GuardedJoinBooleanErasure.lean
lean docs/distance-parity-20261107/RetainedTupleCallTrace.lean
lean docs/distance-parity-20261107/DistanceDerivedTrace.lean
lean docs/distance-parity-20261107/LocalOwnerTrace.lean
for contract in DependentChainSequence DependentJoinGuard PhaseA2DependentChains GuardedJoinChain; do
    LEAN_PATH="$BUILD_DIR" lean -o "$BUILD_DIR/$contract.olean" \
        "docs/section3-repair-audit/formal/$contract.lean"
done
LEAN_PATH="$BUILD_DIR" lean docs/distance-parity-20261107/FastChainGeometry.lean

# Each entry names a test main and, when needed, its receipt directory.
before_strict=(
    'RetainedTupleCallReplayTest retained-tuple-call'
    metric.MetricDecisionProgramTest
    'DistanceDerivedTraceTest distance-derived-trace'
    LocalOwnerTraceTest
    core.RetainedPaidCompletionTest
    BatchParityGateTest
    AugmentedPreludeTest
    theory.FlatOperandExposureTest
    theory.GuardedJoinRotationTest
    PartialJoinCompositionTest
    metric.RepairProjectionPermutationTest
    metric.MatrixReplayTest
    metric.TemporalReplayTest
    metric.PhaseReplayTest
    NativePhaseReplayTest
    LocalDomainSingletonTest
    FastChainGeometryTest
    P06ShorterReplayTest
    ProductShorterReplayTest
    FastProductGeometryTest
    core.ScopedTemporalShorterReplayTest
    core.TemporalOccurrenceAccountingTest
    core.InjectiveVariableFallbackTest
    core.InjectiveVariableReplayTest
    PaidDeclarationShorterReplayTest
    core.FastPaidDeclarationAlignmentTest
    core.ClosedTemporalPhaseTest
    DistanceReplayDiagnosticsTest
    FirstIncidentReplayTest
    CertifiedSingletonCompositionTest
    FastResultTypeCostTest
    FastRewriteParityTest
    EGraphSaturationTest
    metric.QuotientRepairDistanceTest
    CanonicalAlloyPipelineTest
    MixedPaidDeclarationShorterReplayTest
    core.FastLocalPaidScopeTest
    LocalPaidDeclarationShorterReplayTest
    core.LonePaidDeclarationAlignmentTest
    LonePaidDeclarationShorterReplayTest
    core.GroupedPaidDeclarationAlignmentTest
    GroupedPaidDeclarationShorterReplayTest
    metric.CertifiedDeclarationOrbitTest
    DeclarationOrbitSourceTest
    core.DeclarationOrbitShorterReplayTest
    core.OnePaidDeclarationAlignmentTest
    OnePaidDeclarationShorterReplayTest
    core.BoundVariableCostTest
    BoundVariableShorterReplayTest
    core.FastNestedPaidScopeTest
    NestedPaidDeclarationReplayTest
    core.ScopedPaidAdmissionTest
    ScopedPaidAdmissionReplayTest
    JointDeclarationTieReplayTest
    UnusedDeclarationCompletionTest
)
after_strict=(
    'NativeOperationComparisonTest native-operation-comparison'
    'NativeOperationGateTest native-operation-gate'
    'ScopeBlockTieReplayTest scope-block-tie'
    core.RetainedExistentialAdmissionTest
    'RetainedExistentialReplayTest retained-existential'
    'RetainedPaidCandidateReplayTest retained-paid-candidate'
    'GroupedPaidOrbitReplayTest grouped-paid-orbit'
    'SeparatePrefixOrbitReplayTest separate-prefix-orbit'
    'MixedRetainedAdmissionReplayTest mixed-retained'
    'CertifiedSetEncounterOrderReplayTest set-encounter'
    'GuardedJoinOccurrenceReplayTest join-occurrence'
    'DisjointPaidDeclarationReplayTest disjoint-paid'
    'EmptyBindingEvidenceReplayTest empty-binding'
    'GroupedDomainEvidenceReplayTest grouped-domain'
    'ClosedCallPaidReplayTest closed-call'
    'RetainedDifferenceDomainReplayTest retained-domain'
    'GroupedRetainedScopeReplayTest grouped-retained'
    'BoundCallPaidReplayTest bound-call'
    'ImportedBoundCallPaidReplayTest imported-bound-call'
    'EmptyCallArgumentPaidReplayTest empty-call-argument'
    'GroupedOnePaidReplayTest grouped-one'
    'GuardedJoinErasureReplayTest join-erasure'
)

classes="$BUILD_DIR/classes"
mkdir "$classes"
if [[ $mode == --measured-v34 ]]; then
    runtime=$("$ROOT/scripts/prepare_v34_runtime.sh")
    jar="$runtime/acgn-experiments.jar"
    runtime_cp="$jar:$runtime/source/lib/*"
    sources=()
    for entry in "${before_strict[@]}" "${after_strict[@]}"; do
        name=${entry%% *}
        source_path="src/is/fivefivefive/CanDis/${name//.//}.java"
        case "$name" in
            # The v42 driver from 45041541 checks the measured temporal projection.
            # The current test requires the later shared-reference polarity repair.
            core.TemporalOccurrenceAccountingTest)
                driver="$ROOT/scripts/testdata/v42/TemporalOccurrenceAccountingTest.java"
                [[ $(git hash-object --no-filters "$driver") == 258acff040405a22062894c5c40ed1a9fd65e8b5 ]] ||
                    { echo "Unexpected v42 temporal test source" >&2; exit 1; }
                sources+=("$driver") ;;
            # These assertions describe the producer's projection, universe
            # membership, typed owner partitions and grouped permutation API.
            CanonicalAlloyPipelineTest|EGraphSaturationTest|metric.QuotientRepairDistanceTest|GroupedPaidOrbitReplayTest|SeparatePrefixOrbitReplayTest|core.RetainedPaidCompletionTest|core.FastLocalPaidScopeTest|ScopeBlockTieReplayTest|RetainedPaidCandidateReplayTest)
                sources+=("$runtime/source/$source_path") ;;
            *) sources+=("$ROOT/$source_path") ;;
        esac
    done
    # Compile only the named test drivers. All engine classes come from the release.
    javac -J-Xmx512m --release 17 -encoding UTF-8 -proc:none -sourcepath '' \
        -cp "$runtime_cp" -d "$classes" "${sources[@]}"
    test_cp="$classes:$runtime_cp"
    echo "Testing measured v42 JAR $(sha256sum < "$jar" | cut -d' ' -f1)"
else
    mapfile -t sources < <(find src -type f -name '*.java' | sort)
    javac -J-Xmx512m --release 17 -encoding UTF-8 -cp "$ROOT/lib/*" -d "$classes" "${sources[@]}"
    runtime_cp="$classes:$ROOT/lib/*"
    test_cp="$runtime_cp"
    echo "Testing workspace build $(git rev-parse --short HEAD)"
fi

run_tests() {
    local entry name receipt
    local -a args
    for entry in "$@"; do
        read -r name receipt <<< "$entry"
        args=()
        if [[ $name == LocalOwnerTraceTest ]]; then
            args+=("${ACGN_LOCAL_OWNER_RECEIPTS:-$BUILD_DIR/local-owner-trace}")
            if [[ -n ${ACGN_LOCAL_OWNER_FAMILY:-} || -n ${ACGN_LOCAL_OWNER_BASELINE:-} ]]; then
                : "${ACGN_LOCAL_OWNER_FAMILY:?Both local-owner family and baseline are required}"
                : "${ACGN_LOCAL_OWNER_BASELINE:?Both local-owner family and baseline are required}"
                args+=(candidate "$ACGN_LOCAL_OWNER_FAMILY" "$ACGN_LOCAL_OWNER_BASELINE")
            fi
        elif [[ -n $receipt ]]; then
            args+=("$BUILD_DIR/$receipt")
        fi
        if [[ $name == NativeOperationComparisonTest && $mode == --measured-v34 ]]; then
            args+=(--measured-v34)
        fi
        echo "Running $name"
        java -Xmx1g -XX:+ExitOnOutOfMemoryError -Djava.io.tmpdir="$BUILD_DIR" \
            -cp "$test_cp" "is.fivefivefive.CanDis.$name" "${args[@]}"
    done
}

python3 -B scripts/test_native_operation_scan.py --engine "${mode#--}" --classpath "$runtime_cp" \
    --output "$BUILD_DIR/native-operation-cli"
run_tests "${before_strict[@]}"
python3 -B scripts/test_batch_parity_stop.py --classpath "$runtime_cp" \
    --output "$BUILD_DIR/parity-stop-cli"
run_tests "${after_strict[@]}"
if [[ $mode == --workspace ]]; then
    run_tests FlatPaidPresentationTest FlatGroupedMultiplicityTest TemporalMultiplicityPresentationTest \
        CrossPhaseDeclarationPresentationTest GuardedDomainCarriersTest DependentDeclarationScopeTest GroupedLocalCoScopeTest CallOperandReplayTest
    python3 -B scripts/binder-multiplicity/test_dependent_graph_edits.py \
        --classes "$classes" --output "$BUILD_DIR/dependent-graph-oracle"
fi
python3 -B scripts/test_diagnostic_parity_scan.py --classpath "$runtime_cp" \
    --output "$BUILD_DIR/diagnostic-stop-cli"
python3 -B scripts/test_distance_replay_diagnostics.py --classpath "$runtime_cp" \
    --output "$BUILD_DIR/replay-cli"
python3 -B -m unittest discover -s scripts -p test_classify_distance_mismatches.py
python3 -B -m unittest discover -s scripts -p test_v3_release_gates.py
