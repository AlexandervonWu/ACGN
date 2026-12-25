package is.fivefivefive.CanDis;

import java.io.IOException;
import java.io.OutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HashMap;
import java.util.HexFormat;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.alloy4.ErrorFatal;
import edu.mit.csail.sdg.alloy4.Version;
import edu.mit.csail.sdg.ast.ExprConstant;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.CanDis.augmentation.rules.PredicateNormalizer;
import org.json.JSONObject;

/** Isolate Alloy's process-wide experimental flag from every other parser and solver. */
final class SymbolicBoundsReplay {
    private static final String DIAGNOSTIC =
            "ErrorFatal: Unknown exception occurred: java.lang.UnsupportedOperationException";
    private static final String LAW = "ReplaySafety.SymbolicBounds.query_iff";

    private SymbolicBoundsReplay() {}

    private static String digest(Path path) throws Exception {
        return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(path)));
    }

    /** Called after a direct context error and before the normal comparison loop. */
    static boolean retry(Path source, JSONObject file) {
        if (!"ERROR".equals(file.optString("context")) || file.optBoolean("temporal")
                || !DIAGNOSTIC.equals(file.optString("contextError")) || file.has("contextFallback")) return false;
        var receipt = new JSONObject().put("law", LAW).put("directError", DIAGNOSTIC)
                .put("strategy", "isolated-ordinary-bounds");
        Process child = null;
        try {
            var path = source.toRealPath();
            var hash = digest(path);
            if (!hash.equals(file.optString("sha256", hash))) throw new IOException("Source digest changed");
            var request = new JSONObject().put("path", path.toString()).put("sha256", hash)
                    .put("preds", file.getJSONArray("preds")).put("checks", file.getJSONArray("checks"));
            child = new ProcessBuilder(Path.of(System.getProperty("java.home"), "bin", "java").toString(),
                    "-Xmx256m", "-XX:ActiveProcessorCount=1",
                    "-Djava.io.tmpdir=" + System.getProperty("java.io.tmpdir"),
                    "-Dorg.slf4j.simpleLogger.defaultLogLevel=error", "-cp", System.getProperty("java.class.path"),
                    Worker.class.getName()).redirectError(ProcessBuilder.Redirect.INHERIT).start();
            try (var in = child.getOutputStream()) {
                in.write(request.toString().getBytes(StandardCharsets.UTF_8));
            }
            String json;
            try (var out = child.getInputStream()) {
                json = new String(out.readAllBytes(), StandardCharsets.UTF_8);
            }
            if (child.waitFor() != 0) throw new IOException("Context worker exited " + child.exitValue());
            var answer = new JSONObject(json);
            if (answer.has("error")) throw new IOException(answer.getString("error"));
            var status = answer.getString("context");
            if (!(status.equals("SAT") || status.equals("UNSAT"))
                    || !hash.equals(answer.getString("sha256")) || !hash.equals(digest(path))
                    || answer.getBoolean("temporal") || answer.getInt("width") != 4
                    || answer.getInt("traceMin") != -1 || answer.getInt("traceMax") != -1
                    || answer.getJSONArray("checks").length() != file.getJSONArray("checks").length())
                throw new IOException("Invalid isolated context result");
            for (String key : new String[]{"context", "temporal", "width", "traceMin", "traceMax", "checks"})
                file.put(key, answer.get(key));
            file.remove("contextError");
            file.put("contextFallback", receipt.put("context", status).put("sha256", hash));
            return true;
        } catch (Exception ex) {
            if (ex instanceof InterruptedException) Thread.currentThread().interrupt();
            file.put("contextFallback", receipt.put("retryError", SourceReplayChecker.error(ex)));
            return false;
        } finally {
            if (child != null && child.isAlive()) child.destroyForcibly();
        }
    }

    /** One request per child JVM. All parsing finishes before the flag changes. */
    static final class Worker {
        private static boolean symbolicFailure(ErrorFatal ex) {
            if (!(ex.getCause() instanceof UnsupportedOperationException cause)) return false;
            var frames = cause.getStackTrace();
            return frames.length >= 2
                    && frames[0].getClassName().equals("edu.mit.csail.sdg.translator.A4Solution")
                    && frames[0].getMethodName().equals("addSymbolicBound")
                    && frames[1].getClassName().equals("edu.mit.csail.sdg.translator.BoundsComputer")
                    && frames[1].getMethodName().equals("<init>");
        }

        private static JSONObject check(JSONObject input) throws Exception {
            var path = Path.of(input.getString("path"));
            var hash = digest(path);
            if (!hash.equals(input.getString("sha256"))) throw new IOException("Child source digest changed");
            var module = CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), path.toString());
            var fs = module.getAllFunc().makeConstList().stream()
                    .filter(f -> f.isPred && !f.label.contains("$")).toList();
            var predicates = input.getJSONArray("preds");
            var rows = input.getJSONArray("checks");
            if (fs.size() != predicates.length() || rows.length() != fs.size())
                throw new IOException("Predicate inventory changed");
            var result = new JSONObject().put("sha256", hash).put("checks", rows);
            var checker = new SourceReplayChecker(module, result);
            for (int i = 0; i < fs.size(); i++) {
                var f = fs.get(i);
                var p = predicates.getJSONObject(i);
                var row = rows.getJSONObject(i);
                if (!f.label.replaceFirst("^this/", "").equals(p.getString("name"))
                        || f.count() != p.getInt("arity") || f.pos.y != p.getInt("line")
                        || !f.getBody().toString().equals(p.getString("before")))
                    throw new IOException("Predicate identity changed");
                if (p.has("rootAfter") && pending(row, "root")) {
                    var root = PredicateNormalizer.normalize(module, f).orElseThrow();
                    if (!p.getJSONArray("rules").toList().equals(root.steps)
                            || !root.body.toString().equals(p.getString("rootAfter")))
                        throw new IOException("Typed rewrite changed");
                    checker.add(f, root.body, row, "root");
                }
                if (p.optBoolean("parsed") && pending(row, "body"))
                    checker.add(f, SourceReplay.reparse(module, f, p), row, "body");
            }
            if (checker.temporal || checker.queries.isEmpty() || !Version.experimental)
                throw new IOException("Ineligible isolated retry");
            try {
                checker.solve(ExprConstant.TRUE);
                throw new IOException("Direct refusal did not reproduce");
            } catch (ErrorFatal ex) {
                if (!symbolicFailure(ex)) throw ex;
            }
            try {
                Version.experimental = false;
                checker.checkContext();
                if ("ERROR".equals(result.getString("context"))) throw new IOException(result.getString("contextError"));
                for (var query : checker.queries) checker.test(java.util.List.of(query));
                return result;
            } finally {
                Version.experimental = true;
            }
        }

        private static boolean pending(JSONObject row, String kind) throws IOException {
            if (!row.has(kind)) return true;
            if (!row.getString(kind).equals("ERROR")) throw new IOException("Comparison already decided");
            return !row.has(kind + "Error");
        }

        public static void main(String[] args) throws IOException {
            var output = System.out;
            System.setOut(new PrintStream(OutputStream.nullOutputStream()));
            JSONObject answer;
            try {
                answer = check(new JSONObject(new String(System.in.readAllBytes(), StandardCharsets.UTF_8)));
            } catch (Exception | StackOverflowError ex) {
                answer = new JSONObject().put("error", SourceReplayChecker.error(ex));
            }
            output.write(answer.toString().getBytes(StandardCharsets.UTF_8));
            output.flush();
        }
    }
}
