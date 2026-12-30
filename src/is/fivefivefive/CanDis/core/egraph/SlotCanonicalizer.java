package is.fivefivefive.CanDis.core.egraph;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Consumer;

/** Canonicalizes slot names modulo alpha-renaming and declaration-group permutations. */
final class SlotCanonicalizer {
    private static final Set<String> COMMUTATIVE_HEADS = Set.of(
            "BF/AND", "LF/AND", "BOOL/AND",
            "BF/OR", "LF/OR", "BOOL/OR",
            "BE/PLUS", "REL/PLUS", "BE/INTERSECT", "REL/INTERSECT",
            "BE/MUL", "ARITH/MUL", "BE/IPLUS", "ARITH/PLUS",
            "LE/DISJOINT", "LIST/DISJOINT", "BF/EQUALS", "BF/NOT_EQUALS", "BF/IFF");

    private SlotCanonicalizer() {
    }

    static AlloyTerm canonicalize(AlloyTerm term) {
        return canonicalize(term, false);
    }

    static AlloyTerm canonicalize(AlloyTerm term, boolean uncapped) {
        AlloyTerm current = scopeVariables(term, Collections.emptyMap(), new ScopeCounter());
        current = SlotBindingBlocks.normalize(current);
        for (int iteration = 0; uncapped || iteration < 8; iteration++) {
            AlloyTerm next = canonicalizeOnce(current, uncapped);
            if (next.equals(current)) {
                return current;
            }
            current = next;
        }
        return current;
    }

    private static AlloyTerm scopeVariables(
            AlloyTerm term,
            Map<String, String> environment,
            ScopeCounter counter) {
        if (term.isVariable()) {
            String scoped = environment.get(term.atom());
            return scoped == null ? term : term.renameVariable(scoped);
        }
        if (term.children().isEmpty()) {
            return term;
        }
        if (isBinder(term)) {
            Map<String, String> local = new HashMap<>(environment);
            List<AlloyTerm> children = new ArrayList<>(term.children().size());
            for (AlloyTerm child : term.children()) {
                if (child.head().startsWith("DECL/")) {
                    children.add(scopeDeclaration(child, local, counter));
                } else {
                    children.add(scopeVariables(child, local, counter));
                }
            }
            return term.rewrittenChildren(children);
        }
        if ("LetExpr".equals(term.head()) && term.children().size() >= 3) {
            List<AlloyTerm> children = new ArrayList<>(term.children());
            AlloyTerm variable = term.children().get(0);
            children.set(1, scopeVariables(term.children().get(1), environment, counter));
            Map<String, String> local = new HashMap<>(environment);
            if (variable.isVariable()) {
                String scoped = "@scope:" + counter.next++;
                children.set(0, variable.renameVariable(scoped));
                local.put(variable.atom(), scoped);
            }
            for (int i = 2; i < children.size(); i++) {
                children.set(i, scopeVariables(term.children().get(i), local, counter));
            }
            return term.rewrittenChildren(children);
        }
        List<AlloyTerm> children = new ArrayList<>(term.children().size());
        for (AlloyTerm child : term.children()) {
            children.add(scopeVariables(child, environment, counter));
        }
        return term.rewrittenChildren(children);
    }

    private static AlloyTerm scopeDeclaration(
            AlloyTerm declaration,
            Map<String, String> environment,
            ScopeCounter counter) {
        List<AlloyTerm> variables = new ArrayList<>();
        List<AlloyTerm> domains = new ArrayList<>();
        for (AlloyTerm child : declaration.children()) {
            if (child.isVariable()) {
                variables.add(child);
            } else {
                domains.add(scopeVariables(child, environment, counter));
            }
        }
        List<AlloyTerm> children = new ArrayList<>(declaration.children().size());
        for (AlloyTerm variable : variables) {
            String scoped = "@scope:" + counter.next++;
            children.add(variable.renameVariable(scoped));
            environment.put(variable.atom(), scoped);
        }
        children.addAll(domains);
        return declaration.rewrittenChildren(children);
    }

