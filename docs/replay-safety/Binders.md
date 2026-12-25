# Counting quantifiers and empty carriers

Static coupling review against v3.8 at `9e7c51c8`. Line references use that base. The [Lean file](Binders.lean) models assignments as tuples, including dependent domains. It also gives empty-domain witnesses and sufficient conditions for moving guards.

## Counting and prefix order

`NormalForm.prenexWithBoundaryAllowance` (3952–4175) gives all declarations from a single quantifier one owner. `DeclarationFrame` (122–194) retains that identity and the original binding. The prefix assigns a path to each declaration. `TheoryAlloyAdapter` (2701–2737) and `CanonicalDistance` (3626–3630) both rely on the paths for counting exchange runs. Consequently a single count over two declarations can have the same paths and costs as two nested counts.

Changing paths would affect paid declaration matching, slot coordinates, replay and repair projection. Instead, when a count would immediately follow another count of the same effective kind in the prefix, `nestedCount` retains the inner count in the existing local tree. That boundary persists on later prenex passes. The test includes ONE, LONE and their negated forms. A count can lift through a connective only with both lift permissions, which Boolean siblings already lack. A single liftable tuple still contributes its original declarations to the prefix.

This choice followed a trial that retained every multi-declaration tuple locally. That trial disturbed existing flat paid costs. On a same-carrier closure fixture the two engines charged 6 and 3. `RepairProjection` (456–457, 628–636 and 841–864) coalesced adjacent local declarations of equal domain. Fast charged three more deletions for the declaration, multiplicity and carrier. Keeping the outer tuple in the prefix resolved that discrepancy without changing either cost algorithm. Both engines now charge 11 for that fixture. The release gave 0 for two inequivalent formulas.

## Backtranslation

`CanonicalBacktranslator.applyQuantifiers` (201–260) serves both root and temporal formulas. It needs two distinct decisions.

1. Which declarations belong to a single count? The read-only `QuantiVar.sharesParsedQuantifierWith` query checks a sole issued frame on both sides and compares parsed owner identity. A single declaration can also be identified by the same nonempty path.
2. Which names can share a declaration? Require matching paths for counts, and the existing cardinality, disjointness, type and carrier checks. Keep differing domains in a comma-separated declaration list under one count. Preserve order and do not export mutable proof data.

The IR diagnostic in `CanonicalDistance.eGraphFormula` (4771–4859) formerly displayed a local count's first child only. The diagnostic is used by `sourceIrTemporalFol` and can enter certificate provenance. It must show the body and every declaration. Unary multiplicity tests retain their previous display. Neither distance calculation reads the diagnostic string.

## Empty-domain guard

`NormalForm.normalize` repeatedly calls prenex. The lowerer adds domain constraints after processing the body (4085–4128). A common branch boundary (4137–4159 and 4601–4642) previously bypassed the inherited restriction at 4042. Moving a Student guard inside a universal over Project can make it vacuously true when there are no projects. The dual error can occur when moving an existential through an implication.

The common boundary can authorize crossing its own connective only when the outer lift permission is present. The witnessed-inhabitation check remains available. No changes to descriptor types, certificate format or witness construction are required.

## Executable checks

`BinderReplayRegressionTest` exercises the two printers, reparsing, both distance engines and structural keys. It checks two integer widths, typed and same-carrier counts, alpha renaming, negation and both guard directions. `FlatGroupedMultiplicityTest` independently checks native operation costs and replay. Its original 254 assertions pass unchanged.
