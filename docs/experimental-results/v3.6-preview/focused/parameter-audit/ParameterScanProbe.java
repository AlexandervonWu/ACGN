package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.core.CanonicalDistance;
import is.fivefivefive.CanDis.metric.NativeRepairTrace;
import is.fivefivefive.CanDis.metric.QuotientRepairDistance;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;

/** Computes and replays the two native selections on independently parsed predicate modules. */
public final class ParameterScanProbe {
    record Endpoint(Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared certified) { }
    private enum Witness { NONE, DEPENDENCY, TEMPORAL_OWNERS, FAST_DECLARATION_PATH }

    private static Endpoint prepare(String expression) throws Exception {
        String source = expression.startsWith("sig ") ? expression
                : "sig A { r,s: set A } sig B in A {} pred inv { " + expression + " }";
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, source);
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("inv"), module);
        visitor.visit(new ModelUnit(null, module), null);
        var fast = Canonical.prepare(visitor.getForest().get(visitor.getForestId("inv")));
        return new Endpoint(fast, CanonicalAlloyPipeline.prepare(fast));
    }

    private static Endpoint endpoint(Map<String, Endpoint> cache, JSONObject expressions, String key) throws Exception {
        var value = cache.get(key);
        if (value == null) {
            value = prepare(expressions.getString(key));
            cache.put(key, value);
        }
        return value;
    }

    private static int[] traceComponents(NativeRepairTrace trace) {
        var report = trace.json();
        return new int[]{trace.replay(report), report.getInt("temporalDistance"),
                report.getInt("quantifierDistance"), report.getInt("matrixDistance")};
    }

    static JSONObject compare(Endpoint a, Endpoint b) {
        return compare(a, b, Witness.NONE);
    }

    static JSONObject compareRanking(Endpoint a, Endpoint b) {
        return compare(a, b, Witness.TEMPORAL_OWNERS);
    }

    private static void rejectChangedTrace(NativeRepairTrace trace, String expected, java.util.function.Consumer<JSONObject> change) {
        var altered = trace.json();
        change.accept(altered);
        try {
            trace.replay(altered);
        } catch (RuntimeException invalid) {
            for (Throwable cause = invalid; cause != null; cause = cause.getCause())
                if (expected.equals(cause.getMessage())) return;
            throw invalid;
        }
        throw new AssertionError("Accepted altered trace: " + expected);
    }

    private static void rejectChangedDependentOrder(NativeRepairTrace trace, java.util.function.Consumer<JSONObject> change) {
        rejectChangedTrace(trace, "Changed dependent paid declaration order or original domains", change);
    }

    private static void rejectGuardTransportChanges(NativeRepairTrace trace, JSONObject row) {
        String key = "selectedGuardedCarrierPermutation";
        String expected = "Changed guarded carrier permutation or issued guard transport";
        rejectChangedTrace(trace, "DECLARATION_REPLAY_INVALID: Native declaration occurrence/order correspondence",
                altered -> altered.remove(key));
        rejectChangedTrace(trace, expected, altered -> {
            altered.put("selectedGroupedDeclarationPermutation", altered.remove(key));
            var steps = altered.getJSONArray("nativeDeclarationRepresentationSteps");
            steps.getJSONObject(steps.length() - 1).put("kind", "selected-grouped-orbit");
        });
        for (String field : List.of("coordinate", "ownerOrdinals", "matrixAction")) {
            rejectChangedTrace(trace, expected, altered -> {
                var selection = altered.getJSONObject(key);
                var guard = dependentGuard(selection.getJSONArray("sourceGuards"));
                if (field.equals("ownerOrdinals")) {
                    var owners = guard.getJSONArray(field);
                    owners.put(0, owners.getInt(0) + 1);
                } else {
                    guard.put(field, guard.getInt(field) + 1);
                }
                // Keep the redundant representation step consistent. The
                // replay must reject the forgery against the original guard.
                var steps = altered.getJSONArray("nativeDeclarationRepresentationSteps");
                steps.getJSONObject(steps.length() - 1).put("selection", new JSONObject(selection.toString()));
            });
        }
        row.put("guardTransportTamperRejections", 5);
    }

    private static void rejectUniformDomainChanges(NativeRepairTrace trace, JSONObject row) {
        String key = "uniformDependentPresentationDomains";
        String expected = "Changed uniform dependent declaration domains";
        rejectChangedTrace(trace, expected, altered -> altered.remove(key));
        rejectChangedTrace(trace, expected, altered -> {
            var domains = altered.getJSONObject(key).getJSONArray("target");
            var owners = dependentGuard(domains).getJSONArray("ownerOrdinals");
            owners.put(0, owners.getInt(0) + 1);
        });
        rejectChangedTrace(trace, "Changed selected paid declaration presentation", altered -> {
            var order = altered.getJSONObject("selectedPaidDeclarationPresentation").getJSONArray("sourceOriginalOrdinals");
            int first = order.getInt(0), second = order.getInt(1);
            order.put(0, second).put(1, first);
        });
        row.put("uniformDomainTamperRejections", 3);
    }

    private static void rejectCoScopeChanges(NativeRepairTrace trace) {
        String domains = "coScopedDeclarationDomains";
        String expected = "Changed co-scoped original declaration domains";
        rejectChangedTrace(trace, expected, altered -> altered.remove(domains));
        rejectChangedTrace(trace, expected, altered -> {
            var guard = dependentGuard(altered.getJSONObject(domains).getJSONArray("source"));
            guard.getJSONArray("ownerOrdinals").put(0, guard.getInt("ordinal"));
        });
        rejectChangedTrace(trace, "Changed selected paid declaration presentation", altered -> {
            var order = altered.getJSONObject("selectedPaidDeclarationPresentation").getJSONArray("targetOriginalOrdinals");
            int first = order.getInt(0);
            order.put(0, order.getInt(1)).put(1, first);
        });
    }

    private static JSONObject dependentGuard(JSONArray guards) {
        for (Object value : guards)
            if (((JSONObject) value).getJSONArray("ownerOrdinals").length() > 0) return (JSONObject) value;
        throw new AssertionError("Missing dependent range owner");
    }

    private static JSONObject compare(Endpoint a, Endpoint b, Witness witness) {
        var f = Canonical.distanceBreakdown(a.fast(), b.fast());
        var c = CanonicalAlloyPipeline.distanceEvaluation(a.certified(), b.certified());
        int[] fast = {f.distance(), f.temporalDistance(), f.quantifierDistance(), f.matrixDistance()};
        int[] certified = {c.distance(), c.temporalDistance(), c.quantifierDistance(), c.matrixDistance()};
        var fastTrace = CanonicalRepairTraces.fast(a.fast(), b.fast());
        var certTrace = CanonicalRepairTraces.certified(a.certified(), b.certified());
        var row = new JSONObject().put("fast", fast).put("certified", certified)
                .put("fastReplay", traceComponents(fastTrace)).put("certifiedReplay", traceComponents(certTrace));
        if (witness == Witness.FAST_DECLARATION_PATH) {
            var program = fastTrace.json();
            var phase = program.getJSONArray("phases").getJSONObject(0);
            row.put("fastDeclarationPath", new JSONObject()
                    .put("nativeProgram", program.getJSONArray("nativeDeclarationPrograms").getJSONObject(0))
                    .put("slice", program.getJSONObject("declarationSlice"))
                    .put("matrixMapping", phase.getJSONObject("alphaMapping"))
                    .put("matrixOperations", phase.getJSONObject("program").getJSONArray("operations")));
            var certifiedProgram = certTrace.json();
            var certifiedPhase = certifiedProgram.getJSONArray("phases").getJSONObject(0);
            if (program.has("coScopedDeclarationDomains")) {
                rejectCoScopeChanges(fastTrace);
                rejectCoScopeChanges(certTrace);
                row.put("coScopeTamperRejections", 6);
            }
            if (program.has("selectedGuardedCarrierPermutation")) {
                row.put("guardTransport", program.getJSONObject("selectedGuardedCarrierPermutation"));
                row.put("originalDomains", program.getJSONObject("dependentPaidDeclarationOrder"));
                rejectGuardTransportChanges(fastTrace, row);
            }
            if (certifiedProgram.has("uniformDependentPresentationDomains")) {
                row.put("uniformDomains", certifiedProgram.getJSONObject("uniformDependentPresentationDomains"));
                row.put("uniformPresentation", certifiedProgram.getJSONObject("selectedPaidDeclarationPresentation"));
                rejectUniformDomainChanges(certTrace, row);
            }
            row.put("certifiedDeclarationPath", new JSONObject()
                    .put("nativePrograms", certifiedProgram.getJSONArray("nativeDeclarationPrograms"))
                    .put("slice", certifiedProgram.getJSONObject("declarationSlice"))
                    .put("sourceBindings", certifiedProgram.getJSONArray("sourceBindingContexts").getJSONObject(0).getJSONArray("bindings"))
                    .put("targetBindings", certifiedProgram.getJSONArray("targetBindingContexts").getJSONObject(0).getJSONArray("bindings"))
                    .put("matrixMapping", certifiedPhase.getJSONArray("alphaMapping"))
                    .put("matrixOperations", certifiedPhase.getJSONObject("program").getJSONArray("operations")));
            if (program.has("dependentPaidDeclarationOrder")) {
                rejectChangedDependentOrder(fastTrace, altered -> altered.remove("dependentPaidDeclarationOrder"));
                rejectChangedDependentOrder(fastTrace, altered -> {
                    var order = altered.getJSONObject("dependentPaidDeclarationOrder").getJSONArray("sourceOriginalOrdinals");
                    int first = order.getInt(0), second = order.getInt(1);
                    order.put(0, second).put(1, first);
                });
                rejectChangedDependentOrder(fastTrace, altered -> {
                    var slots = altered.getJSONObject("dependentPaidDeclarationOrder").getJSONArray("targetDomains");
                    var owners = slots.getJSONObject(3).getJSONArray("ownerOrdinals");
                    owners.put(0, owners.getInt(0) == 0 ? 1 : 0);
                });
                row.put("fastDeclarationTamperRejections", 3);
            }
        }
        var comparison = NativeOperationComparison.compare(a.fast(), b.fast(), fastTrace, certTrace).bindScanCosts(fast, certified);
        var evidence = comparison.evidence();
        row.put("status", comparison.status()).put("reason", comparison.reason()).put("version", CanonicalDistance.VERSION);
        row.put("certifiedVersion", QuotientRepairDistance.VERSION);
        for (String key : List.of("endpointCorrespondenceChecked", "sourceCertificatesChecked", "fixedChoiceReplaysChecked",
                "scanCostBindingChecked", "orderedBlockEffectsEqual"))
            if (evidence.has(key)) row.put(key, evidence.getBoolean(key));
        if (evidence.has("diagnostic")) {
            var report = evidence.getJSONObject("diagnostic");
            if (report.has("fast") && report.has("certified")) {
                var leftArm = report.getJSONObject("fast");
                var rightArm = report.getJSONObject("certified");
                if (leftArm.has("coScopedDeclarationDomains") || rightArm.has("coScopedDeclarationDomains")) {
                    var domains = leftArm.getJSONObject("coScopedDeclarationDomains");
                    var order = leftArm.getJSONObject("selectedPaidDeclarationPresentation");
                    if (!domains.similar(rightArm.getJSONObject("coScopedDeclarationDomains"))
                            || !order.similar(rightArm.getJSONObject("selectedPaidDeclarationPresentation")))
                        throw new AssertionError("Different co-scope source guards or selected coordinates");
                    row.put("coScopedDeclarationDomains", domains).put("coScopedPresentation", order);
                }
            }
        }
        if (evidence.has("guardedCarrierMatrixActions"))
            row.put("guardedCarrierMatrixActions", evidence.getJSONArray("guardedCarrierMatrixActions"));
        if (evidence.has("fastActions")) {
            var left = evidence.getJSONArray("fastActions");
            var right = evidence.getJSONArray("certifiedActions");
            row.put("actionsEqual", left.similar(right)).put("actions", List.of(left.length(), right.length()));
            row.put("fastActions", left).put("certifiedActions", right);
        } else if (evidence.has("fastBlocks")) {
            var left = evidence.getJSONArray("fastBlocks");
            var right = evidence.getJSONArray("certifiedBlocks");
            row.put("blocks", List.of(left.length(), right.length()));
            row.put("fastBlocks", left).put("certifiedBlocks", right);
        }
        if (evidence.has("firstDifference")) row.put("firstDifference", evidence.get("firstDifference"));
        if (witness == Witness.TEMPORAL_OWNERS && evidence.has("fastBlocks")) {
            var owners = new JSONObject();
            for (String key : List.of("sourcePhases", "targetPhases", "sourceLocalOwners", "targetLocalOwners",
                    "sourceBoundary", "allNativeEntriesRetained"))
                owners.put(key, evidence.get(key));
            row.put("temporalOwners", owners);
        }
        if (witness == Witness.DEPENDENCY && evidence.has("constructionEndpoints")) {
            var endpoints = new JSONArray();
            for (Object value : evidence.getJSONArray("constructionEndpoints"))
                endpoints.put(((JSONObject)value).getJSONArray("matrixEndpoints"));
            row.put("dependencyMatrixEndpoints", endpoints);
            for (String arm : List.of("fast", "certified")) {
                var trace = evidence.getJSONObject("diagnostic").getJSONObject(arm);
                boolean certifiedArm = arm.equals("certified");
                row.put(arm + "DependencyMaps", new JSONObject()
                        .put("source", trace.getJSONArray("sourceBindingContexts").getJSONObject(0).getJSONArray("bindings"))
                        .put("target", trace.getJSONArray("targetBindingContexts").getJSONObject(0).getJSONArray("bindings"))
                        .put("selected", certifiedArm ? trace.getJSONArray("selectedGlobalMapping")
                                : trace.getJSONArray("phases").getJSONObject(0).getJSONObject("alphaMapping"))
                        .put("paid", trace.getJSONObject(certifiedArm ? "selectedQuantifierCorrespondence"
                                : "selectedPaidDeclarationCorrespondence")));
            }
        }
        return row;
    }

    public static void main(String[] args) throws Exception {
        var expressions = new JSONObject(Files.readString(Path.of(args[0])));
        boolean retainDependencies = args.length == 4 && args[3].equals("--dependency-witnesses");
        boolean retainAll = args.length == 4 && args[3].equals("--all-dependency-witnesses");
        var defaultWitness = args.length == 4 && args[3].equals("--fast-declaration-paths")
                ? Witness.FAST_DECLARATION_PATH : Witness.NONE;
        // Limit the number of simultaneously retained source modules in each shard.
        Map<String, Endpoint> cache = new LinkedHashMap<>(16, 0.75f, true) {
            @Override protected boolean removeEldestEntry(Map.Entry<String, Endpoint> entry) { return size() > 12; }
        };
        try (var output = Files.newBufferedWriter(Path.of(args[2]), StandardOpenOption.CREATE_NEW)) {
            for (String pair : Files.readAllLines(Path.of(args[1]))) {
                String[] keys = pair.split("\t");
                var source = endpoint(cache, expressions, keys[0]);
                var target = endpoint(cache, expressions, keys[1]);
                boolean dependency = retainAll
                        || retainDependencies && (keys[0].startsWith("dependent3_") || keys[0].startsWith("fork3_"));
                JSONObject row;
                try {
                    row = compare(source, target, dependency ? Witness.DEPENDENCY : defaultWitness);
                } catch (RuntimeException exception) {
                    row = new JSONObject().put("status", "NATIVE_EXCEPTION").put("exception", exception.toString());
                }
                row.put("a", keys[0]).put("b", keys[1]);
                output.write(row.toString());
                output.newLine();
            }
        }
    }
}
