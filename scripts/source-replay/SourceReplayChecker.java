package is.fivefivefive.CanDis;

import java.util.ArrayList;
import java.util.List;
import java.util.LinkedHashSet;
import java.util.Objects;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.alloy4.ErrorType;
import edu.mit.csail.sdg.ast.*;
import edu.mit.csail.sdg.parser.CompModule;
import edu.mit.csail.sdg.parser.CompUtil;
import edu.mit.csail.sdg.translator.*;
import kodkod.engine.satlab.SATFactory;
import org.json.JSONArray;
import org.json.JSONObject;

/** One module per session. A query always compares a declaration with its own candidate. */
final class SourceReplayChecker {
    record Query(Func source, Expr candidate, Expr diff, JSONObject row, String kind) {}
    private final CompModule module;
    private final Expr facts;
    private Expr activeFacts;
    private final JSONObject file;
    private boolean viable;
    boolean temporal;
    final List<Query> queries = new ArrayList<>();

    SourceReplayChecker(CompModule module, JSONObject file) {
        this.module = module;
        this.file = file;
        facts = module.getAllReachableFacts();
        activeFacts = facts;
        temporal = CompUtil.isTemporalModel(module.getAllReachableSigs(), command(facts));
        for (Func f : module.getAllReachableUserDefinedFunc()) {
            if (f.getBody().hasTemporal()) {
                temporal = true;
                break;
            }
        }
    }

    private Command command(Expr expr) {
        return temporal ? new Command(false, 3, 4, 3, 1, 3, null, expr)
                        : new Command(false, 3, 4, 3, null, expr);
    }

    private int skolemDepth;

    A4Solution solve(Expr query) {
        return solve(query, skolemDepth);
    }

    A4Solution solve(Expr query, int depth) {
        Expr combined = activeFacts.and(query);
        if (temporal) combined = combined.and(ExprConstant.TRUE.after());
        if (!combined.errors.isEmpty() || combined.ambiguous)
            throw new IllegalArgumentException("Unresolved formula " + combined.errors);
        var options = new A4Options();
        if (depth > 0) options.skolemDepth = depth;
        options.noOverflow = true;
        options.solver = SATFactory.DEFAULT;
        return Objects.requireNonNull(TranslateAlloyToKodkod.execute_command(
                A4Reporter.NOP, module.getAllReachableSigs(), command(combined), options));
    }

    static String error(Throwable ex) {
        String detail = ex.getClass().getSimpleName() + ": " + ex.getMessage();
        return detail.substring(0, Math.min(800, detail.length()));
    }

    boolean checkContext() {
        file.put("temporal", temporal);
        viable = false;
        activeFacts = facts;
        skolemDepth = 0;
        try {
            A4Solution context;
            try {
                context = solve(ExprConstant.TRUE);
            } catch (ErrorType err) {
                if (!higherOrder(err)) throw err;
                file.put("contextFallback", new JSONObject().put("directError", error(err))
                        .put("law", "ReplaySafety.RelationReplay.dependentSkolem")
                        .put("skolemDepth", 8));
                try {
                    context = solve(ExprConstant.TRUE, 8);
                } catch (ErrorType deep) {
                    if (!higherOrder(deep) || temporal) throw deep;
                    Expr reduced = RelationReplay.reduce(facts);
                    if (reduced == facts) throw deep;
                    file.getJSONObject("contextFallback").put("reduction",
                            "ReplaySafety.RelationReplay.emptyWitness").put("depthError", error(deep));
                    activeFacts = reduced;
                    context = solve(ExprConstant.TRUE, 8);
                }
                skolemDepth = 8;
            }
            viable = context.satisfiable();
            file.put("context", viable ? "SAT" : "UNSAT").put("width", context.getBitwidth())
                .put("traceMin", context.getMinTrace()).put("traceMax", context.getMaxTrace());
        } catch (RuntimeException | StackOverflowError ex) {
            file.put("context", "ERROR").put("contextError", error(ex));
        }
        return viable;
    }

    static Expr difference(Func f, Expr reference, Expr candidate) {
        return bind(f, reference.iff(candidate).not());
    }

    private static Expr bind(Func f, Expr diff) {
        if (!f.decls.isEmpty()) {
            for (Decl d : f.decls) {
                if (d.disjoint != null && d.names.size() > 1)
                    diff = ExprList.makeDISJOINT(null, null, d.names).and(diff);
            }
            diff = diff.forSome(f.decls.get(0), f.decls.subList(1, f.decls.size()).toArray(Decl[]::new));
        }
        if (!diff.type().is_bool || diff.ambiguous || !diff.errors.isEmpty())
            throw new IllegalArgumentException("Invalid comparison " + diff.errors);
        return diff;
    }

    void add(Func f, Expr candidate, JSONObject row, String kind) {
        Expr diff = difference(f, f.getBody(), candidate);
        if (diff.hasTemporal() && !temporal) {
            if (file.has("context")) throw new IllegalStateException("Temporal scope changed after context check");
            temporal = true;
        }
        queries.add(new Query(f, candidate, diff, row, kind));
    }

    private static void result(Query q, A4Solution solution) {
        q.row.put(q.kind, solution.satisfiable() ? "SAT" : "UNSAT");
        if (solution.satisfiable()) {
            String witness = solution.toString();
            q.row.put(q.kind + "Witness", witness.substring(0, Math.min(16000, witness.length())));
        }
    }

    // Never intercept a satisfiable difference, a batch failure, or a different diagnostic.
    private static boolean higherOrder(Throwable t) {
        return t instanceof ErrorType err && err.msg != null
                && err.msg.contains("higher-order quantification that could not be skolemized");
    }

