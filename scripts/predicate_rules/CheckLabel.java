import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.*;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import org.json.JSONObject;

/** Replay the two directional counterexamples under exactly the same scope and integer semantics. */
public final class CheckLabel {
    static class Bounds extends A4Reporter {
        final Map<String,Integer> sizes = new TreeMap<>();
        public void actualScopes(Iterable<Sig> sigs, Map<Sig.PrimSig,Integer> actual, Set<Sig> exact) {
            actual.forEach((sig,n) -> sizes.put(sig.label,n));
        }
    }

    public static void main(String[] args) throws Exception {
        Path file = Path.of(args[0]).toRealPath();
        int scope = Integer.parseInt(args[1]);
        int width = args.length > 3 ? Integer.parseInt(args[3]) : 4;
        boolean later = args.length == 5 && args[4].equals("--any-state");
        if (args.length > 4 && !later) throw new IllegalArgumentException("Expected --any-state");
        boolean under = switch (args[2]) {
            case "under" -> true;
            case "over" -> false;
            default -> throw new IllegalArgumentException("Expected under or over");
        };
        var m = CompUtil.parseEverything_fromFile(A4Reporter.NOP,null,file.toString());
        var check = m.getAllCommands().stream().filter(c -> c.check && c.label.equals("correct")).toList();
        if (check.size()!=1) throw new IllegalArgumentException("Missing unique check");
        var c = check.get(0);
        if (!(c.nameExpr.referenced() instanceof Assert ass)
                || !(ass.expr.deNOP() instanceof ExprBinary iff) || iff.op != ExprBinary.Op.IFF
                || !(iff.left.deNOP() instanceof ExprCall a) || !(iff.right.deNOP() instanceof ExprCall b)
                || !a.args.isEmpty() || !b.args.isEmpty() || !b.fun.label.equals(a.fun.label+"c")
                || !c.scope.isEmpty() || c.parent!=null || c.overall>3 || c.bitwidth>4)
            throw new IllegalArgumentException("Unexpected command");
        Expr directional = under ? a.and(b.not()) : a.not().and(b);
        // Keep the original command facts. Surface temporal operators hidden in calls.
        Expr formula = m.getAllReachableFacts().and(later ? directional.eventually() : directional);
        if (!CompUtil.isTemporalModel(m.getAllReachableSigs(),c) &&
                (a.fun.getBody().hasTemporal() || b.fun.getBody().hasTemporal()))
            formula = formula.and(ExprConstant.TRUE.after());
        String method = later ? "eventually" : "direct";
        if (!later && width==4 && scope==19 && a.fun.label.equals("this/inv9")) {
            if (under) {
                // SAT witness search only. A four-bit count of 17 is 1.
                method = "fan";
                formula = formula.and(CompUtil.parseOneExpression_fromString(m,
                    "no begin & end and some (Workstation - begin - end) and " +
                    "succ = begin -> (Workstation - begin - end) + (Workstation - begin - end) -> end"));
            } else {
                // Consequences of the reference predicate: every workstation is
                // reachable by following the unique successor from begin. The walk
                // reaches the sink end and hence cannot repeat any workstation.
                method = "finite-path";
                formula = formula.and(CompUtil.parseOneExpression_fromString(m,
                    "no succ.begin and (all w : Workstation - begin | one succ.w) and " +
                    "(all w : Workstation | w not in w.^succ and w not in ^succ.w)"));
            }
        } else if (!later && width==4 && scope==16 && under && a.fun.label.equals("this/inv9")) {
            method = "square";
            formula = formula.and(CompUtil.parseOneExpression_fromString(m,
                    "some File and link = File -> File"));
        }
        var solve = new Command(c.pos,c.nameExpr,c.label,false,scope,width,c.maxseq,c.minprefix,c.maxprefix,
                c.expects,c.scope,c.additionalExactScopes,c.commandKeyword,formula,null);
        var opts = new A4Options();
        opts.noOverflow = false;
        var bounds = new Bounds();
        var sol = TranslateAlloyToKodkod.execute_command(bounds,m.getAllReachableSigs(),solve,opts);
        if (sol.getBitwidth()!=width || bounds.sizes.isEmpty()) throw new IllegalStateException("Missing bounds");
        var result = new JSONObject().put("sha256",HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(file))))
                .put("method",method).put("scope",scope).put("bitwidth",width).put("bounds",bounds.sizes)
                .put("direction",args[2]).put("sat",sol.satisfiable());
        if (later) result.put("minTrace",sol.getMinTrace()).put("maxTrace",sol.getMaxTrace());
        if (later && sol.satisfiable()) {
            if (!sol.eval(a).equals(sol.eval(b))) throw new IllegalStateException("Initial disagreement");
            // A past operator can distinguish successive visits to the loop.
            int t=1;
            while (t<=8*sol.getTraceLength() && !Boolean.TRUE.equals(sol.eval(directional,t))) t++;
            if (t>8*sol.getTraceLength() || !Boolean.valueOf(under).equals(sol.eval(a,t))
                    || !Boolean.valueOf(!under).equals(sol.eval(b,t)))
                throw new IllegalStateException("Missing later-state counterexample");
            result.put("model",sol.toString()).put("time",t).put("length",sol.getTraceLength())
                    .put("loop",sol.getLoopState()).put("initial",sol.eval(a));
        } else if (sol.satisfiable()) {
            if (!Boolean.valueOf(under).equals(sol.eval(a)) || !Boolean.valueOf(!under).equals(sol.eval(b)))
                throw new IllegalStateException("Countermodel failed evaluation");
            result.put("model",sol.toString());
        }
        System.out.println(result);
    }
}
