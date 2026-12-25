package is.fivefivefive.CanDis;

import java.util.ArrayList;
import java.util.List;
import java.util.LinkedHashSet;
import java.util.Set;
import edu.mit.csail.sdg.ast.*;

/** Checker-only laws in docs/replay-safety/RelationReplay.lean. */
final class RelationReplay {
    private RelationReplay() {}

    private static boolean eligible(Decl d) {
        return d.names.size() == 1 && d.get() instanceof ExprVar && d.disjoint == null
                && d.disjoint2 == null && d.isPrivate == null && d.isVar == null;
    }

    private static boolean plain(Expr expr) {
        Expr e = expr.deNOP();
        if (e instanceof ExprConstant c && c.op == ExprConstant.Op.IDEN) return true;
        if (e.mult != 0) return false;
        if (e instanceof Sig || e instanceof Sig.Field || e instanceof ExprVar) return true;
        if (e instanceof ExprUnary u)
            return (u.op == ExprUnary.Op.TRANSPOSE || u.op == ExprUnary.Op.CLOSURE
                    || u.op == ExprUnary.Op.RCLOSURE) && plain(u.sub);
        if (!(e instanceof ExprBinary b)) return false;
        return switch (b.op) {
            case INTERSECT, PLUS, MINUS, ARROW, JOIN -> plain(b.left) && plain(b.right);
            default -> false;
        };
    }

    // Remove a domain annotation only when testing ordinary subset bounds.
    private static Expr subset(Decl d) {
        if (!eligible(d) || d.expr.mult() != ExprUnary.Op.SETOF) return null;
        Expr e = d.expr.deNOP();
        if (e instanceof ExprUnary u && u.op == ExprUnary.Op.SETOF) e = u.sub;
        return plain(e) ? e : null;
    }

    static boolean plainSubset(Expr expr) {
        if (expr.mult() != ExprUnary.Op.SETOF) return false;
        Expr e = expr.deNOP();
        return plain(e instanceof ExprUnary u && u.op == ExprUnary.Op.SETOF ? u.sub : e);
    }

    // On an admissible subset its own repeated guard is true. Require total,
    // independent membership tests for all the other conjuncts.
    private static Expr constantOnSubsets(Expr expression, ExprVar v, Expr bound) {
        Expr e = expression.deNOP();
        if (e instanceof ExprList l && l.op == ExprList.Op.AND) {
            Expr invariant = ExprConstant.TRUE;
            for (Expr child : l.args) {
                Expr term = constantOnSubsets(child, v, bound);
                if (term == null) return null;
                invariant = invariant.and(term);
            }
            return invariant;
        }
        if (!(e instanceof ExprBinary b) || b.op != ExprBinary.Op.IN) return null;
        if (b.left.deNOP() == v && b.right.deNOP() == bound.deNOP()) return ExprConstant.TRUE;
        return !e.hasVar(v) && plain(b.left) && plain(b.right) ? e : null;
    }

    private static boolean emptyAt(Expr expr, ExprVar v) {
        Expr e = expr.deNOP();
        if (e == v) return true;
        if (!(e instanceof ExprBinary b) || !plain(e)) return false;
        return switch (b.op) {
            case JOIN, INTERSECT, ARROW -> emptyAt(b.left, v) || emptyAt(b.right, v);
            default -> false;
        };
    }

    /** Rebuild only supported quantifiers and temporal wrappers, in their original scopes. */
    static Expr reduce(Expr expr) {
        return reduce(expr, new LinkedHashSet<>());
    }

