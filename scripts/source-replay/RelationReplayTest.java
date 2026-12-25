package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Expr;
import edu.mit.csail.sdg.ast.Func;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import org.json.JSONObject;

/** Exercise the solver boundary as well as the syntactic side conditions. */
public final class RelationReplayTest {
    private static void check(boolean ok, Object detail) {
        if (!ok) throw new AssertionError(detail);
    }

    private static CompModule model(String text) {
        return CompUtil.parseEverything_fromString(A4Reporter.NOP, "sig A { edge: set A }\n" + text);
    }

    private static Func target(CompModule m) {
        return m.getAllFunc().makeConstList().stream()
                .filter(f -> f.label.equals("this/target")).findFirst().orElseThrow();
    }

    private static void retained(String body) {
        Expr e = target(model("pred target { " + body + " }")).getBody();
        check(RelationReplay.reduce(e) == e, body);
    }

    private static JSONObject compare(String prefix, String body, String candidate, String expected) {
        var m = model(prefix + "\npred target { " + body + " }");
        var file = new JSONObject();
        var checker = new SourceReplayChecker(m, file);
        var row = new JSONObject();
        checker.add(target(m), CompUtil.parseOneExpression_fromString(m, candidate), row, "body");
        check(checker.checkContext(), file);
        checker.test(checker.queries);
        check(row.getString("body").equals(expected), body + " " + row);
        check(row.has("bodyWitness") == expected.equals("SAT"), row);
        return row;
    }

    private static void assisted(JSONObject row, String law) {
        var evidence = row.getJSONObject("bodyFallback");
        check(evidence.getString("law").endsWith("." + law)
                && evidence.has("directError") && !row.has("bodyError"), row);
    }

    public static void main(String[] args) {
        retained("all r: A -> one A | some A");
        retained("some s: seq A | no s");
        retained("some r: some A | no r");
        retained("all r: A -> A, x: A.r | some x");
        retained("some disj r,s: A -> A | no r");
        retained("some r: A -> A | no (r + edge)");
        retained("all r: A -> A | r in ~r");
        retained("one r: A -> A | r = r");

        String subset = "all r: A -> A | r in edge";
        assisted(compare("", subset, "(A -> A) in edge", "UNSAT"), "subsetBounds");
        assisted(compare("", subset, "no none", "SAT"), "subsetBounds");
        assisted(compare("", "all r: A -> A | r not in edge", "some none", "UNSAT"), "subsetBounds");
        assisted(compare("", "some r: A -> A | no (A.r & A)", "no none", "UNSAT"), "emptyWitness");
        assisted(compare("", "eventually (all r: A -> A | r = r)", "always no none", "UNSAT"), "unused");
        String helper = "pred used[s: seq A] { some s.elems }";
        assisted(compare(helper, "some s: seq A | used[s]", "some v: seq A | used[v]", "UNSAT"), "pointwise");
        assisted(compare("", "all x:A, r:x -> A | some r",
                "all y:A, s:A -> A | s in y -> A implies some s", "UNSAT"), "pointwise");

        // Both existentials hold whenever A is inhabited, using different witnesses.
        var stronger = compare("fact { some A }", "some r: A -> A | no r",
                "some s: A -> A | some s", "ERROR");
        check(!stronger.has("bodyFallback") && stronger.getJSONObject("bodyPointwise")
                .getString("outcome").equals("INCONCLUSIVE"), stronger);
        var changed = compare("", "some r: A -> one A | no r",
                "some s: A -> A | no s", "ERROR");
        check(!changed.has("bodyFallback"), changed);

        String hidden = "pred hidden { all r: A -> A | no r }";
        assisted(compare(hidden, "hidden", "hidden", "UNSAT"), "lift_family");
        var flipped = compare(hidden, "hidden", "not hidden", "ERROR");
        check(!flipped.has("bodyFallback") && !flipped.getJSONObject("bodyOpenCall")
                .getBoolean("transferable"), flipped);
        var recursive = compare("pred loop { loop }", "loop", "loop", "ERROR");
        check(recursive.getJSONObject("bodyOpenCall").getBoolean("recursive")
                && !recursive.has("bodyFallback"), recursive);
        assisted(compare("", "some r,s:A->A | r != s",
                "some u:A->A | some v:A->A | v != u", "UNSAT"), "liftPrefix");
        assisted(compare("", "all disj r,s: A->A | no (r & s)",
                "all disj u,v: A->A | no (v & u)", "UNSAT"), "liftPrefix");
        var overlap = compare("", "all disj r,s:A->A | no (r & s)",
                "all u,v:A->A | no (v & u)", "ERROR");
        check(overlap.getJSONObject("bodyPrefix").getString("outcome").equals("INCONCLUSIVE"), overlap);
        assisted(compare("", "all x:A | some r:x->A | some r",
                "all y:A | some s:A->A | s in y->A and some s", "UNSAT"), "liftPrefix");
        retained("one r:A->A | r in edge");
        retained("one r:A->one A | A in A");
        assisted(compare("", "one r:edge | A in A", "no edge", "UNSAT"), "uniqueSubset");
        assisted(compare("fact { some edge }", "one r:edge | A in A", "no none", "SAT"), "uniqueSubset");
        var future = compare("var sig B { nextB: set B }", "always (all r:nextB | eventually B.r in B)",
                "always (all s:B->B | s in nextB implies eventually B.s in B)", "UNSAT");
        assisted(future, "liftPrefix");
        check(future.getJSONObject("bodyFallback").getString("states").equals("all"), future);
        var later = compare("sig B { var nextB: set B } fact { no nextB and after some nextB }",
                "all r:nextB | no r", "all s:nextB | s = s", "ERROR");
        check(later.has("bodyPrefix") && !later.has("bodyFallback"), later);
        System.out.println("RelationReplayTest passed");
    }
}
