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

## Static coupling review before caching invariant domains

The [additional proof](PrefixOrder.lean) establishes fixed_prefix and
cached_domains for every family aligned by label and type whose domain
is a function of type. This condition is checked per traversal. Structural
equality of AlloyTerm agrees with a zero full comparison. For eligible
declarations the payload is a closed ONE of an atomic signature, so its
structure survives rename and sort.

PrefixBound.prepare is private and used by canonicalizeOnce and the
external observers. All callers supply SlotPermutationSearch assignments
of the same scoped, normalized term. scopeDeclaration gives unique bound
names. A normalized exchange block contributes every slot, including
singletons, partitioned by exact type. The immutable target label encodes
block and ordinal. No inner binder can overwrite an outer scoped name.
Labels remain unique on further passes and the declarations have matching
headers. The prior Aligned.of_partitions proof therefore applies to every
candidate of this block. This shortcut relies on the generated mapping
family and must not be used for arbitrary user-supplied maps.

Use one structural check per prepared bound. Compare to the first domain
in a uniform block. For mixed blocks compare to the first observed
domain for each exact tag. A mismatch, including after type erasure,
keeps the full position, type and domain checks. Keep recording the
incumbent, checking unique positions and supplying domains in its actual
sorted order for observers. No change to the body comparison, rejection
test, tie policy, public API or traversal. Recheck all natural decisions
and synthetic traces because this optimization bypasses repeated work.

## Static coupling review before extending the natural observer for fixed domains

The domain optimization also changes the source digest. Use an isolated
copy of the pinned nested instrumentation with the new digest, plus the
unchanged prior private checker from e955c9d24. Require the same skip bit
at every visit. For every domain shortcut require the unoptimized scan to
return zero and reproduce every domain in incumbent order. The diagnostic
scan reuses the private scratch array after the production decision. It
must restore the cached entries before continuing. There is no switch in
the production code. The full-scoring and historical row checks remain
independent of these assertions.
