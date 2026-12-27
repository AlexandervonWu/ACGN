package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.alloy.ConstSymbol;
import is.fivefivefive.ACGN.alloy.ExactAlloyType;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.core.EGraphNode;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import parser.ast.nodes.ConstExpr;
import parser.ast.nodes.ModelUnit;
import parser.ast.nodes.Node;

/** Parser through source emission and independent native replay in both directions. */
public final class StringLiteralSourceTest {
    private static final String HEADER = "one sig Box { label: one String }\n";
    private static final List<String> TOKENS = List.of(
            "\"a b\"", "\"ab\"", "\"this/ab\"", "\"a  b\"", "\" a b \"",
            "\"a\\nb\"", "\"a\\\\nb\"", "\"a\\\"b\"", "\"a\\\\b\"", "\"x/y\"",
            "\"42\"", "\"true\"", "\"iden\"", "\"Aa\"", "\"BB\"", "\"π🌍\"", "\"a\tb\"");

    private static void check(boolean ok, Object message) {
        if (!ok) throw new AssertionError(message);
    }

    private static void reject(Runnable f) {
        try {
            f.run();
        } catch (IllegalArgumentException | IllegalStateException expected) {
            return;
        }
        throw new AssertionError("Unauthenticated literal accepted");
    }

    private record Endpoint(Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared typed) {}

    private static Endpoint prepare(MASGVisitor visitor, String name) {
        var fast = Canonical.prepareIndependent(visitor.getForest().get(visitor.getForestId(name)));
        return new Endpoint(fast, CanonicalAlloyPipeline.prepare(fast));
    }

    private static MASGVisitor load(CompModule module) throws Exception {
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        return visitor;
    }

    private static CompModule parse(String text) {
        return CompUtil.parseEverything_fromString(A4Reporter.NOP, text);
    }

    private static void compare(Endpoint a, Endpoint b, boolean equal) {
        int fast = Canonical.distance(a.fast, b.fast);
        int typed = CanonicalAlloyPipeline.distance(a.typed, b.typed);
        check(fast == typed && (fast == 0) == equal, List.of(fast, typed, equal));
        var result = NativeOperationComparison.compare(a.fast, b.fast, a.typed, b.typed);
        check(result.status() == NativeOperationComparison.Status.MATCHED, result.reason());
        var proof = result.evidence();
        for (String key : List.of("sourceCertificatesChecked", "fixedChoiceReplaysChecked",
                "endpointCorrespondenceChecked")) check(proof.getBoolean(key), key);
        check(proof.getJSONArray("fastActions").similar(proof.getJSONArray("certifiedActions")),
                "Different ordered actions");
    }

