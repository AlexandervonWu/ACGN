package is.fivefivefive.CanDis;

import java.util.*;

import edu.mit.csail.sdg.alloy4.ErrorSyntax;
import edu.mit.csail.sdg.alloy4.ErrorType;
import edu.mit.csail.sdg.ast.*;
import org.json.JSONArray;
import org.json.JSONObject;

/** Sufficient condition only. A difference between arbitrary tables is inconclusive. */
final class OpenCallReplay {
    private static final String LAW = "ReplaySafety.OpenCalls.lift_family";

    // Alloy's Expr.equals is identity equality. Keep callable, field and signature
    // objects in the key. Variables become tuple slots in first occurrence order.
    private record Key(Func target, List<Object> arguments) {}
    private final Map<Key, Decl> tables = new LinkedHashMap<>();
    private final Set<Key> matched = new HashSet<>();
    private final Set<ExprVar> atoms = new HashSet<>();
    private final JSONArray targets = new JSONArray();

    private static void require(boolean ok) {
        if (!ok) throw new IllegalArgumentException("Unsupported open call");
    }

    /** Reject arithmetic and temporal operations even when hidden inside a call.
     * A cycle hidden by another refusal still precludes transfer to default Alloy. */
    private static final class Dependencies extends VisitQuery<Void> {
        private final Set<Func> active = new HashSet<>(), done = new HashSet<>();
        boolean recursive;

        @Override public Void visit(ExprCall call) {
            super.visit(call);
            var f = call.fun;
            if (done.contains(f)) return null;
            if (!active.add(f)) {
                recursive = true;
                return null;
            }
            for (Decl d : f.decls) d.expr.accept(this);
            f.getBody().accept(this);
            active.remove(f);
            done.add(f);
            return null;
        }

        @Override public Void visit(ExprQt q) {
            require(q.op != ExprQt.Op.SUM);
            for (Decl d : q.decls)
                require(d.disjoint2 == null && d.isPrivate == null && d.isVar == null);
            return super.visit(q);
        }

        @Override public Void visit(ExprConstant c) {
            require(switch (c.op) {
                case TRUE, FALSE, EMPTYNESS, IDEN -> true;
                default -> false;
            });
            return null;
        }

        @Override public Void visit(ExprUnary u) {
            require(switch (u.op) {
                case SOMEOF, LONEOF, ONEOF, SETOF, EXACTLYOF, NOT, NO, SOME, LONE, ONE,
                        TRANSPOSE, RCLOSURE, CLOSURE, NOOP -> true;
                default -> false;
            });
            return super.visit(u);
        }

        @Override public Void visit(ExprBinary b) {
            require(b.op.isArrow || switch (b.op) {
                case JOIN, DOMAIN, RANGE, INTERSECT, PLUSPLUS, PLUS, MINUS, EQUALS, NOT_EQUALS,
                        IMPLIES, IN, NOT_IN, AND, OR, IFF -> true;
                default -> false;
            });
            return super.visit(b);
        }
    }

    private void register(Decl d) {
        require(d.disjoint2 == null && d.isPrivate == null && d.isVar == null);
        Expr domain = d.expr.deNOP();
        if (domain.type().arity() == 1 && (domain.mult == 0 || domain.mult() == ExprUnary.Op.ONEOF))
            for (var name : d.names) atoms.add((ExprVar) name);
    }

    private Object argument(Expr arg, List<ExprVar> slots) {
        Expr e = arg.deNOP();
        if (e instanceof Sig || e instanceof Sig.Field) return e;
        if (e instanceof ExprVar v) {
            require(atoms.contains(v));
            if (!slots.contains(v)) slots.add(v);
            return slots.indexOf(v);
        }
        if (e instanceof ExprBinary b)
            return List.of(b.op, argument(b.left, slots), argument(b.right, slots));
        if (e instanceof ExprUnary u) return List.of(u.op, argument(u.sub, slots));
        if (e instanceof ExprCall c && !c.fun.isPred)
            return List.of(c.fun, c.args.stream().map(a -> argument(a, slots)).toList());
        throw new IllegalArgumentException("Unsupported call argument");
    }

