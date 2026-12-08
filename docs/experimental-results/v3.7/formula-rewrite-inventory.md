# Formula, binding and integer rewrites in v3.7

This inventory describes the measured producer at `26fca8c6ce90f2090c7338e7acf9085431d1396c`. The traceability catalog contains 31 rows outside the REL family. It labels 21 CORE rows `BOTH`, three CORE rows `BASELINE`, and seven STRUCT, BIND and TEMP rows `PRODUCTION`. The catalog indexes proof and implementation families. One row can have several source matchers, and a source pass can use several rows. The production normalizer runs the quantified-clause passes before prenexing, revisits them after removing unused bindings, and also simplifies typed e-graph nodes. Lean links below establish the indicated mathematical laws. The catalog links the separate Java and test evidence for their guards. [Rule catalog][catalog] · [Production entry point][entry] · [Baseline dispatcher][baseline]

## Boolean connectives and comparisons

- **Bindings and conditionals.** `R0-CORE-003` substitutes the value of a `let` into reads of its lexical binding. A nested declaration can shadow that binding. `R0-CORE-004` turns `P implies Q` into `!P or Q`. `R0-CORE-005` expands `P iff Q` to the conjunction of the two implications. `R0-CORE-006` rewrites a formula-valued conditional to `(C and T) or (!C and E)`. Under negation the same guard selects the negated branches. The production paths check formula/operator authority before expanding a connective. [Branch and LET matchers][branch] · [Logical laws][logic] · [Formula ITE guard][ite]
- **Pushing negation.** `R0-CORE-007` negates Boolean constants and removes double negation. `R0-CORE-008` exchanges AND and OR while negating every operand. `R0-CORE-009` selects the dual of typed atoms, including equality/inequality, membership/nonmembership, `some`/`no`, and the paired integer order comparisons. A source spelling such as a negated comparison can have its own opcode. The normal-form and e-graph switches have different input vocabularies, recorded per dispatcher. [Normal-form duals][dual] · [Per-dispatch proof inventory][catalog]
- **Constants and complements.** `R0-CORE-020` drops true conjuncts and false disjuncts and collapses a conjunction containing false or a disjunction containing true. `R0-CORE-021` turns a conjunction containing both a proposition and its complement into false, and the corresponding disjunction into true. A complementary pair can have dual heads or a negated operand. The comparison checks operand identity under the invocation's slot map. It also recognizes a covered opposite branch, for example `P or Q or (!P and !Q) ≡ true` and its dual. Each term of the inner branch must have a complementary outer operand. [Boolean saturation][boolean] · [Complement comparison][complement] · [Identity laws][bool-laws] · [Complement laws][compl-laws] · [Covered-branch laws][covered]
- **Absorption and factoring.** The Boolean arm of `R0-REL-004` admits `P and (P or Q) ≡ P` and its dual in a larger container. It also factors common operands from every dual branch, for example `(P or Q) and (P or R) ≡ P or (Q and R)`. Factoring requires certified containers, a shared invocation across all branches and a nonempty remainder in each. [Matcher][lattice] · [Boolean lattice laws][lattice-laws]

## Quantification, multiplicity and scope

In the formulas below, `x:D` denotes a singleton binding over a unary range unless a multiplicity is shown. `x in R` is Alloy subset membership. When the declaration is `x:set D`, the empty relation is an admissible assignment even for an empty `D`.

