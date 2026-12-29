package is.fivefivefive.CanDis.core.egraph;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.CanDis.adapter.AlloyAstTermAdapter;
import parser.ast.nodes.ModelUnit;
import java.lang.management.ManagementFactory;
import java.lang.reflect.*;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import static java.nio.charset.StandardCharsets.UTF_8;

/** Diagnostic-only observer of the measured search. Never a production class. */
public final class SlotAudit {
    private static final Class<?> A = SlotCanonicalizer.class;
    private static Method method(Class<?> c, String name, Class<?>... types) throws Exception {
        Method m = c.getDeclaredMethod(name, types);
        m.setAccessible(true);
        return m;
    }
    private static Field field(Class<?> c, String name) throws Exception {
        Field f = c.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }
    private static final class Count {
        final Class<?> type = Class.forName(A.getName()+"$PrefixBound");
        final Constructor<?> counter = Class.forName(A.getName()+"$ScopeCounter").getDeclaredConstructor();
        final Method scope = method(A, "scopeVariables", AlloyTerm.class, Map.class, counter.getDeclaringClass());
        final Method prepare = method(type, "prepare", AlloyTerm.class);
        final Method record = method(type, "record", AlloyTerm.class);
        final Method loses = method(type, "loses", Map.class);
        final Method rename = method(A, "rename", AlloyTerm.class, Map.class);
        final Method sort = method(A, "sortCommutative", AlloyTerm.class);
        final Field domains = field(type, "domains");
        final Field incumbent = field(type, "incumbent");
        long passes, eligible, visited, domain, operand, built, wins, iterations, rewrites;

        Count() throws Exception { counter.setAccessible(true); }

        AlloyTerm canonical(AlloyTerm term) throws Exception {
            var current = SlotBindingBlocks.normalize((AlloyTerm)scope.invoke(null, term, Collections.emptyMap(), counter.newInstance()));
            while (true) {
                final AlloyTerm input = current;
                Object bound = prepare.invoke(null, input);
                passes++;
                if (bound != null) eligible++;
                AlloyTerm[] best = {null};
                visited += SlotPermutationSearch.forEach(input, true, names -> {
                    try {
                        if (bound != null && (Boolean)loses.invoke(bound, names)) {
                            AlloyTerm[] ds = (AlloyTerm[]) domains.get(bound);
                            var winner = ((AlloyTerm)incumbent.get(bound)).children();
                            for (int k=0; k<ds.length; ++k) {
                                int cmp=ds[k].compareTo(winner.get(k).children().get(1));
                                if (cmp<0) throw new AssertionError("better domain rejected");
                                if (cmp>0) { domain++; return; }
                            }
                            operand++;
                            return;
                        }
                        built++;
                        AlloyTerm trial = (AlloyTerm) sort.invoke(null, rename.invoke(null, input, names));
                        if (best[0] == null || trial.compareTo(best[0]) < 0) {
                            best[0] = trial;
                            wins++;
                            if (bound!=null) record.invoke(bound, trial);
                        }
                    } catch (ReflectiveOperationException ex) { throw new IllegalStateException(ex); }
                });
                if (best[0] == null || visited != built+domain+operand) throw new AssertionError("accounting");
                if (input.equals(best[0])) return input;
                current = best[0];
            }
        }

        AlloyTerm run(AlloyTerm term, boolean typed) throws Exception {
            var front = canonical(typed ? term : term.eraseSlotTypes());
            while (true) {
                var step = AlloyRewriteSystem.rewriteSlottedOnce(front);
                if (step.applications == 0) return front;
                iterations++;
                rewrites += step.applications;
                var next = canonical(step.term);
                if (next.equals(front)) return next;
                front = next;
            }
        }
    }

    private static String sha(byte[] data) throws Exception {
        return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(data));
    }
    private static void verify(AlloyTerm front, String digest) throws Exception {
        if (!sha(front.toString().getBytes(UTF_8)).equals(digest)) throw new AssertionError(digest);
    }
    public static void main(String[] args) throws Exception {
        Path root = Path.of(args[0]);
        var cpu = (com.sun.management.ThreadMXBean)ManagementFactory.getThreadMXBean();
        long id = Thread.currentThread().getId();
        if (!cpu.isThreadCpuTimeEnabled() || !cpu.isThreadAllocatedMemoryEnabled()) throw new AssertionError();
        for (String line : Files.readAllLines(Path.of(args[1]))) {
            var f = line.split("\t");
            Path file = root.resolve(f[0]);
            if (!sha(Files.readAllBytes(file)).equals(f[2])) throw new AssertionError("source");
            var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, null, file.toString());
            var model = new ModelUnit(null,module);
            var matches = model.getPredDeclList().stream().filter(x -> x.getName().equals(f[1])).toList();
            if (matches.size()!=1) throw new AssertionError();
            var pred = matches.get(0);
            if (args[2].equals("trace")) {
                for (int arm=0;arm<2;arm++) {
                    boolean typed=arm==1;
                    var c=new Count();
                    var out=c.run(AlloyAstTermAdapter.fromPredicate(pred,typed),typed);
                    verify(out,f[arm+3]);
                    if (c.iterations!=Long.parseLong(f[5]) || c.rewrites!=Long.parseLong(f[6]))
                        throw new AssertionError("rewrite");
                    System.out.println(String.join("\t", f[0],f[1],""+arm,""+c.passes,""+c.eligible,
                        ""+c.visited,""+c.domain,""+c.operand,""+c.built,""+c.wins,f[arm+3]));
                }
            } else {
                int rounds=Integer.parseInt(f[7]);
                for (int round=-2;round<rounds;round++) {
                    for (int i=0;i<2;i++) {
                        int arm=(i+round+Integer.parseInt(args[2]))&1;
                        boolean typed=arm==1;
                        long c0=cpu.getCurrentThreadCpuTime(), b0=cpu.getThreadAllocatedBytes(id);
                        var input=AlloyAstTermAdapter.fromPredicate(pred,typed);
                        long c1=cpu.getCurrentThreadCpuTime(), b1=cpu.getThreadAllocatedBytes(id);
                        var rep=new SlottedEGraph(typed).representUnbounded(input);
                        long c2=cpu.getCurrentThreadCpuTime(), b2=cpu.getThreadAllocatedBytes(id);
                        verify(rep.frontier(),f[arm+3]);
                        if (round>=0) System.out.println(String.join("\t",f[0],f[1],""+arm,""+round,""+i,
                            ""+(c1-c0),""+(c2-c1),""+(b1-b0),""+(b2-b1),f[arm+3]));
                    }
                }
            }
        }
    }
}
