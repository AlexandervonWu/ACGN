package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.ExprCall;
import edu.mit.csail.sdg.ast.Func;
import edu.mit.csail.sdg.ast.VisitQuery;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.alloy.CallSymbol;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.nio.file.Path;
import java.util.*;
import org.json.JSONObject;
import parser.ast.nodes.Call;
import parser.ast.nodes.ModelUnit;
import parser.ast.nodes.Node;
import parser.ast.nodes.ResolvedCallOrigins;

public final class CallableResolutionTest {
    private static final String PROGRAM = """
        module overloads
        sig A, B {}
        pred accepts[a: A] { some a }
        pred accepts[b: B] { no b }
        fun pick[a: A, b: B]: set univ { a }
        fun pick[b: B, a: A]: set univ { b }
        pred firstCase { accepts[A] }
        pred secondCase { accepts[B] }
        pred both { some pick[A,B] and some pick[B,A] }
        pred same { some A }
        pred same { no A }
        """;

    private static void check(boolean ok, Object message) {
        if (!ok) throw new AssertionError(message);
    }

    private static void refused(Runnable action, String expected) {
        try {
            action.run();
            throw new AssertionError("Expected refusal " + expected);
        } catch (IllegalStateException error) {
            check(error.getMessage().contains(expected), error);
        }
    }

    private static CompModule parse() {
        return CompUtil.parseEverything_fromString(A4Reporter.NOP, PROGRAM);
    }

    private static List<Func> named(CompModule m, String name) {
        return m.getAllFunc().makeConstList().stream().filter(f -> f.label.equals("this/" + name)).toList();
    }

    private static List<Call> calls(Node root, String name) {
        List<Call> result = new ArrayList<>();
        if (root instanceof Call c && name.equals(c.getName())) result.add(c);
        for (Node child : root.getChildren()) result.addAll(calls(child, name));
        return result;
    }

    private static List<String> keys(MASGVisitor visitor, String name) {
        return visitor.getForest().get(visitor.getForestId(name)).getVertices().stream()
                .map(n -> n.getSymbol()).filter(CallSymbol.class::isInstance)
                .map(s -> ((CallSymbol) s).getCallee()).sorted().toList();
    }

    private static MASGVisitor visit(CompModule m, ModelUnit tree) {
        var v = new MASGVisitor(m);
        v.visit(tree, null);
        return v;
    }

    private static void locals() {
        var m = parse();
        var tree = new ModelUnit(null, m);
        var v = visit(m, tree);
        for (String name : List.of("accepts", "pick", "same")) {
            var fs = named(m, name);
            check(fs.size() == 2 && v.getForestId(name) == null, name);
            Func a = fs.get(0), b = fs.get(1);
            check(v.getForestId(a) != null && v.getForestId(b) != null
                    && !v.getForestId(a).equals(v.getForestId(b)), name);
            check(v.getForestId(named(parse(), name).get(0)) == null, "Foreign Func accepted");
            refused(() -> v.getForestId(name, a.isPred ? CallSymbol.Kind.FORMULA :
                    CallSymbol.Kind.EXPRESSION, a.count()), "Ambiguous callable declaration");
        }
        var ordered = keys(v, "both");
        check(ordered.size() == 2 && !ordered.get(0).equals(ordered.get(1)), ordered);
        check(!keys(v, "firstCase").equals(keys(v, "secondCase")), "Predicate overloads collapsed");
        var reversed = CompUtil.parseEverything_fromString(A4Reporter.NOP, PROGRAM.replace(
                "pred accepts[a: A] { some a }\npred accepts[b: B] { no b }",
                "pred accepts[b: B] { no b }\npred accepts[a: A] { some a }"));
        check(!named(m, "accepts").get(0).get(0).type().toString().equals(
                named(reversed, "accepts").get(0).get(0).type().toString()), "Order control");
        var reversedVisitor = visit(reversed, new ModelUnit(null, reversed));
        check(keys(v, "firstCase").equals(keys(reversedVisitor, "firstCase")), "Declaration order");
        var other = parse();
        var selected = new MASGVisitor(new GlobalVariables(), Set.of("both"), other);
        selected.visit(new ModelUnit(null, other), null);
        check(ordered.equals(keys(selected, "both")), "Key changed across parses or selections");
        check(selected.getForestId(named(other, "pick").get(0)) == null, "Unvisited root");

        var pair = Canonical.prepareTogether(v.getForest().get(v.getForestId("firstCase")),
                v.getForest().get(v.getForestId("secondCase")));
        var left = CanonicalAlloyPipeline.prepare(pair.left());
        var right = CanonicalAlloyPipeline.prepare(pair.right());
        var result = NativeOperationComparison.compare(pair.left(), pair.right(), left, right);
        check(!left.digest().equals(right.digest()) && result.status() == NativeOperationComparison.Status.MATCHED,
                result.evidence());

        var uses = calls(tree, "accepts");
        var first = uses.get(0);
        var otherUse = uses.get(1);
        check(ResolvedCallOrigins.original(first).fun != ResolvedCallOrigins.original(otherUse).fun,
                "Fixture must select two different declarations");
        first.setArguments(otherUse.getArguments());
        first.getNodeMap().addToMap(ResolvedCallOrigins.original(otherUse), first);
        refused(() -> visit(m, tree), "resolved declaration");
        check(!ResolvedCallOrigins.matchesOccurrence(new ModelUnit(null, m), otherUse), "Foreign session");
    }

