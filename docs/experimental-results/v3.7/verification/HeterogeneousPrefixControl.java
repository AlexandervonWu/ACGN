package is.fivefivefive.CanDis;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONObject;
import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.core.CanonicalDistance;
import is.fivefivefive.CanDis.metric.DeclarationPresentation;
import is.fivefivefive.CanDis.metric.RepairView;
import is.fivefivefive.CanDis.metric.ReplayValidationException;
import kodkod.engine.satlab.SATFactory;
import parser.ast.nodes.ModelUnit;

/** Standalone control for the v3.7 producer JAR, run from the source checkout. */
public final class HeterogeneousPrefixControl {
    private static final Path MODEL = Path.of("classified-data/classroom_fol/both/Z4ALKzmgFaiaFhcbW_inv14.als");
    private static int presentationRejections, journalRejections;

    private static void require(boolean condition, String why) {
        if (!condition) throw new AssertionError(why);
    }

    private static JSONObject copy(JSONObject record) {
        return new JSONObject(record.toString());
    }

    private static JSONObject component(JSONObject report, boolean certified) {
        return report.getJSONObject(certified ? "certified" : "fast").getJSONObject("declarationSlice")
                .getJSONArray("components").getJSONObject(certified ? 1 : 0);
    }

    private static void rejectJournal(Canonical.Prepared left, Canonical.Prepared right, JSONObject supplied) {
        require(NativeOperationComparison.compareCaptured(left, right, supplied).status()
                == NativeOperationComparison.Status.INVALID_REPLAY, "Accepted a modified declaration journal");
        journalRejections++;
    }

    private static void rejectPresentation(Method verifier, Object endpoint, int[] order, List<Integer> base,
            boolean certified, JSONObject proof) throws Exception {
        try {
            verifier.invoke(endpoint, order, base, certified, proof, false);
        } catch (InvocationTargetException failed) {
            if (!(failed.getCause() instanceof ReplayValidationException)) throw failed;
            presentationRejections++;
            return;
        }
        throw new AssertionError("Accepted a modified prefix presentation");
    }

    // The current journal has no exchange here. Exercise the production presentation checker
    // directly on the genuine typed exchange available in the same oracle prefix.
    private static void checkPresentation(Canonical.Prepared oracle, Canonical.Prepared other, boolean certified) throws Exception {
        var policy = oracle.multiplicityOrderWith(other);
        var cls = Class.forName("is.fivefivefive.CanDis.NativeOperationComparison$Endpoint");
        var ctor = cls.getDeclaredConstructor(Canonical.Prepared.class, CanonicalDistance.MultiplicityOrder.class,
                boolean.class, boolean.class);
        ctor.setAccessible(true);
        var endpoint = ctor.newInstance(oracle, policy, false, false);
        var verifier = cls.getDeclaredMethod("checkPresentation", int[].class, List.class,
                boolean.class, JSONObject.class, boolean.class);
        verifier.setAccessible(true);
        var form = oracle.normalizedForms().get(0);
        var base = CanonicalDistance.diagnosticDeclarationOrder(form, policy);
        var vector = CanonicalAlloyPipeline.prepare(oracle).repairView().phases().get(0).bindings();
        var bindings = new ArrayList<RepairView.Binding>();
        var identities = new ArrayList<String>();
        for (int original : base) {
            var q = form.getMatrixQuantiVars().get(original);
            var b = vector.stream().filter(binding -> binding.originalBinding() == q).findFirst().orElseThrow();
            bindings.add(b);
            identities.add(certified ? Integer.toString(vector.indexOf(b)) : q.getName());
        }
        int[] order = {1, 0};
        var exchange = DeclarationPresentation.evidence(bindings, identities, order);
        require(exchange.getJSONArray("adjacentExchanges").length() == 1, "Missing adjacent exchange");
        var swap = exchange.getJSONArray("adjacentExchanges").getJSONObject(0);
        require(!swap.getJSONObject("left").getString("type").equals(swap.getJSONObject("right").getString("type")),
                "Expected different carriers");
        verifier.invoke(endpoint, order, base, certified, exchange, false);
        for (String field : List.of("sourceOccurrence","owner","type","domain","phase","quantifier","dependencies","identity")) {
            var bad = copy(exchange);
            bad.getJSONArray("adjacentExchanges").getJSONObject(0).getJSONObject("left")
                    .put(field, switch (field) { case "dependencies" -> new JSONArray().put(0); case "phase" -> 1; default -> "foreign"; });
            rejectPresentation(verifier, endpoint, order, base, certified, bad);
        }
        rejectPresentation(verifier, endpoint, order, base, certified, new JSONObject());
        rejectPresentation(verifier, endpoint, new int[]{0,0}, base, certified, exchange);
    }

