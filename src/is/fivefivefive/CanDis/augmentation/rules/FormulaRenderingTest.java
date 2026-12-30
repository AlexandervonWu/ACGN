package is.fivefivefive.CanDis.augmentation.rules;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;

/** Compare the extraction key to the JDK's generated record rendering. */
public final class FormulaRenderingTest {
    private static final class Reference {
        record FormulaShape(String tag, List<?> children) {}
    }

    private static Reference.FormulaShape original(FormulaShape node) {
        return new Reference.FormulaShape(node.tag(),
                node.children().stream().map(FormulaRenderingTest::original).toList());
    }

    private static void check(boolean ok, String message) {
        if (!ok) throw new AssertionError(message);
    }

    public static void main(String[] args) {
        String[] tags = {"", "A", "A!", "A,", "A, children=[", "A]", "qt:ALL",
                "FormulaShape[tag=x, children=[]]", "x, y", "\0\n", "λ", "𝛼", "\ud800"};
        var trees = new ArrayList<FormulaShape>();
        var leaf = new FormulaShape("bound:1", List.of());
        for (String tag : tags) {
            var atom = new FormulaShape(tag, List.of());
            var unary = new FormulaShape(tag, List.of(atom));
            trees.add(atom);
            trees.add(unary);
            trees.add(new FormulaShape(tag, List.of(unary, leaf)));
            trees.add(new FormulaShape(tag, List.of(leaf, unary)));
            trees.add(new FormulaShape(tag, Stream.of(atom, unary, atom).toList()));
        }
        // Equal spellings can belong to distinct trees when tags contain delimiters.
        String gap = ", children=[FormulaShape[tag=";
        var left = new FormulaShape("x", List.of(new FormulaShape("y" + gap + "z", List.of())));
        var right = new FormulaShape("x" + gap + "y", List.of(new FormulaShape("z", List.of())));
        check(!left.equals(right) && original(left).toString().equals(original(right).toString()),
                "distinct trees with a lexical tie");
        trees.add(left);
        trees.add(right);
        var keys = trees.stream().map(t -> original(t).toString()).toList();
        for (int i = 0; i < trees.size(); i++) {
            FormulaShape x = trees.get(i);
            check(x.toString().equals(keys.get(i)), "record spelling " + i);
            for (int j = 0; j < trees.size(); j++) {
                FormulaShape y = trees.get(j);
                int spelling = keys.get(i).compareTo(keys.get(j));
                int order = Integer.compare(SideRules.nodes(x), SideRules.nodes(y));
                check(x.toString().compareTo(y.toString()) == spelling, "spelling order");
                check(SideRules.ORDER.compare(x, y) == (order == 0 ? spelling : order),
                        "extraction order");
            }
        }

        List<FormulaShape> custom = new ArrayList<>() {
            @Override public String toString() { return "<custom " + size() + ">"; }
        };
        var changed = new FormulaShape(null, custom);
        var before = new Reference.FormulaShape(null, custom);
        check(changed.toString().equals(before.toString()), "custom list");
        custom.add(leaf);
        check(changed.toString().equals(before.toString()), "mutable list");
        check(new FormulaShape("x", null).toString().equals(
                new Reference.FormulaShape("x", null).toString()), "null list");
        var nullable = Stream.of(leaf, null, leaf).toList();
        check(new FormulaShape("x", nullable).toString().equals(
                new Reference.FormulaShape("x", nullable).toString()), "null child");
        System.out.println("FormulaRenderingTest passed for " + trees.size() + " shapes and "
                + trees.size() * trees.size() + " ordered pairs");
    }
}
