package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.Map;
import java.util.zip.GZIPOutputStream;
import java.io.*;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

public final class ChangedRankTraces {
    private record Prepared(Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared certified) {}

    private static Prepared prepare(Path root, String path, String predicate, String sha,
                                    Map<String, Prepared> memo) throws Exception {
        String key = path + "#" + predicate;
        if (memo.containsKey(key)) return memo.get(key);
        Path file = root.resolve(path);
        String actual = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(file)));
        if (!sha.equals(actual)) throw new IOException("Changed input " + key);
        var module = file.getParent().endsWith("correct")
                ? CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), file.toString())
                : AlloyUtil.compileAlloyModule(file.toString());
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        var fast = Canonical.prepare(visitor.getForest().get(visitor.getForestId(predicate)));
        var result = new Prepared(fast, CanonicalAlloyPipeline.prepare(fast));
        memo.put(key, result);
        return result;
    }

    public static void main(String[] args) throws Exception {
        var dataset = Path.of(args[0]);
        var memo = new HashMap<String, Prepared>();
        try (var out = new BufferedWriter(new OutputStreamWriter(new GZIPOutputStream(
                Files.newOutputStream(Path.of(args[2]), StandardOpenOption.CREATE_NEW)), StandardCharsets.UTF_8))) {
            for (String line : Files.readAllLines(Path.of(args[1]))) {
                String[] c = line.split("\t");
                var left = prepare(dataset, c[1], c[2], c[3], memo);
                var right = prepare(dataset, c[4], c[5], c[6], memo);
                var fast = Canonical.distance(left.fast, right.fast);
                var certified = CanonicalAlloyPipeline.distance(left.certified, right.certified);
                var comparison = NativeOperationComparison.compare(left.fast, right.fast, left.certified, right.certified);
                int column = Integer.parseInt(args[3]);
                int expected = column < 0 ? fast : Integer.parseInt(c[column]);
                if (fast != expected || certified != expected)
                    throw new IllegalStateException(line + ": " + fast + ", " + certified + ", " + comparison.status());
                var result = new JSONObject().put("source", c[1]).put("ref", Integer.parseInt(c[0]))
                    .put("fast", fast).put("certified", certified).put("status", comparison.status().name()).put("evidence", comparison.evidence());
                result.write(out);
                out.newLine();
            }
        }
    }
}
