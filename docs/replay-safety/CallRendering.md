# Rendering calls in joins and relation endpoint tests

## Static coupling review

This review precedes the Java changes. Only the production printer,
`CanonicalBacktranslator`, needs to change. Its production caller is
`VisualizationAnalysisService.presentationFormula`. The paired and ranking
producers do not consume these strings. The source replay checker reads the
prepared digest before it asks the printer for a formula.

* **Join.** `matrixFormula` calls `rightAssociativeInfix` only for JOIN.
  The printer builds a right-associated chain and parenthesizes each
  compound. The final operand is the only exposed right operand. If its
  rendered expression ends in a closing bracket, group the expression
  before joining it. This also handles a callee hidden by a transparent
  node. Keep the original callee, qualification and every argument.
  Substituting the last element of the order would be wrong on subsets.
* **Endpoint.** `MASGVisitor.attachEndpointDefinition` admits a unary
  declaration-bound predicate. `RelationEndpointPredicate.resolve` checks
  its existential body, carrier, unique static binary field and orientation.
  `NormalForm.normalizedEndpointCall` writes the resulting identity as both
  the semantic identity and source spelling. Some whole-clause rules select
  a different orientation. A source-name lookup can therefore pick the
  wrong direction, even if the original helper still exists.
  `EGraphNode.endpointPredicate()` authenticates the original spelling
  and is unavailable after normalization. Do not broaden its authority.
* **Boundary.** Continue to call `CallMetadata.require`. Interpret only
  the reserved identity format emitted by
  `RelationEndpointPredicate.canonicalIdentity` for a normalized unary
  formula. Restrict the field to its carrier, bypass local shadowing,
  and choose a witness fresh for the rendered argument. A malformed
  reserved identity must not be treated as a valid source helper.
  This is a decoder for the trusted normalized representation. It adds no
  parser authority or certificate claims.
* **Consumers.** `TheoryAlloyAdapter` and `CanonicalDistance.callIdentity`
  read semantic metadata. Keep those consumers, the parser, normalization,
  branch guard, metadata validation, proof ledger and metric unchanged.
  No pinned compiler owner requires a change. The safety script can run
  the additional Lean files and regression program alongside the existing
  tests. A negative test should still fail with the earlier printer.

## Proof boundaries

[JoinRendering.lean](JoinRendering.lean) models dot, receiver syntax,
parentheses and bracketed arguments. Its token-level parsing law assumes
resolved names and safe atomic operands. It does not model the entire Alloy
grammar or overload resolution.

[EndpointRendering.lean](EndpointRendering.lean) proves equality of the
normalized call and the existential expansion in every environment.
It assumes that the printed carrier and field resolve to their intended
declarations and the new witness is fresh for the argument. The argument
can be empty or have multiple atoms. The same witness must work for every
member, so a nonempty relational join would be an incorrect replacement.
The proof is relative to the normalized orientation. The upstream rules
which may choose that orientation have separate obligations.

The Java checks exercise the parser, symbol resolution and bounded
formula comparisons, which are outside the two local Lean models.