    private void refused(Query q, Throwable original) {
        String reason = error(original);
        q.row.put(q.kind, "ERROR").put(q.kind + "Error", reason);
        if (higherOrder(original)) {
            if (!temporal) projectUnused(q, reason);
            if (!q.row.has(q.kind + "Fallback")) retryRelations(q, reason);
            if ((!temporal || q.source.count() == 0) && "ERROR".equals(q.row.optString(q.kind)))
                retryPrefix(q, reason);
        }
        if (!"ERROR".equals(q.row.optString(q.kind)) || !OpenCallReplay.retry(this, q, original)) return;
        var proof = q.row.getJSONObject(q.kind + "OpenCall");
        if (higherOrder(original) && proof.optBoolean("transferable")
                && "UNSAT".equals(proof.optString("verdict"))) {
            q.row.put(q.kind, "UNSAT").put(q.kind + "Fallback", proof);
            q.row.remove(q.kind + "Error");
        }
    }

    private void projectUnused(Query q, String reason) {
        try {
            var projection = UnusedRelationFallback.project(q.source.getBody());
            if (projection.removed().isEmpty()) return;
            JSONArray omitted = new JSONArray();
            for (Decl d : projection.removed()) {
                omitted.put(new JSONObject().put("name", d.get().label)
                    .put("line", d.get().pos.y).put("column", d.get().pos.x)
                    .put("arity", d.expr.type().arity()));
            }
            q.row.put(q.kind + "Fallback", new JSONObject()
                .put("law", "ReplaySafety.UnusedRelation.replay_iff")
                .put("directError", reason).put("removed", omitted));
            var retry = difference(q.source, projection.formula(), q.candidate);
            result(q, solve(retry));
            q.row.remove(q.kind + "Error");
        } catch (RuntimeException | StackOverflowError retryFailure) {
            q.row.put(q.kind, "ERROR").put(q.kind + "RetryError", error(retryFailure));
        }
    }

    private void retryRelations(Query q, String reason) {
        Expr left = q.source.getBody(), right = q.candidate;
        if (temporal && (!(left.deNOP() instanceof ExprUnary u)
                || u.op != ExprUnary.Op.ALWAYS && u.op != ExprUnary.Op.EVENTUALLY)) return;
        JSONObject details = new JSONObject().put("directError", reason);
        try {
            var laws = new LinkedHashSet<String>();
            Expr a = RelationReplay.reduce(left, laws), b = RelationReplay.reduce(right, laws);
            if (a != left || b != right) {
                Expr retry = difference(q.source, a, b);
                var answer = solve(temporal ? retry.eventually() : retry);
                result(q, answer);
                q.row.put(q.kind + "Fallback", details.put("law", laws.iterator().next())
                        .put("laws", new JSONArray(laws)).put("method", "exact reduction"));
                q.row.remove(q.kind + "Error");
                return;
            }
        } catch (RuntimeException | StackOverflowError failure) {
            details.put("reductionError", error(failure));
        }
        if (temporal) return;
        try {
            Expr diff = RelationReplay.pointwise(left, right);
            if (diff == null) return;
            var answer = solve(bind(q.source, diff));
            if (answer.satisfiable()) {
                q.row.put(q.kind + "Pointwise", details.put("outcome", "INCONCLUSIVE"));
                return;
            }
            result(q, answer);
            q.row.put(q.kind + "Fallback", details.put("law", "ReplaySafety.RelationReplay.pointwise")
                    .put("method", "sufficient condition"));
            q.row.remove(q.kind + "Error");
        } catch (RuntimeException | StackOverflowError failure) {
            q.row.put(q.kind + "Pointwise", details.put("retryError", error(failure)));
        }
    }

    private void retryPrefix(Query q, String reason) {
        var proof = new JSONObject().put("directError", reason)
                .put("law", "ReplaySafety.QuantifierFamilies.liftPrefix")
                .put("method", "sufficient condition");
        try {
            Expr diff = QuantifierFamilies.difference(q.source.getBody(), q.candidate);
            if (diff == null) return;
            Expr test = bind(q.source, diff);
            if (temporal) proof.put("states", "all");
            var answer = solve(temporal ? test.eventually() : test);
            if (answer.satisfiable()) {
                q.row.put(q.kind + "Prefix", proof.put("outcome", "INCONCLUSIVE"));
                return;
            }
            result(q, answer);
            q.row.put(q.kind + "Fallback", proof);
            q.row.remove(q.kind + "Error");
        } catch (RuntimeException | StackOverflowError failure) {
            q.row.put(q.kind + "Prefix", proof.put("retryError", error(failure)));
        }
    }

    void test(List<Query> group) {
        if (group.isEmpty()) return;
        if (!viable) {
            if (!file.has("context")) throw new IllegalStateException("Check the context first");
            for (Query q : group) q.row.put(q.kind, "UNSAT".equals(file.getString("context")) ? "VACUOUS" : "ERROR");
            return;
        }
        try {
            Expr diff = group.get(0).diff;
            for (int i=1; i<group.size(); i++) diff = diff.or(group.get(i).diff);
            var answer = solve(temporal ? diff.eventually() : diff);
            if (!answer.satisfiable() || group.size()==1) {
                for (Query q : group) result(q, answer);
                return;
            }
        } catch (RuntimeException | StackOverflowError failure) {
            if (group.size()==1) {
                refused(group.get(0), failure);
                return;
            }
        }
        int mid = group.size()/2;
        test(group.subList(0, mid));
        test(group.subList(mid, group.size()));
    }
}
