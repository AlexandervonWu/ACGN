package is.fivefivefive.ACGN.visitor;

import edu.mit.csail.sdg.ast.Func;
import edu.mit.csail.sdg.parser.CompModule;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Per-visit, identity-based membership in compiled open instances. */
final class CompiledImports {
    private record Catalog(Set<Func> declarations, Map<Func, String> refinements) {
        static Catalog of(CompModule owner) {
            Set<Func> members = Collections.newSetFromMap(new IdentityHashMap<>());
            for (Func f : owner.getAllFunc()) members.add(f);
            return new Catalog(members, CallableSignatures.refinements(owner));
        }
    }

    private final Map<CompModule, Catalog> catalogs = new IdentityHashMap<>();

    private static CompModule.Open edge(CompModule owner, String alias) {
        CompModule.Open found = null;
        for (var open : owner.getOpens()) {
            if (!alias.equals(open.alias)) continue;
            if (found != null) throw wrongOwner();
            found = open;
        }
        if (found == null || found.getRealModule() == null) throw wrongOwner();
        return found;
    }

    private static IllegalStateException wrongOwner() {
        return new IllegalStateException("Imported call disagrees with its resolved module");
    }

    private static void append(StringBuilder path, String component) {
        path.append(component.length()).append(':').append(component);
    }

    /** Returns the instance-qualified member. Only a direct, unique ledger entry uses its legacy key. */
    String resolve(CompModule root, String sourceName, String file, List<String> arguments,
            Func selected, String legacyKey) {
        String[] parts = sourceName.split("/", -1);
        if (parts.length < 2) throw wrongOwner();
        CompModule owner = root;
        StringBuilder path = new StringBuilder("@import/");
        for (int i = 0; i < parts.length - 1; i++) {
            var open = edge(owner, parts[i]);
            if (i == 0 && (!file.equals(open.filename) || !arguments.equals(open.args))) throw wrongOwner();
            append(path, open.filename);
            path.append('[');
            for (String argument : open.args) append(path, argument);
            path.append("]/");
            owner = open.getRealModule();
        }
        Catalog catalog = catalogs.computeIfAbsent(owner, Catalog::of);
        if (!catalog.declarations.contains(selected)) throw wrongOwner();
        String refinement = catalog.refinements.get(selected);
        if (legacyKey != null && refinement == null && parts.length == 2) return legacyKey;
        if (refinement != null) path.append(refinement);
        return path.append(parts[parts.length - 1]).toString();
    }
}
