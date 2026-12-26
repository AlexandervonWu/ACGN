package is.fivefivefive.CanDis;

import java.lang.reflect.InvocationTargetException;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.stream.IntStream;
import org.json.JSONObject;

public final class SignatureOrbitTest {
    private static void check(boolean ok, Object detail) {
        if (!ok) throw new AssertionError(detail);
    }

    @SuppressWarnings("unchecked")
    private static Iterable<int[]> orders(String method, List<List<Integer>> groups, int[] identity)
            throws ReflectiveOperationException {
        var cls = Class.forName("is.fivefivefive.CanDis.core.FastBinderOrbit");
        var f = cls.getDeclaredMethod(method, List.class, int[].class);
        f.setAccessible(true);
        return (Iterable<int[]>) f.invoke(null, groups, identity);
    }

    private static void orbit(List<List<Integer>> groups, int slots, int count) throws Exception {
        int[] id = IntStream.range(0, slots).toArray();
        var seen = new HashSet<String>();
        seen.add(Arrays.toString(id));
        var eager = count <= 4096 ? orders("enumerate", groups, id).iterator() : null;
        for (int[] action : orders("actions", groups, id)) {
            check(seen.add(Arrays.toString(action)), "repeated action");
            check(Arrays.equals(id, Arrays.stream(action).sorted().toArray()), "not a permutation");
            for (int i = 0; i < slots; i++) {
                if (action[i] == i) continue;
                int slot = i;
                check(groups.stream().anyMatch(g -> g.contains(slot) && g.contains(action[slot])),
                        "different payload");
            }
            if (eager != null) check(Arrays.equals(eager.next(), action), "order changed");
        }
        check(seen.size() == count && (eager == null || !eager.hasNext()), "incomplete orbit");
    }

    private static void signatures() throws Exception {
        var path = Files.createTempFile("subset", ".als");
        try {
            Files.writeString(path, """
                    one var sig Clock, Deadline in Int {}
                    pred step { Clock' = sub[Clock, 1] and Deadline' = Deadline }
                    """);
            var out = new JSONObject();
            SourceReplay.run(path, out, true, 1, ignored -> {});
            var p = out.getJSONArray("preds").getJSONObject(0);
            String after = p.getString("after");
            check(after.contains("Clock") && after.contains("Deadline") && p.getBoolean("parsed"), out);
            check(p.getInt("witnesses") > 0 && "SAT".equals(out.getString("context"))
                    && "UNSAT".equals(out.getJSONArray("checks").getJSONObject(0).getString("body")), out);
        } finally {
            Files.deleteIfExists(path);
        }
    }

    public static void main(String[] args) throws Exception {
        signatures();
        for (int n = 2, count = 1; n <= 7; n++) {
            count *= n;
            orbit(List.of(IntStream.range(0, n).boxed().toList()), n, count);
        }
        orbit(List.of(List.of(1, 3, 5), List.of(0, 2, 4, 7)), 8, 144);
        orbit(List.of(List.of(0, 1, 2, 3, 4, 5), List.of(6, 7, 8)), 9, 4320);
        try {
            orders("actions", List.of(IntStream.range(0, 8).boxed().toList()), new int[8]);
            throw new AssertionError("oversized stabilizer admitted");
        } catch (InvocationTargetException failure) {
            check(failure.getCause() instanceof IllegalStateException
                    && failure.getCause().getMessage().contains("FAST_ORBIT_BUDGET"), failure);
        }
        System.out.println("SignatureOrbitTest passed");
    }
}