    private Expr lookup(ExprCall c, boolean candidate) {
        var slots = new ArrayList<ExprVar>();
        var key = new Key(c.fun, c.args.stream().map(a -> argument(a, slots)).toList());
        Decl table = tables.get(key);
        if (candidate) {
            require(table != null);
            matched.add(key);
        } else if (table == null) {
            // A nullary target ranges over both truth values via nonemptiness
            // of a subset of the nonempty integer domain at the checked width.
            Expr upper = slots.isEmpty() ? Sig.SIGINT : Sig.UNIV;
            for (int i = 1; i < slots.size(); i++) upper = upper.product(Sig.UNIV);
            table = upper.setOf("_replay_table" + tables.size());
            tables.put(key, table);
            targets.put(new JSONObject().put("target", c.fun.label).put("line", c.fun.pos.y)
                    .put("arity", c.args.size()).put("slots", slots.size()));
        }
        if (slots.isEmpty()) return table.get().some();
        Expr tuple = slots.get(0);
        for (int i = 1; i < slots.size(); i++) tuple = tuple.product(slots.get(i));
        return tuple.in(table.get());
    }

    private Expr project(Expr expr, boolean candidate) {
        Expr e = expr.deNOP();
        if (e instanceof ExprCall c && c.fun.isPred) return lookup(c, candidate);
        if (e instanceof ExprQt q) {
            q.decls.forEach(this::register);
            return q.op.make(q.pos, q.closingBracket, q.decls, project(q.sub, candidate));
        }
        if (e instanceof ExprUnary u) return u.op.make(u.pos, project(u.sub, candidate));
        if (e instanceof ExprBinary b)
            return b.op.make(b.pos, b.closingBracket, project(b.left, candidate), project(b.right, candidate));
        if (e instanceof ExprList a)
            return ExprList.make(a.pos, a.closingBracket, a.op, a.args.stream().map(x -> project(x, candidate)).toList());
        // Unhandled subtrees are kept intact. If they still need higher-order
        // translation or unrolling the solver can refuse the retry.
        return expr;
    }

    private Expr comparison(SourceReplayChecker.Query query) {
        var f = query.source();
        f.decls.forEach(this::register);
        Expr a = project(f.getBody(), false);
        Expr b = project(query.candidate(), true);
        require(!tables.isEmpty() && matched.equals(tables.keySet()));
        var ds = new ArrayList<>(tables.values());
        return SourceReplayChecker.difference(f, a, b).forSome(ds.get(0), ds.subList(1, ds.size()).toArray(Decl[]::new));
    }

    static boolean retry(SourceReplayChecker checker, SourceReplayChecker.Query query, Throwable direct) {
        boolean recursion = direct instanceof ErrorSyntax syntax && syntax.msg != null
                && syntax.msg.contains("cannot call itself recursively");
        boolean higherOrder = direct instanceof ErrorType type && type.msg != null
                && type.msg.contains("higher-order quantification that could not be skolemized");
        String kind = query.kind();
        if (checker.temporal || (!recursion && !higherOrder)
                || !"ERROR".equals(query.row().optString(kind)) || query.row().has(kind + "OpenCall")) return false;
        var receipt = new JSONObject().put("law", LAW).put("directError", SourceReplayChecker.error(direct))
                .put("method", "arbitrary call interpretations").put("transferable", false);
        try {
            var dependencies = new Dependencies();
            query.diff().accept(dependencies);
            var attempt = new OpenCallReplay();
            Expr diff = attempt.comparison(query);
            boolean cyclic = recursion || dependencies.recursive;
            receipt.put("recursive", cyclic).put("targets", attempt.targets);
            query.row().put(kind + "OpenCall", receipt);
            var answer = checker.solve(diff);
            receipt.put("verdict", answer.satisfiable() ? "SAT" : "UNSAT");
            if (!cyclic && higherOrder && !answer.satisfiable()) receipt.put("transferable", true);
            return true;
        } catch (RuntimeException | StackOverflowError ex) {
            if (!receipt.has("targets")) return false;
            receipt.put("verdict", "ERROR").put("retryError", SourceReplayChecker.error(ex));
            return true;
        }
    }
}
