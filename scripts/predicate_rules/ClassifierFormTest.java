package is.fivefivefive.CanDis.augmentation;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.asg.Multigraph;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import parser.ast.nodes.ModelUnit;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.zip.GZIPInputStream;

/** Check tuple classifiers without a solver, including every classifier in the development ledger. */
public final class ClassifierFormTest {
    private static void require(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }

    private static final class Cardinality extends VisitQuery<Boolean> {
        @Override public Boolean visit(ExprUnary u) {
            return u.op == ExprUnary.Op.CARDINALITY ? Boolean.TRUE : super.visit(u);
        }
    }

    private static void match(CompModule module, Func a, Func b, boolean expected, String context) {
        require(ScopedClassifier.structural(module,a,b) == expected
                && ScopedClassifier.structural(module,b,a) == expected, "Classifier mismatch " + context);
    }

    private static String independent(Multigraph root) {
        return CanonicalAlloyPipeline.prepare(Canonical.prepareIndependent(root)).stableForm();
    }

    // Derive the old partition from the retained IR on the original graphs.
    // No saved experiment distances or external list of residual paths are needed.
    private static boolean forms(CompModule module, Func a, Func b, String context) {
        String x = a.label.substring(5), y = b.label.substring(5);
        var visitor = new MASGVisitor(new GlobalVariables(),Set.of(x,y),module);
        visitor.visit(new ModelUnit(null,module),null);
        var left = visitor.getForest().get(visitor.getForestId(x));
        var right = visitor.getForest().get(visitor.getForestId(y));
        require(left != null && right != null && left != right, "Missing predicate roots " + context);
        boolean wasZero = Canonical.distance(Canonical.prepareOriginal(left), Canonical.prepareOriginal(right)) == 0;
        String first = independent(left), second = independent(right);
        require(first.equals(second), "Independent forms differ " + context);
        if (!wasZero) {
            require(second.equals(independent(right)) && first.equals(independent(left)),
                    "Unstable independent forms " + context);
        }
        var ordinary = CanonicalAlloyPipeline.prepare(left);
        var peer = CanonicalAlloyPipeline.prepare(right);
        require(ordinary.stableForm().equals(peer.stableForm()) && ordinary.digest().equals(peer.digest()),
                "Default forms differ " + context);
        require(peer.stableForm().equals(CanonicalAlloyPipeline.prepare(right).stableForm())
                && ordinary.stableForm().equals(CanonicalAlloyPipeline.prepare(left).stableForm()),
                "Unstable default forms " + context);
        return wasZero;
    }

    private static void ledger() throws IOException {
        var docs = Path.of("docs/predicate-rules");
        var moved = new HashMap<String,String>();
        try (var in = Files.newBufferedReader(docs.resolve("reclassified.csv"))) {
            require(in.readLine().startsWith("old_path,new_path,"), "Unexpected correction schema");
            for (String line; (line = in.readLine()) != null;) {
                var cells = line.split(",",3);
                require(moved.put(cells[0],cells[1]) == null, "Repeated correction " + cells[0]);
            }
        }
        var seen = new HashSet<Path>();
        int retained = 0, gained = 0, counted = 0;
        try (var in = new BufferedReader(new InputStreamReader(new GZIPInputStream(
                Files.newInputStream(docs.resolve("development.csv.gz"))), StandardCharsets.UTF_8))) {
            require(in.readLine().startsWith("path,basis,rule_or_schema,"), "Unexpected development schema");
            for (String line; (line = in.readLine()) != null;) {
                var row = line.split(",",4);
                if (!row[1].equals("FIXED_COMMAND_RULE") || !row[2].equals("classifier")) continue;
                var current = moved.getOrDefault(row[0],row[0]);
                var file = Path.of("classified-data",current).toRealPath();
                require(seen.add(file), "Repeated input " + current);
                var m = CompUtil.parseEverything_fromFile(A4Reporter.NOP,null,file.toString());
                var checks = m.getAllCommands().stream().filter(c -> c.check && c.label.equals("correct")).toList();
                require(checks.size() == 1, "Missing unique check " + current);
                var pair = CommandComparison.assertionPair(m,checks.get(0));
                require(pair != null, "Missing predicate pair " + current);
                var a = pair[0];
                var b = pair[1];
                boolean arithmetic = new Cardinality().visitThis(a.getBody()) != null;
                require(new Cardinality().visitThis(b.getBody()) == null, "Counted reference " + current);
                var left = ScopedClassifier.structuralKey(m,a.getBody());
                var right = ScopedClassifier.structuralKey(m,b.getBody());
                require(right.isPresent() && (arithmetic ? left.isEmpty() : left.equals(right)),
                        "Unexpected classifier keys " + current + " " + left + " / " + right);
                match(m,a,b,!arithmetic,current);
                if (arithmetic) counted++;
                else if (forms(m,a,b,current)) retained++;
                else gained++;
            }
        }
        require(retained == 91 && gained == 41 && counted == 122,
                "Unexpected retained/new/counted partition " + retained + "/" + gained + "/" + counted);
        System.out.println("Verified 41 new and 91 retained classifier equalities and 122 counted exclusions");
    }

