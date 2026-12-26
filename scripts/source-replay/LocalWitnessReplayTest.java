package is.fivefivefive.CanDis;

import java.nio.file.Files;
import java.util.HashMap;
import java.util.Set;
import org.json.JSONObject;

/** Exercise scalar bodies and repeated comprehension visits during JOIN admission. */
public final class LocalWitnessReplayTest {
    private static final String SOURCE = """
            sig A { links: set A }
            pred tally { (sum a: A.links | 1) = #A.links }
            pred dependent { (sum a: A.links, b: a.links | #b.links) = 0 }
            pred choose { (sum a: A.links | (some a.links => 1 else 0)) = 1 }
            pred pair[i, j: Int] { some j.(i.{x, y, z: Int | x=y and z=0}) }
            pred second[i, j: Int] { some j.(i.{x, y, z: Int | x=y and z=1}) }
            pred usual { (sum a: A | #a.links) = 0 }
            """;

    public static void main(String[] args) throws Exception {
        var path = Files.createTempFile("local-witness-", ".als");
        var file = new JSONObject();
        try {
            Files.writeString(path, SOURCE);
            SourceReplay.run(path, file, true, 1, ignored -> {});
        } finally {
            Files.deleteIfExists(path);
        }
        if (!"SAT".equals(file.optString("context"))) throw new AssertionError(file);
        var digests = new HashMap<String, String>();
        for (int i = 0; i < file.getInt("count"); i++) {
            var p = file.getJSONArray("preds").getJSONObject(i);
            var check = file.getJSONArray("checks").getJSONObject(i);
            if (!p.optBoolean("parsed") || !p.has("ir") || p.optInt("witnesses") <= 0
                    || !"UNSAT".equals(check.optString("body")) || check.has("bodyFallback"))
                throw new AssertionError(p + " " + check);
            digests.put(p.getString("name"), p.getString("digest"));
        }
        if (!digests.keySet().equals(Set.of("tally", "dependent", "choose", "pair", "second", "usual"))
                || digests.get("pair").equals(digests.get("second")))
            throw new AssertionError(digests);
        System.out.println("LocalWitnessReplayTest passed");
    }
}
