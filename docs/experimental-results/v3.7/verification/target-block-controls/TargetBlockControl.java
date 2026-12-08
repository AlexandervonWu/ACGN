package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import kodkod.engine.satlab.SATFactory;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

/** Reproduce the source semantics and the two native programs on the recorded pair. */
public final class TargetBlockControl {
    private static final Path POOL = Path.of("classified-data/productionLineNew");
    private static final Path STUDENT = POOL.resolve("under/77h4WNXbxMPhHMYpX_inv2.als");
    private static final Path REFERENCE = POOL.resolve("correct/cgyZ26b8eDPPuTGrk_inv2.als");

    private static Canonical.Prepared prepare(Path file) throws Exception {
        var path = file.toRealPath().toString();
        var module = file.equals(REFERENCE)
                ? CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), path)
                : AlloyUtil.compileAlloyModule(path);
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        return Canonical.prepare(visitor.getForest().get(visitor.getForestId("inv2")));
    }

    private static void writeActions(Path output) throws Exception {
        var left = prepare(STUDENT);
        var right = prepare(REFERENCE);
        var result = NativeOperationComparison.compare(left, right, CanonicalAlloyPipeline.prepare(left),
                CanonicalAlloyPipeline.prepare(right));
        var evidence = result.evidence();
        var record = new JSONObject().put("status", result.status().name()).put("reason", result.reason());
        if (evidence.has("firstDifference")) record.put("firstDifference", evidence.getInt("firstDifference"));
        for (String arm : List.of("fast", "certified")) {
            record.put(arm + "Actions", evidence.getJSONArray(arm + "Actions"));
        }
        Files.writeString(output, record.toString(), StandardOpenOption.CREATE_NEW);
    }

    private static void checkSemantics() throws Exception {
        String reference = Files.readString(REFERENCE);
        String correspondingBody = reference.substring(reference.indexOf("pred inv2 {"), reference.indexOf("pred inv2c"))
                .replace("pred inv2 {", "pred rightRef {");
        String checks = """
                draw: run { inv2 and not rightRef } for 4
                onlyRef: run { rightRef and not inv2 } for 4
                ifWorker: check { (some Worker) implies (inv2 iff rightRef) } for 4
                bothRefs: check { rightRef iff inv2c } for 4
                transposeOK: check { all w: Worker | w.~workers = workers.w } for 4
                """;
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, Files.readString(STUDENT) + "\n" + correspondingBody + checks);
        var expected = new HashMap<>(Map.of("draw", true, "onlyRef", false, "ifWorker", false, "bothRefs", false, "transposeOK", false));
        var options = new A4Options();
        options.solver = SATFactory.get("sat4j");
        for (var command : module.getAllCommands()) {
            Boolean wantSat = expected.remove(command.label);
            if (wantSat == null) continue;
            var answer = TranslateAlloyToKodkod.execute_command(A4Reporter.NOP, module.getAllReachableSigs(), command, options);
            if (answer.satisfiable() != wantSat) throw new AssertionError(command.label);
            System.out.println(command.label + " " + (wantSat ? "SAT" : "UNSAT"));
            if (wantSat) {
                for (var sig : module.getAllReachableSigs()) {
                    if (sig.label.equals("this/Worker") && answer.eval(sig).size() != 0) throw new AssertionError("Expected empty Worker");
                    if (sig.label.equals("this/Workstation") || sig.label.equals("this/Worker")) {
                        System.out.println("  " + sig.label + " = " + answer.eval(sig));
                    }
                }
            }
        }
        if (!expected.isEmpty()) throw new AssertionError("Missing commands " + expected.keySet());
    }

    public static void main(String[] args) throws Exception {
        if (args.length == 0) checkSemantics();
        else if (args.length == 2 && args[0].equals("--actions")) writeActions(Path.of(args[1]));
        else throw new IllegalArgumentException("Usage: [--actions NEW_JSON]");
    }
}
