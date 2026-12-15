package is.fivefivefive.CanDis.augmentation;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.CanonicalAlloyPipeline;
import is.fivefivefive.CanDis.augmentation.rules.PredicateNormalizer;
import parser.ast.nodes.ModelUnit;
import java.io.*;
import java.util.*;
import java.util.concurrent.ForkJoinPool;
import java.nio.file.*;
import java.util.zip.GZIPInputStream;

/** Predicate spelling, lexical identity, premises, effective width, and the original development split. */
public final class PredicateRuleTest {
    private static void need(boolean ok, String reason) {
        if (!ok) throw new AssertionError(reason);
    }

    private static void check(String text, String expected) {
        var m = CompUtil.parseEverything_fromString(A4Reporter.NOP,text);
        var first = CommandComparison.compare(m,"a","b");
        need(first.size()==1 && first.equals(CommandComparison.compare(m,"b","a")), "Command selector");
        var result=first.get(0);
        need(expected.isEmpty() ? !result.matched() : result.matched() && result.rules().get(0).startsWith(expected),
                expected+" vs "+result.rules());
        need(result.json(17).getInt("comparisonDistance")==(expected.isEmpty()?17:0),"Distance separation");
    }

    private static void ledger() throws Exception {
        Path file=Path.of("docs/predicate-rules/development.csv.gz");
        List<String> lines;
        try (var input=new BufferedReader(new InputStreamReader(new GZIPInputStream(Files.newInputStream(file))))) {
            lines=input.lines().skip(1).toList();
        }
        need(lines.size()==19212,"Incomplete development inventory");
        Map<String,String> moved=new HashMap<>();
        for (String line:Files.readAllLines(Path.of("docs/predicate-rules/reclassified.csv")).stream().skip(1).toList()) {
            String[] cells=line.split(",",-1);
            need(moved.put(cells[0],cells[1])==null,"Duplicate move");
        }
        var structural = java.util.concurrent.ConcurrentHashMap.<String>newKeySet();
        var scoped = java.util.concurrent.ConcurrentHashMap.<String>newKeySet();
        var workers=new ForkJoinPool(6);
        try {
            int hits=workers.submit(() -> lines.parallelStream().mapToInt(line -> {
                String[] row=line.split(",",-1);
                String expected=switch (row[1]) {
                    case "STRUCTURAL_DISTANCE", "FIXED_COMMAND_RULE" -> null;
                    case "WIDER_SAT","ORIGINAL_SAT" -> "";
                    case "QUANTIFIER","COUNT_GUARDED" -> "SIDE:";
                    case "RANKED","MORE" -> row[1]+":";
                    default -> row[1]+":"+row[2];
                };
                if (expected==null) return 0;
                var m=CompUtil.parseEverything_fromFile(A4Reporter.NOP,null,
                        Path.of("classified-data",moved.getOrDefault(row[0],row[0])).toAbsolutePath().toString());
                int i=0;
                while (!m.getAllCommands().get(i).label.equals("correct")) i++;
                var pair=CommandComparison.assertionPair(m,m.getAllCommands().get(i));
                var frame=ScopedFiberRun.prepare(m,i,false);
                var rules=ProvenRulesCommand.rules(m,i,frame,pair[0],pair[1]);
                need(expected.isEmpty() ? rules.isEmpty() : !rules.isEmpty() && rules.get(0).startsWith(expected),
                        line+" vs "+rules);
                // Use one resolved source example for each complete indexed theorem.
                // Check the actual extracted bytes before invoking a distance metric.
                if (!expected.isEmpty() && !expected.endsWith(":")) {
                    var ordinary=PredicateNormalizer.structural(m,pair[0],pair[1]).contains(expected.replace("FOUR_BIT_CERTIFICATE:", "GENERAL_COUNT:"));
                    var covered=ordinary ? structural : scoped;
                    if (covered.add(expected)) {
                        var left=pair[0].label.replaceFirst("^this/","");
                        var right=pair[1].label.replaceFirst("^this/","");
                        var visitor=new MASGVisitor(new GlobalVariables(),Set.of(left,right),m);
                        visitor.visit(new ModelUnit(null,m),null);
                        var a=visitor.getForest().get(visitor.getForestId(left));
                        var b=visitor.getForest().get(visitor.getForestId(right));
                        var normalized=ordinary ? new CanonicalAlloyPipeline.NormalizedPair(
                                CanonicalAlloyPipeline.prepare(a),CanonicalAlloyPipeline.prepare(b))
                                : CanonicalAlloyPipeline.normalizeForCommand(a,b,i);
                        need(normalized.sameForm() && normalized.left().stableForm()
                                .equals(normalized.right().stableForm()),"Unequal canonical forms "+line);
                    }
                }
                return rules.isEmpty() ? 0 : 1;
            }).sum()).get();
            need(hits==13576,"Development matches "+hits);
            need(structural.size()==1331 && scoped.size()==23 && Collections.disjoint(structural,scoped),
                    "Incomplete canonical form checks "+structural.size()+" / "+scoped.size());
            System.out.println("Equal canonical forms for 1331 structural and 23 command-scoped indexed proofs");
        } finally {
            workers.shutdown();
        }
    }

    public static void main(String[] args) throws Exception {
        String check="check eq { a iff b }";
        String paths="sig Node { edge: set Node } sig Goal in Node {}\n"
                + "pred a {all v:Node | some g:Goal | g in v.^(~edge)}\n"
                + "pred b {all z:Node | some Goal & (^edge).z}\n";
        check(paths+check,"RESIDUAL:");
        check(paths+"check eq { b iff a }","RESIDUAL:");
        check(paths.replace("~edge","edge")+check,"");
        String layout="sig Road { light: lone Lamp } sig Lamp {} var sig Lit in Lamp {}\n"
                + "fact Coverage { all l:Lamp | one light.l }\n"
                + "pred a { all t:Road | eventually t.light in Lit }\n"
                + "pred b { all l:Lamp | eventually l in Lit }\n";
        check(layout+check,"OPEN_CERTIFICATE:");
        check(layout.replace("one light.l","lone light.l")+check,"");
        String counts="sig Worker {} sig Human, Robot extends Worker {}\n"
                + "pred a {all x: Worker - Human - Robot | #x = 0}\n"
                + "pred b {Worker = Human + Robot}\n"+check;
        check(counts+" for 3 but 4 Int","FOUR_BIT_CERTIFICATE:");
        check(counts+" for 3 but 5 Int","GENERAL_COUNT:");
        check("sig Thing {} pred a { #Thing > 0 } pred b { some Thing } "+check+" for 8 but 4 Int","");
        check("sig Thing {} pred a { #Thing > 0 } pred b { some Thing } "+check+" for 7 but 4 Int","SIDE:");
        if (Arrays.asList(args).contains("--development")) ledger();
        System.out.println("Passed predicate proof selection and command controls");
    }
}