- **Negation and emptiness.** `R0-CORE-011` maps `!(all x | P)` to `some x | !P`, `!(some x | P)` to `all x | !P`, and `!(no x | P)` to `some x | P`. Negated `one` and `lone` retain the original matrix and switch counting-test polarity. `R0-CORE-012` expands `no x | P` to `all x | !P`. A checked tuple case combines `all x:A | no y:B | x->y in R` into the corresponding universal negative test on the two slots. `R0-CORE-013` folds **zero admissible assignments** to true for all, no, lone and negated one, and to false for some, one and negated lone. The checker distinguishes `one none` or `some none` as a declaration range from `set none` or `lone none`. For an emptiness test directly on the relation, `no none` and `lone none` are true, `some none` and `one none` false. [Quantifier and count laws][count-laws] · [Empty-range matcher][empty] · [Tuple matcher][tuple] · [Admissible empty relation][admissible]
- **Constant bodies.** The baseline row `R0-CORE-014` folds `all x | true` to true. A false body yields false for some, one and negated lone, and true for no, lone and negated one. These cases are independent of the size of the assignment domain. [Baseline constant-body dispatch][constant-body] · [Logical cases][count-laws]
- **Moving and combining binders.** `R0-CORE-015` moves an existential across conjunction with an independent operand. `R0-CORE-016` moves a universal across disjunction with an independent operand. Both hold over an empty domain. Lifting a universal across conjunction or an existential across disjunction can require a witness that the range is inhabited. The production prenex pass checks the context, dependencies and available witnesses. Same-domain universals in conjuncts or existentials in disjuncts can reuse matching slots. A separate local matcher combines `(all x:D | Q[x]) and (all x:D | some y:E | P[x,y])` into `all x:D | some y:E | Q[x] and P[x,y]` when the shared coordinate can be aligned and the side condition is independent of the local witness. [Prenex guards][prenex] · [Slot reuse][reuse] · [Local fusion][local-fusion] · [Fusion law][fusion-law] · [Empty-domain counterexamples][guarded]
- **Declaration identity and order.** `R0-STRUCT-003` keeps declaration positions distinct when display names repeat and resolves a use to the visible binding. `R0-STRUCT-001` covers alpha renaming and a local ordering of independent homogeneous universal or existential blocks. The local matcher checks live singleton slots over nominal domains and their lexical identities. It preserves dependent scopes and declines cases including a nested JOIN in the matrix. [Declaration renaming][alpha] · [Local block recognition and ordering][local-order] · [Shadowing evidence][shadow]
- **Unused bindings.** `R0-STRUCT-002` checks the matrix and surviving declaration ranges, then removes eligible unused ordinary slots from all, some and no. For an independent body `P` and an otherwise unwitnessed required range `D`, the one-slot results are `some D implies P`, `some D and P`, and `!(some D and P)`, respectively. A live singleton sibling over the same authenticated nominal range can supply the witness. For set and lone declarations the empty assignment already supplies one. Counting, disjointness, output slots and temporal phase references have distinct uses that can prevent removal. [Matcher and slot transport][descope] · [Vacuity and multiplicity laws][unused]
- **Complex domains.** `R0-BIND-001` can move a complex range into a local membership constraint on an ambient typed binding. A universal uses implication, an existential uses conjunction, and no uses negated existence. The ambient carrier must contain the actual range at the state of quantification. For a unary join domain, a proven bound on its one surviving column can establish this premise even with an opaque selector. For example, a quantifier over an open argument, an opaque call or a next-state signature can retain its source domain locally. Callable parameters retain their declaration frame and do not add a membership condition to the body. [Guard construction][domain-java] · [Domain laws][domain-lean]
- **Membership and multiplicity.** `R0-BIND-002` eliminates a single independent membership test over a checked range. For `x:m D` it checks the result is Boolean, the declaration and operator are authenticated, `R` is independent of `x`, and operand arities agree. The admitted multiplicities are set, lone, some and one. A singleton-coordinate variant can leave the rest of a universal prefix in place. For example, `all u:User, w:u.visible | w in u.profile` projects to `all u:User | u.visible in u.profile` for the tested unary images. Other domains must be independent of the removed slot. The matcher requires plain subsets because a multiplicity-qualified target such as `A -> one B` constrains the whole candidate relation. [Elimination dispatcher][bind] · [Universal prefix matcher][prefix] · [Parsed guard, arity and snapshot controls][prefix-tests] · [Multiplicity and prefix laws][bind-laws]

| Quantifier over `x:m D` | Body `x in R` | Body `x !in R` |
| --- | --- | --- |
| all | `D in R` | false for set/lone, otherwise `no (D & R)` |
| some | true for set/lone, otherwise `some (D & R)` | `some (D - R)` |
| no | false for set/lone, otherwise `no (D & R)` | `D in R` |

## Source matchers that share catalog IDs

**Endpoint predicates.** `normalizeEndpointPredicates` recognizes aliases of a local unary predicate whose entire parsed body is `some y:D | y->x in r` (incoming) or `some y:D | x->y in r` (outgoing). The recognizer matches the actual bindings and field, requires a static primitive carrier and static field of type `D->D`, and rejects ambiguous field names. It keys calls by field, carrier, module and direction. Its `normalizeUniversalEndpoints` branch under `R0-BIND-002` additionally identifies two pairs of whole formulas. [Endpoint resolution][endpoint-resolve] · [Source dispatch and guards][endpoints] · [Endpoint laws][endpoint-laws] · [Parsed aliases and counterexamples][endpoint-tests]

- With one universal slot, forbidding every incoming endpoint and forbidding every outgoing endpoint both express `no r`. The matcher canonicalizes the call direction inside that universal.
- With two different universal slots over the same carrier, `x->y !in r or !incoming[x]` and `x->y !in r or !outgoing[y]` both forbid a length-two path. Under the edge premise, `x` already has an outgoing edge and `y` already has an incoming edge. The matcher uses this fact to remove redundant same-direction endpoint literals and keep the negative outgoing test at `y`. At a single unconstrained atom, incoming and outgoing can differ.

