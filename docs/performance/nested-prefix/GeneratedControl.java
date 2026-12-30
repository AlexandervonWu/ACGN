import com.sun.management.ThreadMXBean;
import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import is.fivefivefive.CanDis.core.egraph.AlloyTerm;
import is.fivefivefive.CanDis.core.egraph.SlottedEGraph;
import parser.ast.nodes.ModelUnit;

import java.io.DataOutputStream;
import java.io.OutputStream;
import java.lang.management.ManagementFactory;
import java.nio.file.Path;
import java.security.DigestOutputStream;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HexFormat;

/** Uninstrumented typed normal forms, one generated module per invocation. */
public final class GeneratedControl {
    private static void encode(AlloyTerm term, DataOutputStream out) throws Exception {
        out.writeUTF(term.head());
        out.writeUTF(term.atom());
        out.writeUTF(term.slotType());
        out.writeInt(term.children().size());
        for (var child : term.children()) encode(child, out);
    }

    public static void main(String[] args) throws Exception {
        var cpu = (ThreadMXBean) ManagementFactory.getThreadMXBean();
        long id = Thread.currentThread().getId();
        if (!cpu.isThreadCpuTimeEnabled() || !cpu.isThreadAllocatedMemoryEnabled()) throw new AssertionError();
        var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), Path.of(args[0]).toString());
        var inputs = new ArrayList<AlloyTerm>();
        for (var p : new ModelUnit(null, module).getPredDeclList())
            if (!p.getName().contains("$")) inputs.add(AlloyAstTermAdapter.fromPredicate(p, true));
        if (inputs.size() != Integer.parseInt(args[1])) throw new AssertionError("input count");
        var results = new AlloyTerm[inputs.size()];
        for (int round = -2; round < 3; round++) {
            long start = cpu.getCurrentThreadCpuTime(), alloc = cpu.getThreadAllocatedBytes(id);
            for (int i = 0; i < results.length; i++) results[i] = SlottedEGraph.normalForm(inputs.get(i));
            long elapsed = cpu.getCurrentThreadCpuTime() - start, bytes = cpu.getThreadAllocatedBytes(id) - alloc;
            var sha = MessageDigest.getInstance("SHA-256");
            try (var out = new DataOutputStream(new DigestOutputStream(OutputStream.nullOutputStream(), sha))) {
                for (var result : results) encode(result, out);
            }
            System.out.println(round + "\t" + elapsed + "\t" + bytes + "\t" + HexFormat.of().formatHex(sha.digest()));
        }
    }
}
