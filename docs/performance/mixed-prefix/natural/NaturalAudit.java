package is.fivefivefive.CanDis.core.egraph;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import parser.ast.nodes.ModelUnit;
import parser.ast.nodes.Predicate;
import parser.util.AlloyUtil;

import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

/** Counting only. See the pre-instrumentation dependency review in README.md. */
public final class NaturalAudit {
    static final ThreadLocal<NaturalAudit> current = new ThreadLocal<>();
    int passes, visits, single, multi, caps, anyMixed, repeatedMixed, mixed, prepared,
        mixedVisits, commutative, domain, operand, uniformPrepared, uniformLost, mixedInitial;
    String barrier = "-";

    private void findBlocks(AlloyTerm node) {
        if (SlotBindingBlocks.isExchangeBlock(node)) {
            var tags = new HashSet<String>();
            int count = node.children().size()-1;
            for (int i=0; i<count; i++) {
                var d = node.children().get(i);
                if (d.children().size() != 2) throw new AssertionError("not normalized");
                tags.add(d.children().get(0).slotType());
            }
            if (tags.size() > 1) {
                anyMixed++;
                if (tags.size() < count) repeatedMixed++;
            }
        }
        for (var child : node.children()) findBlocks(child);
    }

    void observe(AlloyTerm term, int n, boolean eligible, boolean mixedRoot, boolean comm, boolean active) {
        int before = anyMixed;
        findBlocks(term);
        if (anyMixed > before && !mixedRoot && barrier.equals("-")) {
            var node = term;
            while ((node.head().equals("PREDICATE") || node.head().equals("Body")) && node.children().size()==1)
                node = node.children().get(0);
            barrier = eligible ? "uniformRoot" : node.head();
        }
        if (mixedRoot) {
            if (before == anyMixed) throw new AssertionError("missing root");
            if (passes == 0) mixedInitial++;
            mixed++;
            mixedVisits += n;
            if (active) {
                prepared++;
                if (comm) commutative++;
            }
        } else if (active) uniformPrepared++;
        passes++;
        visits += n;
        if (n == 1) single++; else multi++;
        if (n == 40320) caps++;
    }

    int[] values() {
        return new int[]{passes, visits, single, multi, caps, anyMixed, repeatedMixed, mixed, mixedInitial,
            prepared, mixedVisits, commutative, domain, operand, uniformPrepared, uniformLost};
    }
    static NaturalAudit reset() {
        var a = new NaturalAudit();
        current.set(a);
        return a;
    }

    static PrintWriter output, modules, pairs;
    static NaturalAudit measure(String id, int index, ModelUnit model, Predicate p, AlloyTerm term) {
        var a = reset();
        SlottedEGraph.normalForm(term);
        var f = model.resolvedDeclaration(p);
        var line = new StringBuilder(id).append('\t').append(index).append('\t').append(p.getName())
            .append('\t').append(f.pos.y).append('\t').append(f.count()).append('\t').append(a.barrier);
        for (int v : a.values()) line.append('\t').append(v);
        output.println(line);
        return a;
    }

    static void pair(String[] row, ModelUnit model) {
        var named = new HashMap<String,Predicate>();
        for (var p : model.getPredDeclList()) named.put(p.getName(),p);
        var left = Objects.requireNonNull(named.get(row[2]));
        var right = Objects.requireNonNull(named.get(row[3]));
        var x = AlloyAstTermAdapter.fromPredicate(left,true);
        var y = AlloyAstTermAdapter.fromPredicate(right,true);
        int[] a = measure(row[0],0,model,left,x).values();
        int[] b = measure(row[0],1,model,right,y).values();
        var both = reset();
        var result = new SlottedEGraph(true).compare(x,y);
        int[] actual = both.values();
        for (int j=0; j<a.length; j++) if (a[j] + (j == 8 ? 0 : b[j]) != actual[j])
            throw new AssertionError("count drift " + row[0] + " field " + j);
        var s = result.stats;
        pairs.println(row[0]+"\t"+result.distance+"\t"+s.eclasses+"\t"+s.enodes+"\t"+s.unions
            +"\t"+s.rebuilds+"\t"+s.rewriteApplications+"\t"+s.iterations+"\t"+s.slotMappings);
    }

    static void run(Path root, String[] row, boolean original) {
        var file = root.resolve(row[1]);
        String id = row[0];
        String stage = "parse";
        try {
            var module = original ? AlloyUtil.compileAlloyModule(file.toString()) :
                CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), file.toString());
            stage = "model";
            int count = 0;
            if (original || module.getAllFunc().makeConstList().stream()
                    .anyMatch(f -> f.isPred && !f.label.contains("$"))) {
                var model = new ModelUnit(null,module);
                if (original) {
                    stage = "pair";
                    pair(row,model);
                    count = 2;
                } else {
                    for (var p : model.getPredDeclList()) {
                        if (p.getName().contains("$")) continue;
                        stage = "predicate-" + count;
                        measure(id,count++,model,p,AlloyAstTermAdapter.fromPredicate(p,true));
                    }
                }
            }
            modules.println(id+"\tOK\t"+count);
        } catch (Exception | StackOverflowError ex) {
            modules.println(id+"\t"+stage+"\t"+ex.getClass().getSimpleName());
            if (original || !stage.equals("parse")) {
                System.err.println(id+" "+stage);
                ex.printStackTrace();
            }
        } finally {
            current.remove();
        }
    }

    static PrintWriter writer(Path out, String name, String header) throws IOException {
        var log = new PrintWriter(Files.newBufferedWriter(out.resolve(name+".tsv"), StandardOpenOption.CREATE_NEW));
        log.println(header);
        return log;
    }
    public static void main(String[] args) throws Exception {
        Path root = Path.of(args[0]), list = Path.of(args[1]), out = Files.createDirectory(Path.of(args[2]));
        boolean original = args[3].equals("original");
        var pool = Executors.newFixedThreadPool(Integer.parseInt(args[4]));
        var log = System.out;
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        output = writer(out,"declarations","id\tindex\tname\tline\tarity\tbarrier\tpasses\tvisits\tsingle\tmulti\tcaps\tanyMixed\trepeatedMixed\tmixed\tmixedInitial\tprepared\tmixedVisits\tcommutative\tdomain\toperand\tuniformPrepared\tuniformLost");
        modules = writer(out,"modules","id\tstatus\tvalue");
        pairs = writer(out,"pairs","id\tdistance\teclasses\tenodes\tunions\trebuilds\trewriteApplications\titerations\tslotMappings");
        var done = new AtomicInteger();
        var futures = new ArrayList<Future<?>>();
        for (String line : Files.readAllLines(list)) {
            String[] row = line.split("\t");
            futures.add(pool.submit(() -> {
                run(root,row,original);
                int n = done.incrementAndGet();
                if (n%2000==0 || n<=10) log.println("Completed "+n+" last "+row[0]);
            }));
        }
        pool.shutdown();
        for (var future : futures) future.get();
        for (var w : List.of(output,modules,pairs)) {
            w.close();
            if (w.checkError()) throw new IOException("write failed");
        }
        log.println("Finished "+done);
    }
}
