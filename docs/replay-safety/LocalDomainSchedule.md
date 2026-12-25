# One domain construction per source declaration

## Failure and coupling review before the change

Both `coursesOld/both/rFL6zsFSZX8MDmRSz_inv15.als` and
`coursesOld/both/zgCqBbicoMkPiGot3_inv15.als` contain

```alloy
all g1 : s1.(c.grades), g2 : s2.(c.grades) | ...
```

The implication around this quantifier has an ordering call. The conservative
branch guard retains it and the binder stays local. In the attempted flat
chain `s2, c, grades`, the intermediate unary operand prevents ordinary
associative flattening. The adapter records a guarded JOIN proof.

* `TheoryAlloyAdapter.Builder.buildLocalBinder` first builds each admitted
  domain whose variables come from the enclosing scope. This supplies the
  typed input ports of the binder. Separately, the traversal inside the
  local frame builds domains in declaration order for source certification.
  It used to revisit even the admitted domains.
* `buildOperand` memoizes by an invocation key including the caller context.
  The first domain might find a cache hit. For the second domain the context
  has gained `g1`, which is unused by `s2.(c.grades)`. Rebuilding in that
  larger context records a second proof for the very same path. In both
  failing inputs seven proofs cover six paths. Every original is present.
* `GuardedJoinSourceFiber.bindWithEvidence` rejects the duplicate during
  certified preparation, before a native comparison is possible. The same
  ledger feeds `RepairProjection`, `CanonicalRepairTraces` and
  `NativeOperationComparison`. Keep path uniqueness, owner and source
  matching, certificate validation and replay checks intact.
* The edit is local to one invocation of `buildLocalBinder`.
  Use the frozen source child position for identity. Variable counts can
  differ across groups. Operand equality, names, ancestry and shared typed
  ports cannot identify original occurrences. Record a bit only after the
  first construction succeeds. Skip only the repeated construction and
  always install every variable of the group afterwards. The value of
  `declared` continues to index local coordinates exclusively.
* `ambientDomainReferences` composes the invocation maps used by the builder.
  Positive admission requires resolved typed outer slots and excludes prior
  local dependencies, shadowed references, nested binders, temporal references
  and opaque calls. Closed and unsupported domains still take the prefix
  traversal. The outer frame and inner frame are not interchangeable for
  an arbitrary domain. No change is needed to Fast preparation, the overflow
  guard, binder descriptors, port interning, scoring or the checker.
  The construction trace and class-level adapter fingerprints can change.
* The focused test uses the two source files for both joint and independent
  preparation, checks proof paths and rejects injected evidence. A separate
  grouped fixture checks progress across skipped domains. Register it with
  the local safety script, which bounded CI already invokes. Keep historical
  replay controls separate.

## Stronger invariant

[LocalDomainSchedule.lean](LocalDomainSchedule.lean) checks the traversal
before the Java repair. The prior source-fiber contract assumes unique
occurrences. Here `schedule_perm` proves that splitting a traversal into
ambient construction and a masked prefix traversal preserves the complete
multiset of requested sites **and the values read at each site**. Earlier
groups enter the prefix together. `ambient_lookups` justifies early
construction even when extra slots have been introduced by the time of the
second visit.

`exact_coverage` derives global uniqueness and completeness from distinct
relative sites within each individual subtree. The phase and enclosing path
are fixed for one invocation. The key adds the source child index and a
relative path. A domain request can be represented by the empty relative
path. Body children contribute no domain sites or bound slots. Every requested
key occurs exactly once and every other key occurs zero times, even when
different declarations have equal relative sites. Slot identities and
lookup results are arbitrary types. An extension must preserve lookups of
slots outside the newly introduced group. It may change any other value.

`scoped_exact_coverage` composes the result across arbitrarily many
binder occurrences, including nested scopes, given distinct owner identities
such as phase and full source path. Each occurrence supplies its own scope.
`interpreted_schedule` preserves the multiset of results for any deterministic
interpretation of those sites and resolved operands. It places no constraint
on equality of the results. The two concrete failures belong to the Java
tests and supply no premises to these proofs.

This proves a property of the construction schedule. The correspondence of
the Java admission test to resolved slot dependencies and the validity of
individual certificates remain separate obligations. Memoization can still
reuse a construction. The theorem does not assert a fixed number of graph
nodes or one certificate per syntactic JOIN.

## Executable checks

`AmbientJoinReplayRegressionTest` exercises joint and independent preparation,
the compact ranking comparison, and native operation replay. With the
previous adapter it fails on the duplicate path. With the repaired adapter,
both students retain two typed grade domain inputs and six distinct verified
JOIN proofs. The test also checks that an injected duplicate is rejected
and that a later declaration can still read a variable from a preceding
group.

For these two submissions, the published engine scored 46. The nine earlier
repairs had already raised the Fast score to 89 before certified preparation
failed. The scheduling change restores certified preparation at 89. All ten
missing candidate comparisons now replay at 89 and the five references stay
tied for each student. The other 1,295 directed scores and ranks in the
`coursesOld/inv15` pool were unchanged. The source and emitted bodies on the
two files also agreed at scope 3 with four-bit integers and overflow forbidden
in satisfiable contexts. Those are bounded checks.

The compiler-based source guards pin complete classes. The container,
flat-container and source-binding extractors and their Python checks must
recognize the new adapter. The last pair also covers the pre-existing
`EGraphNode` and `NormalForm` edits from the branch, binder and temporal
repairs. Review the compiler-resolved deltas before updating these pairs.
