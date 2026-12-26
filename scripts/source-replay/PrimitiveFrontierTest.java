package is.fivefivefive.CanDis;

import java.util.Set;
import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import parser.ast.nodes.ModelUnit;

/** A unary column proof must not authorize a different native edit tree. */
public final class PrimitiveFrontierTest {
    private static void compare(Canonical.Prepared x, Canonical.Prepared y) {
        var a = CanonicalAlloyPipeline.prepare(x);
        var b = CanonicalAlloyPipeline.prepare(y);
        var nativeCheck = NativeOperationComparison.compare(x, y, a, b);
        int fast = Canonical.distance(x, y);
        if (fast <= 0 || fast != CanonicalAlloyPipeline.distance(a, b)
                || nativeCheck.status() != NativeOperationComparison.Status.MATCHED) {
            throw new AssertionError(nativeCheck.status() + " " + nativeCheck.reason());
        }
    }

    private static void exercise(String column) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, """
                sig Item, Label {}
                sig Box { links: Item -> %s }
                pred unique { all x: Box | lone (x.links).(0) }
                pred present { all x: Box | some (x.links).(0) }
                """.formatted(column));
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("unique", "present"), module);
        visitor.visit(new ModelUnit(null, module), null);
        var x = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId("unique")));
        var y = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId("present")));
        compare(x, y);
        compare(y, x);
    }

    public static void main(String[] args) throws Exception {
        exercise("Label");
        exercise("Int");
        System.out.println("PrimitiveFrontierTest passed");
    }
}
