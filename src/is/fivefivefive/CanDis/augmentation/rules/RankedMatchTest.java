package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.ast.Sig;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Ordered substitutions and observable failure behavior, before any family guards. */
public final class RankedMatchTest {
    private static final FormulaShape A = node("sig:this/A");
    private static final FormulaShape B = node("sig:this/B");
    private static final FormulaShape X = node("sig:test/X");
    private static final FormulaShape Y = node("sig:test/Y");

    private static FormulaShape node(String tag, FormulaShape... children) {
        return new FormulaShape(tag, List.of(children));
    }

    private static void check(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }

    // Keep the production unifier private. The public endpoints remove duplicate
    // witnesses, which would hide loss or reordering of intermediate results.
    private final Method unify;

    private RankedMatchTest() throws ReflectiveOperationException {
        unify = RankedRules.class.getDeclaredMethod("unify", FormulaShape.class, FormulaShape.class, Map.class);
        unify.setAccessible(true);
    }

    @SuppressWarnings("unchecked")
    private List<Map<String,String>> run(RankedRules rules, FormulaShape pattern, FormulaShape value,
                                         Map<String,String> bound) throws ReflectiveOperationException {
        return (List<Map<String,String>>) unify.invoke(rules, pattern, value, bound);
    }

    private void choices() throws ReflectiveOperationException {
        var rules = new RankedRules(Map.of(X.tag(), Sig.UNIV, Y.tag(), Sig.UNIV), Map.of());
        var pattern = node("PLUS", A, B);
        var value = node("PLUS", X, Y);
        var direct = Map.of("A", X.tag(), "B", Y.tag());
        var swapped = Map.of("A", Y.tag(), "B", X.tag());
        var empty = new HashMap<String,String>();
        var both = run(rules, pattern, value, empty);
        check(both.equals(List.of(direct, swapped)), "orientation order");
        check(empty.isEmpty() && both.get(0) != both.get(1), "independent extensions");
        check(run(rules, pattern, value, direct).equals(List.of(direct)), "direct only");
        check(run(rules, pattern, value, swapped).equals(List.of(swapped)), "swapped only");
        check(run(rules, node("IN", A, B), node("IN", X, Y), swapped).isEmpty(), "ordered operands");

        var tied = run(rules, node("EQUALS", A, A), node("EQUALS", X, X), direct);
        check(tied.size() == 2 && tied.get(0) == direct && tied.get(1) == direct, "duplicate provenance");
        check(run(rules, node("EQUALS", A, A), node("EQUALS", X, Y), empty).isEmpty(),
                "conflicting bindings");
        var nested = run(rules, node("AND", pattern, pattern), node("AND", value, value), empty);
        check(nested.equals(List.of(direct, swapped, direct, swapped)), "nested orientation order");
        var later = run(rules, node("ordered", pattern, A, B), node("ordered", value, Y, X), empty);
        check(later.equals(List.of(swapped)), "later sibling eliminates first result");
        check(empty.isEmpty(), "failed extensions cannot mutate their input");
    }

    private void failures() throws ReflectiveOperationException {
        var reads = new ArrayList<Object>();
        var failure = new IllegalStateException("second orientation");
        var sets = new HashMap<String,Sig>() {
            @Override public boolean containsKey(Object key) {
                reads.add(key);
                if (reads.size() == 3) throw failure;
                return super.containsKey(key);
            }
        };
        sets.put(X.tag(), Sig.UNIV);
        sets.put(Y.tag(), Sig.UNIV);
        var rules = new RankedRules(sets, Map.of());
        var empty = new HashMap<String,String>();
        var mismatch = run(rules, node("IN", A, B), node("IN", node("unknown"), Y), empty);
        check(mismatch.isEmpty() && reads.equals(List.of("unknown")), "short-circuit on mismatch");
        reads.clear();
        try {
            run(rules, node("PLUS", A, B), node("PLUS", X, Y), empty);
            throw new AssertionError("skipped failing second orientation");
        } catch (InvocationTargetException error) {
            check(error.getCause() == failure, "propagate lookup exception");
        }
        check(reads.equals(List.of(X.tag(), Y.tag(), Y.tag())) && empty.isEmpty(),
                "lookup order and state at exception");
    }

    public static void main(String[] args) throws ReflectiveOperationException {
        var tests = new RankedMatchTest();
        tests.choices();
        tests.failures();
        System.out.println("RankedMatchTest passed");
    }
}