    private static boolean isBinder(AlloyTerm term) {
        return "PREDICATE".equals(term.head())
                || term.head().startsWith("QF/")
                || term.head().startsWith("QE/");
    }

    private static AlloyTerm canonicalizeOnce(AlloyTerm term, boolean uncapped) {
        class Selection implements Consumer<Map<String, String>> {
            AlloyTerm best;
            private PrefixBound bound;
            private boolean prepared;

            @Override
            public void accept(Map<String, String> names) {
                // A singleton stream needs no bound. Seed it with the exact
                // first winner only when a competing assignment arrives.
                if (!prepared && best != null) {
                    prepared = true;
                    bound = PrefixBound.prepare(term);
                    if (bound != null) bound.record(best);
                }
                if (bound != null && bound.loses(names)) return;
                AlloyTerm candidate = sortCommutative(rename(term, names));
                if (best == null || candidate.compareTo(best) < 0) {
                    best = candidate;
                    if (bound != null) bound.record(candidate);
                }
            }
        }
        Selection selection = new Selection();
        SlotPermutationSearch.forEachBorrowed(term, uncapped, selection);
        return selection.best == null
                ? sortCommutative(rename(term, Collections.emptyMap()))
                : selection.best;
    }

    private static AlloyTerm rename(AlloyTerm term, Map<String, String> boundNames) {
        return rename(term, boundNames, new LinkedHashMap<>());
    }

    private static AlloyTerm rename(
            AlloyTerm term,
            Map<String, String> boundNames,
            Map<String, String> freeNames) {
        if (term.isVariable()) {
            String name = boundNames.get(term.atom());
            if (name == null) {
                name = freeNames.computeIfAbsent(term.atom(), ignored -> "@free:" + freeNames.size());
            }
            return term.renameVariable(name);
        }
        if (term.children().isEmpty()) {
            return term;
        }
        List<AlloyTerm> children = new ArrayList<>(term.children().size());
        for (AlloyTerm child : term.children()) {
            children.add(rename(child, boundNames, freeNames));
        }
        if (term.head().startsWith("DECL/")) {
            int variables = 0;
            while (variables < children.size() && children.get(variables).isVariable()) {
                variables++;
            }
            if (variables > 1) {
                List<AlloyTerm> sorted = new ArrayList<>(children.subList(0, variables));
                Collections.sort(sorted);
                for (int i = 0; i < variables; i++) {
                    children.set(i, sorted.get(i));
                }
            }
        }
        if (SlotBindingBlocks.isExchangeBlock(term)) {
            // The domain travels with its renamed binding when independent declarations commute.
            children.subList(0, children.size() - 1).sort(AlloyTerm::compareTo);
        }
        return term.rewrittenChildren(children);
    }

    private static AlloyTerm sortCommutative(AlloyTerm term) {
        if (term.children().isEmpty()) {
            return term;
        }
        List<AlloyTerm> children = new ArrayList<>(term.children().size());
        for (AlloyTerm child : term.children()) {
            children.add(sortCommutative(child));
        }
        if (COMMUTATIVE_HEADS.contains(term.head()) && children.size() > 1) {
            sortOperands(children);
        }
        return term.rewrittenChildren(children);
    }

    /** Shared orientation for commutative operands in the slotted rewrite/alpha passes. */
    static void sortOperands(List<AlloyTerm> children) {
        Map<AlloyTerm, AlloyTerm> keys = new java.util.IdentityHashMap<>();
        children.sort((left, right) -> {
            int localOrder = keys.computeIfAbsent(left, SlotCanonicalizer::localSlotKey)
                    .compareTo(keys.computeIfAbsent(right, SlotCanonicalizer::localSlotKey));
            // A total tie-break keeps identical operands adjacent for ACI deduplication.
            return localOrder != 0 ? localOrder : left.compareTo(right);
        });
    }

    private static AlloyTerm localSlotKey(AlloyTerm term) {
        return localSlotKey(term, new LinkedHashMap<>());
    }

