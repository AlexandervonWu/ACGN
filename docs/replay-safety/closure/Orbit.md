## Factoring the local orbit

Checked Orbit.lean before editing FastBinderOrbit. Static analysis found two
build consumers in CanonicalDistance. Both FastSetDedup and EGraphMetadata
need every selected member, including nested registrations. They can depend
on enumeration order. LocalBinderTransport.requireRenamed checks each new
copy. EGraphNode.comparisonRenameSubtree charges each copied occurrence to
the shared clone budget. JoinSeqRepairTest tests the bounded eager enumerate
helper by reflection, including negative controls at seven slots and at a
product over its limit.

Change only the input iterator to the existing dependency and cloning loop.
Choose the image of the first slot in the first class, then enumerate its
stabilizer once with the existing bounded helper. Reinsert the suffix identity
first in each block, swap the two image values and skip only the global
identity. This is the same order as the original leading swap recursion,
including for interleaved classes and Cartesian products. A fresh action
is consumed immediately. The eager table and owner limits stay at 4096.
An oversized stabilizer still fails, and all admitted members still pay
the clone and registration costs. No change to group equality, dependency
checks, certified projection, metric scoring or trace admission.

The proof assumes the eager routine enumerates its disjoint classes exactly.
It establishes soundness, completeness, uniqueness and the primary action
over arbitrary payloads and dependency predicates. Check finite enumeration
against the eager routine on its admitted domain and with controls beyond it.

## Test coupling review

After checking the proofs in Orbit.lean and Signature.lean, reviewed
JoinSeqRepairTest's reflection of the private eager enumerator. In the
external test tree compare its action order to the new iterator. Use no
new visibility or production dependencies. For an actual mutable subset
run SourceReplay.run with a temporary file and the original solver and
witness verifier, observing the emitted identities and context verdict.
The runner compiles scripts/source-replay separately from the shipped JAR.
