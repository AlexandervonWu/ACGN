# Further performance work on the v3.8.2 candidate

## Coupling review before editing Java

The reference is the preceding performance patch on the v3.8.2 source tree.
The additional models in StructuralReuse.lean and PrefixOrder.lean have
been checked with Lean before the associated Java edits. They prove the
stated refinements under their hypotheses. Java implements those hypotheses
through the guards below. The implementation itself is tested separately.

* StructuralKey is a public immutable value with a private constructor.
  Equality, ordering, hashing and length-prefixed serialization feed canonical
  selection, distance, and native receipts. Keep the exact hash expression,
  scalar/child order, null rejection, read-only views and defensive copies.
  Empty and singleton lists can use compact storage. Rejection on different
  hashes must fall through to full indexed structural equality on a collision.
  Only identical references permit an ordering shortcut. The indexed,
  guardedEq and identical lemmas justify these substitutions.
* TheoryKeys.type is the only type encoder in this path. A type can have
  zero, one or many children. smallMap preserves order and multiplicity in
  each case. Preserve a fresh StructuralKey for every call, including nested
  calls. StructuralKeyDag.intern has an identity shortcut before its equality
  budget is charged. Sharing key objects across calls could change the work
  recorded by NativeOperationComparison and CanonicalRepairTraces.
* GraphType and TypedSlot are final values with one private validating
  constructor each. Their inputs are immutable, including copied child lists
  and BigInteger ordinals. Store the same Objects.hash result after validation.
  The projection lemma applies to repeated lookups. No process-wide cache,
  back-reference from a type to the encoder, or change to ordering.
* ParentAssignment.isRoot is called by both renamed find and graph checks.
  The sole constructor requires child = path.start. ParentPath.isIdentity
  means an empty step list. validateAndCompose stores exactly the identity
  embedding at that start for an empty path. Use that stored value only after
  the identity guard (rootCriterion). Keep all other validation, compression,
  evidence and transition logic intact. No shortcut to acting on binder ports.
* SlotCanonicalizer.canonicalizeOnce visits SlotPermutationSearch in its
  existing order. The first winner and capped prefix matter. Inspect only a
  normalized outer exchange block under unary predicate/body wrappers.
  Require identical declaration headers, one leaf variable per declaration
  with the same slot type, and a closed, simple signature domain. Check the
  complete target bijection against the incumbent's sorted labels. By
  AlloyTerm.compareTo the remaining decision is the domain sequence, then
  the body. The same_labels and decisive lemmas cover this comparison.
  If domains tie, an unordered operand bound may reject only when every
  ordering loses. allGreater and stripMatch cover repeated operands without
  assuming the local slot keys use ordinary lexical order. Unknown projected
  names, nested reordering, and ties use the original materialization path.
  stable_winner preserves the first winning object including provenance.
  No API or change to the generator, caps, rewrites or verifier.
* Tests use package-local fixtures and existing entry points. They require
  no instrumentation in production classes. StructuralSharingTest exercises
  independent work limits and hash collisions. TheoryStateTest and
  Phase4ProducerTransitionEvidenceTest exercise root/nonroot paths. Slot
  tests cover branch barriers, subsets and declaration order.
