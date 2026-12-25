package is.fivefivefive.CanDis;

import java.util.ArrayList;
import java.util.List;
import edu.mit.csail.sdg.ast.*;

/** A sufficient comparison under a common prefix. See QuantifierFamilies.lean. */
final class QuantifierFamilies {
    private QuantifierFamilies() {}

    private record Slot(ExprQt.Op op, ExprVar name, Type type) {}
    private record Path(Expr matrix, List<Slot> slots) {}

    private static boolean unused(ExprQt q, Decl d, ExprVar name) {
        if (d.disjoint != null || !RelationReplay.plainSubset(d.expr) || q.sub.hasVar(name)) return false;
        for (Decl other : q.decls) if (other.expr.hasVar(name)) return false;
        return true;
    }

    private static Path path(Expr expr, ExprQt.Op enclosing, boolean compact) {
        Expr e = expr.deNOP();
        if (e instanceof ExprLet let) {
            Path p = path(let.sub, null, compact);
            return p == null ? null : new Path(ExprLet.make(let.pos, let.var, let.expr, p.matrix), p.slots);
        }
        if (e instanceof ExprBinary b && b.op == ExprBinary.Op.IMPLIES) {
            Path p = path(b.right, null, compact);
            return p == null ? null : new Path(b.left.implies(p.matrix), p.slots);
        }
        if (e instanceof ExprList list && (list.op == ExprList.Op.AND || list.op == ExprList.Op.OR)) {
            Path selected = null;
            List<Expr> terms = new ArrayList<>();
            for (Expr child : list.args) {
                Path p = path(child, null, compact);
                if (p != null) {
                    if (selected != null) return null;
                    selected = p;
                }
                terms.add(p == null ? child : p.matrix);
            }
            return selected == null ? null : new Path(
                    ExprList.make(list.pos, list.closingBracket, list.op, terms), selected.slots);
        }
        if (!(e instanceof ExprQt q) || q.op != ExprQt.Op.ALL && q.op != ExprQt.Op.SOME) return null;
        var slots = new ArrayList<Slot>();
        Expr guard = ExprConstant.TRUE;
        boolean higherOrder = false;
        for (Decl d : q.decls) {
            if (d.disjoint2 != null || d.isVar != null || d.isPrivate != null) return null;
            higherOrder |= d.expr.type().arity() > 1 || d.expr.mult() != ExprUnary.Op.ONEOF;
            for (var v : d.names) {
                if (!(v instanceof ExprVar name)) return null;
                if (compact && unused(q, d, name)) continue;
                slots.add(new Slot(q.op, name, d.expr.type()));
                guard = guard.and(RelationReplay.membership(name, d.expr));
            }
            if (d.disjoint != null && d.names.size() > 1)
                guard = guard.and(ExprList.makeDISJOINT(null, null, d.names));
        }
        Path inner = path(q.sub, higherOrder || enclosing == q.op ? q.op : null, compact);
        if (inner == null && !higherOrder && enclosing != q.op) return null;
        if (inner != null) slots.addAll(inner.slots);
        Expr term = inner == null ? q.sub : inner.matrix;
        return new Path(q.op == ExprQt.Op.ALL ? guard.implies(term) : guard.and(term), slots);
    }

    // The new expression still references original variables by identity.
    // Close the outer slots last so dependent domains read the right values.
    private static Expr instance(Path p, List<Decl> choices) {
        Expr e = p.matrix;
        for (int i = choices.size() - 1; i >= 0; i--) {
            ExprVar name = p.slots.get(i).name;
            e = ExprLet.make(name.pos, name, choices.get(i).get(), e);
        }
        return e;
    }

    static Expr difference(Expr source, Expr candidate) {
        // Remove only matched outer wrappers. The caller compares at every
        // state and never moves a binding across a temporal operator.
        while (source.deNOP() instanceof ExprUnary u && candidate.deNOP() instanceof ExprUnary v
                && u.op == v.op && (u.op == ExprUnary.Op.ALWAYS || u.op == ExprUnary.Op.EVENTUALLY)) {
            source = u.sub;
            candidate = v.sub;
        }
        Path a = path(source, null, false), b = path(candidate, null, false);
        if (a != null && b != null && a.slots.size() != b.slots.size()) {
            a = path(source, null, true);
            b = path(candidate, null, true);
        }
        if (a == null || b == null || a.slots.isEmpty() || a.slots.size() != b.slots.size()) return null;
        var choices = new ArrayList<Decl>();
        for (int i=0; i<a.slots.size(); i++) {
            Slot s = a.slots.get(i), t = b.slots.get(i);
            if (s.op != t.op || !s.type.equals(t.type)) return null;
            choices.add(s.type.toExpr().setOf("replaySlot" + i));
        }
        Expr diff = instance(a, choices).iff(instance(b, choices)).not();
        return diff.forSome(choices.get(0), choices.subList(1, choices.size()).toArray(Decl[]::new));
    }
}
