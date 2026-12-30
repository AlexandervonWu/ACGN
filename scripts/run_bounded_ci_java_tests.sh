#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python3 "$ROOT/scripts/restore_java_artifacts.py"
work="$(mktemp -d "${TMPDIR:-/tmp}/acgn-bounded-java-tests.XXXXXX")"
trap 'rm -rf "$work"' EXIT
classes="$work/classes"
mkdir -p "$classes"

mapfile -t sources < <(find "$ROOT/src" -name '*.java' -type f | sort)
javac --release 17 -encoding UTF-8 -cp "$ROOT/lib/*" \
  -d "$classes" "${sources[@]}"
mapfile -t verifier_sources < <(find "$ROOT/certificate-verifier/src" -name '*.java' -type f | sort)
javac --release 17 -encoding UTF-8 -d "$classes" "${verifier_sources[@]}"

"$ROOT/scripts/check_replay_safety.sh" "$classes"
python3 -B "$ROOT/scripts/proven-rules/tests/default_pipeline.py" "$classes"
python3 -B "$ROOT/scripts/binder-multiplicity/test_dependent_graph_edits.py" \
  --classes "$classes" --output "$work/dependent-graph-oracle"
# Each fixture replays the complete programs and checks all previous matches
# against their frozen scores and ordered operations.
for suite in test_fast_declaration_paths test_coscoped_stress test_rigid_scope test_temporal_imports; do
  python3 -B "$ROOT/scripts/binder-multiplicity/$suite.py" --classes "$classes" --output "$work/$suite"
done
python3 -B "$ROOT/scripts/test_natural_slotted_coverage.py" "$classes"
python3 -B "$ROOT/scripts/test_natural_slotted_retention.py" "$classes"
python3 -B "$ROOT/scripts/test_native_operation_scan.py" --engine workspace \
  --classpath "$classes:$ROOT/lib/*" --output "$work/native-operation-cli"
(
  cd "$ROOT"
  java -ea -Xmx1g -cp "$classes:$ROOT/lib/*" is.fivefivefive.CanDis.NativeOperationComparisonTest \
    "$work/native-operation-comparison"
)

printf 'Running %s\n' is.fivefivefive.CanDis.RewriteRuleTraceability
printf '%s\n' \
  'Traceability scope: catalog reference presence only; this gate does not establish Java-Lean refinement or exhaustive executable-branch coverage.'
java -Xmx1g -cp "$classes:$ROOT/lib/*" \
  is.fivefivefive.CanDis.RewriteRuleTraceability "$ROOT"
printf 'Running %s\n' is.fivefivefive.CanDis.RewriteRuleTraceabilityTest
java -Xmx1g -cp "$classes:$ROOT/lib/*" \
  is.fivefivefive.CanDis.RewriteRuleTraceabilityTest "$ROOT"

