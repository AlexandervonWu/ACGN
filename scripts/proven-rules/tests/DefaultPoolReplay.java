package is.fivefivefive.CanDis.augmentation;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import java.util.zip.GZIPInputStream;
import org.json.JSONObject;
import org.json.JSONTokener;

/** Replay every v3.8 command from its original source and check both proof lists. */
public final class DefaultPoolReplay {
    private static final Path DATA = Path.of("docs/experimental-results/v3.8/headline");
    private record Group(String question, String invariant) {
        static Group from(JSONObject row) {
            return new Group(row.getString("questionSet"), row.getString("invariantId"));
        }
    }
    private record Alias(Group group, String name) {}
    private record Reference(int id, String source, ScopedPoolEndpoint.Endpoint endpoint) {}
    private record Pair(int a, int b) {}

    private static BufferedReader open(String file) throws IOException {
        return new BufferedReader(new InputStreamReader(
                new GZIPInputStream(Files.newInputStream(DATA.resolve(file))), StandardCharsets.UTF_8));
    }

    private static Reference read(Path corpus, JSONObject row, Alias alias, int localIndex) throws Exception {
        var source = row.getString("source");
        var path = corpus.resolve(source).toRealPath();
        if (!path.startsWith(corpus.resolve(alias.group.question)) || !path.startsWith(corpus))
            throw new AssertionError("Foreign source " + source);
        var sha = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(path)));
        if (!sha.equals(row.getString("sha"))) throw new AssertionError("Changed source " + source);

        var loaded = new HashMap<String,String>();
        var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, loaded, path.toString());
        String name = row.getString("operator"), peer = null;
        for (var command : module.getAllCommands()) {
            var pair = CommandComparison.assertionPair(module, command);
            if (pair == null || !command.label.equals("correct")) continue;
            var x = pair[0].label.substring(5);
            var y = pair[1].label.substring(5);
            if (name.equals(x) || name.equals(y)) {
                if (peer != null) throw new AssertionError("Ambiguous source " + source);
                peer = name.equals(x) ? y : x;
            }
        }
        if (peer == null || !alias.group.invariant.equals(localIndex == 0 ? peer : name))
            throw new AssertionError("Unbound reference " + alias);
        var endpoint = ScopedPoolEndpoint.read(path, name, peer, localIndex, ScopedPoolEndpoint.closureDigest(loaded));
        if (endpoint == null) throw new AssertionError("Missing source scope " + alias);
        return new Reference(row.getInt("id"), source, endpoint);
    }

    public static void main(String[] args) throws Exception {
        var corpus = Path.of("classified-data").toRealPath();
        var members = new HashMap<Alias,Integer>();
        var remainingHits = new HashMap<Group,Integer>();
        int expectedPairs = 0;
        try (var f = open("correct-pool-counts.json.gz")) {
            var pools = new JSONObject(new JSONTokener(f)).getJSONArray("pools");
            for (int i = 0; i < pools.length(); i++) {
                var row = pools.getJSONObject(i);
                var group = Group.from(row);
                int n = row.getInt("references"), pairs = n * (n - 1) / 2;
                if (n < 1 || pairs != row.getInt("pairs") || row.getInt("noCommonCommand") != 0
                        || remainingHits.put(group, row.getInt("ruleMatches")) != null)
                    throw new AssertionError("Invalid reference pool " + group);
                for (int j = 0; j < n; j++)
                    members.put(new Alias(group, group.invariant + (j == 0 ? "_oracle" : "_correct_" + (j - 1))), j);
                expectedPairs += pairs;
            }
        }
        var refs = new HashMap<Alias,Reference>();
        var ids = new HashSet<Integer>();
        try (var f = open("inputs/references.jsonl.gz")) {
            for (String line; (line = f.readLine()) != null;) {
                var row = new JSONObject(line);
                var group = row.getJSONArray("group");
                var alias = new Alias(new Group(group.getString(0), group.getString(1)), row.getString("name"));
                var index = members.remove(alias);
                int id = row.getInt("id");
                if (index == null || id < 0 || !ids.add(id)
                        || !row.getString("kind").equals(index == 0 ? "oracle" : "correct-student"))
                    throw new AssertionError("Invalid reference " + alias);
                refs.put(alias, read(corpus, row, alias, index));
            }
        }
        if (!members.isEmpty() || refs.isEmpty() || Collections.max(ids) != refs.size() - 1)
            throw new AssertionError("Incomplete reference catalog");

        var seen = new HashSet<Pair>();
        int hits = 0, structural = 0;
        try (var f = open("correct-pool-pairs.jsonl.gz")) {
            for (String line; (line = f.readLine()) != null;) {
                var row = new JSONObject(line);
                var group = Group.from(row);
                var a = refs.get(new Alias(group, row.getString("left")));
                var b = refs.get(new Alias(group, row.getString("right")));
                if (a == null || b == null || a == b || !a.source.equals(row.getString("leftSource"))
                        || !b.source.equals(row.getString("rightSource"))
                        || !seen.add(new Pair(Math.min(a.id, b.id), Math.max(a.id, b.id))))
                    throw new AssertionError("Repeated or foreign pair " + line);
                var decision = ScopedPoolEndpoint.compare(a.endpoint, b.endpoint)
                        .orElseThrow(() -> new AssertionError("No common scope " + row));
                boolean hit = decision.matched();
                if (!CommandComparison.VERSION.equals(row.getString("comparisonVersion"))
                        || !row.getString("scopeStatus").equals(hit ? "FIXED_COMMAND_RULE" : "NO_RULE_MATCH")
                        || !row.getString("native").equals(hit ? "UNSAT" : "NOT_RUN")
                        || row.getBoolean("equivalent") != (hit || row.getBoolean("structuralZero"))
                        || decision.bitwidth() != row.getInt("bitwidth")
                        || decision.traceMin() != row.getInt("traceMin") || decision.traceMax() != row.getInt("traceMax")
                        || !decision.carrierBounds().equals(row.getJSONObject("carrierBounds").toMap())
                        || !decision.rules().equals(row.getJSONArray("rules").toList())
                        || !decision.structuralRules().equals(row.getJSONArray("structuralRules").toList()))
                    throw new AssertionError("Decision mismatch " + line + " actual=" + decision);
                if (hit) {
                    hits++;
                    remainingHits.merge(group, -1, Integer::sum);
                }
                if (!decision.structuralRules().isEmpty()) structural++;
            }
        }
        // Only distinct unordered pairs in the same pool were admitted, so this
        // count certifies complete coverage even when a pool is a singleton.
        if (seen.size() != expectedPairs || remainingHits.values().stream().anyMatch(n -> n != 0))
            throw new AssertionError("Incomplete pair replay or changed pool totals");
        System.out.printf("Default source replay passed for %d references, %d pairs, %d command matches and %d structural proof matches.%n",
                refs.size(), seen.size(), hits, structural);
    }
}
