package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.ast.Command;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.A4Options;
import edu.mit.csail.sdg.translator.A4Solution;
import edu.mit.csail.sdg.translator.TranslateAlloyToKodkod;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.LinkedHashSet;
import kodkod.engine.satlab.SATFactory;

/** Recheck static modules with always/eventually in a temporal translation. */
public final class CheckStaticTemporal {
    static A4Solution check(String source, boolean expose) throws Exception {
        var rep = new A4Reporter();
        var mod = CompUtil.parseEverything_fromString(rep, source);
        Command cmd = null;
        for (Command c : mod.getAllCommands()) {
            if (c.check && c.label.equals("correct")) {
                if (cmd != null) throw new IllegalStateException("Multiple checks");
                cmd = c;
            }
        }
        if (cmd == null) throw new IllegalStateException("Missing original check");
        if (expose) {
            var prepared = CapabilitySoundnessCheck.prepareCommand(mod, cmd);
            if (prepared == cmd || !CompUtil.isTemporalModel(mod.getAllReachableSigs(), prepared))
                throw new IllegalStateException("Temporal mode was not exposed");
            cmd = prepared;
        }
        var options = new A4Options();
        options.solver = SATFactory.DEFAULT;
        var sol = TranslateAlloyToKodkod.execute_command(rep, mod.getAllReachableSigs(), cmd, options);
        if (sol == null || sol.satisfiable()) throw new IllegalStateException("Expected UNSAT");
        return sol;
    }

    public static void main(String[] args) throws Exception {
        var paths = Files.readAllLines(Path.of(args[0]));
        if (paths.size() != 17 || new LinkedHashSet<>(paths).size() != 17) throw new IllegalStateException("Wrong cases");
        System.out.println("path\tsha256\toriginal\ttemporal\tminSteps\tmaxSteps");
        for (String path : paths) {
            byte[] data = Files.readAllBytes(Path.of("classified-data", path));
            String source = new String(data, java.nio.charset.StandardCharsets.UTF_8);
            System.err.println("Original " + path);
            var original = check(source, false);
            System.err.println("Temporal " + path);
            var temporal = check(source, true);
            if (original.getMaxTrace() > 0 || temporal.getMinTrace() != 1 || temporal.getMaxTrace() != 10)
                throw new IllegalStateException("Wrong trace bounds " + original.getMaxTrace() + " "
                    + temporal.getMinTrace() + " " + temporal.getMaxTrace());
            System.out.println(path + "\t" + HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(data))
                + "\tUNSAT\tUNSAT\t" + temporal.getMinTrace() + "\t" + temporal.getMaxTrace());
        }
    }
}
