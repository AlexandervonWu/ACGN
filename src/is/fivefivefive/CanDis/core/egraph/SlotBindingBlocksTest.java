package is.fivefivefive.CanDis.core.egraph;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import parser.ast.nodes.ModelUnit;

public final class SlotBindingBlocksTest {
    private static int checks;

    public static void main(String[] args) throws Exception {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, """
                sig A { r: set B }
                sig B {}
                sig Sub in A {}
                pred p { all a,b:A, c,d:B | c in a.r and d in b.r }
                pred q { all d:B | all b:A | all c:B | all a:A | c in a.r and d in b.r }
                pred e { some a:A, b:B | b in a.r }
                pred f { some b:B | some a:A | b in a.r }
                pred single { all a:A, b:B | b in a.r }
                pred reversed { all b:B | all a:A | b in a.r }
                pred shadow { all x:A | all x:B | some x }
                pred renamed { all a:A, b:B | some b }
                pred temporal { all a:A | always (all b:B | b in a.r) }
                pred mixed { all a:A | some b:B | b in a.r }
                pred dependent { all a:A | all b:a.r | some b }
                pred disjoint { all disj a,b:A | all disj c,d:A | a != c }
                pred branches { (all a:A | some a) and (all b:B | some b) }
                pred domainLeft { all a:A, b:Sub | some a.r }
                pred domainRight { all a:A, b:Sub | some b.r }
                pred ordered { all a,b,c:A | a in b and b in c and a in b }
                pred shuffled { all c,b,a:A | b in c and a in b and a in b }
                pred subsetOrder { all a:A, b:Sub | a in b and b in a }
                pred subsetReverse { all b:Sub, a:A | b in a and a in b }
                pred mixedSubset { all x:Sub, y:B, z:A, w:B | y in x.r and w in z.r and y in x.r }
                pred nestedOrder { some a,b:A, c,d:B | (c in a.r or d in b.r) and some a and some b }
                assert c1 { p iff q }
                assert c2 { e iff f }
                assert c3 { single iff reversed }
                assert c4 { shadow iff renamed }
                assert domainDifference { domainLeft iff domainRight }
                check c1 for 3
                check c2 for 3
                check c3 for 3
                check c4 for 3
                check domainDifference for 3
                """);
        var model = new ModelUnit(null, module);
        for (boolean typed : List.of(false, true)) {
            Map<String, AlloyTerm> terms = new TreeMap<>();
            for (var predicate : model.getPredDeclList()) {
                terms.put(predicate.getName(), AlloyAstTermAdapter.fromPredicate(predicate, typed));
            }
            for (var term : terms.values()) {
                checkAgainstFullScoring(term, false);
                checkAgainstFullScoring(term, true);
            }
            for (String[] pair : new String[][] {{"p", "q"}, {"e", "f"}, {"single", "reversed"}, {"shadow", "renamed"}}) {
                var left = SlottedEGraph.alphaRepresentative(terms.get(pair[0]));
                var right = SlottedEGraph.alphaRepresentative(terms.get(pair[1]));
                check(left.equals(right), "block combination/alpha: " + pair[0] + " typed=" + typed);
                check(new SlottedEGraph(typed).compare(terms.get(pair[0]), terms.get(pair[1])).distance == 0,
                        "zero comparison: " + pair[0]);
                check(left.equals(SlottedEGraph.alphaRepresentative(left)), "block normalization idempotent");
            }
            for (String[] pair : new String[][] {{"ordered", "shuffled"}, {"subsetOrder", "subsetReverse"}}) {
                for (boolean uncapped : List.of(false, true)) {
                    var left = SlotCanonicalizer.canonicalize(terms.get(pair[0]), uncapped);
                    var right = SlotCanonicalizer.canonicalize(terms.get(pair[1]), uncapped);
                    check(left.equals(right), "Domain and repeated-operand order: " + pair[0]);
                }
            }
            for (String name : List.of("temporal", "mixed", "dependent", "disjoint", "branches")) {
                AlloyTerm before = terms.get(name), after = SlottedEGraph.alphaRepresentative(before);
                check(quantifiers(before) == quantifiers(after), "scope barrier retained: " + name);
            }
            check(quantifiers(SlottedEGraph.alphaRepresentative(terms.get("q"))) == 1,
                    "four nested universals become one block");
            long candidates = SlotPermutationSearch.forEach(SlottedEGraph.alphaRepresentative(terms.get("p")), false, ignored -> {});
            check(candidates == (typed ? 4 : 24), "mixed two-plus-two candidate count");
            check(new SlottedEGraph(typed).compare(terms.get("domainLeft"), terms.get("domainRight")).distance > 0,
                    "subset domains retained despite sharing a primitive slot type");
            System.out.println("source 2A+2B typed=" + typed + " candidates=" + candidates);
        }
        mixedBlocks();
        nestedOperators();
        A4Options options = new A4Options();
        options.solver = kodkod.engine.satlab.SATFactory.DEFAULT;
        for (var command : module.getAllCommands()) {
            check(TranslateAlloyToKodkod.execute_command(A4Reporter.NOP,
                    module.getAllReachableSigs(), command, options).satisfiable()
                    == command.label.equals("domainDifference"),
                    "bounded source equivalence: " + command.label);
        }
        System.out.println("SlotBindingBlocksTest: " + checks + " checks passed");
    }

    private static void checkAgainstFullScoring(AlloyTerm term, boolean uncapped) {
        // An inert unary head hides the outer block from PrefixBound alone.
        AlloyTerm wrapped = AlloyTerm.node("TEST/ordered", term);
        AlloyTerm expected = SlotCanonicalizer.canonicalize(wrapped, uncapped).children().get(0);
        AlloyTerm actual = SlotCanonicalizer.canonicalize(term, uncapped);
        check(actual.equals(expected), "prefix changed winner, uncapped=" + uncapped + " input=" + term);
    }

    private static void mixedBlocks() {
        // Every interleaving of two nonempty type partitions, with variable
        // multiplicities, tied domains, subset domains and repeated operands.
        for (int mask = 1; mask < 63; mask++) {
            List<AlloyTerm> children = new ArrayList<>();
            List<AlloyTerm> uses = new ArrayList<>();
            for (int i = 0; i < 6; i++) {
                String type = (mask & (1 << i)) == 0 ? "A" : "B";
                var v = AlloyTerm.typedVariable("x" + i, type);
                children.add(declaration(v, i % 3 == 0 ? "Sub" + type : type));
                uses.add(0, AlloyTerm.node("UF/SOME", v));
            }
            uses.add(uses.get(0));
            if (mask % 2 == 0) uses.add(AlloyTerm.node("UF/SOME", AlloyTerm.typedVariable("free", "A")));
            children.add(AlloyTerm.node("LF/AND", uses));
            checkAgainstFullScoring(AlloyTerm.node("QF/ALL", children), true);
        }

        // String order places @group:10 before @group:2. The incumbent's
        // actual positions must be used even when type order is different.
        List<AlloyTerm> many = new ArrayList<>();
        List<AlloyTerm> operands = new ArrayList<>();
        for (int i = 0; i < 12; i++) {
            String type = "T" + (i == 11 ? 20 : 10 + i);
            var v = AlloyTerm.typedVariable("x" + i, type);
            many.add(declaration(v, type));
            operands.add(0, AlloyTerm.node("UF/SOME", v));
        }
        operands.add(operands.get(0));
        many.add(AlloyTerm.node("LF/AND", operands));
        checkAgainstFullScoring(AlloyTerm.node("QF/SOME", many), true);

        // 8! * 2! admissible mappings exceed the 40,320-visit budget.
        List<AlloyTerm> capped = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            String type = i < 8 ? "A" : "B";
            capped.add(declaration(AlloyTerm.typedVariable("x" + i, type), i == 0 ? "Sub" : type));
        }
        capped.add(AlloyTerm.node("UF/SOME", AlloyTerm.typedVariable("x7", "A")));
        checkAgainstFullScoring(AlloyTerm.node("QF/ALL", capped), false);
    }

    private static AlloyTerm declaration(AlloyTerm variable, String domain) {
        return AlloyTerm.node("DECL/VarDecl/disj=false/var=false", variable,
                AlloyTerm.node("UE/ONE", AlloyTerm.atom("SIG", domain)));
    }

    private static void nestedOperators() {
        var a = AlloyTerm.typedVariable("a", "A");
        var b = AlloyTerm.typedVariable("b", "A");
        var c = AlloyTerm.typedVariable("c", "B");
        var d = AlloyTerm.typedVariable("d", "B");
        var free = AlloyTerm.typedVariable("outer", "A");
        var eq = AlloyTerm.node("BF/EQUALS", a, b);
        // Swapping a and b ties on the sorted equality. The later occurrence
        // of b can still make that assignment the winner.
        var later = AlloyTerm.node("BF/IMPLIES", eq, AlloyTerm.node("UF/SOME", b));
        List<AlloyTerm> bodies = new ArrayList<>();
        bodies.add(later);
        bodies.add(AlloyTerm.node("LF/AND", later, eq, eq));
        bodies.add(AlloyTerm.node("LF/OR", AlloyTerm.node("BF/NOT_EQUALS", free, a), later));
        for (int width : new int[]{1, 2, 3, 8, 63, 64, 65, 70}) {
            List<AlloyTerm> terms = new ArrayList<>();
            for (int i = 0; i < width; i++) {
                var left = AlloyTerm.node("BE/PLUS", i % 2 == 0 ? a : b, i % 3 == 0 ? c : d);
                var right = AlloyTerm.node("BE/PLUS", d, i % 2 == 0 ? b : a);
                terms.add(AlloyTerm.node("BF/EQUALS", left, right));
            }
            var forward = AlloyTerm.node("LF/AND", List.copyOf(terms));
            java.util.Collections.reverse(terms);
            var reverse = AlloyTerm.node("LF/AND", terms);
            bodies.add(AlloyTerm.node("BF/IMPLIES", forward, later));
            bodies.add(AlloyTerm.node("LF/OR", forward, reverse, eq));
            bodies.add(AlloyTerm.node("BF/IFF", reverse, AlloyTerm.node("LF/AND", later, eq)));
        }
        for (var body : bodies) {
            var block = AlloyTerm.node("QF/SOME", declaration(a,"A"), declaration(b,"A"),
                    declaration(c,"B"), declaration(d,"B"), body);
            for (boolean uncapped : List.of(false,true)) {
                checkAgainstFullScoring(block, uncapped);
                checkAgainstFullScoring(block.eraseSlotTypes(), uncapped);
            }
        }
    }

    private static int quantifiers(AlloyTerm term) {
        int n = term.head().startsWith("QF/") ? 1 : 0;
        for (AlloyTerm child : term.children()) n += quantifiers(child);
        return n;
    }

    private static void check(boolean condition, String message) {
        checks++;
        if (!condition) throw new AssertionError(message);
    }
}
