package is.fivefivefive.CanDis.augmentation;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.Canonical;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import is.fivefivefive.CanDis.augmentation.rules.PredicateNormalizer;
import is.fivefivefive.CanDis.augmentation.rules.PredicateTheorems;
import parser.ast.nodes.ModelUnit;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.ForkJoinPool;

/** Replay the stopped batch's positive CORRECT rows under their current
 * paths. Never ask a command or a solver to choose either structural key. */
public final class ResidualReviewTest {
    static void require(boolean ok, String why) {
        if (!ok) throw new AssertionError(why);
    }

    private static void check(String path, String resolution, String rule) {
        var m = CompUtil.parseEverything_fromFile(A4Reporter.NOP,null,Path.of("classified-data",path).toString());
        var check = m.getAllCommands().stream().filter(c -> c.check && c.label.equals("correct")).findFirst().orElseThrow();
        var pair = CommandComparison.assertionPair(m,check);
        require(pair != null,path);
        var a = pair[0]; var b = pair[1];
        boolean positive = resolution.equals("COUNTERMODEL");
        var hits = PredicateNormalizer.structural(m,a,b);
        require(hits.equals(PredicateNormalizer.structural(m,b,a)), "Asymmetric hit "+path);
        require(positive ? hits.isEmpty() : hits.contains(rule), "Wrong root proof "+hits+" "+path);
        var x = a.getBody(); var y = b.getBody();
        if (!positive && !resolution.equals("TUPLES")) {
            require(PredicateTheorems.structural(m,x,y).contains(rule) == resolution.equals("ANY_TIME"),
                    "Time or declaration guard "+path);
            require(PredicateTheorems.atRoot(m,x,y,false).contains(rule) != resolution.equals("POSITIVE_WIDTH"),
                    "Unexpected width requirement "+path);
        }
        String left = a.label.substring(5), right = b.label.substring(5);
        var visitor = new MASGVisitor(new GlobalVariables(),Set.of(left,right),m);
        try {
            visitor.visit(new ModelUnit(null,m),null);
        } catch (RuntimeException needsClosure) {
            visitor = new MASGVisitor(new GlobalVariables(),m);
            visitor.visit(new ModelUnit(null,m),null);
        }
        var l = visitor.getForest().get(visitor.getForestId(left));
        var r = visitor.getForest().get(visitor.getForestId(right));
        var roots = Canonical.prepareTogether(l,r);
        var p = CanonicalAlloyPipeline.prepare(roots.left());
        var q = CanonicalAlloyPipeline.prepare(roots.right());
        int fast = Canonical.distance(roots.left(),roots.right());
        int certified = CanonicalAlloyPipeline.distance(p,q);
        require(fast == certified && (fast > 0) == positive, "Distance "+fast+" vs "+certified+" "+path);
        require(p.stableForm().equals(q.stableForm()) == !positive && p.digest().equals(q.digest()) == !positive,
                "Form mismatch "+path);
    }

    public static void main(String[] args) throws Exception {
        var docs=Path.of("docs/predicate-rules");
        var moved=new HashSet<String>();
        for (String line : Files.readAllLines(docs.resolve("reclassified.csv")).stream().skip(1).toList())
            require(moved.add(line.split(",",3)[1]), "Duplicate move");
        var rows=new LinkedHashMap<String,String[]>();
        for (String line : Files.readAllLines(docs.resolve("residual-review.csv")).stream().skip(1).toList()) {
            var cells=line.split(",",4);
            require(rows.put(cells[0],cells)==null && moved.contains(cells[0])==cells[1].equals("COUNTERMODEL"),line);
        }
        require(rows.size()==476 && moved.size()==434 && rows.keySet().stream().filter(moved::contains).count()==303,
                "Residual cohort drift");
        for (var path:moved) rows.putIfAbsent(path,new String[]{path,"COUNTERMODEL",""});
        var workers=new ForkJoinPool(4);
        try {
            workers.submit(() -> rows.values().parallelStream().forEach(c -> check(c[0],c[1],c[2]))).get();
        } finally {
            workers.shutdown();
        }
        System.out.println("Verified 173 structural equalities and 434 distinct countermodel pairs in both engines");
    }
}