    static Expr reduce(Expr expr, Set<String> laws) {
        Expr e = expr.deNOP();
        if (e instanceof ExprList l && (l.op == ExprList.Op.AND || l.op == ExprList.Op.OR)) {
            List<Expr> terms = new ArrayList<>();
            boolean changed = false;
            for (Expr term : l.args) {
                Expr reduced = reduce(term, laws);
                terms.add(reduced);
                changed |= reduced != term;
            }
            return changed ? ExprList.make(l.pos, l.closingBracket, l.op, terms) : expr;
        }
        if (e instanceof ExprUnary u && (u.op == ExprUnary.Op.EVENTUALLY || u.op == ExprUnary.Op.ALWAYS)) {
            Expr p = reduce(u.sub, laws);
            return p == u.sub ? expr : u.op.make(u.pos, p);
        }
        if (e instanceof ExprQt one && one.op == ExprQt.Op.ONE && one.decls.size() == 1) {
            Decl d = one.decls.get(0);
            Expr domain = subset(d);
            if (domain != null) {
                Expr invariant = constantOnSubsets(one.sub, (ExprVar)d.get(), domain);
                if (invariant != null) {
                    laws.add("ReplaySafety.QuantifierFamilies.uniqueSubset");
                    return domain.no().and(invariant);
                }
            }
        }
        if (e instanceof ExprQt no && no.op == ExprQt.Op.NO && no.decls.size()==1) {
            Decl d = no.decls.get(0);
            if (subset(d) != null && no.sub.deNOP() instanceof ExprBinary b && b.op == ExprBinary.Op.IN
                    && b.left.deNOP() == d.get() && plain(b.right)) {
                laws.add("ReplaySafety.RelationReplay.noSubset");
                return ExprConstant.FALSE;
            }
        }
        if (!(e instanceof ExprQt q) || q.op != ExprQt.Op.ALL && q.op != ExprQt.Op.SOME)
            return expr;
        Expr matrix = reduce(q.sub, laws);
        List<Decl> ds = new ArrayList<>(q.decls);
        for (int i=ds.size()-1; i>=0; i--) {
            Decl d = ds.get(i);
            Expr bound = subset(d);
            if (bound == null) continue;
            ExprVar v = (ExprVar)d.get();
            boolean laterUse = false;
            for (int j=i+1; j<ds.size(); j++) laterUse |= ds.get(j).expr.hasVar(v);
            if (laterUse) continue;
            if (!matrix.hasVar(v)) {
                laws.add("ReplaySafety.RelationReplay.unused");
                ds.remove(i);
                continue;
            }
            if (q.op == ExprQt.Op.SOME && matrix.deNOP() instanceof ExprUnary u
                    && u.op == ExprUnary.Op.NO && emptyAt(u.sub, v)) {
                laws.add("ReplaySafety.RelationReplay.emptyWitness");
                matrix = ExprConstant.TRUE;
                ds.remove(i);
                continue;
            }
            if (i != ds.size()-1 || q.op != ExprQt.Op.ALL) continue;
            Expr test = matrix.deNOP();
            boolean neg = test instanceof ExprUnary u && u.op == ExprUnary.Op.NOT;
            if (neg) test = ((ExprUnary)test).sub.deNOP();
            if (test instanceof ExprBinary eq && eq.op == ExprBinary.Op.EQUALS
                    && eq.left.deNOP() == v && eq.right.deNOP() == v) {
                laws.add("ReplaySafety.RelationReplay.unused");
                matrix = neg ? ExprConstant.FALSE : ExprConstant.TRUE;
                ds.remove(i);
                continue;
            }
            if (!(test instanceof ExprBinary b) || b.left.deNOP() != v
                    || b.op != ExprBinary.Op.IN && b.op != ExprBinary.Op.NOT_IN) continue;
            Expr rhs = b.right.deNOP();
            if (!plain(rhs) || rhs != v && rhs.hasVar(v)) continue;
            laws.add("ReplaySafety.RelationReplay.subsetBounds");
            if (neg != (b.op == ExprBinary.Op.NOT_IN)) matrix = ExprConstant.FALSE;
            else matrix = rhs == v ? ExprConstant.TRUE : bound.in(rhs);
            ds.remove(i);
        }
        if (ds.isEmpty()) return matrix;
        return ds.size() == q.decls.size() && matrix == q.sub ? expr
                : q.op.make(q.pos, q.closingBracket, ds, matrix);
    }

    private record Part(ExprQt.Op op, List<Decl> decls, Expr matrix) {}

