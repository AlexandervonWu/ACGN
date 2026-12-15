package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.asg.Multigraph;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import parser.ast.nodes.ModelUnit;

/** Check representative identity before scoring, in both orders and scopes. */
public final class NormalizationTest {
    private static void require(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static Multigraph[] parse(String text, String... names) {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, text);
        var visitor = new MASGVisitor(new GlobalVariables(),module);
        visitor.visit(new ModelUnit(null,module),null);
        var roots = new Multigraph[names.length];
        for (int i=0; i<names.length; i++)
            roots[i] = visitor.getForest().get(visitor.getForestId(names[i]));
        return roots;
    }

    private static void structural(String text, String... names) {
        var roots = parse(text,names);
        String expected = CanonicalAlloyPipeline.prepare(roots[0]).stableForm();
        for (var left : roots) {
            var form = CanonicalAlloyPipeline.prepare(left);
            require(form.stableForm().equals(expected),"Separate extraction differs");
            for (var right : roots) {
                if (left == right) continue;
                var pair = Canonical.prepareTogether(left,right);
                require(!pair.jointRules().isEmpty(),"Missing proof edge or path");
                require(Canonical.irTemporalFol(pair.left()).equals(Canonical.irTemporalFol(pair.right())),
                        "Fast normal forms differ");
                var a = CanonicalAlloyPipeline.prepare(pair.left());
                var b = CanonicalAlloyPipeline.prepare(pair.right());
                require(a.stableForm().equals(expected) && b.stableForm().equals(expected)
                        && a.digest().equals(b.digest()),"Joint representative differs");
            }
        }
    }

    public static void main(String[] args) {
        structural("sig Node { edge: set Node } sig Goal in Node {} "
                + "pred a {all v:Node | some g:Goal | g in v.^(~edge)} "
                + "pred b {all z:Node | some Goal & (^edge).z}", "a","b");
        structural("sig U {} sig A,B in U {} pred a { A in B } "
                + "pred b { no A-B } pred c { no A-B }", "a","b","c");
        var roots = parse("sig Thing {} pred a { #Thing > 0 } pred b { some Thing } "
                + "check small {a iff b} for 7 but 4 Int check wide {a iff b} for 8 but 4 Int","a","b");
        var a = CanonicalAlloyPipeline.prepare(roots[0]);
        var b = CanonicalAlloyPipeline.prepare(roots[1]);
        require(!a.digest().equals(b.digest()),"An unbounded count was folded");
        String key = null;
        for (int i=0; i<2; i++) {
            var small = CanonicalAlloyPipeline.normalizeForCommand(roots[i],roots[1-i],0);
            var wide = CanonicalAlloyPipeline.normalizeForCommand(roots[i],roots[1-i],1);
            require(small.sameForm() && small.left().stableForm().equals(small.right().stableForm()),
                    "Bounded equivalence did not canonicalize");
            if (key == null) key = small.left().digest();
            require(key.equals(small.left().digest()) && !wide.sameForm(),"Scope or order leaked");
        }
        require(a.stableForm().equals(CanonicalAlloyPipeline.prepare(roots[0]).stableForm())
                && b.stableForm().equals(CanonicalAlloyPipeline.prepare(roots[1]).stableForm()),"Mutated roots");
        System.out.println("Verified independent, joint, transitive and command-scoped canonical forms");
    }
}