    private static void authority() {
        String source = HEADER + "pred p { Box.label = \"word\" }";
        var module = parse(source);
        var model = new ModelUnit(null, module);
        var todo = new ArrayDeque<Node>(model.getPredDeclList());
        ConstExpr found = null;
        while (!todo.isEmpty()) {
            var node = todo.pop();
            if (node instanceof ConstExpr leaf && "\"word\"".equals(leaf.getValue())) {
                found = leaf;
                break;
            }
            todo.addAll(node.getChildren());
        }
        ConstExpr leaf = java.util.Objects.requireNonNull(found);
        var literal = ConstSymbol.parserString(leaf, module);
        check(literal.getKind() == ConstSymbol.Kind.STRING && "String".equals(literal.getType()), "Wrong sort");
        reject(() -> ConstSymbol.parserString(leaf, parse(source)));
        reject(() -> ConstSymbol.parserString(new ConstExpr("\"word\""), module));
        reject(() -> new ConstSymbol("\"word\"", false, false));
        reject(() -> new ConstSymbol("  (\"word\")  ", false, false));
        reject(() -> ConstSymbol.parserString(new ConstExpr(" \"word\""), module));
        leaf.setValue("\"forged\"");
        reject(() -> ConstSymbol.parserString(leaf, module));

        EGraphNode.beginGraph();
        try {
            var fake = new EGraphNode(0, EGraphNode.Opcode.CONSTANT, List.of(),
                    false, 0, false, EGraphNode.Metatype.ATOMIC);
            fake.setSourceName("\"word\"");
            fake.setSourceType("String");
            fake.setExactAlloyType(ExactAlloyType.intType());
            reject(fake::getSourceName);
            reject(() -> fake.setSemanticIdentity("alloy/literal/string/0022"));
            reject(() -> fake.attachStringLiteral(literal));
            fake.setExactAlloyType(ExactAlloyType.fromParser(leaf.getType(), module));
            reject(fake::getSemanticIdentity);
            reject(() -> fake.attachStringLiteral(new ConstSymbol("42", false, false)));
            fake.setSourceType("int");
            fake.setSourceName("42");
            reject(fake::getSourceName);
            fake.setExactAlloyType(ExactAlloyType.intType());
            fake.setSourceName("  (\"word\") ");
            reject(fake::getSourceName);
            fake.setSourceType("String");
            fake.setSourceName("\"word\"");
            var other = ExactAlloyType.fromParser(leaf.getType(), parse(source));
            fake.setExactAlloyType(other);
            reject(() -> fake.attachStringLiteral(literal));
            fake.setExactAlloyType(ExactAlloyType.fromParser(leaf.getType(), module));
            fake.attachStringLiteral(literal);
            check(fake.getSourceName().equals("\"word\""), "Lost literal on authorized transfer");
            reject(() -> fake.setExactAlloyType(other));
            fake.setSourceName("\"wrong\"");
            reject(fake::getSemanticIdentity);
        } finally {
            EGraphNode.endGraph();
        }
    }

    public static void main(String[] args) throws Exception {
        authority();
        var pure = load(parse("pred a { some \"123\" } pred b { some \"124\" } pred c { some \"123\" }"));
        var a = prepare(pure, "a");
        check(CanonicalBacktranslator.formula(a.fast.normalizedForms()).contains("\"123\""), "Lost pure literal");
        compare(a, prepare(pure, "b"), false);
        compare(a, prepare(pure, "c"), true);
        StringBuilder source = new StringBuilder(HEADER);
        for (int i = 0; i < TOKENS.size(); i++)
            source.append("pred p").append(i).append(" { Box.label = ").append(TOKENS.get(i)).append(" }\n");
        source.append("pred shared { Box.label = ").append(TOKENS.get(0)).append(" }\n");
        var visitor = load(parse(source.toString()));
        var seen = new HashSet<String>();
        var endpoints = new ArrayList<Endpoint>();
        for (int i = 0; i < TOKENS.size(); i++) {
            String token = TOKENS.get(i);
            var q = prepare(visitor, "p" + i);
            endpoints.add(q);
            check(seen.add(q.typed.digest()), "Conflated " + token);
            check(q.typed.stableForm().contains("AlloySig:String"), "Missing String type");
            check(q.typed.stableForm().contains("ALLOY/CONSTANT/alloy/literal/string/"), "Missing literal key");
            String printed = CanonicalBacktranslator.formula(q.fast.normalizedForms());
            check(printed.contains(token) && String.join("", Canonical.irTemporalFol(q.fast)).contains(token), printed);
            var copy = prepare(load(parse(HEADER + "pred again { " + printed + " }")), "again");
            check(copy.typed.stableForm().equals(q.typed.stableForm()), "Reparse changed " + token);
        }
        var same = prepare(visitor, "shared");
        check(same.typed.stableForm().equals(endpoints.get(0).typed.stableForm()), "Shared key drift");
        compare(same, endpoints.get(0), true);
        for (int i = 1; i < endpoints.size(); i++) {
            compare(endpoints.get(i - 1), endpoints.get(i), false);
            compare(endpoints.get(i), endpoints.get(i - 1), false);
        }
        System.out.println("StringLiteralSourceTest passed");
    }
}
