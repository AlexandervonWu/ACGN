# Reusing slot assignments during canonicalization

## Proof before integration

[SlotReuse.lean](SlotReuse.lean) treats an environment as pointwise lookup.
An update preserves every untouched key. The last write to a key eliminates
dependence on its incoming value. Therefore applying a new suffix to the
previous leaf agrees with replaying that leaf's common prefix and the new
suffix from scratch whenever the new suffix covers the old suffix.
`advance` derives coverage from fixed source columns in the changed block
and every inner block. No assumption about target encoding, type count,
or absence of shadowing is necessary.

`initial` includes an empty first assignment. `stream` preserves the whole
state of any synchronous fold on every finite prefix. This includes
retained labels, the first best object and its provenance, rejection
counts and the 40,320 cap. The theorem concerns values observed during
the callback. A client that retains the mutable backing map itself would
violate its assumptions. Java supplies the fixed column order and the
unchanged prefix before each pivot. The proof was checked before the
Java edits with Lean 4.35.0. The only axioms reported were propositional
extensionality and quotient soundness.

## Static coupling review before editing SlotPermutationSearch

The class is package-private. The existing forEach has one production
caller in SlotCanonicalizer, two test classes, and the external grid
observer. SlotPermutationSearchTest.verifyBlockOrder retains the map
objects with visits::add and checks them after traversal. Preserve that
entry point with independent immutable snapshots and keep all existing
callers on it during this patch. Add a separate package-private
forEachBorrowed entry point with a read-only view valid for one callback.
The workspace must be local to the traversal and inaccessible to other
calls, including reentrant calls.

The private nextPermutation has one call site in visit. The pivot search,
swap, suffix reversal, cap test and visitation order need no change.
Returning the pivot instead of a success flag exposes the first index
that can change. The swap and all reversed indices lie at or after the
pivot. A fresh inner level starts at index zero and fills every key.
Block.names is fixed by List.copyOf on a LinkedHashSet and the target
labels are immutable strings. A return across several levels therefore
refreshes all keys of the old suffix before the next leaf is observed.
The snapshot path must fill every index in each new map. There are no
changes to block collection, eligibility, label naming, limits, shared
rewrite operations or persistent state.

## Static coupling review before editing SlotCanonicalizer

Only canonicalizeOnce passes a visitor to the search. Selection.accept
reads names through PrefixBound.loses (including projectedOrder), then
through rename if needed. Both use get on string keys. Recursive rename
uses an independent map for free names. The immutable term stores label
strings. PrefixBound.record stores an immutable winner and rebuilds a
private label index. Neither retains an assignment, view, entry, iterator
or deferred computation. No consumer uses map iteration order. Switch
this one invocation for both bounded comparison and uncapped representation.
The prefix checker, domain array, sort, selection logic and search observer
entry points stay unchanged.

## Static coupling review before editing SlotPermutationSearchTest

The two existing snapshot collectors remain untouched. The standalone
main can compare copied borrowed assignments against retained snapshots
in exact order, including the last capped assignment. Use the existing
declaration builder, a product with shadowed names and a reentrant
callback. Assert that mutation is rejected. No producer dependency on
test code, reflection or timing thresholds is required.

## Static coupling review before adapting the grid observer

The historical SlotAudit trace path independently walks a scoped term,
using reflection for the unchanged PrefixBound, rename and sort methods.
It calls loses and consumes names synchronously without saving the map.
Use the borrowed API for the new trace. Leave the two baseline observers
and all warm timing paths untouched. Check the complete trace against the
previous snapshot trace, including rejection totals and winner counts.
The production artifact never loads the trace observer during measurement.

## Static coupling review before adapting the natural observer

The [prior observer](nested-prefix/instrument.py) pins the whole
SlotCanonicalizer source and scores every visit. Validate that replacing
only the production traversal call with its historical spelling gives
the exact prior source bytes. Leave the instrumented selection, reference
checkers and full scoring unchanged. All reads are synchronous. Use the
same census, matched historical traversal counts and module inventory.
Check each complete row against the nested study separately, since the
older comparison against the pre-nested baseline deliberately removes
some new columns. Neither diagnostic class belongs in the timed JARs.