**Projection of membership clauses.** `projectMembershipClauses` runs on the Boolean matrix. Its branches under `R0-BIND-002` select an authenticated unary singleton slot that occurs only in the recognized membership literals. Let `F = D & F1 & ... & Fk` and let `B` be independent of that slot. The universal clause `all x:D | B or x !in F1 or ... or x !in Fk or x in T` yields `B or F in T`. Omitting the positive literal yields `B or no F`. The existential `some x:D | B and x in F1 and ... and x in Fk` yields `B and some F`, and the no variant negates that conjunction. The matcher checks the other declaration domains for reads of the slot and excludes hidden phase references and primes. The existential branch requires a matched filter. The universal branch allows at most one positive test. It can project a conjunction of membership clauses when at most one still needs its binder. [Clause dispatcher][clauses] · [Witness and conjunction projection][witness] · [Universal projection][universal] · [Pointwise laws][project-laws] · [Parsed projection and independence controls][point-tests]

For supported same-instant guards a source pass can narrow a singleton domain before membership elimination. For example, `all x:D | x in S implies x in T` tests `D & S in T`. When the parser proves `S in D`, the intersection can reduce to `S`. The existential counterpart uses conjunction with the guard. The implementation checks the recognized guard and observation shapes before choosing the narrower range. [Guarded range matcher][range-java] · [Intersection and subdomain laws][range-proof]

The same pass collapses repeated authenticated membership literals and clauses, and can orient same-domain peers when their equality and a unique negative signature guard distinguish their roles. An earlier pass removes the matching domain premise `x in D` from an implication inside `x:D` at its binding instant. These are source-shape checks in the normalizer. [Repeated literals and peer order][clauses] · [Domain-premise check][domain-premise]

## Temporal operators

- `R0-CORE-010` pushes negation through four dual pairs in both directions. Always and eventually exchange with the operand negated, as do historically and once. Until and releases exchange with both operands negated, as do since and triggered. [Temporal switch][temporal-dual] · [Trace laws][temporal-laws]
- `R0-BIND-003` admits `all x:S | always P[x] ≡ always (all x:S | P[x])` for singleton bindings over static authenticated signature domains, including supported disjoint declarations. The matcher needs an owned, unshared ALWAYS phase. A changing domain can invalidate the equation. [Matcher][phase] · [Static law and changing-domain counterexample][time-source]
- `R0-TEMP-001` identifies `after (some V)` with `some V'`, likewise for no, one and lone on a mutable signature. It also identifies `after (x in V)` with `x in V'`, including explicit negative membership, when the left operand is the direct captured variable with matching declaration and occurrence type. The checked AFTER phase contains exactly the supported observation. [Matcher][phase] · [Observation laws and snapshot counterexample][time-source]

## Integer operators and formulas on relations

- `R0-CORE-017`, `R0-CORE-018` and `R0-CORE-019` respectively cover associative flattening, permitted permutations and licensed duplicate elimination. The non-ACI cases depend on the typed operator. Integer addition and multiplication commute as binary bags under the overflow-forbidding profile. The modular profile also licenses flattening under bounded wrapping arithmetic. Both retain multiplicity, so two equal operands still count twice. An intermediate overflow can make reassociation invalid in the overflow-forbidding profile. Surface relational union of integer atoms uses set laws. Binary equality, inequality and IFF commute. `disj` also permutes arguments while retaining duplicates. [Typed operator declarations][operator] · [Width-aware AC and overflow example][integer] · [Integer versus relational addition][int-plus]
- `R0-CORE-022` handles guarded membership involving none or univ, including `none in R` and failure of `R in none` for a certified nonempty `R`. `R0-CORE-023` and `R0-CORE-024` cover the neutral and absorbing constants for union and intersection. All seven comparators check current-universe support for membership in unary univ. A fixed module universe supplies this evidence across states. On a changing universe the observer needs support for the actual value in its own state. On the two-state counterexample, all seven arms assign distance four between `A' in univ` and true. A callable declaration alone cannot establish that its actual value is nonempty. [Typed membership][membership] · [Current-universe evidence][universe] · [Mutable-universe control](verification/mutable-univ.md)
- Further REL rows have Boolean results. Examples include `some (R+S) ≡ some R or some S` and its no/and dual (`R0-REL-007`), equality and subset reflexivity under certified operand identity (`R0-REL-020`), structural subset witnesses (`R0-REL-021`), splitting union on the left or intersection on the right of subset, with the negated duals (`R0-REL-022`), subset of typed none as no (`R0-REL-023`), and `no (R-S) ≡ R in S` with the some/nonmembership dual (`R0-REL-028`). [Catalog, including each guard and proof][catalog]

## Baseline and command-scoped boundaries

