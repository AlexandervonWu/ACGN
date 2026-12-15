package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import java.util.*;

/** Closed predicate checks with no commands, solver results or arithmetic bounds. */
public final class EscapeTest {
    private static FormulaShape read(CompModule module, String text) {
        var e = CompUtil.parseOneExpression_fromString(module, text);
        if (!e.errors.isEmpty() || !e.type().is_bool) throw new AssertionError(text);
        return FormulaShape.of(e);
    }

    private static void step(CompModule module, String from, String to, String proof) {
        var input = read(module, from);
        var output = read(module, to);
        var choices = EscapeAlternatives.candidates(module, input);
        if (!List.of("ESCAPE:" + proof).equals(choices.get(output))
                || choices.keySet().stream().anyMatch(c -> SideRules.ORDER.compare(c, input) >= 0))
            throw new AssertionError(from + " => " + to + " " + choices);
    }

    private static void miss(CompModule module, String text) {
        if (!EscapeAlternatives.candidates(module, read(module, text)).isEmpty())
            throw new AssertionError("Unexpected reduction of " + text);
    }

    public static void main(String[] args) {
        var m = RankedRules.parse("sig U { r: set U, s: set U, t: set U } sig A,B,C in U {} "
                + "lone sig AtMost in U {} some sig Populated in U {} one sig Single in U {}");
        step(m, "A-C in B", "A-B in C", "differenceExchange");
        step(m, "r-t in s", "r-s in t", "differenceExchange");
        miss(m, "A-B in C");
        step(m, "A in B and B in A", "A=B", "equalityAsInclusions");
        step(m, "r in s and s in r", "r=s", "equalityAsInclusions");
        step(m, "(some x:A | x in B) or some A", "some A", "existsAbsorbedByNonempty");
        step(m, "some A or (some y:A | y !in C)", "some A", "existsAbsorbedByNonempty");
        step(m, "some A implies (all x:A | x in B)", "all z:A | z in B", "nonemptyGuardOnUniversal");
        step(m, "Populated in AtMost", "AtMost=Populated", "equalityFromLoneAndSome");
        step(m, "Single in AtMost", "AtMost=Single", "equalityFromLoneAndSome");
        miss(m, "A in B and B in C");
        miss(m, "A in AtMost");
        miss(m, "Populated in B");
        miss(m, "AtMost in Populated");
        miss(m, "some A implies (all x:B | x in C)");
        miss(m, "some A implies (all x:set A | x in C)");
        miss(m, "(some x:A | x in B) or some B");
        miss(m, "(some x:A | #x = 1) or some A");
        miss(m, "(some x:A | always x in B) or some A");
        miss(m, "r-t in U -> one U");
        var dynamic = RankedRules.parse("sig U {} var sig A,B,C in U {}");
        miss(dynamic, "A-C in B");
        var field = RankedRules.parse("sig U { a: lone U, b: some U }");
        miss(field, "b in a");
        System.out.println("Verified descending EscapeLaws instances and declaration controls.");
    }
}
