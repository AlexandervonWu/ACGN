## Integer subset occurrence

Checked Signature.lean before changing IRAgent. Pre-edit call-site analysis found
one producer (buildEGraph → attachSourceMetadata), the existing strict
EGraphNode.attachParserSignatureEvidence check, its exact-clone transfer, and
full-signature consumers in the join, domain and carrier rules. The leaf already
has the source name, type, semantic identity and exact type by this point.
ExactAlloyType.fromParser returns a module-authenticated INT for a unary Int
subset. That kind has no relation arity. For this representation only, check
the declared parser type with sameOccurrenceEvidenceAs and omit the optional
unary relation evidence. Keep rejecting malformed evidence. Leave all full
carrier consumers and the verifier unchanged. The lemma models the admitted
declaration, not the parser implementation. The symbol constructor validates
the live declaration and its name. IRAgent installs that same name and identity.

CallAuthorityTransitionsExtractor and third_call_replays.py pin the enclosing
method. Reinspect the CALL branch before updating its two fingerprints.
