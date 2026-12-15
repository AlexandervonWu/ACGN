package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.parser.CompModule;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.io.*;
import java.lang.reflect.Method;
import java.nio.file.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

/** Use the measured batch reader, including the callable closure and fallback.
 * The engine receives paths and endpoint names only. No labels or scores.
 */
public final class RuleTiers {
    private static final AtomicInteger done = new AtomicInteger();
    private static Method pair, visitor;

    private static int compare(Canonical.Prepared a, Canonical.Prepared b) {
        int fast = Canonical.distance(a, b);
        var x = CanonicalAlloyPipeline.prepare(a);
        var y = CanonicalAlloyPipeline.prepare(b);
        int certified = CanonicalAlloyPipeline.distance(x, y);
        if (fast != certified || fast < 0)
            throw new IllegalStateException("Fast " + fast + ", Certified " + certified);
        return fast;
    }

    private static String evaluate(String row, boolean full) {
        String[] cells = row.split("\t");
        var path = Path.of("classified-data", cells[0]).toAbsolutePath();
        try {
            var module = AlloyUtil.compileAlloyModule(path.toString());
            var model = new ModelUnit(null, module);
            var endpoints = pair.invoke(null, path, model);
            var v = (MASGVisitor) visitor.invoke(null, module, model, endpoints);
            var a = v.getForest().get(v.getForestId(cells[1]));
            var b = v.getForest().get(v.getForestId(cells[2]));
            String result = cells[0];
            if (!full) result += "\t" + compare(Canonical.prepareOriginal(a), Canonical.prepareOriginal(b));
            var roots = Canonical.prepareTogether(a, b);
            result += "\t" + compare(roots.left(), roots.right());
            int count = done.incrementAndGet();
            if (count % 5000 == 0) System.err.println(count + " pairs");
            return result;
        } catch (Exception ex) {
            throw new IllegalStateException(cells[0], ex);
        }
    }

    public static void main(String[] args) throws Exception {
        pair = CanonicalBatchTest.class.getDeclaredMethod("findPredicatePair", Path.class, ModelUnit.class);
        visitor = CanonicalBatchTest.class.getDeclaredMethod("focusedVisitor",
                CompModule.class, ModelUnit.class, pair.getReturnType());
        pair.setAccessible(true);
        visitor.setAccessible(true);
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        var jobs = Files.readAllLines(Path.of(args[0]));
        var pool = new ForkJoinPool(Runtime.getRuntime().availableProcessors());
        var scores = pool.submit(() -> jobs.parallelStream()
                .map(r -> evaluate(r, args[2].equals("full"))).toList()).get();
        pool.shutdown();
        Files.write(Path.of(args[1]), scores);
        System.err.println(done.get() + " pairs complete (" + args[2] + ")");
    }
}
