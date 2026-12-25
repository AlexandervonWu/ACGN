package is.fivefivefive.CanDis.core;

import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.Set;

import is.fivefivefive.CanDis.theory.SemanticProfile;

/** An explicit negative occurrence need not complement a test that can overflow. */
final class BranchExpansion {
    private BranchExpansion() { }

    static boolean retain(EGraphNode node) {
        return switch (node.getOpcode()) {
            case IMPLIES, IFF, ITE -> node.getSemanticProfile().overflowMode()
                    == SemanticProfile.OverflowMode.FORBID
                    && EGraphNode.hasBooleanFormulaType(node)
                    && mayOverflow(node, Collections.newSetFromMap(new IdentityHashMap<>()));
            default -> false;
        };
    }

    private static boolean mayOverflow(EGraphNode node, Set<EGraphNode> seen) {
        if (!seen.add(node)) return false;
        switch (node.getOpcode()) {
            // Calls are opaque. Their bodies can perform arithmetic even without Int arguments.
            case CALL, CARDINALITY, SUM, CAST2INT, CAST2SIGINT,
                    IPLUS, IMINUS, MUL, DIV, REM, SHL, SHR, SHA,
                    GT, GTE, LT, LTE, NOT_GT, NOT_GTE, NOT_LT, NOT_LTE:
                return true;
            default:
                for (var child : node.getChildren()) {
                    if (mayOverflow(child, seen)) return true;
                }
                return false;
        }
    }
}