`R0-CORE-001` is the baseline parser-head alias table. `R0-CORE-002` covers payload-preserving wrapper removal. The catalog labels this row BASELINE and also cites production removal of internal END nodes. The third BASELINE row is the constant-body fold `R0-CORE-014` described above. Alias cleanup and wrapper erasure do not add mathematical equations to the Boolean language. [Catalog][catalog] · [Baseline dispatcher][baseline] · [Production END cleanup][entry]

The separate `ProvenRewriteRule` catalog lists five fixed-command comparisons. `fiber` reads selected row or column counts, `difference` recognizes `#(R-S) = #R` and `no (R & S)` when a typed upper bound on the overlap is strictly below `2^bitwidth`, `role` and `mixedRole` compare guarded row selections, and `classifier` compares threshold and witness formulations of a classification. Their readers require the specific parsed command and relevant bounds, bitwidth or temporal frames. These results can yield zero **for that command**. Ordinary graph-only Fast Rewrite uses its structural rules. [Command registry][fixed] · [Command evidence and use][fixed-doc] · [Bounded difference theorem][fixed-diff]

[catalog]: ../../../docs/section3-repair-audit/rewrite-rule-traceability.tsv
[entry]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L2812-L2927
[baseline]: ../../../src/is/fivefivefive/CanDis/core/egraph/AlloyRewriteSystem.java#L211-L378
[branch]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3290-L3415
[logic]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L331-L405
[ite]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L1363-L1382
[dual]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L7111-L7162
[boolean]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L1850-L1926
[complement]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L7057-L7213
[bool-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L1147-L1162
[compl-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L3929-L3950
[lattice]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L5376-L5500
[lattice-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L2273-L2341
[count-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L622-L735
[empty]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L5168-L5186
[tuple]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3603-L3632
[admissible]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L2051-L2084
[constant-body]: ../../../src/is/fivefivefive/CanDis/core/egraph/AlloyRewriteSystem.java#L535-L566
[prenex]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3999-L4102
[reuse]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L4587-L4605
[local-fusion]: ../../../src/is/fivefivefive/CanDis/core/LocalQuantifierRules.java#L148-L207
[fusion-law]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L2141-L2171
[guarded]: ../../../docs/section3-repair-audit/formal/GuardedPrenex.lean#L13-L65
[alpha]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3031-L3060
[local-order]: ../../../src/is/fivefivefive/CanDis/core/LocalQuantifierRules.java#L39-L147
[shadow]: ../../../docs/section3-repair-audit/formal/UnusedGroupedBindings.lean#L191-L197
[descope]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3081-L3234
[unused]: ../../../docs/section3-repair-audit/formal/UnusedGroupedBindings.lean#L7-L84
[domain-java]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L5189-L5238
[domain-lean]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L1078-L1122
[bind]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L3546-L3619
[bind-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L3170-L3385
[endpoint-resolve]: ../../../src/is/fivefivefive/ACGN/alloy/RelationEndpointPredicate.java#L31-L86
[endpoints]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3418-L3533
[endpoint-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L5184-L5205
[clauses]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3537-L3672
[witness]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3675-L3768
[universal]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3861-L3915
[project-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L930-L982
[domain-premise]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L3773-L3814
[temporal-dual]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L2736-L2761
[temporal-laws]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L737-L897
[phase]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L6339-L6444
[time-source]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L4953-L4987
[operator]: ../../../src/is/fivefivefive/CanDis/theory/AlloyLawRegistry.java#L118-L186
[integer]: ../../../paper-claims/formal/TypedSlottedEGraphsPaper/ProfileRules.lean#L1128-L1174
[int-plus]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L4231-L4248
[membership]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L2005-L2084
[universe]: ../../../src/is/fivefivefive/CanDis/core/EGraphNode.java#L4602-L4684
[fixed]: ../../../src/is/fivefivefive/CanDis/ProvenRewriteRule.java#L5-L25
[fixed-doc]: ../../../docs/proven-rewrite-rules.md#L6-L56
[fixed-diff]: ../../../docs/section3-repair-audit/formal/AdaptiveDifferenceCount.lean#L23-L46
[covered]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L3822-L3854
[prefix]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L4177-L4286
[range-java]: ../../../src/is/fivefivefive/CanDis/core/NormalForm.java#L4329-L4422
[range-proof]: ../../../docs/section3-repair-audit/formal/Phase5SourceRules.lean#L4986-L5034
[endpoint-tests]: ../../../src/is/fivefivefive/CanDis/AlloySourceRuleRegressionTest.java#L385-L424
[point-tests]: ../../../src/is/fivefivefive/CanDis/AlloySourceRuleRegressionTest.java#L341-L383
[prefix-tests]: ../../../src/is/fivefivefive/CanDis/AlloySourceRuleRegressionTest.java#L480-L550
