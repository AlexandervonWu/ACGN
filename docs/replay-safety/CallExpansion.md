# Expanding branches that contain predicate calls

## Static coupling review

The baseline is `40c1e537`, with the v3.8.1 Java sources. The generalized
[Lean proof](Branches.lean) was checked with warnings as errors before editing Java.
The performance loss is in branch preparation. The two distance engines see the
same retained connective, and the native verifier can reproduce its positive cost.

| Java change | Dependencies inspected and limit of the change |
|---|---|
| Resolve the body at `MASGVisitor.visitCall` | The visitor already resolves kind, arity and declaration identity and attaches unary endpoint evidence. Add a separate check for local, nullary predicate occurrences. Use the sealed `ResolvedCallOrigins.original` and the original module. Public maps, rendered text, names alone and selected MASG roots cannot resolve a body. The selected roots may omit callees. Inspect resolved Alloy ASTs before lowering hides arithmetic and temporal subtrees. |
| Carry evidence on `AugmentedNode` | Restrict issuance to the visitor and bind it to the exact graph, vertex and symbol. Leave the public constructor, symbol equality, hashing, semantic keys, endpoint test and occurrence-free operator unchanged. No module-wide cache or global table. |
| Transfer at `IRAgent.attachSourceMetadata` and `EGraphNode` | Reuse the private occurrence token and the existing per-node call anchor. Graph copying, adoption, lineage transfer, reset and snapshot comparison already carry, clear or compare this anchor. Check kind, name, semantic identity, occurrence, authority, arity, arguments and Boolean type when consuming evidence. Rewritten identities and fabricated metadata must not qualify. |
| Read only at `BranchExpansion.retain` | `NormalForm.rewriteBranchConnectives`, `toNNF`, `prenexWithBoundaryAllowance` and `EGraphNode.saturateOnce` already share the guard. Keep arithmetic rejection on every operand. Temporal references in the lowered graph can conceal arithmetic, so block the new permission across such boundaries. Preserve the modular profile and pre-existing call-free paths. No change to the backtranslator, costs, replay checker, solver options or benchmark generator. |
| Tests and source bindings | Extend `BranchReplayRegressionTest`, already run by the replay-safety suite. The third extractor pins the visitor call and IR metadata methods. The fifth pins the entire graph node class. Review each changed source shape and binding with both JDK extractors and enforce the same expectations in their independent readers. |

## Proof boundary

`CallGraph.scan_total` shows that a successful finite dependency scan gives
complementary positive and negative observations in every environment. It
checks argument dependencies before equating the environments in which a
resolved body is evaluated. `abstract_calls` permits treating any subset of
certified calls as ordinary Boolean tests. `expand` applies the implication,
equivalence and conditional laws. Missing bodies and cycles cannot pass.
The model assumes the stated duality for ordinary primitives and application
semantics for resolved calls. It does not verify the parser or Java translator.

A scan concerns the resolved module at preparation time. As elsewhere in the
pipeline the module must stay fixed during preparation and replay. The outer
call has no arguments. A nested predicate can have parameters because the
scanner sees its complete original argument list, formal domains and body.
An unsupported operator, function, imported target, arithmetic, or exhausted
depth budget leaves the call opaque. An accepted call remains a call in the
prepared formula. Only its enclosing branch becomes eligible for expansion.

## Authority review before hardening

A `CallSymbol` can be copied into another graph with `AugmentedNode.setSymbol`.
Two modules can have the same label, declaration arity, and occurrence number
while their bodies differ. A flag on the symbol would survive that swap.
Keep the check on the original vertex and bind it to the visitor's graph and
symbol by object identity. `AugmentedNode` already carries transient binding
evidence for the visitor. The additional evidence is issued once per distinct
CALL vertex. No ordinary symbol, semantic key or serialized graph gains authority.
The IR occurrence token transfers the checked result alone, so a prepared call
cannot keep the parser graph alive. Regression tests swap same-spelling symbols
across modules and check both a safe and an unsafe pair of predicates.
