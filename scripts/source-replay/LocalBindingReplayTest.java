package is.fivefivefive.CanDis;

import java.nio.file.Files;
import org.json.JSONObject;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Func;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;

/** Exercise local restrictions, including their use after another prenex pass. */
public final class LocalBindingReplayTest {
    private static final String SOURCE = """
            sig A { links: set A, ticks: seq A }
            sig Selected in A {}
            pred keep[x:A] { some x.links }
            pred quantified {
                some Selected and (all p,q: {y:A | all z:y.links | z.links = y.links} | p.links = q.links)
            }
            pred grouped { all x,y: {z:A | keep[z]} | x.links = y.links }
            pred indexed { all a:A | a in Selected and (one i:a.ticks.inds | a.ticks[i] in Selected) }
            pred dependent {
                all a:A | some dead:Selected | all x,y: {z:a.links | keep[z]} | x.links = y.links
            }
            pred lifted { all p: {y:A | all z:y.links | z.links = y.links} | no p.links }
            pred widened { all x,y:A | x.links = y.links }
            pred pruned { all a:A | all x,y: {z:a.links | keep[z]} | x.links = y.links }
            pred unrestricted { all p:A | no p.links }
            """;

    private static Func predicate(CompModule module, String name) {
        return module.getAllFunc().makeConstList().stream()
                .filter(f -> f.label.equals("this/" + name)).findFirst().orElseThrow();
    }

    private static void negativeControls() {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, SOURCE);
        var file = new JSONObject();
        var checker = new SourceReplayChecker(module, file);
        var results = new JSONObject();
        for (var pair : new String[][] {
                {"grouped", "widened"}, {"dependent", "pruned"}, {"lifted", "unrestricted"}}) {
            checker.add(predicate(module, pair[0]), predicate(module, pair[1]).getBody(), results, pair[0]);
        }
        if (!checker.checkContext()) throw new AssertionError(file);
        checker.test(checker.queries);
        for (var query : checker.queries) {
            if (!"SAT".equals(results.optString(query.kind()))) throw new AssertionError(results);
        }
    }

    public static void main(String[] args) throws Exception {
        var path = Files.createTempFile("local-binding-", ".als");
        var file = new JSONObject();
        try {
            Files.writeString(path, SOURCE);
            SourceReplay.run(path, file, true, 1, ignored -> {});
        } finally {
            Files.deleteIfExists(path);
        }
        if (!"SAT".equals(file.optString("context")) || file.optInt("count") != 9)
            throw new AssertionError(file);
        for (int i = 0; i < file.getInt("count"); i++) {
            var p = file.getJSONArray("preds").getJSONObject(i);
            var check = file.getJSONArray("checks").getJSONObject(i);
            if (!p.optBoolean("parsed") || !p.has("digest") || !p.has("ir") || p.optInt("witnesses") <= 0
                    || !"UNSAT".equals(check.optString("body")) || check.has("bodyFallback"))
                throw new AssertionError(p + " " + check);
        }
        negativeControls();
        System.out.println("LocalBindingReplayTest passed");
    }
}
