package is.fivefivefive.CanDis.core;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.ir.IRAgent;
import java.util.List;
import java.util.Set;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;

/** A source guard and the matrix action that executes it can have different paths. */
public final class GuardedCarrierPathTest {
    private static CanonicalDistance.Prepared prepare(String predicate) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP,
                "sig A { r,s: set A } pred inv { " + predicate + " }");
        var visitor = new MASGVisitor(new GlobalVariables(), Set.of("inv"), module);
        visitor.visit(new ModelUnit(null, module), null);
        var ir = new IRAgent(visitor.getForest().get(visitor.getForestId("inv")));
        ir.computeNormalForm();
        return CanonicalDistance.prepare(ir.normalForms());
    }

    private static NormalForm endpoint(String cards) {
        var form = new NormalForm();
        for (int i = 0; i < cards.length(); i++) {
            var slot = new QuantiVar(i, "x" + i, "A");
            slot.setCardinality(switch (cards.charAt(i)) {
                case 'a' -> QuantiVar.Cardinality.ONE;
                case 'b' -> QuantiVar.Cardinality.SET;
                case 'c' -> QuantiVar.Cardinality.LONE;
                default -> throw new IllegalArgumentException(cards);
            });
            form.addMatrixQuantiVar(slot);
        }
        return form;
    }

    private static void budget(String left, String right, boolean admitted, int candidates, int tariff) {
        var a = endpoint(left);
        var b = endpoint(right);
        if (CoScopedDeclarationSelection.withinBudget(a, b) != admitted
                || CoScopedDeclarationSelection.withinBudget(b, a) != admitted)
            throw new AssertionError("Asymmetric or incorrect visit budget for " + left + " / " + right);
        if (!admitted) return;
        var seen = new java.util.HashSet<String>();
        CoScopedDeclarationSelection.select(a, b, row -> {
            var used = new boolean[right.length()];
            int cost = 0;
            for (int i = 0; i < row.length; i++) {
                int target = row[i];
                if (target < 0) cost++;
                else {
                    if (used[target]) throw new AssertionError("Repeated target occurrence");
                    used[target] = true;
                    if (left.charAt(i) != right.charAt(target)) cost++;
                }
            }
            for (boolean linked : used) if (!linked) cost++;
            if (cost != tariff || !seen.add(java.util.Arrays.toString(row)))
                throw new AssertionError("Nonminimum or duplicate row " + java.util.Arrays.toString(row));
            return 1; // A positive matrix charge forces traversal of every surviving candidate.
        });
        if (seen.size() != candidates) throw new AssertionError("Lost minimum-tariff candidates: " + seen.size());
    }

    public static void main(String[] args) throws Exception {
        // 120 ways to match the four common a's, 8 to match b, and 8 to consume the excess a.
        // The symmetric upper bound is 13 * 7,680 = 99,840 visits, just below 100,000.
        budget("aaaaab", "aaaabbbbbbbbc", true, 7680, 8);
        budget("aaaabbbbbbbbc", "aaaaab", true, 7680, 8);
        // Four of eight a's can be matched in 1,680 ways, and b has 6 remaining targets.
        budget("aaaab", "aaaaaaaacc", false, 10080, 6);
        budget("", "abc", true, 1, 3);
        budget("abc", "", true, 1, 3);
        budget("abc", "cba", true, 1, 0);
        var left = prepare("all x:one A, y:set x, z:lone x.r, w:one x.r | x not in y and no z and no w");
        var right = prepare("all x:set A, y:lone x, z:one x.r, w:set x.r | x.r=y and z.s=w");
        var view = left.comparisonForms().get(0);
        var source = view.comparisonSource();
        var root = view.getMatrixEGraph();
        var disjunction = root.getChildren().get(0);
        var children = disjunction.getChildren();
        var order = List.of(0, 1, 3, 2);
        var reordered = EGraphNode.comparisonWithChildren(disjunction, order.stream().map(children::get).toList(), order);
        var replacement = EGraphNode.comparisonWithChildren(root, List.of(reordered));
        replacement.freezeForCertification();
        view.replaceComparisonMatrixRoot(replacement);
        if (!GuardedCarrierPermutation.projectsIssuedGuards(source, view))
            throw new AssertionError("The reordered comparison must retain the original guard occurrences");

        var trace = CanonicalDistance.evaluateWithTrace(left, right);
        var program = trace.json();
        if (trace.replay(program) != 13) throw new AssertionError("Guard reorder changed the executable score");
        var slots = program.getJSONObject("coScopedDeclarationDomains").getJSONArray("source");
        var operations = program.getJSONArray("phases").getJSONObject(0).getJSONObject("program").getJSONArray("operations");
        int memberships = 0;
        for (Object value : slots) {
            var guard = (JSONObject) value;
            if (!guard.getString("kind").equals("matrix-membership")) continue;
            memberships++;
            int ordinal = guard.getInt("ordinal");
            String original = "root/child/0/child/" + ordinal;
            String execution = "root/child/0/child/" + order.indexOf(ordinal);
            long occurrence = guard.getLong("occurrence");
            if (!original.equals(guard.getString("path"))
                    || GuardedDomainCarriers.guardAt(source, guard).getSourceOccurrenceLineage() != occurrence)
                throw new AssertionError("Incorrect original address for guard " + ordinal);
            int executed = 0;
            for (Object action : operations) {
                var op = (JSONObject) action;
                if (op.isNull("source")) continue;
                var evidence = new JSONObject(op.getJSONObject("before").getString("nativeEvidence"));
                if (evidence.getLong("sourceOccurrenceLineage") == occurrence) {
                    if (!execution.equals(op.getString("source"))) throw new AssertionError("Wrong execution path");
                    executed++;
                }
            }
            if (executed != 1) throw new AssertionError("Guard execution count was " + executed);
        }
        if (memberships != 3) throw new AssertionError("Expected all three original range guards");
        var forged = trace.json();
        var guard = forged.getJSONObject("coScopedDeclarationDomains").getJSONArray("source").getJSONObject(2);
        guard.put("path", "root/child/0/child/" + order.indexOf(2));
        try {
            trace.replay(forged);
            throw new AssertionError("Accepted the execution path in place of the original guard path");
        } catch (IllegalArgumentException expected) {
            // The fixed program is bound to the original occurrence.
        }
        System.out.println("Recovered source and execution paths for reordered guards.");
    }
}
