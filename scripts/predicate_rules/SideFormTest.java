package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.util.HashSet;
import org.json.JSONObject;
import parser.ast.nodes.ModelUnit;

/** Apply one resolved positive instance of every side rule through the default API. */
public final class SideFormTest {
    public static void main(String[] args) throws Exception {
        var names = new HashSet<String>();
        var reader = new BufferedReader(new InputStreamReader(System.in,java.nio.charset.StandardCharsets.UTF_8));
        for (String line; (line=reader.readLine())!=null;) {
            var row = new JSONObject(line);
            int width = row.getInt("bitwidth");
            String scope = width==0 ? "" : " for " + row.getInt("scope") + " but " + width + " Int";
            var module = CompUtil.parseEverything_fromString(A4Reporter.NOP, row.getString("context")
                    + "\npred checkLeft { " + row.getString("source")
                    + "\n}\npred checkRight { " + row.getString("candidate")
                    + "\n}\ncheck eq { checkLeft iff checkRight }" + scope);
            var visitor = new MASGVisitor(new GlobalVariables(),module);
            visitor.visit(new ModelUnit(null,module),null);
            var a = visitor.getForest().get(visitor.getForestId("checkLeft"));
            var b = visitor.getForest().get(visitor.getForestId("checkRight"));
            var direct = Canonical.prepareTogether(a,b);
            var rules = width==0 ? direct.jointRules() :
                    CanonicalAlloyPipeline.compareSourceCommands(module,"checkLeft","checkRight").get(0).rules();
            var pair = width==0 ? new CanonicalAlloyPipeline.NormalizedPair(
                    CanonicalAlloyPipeline.prepare(a),CanonicalAlloyPipeline.prepare(b))
                    : CanonicalAlloyPipeline.normalizeForCommand(a,b,0);
            String name = row.getString("name");
            if (!names.add(name) || !rules.contains("SIDE:"+name) || !pair.sameForm()
                    || !pair.left().stableForm().equals(pair.right().stableForm()))
                throw new AssertionError(row+" via "+rules);
        }
        if (names.size()!=42) throw new AssertionError("Incomplete side-rule inventory "+names);
        System.out.println("Verified equal stable forms for all 42 side rules");
    }
}
