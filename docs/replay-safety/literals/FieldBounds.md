# Registration of parser-resolved fields

The model visitor used to inspect the syntax of each field bound a second time.
A constant or comprehension at the base of the bound could trigger a caught
exception followed by a null dereference. This happens before any predicate
is selected. Dividing a batch into single predicates therefore cannot help.

## Semantic obligations

[FieldBounds.lean](FieldBounds.lean) models a list of live declarations in
one compilation. Their index retains the first entry at each key. A field
token includes the identity of its declaring signature. The index key may
forget information and is not sufficient authority by itself.

* `indexed` proves that every reachable declaration hits an entry, even when
  keys collide. `hint_independent` proves that on such a hit the value is
  independent of any partial computation of a fallback hint. `eager_agrees`
  preserves the result of every formerly successful hint on an
  authoritative hit. These laws concern the selected value. They grant no
  authority to discard side effects that provide necessary evidence.
* `registered_iff` and `wrong_declaration` require the actual parser token.
  `complete` and `register_all` prove successful retrieval and order
  preservation when the requested declarations have unique keys in the
  reachable catalog. An owner or name ambiguity is still an error.
* `preserved` carries the actual bound and arbitrary additional constraints
  through registration. `with_carrier` permits a type upper bound to
  accompany a more precise restriction. `carrier_too_wide` shows why
  replacing the restriction with the upper bound can change admissibility.
  The model permits empty relations, multiple columns, state-dependent
  comprehensions, multiplicity constraints and arbitrary observations.

These results assume the parser and its index correctly identify the
declarations. They do not verify the Java implementation or the solver.

## Static coupling review before the producer change

1. The supported model entry point in `MASGVisitor` requires the compiled
   module. Every constructor that supplies it runs
   `indexReachableGlobalRelations` before visiting signatures. Constructors
   without a parser module already reject model traversal. The index visits
   every field of every reachable signature, computing a key from the
   simple label and `ExactAlloyType.fromParser(field.type(), parserModule)`.
   It inserts a parser-backed relation or retains an existing slot.
2. Field registration resolves the owner using the same normalized
   signature label and selects exactly one matching simple field name in
   that same reachable catalog. It repeats the same type conversion.
   The index is private, is never cleared during traversal and cannot
   miss that key. Repeated local or imported field labels on different
   primitive owners have distinct owner columns. For a key collision,
   check the live declaration with `FieldRelation.resolvesTo` before use.
   Fail closed if the slot is missing or belongs to another declaration.
3. The only live external call to the private `getSigSymbolByExpr` is in
   `visit(FieldDecl)`. Its result feeds only the unreachable unpinned
   field constructor on a map miss. Its placeholder side effect supplies
   no required metadata. Every reachable signature and every field's
   parser target and confiners were already indexed. Preserve the index,
   field occurrence lookup, exact type checks, declaration order, symbol
   graph registration and predicate selection. Remove the duplicate
   computation and the unpinned constructor path.
4. `FieldRelation.hasCurrentSignatureBounds` still examines the original
   bound and rejects unsupported evidence. A field with type Int can have
   a proper subset of Int as its actual bound. Neither that set nor a
   string singleton becomes a new rewrite premise. Keep the original
   declaration and module facts in source replay. Leave producer rewrites,
   expression traversal, certificates, native operations, scoring, parsing
   and printing unchanged by this change.

## Focused checks

`is.fivefivefive.CanDis.FieldBoundsTest` uses Alloy parsing to exercise
selection with and without predicates, arbitrary bound expressions,
generated fields, repeated names and original declaration identity. The
test builds on public visitor and parser interfaces. It adds no production
dependency or test-only branch.
