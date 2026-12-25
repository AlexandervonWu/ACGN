package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Command;
import edu.mit.csail.sdg.ast.Expr;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import parser.ast.nodes.ModelUnit;

/** A binary field at scope three can have nine tuples, above the signed four-bit maximum. */
public final class BranchReplayRegressionTest {
    private BranchReplayRegressionTest() { }

    public static void main(String[] args) throws Exception {
        compare("#r > 0 implies no A", "not (#r > 0) or no A", "=>");
        compare("(#r > 0) iff (no A)", "(not (#r > 0) or no A) and (some A or #r > 0)", "<=>");
        compare("#r > 0 => no A else some A", "(#r > 0 and no A) or (not (#r > 0) and some A)", "else");
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP,
                "sig A { r: set A } pred large { #r > 0 } pred p { large[] implies {} }");
        var visitor = new MASGVisitor(module);
        visitor.visit(new ModelUnit(null, module), null);
        var p = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId("p")));
        String text = CanonicalBacktranslator.formula(p.normalizedForms());
        require(text.contains("=>"), "Lost opaque call branch in " + text);
        var diff = CompUtil.parseOneExpression_fromString(module, "not (p[] iff (" + text + "))");
        require(!sat(module, diff, true, 4), "Lost true consequent in " + text);
        System.out.println("BranchReplayRegressionTest passed");
    }

    private static void compare(String source, String expanded, String operator) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP,
                "sig A { r: set A }\npred original { " + source + " }\npred expanded { " + expanded + " }");
        var visitor = new MASGVisitor(module);
        visitor.visit(new ModelUnit(null, module), null);
        var before = CompUtil.parseOneExpression_fromString(module, "original[]");
        var other = CompUtil.parseOneExpression_fromString(module, "expanded[]");
        var witness = before.iff(other).not();
        require(sat(module, witness, true, 4), "Missing overflow control for " + source);
        require(!sat(module, witness, false, 4), "Unexpected modular difference for " + source);
        require(!sat(module, witness, true, 6), "Unexpected wide difference for " + source);
        var original = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId("original")));
        var control = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId("expanded")));
        var printed = CanonicalBacktranslator.formula(original.normalizedForms());
        require(printed.contains(operator), "Lost branch in " + printed);
        var after = CompUtil.parseOneExpression_fromString(module, printed);
        require(!sat(module, before.iff(after).not(), true, 4), "Changed meaning in " + printed);
        var left = CanonicalAlloyPipeline.prepare(original);
        var right = CanonicalAlloyPipeline.prepare(control);
        require(!left.equivalentTo(right), "Collapsed branch " + source);
        int fast = Canonical.distance(original, control);
        int certified = CanonicalAlloyPipeline.distance(left, right);
        require(fast > 0 && fast == certified, source + " scored " + fast + " and " + certified);
    }

    private static boolean sat(CompModule module, Expr formula, boolean forbid, int bits) throws Exception {
        var opts = new A4Options();
        opts.noOverflow = forbid;
        var cmd = new Command(false, 3, bits, 3, null, module.getAllReachableFacts().and(formula));
        return TranslateAlloyToKodkod.execute_command(A4Reporter.NOP, module.getAllReachableSigs(),
                cmd, opts).satisfiable();
    }

    private static void require(boolean condition, String detail) {
        if (!condition) throw new AssertionError(detail);
    }
}