tests=(
  is.fivefivefive.CanDis.CapabilitySourceSchedulingTest
  is.fivefivefive.CanDis.UnusedBindingDescopeTest
  is.fivefivefive.CanDis.UnusedBindingD8Test
  is.fivefivefive.CanDis.core.UnusedBindingEvidenceTest
  is.fivefivefive.CanDis.PerformanceRegressionTest
  is.fivefivefive.CanDis.augmentation.rules.FormulaRenderingTest
  is.fivefivefive.CanDis.augmentation.rules.RankedMatchTest
  is.fivefivefive.CanDis.core.PreparedOrbitCacheTest
  is.fivefivefive.CanDis.PreparedMetadataConcurrencyTest
  is.fivefivefive.CanDis.PrefixBinderPlanTest
  is.fivefivefive.CanDis.core.FastPrefixSourceTest
  is.fivefivefive.CanDis.theory.CertificateVerificationScopeTest
  is.fivefivefive.CanDis.AstWrapperErasureTest
  is.fivefivefive.CanDis.DependencyCompatibilityTest
  is.fivefivefive.CanDis.FlatPaidPresentationTest
  is.fivefivefive.CanDis.FlatGroupedMultiplicityTest
  is.fivefivefive.CanDis.TemporalMultiplicityPresentationTest
  is.fivefivefive.CanDis.CrossPhaseDeclarationPresentationTest
  is.fivefivefive.CanDis.GuardedDomainCarriersTest
  is.fivefivefive.CanDis.DependentDeclarationScopeTest
  is.fivefivefive.CanDis.TwoSidedDeclarationReplayTest
  is.fivefivefive.CanDis.GroupedLocalCoScopeTest
  is.fivefivefive.CanDis.CallOperandReplayTest
  is.fivefivefive.ACGN.learn.RewarderConcurrencyTest
  is.fivefivefive.CanDis.Section3AssuranceTraceabilityTest
  is.fivefivefive.CanDis.assurance.ContractDecompositionTest
  is.fivefivefive.CanDis.AssuranceTestExecutionCoverageTest
  is.fivefivefive.CanDis.RequiredPolicyCoverageTest
  is.fivefivefive.CanDis.CallExtractionRegressionTest
  is.fivefivefive.CanDis.ZeroArgumentCallRegressionTest
  is.fivefivefive.CanDis.OrderedCallValidationRegressionTest
  is.fivefivefive.CanDis.CallAuthorityTransitionsRegressionTest
  is.fivefivefive.CanDis.BuiltinIdentityRegressionTest
  is.fivefivefive.CanDis.theory.PolicyRepresentationRegressionTest
  is.fivefivefive.CanDis.theory.DependentJoinGuardRegressionTest
  is.fivefivefive.CanDis.theory.FlatRootPortRegressionTest
  is.fivefivefive.CanDis.theory.FlatTypeSubstitutionRegressionTest
  is.fivefivefive.CanDis.theory.DependentChainSequenceRegressionTest
  is.fivefivefive.CanDis.theory.GuardedJoinChainRegressionTest
  is.fivefivefive.CanDis.theory.RegistryAdmissionRegressionTest
  is.fivefivefive.CanDis.theory.ContainerWitnessTransitionsRegressionTest
  is.fivefivefive.CanDis.theory.DependentChainWitnessesRegressionTest
  is.fivefivefive.CanDis.theory.SemanticProfileWireRegressionTest
  is.fivefivefive.CanDis.theory.LawRecordWireRegressionTest
  is.fivefivefive.CanDis.theory.FlatContainerRecordsRegressionTest
  is.fivefivefive.CanDis.theory.CanonicalWireTablesRegressionTest
  is.fivefivefive.CanDis.theory.SourceOccurrenceBindingsRegressionTest
  is.fivefivefive.CanDis.CanonicalAlloyPipelineTest
  is.fivefivefive.CanDis.CanonicalBacktranslatorTest
  is.fivefivefive.CanDis.EGraphSaturationTest
  is.fivefivefive.CanDis.RexGenClosureTest
  is.fivefivefive.CanDis.RexGenJoinsTest
  is.fivefivefive.CanDis.ProjectedJoinSupportTest
  is.fivefivefive.CanDis.RexGenSetRulesTest
  is.fivefivefive.CanDis.RelationalAlgebraTest
  is.fivefivefive.CanDis.AlloySourceRuleRegressionTest
  is.fivefivefive.CanDis.DeclarationOrbitWitnessTest
  is.fivefivefive.CanDis.CoalescedDeclarationWitnessTest
  is.fivefivefive.CanDis.core.FastLocalPaidScopeTest
  is.fivefivefive.CanDis.core.RetainedPaidCompletionTest
  is.fivefivefive.CanDis.TemporalDeclarationWitnessTest
  is.fivefivefive.CanDis.RetainedPaidCandidateReplayTest
  is.fivefivefive.CanDis.GroupedPaidOrbitReplayTest
  is.fivefivefive.CanDis.SeparatePrefixOrbitReplayTest
  is.fivefivefive.CanDis.ScopeBlockTieReplayTest
  is.fivefivefive.CanDis.MASGVisitorTypeRegressionTest
  is.fivefivefive.CanDis.SemanticProfileSourceCommandTest
  is.fivefivefive.CanDis.CapabilitySoundnessCheckTest
  is.fivefivefive.CanDis.TheoryLawPolicyRegressionTest
  is.fivefivefive.CanDis.VisualizationAnalysisServiceTest
  is.fivefivefive.CanDis.VisualizationProcessRunnerTest
  is.fivefivefive.CanDis.ablation.EGraphAblationTest
  is.fivefivefive.CanDis.ablation.AblationUniverseMembershipTest
  is.fivefivefive.CanDis.core.egraph.SlotPermutationSearchTest
  is.fivefivefive.CanDis.core.egraph.SlotBindingBlocksTest
  is.fivefivefive.CanDis.metric.QuotientRepairDistanceTest
  is.fivefivefive.CanDis.theory.TheoryFoundationsTest
  is.fivefivefive.CanDis.theory.TheoryPortsTest
  is.fivefivefive.CanDis.theory.BooleanSmartConstructionTest
  is.fivefivefive.CanDis.theory.TheoryStateTest
  is.fivefivefive.CanDis.theory.TheoryCanonicalizationTest
  is.fivefivefive.CanDis.theory.TheoryLeaderKernelTest
  is.fivefivefive.CanDis.theory.TheoryCertificatesTest
  is.fivefivefive.CanDis.theory.TheoryCoherentInsertionTest
  is.fivefivefive.CanDis.theory.TheoryRebuildTest
  is.fivefivefive.CanDis.theory.Phase4ProducerTransitionEvidenceTest
  is.fivefivefive.CanDis.theory.TheoryFiniteUnfoldingTest
  is.fivefivefive.CanDis.theory.TheoryDeterminismTest
  is.fivefivefive.CanDis.theory.CertificateProvenanceTest
)

