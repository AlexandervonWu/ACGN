package is.fivefivefive.CanDis.theory;

import is.fivefivefive.CanDis.core.AlloyOperatorPolicy;
import is.fivefivefive.CanDis.core.EGraphNode.Opcode;

/** P2-02: exercise every finite operator-policy branch without inferring law authority. */
public final class PolicyRepresentationRegressionTest {
    private static int checks;

    public static void main(String[] args) {
        checkExactPolicies();
        for (SemanticProfile profile : new SemanticProfile[] {
                SemanticProfile.alloyOverflowForbidding(), SemanticProfile.alloyModular()}) {
            for (Opcode opcode : Opcode.values()) {
                for (int arity : new int[] {0, 1, 2, 3, Integer.MAX_VALUE}) {
                    for (boolean variadic : new boolean[] {false, true}) {
                        AlloyOperatorPolicy policy = AlloyOperatorPolicy.forShape(opcode, arity, variadic, profile);
                        check(policy.arityPolicy() != null && policy.siblingQuotient() != null
                                && policy.flatLicense() != null && policy.unitLicense() != null);
                        check(policy.unitLicense() == UnitLicense.ABSENT);
                        if (opcode == Opcode.CALL) {
                            check(policy.arityPolicy().equals(ArityPolicy.exact(arity)));
                            check(policy.siblingQuotient() == SiblingQuotient.ORDERED_SEQUENCE);
                            check(!policy.flatLicense().enabled());
                        }
                    }
                }
            }
        }
        reject(() -> AlloyOperatorPolicy.forShape(null, 2, false, SemanticProfile.alloyOverflowForbidding()));
        reject(() -> AlloyOperatorPolicy.forShape(Opcode.CALL, 2, false, null));
        reject(() -> AlloyOperatorPolicy.forShape(Opcode.CALL, -1, false, SemanticProfile.alloyOverflowForbidding()));
        System.out.println("PolicyRepresentationRegressionTest passed: " + checks + " checks");
    }

    private static void checkExactPolicies() {
        for (int n : new int[] {0, 1, 2, 3, 4, 32, Integer.MAX_VALUE}) {
            ArityPolicy policy = ArityPolicy.exact(n);
            ArityPolicy expected = ArityPolicy.finite(n);
            check(policy.equals(expected) && expected.equals(policy));
            check(policy.hashCode() == expected.hashCode());
            check(policy.structuralKey().equals(expected.structuralKey()));
            check(policy.toString().equals(expected.toString()));
            check(policy.minimum() == n && policy.finiteArities().size() == 1);
            for (int m : new int[] {-1, 0, 1, 2, 3, 4, n, Integer.MAX_VALUE}) {
                check(policy.admits(m) == (m == n));
                check(policy.canExtend(m) == (m >= 0 && m <= n));
            }
            try {
                policy.finiteArities().clear();
                throw new AssertionError("Mutable arity policy");
            } catch (UnsupportedOperationException expectedFailure) {
                check(ArityPolicy.exact(n).equals(expected));
            }
        }
        reject(() -> ArityPolicy.exact(-1));
        reject(() -> ArityPolicy.exact(Integer.MIN_VALUE));
    }

    private static void check(boolean value) {
        checks++;
        if (!value) throw new AssertionError("Policy coordinate mismatch");
    }

    private static void reject(Runnable action) {
        try {
            action.run();
        } catch (IllegalArgumentException | NullPointerException expected) {
            checks++;
            return;
        }
        throw new AssertionError("Invalid policy input accepted");
    }
}
