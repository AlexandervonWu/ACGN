package is.fivefivefive.CanDis;

import java.util.List;
import org.json.JSONObject;
import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;

public final class SourceReplayTest {
    private static void check(boolean ok, Object detail) {
        if (!ok) throw new AssertionError(detail);
    }

    private static CompModule module(String declarations) {
        return CompUtil.parseEverything_fromString(A4Reporter.NOP, "sig A {}\n" + declarations);
    }

    private static Func predicate(CompModule m, String name) {
        return m.getAllFunc().makeConstList().stream()
                .filter(f -> f.label.equals("this/" + name)).findFirst().orElseThrow();
    }

    private static void projection(String text, int expected) {
        var m = module("pred target { " + text + " }");
        var body = predicate(m, "target").getBody();
        var projected = UnusedRelationFallback.project(body);
        check(projected.removed().size() == expected, text);
        if (expected == 0) check(projected.formula() == body, text);
    }

    private static void groups() {
        var m = module("""
                pred unused { all disj x,y: A, r: x -> A, s: r | some x }
                pred used { all x: A, r: x -> A | some r }
                pred simple { some A }
                """);
        var file = new JSONObject();
        var solver = new SourceReplayChecker(m, file);
        var rows = List.of(new JSONObject(), new JSONObject(), new JSONObject(),
                new JSONObject(), new JSONObject(), new JSONObject());
        Expr some = predicate(m,"simple").getBody();
        Expr used = predicate(m,"used").getBody();
        solver.add(predicate(m,"unused"), ExprConstant.TRUE, rows.get(0), "body");
        solver.add(predicate(m,"unused"), ExprConstant.FALSE, rows.get(1), "root");
        solver.add(predicate(m,"used"), ExprConstant.TRUE, rows.get(2), "body");
        solver.add(predicate(m,"simple"), some, rows.get(3), "body");
        solver.add(predicate(m,"simple"), some.not(), rows.get(4), "body");
        solver.add(predicate(m,"unused"), used, rows.get(5), "body");
        check(solver.checkContext(), file);
        solver.test(solver.queries);
        check(rows.get(0).getString("body").equals("UNSAT") &&
                rows.get(0).getJSONObject("bodyFallback").getJSONArray("removed").length()==2, rows);
        check(rows.get(1).getString("root").equals("SAT") && rows.get(1).has("rootFallback")
                && rows.get(1).has("rootWitness"), rows);
        check(rows.get(2).getString("body").equals("ERROR") && !rows.get(2).has("bodyFallback"), rows);
        check(rows.get(3).getString("body").equals("UNSAT") && !rows.get(3).has("bodyFallback"), rows);
        check(rows.get(4).getString("body").equals("SAT") && !rows.get(4).has("bodyFallback"), rows);
        check(rows.get(5).getString("body").equals("ERROR") && rows.get(5).has("bodyRetryError"), rows);
    }

    private static void scoped(String prelude, String expected) {
        var m = module(prelude + "\npred target[x:A] { all r: x -> A | some x }");
        var file = new JSONObject();
        var checker = new SourceReplayChecker(m, file);
        var result = new JSONObject();
        checker.add(predicate(m, "target"), ExprConstant.FALSE, result, "body");
        checker.checkContext();
        checker.test(checker.queries);
        check(result.getString("body").equals(expected), result);
        check(result.has("bodyFallback") == expected.equals("SAT"), result);
    }

    public static void main(String[] args) {
        projection("all x: A, r: x -> A, t: r | some x", 2);
        projection("all x: A, r: x -> A, t: r | some r", 1);
        projection("all x: A, r: x -> A, t: r | some t", 0);
        projection("all x: A, r: x -> A | all y: x.r | some y", 0);
        projection("all x: A, r: x -> A, y: x.r | some x", 0);
        projection("all x: A, r: x -> one A | some x", 0);
        projection("all x: A, disj r,s: x -> A | some x", 0);
        projection("all x: A | no A", 0);
        projection("one r: A -> A | some A", 0);
        projection("some r: A -> A | some A", 0);
        groups();
        scoped("", "SAT");
        scoped("fact { some A and no A }", "VACUOUS");
        scoped("fact { always some A }", "ERROR");
        System.out.println("SourceReplayTest passed");
    }
}
