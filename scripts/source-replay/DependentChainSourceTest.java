package is.fivefivefive.CanDis;

import java.util.List;
import java.util.Set;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Sig;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.alloy.ExactAlloyType;
import is.fivefivefive.ACGN.alloy.SigSymbol;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.theory.AlloyTypeBridge;
import is.fivefivefive.CanDis.theory.CertificateVerifier;
import is.fivefivefive.CanDis.theory.DependentChainKind;
import is.fivefivefive.CanDis.theory.DependentChainLeaf;
import is.fivefivefive.CanDis.theory.DependentChainTheory;
import is.fivefivefive.CanDis.theory.DependentTypeDag;
import is.fivefivefive.CanDis.theory.GraphType;
import parser.ast.nodes.ModelUnit;

/** Reconstruct named carrier evidence through the real parser and adapter. */
public final class DependentChainSourceTest {
    private static final String SOURCE = """
            abstract sig P {}
            sig A, B extends P {}
            sig Part in P {}
            sig C, D {}
            pred indexed[i: Int, r: Int -> C] { some i.r }
            pred barrier[i: Int, r: Int -> Int, s: Int -> D] { some (r.i).s }
            pred first[r: univ -> univ] { r = ((A+B) -> (C+D)) }
            pred second[r: univ -> univ] { r = ((C+D) -> (A+B)) }
            pred nested[r: univ -> univ -> univ] { r = (((A+B) -> C) -> D) }
            """;

    private static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
    }

    private static void reject(Runnable action, String message) {
        try {
            action.run();
        } catch (IllegalArgumentException expected) {
            return;
        }
        throw new AssertionError(message);
    }

    private static SigSymbol sig(CompModule module, String name) {
        for (var sig : module.getAllReachableUserDefinedSigs())
            if (sig.label.equals("this/" + name)) return SigSymbol.fromParser(sig, module);
        throw new AssertionError(name);
    }

    private static CanonicalAlloyPipeline.Prepared prepare(CompModule module, String name) throws Exception {
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of(name), module);
        visitor.visit(new ModelUnit(null, module), null);
        return CanonicalAlloyPipeline.prepare(Canonical.prepareIndependent(
                visitor.getForest().get(visitor.getForestId(name))));
    }

    private static void primitive(DependentChainLeaf leaf) {
        check(leaf.typeRule() == DependentChainTheory.LeafTypeRule.PRIMITIVE_SET_SINGLETON
                && leaf.port().schema().type().equals(GraphType.INT), "Missing primitive singleton proof");
        var dag = leaf.outputTypeDag();
        check(dag.relationType().equals(GraphType.relation(GraphType.INT))
                && dag.alternatives().get(0).get(0).ancestry().equals(
                    List.of(GraphType.INT, GraphType.constructor("AlloySig:univ"))), "Incomplete Int evidence");
    }

    public static void main(String[] args) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, SOURCE);
        var other = CompUtil.parseEverything_fromString(A4Reporter.NOP, SOURCE);
        var indexed = prepare(module, "indexed").semanticArtifact().dependentChainConstructions()
                .stream().filter(c -> c.source().kind() == DependentChainKind.JOIN).findFirst().orElseThrow();
        CertificateVerifier.verify(indexed);
        primitive(indexed.source().leafInputs().get(0));
        var barrier = prepare(module, "barrier").semanticArtifact().guardedJoinConstructions()
                .stream().findFirst().orElseThrow();
        CertificateVerifier.verify(barrier);
        check(barrier.source().leaves().size() == 3, "Unary barrier lost");
        primitive(barrier.source().leaves().get(1).leaf());

        var a = sig(module, "A").parserExactType();
        var b = sig(module, "B").parserExactType();
        var p = sig(module, "P").parserExactType();
        var union = ExactAlloyType.parserCertifiedRelationUnion(List.of(a, b));
        check(union.isParserCertifiedAbstractCoverOf(p), "Complete cover refused");
        check(!a.isParserCertifiedAbstractCoverOf(p), "Incomplete coverage");
        check(SigSymbol.parserCertifiedAbstractCover(List.of(sig(module, "A"), sig(module, "Part"))) == null,
                "Subset closed a missing branch");
        check(!union.isParserCertifiedAbstractCoverOf(sig(other, "P").parserExactType()), "Foreign abstract cover");
        var diagonal = ExactAlloyType.parserCertifiedRelationUnion(List.of(
                ExactAlloyType.parserCertifiedCartesianProduct(List.of(a, a)),
                ExactAlloyType.parserCertifiedCartesianProduct(List.of(b, b))));
        var target = ExactAlloyType.parserCertifiedCartesianProduct(List.of(p, p));
        var grid = ExactAlloyType.parserCertifiedCartesianProduct(List.of(union, union));
        check(!diagonal.isParserCertifiedAbstractCoverOf(target), "Diagonal synthesized cross terms");
        check(grid.isParserCertifiedAbstractCoverOf(target), "Full product coverage");
        reject(a::parserIntegerRelationView, "Non-Int lift");
        reject(ExactAlloyType.intType()::parserIntegerRelationView, "Unbound Int lift");
        var foreign = ExactAlloyType.fromParser(Sig.SIGINT.type(), other).parserIntegerRelationView();
        reject(() -> DependentTypeDag.combine(DependentChainKind.JOIN,
                AlloyTypeBridge.dependentTypeDag(foreign), indexed.source().right().outputTypeDag()),
                "Foreign Int ancestry");
        for (String name : List.of("first", "second", "nested")) {
            var cover = prepare(module, name).semanticArtifact().dependentChainConstructions().stream()
                    .filter(c -> c.source().kind() == DependentChainKind.ARROW).findFirst().orElseThrow();
            CertificateVerifier.verify(cover);
            int column = name.equals("second") ? 1 : 0;
            check(cover.source().outputTypeDag().alternatives().stream().allMatch(
                    row -> row.get(column).exactColumn().equals(GraphType.constructor("AlloySig:P"))),
                    "Stale ARROW family for " + name);
        }
        System.out.println("DependentChainSourceTest passed");
    }
}
