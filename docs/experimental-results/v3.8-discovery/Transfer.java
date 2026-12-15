package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.parser.CompModule;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.io.*;
import java.lang.reflect.Method;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

/** Fold-specific filtering of the two indexed lookups in the measured engine.
 * No student identity, comparison result or correctness label selects a rule.
 */
public final class Transfer {
    private static final ThreadLocal<String> fold = new ThreadLocal<>();
    private static Map<String, String> exclusive;
    private static final AtomicInteger done = new AtomicInteger();
    private static final AtomicInteger blockedKeys = new AtomicInteger(), blockedTemplates = new AtomicInteger();
    private static Method pair, visitor;

    // A key is either a theorem digest or a whole directed template including its tab.
    // A star denotes at least two seed folds, hence at least one other donor in every fold.
    public static boolean permitted(String key) {
        String exercise = Objects.requireNonNull(fold.get(), "No transfer fold");
        String soleDonor = Objects.requireNonNull(exclusive.get(key), "Unknown seeded item");
        if (!soleDonor.equals(exercise)) return true;
        (key.indexOf('\t') < 0 ? blockedKeys : blockedTemplates).incrementAndGet();
        return false;
    }

    private static String evaluate(String row, boolean modelFold) {
        String[] cells = row.split("\t", -1);
        var path = Path.of("classified-data", cells[0]).toAbsolutePath();
        if (fold.get() != null) throw new IllegalStateException("Unclosed transfer fold");
        fold.set(cells[0].split("/")[0] + (modelFold ? "" : "/" + cells[1]));
        try {
            var module = AlloyUtil.compileAlloyModule(path.toString());
            var model = new ModelUnit(null, module);
            var endpoints = pair.invoke(null, path, model);
            // Fresh traversal per pair also isolates the cached links between sibling roots.
            var v = (MASGVisitor) visitor.invoke(null, module, model, endpoints);
            var a = v.getForest().get(v.getForestId(cells[1]));
            var b = v.getForest().get(v.getForestId(cells[2]));
            var roots = Canonical.prepareTogether(a, b);
            int distance = Canonical.distance(roots.left(), roots.right());
            if (distance < 0) throw new IllegalStateException("Negative distance");
            var observed = new TreeSet<String>();
            for (var rules : List.of(roots.leftRules(), roots.rightRules(), roots.jointRules())) {
                for (String witness : rules) {
                    String id = witness.substring(witness.indexOf(':') + 1);
                    if (id.length() == 64) {
                        if (!permitted(id)) throw new IllegalStateException("Exclusive witness " + id);
                        observed.add(id);
                    }
                }
            }
            int count = done.incrementAndGet();
            if (count % 2000 == 0) System.err.println(count + " transfer pairs");
            return cells[0] + "\t" + distance + "\t" + String.join(",", observed);
        } catch (Exception ex) {
            throw new IllegalStateException(cells[0], ex);
        } finally {
            fold.remove();
        }
    }

    public static void main(String[] args) throws Exception {
        var donors = new HashMap<String, String>();
        for (String line : Files.readAllLines(Path.of(args[0]))) {
            String[] v = line.split("\t", 2);
            if (donors.put(v[1], v[0]) != null) throw new IllegalArgumentException("Duplicate item");
        }
        if (donors.size() != 1354 + 2812) throw new IllegalStateException("Partial seed index");
        exclusive = Map.copyOf(donors);
        pair = CanonicalBatchTest.class.getDeclaredMethod("findPredicatePair", Path.class, ModelUnit.class);
        visitor = CanonicalBatchTest.class.getDeclaredMethod("focusedVisitor",
                CompModule.class, ModelUnit.class, pair.getReturnType());
        pair.setAccessible(true);
        visitor.setAccessible(true);
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        if (!List.of("exercise", "model").contains(args[3])) throw new IllegalArgumentException("Fold unit");
        boolean modelFold = args[3].equals("model");
        var jobs = Files.readAllLines(Path.of(args[1]));
        var pool = new ForkJoinPool(Runtime.getRuntime().availableProcessors());
        var scores = pool.submit(() -> jobs.parallelStream().map(row -> evaluate(row, modelFold)).toList()).get();
        pool.shutdown();
        if (done.get() != 18778 || blockedKeys.get() == 0 || blockedTemplates.get() == 0)
            throw new IllegalStateException("Incomplete cohort or inactive lookup overlay");
        Files.write(Path.of(args[2]), scores);
        System.err.println(done.get() + " transfer pairs complete");
    }
}
