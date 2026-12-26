# Dependent JOIN and ARROW producer evidence

The original diagnostic on 17 representative JOIN predicates (26 input
occurrences) is a disagreement between a singleton Int path and a second
path that includes the parent univ. The one ARROW predicate has a replacement
signature in the product but the old list of alternatives in its result.
The source formulas parse and the checks fail during typed construction.

[Chains.lean](Chains.lean) passed with Lean 4.35.0 and warnings as errors
before the Java work. The stack laws use one parser module with functional
parent evidence. The JOIN guard law permits arbitrary, even empty, subsets
of a carrier. It does not turn a set of integers into the full Int signature.
The cover law assumes exhaustive abstract partitions, including nested
partitions. Product laws retain whole tuples on the opposite side. The
proofs do not establish the correctness of the parser, Java implementation
or a corpus replay.

## Pre-edit coupling review for the external observation

Only NormalForm.normalizeGuardedSourceRules and EGraphNode.saturate use
NormalizedRelationType.capture and refresh. Both run before typed adaptation.
Log the prior, current and derived families at these existing boundaries in
a temporary diagnostic copy. This leaves the input graph and checks intact.
Use the diagnostic copy only to locate where a changed type first fails to
propagate. Exclude it from all subsequent test and replay classpaths.

## Pre-edit coupling review for the Int view

1. ExactAlloyType.fromParser gives primitive INT no stored columns. The
   private relationShapes operation already derives its one-column family
   using Sig.SIGINT and its parser parent path for set operations. Expose a
   read-only unary relation view on a live INT occurrence only. Reuse
   relationShapes and the existing constructor checks. Require the same
   parser module. Leave primitive type equality, serialization and the
   stored occurrence untouched. The sole proposed caller is the adapter.
2. TheoryAlloyAdapter.Builder.dependentChainInput and its recursive
   dependentTypeDagForSource are the two producers of primitive singleton
   paths. Route parser-owned INT through the same AlloyTypeBridge.dependentTypeDag
   as related columns. Keep the original source authority and stored port,
   the primitive singleton type rule, and the existing treatment of missing
   authority. Keep the set-operand checks and the refusal of mixed evidence.
   This changes evidence keys that include an authenticated primitive path.
   The type and operand order do not change. The independent chain fold,
   foreign-module and hierarchy checks, case matrices, certificate writer
   and detached verifier must remain unchanged. No edits to CALL recording.

## Pre-edit coupling review for guarded JOIN source matching

The first change removes every Int hierarchy conflict. Ten of the 17
representatives contain unary barriers and now reach the existing guarded
JOIN producer. There GuardedJoinCertificate.match compares a primitive graph
type directly to a relation DAG. This fails before it can check the entire
source tree. The additional recheck_unary law passed Lean before this edit.

GuardedJoinCertificate.create checks the original source immediately.
requireMatches repeats that check on retained and transported occurrences,
including duplication, factoring and erasure evidence. For an INT occurrence
only, reconstruct its exact parser unary evidence and require equality of
the whole DAG and live parser identity. On a leaf independently check the
INT port and primitive singleton rule. Maintain exact graph equality for
other types and retain all recursive association, lineage, commitment, step
and realization checks. The typed endpoint, rotation algorithm, traversal
order, segmentation and both certificate verifiers stay intact. No new
flattening authority follows from this representation conversion.

## Pre-edit coupling review for abstract product coordinates

The external observation confirmed that normalizeGuardedSourceRules replaces
a complete unary child union with its abstract parent. The earlier product
is derivable exactly. NormalizedRelationType.refresh rejects this child
because the parent signature is not below any single old branch.

1. Add one query to ExactAlloyType for a parser-owned unary family. Resolve
   each prior alternative to exactly one reachable primitive user signature
   within its own module. Reuse SigSymbol.parserCertifiedAbstractCover to
   check all direct extension branches, recursively. Require containment in
   the target in the opposite direction too. Keep the existing nominal
   subtype check strict everywhere else. No public type factories or graph
   keys change in this step.
2. In NormalizedRelationType.refresh, allow that query only for ARROW with a
   live full signature replacing a factor. Each other factor must retain
   its previous evidence, narrow under the existing rule or discharge its
   own cover proof. Verify the original recorded product and derive the new
   Cartesian product from all current factors in the same module. This
   justifies the update by retype_product and complete_cover even when the
   new representation has no single old supertype row. Do not relax any
   other opcode or reinterpret arbitrary grids as complete. This refresh
   serves both the initial normalization pass and saturation, before any
   chain evidence is built.

## Pre-edit coupling review for DependentChainSourceTest

Keep this regression in scripts/source-replay so it adds no application
classes. Parse an in-memory module and prepare independent predicates with
the existing visitor, canonical pipeline and certificate verifier. Assert
the precise primitive leaf rule, port type and parent path on ordinary and
unary-barrier chains. Check that a plain unary family cannot claim a foreign
module, that missing or incomplete branch coverage fails closed, and that
a subset declaration does not close a partition. Exercise both product
orientations and a nested product. No solver policy, evidence, production
dependency or enrolled corpus driver is edited by this class.

## Pre-edit coupling review for nested products

The new nested product control detected a second boundary. The direct
product now has its certified carrier, while the outer product still sees
an ARROW operand instead of a unary signature. The strengthened
complete_cover and family_equivalent proofs passed before this change.
They induct on the target row width, retaining only source rows under the
chosen head at each step. Width zero requires an actual source row.

1. Generalize the new ExactAlloyType query into a correlated family query.
   Its only production reader is still NormalizedRelationType.refresh.
   Require containment of every old tuple in the target using the existing
   module and subtype check. In the reverse direction partition old rows
   by their exact next column, using the remaining suffix under each head
   to prove an exhaustive cover for every target row. Never mix columns
   from independent rows. Each row follows one branch per column. Reject
   missing branches, mixed modules and unresolved primitive carriers.
2. NormalizedRelationType.refresh remains restricted to ARROW. In addition
   to a live primitive signature, admit a normalized ARROW factor when
   the entire correlated check succeeds. Retain both derivations.
3. Update the sole test reader for the new family query. Test an incomplete
   diagonal against a complete Cartesian grid and require the nested
   product to carry the replacement's exact type in its outermost result.

## Focused results

Using the four producer classes over the prior callable candidate, the
target-only probe prepared and reparsed all 18 representative predicates
in 11 files. It verified 1,838 shape, parent and symmetry witnesses across
those representatives. The prior 18 certificate failures account for 27
input occurrences after duplicate files are counted. Only the ARROW
example changed rendered text and IR. Two operands of the final union
exchanged positions. All predicate sizes, formal mappings and rule lists
stayed fixed. These are construction and reparse checks. Solver and
native pair verdicts require the separate integrated runs.

DependentChainSourceTest passed, as did TheoryDependentChainTest (149
checks), NativeDomainGuardReplayTest (154) and CanonicalAlloyPipelineTest
(2,045). GuardedJoinOccurrenceReplayTest reached the same hard-coded
scan-cost assertion documented under [native domain guards](../NativeDomainGuards.md).
It is excluded from the passing counts.
