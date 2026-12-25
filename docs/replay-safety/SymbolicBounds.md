# Isolated retry for symbolic bounds

## Static coupling review before implementation

The source checker first runs the reachable facts in their original module.
A context error leaves every subsequent query undecided. The original
`A4Options` enables partial-instance inference. Changing that parameter does
not affect the separate experimental branch in the pinned Alloy code.

The pinned translator computes ordinary bounds before it calls
`A4Solution.addSymbolicBound` from `BoundsComputer`. The field overload
expects a Kodkod relation or a product whose right operand is a relation.
A defined field on a singleton signature can instead resolve to the product
of that signature with a union. An unsupported expression shape throws
`UnsupportedOperationException` before SAT solving. The translator wraps
this in `ErrorFatal`. Distinguish that exact cause and pair of stack frames
from other failures with the same top-level message.

`Version.experimental` also affects the lexer, parser, and subset declarations.
It is process-wide. Even a synchronized setter with a finally block in a
shared worker could affect concurrent readers. Run a separate single-request
JVM with the same classpath. Verify source bytes, module inventory and
formals, and prepare all expressions under default settings. Reproduce the
precise cause in that process before changing any option. Disable the
experimental branch only for translation and solving there. Restore it in
a finally block. No in-process retry may write the flag. Reuse the existing
checker, including its SAT backend, scope, bitwidth, sequence and overflow
settings. The initial implementation is restricted to static modules.

The CLI boundary owns input paths and checkpointing. It should attempt the
retry only on a refused context, before marking individual comparisons
uncheckable. An isolated error leaves the direct diagnostic visible. A
successful retry must record that diagnostic, the law and the new context
separately. Preserve parsing and preparation errors. Never replace a SAT
witness, a vacuous context or a previous decision. No changes are needed
to canonicalization, proof checking, ranking or backtranslation.

## Proof boundary and tests

[SymbolicBounds.lean](SymbolicBounds.lean) proves that omitting an inferred
constraint already implied by the original declarations preserves feasibility
and every comparison query. The unoptimized solver must still receive all
ordinary declarations, signature and module facts, and the identical query.
The proof does not verify the Alloy implementation. The pinned bytecode
and independent context and witness controls provide separate evidence.

Exercise a singleton signature whose defined field is a union, a true
predicate and its negation. Require a satisfiable context, an UNSAT
difference for the identical expression and a SAT witness for its negation.
Refuse a mismatched input, unrelated failure or already decided result.
