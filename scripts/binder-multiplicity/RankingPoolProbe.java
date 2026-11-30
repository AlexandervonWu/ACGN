package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.security.MessageDigest;
import java.util.HashMap;
import java.util.HexFormat;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

/** Load original student/reference roles the same way as the v3.4 ranking producer. */
public final class RankingPoolProbe {
    private record Key(String source, String predicate, String sha, boolean reference) { }

    private static BinderMultiplicityProbe.Endpoint prepare(Path dataset, Key key) throws Exception {
        Path file = dataset.resolve(key.source()).toRealPath();
        if (!file.startsWith(dataset) || !HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                .digest(Files.readAllBytes(file))).equals(key.sha()))
            throw new IllegalArgumentException("Original module differs: " + key.source());
        var module = key.reference()
                ? CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), file.toString())
                : AlloyUtil.compileAlloyModule(file.toString());
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        var id = visitor.getForestId(key.predicate());
        if (id == null || visitor.getForest().get(id) == null)
            throw new IllegalArgumentException("Original predicate missing: " + key);
        var fast = Canonical.prepare(visitor.getForest().get(id));
        return new BinderMultiplicityProbe.Endpoint(fast, CanonicalAlloyPipeline.prepare(fast));
    }

    public static void main(String[] args) throws Exception {
        var dataset = Path.of(args[0]).toRealPath();
        String previous = "";
        BinderMultiplicityProbe.Endpoint student = null;
        try (var output = Files.newBufferedWriter(Path.of(args[2]), StandardOpenOption.CREATE_NEW)) {
            for (String line : Files.readAllLines(Path.of(args[1]))) {
                var job = new JSONObject(line);
                String source = job.getString("submission");
                if (!previous.equals(source)) {
                    student = prepare(dataset, new Key(source, job.getString("predicate"),
                            job.getString("sourceSha256"), false));
                    previous = source;
                }
                var reference = prepare(dataset, new Key(job.getString("reference"), job.getString("referencePredicate"),
                        job.getString("referenceSha256"), true));
                var row = BinderMultiplicityProbe.compareRanking(student, reference);
                row.put("submission", source).put("referenceId", job.getInt("referenceId"));
                output.write(row.toString());
                output.newLine();
            }
        }
    }
}
