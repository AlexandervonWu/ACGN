package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.ast.*;
import java.util.*;

/** A resolved formula tree modulo bound-variable spelling and parser NOOPs. */
public record FormulaShape(String tag, List<FormulaShape> children) {
    private FormulaShape(String tag, FormulaShape... children) {
        this(tag, List.of(children));
    }

    // Only expand known immutable lists. Public callers may supply lists with
    // their own rendering, so other implementations keep their own toString.
    private static final Class<?> EMPTY_LIST_CLASS = List.of().getClass();
    private static final Class<?> SINGLE_LIST_CLASS = List.of(0).getClass();

    /** This exact record spelling is the lexical key for predicate extraction. */
    @Override public String toString() {
        var out = new StringBuilder();
        appendTo(out);
        return out.toString();
    }

    private void appendTo(StringBuilder out) {
        out.append("FormulaShape[tag=").append(tag).append(", children=");
        if (children != null && (children.getClass() == EMPTY_LIST_CLASS
                || children.getClass() == SINGLE_LIST_CLASS)) {
            out.append('[');
            for (int i = 0; i < children.size(); i++) {
                if (i != 0) out.append(", ");
                Object child = children.get(i);
                if (child instanceof FormulaShape shape) shape.appendTo(out);
                else out.append(child);
            }
            out.append(']');
        } else {
            out.append(children);
        }
        out.append(']');
    }

    public static FormulaShape of(Expr expression) {
        return read(expression, new ArrayList<>());
    }

    private static FormulaShape read(Expr expression, List<ExprVar> binders) {
        Expr e = expression.deNOP();
        if (e instanceof ExprVar v) {
            for (int i = binders.size() - 1; i >= 0; i--) {
                if (v == binders.get(i)) return new FormulaShape("bound:" + (binders.size() - i));
            }
            throw new IllegalArgumentException("Free variable in closed formula: " + v.label);
        }
        if (e instanceof Sig.Field f) return new FormulaShape("field:" + f.sig.label + "/" + f.label);
        if (e instanceof Sig s) return new FormulaShape("sig:" + s.label);
        if (e instanceof ExprConstant c) {
            if (c.op == ExprConstant.Op.TRUE || c.op == ExprConstant.Op.FALSE) {
                return new FormulaShape(c.op.name());
            }
            return new FormulaShape("const:" + c.op.name() + ":" + c.num + ":" + c.string);
        }
        if (e instanceof ExprUnary u) return new FormulaShape(u.op.name(), read(u.sub, binders));
        if (e instanceof ExprBinary b) {
            return new FormulaShape(b.op.name(), read(b.left, binders), read(b.right, binders));
        }
        if (e instanceof ExprList l) {
            return new FormulaShape(l.op.name(), l.args.stream().map(a -> read(a, binders)).toList());
        }
        if (e instanceof ExprITE t) {
            return new FormulaShape("ite", read(t.cond, binders), read(t.left, binders), read(t.right, binders));
        }
        if (e instanceof ExprCall c) {
            return new FormulaShape("call:" + c.fun.label, c.args.stream().map(a -> read(a, binders)).toList());
        }
        if (e instanceof ExprLet l) {
            var env = new ArrayList<>(binders);
            env.add(l.var);
            return new FormulaShape("let", read(l.expr, binders), read(l.sub, env));
        }
        if (e instanceof ExprQt q) {
            var env = new ArrayList<>(binders);
            var children = new ArrayList<FormulaShape>();
            for (var d : q.decls) {
                String descriptor = "decl:" + d.names.size() + ":" + (d.disjoint != null) + ":"
                        + (d.disjoint2 != null) + ":" + (d.isVar != null);
                children.add(new FormulaShape(descriptor, read(d.expr, env)));
                for (var v : d.names) env.add((ExprVar) v);
            }
            children.add(read(q.sub, env));
            return new FormulaShape("qt:" + q.op.name(), List.copyOf(children));
        }
        throw new IllegalArgumentException("Unsupported AST node " + e.getClass().getName());
    }
}
