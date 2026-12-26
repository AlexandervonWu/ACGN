# Binding and CALL origins

[Origins.lean](Origins.lean) treats the root signature as a partial map keyed
by declaration identity. The proofs establish that only the original parameter
token yields its ordinal, other lookups stay on the matrix path, and any
context reading an inherited tuple sees the same parameter values even
after omission or reordering. The adapter supplies the source identities.
These laws do not certify the parser or a particular extracted graph.

The CALL diagnostic on a grouped domain had different local binder
lineages as well as different slots. A transport by name or carrier would
lose owner evidence. The fix belongs at guard formation for retained
quantified domains. Keep the duplicate-CALL check intact.

## Review before the diagnostic probe

NormalForm.normalize passes already allocated QuantiVar objects to temporal
children. Its inherited list excludes phase-local imports. TheoryAlloyAdapter
installs the root parameters before entering any phase, while
RepairProjection.OriginIndex indexes only matrix declarations.
Inspect the immutable variables by reference in an external diagnostic copy
of projectPhase, retaining the failing lookup. Check the whole group of
declared parameters and matrix owners at every phase.

A normalized declaration domain can recur in its guards. The adapter's CALL
map uses one original parser occurrence per certificate. Before the existing
recordCallOccurrence check, inspect the typed node, support, source occurrence
lineage, phase and active local descriptor frames. Do not change the check or
the verifier. The logging copy stays outside the source tree and uses the
same pinned JAR and focused corpus driver.

## Review before changing RepairProjection

The diagnostic probe found the same root QuantiVar object in a temporal
child's inherited list. It had no phase coordinate because a formal belongs
to the predicate signature. QuantiVar.equals uses a numeric identifier, so
neither list equality nor a map keyed by value is declaration authority.
Build an identity map from the root's ordered parameters after source
authentication. Only a non-root import of that exact object can reuse its
ordinal. Share the ordinary parameter construction, preserving the original
binding, type, path, alias registration, negative phase and coordinate,
empty orbit and absence of path-erasure authority. Do not charge or create
a child quantifier. If a parameter is already exposed at the same ordinal,
require identity and avoid a duplicate entry.

RepairView takes the signature from phase zero. Its Binding rejects any
parameter claiming a quantified coordinate. QuotientRepairDistance identifies
a parameter globally by its original ordinal and derives the declaration
cost from phase zero. Canonical phase reindexing leaves its negative owner
alone. Existing matrix owners and separately certified local imports must
stay in their current paths. The change is confined to the projection, with
no new verifier permission or mutable origin channel.

## Review before the regression test

TemporalParameterProjectionTest uses the existing standalone source-replay
runner and published preparation, adapter and repair-view APIs. Compile
separate Alloy modules so two roots with the same numeric identifiers
nevertheless have different declaration tokens. Check the exact objects
and role metadata through a nested temporal phase with both fixed and
quantified bindings. Check distinct same-type parameter positions, a
changed argument, and rejection of a foreign certificate source. This
test does not add an entry point to the production JAR.

## Scope of the checks

The temporal regression compares two parameter positions of the same type,
a distinct phase-owned binder and an independent parse. The focused corpus
checks cover eight predicates with inherited parameters and one with a
duplicated CALL in a quantified guard. In all nine cases the source context
was satisfiable and the bounded solver found no difference after emission.
These checks apply to those predicates and bounds. They do not establish
general parser correctness, equivalence at all scopes or native replay for
arbitrary pairs.

The CALL pin review covers the full IRAgent.attachSourceMetadata method.
Its CALL branch is unchanged. The new guard in the separate signature
branch changes the method's syntax and resolved bindings, so the Java
extractor and the Python checker must agree on its updated fingerprints.
Only the ir-metadata row changed among the 68 source records. The observed
91 CALL transitions and the validation trace remained byte-identical.
The old census, either stale fingerprint by itself, a removed integer
evidence guard and a changed CALL occurrence identifier are all rejected.
