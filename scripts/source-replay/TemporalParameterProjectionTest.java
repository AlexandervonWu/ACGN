package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.metric.RepairProjection;
import is.fivefivefive.CanDis.metric.RepairView;
import is.fivefivefive.CanDis.metric.RepairView.BindingRole;
import is.fivefivefive.CanDis.theory.TheoryAlloyAdapter;
import java.util.HashSet;
import java.util.Set;
import parser.ast.nodes.ModelUnit;

/** Temporal phases read the same fixed signature even under a same-typed quantifier. */
public final class TemporalParameterProjectionTest {
    private static void require(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }

    private static Canonical.Prepared prepare(String argument) {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, """
                sig A { var links: set A }
                pred target[x, y: A] {
                  always all z: A | z in x.links implies after (%s in z.links)
                }
                """.formatted(argument));
        var f = module.getAllFunc().makeConstList().stream()
                .filter(p -> p.label.equals("this/target")).findFirst().orElseThrow();
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("target"), module);
        visitor.visit(new ModelUnit(null, module), null);
        return Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId(f)));
    }

    private static void reads(RepairView.Node node, RepairView.Phase phase, Set<Integer> seen) {
        if (node.isVariable()) {
            var binding = phase.bindings().get(node.bindingIndex());
            if (binding.role() == BindingRole.PARAMETER) seen.add(binding.ordinal());
        }
        for (var child : node.children()) reads(child, phase, seen);
    }

    private static void inspect(Canonical.Prepared prepared, int expectedRead) {
        var parameters = prepared.normalizedForms().get(0).getParams();
        var phases = CanonicalAlloyPipeline.prepare(prepared).repairView().phases();
        require(parameters.size() == 2 && phases.size() == 3, "signature and both temporal phases");
        require(phases.stream().mapToInt(p -> p.quantifiers().size()).sum() == 1,
                "only the source quantifier owns a phase coordinate");
        for (var phase : phases) {
            var seen = new HashSet<Integer>();
            for (var binding : phase.bindings()) {
                if (binding.role() != BindingRole.PARAMETER) continue;
                require(seen.add(binding.ordinal()), "repeated parameter");
                require(binding.originalBinding() == parameters.get(binding.ordinal()), "root token");
                require(binding.ownerPhase() == -1 && binding.coordinate() == -1
                        && binding.certifiedOrbit().isEmpty() && !binding.prenexPathErasureCertified(),
                        "parameter claimed quantified authority");
            }
            require(seen.equals(Set.of(0, 1)), "both signature positions");
        }
        var owner = phases.get(1).bindings().stream().filter(b -> b.role() == BindingRole.MATRIX)
                .findFirst().orElseThrow();
        var inherited = phases.get(2).bindings().stream().filter(b -> b.role() == BindingRole.INHERITED)
                .findFirst().orElseThrow();
        require(inherited.ownerPhase() == 1 && owner.coordinate() == inherited.coordinate()
                && owner.originalBinding() == inherited.originalBinding(), "quantifier owner");
        var observed = new HashSet<Integer>();
        reads(phases.get(2).matrix(), phases.get(2), observed);
        require(observed.equals(Set.of(expectedRead)), "parameter read changed its ordinal");
    }

    public static void main(String[] args) {
        var original = prepare("y");
        inspect(original, 1);
        inspect(prepare("x"), 0);
        var other = prepare("y");
        var a = original.normalizedForms().get(0).getParams().get(1);
        var b = other.normalizedForms().get(0).getParams().get(1);
        require(a != b && a.getId() == b.getId(), "independent same-number declarations");
        var evidence = TheoryAlloyAdapter.adapt(original.normalizedForms(), original.semanticProfile());
        try {
            RepairProjection.project(evidence, other.normalizedForms());
            throw new AssertionError("Accepted a foreign source tree");
        } catch (IllegalArgumentException | IllegalStateException expected) {
            System.out.println("TemporalParameterProjectionTest passed");
        }
    }
}
