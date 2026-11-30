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
public final class BinderMultiplicityProbe {
    record Endpoint(Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared certified) { }

    private static Endpoint prepare(String expression) throws Exception {
        String source = "sig A { r,s: set A } sig B in A {} pred inv { " + expression + " }";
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
        return compare(a, b, false, false);
    }

    static JSONObject compareRanking(Endpoint a, Endpoint b) {
        return compare(a, b, false, true);
    }

    private static JSONObject compare(Endpoint a, Endpoint b, boolean retainDependencyEvidence, boolean retainTemporalOwners) {
        var f = Canonical.distanceBreakdown(a.fast(), b.fast());
        var c = CanonicalAlloyPipeline.distanceEvaluation(a.certified(), b.certified());
        int[] fast = {f.distance(), f.temporalDistance(), f.quantifierDistance(), f.matrixDistance()};
        int[] certified = {c.distance(), c.temporalDistance(), c.quantifierDistance(), c.matrixDistance()};
        var fastTrace = CanonicalRepairTraces.fast(a.fast(), b.fast());
        var certTrace = CanonicalRepairTraces.certified(a.certified(), b.certified());
        var row = new JSONObject().put("fast", fast).put("certified", certified)
                .put("fastReplay", traceComponents(fastTrace)).put("certifiedReplay", traceComponents(certTrace));
        var comparison = NativeOperationComparison.compare(a.fast(), b.fast(), fastTrace, certTrace).bindScanCosts(fast, certified);
        var evidence = comparison.evidence();
        row.put("status", comparison.status()).put("reason", comparison.reason()).put("version", CanonicalDistance.VERSION);
        row.put("certifiedVersion", QuotientRepairDistance.VERSION);
        for (String key : List.of("endpointCorrespondenceChecked", "sourceCertificatesChecked", "fixedChoiceReplaysChecked",
                "scanCostBindingChecked", "orderedBlockEffectsEqual"))
            if (evidence.has(key)) row.put(key, evidence.getBoolean(key));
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
        if (retainTemporalOwners && evidence.has("fastBlocks")) {
            var owners = new JSONObject();
            for (String key : List.of("sourcePhases", "targetPhases", "sourceLocalOwners", "targetLocalOwners",
                    "sourceBoundary", "allNativeEntriesRetained"))
                owners.put(key, evidence.get(key));
            row.put("temporalOwners", owners);
        }
        if (retainDependencyEvidence && evidence.has("constructionEndpoints")) {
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
                var row = compare(source, target, dependency, false).put("a", keys[0]).put("b", keys[1]);
                output.write(row.toString());
                output.newLine();
            }
        }
    }
}
