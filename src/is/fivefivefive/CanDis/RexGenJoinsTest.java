package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Command;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.ACGN.alloy.SigSymbol;
import is.fivefivefive.CanDis.core.EGraphNode;
import java.util.Collections;
import java.util.List;
import java.util.Set;
import parser.ast.nodes.ModelUnit;

/** Parser-to-e-graph rewrites and native Alloy countermodels for their guard boundaries. */
public final class RexGenJoinsTest {
    private static final String DECLS = """
        sig A { r, s: set A }
        sig B {}
        sig Part extends A { toWide: set A }
        sig More { toPart: set Part }
        sig Slice in A {}
        one sig Key in A {}
        lone sig Maybe in A {}
        some sig Many in A {}
        """;

    public static void main(String[] args) throws Exception {
        pair("unary converse left", "Slice.(~r)", "r.Slice", true);
        pair("unary converse right", "(~r).Slice", "Slice.r", true);
        pair("product right", "r.(Slice -> B)", "(r.Slice) -> B", true);
        pair("product left", "(B -> Slice).r", "B -> (Slice.r)", true);
        pair("positive projection left", "Key.(Key -> B)", "B", true);
        pair("positive projection right", "(B -> Many).Many", "B", true);
        pair("typed projection left", "A.(A -> r)", "r", true);
        pair("typed projection right", "(r -> A).A", "r", true);
        pair("optional projection", "Slice.(Slice -> B)", "B", false);
        pair("erased subset projection", "Slice.(Slice -> r)", "r", false);
        pair("carrier positive left", "A.(^r)", "A.r", true);
        pair("carrier positive right", "(^r).A", "r.A", true);
        pair("carrier star left", "A.(*r)", "A", true);
        pair("carrier star right", "(*r).A", "A", true);
        pair("subset carrier", "Slice.(*r)", "Slice", false);
        pair("difference left boundary", "(A - Slice).(Slice -> B)", "B - B", true);
        pair("difference right boundary", "(B -> Slice).(A - Slice)", "B - B", true);
        pair("removed left boundary", "Slice.((A - Slice) -> B)", "B - B", true);
        pair("removed right boundary", "(B -> (A - Slice)).Slice", "B - B", true);
        pair("singleton intersection left", "(Maybe.r) & (Maybe.s)", "Maybe.(r & s)", true);
        pair("singleton intersection right", "(r.Key) & (s.Key)", "(r & s).Key", true);
        pair("unrestricted join intersection", "(A.r) & (A.s)", "A.(r & s)", false);
        pair("higher-arity difference", "(r - s).(s -> B)", "(none -> none -> none)", false);
        // Binary tuples are nonempty here but their join boundary is disjoint.
        formulaPair("higher-arity nonempty projection",
                "some ((Key -> B).((Key -> B) -> A))", "some A",
                "some B and not (lhs iff rhs)",
                false);
        formulaPair("alpha-renamed unary boundary", "all x : A | some (x.(~r))",
                "all y : A | some (r.y)", "not (lhs iff rhs)", true);
        for (String decl : List.of("A", "one A", "some A", "lone A", "set A")) {
            boolean positive = decl.equals("A") || decl.equals("one A") || decl.equals("some A");
            boolean unique = decl.equals("A") || decl.equals("one A") || decl.equals("lone A");
            String quant = "some x : " + decl + " | ";
            formulaPair("bound projection " + decl, quant + "no x.r and x.(x -> B) = B",
                    quant + "no x.r and B = B", quant + "x.(x -> B) != B", positive);
            formulaPair("bound intersection " + decl, quant + "(x.r & x.s) = A",
                    quant + "x.(r & s) = A", quant + "(x.r & x.s) != x.(r & s)", unique);
        }
        formulaPair("shadowed declaration", "some x:A | some x.r and (some x:set A | no x and x.(x->B) = B)",
                "some x:A | some x.r and (some x:set A | no x and B = B)",
                "some B and some r and (some x:set A | no x and x.(x->B) != B)", false);
        formulaPair("an individual is not its full carrier", "all x:A | x.(*r) = x",
                "all x:A | x = x", "some x:A | x.(*r) != x", false);
        compare("called parameter multiplicity", "[x: one A]", "x.(x -> B) = B", "B = B",
                "not (lhs[none] iff rhs[none])", false);
        compare(DECLS + "var sig Moving { var edge: set Moving }", "mutable carrier at a different state", "",
                "Moving.(*(edge')) = Moving", "Moving = Moving",
                "some Moving.(*(edge')) - Moving", false);
        pair("domain-only positive left", "Part.(^toWide)", "Part.toWide", true);
        pair("domain-only positive right", "(^toWide).Part", "toWide.Part", true);
        pair("range-only positive left", "Part.(^toPart)", "Part.toPart", true);
        pair("range-only positive right", "(^toPart).Part", "toPart.Part", true);
        pair("range-only star", "Part.(*toPart)", "Part", true);
        pair("domain-only star", "(*toWide).Part", "Part", true);
        pair("domain does not contain the range", "Part.(*toWide)", "Part", false);
        pair("range does not contain the domain", "(*toPart).Part", "Part", false);
        pair("restricted arbitrary unary carrier", "Slice.(* (r :> Slice))", "Slice", true);
        pair("restricted arbitrary unary carrier mirror", "(*(Slice <: r)).Slice", "Slice", true);
        rejectForeignMultiplicity();
        RexGenTemporalCarrierTest.check();
        System.out.println("RexGenJoinsTest passed");
    }

