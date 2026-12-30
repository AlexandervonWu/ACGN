import com.sun.management.ThreadMXBean;
import java.lang.management.ManagementFactory;
import java.nio.file.*;
import java.util.*;

import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import is.fivefivefive.CanDis.core.egraph.SlottedEGraph;
import parser.ast.nodes.ModelUnit;
import parser.ast.nodes.Predicate;
import parser.util.AlloyUtil;

public final class CompareOnly {
    public static void main(String[] args) throws Exception {
        var cpu = (ThreadMXBean) ManagementFactory.getThreadMXBean();
        long id = Thread.currentThread().getId();
        if (!cpu.isThreadCpuTimeEnabled() || !cpu.isThreadAllocatedMemoryEnabled()) throw new AssertionError();
        var root = Path.of(args[0]);
        try (var w = Files.newBufferedWriter(Path.of(args[2]), StandardOpenOption.CREATE_NEW)) {
            for (var line : Files.readAllLines(Path.of(args[1]))) {
                var x = line.split("\t");
                var model = new ModelUnit(null, AlloyUtil.compileAlloyModule(root.resolve(x[1]).toString()));
                var map = new HashMap<String,Predicate>();
                for (var p : model.getPredDeclList()) map.put(p.getName(),p);
                var a = AlloyAstTermAdapter.fromPredicate(Objects.requireNonNull(map.get(x[2])),true);
                var b = AlloyAstTermAdapter.fromPredicate(Objects.requireNonNull(map.get(x[3])),true);
                var times = new long[3];
                var bytes = new long[3];
                for (int k=-2; k<3; k++) {
                    long start = cpu.getCurrentThreadCpuTime(), alloc = cpu.getThreadAllocatedBytes(id);
                    var r = new SlottedEGraph(true).compare(a,b);
                    long elapsed = cpu.getCurrentThreadCpuTime()-start, size = cpu.getThreadAllocatedBytes(id)-alloc;
                    var s = r.stats;
                    long[] actual = {r.distance,s.eclasses,s.enodes,s.unions,s.rebuilds,
                                     s.rewriteApplications,s.iterations,s.slotMappings};
                    for (int j=0;j<actual.length;j++)
                        if (actual[j]!=Long.parseLong(x[4+j])) throw new AssertionError(x[1]+" field "+j);
                    if (k>=0) { times[k]=elapsed; bytes[k]=size; }
                }
                Arrays.sort(times);
                Arrays.sort(bytes);
                w.write(x[0]+"\t"+times[1]+"\t"+bytes[1]+"\n");
            }
        }
    }
}
