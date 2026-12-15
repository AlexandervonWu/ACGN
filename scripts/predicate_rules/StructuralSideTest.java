package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import parser.ast.nodes.ModelUnit;
import java.util.*;

/** Lightweight, solver-independent command-free checks on the exact pattern registry. */
public final class StructuralSideTest {
    private static void require(boolean ok, String why) {
        if (!ok) throw new AssertionError(why);
    }

    private static FormulaShape read(CompModule m, String text) {
        var e = CompUtil.parseOneExpression_fromString(m, text);
        require(e.errors.isEmpty() && e.type().is_bool, text);
        return FormulaShape.of(e);
    }

    private static void accepts(CompModule m, String left, String right, boolean allow) {
        var a = read(m, left);
        var b = read(m, right);
        var ids = SideRules.structural(m, a, b);
        require(ids.equals(SideRules.structural(m, b, a)) && ids.isEmpty() != allow,
                left + " versus " + right + " " + ids);
    }

    private static List<FormulaShape> alternatives(CompModule m, FormulaShape input) {
        var choices = SideRules.candidates(m, input);
        FormulaShape prior = null;
        for (var c : choices) {
            require(SideRules.ORDER.compare(c, input) < 0 && (prior == null || SideRules.ORDER.compare(prior, c) < 0),
                    "Candidate order");
            require(!SideRules.structural(m, input, c).isEmpty(), "Missing derivation: " + input + " to " + c);
            prior = c;
        }
        return choices;
    }

    // Resolve only the two witnesses being compared, without a command or
    // other variants that might supply an unintended intermediate proof.
    private static void sameForm(String declarations, String left, String right, String family) {
        var module = RankedRules.parse(declarations + "\npred referenceBody { " + left
                + " }\npred variantBody { " + right + " }\n");
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        var a = visitor.getForest().get(visitor.getForestId("referenceBody"));
        var b = visitor.getForest().get(visitor.getForestId("variantBody"));
        var why = family + " " + left + " versus " + right;
        require(a != null && b != null && a != b, "Unresolved roots: " + why);
        var expected = CanonicalAlloyPipeline.prepare(a).stableForm();
        require(expected.equals(CanonicalAlloyPipeline.prepare(b).stableForm()), "Different stable forms: " + why);
        var pair = Canonical.prepareTogether(a, b);
        require(!pair.jointRules().isEmpty(), "Missing joint proof: " + why);
        require(expected.equals(CanonicalAlloyPipeline.prepare(pair.left()).stableForm())
                && expected.equals(CanonicalAlloyPipeline.prepare(pair.right()).stableForm()),
                "Different joint stable forms: " + why);
    }

    public static void main(String[] args) {
        var ordinary = "sig U {R, S, T, V: set U, F: U -> U} sig A, B, C, D in U {}";
        var partitioned = "abstract sig A {R:set A} sig B,C extends A {}";
        var m = RankedRules.parse(ordinary);
        var split = RankedRules.parse(partitioned);
        int variants = 0, alternatives = 0;
        for (var family : RankedRules.families()) {
            var partition = family.guards().contains("partition:A:B:C");
            var model = partition ? split : m;
            var uppers = new TreeSet<String>();
            if (!partition) for (var guard : family.guards()) uppers.add(guard.split(":")[2]);
            FormulaShape reference = null;
            String referenceText = null;
            for (var form : family.forms()) {
                var text = form.text();
                for (var upper : uppers) text = text.replaceAll("\\b" + upper + "\\b", "U");
                var x = read(model, text);
                if (reference == null) {
                    reference = x;
                    referenceText = text;
                } else {
                    require(!SideRules.structural(model, reference, x).isEmpty(), family.name() + ": " + text);
                    sameForm(partition ? partitioned : ordinary, referenceText, text, family.name());
                    variants++;
                }
                alternatives += alternatives(model, x).size();
            }
        }
        require(variants == 501 && alternatives > 0, "Missing ranked variants");
        accepts(m, "no (A - B)", "A in B", true);
        accepts(m, "all y:U | one x:U | y in x.R", "all t:U | one R.t", true);
        accepts(m, "all y:U | one x:A | y in x.R", "all t:U | one R.t", false);
        accepts(m, "all x:set U | x !in A", "all x:set U | x-A=x", false);
        accepts(m, "#U > 0", "some U", false);
        accepts(m, "A in B", "A=B", false);
        accepts(m, "R in A->B", "R.U in A", false);
        require(SideRules.candidates(m, read(m, "#U = 0")).isEmpty(), "Unbounded count");
        var dynamic = RankedRules.parse("var sig U {} sig A,B in U {}");
        accepts(dynamic, "A in B", "no A-B", false);
        require(SideRules.candidates(dynamic, read(dynamic, "no A-B")).isEmpty(), "Dynamic model");
        var unbound = new FormulaShape("bound:1", List.of());
        require(SideRules.candidates(m, new FormulaShape("NOT_IN", List.of(unbound, unbound))).isEmpty(),
                "Dangling variable");
        System.out.println("Verified " + variants + " ranked stable-form equalities and "
                + alternatives + " descending alternatives");
    }
}