    private static void pair(String name, String left, String right, boolean equal) throws Exception {
        CompModule schema = CompUtil.parseEverything_fromString(A4Reporter.NOP, DECLS);
        int arity = CompUtil.parseOneExpression_fromString(schema, left).type().arity();
        String columns = String.join(" -> ", Collections.nCopies(arity, "univ"));
        String params = "[expected: set (" + columns + ")]";
        compare(name, params, "(" + left + ") = expected", "(" + right + ") = expected",
                "(" + left + ") != (" + right + ")", equal);
    }

    private static void formulaPair(String name, String left, String right, String inequivalence,
            boolean equal) throws Exception {
        compare(name, "", left, right, inequivalence, equal);
    }

    private static void compare(String name, String params, String left, String right, String inequivalence,
            boolean equal) throws Exception {
        compare(DECLS, name, params, left, right, inequivalence, equal);
    }

    private static void compare(String declarations, String name, String params, String left, String right,
            String inequivalence, boolean equal) throws Exception {
        String source = declarations + "\npred lhs" + params + " { " + left + " }\npred rhs" + params + " { " + right + " }";
        CompModule module = CompUtil.parseEverything_fromString(A4Reporter.NOP, source);
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("lhs", "rhs"), module);
        visitor.visit(new ModelUnit(null, module), null);
        var lhs = Canonical.prepare(visitor.getForest().get(visitor.getForestId("lhs")));
        var rhs = Canonical.prepare(visitor.getForest().get(visitor.getForestId("rhs")));
        if ((Canonical.distance(lhs, rhs) == 0) != equal)
            throw new AssertionError(name + " canonical distance: " + Canonical.irTemporalFol(lhs)
                    + " compared with " + Canonical.irTemporalFol(rhs));
        var certifiedLeft = CanonicalAlloyPipeline.prepare(lhs);
        var certifiedRight = CanonicalAlloyPipeline.prepare(rhs);
        if ((CanonicalAlloyPipeline.distance(certifiedLeft, certifiedRight) == 0) != equal
                || certifiedLeft.canonicalObservation().equivalentTo(certifiedRight.canonicalObservation()) != equal) {
            throw new AssertionError(name + " certified canonical distance or observation");
        }
        var options = new A4Options();
        options.solver = kodkod.engine.satlab.SATFactory.get("sat4j");
        var diff = CompUtil.parseOneExpression_fromString(module, inequivalence);
        boolean counterexample = TranslateAlloyToKodkod.execute_command(A4Reporter.NOP, module.getAllReachableSigs(),
                new Command(false, 3, 4, 4, null, diff), options).satisfiable();
        if (equal == counterexample) throw new AssertionError(name + " unexpected Alloy SAT=" + counterexample);
    }

    private static void rejectForeignMultiplicity() throws Exception {
        CompModule local = CompUtil.parseEverything_fromString(A4Reporter.NOP, "sig Same {}");
        CompModule foreign = CompUtil.parseEverything_fromString(A4Reporter.NOP, "one sig Same {}");
        SigSymbol plain = SigSymbol.fromParser(local.getAllReachableUserDefinedSigs().get(0), local);
        SigSymbol singleton = SigSymbol.fromParser(foreign.getAllReachableUserDefinedSigs().get(0), foreign);
        if (plain.isParserAtMostOneSignature() || plain.isParserNonemptySignature()
                || !singleton.isParserAtMostOneSignature() || !singleton.isParserNonemptySignature()) {
            throw new AssertionError("parser declaration multiplicity");
        }
        EGraphNode.beginGraph();
        try {
            EGraphNode leaf = new EGraphNode(1, EGraphNode.Opcode.GLOBALBINDING, List.of(), false, 0, false,
                    EGraphNode.Metatype.ATOMIC);
            leaf.setSourceName(plain.getName());
            leaf.setSourceType("Signature");
            leaf.setSemanticIdentity(plain.getSemanticIdentity());
            leaf.setExactAlloyType(plain.parserExactType());
            leaf.attachParserSignatureEvidence(plain);
            try {
                leaf.attachParserSignatureEvidence(singleton);
                throw new AssertionError("foreign singleton declaration accepted");
            } catch (IllegalArgumentException expected) {
                // A matching name and shape cannot authenticate a different module.
            }
        } finally {
            EGraphNode.endGraph();
        }
    }
}
