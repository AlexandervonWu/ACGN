## Static coupling review before updating the retained-source checks

The generalized laws in Bindings.lean, Chains.lean and the existing
SourceOccurrenceBindings.lean were checked before this tooling change.
The JDK 17 extractor rejected exactly two of its seven owners on the
new build. Inspection of both changed owners found the following.

* In NormalForm the local declaration keeps its domain. The guard-copy
  decision now checks residuals and nested CALLs. A generated read can
  also carry the exact parser integer evidence. Neither change replaces
  the retained source accessor or its immutability checks.
* TheoryAlloyAdapter supplies the same parser ancestry to unary Int
  operands and relation columns. Its source path walk, occurrence
  ownership, commitments, lexical identity checks and CALL registration
  still bind the same underlying source occurrence.

Refresh only the two owner fingerprint pairs in SourceOccurrenceBindingsExtractor
and fifth_source_bindings_replays.py. The extractor hashes the whole javac tree
and resolved references. Keep a single acceptable version of each pair.
Check the retained-source fixture against its old bytes, regenerate the
proofs, and require rejection of both stale fields and negative controls.
The fingerprints detect source drift. They do not prove Java semantics.

## Static coupling review before the primitive boundary fingerprint

After Frontier.lean passed, rechecked the original extractor against the
frozen second build. The NormalForm pair was unchanged. The only further
drift was TheoryAlloyAdapter, where ordinary typed construction now retains
primitive boundaries. Dependent source bindings are still recorded only
for the optional constructions actually made. Ordinary binary nodes bind
their own children as before. Refresh this owner alone in the same two
checks. Retain the exact seven owners and all source and proof controls.
