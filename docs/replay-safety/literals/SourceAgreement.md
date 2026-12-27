# Source observations for replay checks

[SourceAgreement.lean](SourceAgreement.lean) treats a source observation as an
arbitrary record. In these checks the record contains an AST shape and a
resolved-binding observation. An owner identifies either a class or a specific
method with its declaring class and signature.

* `joint_iff` characterizes when two readers can accept a common observation.
  They must agree for each owner both readers inspect.
* `scopes_iff` shows that an arbitrary family of strict readers checks every
  enrolled record, even when scopes overlap.
* `preserve_untouched` retains the record of each unaffected owner.

The proof concerns the agreement of readers. It establishes neither semantic
equivalence of source revisions nor a property of hash functions. Each change
to an enrolled source still needs review.

## Static review before updating the extractors

The Java extractors compute observations with the Java 17 compiler. Their
Python readers independently check pinned output. Neither is on the
production path. Updating a Java record alone would leave the two checks
inconsistent. The change is confined to paired record values.

| Extractor | Python reader | Changed scope and effect |
| --- | --- | --- |
| CallAuthorityTransitions | third_call_replays | `IRAgent.attachSourceMetadata` attaches identity only to a String constant. The `CONSTANT` arm of `TheoryAlloyAdapter.semanticHead` uses its exact key. Neither branch is reachable for a call head. Call arguments preserve their order and may now contain literal leaves. |
| ContainerWitnessTransitions | fourth_container_replays | The whole adapter is enrolled. The new leaf is atomic. Operator admission and the test for a matching flat operator instance are unchanged by this patch. |
| FlatContainerRecords | fifth_flat_container_replays | The same adapter is enrolled. A string key contains no whitespace and preserves distinct leaf values. No new flattening rule or container witness is introduced. |
| SourceOccurrenceBindings | fifth_source_bindings_replays | The whole adapter and `EGraphNode` are enrolled. The node guards the unary String sort, owning parser, spelling and cached identity. The new constant checks do not change declaration selection, occurrence coordinates, or call bindings. |

At `ab27f62f` the container readers still expected the adapter from
`903b7e3d`. They disagreed with the source-binding reader even on a clean
checkout. The intervening changes reuse a completed local binder only for
the same node and scope, restrict associative and join shortcuts when a
primitive column is present, and recover the parser's unary integer view.
They retain per-child construction on refusal and require separate evidence
for mixed operations. The new adapter record includes those earlier changes
and the constant branch described above.

The three whole-class readers must observe the same adapter record. No
target, rule, counterexample, rejection condition, comparison, or output
field is removed. Recheck each extractor and its rejection tests after the
update. See [StringLiterals.md](StringLiterals.md) for the leaf semantics.
