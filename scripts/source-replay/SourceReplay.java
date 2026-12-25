package is.fivefivefive.CanDis;

import static is.fivefivefive.CanDis.SourceReplayChecker.error;

import java.io.OutputStream;
import java.io.PrintStream;
import java.nio.file.Path;
import java.util.*;
import java.util.function.Consumer;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.alloy.CallSymbol;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.augmentation.rules.PredicateNormalizer;
import is.fivefivefive.CanDis.theory.CertificateVerifier;
import org.json.JSONArray;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;

/** Prepare each local predicate independently. Emit one diagnostic record per module. */
public final class SourceReplay {
    private SourceReplay() {}

    private static String name(Func f) {
        return f.label.replaceFirst("^this/", "");
    }

    static Expr reparse(CompModule m, Func f, JSONObject p) {
        var params = p.getJSONArray("params");
        if (params.length() != f.count()) throw new IllegalArgumentException("Formal count changed");
        Set<String> bound = new HashSet<>();
        try {
            for (int i=0; i<f.count(); i++) {
                var pair = params.getJSONArray(i);
                if (!pair.getString(0).equals(f.get(i).label) || !bound.add(pair.getString(1)))
                    throw new IllegalArgumentException("Invalid formal parameter mapping");
                m.addGlobal(pair.getString(1), f.get(i));
            }
            Expr b = CompUtil.parseOneExpression_fromString(m, p.getString("after"));
            if (!b.type().is_bool || b.ambiguous || !b.errors.isEmpty())
                throw new IllegalArgumentException("Unresolved candidate");
            return b;
        } finally {
            m.clearGlobals();
        }
    }

    private static void prepare(CompModule m, MASGVisitor visitor, Func f, JSONObject p,
            JSONObject row, SourceReplayChecker checker, boolean witnesses) {
        var id = visitor.getForestId(name(f), CallSymbol.Kind.FORMULA, f.count());
        if (id == null) throw new IllegalArgumentException("No unique predicate");
        var g = visitor.getForest().get(id);
        if (f.count()==0 && (!(g instanceof MASGVisitor.PredicateGraph pg) || pg.source!=f))
            throw new IllegalArgumentException("Source binding mismatch");
        var a = Canonical.prepareIndependent(g);
        p.put("rules", a.predicateRules()).put("size", Canonical.canonicalFormSize(a));
        if (!a.predicateRules().isEmpty()) {
            try {
                var root = PredicateNormalizer.normalize(m, f).orElseThrow();
                if (!root.steps.equals(a.predicateRules())) throw new IllegalStateException("Rule list drift");
                p.put("rootAfter", root.body.toString());
                checker.add(f, root.body, row, "root");
            } catch (RuntimeException | StackOverflowError ex) {
                row.put("root", "ERROR").put("rootError", error(ex));
            }
        }
        try {
            p.put("ir", Canonical.irTemporalFol(a));
        } catch (RuntimeException | StackOverflowError ex) {
            p.put("irError", error(ex));
        }
        try {
            var params = new JSONArray();
            for (var q : a.normalizedForms().get(0).getParams())
                params.put(new JSONArray().put(q.getOriginalName()).put(q.getName()));
            p.put("params", params).put("after", CanonicalBacktranslator.formula(a.normalizedForms()));
            Expr reparsed = reparse(m, f, p);
            p.put("parsed", true);
            checker.add(f, reparsed, row, "body");
        } catch (RuntimeException | StackOverflowError ex) {
            if (p.optBoolean("parsed")) row.put("body", "ERROR").put("bodyError", error(ex));
            else p.put(p.has("after") ? "parseError" : "renderError", error(ex));
        }
        if (witnesses) {
            try {
                var prepared = CanonicalAlloyPipeline.prepare(a);
                p.put("digest", prepared.digest());
                var w = prepared.semanticArtifact().witnesses();
                w.shapeCoherence().values().forEach(CertificateVerifier::verify);
                w.parentCoherence().values().forEach(CertificateVerifier::verify);
                w.symmetryCoherence().values().forEach(xs -> xs.forEach(CertificateVerifier::verify));
                p.put("witnesses", w.shapeCoherence().size() + w.parentCoherence().size()
                        + w.symmetryCoherence().values().stream().mapToInt(List::size).sum());
            } catch (RuntimeException | StackOverflowError ex) {
                p.put("certError", error(ex));
            }
        }
    }

