# Parser-selected callables

The baseline is v3.8.2 at d680f6a5. [Lean](CallableResolution.lean) checks
the generic model before the Java changes. Types, interpretations, argument
values, contexts and module graphs are arbitrary. A catalog consists of
declarations within fixed module instances. Slots distinguish declarations
whose formal vectors agree. They are assigned before filtering. The proofs
assume the parser's choice of declaration, its ordered actuals and its module
graph. Java's extraction, encoding, replay and Alloy's type checker require
separate testing.

## Static coupling review before changing the parser adapter

* ModelUnit builds both the initial tree and PredicateNormalizer's replacement
  tree. Its original(Predicate) feeds PredicateGraph and enables body rewrites
  only for unreplaced nullary predicates. Keep that gate. Independently retain
  the original Func for each predicate and function by wrapper identity, even
  when a new Func carries the replacement body. Detached and deserialized
  adapters have no authority. Public lists and mutable NodeMap cannot provide
  this evidence.
* ResolvedCallOrigins captures an ExprCall before the Call constructor has
  filled its arguments. Seal the ordered wrapper references after numeric cast
  restoration. Match by identity and session to detect swaps, grafts and
  cross-tree reuse. The guarantee is occurrence identity at the boundary.
  In-place edits inside an individual argument are outside this model.
  Existing original(), Boolean, binding, numeric and branch clients retain
  their contracts. The incremental space is linear in declarations and
  argument positions. No graph or serialized certificate acquires these maps.

## Static coupling review before changing local dispatch and root consumers

* MASGVisitor.indexCallableDeclarations registers the whole module before
  shouldVisitCallable. Its shared aliases used to abort on the second
  (name, kind, arity), including when neither declaration is selected.
  Compute collisions from the compiled catalog. Use ExactAlloyType's stable
  relation alternatives in formal order, length framing and an ordinal only
  within equal vectors. No traversal, source position or JVM identity in
  semantic keys. Validate each adapter against its original declaration.
* The same descriptor serves PredRootSymbol, forward RefSymbol,
  callableTargets and forestIdsByDescriptor. Resolve a local occurrence using
  the sealed ExprCall.fun and the same session and arguments. Preserve
  sourceName for the printer, legacy keys for singletons and all existing
  arity and kind checks. Name-only clients (including pair export) cannot
  disambiguate a colliding bucket. Leave findDeclaredCallable fail-closed.
  Adaptive endpoint correspondence has its own selector gate.
* IRAgent's normalized root and SourceReplay.prepare already possess the
  exact Func. Use it for forest lookup, keeping the original nullary
  source comparison. This does not change the predicates eligible for
  PredicateNormalizer, e-graph rules, the distance function, or the checker's
  satisfiability query. Exercise both tree constructors and the source driver.
  Update the call-authority source bindings after reviewing the final code.

## Static coupling review before import dispatch and origin hardening

* MASGVisitor.importedCallable currently discards nested paths and calls
  AlloyLibraryCallableLedger.require on every direct import. The 20-entry
  ledger and its independent refusal behavior are pinned by P115 and the
  CALL transition suite. Add only a membership query for the resolved tuple.
  Preserve the existing signature check and semantic name for a singleton
  listed direct import. Do not infer declaration arity from observed children.
* Authenticate every additional member with the original ExprCall, session,
  ordered arguments, label, kind, Func.count(), compiled open aliases and
  terminal owner membership by reference. Check the adapter's outer filename
  and arguments against that edge. Encode each instantiated frame separately
  from the member and use the local overload discipline inside the owner.
  Cache catalog scans per owner and visitor. The parser remains the authority
  on call visibility. Arbitrary external bodies receive no rewrite axioms.
* Existing imported keys enter CallMetadata, BoundCallEvidence and
  ClosedCallEvidence with TYPECHECKED_IMPORT. Keep the existing kind,
  occurrence and child checks and the raw source spelling. There is no change
  to the certificate format. P115 checks renamed calls, foreign parser
  objects, argument swaps and alternate library bodies. CallExtraction also
  checks the unknown-member and wrong-arity errors.
* A second read of the provisional local path found two legacy fallbacks
  for fabricated wrappers. No production client creates local definitions
  outside ModelUnit, or supplies synthetic adapter calls to MASGVisitor.
  Refuse missing authority on a parsed model, including a synthetic alias
  of a refined key. Retain old name lookup for error classification.

