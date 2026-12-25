package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.ast.*;
import java.util.List;

/** Implements the side conditions of ReplaySafety.UnusedRelation.replay_iff. */
final class UnusedRelationFallback {
    private UnusedRelationFallback() {}

    private static void require(boolean ok, String reason) {
        if (!ok) throw new IllegalStateException(reason);
    }

    record Projection(Expr formula, List<Decl> removed) {}
    // A small whitelist excludes multiplicity-bearing arrows, arithmetic and calls.
    private static boolean plain(Expr expr) {
        Expr e = expr.deNOP();
        if (e.mult != 0) return false;
        if (e instanceof Sig || e instanceof Sig.Field || e instanceof ExprVar) return true;
        if (!(e instanceof ExprBinary b)) return false;
        return switch (b.op) {
            case INTERSECT, ARROW, JOIN -> plain(b.left) && plain(b.right);
            default -> false;
        };
    }

    private static boolean eligible(Decl d, Expr matrix) {
        return d.names.size() == 1 && d.get() instanceof ExprVar v
            && d.disjoint == null && d.disjoint2 == null && d.isVar == null && d.isPrivate == null
            && d.expr.type().arity() > 1 && d.expr.mult() == ExprUnary.Op.SETOF
            && plain(d.expr) && !matrix.hasVar(v);
    }

    static Projection project(Expr body) {
        if (!(body.deNOP() instanceof ExprQt q) || q.op != ExprQt.Op.ALL)
            return new Projection(body, List.of());
        int n = q.decls.size();
        // A retained declaration blocks the entire earlier prefix, including its dependencies.
        while (n > 0 && eligible(q.decls.get(n-1), q.sub)) n--;
        if (n == q.decls.size()) return new Projection(body, List.of());
        Expr result = n == 0 ? q.sub : q.op.make(q.pos, q.closingBracket, q.decls.subList(0,n), q.sub);
        require(result.errors.isEmpty() && result.type().is_bool && !result.ambiguous, "Bad projection");
        if (n > 0) {
            ExprQt retained = (ExprQt) result.deNOP();
            require(retained.sub == q.sub && retained.decls.size() == n, "Matrix drift");
            for (int j=0; j<n; j++) require(retained.decls.get(j)==q.decls.get(j), "Prefix drift");
        }
        return new Projection(result, List.copyOf(q.decls.subList(n, q.decls.size())));
    }
}