    private static AlloyTerm localSlotKey(AlloyTerm term, Map<String, String> slots) {
        if (term.isVariable()) {
            return term.renameVariable(slots.computeIfAbsent(
                    term.atom(), ignored -> "@local:" + slots.size()));
        }
        if (term.children().isEmpty()) {
            return term;
        }
        List<AlloyTerm> children = new ArrayList<>(term.children().size());
        for (AlloyTerm child : term.children()) {
            children.add(localSlotKey(child, slots));
        }
        return term.rewrittenChildren(children);
    }

    /**
     * Reject only strict losses before constructing a whole renamed tree.
     * All state is local to one traversal. The generator still visits every
     * mapping, so a cap stops at exactly the same point as exhaustive scoring.
     */
    private static final class PrefixBound {
        private final List<AlloyTerm> declarations;
        private final AlloyTerm body;
        private final boolean mixedTypes;
        private final boolean fixedDomains;
        private final Map<String, Integer> positions = new HashMap<>();
        private final AlloyTerm[] domains;
        private final boolean[] consumed;
        private AlloyTerm incumbent;

        private static AlloyTerm unwrap(AlloyTerm term) {
            while (term.children().size() == 1
                    && (term.head().equals("PREDICATE") || term.head().equals("Body"))) {
                term = term.children().get(0);
            }
            return term;
        }

        static PrefixBound prepare(AlloyTerm term) {
            AlloyTerm block = unwrap(term);
            int count = block.children().size() - 1;
            if (count < 2 || !SlotBindingBlocks.isExchangeBlock(block)) return null;
            List<AlloyTerm> declarations = block.children().subList(0, count);
            AlloyTerm first = declarations.get(0);
            String firstType = first.children().get(0).slotType();
            boolean mixed = false;
            for (AlloyTerm decl : declarations) {
                if (decl.children().size() != 2 || !decl.atom().equals(first.atom())
                        || !decl.slotType().equals(first.slotType())) return null;
                AlloyTerm var = decl.children().get(0), domain = decl.children().get(1);
                mixed |= !var.slotType().equals(firstType);
                if (!var.children().isEmpty()
                        || !domain.head().equals("UE/ONE") || domain.children().size() != 1
                        || !domain.children().get(0).head().equals("SIG")
                        || !domain.children().get(0).children().isEmpty()) return null;
            }
            return new PrefixBound(declarations, block.children().get(count), mixed);
        }

        private PrefixBound(List<AlloyTerm> declarations, AlloyTerm body, boolean mixedTypes) {
            this.declarations = declarations;
            this.body = body;
            this.mixedTypes = mixedTypes;
            fixedDomains = domainsFixedByType(declarations, mixedTypes);
            domains = new AlloyTerm[declarations.size()];
            consumed = new boolean[body.children().size()];
        }

        // The generator permutes only within exact types. A type can still
        // have different domains, especially after type erasure.
        private static boolean domainsFixedByType(List<AlloyTerm> declarations, boolean mixed) {
            if (!mixed) {
                var first = declarations.get(0).children().get(1);
                for (int i = 1; i < declarations.size(); i++) {
                    if (!first.equals(declarations.get(i).children().get(1))) return false;
                }
                return true;
            }
            Map<String, AlloyTerm> byType = new HashMap<>();
            for (var decl : declarations) {
                var parts = decl.children();
                var prior = byType.putIfAbsent(parts.get(0).slotType(), parts.get(1));
                if (prior != null && !prior.equals(parts.get(1))) return false;
            }
            return true;
        }

        void record(AlloyTerm winner) {
            incumbent = unwrap(winner);
            positions.clear();
            for (int i = 0; i < domains.length; i++) {
                String label = incumbent.children().get(i).children().get(0).atom();
                positions.put(label, i);
                if (fixedDomains) domains[i] = incumbent.children().get(i).children().get(1);
            }
        }

