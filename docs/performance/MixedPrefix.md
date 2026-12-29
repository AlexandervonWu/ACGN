# Prefix pruning across exact slot types

## Invariants checked first

Run `lean docs/performance/PrefixOrder.lean` with the pinned Lean toolchain. The
bounded workflow also checks this file. `Aligned.of_partitions` derives
type agreement from a common inventory of encoded block and ordinal pairs.
The encoding must be injective. The order of its strings need not be numeric.
`Aligned.keys` and `mixed_domains` prove that sorted declarations with those
targets compare exactly as their sequences of domains. A shared type does
not imply a shared domain. `projected_leaf` compares a renamed leaf by name
and then by tag. `OperandLoss.sound` strips one equal occurrence at a time
and proves a strict loss for every possible ordering of the operands.
`mixed_winner` combines those declaration and operand cases with first-winner
selection on any finite stream of candidates, including a capped prefix.

The model assumes the host comparator, the validity of the projected
comparisons, and that sorting is a permutation. The checks below relate
these hypotheses to Java. Lean does not check the JVM implementation.

## Static coupling review before patching SlotCanonicalizer

* Only the private PrefixBound inside canonicalizeOnce can suppress a
  construction. Its state belongs to one pass. SlottedEGraph invokes the
  enclosing canonicalizer for bounded comparison and uncapped representation.
  AlloyRewriteSystem shares sortOperands, which must stay unchanged. The
  diagnostic SlotAudit reads prepare, record, loses, domains and incumbent
  reflectively. Preserve these signatures and meanings. Keep the production
  Fast and Certified paths, native verifier and cost model untouched.
* SlotBindingBlocks normalizes independent scalar ALL/SOME declarations.
  Keep the checks for identical declaration headers, one VAR leaf and a
  closed UE/ONE(SIG) per declaration. Keep all wrapper and scope barriers.
  SlotPermutationSearch groups exact slotType strings in a TreeMap, includes
  singleton groups here and assigns distinct @group:block:ordinal names.
  The block index is fixed before iteration. Only the ordinal varies within
  its partition. Do not change mapping enumeration, cap, or visitor lifetime.
* AlloyTerm.renameVariable carries the type. AlloyTerm.compareTo compares
  head, atom, slot type, arity and then children. With the same declaration
  headers and distinct target atoms the sorted declaration order depends only
  on the target strings. The incumbent records those actual positions. Check
  total coverage by rejecting missing and duplicate positions from the fast
  path. For mixed declarations also verify the type at each assigned position
  against the incumbent before looking at domains. Uniform declarations
  already meet this check by construction. A changed type at the same label
  could otherwise outweigh any apparent domain loss.
* The commutative operand scan compares different occurrences, which can have
  different types. For mapped VAR leaves compare the projected atom first,
  then the original tag on equal atoms. Missing names, non-leaves and
  uncertain nested reorderings still require construction. Do not use the
  projected order to sort operands. It proves a loss only when every order
  loses. Ties still reach the full comparator with their provenance.
* No public API, new dependency, cache, compiler input or change of rewrite
  order is required. Check the changed compiler observations separately
  from the recorded historical assurance artifacts.

## Static coupling review before patching SlotBindingBlocksTest

Both the bounded Java suite and the slot ablation runner already execute
this test. Its package can call the existing canonicalize overload directly.
A fresh inert unary wrapper disables the outer-block bound without changing
scoping, normalization, enumeration, operand sorting or equality at a fixed
point. Removing the wrapper yields a differential oracle that constructs
every visited candidate. Use it for both capped and uncapped calls, including
mixed subset domains, repeated operands, scope barriers, free names and
multi-digit partition indices. Check a stream exceeding the cap in bounded
mode. No public switch, reflective access, or production counter is needed.
The separate v3.8.3 observer measures whether pruning actually happens.

## Static coupling review before extending the diagnostic observer

Use a separate copy of the v3.8.3 SlotAudit reader. No release artifact or
measurement class is an edit target. Its trace callback has the current
input, the exact map for this visit and the full winning term. Before
counting a rejected mixed typed candidate, ask the existing rename and
sortCommutative methods to build it and require compareTo against the
current full winner to be positive. This includes unary wrappers. The
extra call creates a new free-name table and sorts freshly allocated
children. It neither changes the mapping nor records a winner. Obtain
the mixed-cell designation from the sealed grid metadata so the check
does not depend on the new guard. Count and reconcile all checked losses
with those reported by the observer. Keep the instrumented reader out
of the timing path. The separate warm protocol calls the original public
representation builder with the unchanged set of measured inputs.

## Historical source checks

The bounded workflow audits the v3.8.3 compact against all Java files
including tests. Use the measured commit recorded in its checksummed
receipt to materialize that source inventory in a temporary directory.
Continue checking the current corpus, reclassification list, released
ledgers and paper tables. The published release and all digests remain
unchanged. With no commit history, the verifier still checks the on-disk
Java inventory against the release receipt.

The older P5-11 standalone qualification hashes resolved method bodies.
It already differs from its historical pin on v3.8.3. The archived
qualification is outside the bounded suite. Preserve that pin. The
mixed-prefix edit changes the observed census from 1,535 to 1,543
resolved symbols across the same 162 methods.