"${LEAN_BIN:-lean}" -o "$work/TemporalCommandGuard.olean" \
  "$ROOT/docs/temporal-capability-solver/TemporalCommandGuard.lean"
"${LEAN_BIN:-lean}" "$ROOT/docs/slot-typing-ablation/PartitionedPermutation.lean"
"${LEAN_BIN:-lean}" "$ROOT/docs/slot-typing-ablation/IndependentBindingBlocks.lean"
"${LEAN_BIN:-lean}" "$ROOT/docs/slot-typing-ablation/AstWrapperErasure.lean"
"${LEAN_BIN:-lean}" "$ROOT/docs/section3-repair-audit/formal/PositiveVerificationMemo.lean"
"${LEAN_BIN:-lean}" "$ROOT/docs/distance-parity-20261107/FastPrefixExchange.lean"
"${LEAN_BIN:-lean}" -o "$work/UnusedGroupedBindings.olean" \
  "$ROOT/docs/section3-repair-audit/formal/UnusedGroupedBindings.lean"
python3 -B "$ROOT/scripts/check_historical_cv_proofs.py"
for module in HistoricalCVPairs SurvivorWitnessOrder DeclarationReplay \
              CrossedDeclarationReplay OriginalOccurrenceOrder TemporalDeclarationTie \
              CoursesPaidData CoursesPaidAlignmentTie CoursesRepairedNative SingleSourceClassMinimum \
              CoalescedDeclarationFrames; do
  LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}" "${LEAN_BIN:-lean}" -o "$work/$module.olean" \
    "$ROOT/docs/distance-parity-20261107/$module.lean"
done
"${LEAN_BIN:-lean}" -o "$work/Phase5SourceRules.olean" \
  "$ROOT/docs/section3-repair-audit/formal/Phase5SourceRules.lean"
"${LEAN_BIN:-lean}" -o "$work/TemporalPhaseLocalBinding.olean" \
  "$ROOT/docs/section3-repair-audit/formal/TemporalPhaseLocalBinding.lean"
LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}" "${LEAN_BIN:-lean}" \
  "$ROOT/docs/distance-parity-20261107/CapabilitySourceScheduling.lean"

for module in PaidDeclarationAlignment PaidImportedBinding GuardedDomainProjection \
              DependentCoScope DependentCoScopeSelection DependentCoScopeGaps DependentCoScopePruning DependentCoScopeImports; do
  LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}" "${LEAN_BIN:-lean}" -o "$work/$module.olean" \
    "$ROOT/docs/distance-parity-20261107/$module.lean"
done

for test_class in "${tests[@]}"; do
  printf 'Running %s\n' "$test_class"
  java -ea -Xmx1g -Dacgn.test.repoRoot="$ROOT" -cp "$classes:$ROOT/lib/*" "$test_class"
done

"$ROOT/scripts/run_distance_artifact_regeneration_tests.sh" \
  "$work/distance-paper-artifacts"