## Static coupling review before guarding the comparison JOIN

The imported-call run reached FastComparison.leftAssociateJoin on a nested
JOIN whose middle term has no relational arity. The only entry is copy and
its recursive rotations. ExactAlloyType.relationArity is partial for every
kind except RELATION and EMPTY_RELATION. EGraphNode.isExactRelation already
implements exactly this predicate. Retain the existing join on a missing
width, as on a width below two. For valid widths leave all four correlated
type computations and both equality tests untouched. FastChainGeometry
already guards the same read. No change to source trees, certifier or
distance weights. The entire EGraphNode class is pinned by the fifth source
bindings extractor, requiring its own reviewed anchor update. The generic
reassociate law uses independent boundary columns and arbitrary interior
payloads. guarded_sound establishes preservation under a partial arity test.

## Static coupling review before rendering nested sequence members

The compiler may name the implicit sequence module under the first imported
module using sequences. The resulting qualified name contains a reserved
word after a slash. The original qualified spelling failed all 12 probes,
and a root seq/ alias was unavailable. In CanonicalBacktranslator.callFormula
only, render this class of typechecked import as a member application.
Keep the complete identity, arguments and source name on the graph and IR.
Do not strip ordinary nested names, direct seq/ qualifiers, local names or
normalized endpoint identities. The compiler can reject or rebind a
shortened reference in a different scope. The respell theorem requires
the same compiler selection. Verify the actual declarations on reparse and
check the body differences separately. The theorem makes no assumption
that stripping qualifiers in general preserves meaning.

## Static coupling review before adding regression fixtures

The replay safety shell script compiles scripts/source-replay separately
against the producer. A new executable test there can use package-local
SourceReplayChecker and NativeOperationComparison without expanding the
public API or the release JAR. Exercise a whole visitor, a projected visitor,
both directions of local typed overloads, exact/ambiguous/foreign selectors,
duplicate nullary roots, same-length argument substitution, imported
instances and nested sequence rendering. A correct replay must keep its
original declaration and reject the wrong overload in a satisfiable scope.
Check native Fast and Certified operations on synthetic callable pairs, since
the failed modules and the earlier counted native cohort have no overlap.

## Static coupling review before strengthening the fixtures

The first test checks separation, the set of keys, the caller graph and
native replay. An implementation hashing only the order of declarations
could still pass a two-key census. Add a reverse-order parse and compare
keys of the same typed occurrence. Keep the same explicit module name.
Also exercise the partial-width guard using an integer-indexed comprehension
and an actual imported arithmetic call. Include independent parameterized
imports and a tampered first open without altering production code.

## Static coupling review before restoring cross-session inspection

AlloySourceRuleRegressionTest.checkRelationEndpointPredicates deliberately
visits a complete tree under a different CompModule. The initial patch
withheld entries from the local identity table. As a result, the test failed
before inspecting a uniquely declared local CALL. The table should describe
the visited tree. It already requires the original Func issued by ModelUnit
and an unchanged occurrence in the same tree. Keep the visitor's separate
CompModule gate on the exact graph accessor, PredicateGraph, imported
dispatch, BranchCallSafety and RelationEndpointPredicate. No evidence
crosses the module boundary. Keep refusing same-name collisions if the
visitor lacks the source module's refined catalog. In every enrolled session
model.wasParsedFrom(parserModule) is true, so the same puts and lookups
are performed. inspect_local and inspect_foreign formalize this separation.
Rerun the endpoint fixture and both positive and negative admission tests.

## Targeted comparison with v3.8.2

Replayed the original 1,886 declaration occurrences with a callable error
in the additional dataset. The cohort consists of 1,452 representative
declarations in 429 compiled modules, covering 499 file occurrences.
A repeated input contributes its original weight. A declaration affected
by an indexing error can be unrelated to the overloaded call. The 510
occurrences in the first row came from 21 modules with different ordered
formal types. Of those, 31 bodies actually contain an overloaded CALL.
Another 8 modules contain repeated nullary declarations.