    private static void visit(CompModule m, ModelUnit model, List<Func> fs, int lo, int hi,
            JSONArray preds, JSONArray checks, SourceReplayChecker checker, boolean witnesses) {
        var names = new HashSet<String>();
        for (int i=lo; i<hi; i++) names.add(name(fs.get(i)));
        MASGVisitor visitor;
        try {
            visitor = new MASGVisitor(new GlobalVariables(), names, m);
            visitor.visit(model, null);
        } catch (RuntimeException | StackOverflowError ex) {
            if (hi-lo==1) {
                preds.getJSONObject(lo).put("error", error(ex));
                return;
            }
            int mid = (lo+hi)/2;
            visit(m, model, fs, lo, mid, preds, checks, checker, witnesses);
            visit(m, model, fs, mid, hi, preds, checks, checker, witnesses);
            return;
        }
        for (int i=lo; i<hi; i++) {
            try {
                prepare(m, visitor, fs.get(i), preds.getJSONObject(i), checks.getJSONObject(i), checker, witnesses);
            } catch (RuntimeException | StackOverflowError ex) {
                preds.getJSONObject(i).put("error", error(ex));
            }
        }
    }

    /** A checkpoint observes the live record before solving and after each window. */
    static void run(Path path, JSONObject out, boolean witnesses, int batch, Consumer<JSONObject> checkpoint) {
        if (batch<1) throw new IllegalArgumentException("Expected positive batch size");
        String stage = "parse";
        try {
            CompModule m = CompUtil.parseEverything_fromFile(A4Reporter.NOP, new HashMap<>(), path.toString());
            stage = "inventory";
            var fs = m.getAllFunc().makeConstList().stream()
                    .filter(f -> f.isPred && !name(f).contains("$")).toList();
            var preds = new JSONArray();
            var checks = new JSONArray();
            out.put("count", fs.size()).put("commands", m.getAllCommands().size())
                    .put("preds", preds).put("checks", checks).put("fastOnly", !witnesses);
            if (fs.isEmpty()) return;
            for (Func f : fs) {
                preds.put(new JSONObject().put("name", name(f)).put("arity", f.count()).put("line", f.pos.y)
                        .put("before", f.getBody().toString()));
                checks.put(new JSONObject());
            }
            stage = "prepare";
            var checker = new SourceReplayChecker(m, out);
            visit(m, new ModelUnit(null,m), fs, 0, fs.size(), preds, checks, checker, witnesses);
            if (checker.queries.isEmpty()) return;
            stage = "context";
            checkpoint.accept(out);
            checker.checkContext();
            if ("ERROR".equals(out.optString("context")) && SymbolicBoundsReplay.retry(path, out)) {
                checkpoint.accept(out);
                return;
            }
            checkpoint.accept(out);
            stage = "solve";
            for (int start=0; start<checker.queries.size(); start+=batch) {
                checker.test(checker.queries.subList(start, Math.min(checker.queries.size(), start+batch)));
                checkpoint.accept(out);
            }
        } catch (Exception | StackOverflowError ex) {
            out.put("stage", stage).put("error", error(ex));
        }
    }

    public static void main(String[] args) {
        if (args.length == 0) throw new IllegalArgumentException("Supply one or more .als files");
        var output = System.out;
        // The legacy graph visitor prints diagnostics on stdout.
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        try {
            for (String arg : args) {
                var row = new JSONObject().put("path", arg);
                run(Path.of(arg).toAbsolutePath(), row, true, 16, ignored -> {});
                output.println(row);
            }
        } finally {
            System.setOut(output);
        }
    }
}
