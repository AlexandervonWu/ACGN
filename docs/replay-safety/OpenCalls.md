# A sufficient condition for replay of opaque predicate calls

## Static coupling review before implementation

The direct solver expands predicate calls inside an equivalence. A predicate
that quantifies over relations can be accepted on its own yet require a
higher-order universal under negation. Independently, default Alloy settings
reject recursive calls on re-entry. Increasing the recursion limit selects a
different profile. Keep the original refusal for recursive inputs.

A retry needs only the existing checker, the two resolved expressions, the
source parameter declarations, and the direct diagnostic. Reuse the checked
context, parameter binding, solver and scope. Do not change any callee body,
module globals, preparation, printer, or core. Run only after an isolated
static refusal. The helper reports its evidence separately from the direct
status. An ordinary satisfiable difference, vacuity or previous result must
never trigger abstraction.

Resolve predicate targets by object identity, never by name. Match each
call's argument expression structure, including field owners and any nested
relation-valued functions, allowing a consistent renaming of singleton atom
variables. Use a fresh relation per argument pattern and target. Its columns
range over the values of the free atom variables in argument order, so even
a set-valued argument can be handled when determined by those atoms. For
instance, f.n can be empty when f is a single atom. The lookup key is f and
does not assume that f.n itself is a singleton. Distinct zero-argument
predicates get independent truth values via subsets of the nonempty built-in
integer domain. Reject unsupported syntax, temporal contexts, arithmetic
and malformed local declarations. Check the dependency graph of hidden
calls for recursion, including cycles that a higher-order error could mask.

## Proof and evidence

[OpenCalls.lean](OpenCalls.lean) proves that any difference under a shared
call interpretation lifts to a difference for arbitrary truth tables. It
applies to multiple targets and mutually recursive families. The theorem
does not establish AST correspondence or solver soundness. All other terms,
the surrounding context and both endpoints must be preserved. The table
quantifier lies outside the negated biconditional.

A satisfiable abstract difference is inconclusive. An UNSAT result for a
nonrecursive higher-order refusal suffices at the checked bounds. For a
recursive target it proves equivalence of open bodies for any consistent
interpretation. It neither assigns Alloy a recursion semantics nor converts
the default-profile error to a pass. Equal full operators have the same fixed
points and equal iterates from the same starting point. This statement
does not assert that a particular fixed point exists or is unique.

Test matched calls on bound atoms, fields and relation-valued expressions,
independent nullary calls, distinct argument order, altered conjunctions,
overflow-sensitive operations, an unsupported declaration and both direct
and mutual recursion. Keep negative controls for satisfiable abstract
differences and direct counterexamples.
