package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.alloy4.ErrorSyntax;
import edu.mit.csail.sdg.alloy4.ErrorType;
import edu.mit.csail.sdg.parser.CompUtil;
import org.json.JSONObject;

public final class OpenCallReplayTest {
    private static void check(boolean ok, Object detail) {
        if (!ok) throw new AssertionError(detail);
    }

    private static JSONObject retry(String declarations, String candidate) {
        var m = CompUtil.parseEverything_fromString(A4Reporter.NOP, "sig A { edge: lone A }\n" + declarations);
        var f = m.getAllFunc().makeConstList().stream().filter(x -> x.label.equals("this/target"))
                .findFirst().orElseThrow();
        var checker = new SourceReplayChecker(m, new JSONObject());
        var row = new JSONObject();
        checker.add(f, CompUtil.parseOneExpression_fromString(m, candidate), row, "body");
        check(checker.checkContext(), declarations);
        var query = checker.queries.get(0);
        try {
            checker.solve(query.diff());
            throw new AssertionError("Expected a direct refusal for " + declarations);
        } catch (ErrorSyntax | ErrorType ex) {
            row.put("body", "SAT");
            check(!OpenCallReplay.retry(checker, query, ex), row);
            row.put("body", "ERROR").put("bodyError", SourceReplayChecker.error(ex));
            boolean applied = OpenCallReplay.retry(checker, query, ex);
            check(row.getString("body").equals("ERROR") && row.has("bodyError"), row);
            check(applied == row.has("bodyOpenCall"), row);
            return row.optJSONObject("bodyOpenCall");
        }
    }

    private static void expect(String declarations, String candidate, String verdict, boolean transferable) {
        var result = retry(declarations, candidate);
        check(result != null && result.getString("verdict").equals(verdict)
                && result.getBoolean("transferable") == transferable, result);
    }

    public static void main(String[] args) {
        String opaque = """
                pred hidden[x, y: A] { some r: A -> A | x -> y in r }
                pred target { all x,y: A | some x.edge implies hidden[x,y] }
                """;
        expect(opaque, "all a,b: A | some a.edge implies hidden[a,b]", "UNSAT", true);
        expect(opaque, "all a,b: A | some a.edge implies hidden[b,a]", "SAT", false);
        expect(opaque, "all a,b: A | some a.edge implies not hidden[a,b]", "SAT", false);
        String nullary = """
                pred left { all r: A -> A | no r }
                pred right { some A }
                pred target { left iff right }
                """;
        expect(nullary, "right iff left", "UNSAT", true);
        expect(nullary, "left and right", "SAT", false);
        check(retry(nullary, "left iff left") == null, "Mismatched targets");
        String recursive = """
                pred visit[x: A] { some x.edge implies visit[x.edge] }
                pred target { all a: A | visit[a.edge] }
                """;
        expect(recursive, "all b: A | visit[b.edge]", "UNSAT", false);
        expect(recursive, "all b: A | not visit[b.edge]", "SAT", false);
        String mutual = """
                pred left[x: A] { right[x] }
                pred right[x: A] { left[x] }
                pred target { some a: A | left[a] }
                """;
        expect(mutual, "some b: A | left[b]", "UNSAT", false);
        check(retry("pred h { #A > 0 and h } pred target { h }", "h") == null, "Hidden arithmetic");
        check(retry("pred target { all x,y: disj A | x=y }", "no A") == null, "Invalid local disjoint");
        System.out.println("OpenCallReplayTest passed");
    }
}