    private static void checkJournal(Canonical.Prepared left, Canonical.Prepared right, boolean reverse,
            boolean certified, JSONObject report) {
        String arm = certified ? "certified" : "fast";
        var nativeArm = report.getJSONObject(arm);
        require(nativeArm.getInt("distance") == 17 && nativeArm.getInt("quantifierDistance") == 3
                && nativeArm.getInt("matrixDistance") == 14 && nativeArm.getInt("temporalDistance") == 0, "Native cost");
        require(!component(report, certified).has("connectingPermutation"), "Unexpected supplemental exchange");
        var bad = copy(report);
        component(bad, certified).getJSONObject("receipt").getJSONArray(reverse ? "source" : "target")
                .getJSONObject(0).put("occurrence", "foreign-same-type");
        rejectJournal(left, right, bad);
        bad = copy(report);
        bad.getJSONObject(arm).getJSONObject(certified ? "selectedQuantifierCorrespondence" : "selectedPaidDeclarationCorrespondence")
                .put(certified ? "0" : "_q0", 0);
        rejectJournal(left, right, bad);
        bad = copy(report);
        var operations = component(bad, certified).getJSONObject("receipt").getJSONArray("operations");
        boolean modified = false;
        for (Object row : operations) {
            var op = (JSONObject) row;
            if (op.getInt("cost") == 0) { op.put("cost", 1); modified = true; break; }
        }
        require(modified, "No free keep to modify");
        rejectJournal(left, right, bad);
    }

    private static void replay(String source, boolean natural, boolean controls, JSONArray rows) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, source);
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("inv14", "inv14c"), module);
        visitor.visit(new ModelUnit(null, module), null);
        var submitted = Canonical.prepare(visitor.getForest().get(visitor.getForestId("inv14")));
        var oracle = Canonical.prepare(visitor.getForest().get(visitor.getForestId("inv14c")));
        for (boolean reverse : List.of(false, true)) {
            var left = reverse ? oracle : submitted;
            var right = reverse ? submitted : oracle;
            var result = NativeOperationComparison.compare(left, right, CanonicalAlloyPipeline.prepare(left), CanonicalAlloyPipeline.prepare(right));
            require(result.status() == NativeOperationComparison.Status.MATCHED, result.reason());
            var evidence = result.evidence();
            var actions = evidence.getJSONArray("fastActions");
            var report = evidence.getJSONObject("diagnostic");
            require(actions.length() == 22 && actions.similar(evidence.getJSONArray("certifiedActions")), "Ordered action agreement");
            for (String arm : List.of("fast", "certified")) {
                var journal = report.getJSONObject(arm);
                require(journal.getInt("distance") == 17 && journal.getInt("quantifierDistance") == 3
                        && journal.getInt("matrixDistance") == 14 && journal.getInt("temporalDistance") == 0, arm + " native score");
            }
            rows.put(new JSONObject().put("natural", natural).put("reverse", reverse).put("actions", actions));
            if (!controls) continue;
            require(NativeOperationComparison.compareCaptured(left, right, report).status() == NativeOperationComparison.Status.MATCHED, "Original journal");
            for (boolean certified : List.of(false, true)) {
                checkPresentation(oracle, submitted, certified);
                checkJournal(left, right, reverse, certified, report);
            }
        }
    }

    private static void checkFormulas(String source) throws Exception {
        var checks = """
                pred matrixStudent { all s:Person | some c:Class | all t:Person, g:Group |
                    t->s in Tutors or c->s->g not in Groups or t->c not in Teaches }
                pred matrixOracle { all p:Person, c:Class |
                    Teaches.c->p in Tutors or p not in (c.Groups).Group }
                A: check { inv14 iff matrixStudent } for 4
                B: check { inv14c iff matrixOracle } for 4
                C: run { inv14 and not inv14c } for 4
                D: run { inv14c and not inv14 } for 4
                """;
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, source + "\n" + checks);
        var options = new A4Options();
        options.solver = SATFactory.get("sat4j");
        int i = 0;
        for (var cmd : module.getAllCommands()) {
            if (!List.of("A","B","C","D").contains(cmd.label)) continue;
            boolean sat = TranslateAlloyToKodkod.execute_command(A4Reporter.NOP, module.getAllReachableSigs(), cmd, options).satisfiable();
            require(sat == (i >= 2), "Unexpected solver result for " + cmd.label);
            System.out.println("scope 4 " + cmd.label + " " + (sat ? "SAT" : "UNSAT"));
            i++;
        }
        require(i == 4, "Four solver checks");
    }

    public static void main(String[] args) throws Exception {
        String source = Files.readString(MODEL);
        boolean controls = args.length == 0;
        require(controls || args.length == 2 && args[0].equals("--actions"), "Usage: [--actions NEW_JSON]");
        if (controls) checkFormulas(source);
        var rows = new JSONArray();
        replay(source, true, controls, rows);
        replay(source.replace("Person","PersonActor").replace("Class","ClassRoom").replace("Group","GroupTeam"), false, controls, rows);
        if (!controls) {
            Files.writeString(Path.of(args[1]), rows.toString(), java.nio.file.StandardOpenOption.CREATE_NEW);
            return;
        }
        require(presentationRejections == 80 && journalRejections == 24, "Forgery coverage");
        System.out.println("4 matched directions; 8 verified typed exchanges; 80 rejected presentation forgeries; 24 rejected journal forgeries");
    }
}