    private static void sequence() {
        String path = Path.of("implicit-sequence.als").toAbsolutePath().toString();
        var sources = new HashMap<String,String>();
        sources.put("box", "module box\nsig Box { items: seq Int }");
        sources.put(path, "open box as outer\npred target { some add[Box.items, 1] }");
        var m = CompUtil.parseEverything_fromFile(A4Reporter.NOP, sources, path);
        var tree = new ModelUnit(null, m);
        var v = visit(m, tree);
        var f = named(m, "target").get(0);
        var origin = ResolvedCallOrigins.original(calls(tree, "outer/seq/add").get(0)).fun;
        var g = v.getForest().get(v.getForestId(f));
        String text = CanonicalBacktranslator.formula(Canonical.prepareIndependent(g).normalizedForms());
        check(!text.contains("/seq/") && text.contains("add["), text);
        var expr = CompUtil.parseOneExpression_fromString(m, text);
        var selected = new ArrayList<Func>();
        expr.accept(new VisitQuery<Void>() {
            @Override public Void visit(ExprCall call) {
                selected.add(call.fun);
                return super.visit(call);
            }
        });
        check(selected.equals(List.of(origin)), selected);
        var checker = new SourceReplayChecker(m, new JSONObject());
        var row = new JSONObject();
        checker.add(f, expr, row, "body");
        check(checker.checkContext(), "Unsatisfiable fixture");
        checker.test(checker.queries);
        check("UNSAT".equals(row.getString("body")), row);
    }

    private static void instances() {
        String path = Path.of("module-instances.als").toAbsolutePath().toString();
        var sources = new HashMap<String,String>();
        sources.put("helpers", "module helpers[T]\nfun choose: set T { T }");
        sources.put(path, """
            open helpers[A] as lhs
            open helpers[B] as rhs
            sig A, B {}
            pred useBoth { some lhs/choose and some rhs/choose }
            """);
        var m = CompUtil.parseEverything_fromFile(A4Reporter.NOP, sources, path);
        var tree = new ModelUnit(null, m);
        var ids = keys(visit(m, tree), "useBoth");
        check(ids.size() == 2 && !ids.get(0).equals(ids.get(1)), ids);
        tree.getOpenDeclList().stream().filter(d -> "lhs".equals(d.getAlias()))
                .findFirst().orElseThrow().setArguments(List.of("B"));
        refused(() -> visit(m, tree), "resolved module");
    }

    private static void integerJoin() {
        var m = CompUtil.parseEverything_fromString(A4Reporter.NOP, """
            let table = { i: Int, j: Int, k: mul[i,j] }
            pred lookup[x,y,z: Int] { z = table[x,y] }
            """);
        var v = visit(m, new ModelUnit(null, m));
        var f = named(m, "lookup").get(0);
        var a = Canonical.prepareIndependent(v.getForest().get(v.getForestId(f)));
        check(Canonical.canonicalFormSize(a) > 0, "Integer join");
    }

    public static void main(String[] args) {
        locals();
        sequence();
        instances();
        integerJoin();
        System.out.println("CallableResolutionTest passed");
    }
}
