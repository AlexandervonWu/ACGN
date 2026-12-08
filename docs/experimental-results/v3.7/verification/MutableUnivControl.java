import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Sig;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import is.fivefivefive.CanDis.core.egraph.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.List;
import kodkod.engine.satlab.SATFactory;
import parser.ast.nodes.ModelUnit;

/** Replay the comparator boundary and its neighboring source forms on the release binary. */
public class MutableUnivControl {
    static final String PREPATCH_JAR = "fee6e6754ff4853a3773d9a7d79d68aa5ffe3573abd24176174c86a3eb7111b7";

    static void show(String text, String left, String right, String signature,
                     boolean expectedSat, List<Integer> expectedDistance, boolean printTerms) throws Exception {
        CompModule module = CompUtil.parseEverything_fromString(A4Reporter.NOP, text);
        var ast = new ModelUnit(null, module);
        var predicates = ast.getPredDeclList();
        var a = AlloyAstTermAdapter.fromPredicate(predicates.stream()
                .filter(p -> p.getName().equals(left)).findFirst().orElseThrow());
        var b = AlloyAstTermAdapter.fromPredicate(predicates.stream()
                .filter(p -> p.getName().equals(right)).findFirst().orElseThrow());
        if (printTerms) {
            System.out.println("  JavaEgglog L = " + JavaEgglog.normalForm(a));
            System.out.println("  JavaEgglog R = " + JavaEgglog.normalForm(b));
            System.out.println("  Slotted L    = " + SlottedEGraph.normalForm(a));
            System.out.println("  Slotted R    = " + SlottedEGraph.normalForm(b));
        }
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(ast, null);
        var l = Canonical.prepare(visitor.getForest().get(visitor.getForestId(left)));
        var r = Canonical.prepare(visitor.getForest().get(visitor.getForestId(right)));
        var cl = CanonicalAlloyPipeline.prepare(l);
        var cr = CanonicalAlloyPipeline.prepare(r);
        var distances = List.of(new RawEGraph().compare(a,b).distance,
                new RawDeBruijnEGraph().compare(a,b).distance, new JavaEgglog().compare(a,b).distance,
                new JavaEgglogDeBruijn().compare(a,b).distance, new SlottedEGraph().compare(a,b).distance,
                Canonical.distance(l,r), CanonicalAlloyPipeline.distance(cl,cr));
        var command = module.getAllCommands().get(module.getAllCommands().size()-1);
        var options = new A4Options();
        options.solver = SATFactory.get("sat4j");
        var solution = TranslateAlloyToKodkod.execute_command(A4Reporter.NOP, module.getAllReachableSigs(), command, options);
        System.out.println("  distances = " + distances + ", " + command + " = " + (solution.satisfiable() ? "SAT" : "UNSAT"));
        if (solution.satisfiable() && signature != null) {
            Sig sig = module.getAllReachableSigs().stream().filter(s -> s.label.equals("this/"+signature)).findFirst().orElseThrow();
            for (int state = 0; state < solution.getTraceLength(); state++)
                System.out.println("  state " + state + " " + signature + " = " + solution.eval(sig,state));
            System.out.println("  loop state = " + solution.getLoopState());
        }
        if (expectedSat != solution.satisfiable() || !distances.equals(expectedDistance))
            throw new AssertionError("Unexpected outcome for " + left + ", " + right);
    }

    public static void main(String[] args) throws Exception {
        Path jar = Path.of(Canonical.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        String digest = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(jar)));
        Path repo = Path.of(args[0]);
        boolean beforeRepair = digest.equals(PREPATCH_JAR);
        if (!beforeRepair) {
            Path receipt = args.length > 1 ? Path.of(args[1])
                    : repo.resolve("docs/experimental-results/v3.7/headline/run-receipt.json");
            String expected = new org.json.JSONObject(Files.readString(receipt))
                    .getJSONObject("experimentJar").getString("sha256");
            if (!digest.equals(expected)) throw new AssertionError("Unregistered JAR " + digest);
        }
        System.out.println("JAR SHA-256 = " + digest);
        System.out.println("Distances in order: raw, raw De Bruijn, JavaEgglog, JavaEgglog De Bruijn, Slotted, Fast, Certified");
        String fixture = Files.readString(repo.resolve("docs/experimental-results/v3.7/verification/mutable-univ.als"));
        System.out.println("Changing universe");
        var expected = beforeRepair ? List.of(0,0,0,0,0,4,4) : java.util.Collections.nCopies(7, 4);
        show(fixture, "lhs", "rhs", "A", true, expected, true);
        for (String[] pair : List.of(new String[]{"no none","no none"}, new String[]{"lone none","no none"},
                new String[]{"some none","not (no none)"}, new String[]{"one none","not (no none)"},
                new String[]{"(A' + univ) = univ","no none"}, new String[]{"(A' & univ) = A'","no none"})) {
            boolean differs = pair[0].contains("univ");
            System.out.println(pair[0] + " iff " + pair[1]);
            String text = "var sig A {} pred lhs {" + pair[0] + "} pred rhs {" + pair[1] +
                    "} check { lhs iff rhs } for 3 but 1..3 steps";
            int score = !differs ? 0 : pair[0].contains("+") ? 6 : 7;
            show(text, "lhs", "rhs", null, differs, java.util.Collections.nCopies(7, score), true);
        }
        System.out.println("trash_ltl snapshot in a future state");
        String corpus = Files.readString(repo.resolve("classified-data/trash_ltl/over/Eqz4jCpKro7rTzZhD_inv5.als"));
        show(corpus + "\nrun {inv5} for 3 but 1..3 steps", "inv5", "inv5c", "File",
                true, List.of(12,12,12,12,12,4,4), true);
    }
}