        private int domainOrder(Map<String, String> names) {
            // Each target belongs to one exact-type partition. Confirm that
            // correspondence before comparing just the domains in label order.
            java.util.Arrays.fill(domains, null);
            for (int i = 0; i < domains.length; i++) {
                var parts = declarations.get(i).children();
                Integer pos = positions.get(names.get(parts.get(0).atom()));
                if (pos == null || domains[pos] != null) return -1;
                if (mixedTypes && !parts.get(0).slotType().equals(
                        incumbent.children().get(pos).children().get(0).slotType())) return -1;
                domains[pos] = parts.get(1);
            }
            for (int i = 0; i < domains.length; i++) {
                int cmp = domains[i].compareTo(incumbent.children().get(i).children().get(1));
                if (cmp != 0) return cmp;
            }
            return 0;
        }

        boolean loses(Map<String, String> names) {
            if (incumbent == null || positions.size() != domains.length) return false;
            // All visits use the same scoped blocks and label inventory.
            // If a type determines its domain, every sorted prefix ties.
            if (!fixedDomains) {
                int cmp = domainOrder(names);
                if (cmp != 0) return cmp > 0;
            }
            AlloyTerm bestBody = incumbent.children().get(domains.length);
            if (!COMMUTATIVE_HEADS.contains(body.head())) return projectedOrder(body, bestBody, names) > 0;
            var best = bestBody.children();
            java.util.Arrays.fill(consumed, false);
            // Prove a loss for every possible operand order. Match equal
            // occurrences one at a time. A smaller or unknown operand stops us.
            for (int i = 0; i < best.size(); i++) {
                int match = -1;
                for (int j = 0; j < consumed.length; j++) {
                    if (consumed[j]) continue;
                    int cmp = projectedOrder(body.children().get(j), best.get(i), names);
                    if (cmp < 0) return false;
                    if (cmp == 0) match = j;
                }
                if (match < 0) return true;
                consumed[match] = true;
            }
            return false;
        }

        // Positive and zero mean proven greater and equal respectively.
        // A negative result includes uncertainty about nested reorderings.
        private static int projectedOrder(AlloyTerm term, AlloyTerm best, Map<String, String> names) {
            int head = term.head().compareTo(best.head());
            if (head != 0) return head;
            if (term.isVariable()) {
                String name = names.get(term.atom());
                if (name == null || !term.children().isEmpty() || !best.children().isEmpty()) return -1;
                // Different operands can use different partitions. Follow
                // AlloyTerm.compareTo on the renamed leaf, atom before type.
                int atom = name.compareTo(best.atom());
                return atom != 0 ? atom : term.slotType().compareTo(best.slotType());
            }
            int atom = term.atom().compareTo(best.atom());
            if (atom != 0) return atom;
            int type = term.slotType().compareTo(best.slotType());
            if (type != 0) return type;
            int arity = Integer.compare(term.children().size(), best.children().size());
            if (arity != 0) return arity;
            if (isBinder(term) || term.head().startsWith("DECL/")) return -1;
            if (COMMUTATIVE_HEADS.contains(term.head()))
                return nestedOrder(term.children(), best.children(), names);
            for (int i = 0; i < term.children().size(); i++) {
                int cmp = projectedOrder(term.children().get(i), best.children().get(i), names);
                if (cmp != 0) return cmp;
            }
            return 0;
        }

        // Equal arities. Local slot keys can put children in a different order
        // from compareTo. Prove loss for every permutation, or prove a tie by
        // matching the entire bag: both full lists use the same total sort.
        private static int nestedOrder(List<AlloyTerm> children, List<AlloyTerm> best,
                Map<String, String> names) {
            long used = 0;
            boolean[] wide = children.size() > Long.SIZE ? new boolean[children.size()] : null;
            boolean canLose = true;
            for (int i = 0; i < best.size(); i++) {
                int match = -1;
                for (int j = 0; j < children.size(); j++) {
                    if (wide == null ? (used & (1L << j)) != 0 : wide[j]) continue;
                    int cmp = projectedOrder(children.get(j), best.get(i), names);
                    if (cmp < 0) canLose = false;
                    if (cmp == 0) match = j;
                    if (!canLose && match >= 0) break;
                }
                if (match < 0) return canLose ? 1 : -1;
                if (wide == null) used |= 1L << match;
                else wide[match] = true;
            }
            return 0;
        }
    }

    private static final class ScopeCounter {
        private int next;
    }
}