| Original blocker | Resolved | Form reparsed | Direct UNSAT | Assisted | Structural | Context UNSAT | Original recursion | Blocked later |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Different formal vectors | 510 | 510 | 301 | 0 | 0 | 205 | 4 | 0 |
| Repeated nullary declaration | 128 | 128 | 128 | 0 | 0 | 0 | 0 | 0 |
| Direct import outside the fixed ledger | 1,178 | 1,167 | 998 | 21 | 10 | 138 | 0 | 11 |
| Nested qualified import | 70 | 70 | 62 | 7 | 0 | 1 | 0 | 0 |
| **Total** | **1,886** | **1,875** | **1,489** | **28** | **10** | **344** | **4** | **11** |

The independent pre-normalization check required an exact, distinct forest
ID for each requested Func on all 422 smaller modules. For the seven large
generated modules it also checked agreement with the unambiguous legacy
selector. All 62 available typed-root comparisons passed. All 12 sequence
spelling probes preserved the set of selected Func objects after reparsing.
The source comparisons found no SAT difference. Scope was 3 with signed
four-bit integers, maximum sequence 3, overflow disabled and temporal trace
length 1 through 3 where applicable. A direct result requires a satisfiable
context and an unsatisfiable difference. Unsatisfiable contexts receive
no equivalence credit. The original recursive predicates in ParamGen.als
also fail when submitted to Alloy independently of the generated formula.

The 28 assisted results comprise 12 existing checker fallbacks, 7 comparisons
of independent witnesses and 9 impossible-guard checks. The 10 structural
results cover 4 permutations of opaque calls, 2 comparisons of universally
quantified implications, 2 witnessed quantifier movements and 2 pure let
substitutions. The 26 supplemental comparisons ran separately. Their
generalized laws are checked by the local suite. The Java projections
and corpus checks are experiment evidence. These results do not imply
that Alloy answered the original queries or that every application of a
Lean theorem has a machine-verified Java front end.

* [Independent witnesses](callables/ComponentReplay.lean) retain multiplicity
  guards and compare either separate conjuncts under a bijection or a packed
  tuple of choices. All five paired cases needed a nonidentity matching.
* [Closed guards](callables/Projection.lean) use necessary conditions over
  conjunctions, existential witnesses and transparent nullary calls.
  The experiment separately checked definedness and impossibility at the
  original bounds.
* [Opaque conjunctions](callables/OpaqueAC.lean) preserve both polarity
  readings under an identical interpretation of the resolved applications.
* [Guarded universals](callables/GuardedUniversal.lean) retain dependent
  domains, recognizing a repeated membership test under the same binder.
* [Witnessed prefixes and substitution](callables/Prefix.lean) require
  inhabited universal ranges whenever existential choices exist, or exact
  substitution of the original pure term.

### Boundaries and controls

Eleven direct imports reached separate blockers. Four failed signature
evidence checks, three failed a prenex residual invariant, two had
incompatible bound-variable evidence and two exceeded the configured
4,096-element orbit budget. These failures were left visible.

Standalone witness checking verified 1,091 of 1,127 attempted occurrences.
The 36 diagnostics include 26 dependent JOIN equations, 8 inherited
binding owners, 1 duplicated CALL payload and 1 dependent ARROW type.
Another 748 emitted forms used the existing fast-only preparation path.
All 36 diagnostics had successful source comparisons. These cases were
excluded from the earlier certificate count. See the [follow-up replay](closure/README.md)
for the repairs and the new results.

Among 24,645 sibling occurrences on the smaller modules, 24,635
preparations were unchanged and 10 formerly missing forms were recovered
by the join guard. Those 10 all passed direct or assisted replay.
For the seven large modules, the run checked all 53 affected declarations
and compared 1,799 additional representative controls, including 30 fresh
direct control replays. All those controls retained their common fields.

There were zero eligible native assertion pairs in the affected modules.
As a separate regression check, 1,431 native pairs in 1,019 control files
reproduced the v3.8.2 records, excluding elapsed time. The control sample
includes the earlier native failures, the three v3.8.2 score changes and
representatives with ID divisible by 41. The new synthetic overload fixture
also required distinct certified keys and a matching native trace. The
release-wide distance and ranking studies were outside this run.

Run `bash scripts/check_replay_safety.sh` for the local laws and fixtures.
See the [CALL checks](../obligation-repair/third-five/callable-resolution-pins.md)
and [JOIN checks](../obligation-repair/fifth-five/guarded-join-pins.md)
for the reviewed source fingerprints and rejection controls.
