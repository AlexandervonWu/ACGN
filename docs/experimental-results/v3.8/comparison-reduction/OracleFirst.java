package is.fivefivefive.CanDis.augmentation;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import java.util.zip.GZIPInputStream;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;

/** Construct a spanning star using only the input catalog and source models.
 * Fail on an unproved link: this test makes no assumption about missing edges.
 */
public final class OracleFirst {
    private record Reference(int id, Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared certified,
                             ScopedPoolEndpoint.Endpoint endpoint) {}

    private static Reference read(Path corpus, JSONObject row, int index) throws Exception {
        var group = row.getJSONArray("group");
        String invariant = group.getString(1), name = row.getString("operator");
        var path = corpus.resolve(row.getString("source")).toRealPath();
        if (!path.startsWith(corpus.resolve(group.getString(0))) || !path.startsWith(corpus)
                || !row.getString("name").equals(invariant + (index == 0 ? "_oracle" : "_correct_" + (index - 1)))
                || !row.getString("kind").equals(index == 0 ? "oracle" : "correct-student"))
            throw new IOException("Unexpected reference " + row);
        var sha = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(path)));
        if (!sha.equals(row.getString("sha"))) throw new IOException("Changed source " + path);
        var loaded = new HashMap<String,String>();
        var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, loaded, path.toString());
        String peer = null;
        for (var command : module.getAllCommands()) {
            var pair = CommandComparison.assertionPair(module, command);
            if (pair == null || !command.label.equals("correct")) continue;
            String x = pair[0].label.substring(5), y = pair[1].label.substring(5);
            if (name.equals(x) || name.equals(y)) {
                if (peer != null) throw new IOException("Ambiguous source " + path);
                peer = name.equals(x) ? y : x;
            }
        }
        if (peer == null || !invariant.equals(index == 0 ? peer : name))
            throw new IOException("Unbound reference " + path);
        var endpoint = ScopedPoolEndpoint.read(path, name, peer, index, ScopedPoolEndpoint.closureDigest(loaded));
        if (endpoint == null) throw new IOException("Missing source scope " + path);
        var visitor = new MASGVisitor(new GlobalVariables(), module);
        visitor.visit(new ModelUnit(null, module), null);
        var tree = visitor.getForestId(name);
        if (tree == null || visitor.getForest().get(tree) == null) throw new IOException("Missing predicate " + name);
        var fast = Canonical.prepareIndependent(visitor.getForest().get(tree));
        return new Reference(row.getInt("id"), fast, CanonicalAlloyPipeline.prepare(fast), endpoint);
    }

    public static void main(String[] args) throws Exception {
        var corpus = Path.of("classified-data").toRealPath();
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        int count = 0, proofs = 0;
        var groups = new HashSet<String>();
        String previous = "";
        Reference oracle = null;
        try (var in = new BufferedReader(new InputStreamReader(new GZIPInputStream(
                     Files.newInputStream(Path.of(args[0]))), StandardCharsets.UTF_8));
             var out = Files.newBufferedWriter(Path.of(args[1]), StandardOpenOption.CREATE_NEW)) {
            for (String line; (line = in.readLine()) != null;) {
                var row = new JSONObject(line);
                String group = row.getJSONArray("group").toString();
                if (row.getInt("id") != count++) throw new IOException("Unordered catalog");
                if (!group.equals(previous)) {
                    if (!groups.add(group)) throw new IOException("Discontiguous pool " + group);
                    previous = group;
                    oracle = read(corpus, row, 0);
                    continue;
                }
                var member = read(corpus, row, row.getInt("id") - oracle.id);
                int fast = Canonical.distance(oracle.fast, member.fast);
                int certified = CanonicalAlloyPipeline.distance(oracle.certified, member.certified);
                if (fast < 0 || fast != certified) throw new AssertionError("Score discrepancy " + row);
                if (fast > 0) {
                    // As in the pool ledger, relocate the student first. Only model-valid rules count.
                    var decision = ScopedPoolEndpoint.compare(member.endpoint, oracle.endpoint).orElseThrow();
                    if (decision.structuralRules().isEmpty()) throw new AssertionError("Unproved link " + row);
                    proofs++;
                }
                out.write(oracle.id + "\t" + member.id + "\t" + fast + "\t" + certified + "\t" + (fast > 0 ? 1 : 0) + "\n");
            }
        }
        System.err.printf("%d references in %d pools, %d oracle links including %d additional proofs%n",
                count, groups.size(), count - groups.size(), proofs);
    }
}
