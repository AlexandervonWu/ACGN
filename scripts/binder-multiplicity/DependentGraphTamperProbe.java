package is.fivefivefive.CanDis;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import org.json.JSONObject;

import static is.fivefivefive.CanDis.NativeOperationComparisonTest.Pair;

/** Resubmits altered native receipts against the authentic prepared Alloy endpoints. */
public final class DependentGraphTamperProbe {
    private static void require(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static Pair pair(String left, String right) throws Exception {
        return NativeOperationComparisonTest.pair("sig A {r,s:set A} sig B in A {} pred sourceEdit { "
                + left + " } pred targetEdit { " + right + " }", "sourceEdit", "targetEdit");
    }

    private static Pair reverse(Pair p) {
        return new Pair(p.right(), p.left(), p.exactRight(), p.exactLeft());
    }

    private static JSONObject captured(Pair p, int total, int quantifier, int matrix) {
        var result = NativeOperationComparisonTest.compare(p);
        var report = result.evidence().getJSONObject("diagnostic");
        require(result.status() == NativeOperationComparison.Status.MATCHED, result.reason());
        for (String arm : List.of("fast", "certified")) {
            var side = report.getJSONObject(arm);
            require(side.getInt("distance") == total && side.getInt("quantifierDistance") == quantifier
                    && side.getInt("matrixDistance") == matrix, "unexpected authentic native costs");
        }
        require(NativeOperationComparison.compareCaptured(p.left(), p.right(), report).status()
                == NativeOperationComparison.Status.MATCHED, "authentic report failed second execution");
        return report;
    }

    private static void reject(Pair p, JSONObject report, String mutation) {
        var result = NativeOperationComparison.compareCaptured(p.left(), p.right(), report);
        require(result.status() == NativeOperationComparison.Status.INVALID_REPLAY
                && result.reason().equals("INVALID_NATIVE_RECEIPT"),
                mutation + " returned " + result.status() + ": " + result.reason());
        System.out.println(mutation + " rejected: " + result.evidence().getString("error"));
    }

    private static void gapped(Pair p) {
        var original = captured(p, 10, 2, 8);
        for (String arm : List.of("fast", "certified")) {
            boolean certified = arm.equals("certified");
            var report = new JSONObject(original.toString());
            var side = report.getJSONObject(arm);
            var receipt = side.getJSONObject("declarationSlice").getJSONArray("components")
                    .getJSONObject(certified ? 1 : 0).getJSONObject("receipt");
            var source = side.getJSONArray("sourceBindingContexts").getJSONObject(0).getJSONArray("bindings");
            var target = side.getJSONArray("targetBindingContexts").getJSONObject(0).getJSONArray("bindings");
            var selected = new JSONObject();
            String gapA = null, gapB = null;
            for (Object entry : receipt.getJSONArray("operations")) {
                var op = (JSONObject)entry;
                int i = op.getInt("leftIndex"), j = op.getInt("rightIndex");
                String a = i < 0 ? null : (certified ? source.getJSONObject(i).get("vectorIndex").toString()
                        : source.getJSONObject(i).getString("alphaName"));
                String b = j < 0 ? null : (certified ? target.getJSONObject(j).get("vectorIndex").toString()
                        : target.getJSONObject(j).getString("alphaName"));
                if (i < 0) gapB = b;
                else if (j < 0) gapA = a;
                else selected.put(a, b);
            }
            require(gapA != null && gapB != null && selected.length() == 3 && !selected.has(gapA)
                    && !selected.toMap().containsValue(gapB), "no unmatched gap endpoints");
            var filled = new JSONObject(selected.toString()).put(gapA, gapB);
            receipt.put("matrixCorrespondenceCompletion", new JSONObject().put("selectedMapping", selected)
                    .put("completedMapping", filled));
            reject(p, report, arm + " completion pairing an insertion with a deletion");

            report = new JSONObject(original.toString());
            var paid = report.getJSONObject(arm).getJSONObject(certified ? "selectedQuantifierCorrespondence"
                    : "selectedPaidDeclarationCorrespondence");
            require(paid.isEmpty(), "authentic gapped program had a paid update");
            String kept = selected.keySet().stream().sorted().findFirst().orElseThrow();
            paid.put(kept, certified ? Integer.parseInt(selected.getString(kept)) : selected.getString(kept));
            reject(p, report, arm + " spurious payment on a genuine kept binder");
        }
    }

    private static void changedRanges(Pair p, Pair cheaper) {
        var original = captured(p, 6, 4, 2);
        var alternative = captured(cheaper, 4, 4, 0);
        for (String arm : List.of("fast", "certified")) {
            var report = new JSONObject(original.toString());
            var domains = report.getJSONObject(arm).getJSONObject("guardedCarrierDomains");
            var a = domains.getJSONArray("source").getJSONObject(2);
            var b = domains.getJSONArray("target").getJSONObject(2);
            require(!a.getJSONArray("ownerOrdinals").similar(b.getJSONArray("ownerOrdinals")),
                    "source and target guard owners unexpectedly coincide");
            for (String key : List.of("dependencies", "ownerOrdinals")) a.put(key, b.getJSONArray(key));
            reject(p, report, arm + " substituted owner on a changed domain guard");
        }
        // Both arms propose the same smaller total with independently executable
        // matrix receipts. Retain all original endpoint commitments and source
        // metadata; the cheaper derivations were issued for different guards.
        var report = new JSONObject(original.toString());
        for (String arm : List.of("fast", "certified")) {
            var side = report.getJSONObject(arm);
            var donor = alternative.getJSONObject(arm);
            var phase = side.getJSONArray("phases").getJSONObject(0);
            var donorPhase = donor.getJSONArray("phases").getJSONObject(0);
            for (String key : List.of("receipt", "program")) phase.put(key, donorPhase.getJSONObject(key));
            for (String key : List.of("distance", "matrixDistance")) side.put(key, donor.getInt(key));
        }
        reject(p, report, "both arms' cheaper matrix program from a different original domain");
    }

    public static void main(String[] args) throws Exception {
        var expressions = new JSONObject(Files.readString(Path.of(args[0])));
        var gap = pair(expressions.getString("gap.left"), expressions.getString("gap.right"));
        gapped(gap);
        gapped(reverse(gap));

        String a = expressions.getString("edge.left"), b = expressions.getString("edge.right");
        String other = b.replace("q2: lone (q0.s)", "q2: lone (q1.s)")
                .replace("q3: some (q1.r)", "q3: some (q2.r)");
        var edge = pair(a, b);
        var donor = pair(a, other);
        // The same source carries identical occurrence identities in both runs.
        var alternative = new Pair(edge.left(), donor.right(), edge.exactLeft(), donor.exactRight());
        changedRanges(edge, alternative);
        changedRanges(reverse(edge), reverse(alternative));
    }
}
