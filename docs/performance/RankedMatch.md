# Reusing substitution lists in ranked matching

## Lean provenance and interpretation

[RankedRules.lean](../predicate-rules/proofs/RankedRules.lean) relates the
members of each rule family to its first member under the declared premises.
The Java matcher must find a consistent substitution and check those premises.
[StructuralReuse.indexed and smallMap](StructuralReuse.lean) describe
order-preserving projections of pure lists. A matcher can also find several
answers or fail during a later lookup. [RankedMatch.lean](RankedMatch.lean)
covers that step separately. It was checked with Lean 4.35.0 before the
Java edit.

* `singleton` says that running a child once and using all of its answers
  directly gives the same result as copying them to a fresh empty list.
  A single incoming substitution can produce zero, one or many extensions.
* `forward_eq` applies this rule across any number of siblings. Stop on
  an empty list, process one survivor directly and collect multiple
  survivors in their original order. A later sibling can still reject
  the first substitution and accept a subsequent one.
* `merge_eq` and `orientations_eq` preserve ordinary order first, then the
  swapped order when present. The second order runs even if the first
  succeeded. Only after both return can an empty side be omitted. Equal
  substitutions from different branches retain their multiplicity.

The abstract state can include an ordered log of child calls. Even on a
thrown error, the proof retains the state reached before that error.
An ordinary mismatch instead returns an empty list and leaves other
orientations eligible. The proof assumes callers only observe the
contents of returned lists. Checking that no caller mutates or exposes a
reused list is a separate source-level obligation.

## Static coupling review before editing Java

At v3.8.4 the private `RankedRules.unify` is called recursively and by the
two loops in `forms` (original lines 114–141 and 203–216). The routine
receives only the loaded family patterns. A non-leaf reaches its loop
after the exact tag and arity checks. Only binary members of
`SWAPPABLE` have a second ordering. The first child of that ordering
uses index 1, then the second uses index 0.

* Both `forms` loops iterate the substitutions returned by `unify`.
  They retain the maps in bindings and never retain or modify the list.
  Neither loop may change its order. Raw patterns precede normalized
  patterns. `SideRules.ranked` calls `matches`, whose first compatible
  pair determines the family witness. `SideRules.candidates` invokes
  `RankedRules.candidates`, which deduplicates bindings in insertion order.
* Slot checks still consult the same model signature or field map and
  enforce field arity. An existing binding is read unchanged, and a new
  binding copies the map. `complete`, `hasPartition` and `matches` copy
  the substitution before guards may fill missing entries. No child
  result can be used as an append buffer. Use a fresh list when both
  orientations contribute. Keep the old gathering loop on multiple
  incoming substitutions.
* A mismatch prevents access to later siblings on that path. Retain
  the order of child reads within each surviving substitution, and
  propagate exceptions without retrying. Keep the same recursion depth.
  This argument covers ordinary control flow and lookup failures.
  JVM allocation failure and the identities of internal list objects
  are outside the model.
* [The registry check](../../scripts/predicate_rules/first/generate.py)
  compiles this class and reads `families()` to regenerate the Lean
  statements. Keep the catalog loader, normalization, premise tests,
  and generated Java and Lean files unchanged. The standalone test
  can exercise `unify` by reflection without exposing a new method.

## Focused checks

Run `lean -j1 docs/performance/RankedMatch.lean` from the repository root.
After compiling the Java sources, run
`is.fivefivefive.CanDis.augmentation.rules.RankedMatchTest` on the same
ordered classpath as the study. It checks repeated slots, zero, one and
multiple answers, nested ties, a constraint that requires the second
orientation, and both a rejected sibling and a thrown lookup. The test
observes map identity on prebound slots and checks the lookup trace and
the original input after an exception.

The test passed both on the measured v3.8.4 JAR and with only the revised
`RankedRules` compiled ahead of it. A separate differential check read
the 559 family forms in registry order, applying each raw and normalized
pattern to both spellings of that form with an empty substitution in the
template model. All 2,236 output lines (family, text and ordered list of
binding maps) agreed byte for byte. This is a matcher check before
premise validation. Full structural and corpus checks remain separate.