    // Pull a single existential across independent conjuncts. The declarations
    // are resolved objects, so names shared by distinct scopes cannot capture.
    private static Part part(Expr expr) {
        Expr e = expr.deNOP();
        List<Expr> outside = new ArrayList<>();
        if (e instanceof ExprList l && l.op == ExprList.Op.AND) {
            ExprQt chosen = null;
            for (Expr child : l.args) {
                if (child.deNOP() instanceof ExprQt q && q.op == ExprQt.Op.SOME) {
                    if (chosen != null) return null;
                    chosen = q;
                } else outside.add(child);
            }
            if (chosen == null) return null;
            e = chosen;
        }
        if (!(e instanceof ExprQt q) || q.op != ExprQt.Op.SOME && q.op != ExprQt.Op.ALL)
            return null;
        List<Decl> ds = new ArrayList<>(q.decls);
        Expr body = q.sub;
        while (body.deNOP() instanceof ExprQt sub && sub.op == q.op) {
            ds.addAll(sub.decls);
            body = sub.sub;
        }
        for (Decl d : ds) if (!eligible(d)) return null;
        for (Expr side : outside) {
            for (Decl d : ds) if (side.hasVar((ExprVar)d.get())) return null;
            body = side.and(body);
        }
        return new Part(q.op, ds, body);
    }

    static Expr membership(Expr v, Expr bound) {
        Expr domain = bound.deNOP();
        if (domain instanceof ExprUnary u) {
            switch (u.op) {
                case ONEOF: return v.one().and(v.in(u.sub));
                case LONEOF: return v.lone().and(v.in(u.sub));
                case SOMEOF: return v.some().and(v.in(u.sub));
                case SETOF: return v.in(u.sub);
                default: break;
            }
        }
        return v.in(domain);
    }

    private static Expr instance(Part p, List<Decl> shared) {
        Expr guard = ExprConstant.TRUE;
        for (Decl d : p.decls) guard = guard.and(membership(d.get(), d.expr));
        Expr v = p.op == ExprQt.Op.SOME ? guard.and(p.matrix) : guard.implies(p.matrix);
        for (int i=shared.size()-1; i>=0; i--) {
            ExprVar original = (ExprVar)p.decls.get(i).get();
            v = ExprLet.make(original.pos, original, shared.get(i).get(), v);
        }
        return v;
    }

    private record Side(Expr ordinary, List<Part> parts) {}

    private static Side components(Expr expr) {
        Part whole = part(expr);
        if (whole != null) return new Side(ExprConstant.TRUE, List.of(whole));
        if (!(expr.deNOP() instanceof ExprList l) || l.op != ExprList.Op.AND) return null;
        List<Part> parts = new ArrayList<>();
        Expr ordinary = ExprConstant.TRUE;
        for (Expr child : l.args) {
            Part piece = part(child);
            if (piece != null && piece.op == ExprQt.Op.ALL
                    && piece.decls.stream().anyMatch(d -> d.expr.type().arity()>1)) parts.add(piece);
            else ordinary = ordinary.and(child);
        }
        return parts.isEmpty() ? null : new Side(ordinary, parts);
    }

    private static boolean compatible(Part a, Part b) {
        if (a.op != b.op || a.decls.size() != b.decls.size()) return false;
        for (int i=0; i<a.decls.size(); i++)
            if (!a.decls.get(i).expr.type().equals(b.decls.get(i).expr.type())) return false;
        return true;
    }

    /** A sufficient check. SAT here need not mean SAT for the original difference. */
    static Expr pointwise(Expr source, Expr candidate) {
        Side a = components(source), b = components(candidate);
        if (a == null || b == null || a.parts.size() != b.parts.size()) return null;
        List<Part> unused = new ArrayList<>(b.parts);
        Expr left = a.ordinary, right = b.ordinary;
        List<Decl> shared = new ArrayList<>();
        for (Part p : a.parts) {
            Part match = unused.stream().filter(other -> compatible(p, other)).findFirst().orElse(null);
            if (match == null) return null;
            unused.remove(match);
            // A subset of the typed carrier on both sides. Empty is admissible
            // even for an empty carrier. Each side retains its own domain guards.
            int start = shared.size();
            for (Decl d : p.decls)
                shared.add(d.expr.type().toExpr().setOf("replayChoice" + shared.size()));
            List<Decl> choices = shared.subList(start, shared.size());
            left = left.and(instance(p, choices));
            right = right.and(instance(match, choices));
        }
        Expr diff = left.iff(right).not();
        return diff.forSome(shared.get(0), shared.subList(1, shared.size()).toArray(Decl[]::new));
    }
}
