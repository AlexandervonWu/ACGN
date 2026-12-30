# Prefix pruning through nested commutative operators

## Proof before integration

[PrefixOrder.Nested](PrefixOrder.lean) models structural values separately
from the candidate object carrying provenance. The generalized results
were checked with Lean 4.35.0 before changing Java. The proofs depend on
propositional extensionality only.

* The local slot key can tie for distinct structures. The full comparison
  breaks ties. `antisymm` proves antisymmetry of the resulting order.
* `ordered_sound` lifts equal prefixes and a strict decision through ordered
  children. `bag_sound` removes one occurrence at a time. A strict decision
  requires all earlier rows to rule out a smaller or unknown child and
  all remaining candidates to lose at the deciding position.
* `reordered_sound` permits any permutation for strict loss. If the scan
  instead consumes a complete bag of equal occurrences, the two canonical
  lists coincide because both are sorted under the same antisymmetric
  order. An uncertain cross-comparison may disable loss without disabling
  this independent equality proof.
* `projection_sound` composes both cases by induction on arbitrary finite
  depth. Headers include the projected name, type and arity in host order.
  `winner` composes a strict body decision with a tied declaration prefix
  and delayed initialization. The entire first winning object is preserved
  for every finite stream, including capped prefixes.

The model assumes the host structural comparator, correct projection of
headers, and that each commutative child list is sorted by the common
key with its full tie-break. Java correspondence is checked separately.

## Static coupling review before the SlotCanonicalizer patch

The only production edit site is private PrefixBound. SlotPermutationSearch
supplies a synchronous map per visit. SlottedEGraph uses the same search
for bounded comparison and uncapped representation. The shared
sortOperands is also called by AlloyRewriteSystem. Preserve it, localSlotKey,
full rename, compareTo, the 40,320 cap, the eight-pass bound, the actual
winner test and the private observer entry points and fields. No new
cache, rule, dependency, public option or graph state is needed.

AlloyTerm.compareTo orders head, atom, type, arity and children. On an
ordinary node, rename and sort preserve the first four fields, including
a differing atom. A VAR needs a mapped name. An unknown free name still
forces full scoring. Never descend through a binder or declaration.
The unchanged outer scan can use new nested decisions immediately.
An ordered body such as an implication can use the same structural
projection after a domain tie. This does not change rewrite expansion.

Use a separate occurrence mask per nested call. A word handles up to
64 operands, with a separate array for wider lists. No state may alias
the outer consumed array. A negative comparison includes uncertainty.
It permanently disables a strict loss in that frame. An exact match for
every occurrence still proves a tie. Stop on a missing match and never
prune a top-level tie. Do not compare in source order or reuse a local
key computed before inner reordering.

## Static coupling review before the SlotBindingBlocksTest patch

The existing bounded CI and ablation test scripts invoke this standalone
test. Its inert wrapper prevents entry to PrefixBound without altering the
underlying traversal or orientation. Reuse that oracle in both modes.
Exercise a swapped equality that must tie before a decisive ordered
sibling, reversed and repeated occurrences, mixed domains, unbound names,
nested local-key ties, multiple commutative heads, arities either side of
64 and multiple levels of ordered and unordered children. Use only
AlloyTerm builders. No reflection, production switch or solver changes.

## Static coupling review before generating the diagnostic classes

The existing [bounded census](mixed-prefix/natural/NaturalAudit.java)
calls the normal typed Slotted entry points. It accumulates per-thread
counters at canonicalizeOnce and checks the sum of two independent sides
against the real comparison (except for the initial-pass flag). Its
reader uses named columns. Append counters only. Preserve the first
sixteen fields, per-input thread isolation, caps, and module error checks.

The two versions differ only in PrefixBound. Compile a separate observing
copy in a temporary directory, pinned to both source digests. Rename the
previous class and expose only its nested checker within this package.
Also generate a counterfactual checker from the new version by returning
unknown at the recursive commutative call. This isolates gains requiring
recursion from gains possible using just headers and ordered bodies.
Neither helper is used to select the winner. Compare all three decisions
on the same visit before the mutable map changes. Populate incumbents
only from the real winner. Score every visit, including every rejection,
by the unmodified rename, sort and full comparison. Require each skip to
be strictly worse and require object identity with an independent
first-minimum accumulator after each visit. This checks provenance even
where structural equality would hide a changed tie. Run performance
comparisons on unmodified jars, with no diagnostic classes loaded.

The synthetic control reuses SlotAudit unchanged. Its reflective access
to prepare, record, loses, domains and the incumbent is unaffected. It
replays the same complete visit stream and reconstructs mixed skips
separately. Keep the expensive uniform synthetic traversal separate from
the exhaustive natural strict-loss audit.

## Static coupling review before the generated-workload timing driver

The existing CompareOnly driver checks original pairs with a public
comparison API. The seven generated additions are a predicate workload
without the matching pair labels. For an isolated timing control use
the two smallest of those modules by declaration count (IDs 527 and
532), fixed from the prior inventory. Parse as in NaturalAudit, adapt
each local predicate once via fromPredicate with types enabled, and time
only public SlottedEGraph.normalForm. ThreadMXBean measures the calling
thread, excluding parsing, adaptation, hashing and GC worker threads.
Use the same class file in separate JVMs with one production JAR at a
time. Check the ordered sequence of complete structural outputs including
slot type via a length-delimited digest. Never use AlloyTerm.toString as
a structural encoding. The driver belongs only to this study. It neither
imports package-private code nor changes either binary, CI or defaults.