    private static final String MODEL = "sig Port { feeds, alt: set Port } sig Busy, Narrow in Port {}\n";
    private static final String REFERENCE = "all y:Port | y not in Busy iff lone feeds.y";
    private static void control(String left, String right, boolean expected) {
        var m = CompUtil.parseEverything_fromString(A4Reporter.NOP, MODEL
                + "pred source { " + left + " }\npred target { " + right + " }\n");
        var a = ScopedFiberRun.predicate(m,"source");
        var b = ScopedFiberRun.predicate(m,"target");
        match(m,a,b,expected,left + " vs " + right);
        if (expected) forms(m,a,b,left);
    }

    public static void main(String[] args) throws Exception {
        String sufficient = "all v:Port | not lone feeds.v implies v in Busy";
        String necessary = "all v:Busy | not lone feeds.v";
        String projection = "Busy = Port.{p:Port,v:Port | p->v in feeds and not lone feeds.v}";
        for (String positive : List.of(
                "Busy = {v:Port | not lone feeds.v}",
                "Busy = Port - {v:Port | lone feeds.v}",
                "all v:Port | v in Busy iff some disj x,y:Port | x+y in v.~feeds",
                "all v:Port | v in Busy iff (some feeds.v and not one feeds.v)",
                "(" + sufficient + ") and (" + necessary + ")",
                projection, "Busy = {v:Port,p:Port | not lone feeds.v and v->p in ~feeds}.Port"))
            control(positive,REFERENCE,true);
        control("Busy = {v:Port | not some v.feeds}", "all z:Port | z in Busy iff no z.feeds",true);
        control("Busy = {v:Port | not no v.feeds}", "all z:Port | z in Busy iff some z.feeds",true);
        for (String negative : List.of(
                "Busy = {v:Port | not lone v.feeds}", "Busy = {v:Port | not lone alt.v}",
                "Busy = {v:Port | lone feeds.v}", "Busy = {v:Narrow | not lone feeds.v}",
                "all v:Port | v in Busy iff some disj x,y:Narrow | x+y in feeds.v",
                "all v:Port | v in Busy iff some x,y:Port | x+y in feeds.v",
                "all v:Port | v in Busy iff some disj x,y:Port | x in feeds.v",
                "all v:Port | v in Busy iff #feeds.v > 1",
                sufficient, necessary, "(" + sufficient + ") and (" + necessary.replace("feeds","alt") + ")",
                projection.replace("p->v","v->p"), projection.replace("in feeds","in alt"),
                projection.replace("= Port.","= Narrow."), projection.replace("p:Port","p:Narrow")))
            control(negative,REFERENCE,false);
        control(projection.replace("not lone","lone"),"all v:Port | v in Busy iff lone feeds.v",false);
        ledger();
    }
}
