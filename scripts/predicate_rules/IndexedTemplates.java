package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.*;
import edu.mit.csail.sdg.translator.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ForkJoinPool;

/** Build typed candidate templates offline. The corpus is never consulted by the matcher. */
public final class IndexedTemplates {
    private record Entry(String proof, boolean structural, List<String> rows) {}

    private static void require(boolean ok, String why) {
        if (!ok) throw new IllegalStateException(why);
    }

    private static Func local(CompModule module, String name) {
        for (Func f : module.getAllFunc()) if (f.label.equals("this/" + name)) return f;
        throw new IllegalStateException("Missing control predicate " + name);
    }

    private static void commandOnly(String source, boolean temporal, String basis) {
        var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, source);
        Func a = local(module, "a"), b = local(module, "b");
        var command = PredicateTheorems.match(module, a, b, temporal, 4);
        require(command.size() == 1 && command.get(0).startsWith(basis + ":"), "Missing scoped control " + basis);
        require(PredicateTheorems.structural(module, a.getBody(), b.getBody()).isEmpty(),
                "Scoped premise entered a structural proof: " + basis);
    }

    private static String orderingDestination(String declarations) {
        var m = CompUtil.parseEverything_fromString(A4Reporter.NOP, declarations);
        var slots = new IndexedAlternatives.Slots(m);
        require(slots.encode(FormulaShape.of(local(m,"a").getBody()), true) != null,
                "Unresolved ordering input");
        slots.close();
        var result = slots.encode(FormulaShape.of(local(m,"b").getBody()), false);
        require(result != null && result.contains(".ord"), "Missing sibling of ordering function");
        require(slots.encode(FormulaShape.of(local(m,"c").getBody()), false) == null,
                "Bound a function from a different ordering instance");
        require(slots.encode(FormulaShape.of(local(m,"d").getBody()), false) == null,
                "Bound an unrelated local predicate");
        return result;
    }

    private static void controls() {
        String orders = "open util/ordering[Mark] as seqA\nopen util/ordering[Stamp] as seqB\n"
                + "sig Mark, Stamp {}\n";
        String source = "pred a { seqA/last in Mark }\n";
        String others = "pred b { seqA/max[Mark] in Mark }\npred c { some seqB/last }\npred d { b }\n";
        require(orderingDestination(orders + source + others).equals(
                        orderingDestination((orders + others + source).replace("seqA","renamed"))),
                "Ordering slots depend on alias or local declaration order");

        // The input alone must supply exactly the same proposals as a model
        // containing an additional predicate and a check.
        String input = "sig Vertex { step: set Vertex } sig Final in Vertex {}\n"
                + "pred a { all v:Vertex | some u:Final | u in v.^(~step) }\n";
        var one = CompUtil.parseEverything_fromString(A4Reporter.NOP, input);
        var both = CompUtil.parseEverything_fromString(A4Reporter.NOP, input
                + "pred b { all t:Vertex | some Final & (^step).t }\ncheck eq { a iff b }");
        Expr x = local(both, "a").getBody(), y = local(both, "b").getBody();
        var candidates = IndexedAlternatives.candidates(one, FormulaShape.of(local(one, "a").getBody()));
        require(candidates.contains(FormulaShape.of(y))
                && candidates.equals(IndexedAlternatives.candidates(both, FormulaShape.of(x))),
                "Candidates depend on another predicate or command");
        require(!PredicateTheorems.structural(both, x, y).isEmpty(), "Renamed reachability proof");

        var future = CompUtil.parseEverything_fromString(A4Reporter.NOP,
                "sig Obj {} sig Chosen in Obj {} pred a { always no Chosen } pred b { no Chosen }");
        require(!PredicateTheorems.structural(future, local(future,"a").getBody(), local(future,"b").getBody())
                .isEmpty(), "Future-only structural proof");
        commandOnly("var sig Item {} var sig A, B in Item {} "
                + "pred a { historically (no A and no B) } pred b { no A+B }", true, "RESIDUAL");
        commandOnly("sig Road { light: lone Lamp } sig Lamp {} var sig Lit in Lamp {}\n"
                + "fact Coverage { all l:Lamp | one light.l }\n"
                + "pred a { all r:Road | eventually r.light in Lit }\n"
                + "pred b { all l:Lamp | eventually l in Lit }", true, "OPEN_CERTIFICATE");
        commandOnly("sig Worker {} sig Human, Robot extends Worker {}\n"
                + "pred a { all x:Worker-Human-Robot | #x = 0 }\n"
                + "pred b { Worker = Human + Robot }", false, "FOUR_BIT_CERTIFICATE");
    }

    private static void orientation(CompModule module, FormulaShape from, FormulaShape to,
                                    List<String> rows, boolean verify) {
        var slots = new IndexedAlternatives.Slots(module);
        String source = slots.encode(from, true);
        require(source != null, "Unresolved input: " + from);
        slots.close();
        String destination = slots.encode(to, false);
        if (destination == null || source.equals(destination)) return;
        rows.add(source + "\t" + destination);
        if (verify) require(IndexedAlternatives.candidates(module, from).contains(to),
                "Missing substitution for " + source + " -> " + destination);
    }

    private static Entry read(String row, boolean verify) {
        String[] parts = row.split("\t", -1);
        var path = Path.of("classified-data", parts[0]).toAbsolutePath();
        var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, null, path.toString());
        var commands = module.getAllCommands().stream().filter(c -> c.check && c.label.equals("correct")).toList();
        require(commands.size() == 1, "Expected one check: " + path);
        var command = commands.get(0);
        var iff = (ExprBinary)((Assert)command.nameExpr.referenced()).expr.deNOP();
        var a = (ExprCall)iff.left.deNOP();
        var b = (ExprCall)iff.right.deNOP();
        require(iff.op == ExprBinary.Op.IFF && a.fun.isPred && b.fun.isPred
                && a.args.isEmpty() && b.args.isEmpty(), "Expected closed predicate equivalence: " + path);
        Expr x = a.fun.getBody(), y = b.fun.getBody();
        var scope = CommandScopeFrame.compute(A4Reporter.NOP, new A4Options(), module.getAllReachableSigs(), command);
        boolean temporal = scope.getMaxTrace() != -1 || x.hasTemporal() || y.hasTemporal();
        String proof = parts[1];
        var actual = PredicateTheorems.match(module, a.fun, b.fun, temporal, scope.getBitwidth());
        require(actual.equals(List.of(proof)), path + " expected " + proof + " got " + actual);
        var checked = PredicateTheorems.atRoot(module, x, y, true);
        require(checked.equals(PredicateTheorems.atRoot(module, y, x, true)), "Asymmetric proof: " + path);
        if (!checked.contains(proof.replace("FOUR_BIT_CERTIFICATE:", "GENERAL_COUNT:")))
            return new Entry(proof, false, List.of());
        FormulaShape left = FormulaShape.of(x), right = FormulaShape.of(y);
        var rows = new ArrayList<String>();
        orientation(module, left, right, rows, verify);
        orientation(module, right, left, rows, verify);
        return new Entry(proof, true, rows);
    }

    public static void main(String[] args) throws Exception {
        if (args.length == 0) controls();
        var input = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8)).lines().toList();
        var workers = new ForkJoinPool(4);
        List<Entry> results;
        try {
            results = workers.submit(() -> input.parallelStream().map(s -> read(s, args.length == 0)).toList()).get();
        } finally {
            workers.shutdown();
        }
        var observed = new HashSet<String>();
        var eligible = new HashSet<String>();
        var covered = new HashSet<String>();
        var rows = new TreeSet<String>();
        int[] directions = new int[3];
        for (Entry item : results) {
            observed.add(item.proof());
            if (!item.structural()) continue;
            eligible.add(item.proof());
            directions[item.rows().size()]++;
            if (!item.rows().isEmpty()) covered.add(item.proof());
            rows.addAll(item.rows());
        }
        require(observed.size() == TheoremIndex.BASIS.size(), "Incomplete indexed theorem census");
        require(eligible.size() == 1331 && covered.equals(eligible)
                && Arrays.equals(directions, new int[]{0, 92, 3186}) && rows.size() == 2812,
                "Changed model-root coverage: " + covered.size() + "/" + eligible.size()
                        + ", orientations " + Arrays.toString(directions) + ", templates " + rows.size());
        System.err.printf("Indexed %d witnesses, %d theorems, %d model-root, %d with substitutions. "
                        + "Eligible witnesses with 0/1/2 orientations: %s. Distinct directed templates: %d.%n",
                results.size(), observed.size(), eligible.size(), covered.size(), Arrays.toString(directions), rows.size());
        rows.forEach(System.out::println);
    }
}
