package is.fivefivefive.CanDis.augmentation.rules;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Func;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import org.json.*;

/** Expose precisely the resolved runtime trees to the Lean translator. */
public final class PatternCheck {
    private static JSONArray tree(FormulaShape x) {
        var a = new JSONArray().put(x.tag());
        for (var child : x.children()) a.put(tree(child));
        return a;
    }

    private static void dump() {
        for (var f : RankedRules.families()) {
            var forms = new JSONArray();
            for (var v : f.forms()) forms.put(new JSONObject().put("source",v.text()).put("tree",tree(v.raw())));
            System.out.println(new JSONObject().put("name",f.name()).put("guards",f.guards()).put("forms",forms));
        }
    }

    private static JSONObject check(JSONObject q) {
        int width = q.optInt("bitwidth",0);
        String scope = width == 0 ? "" : " for " + q.getInt("scope") + " but " + width + " Int";
        var m = RankedRules.parse(q.getString("context") + "\npred checkLeft { " + q.getString("source")
                + "\n}\npred checkRight { " + q.getString("candidate")
                + "\n}\ncheck { checkLeft iff checkRight }" + scope + "\n");
        Func l=null, r=null;
        for (var f : m.getAllFunc()) {
            if (f.label.equals("this/checkLeft")) l=f;
            if (f.label.equals("this/checkRight")) r=f;
        }
        if (m.getAllCommands().size()!=1 || l==null || r==null) throw new AssertionError(q);
        var hit = SideRules.match(m,0,l,r,width);
        var back = SideRules.match(m,0,r,l,width);
        if (hit.isEmpty() != back.isEmpty()) throw new AssertionError("Asymmetric result " + q);
        var result = new JSONObject().put("match",hit).put("reverse",back);
        if (q.optBoolean("inspect",true)) {
            var matcher = new SideRules(m,0,width);
            var a = FormulaShape.of(l.getBody());
            var b = FormulaShape.of(r.getBody());
            var side = matcher.compare(a,b);
            result.put("side",side.rules()).put("tautologies",side.tautologies())
                    .put("families",matcher.ranked(a,b).toList());
        }
        if (q.has("unsat")) {
            var opts = new A4Options();
            opts.noOverflow = false;
            var solution = TranslateAlloyToKodkod.execute_command(A4Reporter.NOP,
                    m.getAllReachableSigs(),m.getAllCommands().get(0),opts);
            if (solution.satisfiable() == q.getBoolean("unsat") || solution.getBitwidth()!=width)
                throw new AssertionError("Unexpected Alloy result " + q);
        }
        return result;
    }

    public static void main(String[] args) throws IOException {
        if (args.length>0 && args[0].equals("dump")) {
            dump();
            return;
        }
        var input = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        for (String row; (row=input.readLine())!=null;) System.out.println(check(new JSONObject(row)));
    }
}
