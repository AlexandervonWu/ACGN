# Reducing repeated work in graph construction

## Proof provenance and interpretation

The existing [immutable projection law](StructuralReuse.lean) covers pure total reads. The [stable read laws](StableReads.lean) allow an evolving consumer, provided the queried values agree. The new [construction proofs](ConstructionReuse.lean), checked with Lean 4.35.0, cover partial projections, replacement across graph scans and validation that discards its successful witness.

* `empty`, `store` and `rebuild` establish the table invariant. A newly computed entry may be saved only if its projection succeeded. Another record can overwrite the bucket, even in the same pass. Starting a pass with an empty destination forgets any rows that disappeared.
* `read_eq` and `three_inputs` give the lookup rule. A hit must identify all immutable inputs. For a stored shape equation these are the witness, owner interface and canonical shape. A miss computes the projection normally, including any failure. The witness alone, owner ID alone or graph revision alone cannot justify reuse.
* `scan_eq` allows arbitrary prechecks and a stateful consumer over all live occurrences, in order. It preserves the first failure and the successful result. The validity of a proof still depends on the proof actually supplied at this visit. No permissions, successful proof checks, leader status, dirty flags or symmetry approvals follow from an endpoint hit.
* `validate_only` applies to a consumer that discards a normalization witness. After all preceding guards have succeeded, a current interface already supplies the same output type. Normalization would return the unchanged invocation and reflexivity. Historical interfaces still require the entire derivation. A caller that needs the proof must still construct it.
* `onto_iff_size` applies to an already validated finite injection. If a target slot were missing, the image plus that slot would have more elements than the codomain. Equal cardinality therefore suffices to establish surjectivity. Raw maps must still be checked for totality, distinct images, target membership and preservation of types.

These are laws about the modeled observations. The source correspondence, including which operations are pure and what each caller observes, needs a separate review. The Lean proofs alone give no performance estimate.
