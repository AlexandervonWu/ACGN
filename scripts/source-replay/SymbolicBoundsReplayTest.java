package is.fivefivefive.CanDis;

import java.nio.file.Files;
import java.nio.file.Path;

import edu.mit.csail.sdg.alloy4.Version;
import org.json.JSONArray;
import org.json.JSONObject;

/** The worker receives only recorded text and verifies it against the input. */
public final class SymbolicBoundsReplayTest {
    private static void check(boolean ok, Object detail) {
        if (!ok) throw new AssertionError(detail);
    }

    private static JSONObject record(String after) {
        var pred = new JSONObject().put("name", "show").put("line", 3).put("arity", 0)
                .put("params", new JSONArray()).put("parsed", true).put("before", "true").put("after", after);
        return new JSONObject().put("context", "ERROR").put("temporal", false)
                .put("contextError", "ErrorFatal: Unknown exception occurred: java.lang.UnsupportedOperationException")
                .put("preds", new JSONArray().put(pred)).put("checks", new JSONArray().put(new JSONObject()));
    }

    public static void main(String[] args) throws Exception {
        var file = Files.createTempFile("symbolic-bounds-", ".als");
        try {
            Files.writeString(file, "one sig A, B {}\none sig Holder { links = A+B }\npred show {}\n");
            var flag = Version.experimental;
            var same = record("(none = none)");
            check(SymbolicBoundsReplay.retry(file, same), same);
            check(same.getString("context").equals("SAT") && same.has("contextFallback"), same);
            check(same.getJSONArray("checks").getJSONObject(0).getString("body").equals("UNSAT"), same);
            check(!SymbolicBoundsReplay.retry(file, same), same);
            var different = record("(none != none)");
            check(SymbolicBoundsReplay.retry(file, different), different);
            var row = different.getJSONArray("checks").getJSONObject(0);
            check(row.getString("body").equals("SAT") && row.has("bodyWitness"), row);
            var changed = record("(none = none)").put("sha256", "stale");
            check(!SymbolicBoundsReplay.retry(file, changed) && changed.has("contextError"), changed);
            var other = record("(none = none)").put("contextError", "unrelated");
            check(!SymbolicBoundsReplay.retry(file, other) && !other.has("contextFallback"), other);
            Files.writeString(file, "one sig A, B {}\none sig Holder { links : set A }\npred show {}\n");
            var wrongCause = record("(none = none)");
            check(!SymbolicBoundsReplay.retry(file, wrongCause) && wrongCause.has("contextError"), wrongCause);
            check(flag == Version.experimental, "Leaked process flag");
        } finally {
            Files.deleteIfExists(file);
        }
        System.out.println("SymbolicBoundsReplayTest passed");
    }
}
