# Replay repairs on the v3.8 codebase

These are source changes based on tag `v3.8` at `9e7c51c8`. Rebuild prepared forms from source when testing them. The original v3.8 JAR, study ledgers, input models and command bounds remain unchanged. The source replay below covers the frozen full v3.8 cohort. See the [matched study comparison](Comparison.md) for changes to scores and rankings. The focused comparisons identify their own smaller selections.

The [full additional-data audit](Additional.md) reports all 74,319 paths, including invalid inputs, vacuous checks, declarations with no candidate and all 94,385 eligible native pair occurrences.

The [field and String follow-up](literals/README.md) describes the 63 newly supported declarations, their typed certificates and the separate treatment of unsatisfiable contexts.

## Where the changes belong

Each note records the static review of callers, shared data, proof assumptions and downstream consumers performed before the corresponding changes. The Lean files establish local laws and counterexamples. The Java tests exercise their implementation separately.

| Concern | Coupling review | Checked laws | Earliest affected stage |
|---|---|---|---|
| Callable overloads and module paths | [Callable resolution](CallableResolution.md) | [Lean](CallableResolution.lean) | Declaration and occurrence binding in the graph visitor |
| Post-resolution forms and certificates | [Follow-up replay](closure/README.md) | [Primitive boundaries](closure/Frontier.lean), [orbits](closure/Orbit.lean), [domains](closure/Bindings.lean), [types](closure/Chains.lean), [signatures](closure/Signature.lean), [origins](closure/Origins.lean) | Source metadata, local guards, typed chains and temporal projection |
| Boolean literals, arrow multiplicities, field selection | [Atoms](Atoms.md) | [Lean](Atoms.lean) | Boolean decoding affects raw labels and graphs. Products and fields change emitted Alloy only. |
| Grouped counts and empty quantifier domains | [Binders](Binders.md) | [Lean](Binders.lean) | Prenex conversion, plus preservation of declaration and count boundaries in the printer |
| Overflow-sensitive branches | [Branches](Branches.md) | [Lean](Branches.lean) | Branch expansion, negation normal form, prenex conversion and live saturation |
| Explicit sum, casts and integer operations | [Numeric](Numeric.md) | [Lean](Numeric.lean) | Sum recovery precedes binding snapshots. Integer operation spelling changes emitted Alloy. |
| Temporal polarity, unused children and true operands | [Temporal](Temporal.md) | [Lean](Temporal.lean) | Shared negation affects both matrices. The remaining changes affect the printer. |
| Local declaration domains | [Construction and proof accounting](LocalDomainSchedule.md) | [Lean](LocalDomainSchedule.lean) | Certified operand preparation and original JOIN proof paths |
| Grouping join operands and expanding endpoint calls | [Call rendering](CallRendering.md) | [Join syntax](JoinRendering.lean), [endpoint semantics](EndpointRendering.lean) | Emitted Alloy only |
| Unused universal relation declarations | [Source checker](SourceReplay.md) | [Lean](UnusedRelation.lean) | Retry of a refused solver query only |
| Guard types and operand positions | [Native guard production](NativeDomainGuards.md) | [Lean](NativeDomainGuards.lean) | Shared typed guard creation and local guard ordering before certification |
| Explicit unary SET domains | [Unary multiplicity](UnarySet.md) | [Lean](UnarySet.lean) | Emitted Alloy only |
| Relation carriers, empty relations, applications and guarded sums | [Printer domains](PrinterDomains.md) | [Lean](PrinterDomains.lean) | Emitted Alloy only |
| Quantified relations and reachable facts | [Quantified replay](RelationReplay.md) | [Lean](RelationReplay.lean) | Retry of a refused comparison or context |
| Grouped, nested and temporal assignments | [Quantifier review](RelationReplay.md) | [Lean](QuantifierFamilies.lean) | Checker retries, including retained disjointness and all-state comparisons |
| Calls to higher-order predicates | [Call abstraction](OpenCalls.md) | [Lean](OpenCalls.lean) | Sufficient comparison after a direct refusal |
| Defined fields in symbolic bounds | [Isolated solver retry](SymbolicBounds.md) | [Lean](SymbolicBounds.lean) | Retry of a failed static context in a child JVM |

Distance costs, native ledger formats, semantic bounds and certificate verification conditions are unchanged. The [source checker](SourceReplay.md) records changes to solver encoding on retries. The adapter can change raw AST fingerprints and pair selection. Existing published comparisons below retain their original IDs, oracle and eligible references. The [call expansion guard](CallExpansion.md) accepts a local nullary predicate only after checking its resolved dependencies. A separate temporal REF in the surrounding branch prevents this permission because it can hide arithmetic.

The additional dataset also required checks on models whose direct translation exceeded the available heap or expanded a large product of assignments. The following laws support independent solver checks. They are outside the production rewrite engine and the normal checker retry path.

| Obligation | Checked laws |
|---|---|
| Compare nested universal blocks, conjunctions of clauses with different arities, or a reordered disjunction by its branches | [Composition](ReplayComposition.lean) |
| Validate a complete model witness, or transfer a negative result from weaker facts and arbitrary consistent call interpretations | [Context transfer](ContextTransfer.lean) |
| Replace membership of a product with a singleton prefix by successive joins | [Singleton prefixes](SingletonPrefix.lean) |

## Run the focused checks

From the repository root with the pinned libraries, Java 17 and the repository Lean toolchain available, run

```sh
./scripts/check_replay_safety.sh
```

This checks 36 Lean files with warnings treated as errors, builds the Java sources in a temporary directory and runs 24 regression programs. Bounded CI reuses its own compiled classes. The tests include negative controls with counterexamples. They do not prove Java refinement or establish unbounded equivalence of arbitrary Alloy models.

## Full v3.8 source replay after the call rendering repair

This comparison isolates the printer change against the preceding ten repairs on 66,080 files. Each mode covers the student and oracle declarations, including 4,482 files excluded from scoring as raw-equal pairs. All source contexts were satisfiable. Alloy checked each emitted body against its own source under reachable facts at scope 3, four-bit integers, maximum sequence 3, overflow forbidden and one to three states for temporal queries.

| Preparation | Join calls recovered | Endpoint calls recovered | Passed after | Regressions |
|---|---:|---:|---:|---:|
| Joint | 603 | 26 | 132,160 / 132,160 | 0 |
| Independent | 637 | 26 | 132,160 / 132,160 | 0 |

Each count is a predicate occurrence. A predicate can contain several calls. The two modes overlap, with 128,400 independent occurrences reusing the joint check for identical text and formal bindings. Only previously failing text changed. All structural digests and parameter mappings were preserved. Native replay matched on the 600 affected files across both modes. The paired structural and command keys and distances were unchanged. The ranking experiment was outside this follow-up.

The additional-data selection below was also replayed after the printer change. It reproduced every emitted body, the same single solver refusal and all 3,007 passing controls.

## Focused additional-data checks before the solver fallback

The following measurements precede the local domain scheduling and call rendering repairs. The [local domain report](LocalDomainSchedule.md) records that follow-up separately.

File–predicate occurrences include duplicate files. The selected cases represent 23,663 distinct declarations in 12,971 input files. Each selected source hash was checked. For each body, Alloy searched for a difference under reachable model facts with the source formal parameters rebound to the emitted names. The bound was scope 3, four-bit integers, maximum sequence 3, overflow forbidden and 1–3 states for temporal queries. Each context was satisfiable.

| Prior failure | Occurrences | Reparsed | No bounded difference | Unresolved |
|---|---:|---:|---:|---:|
| Emitted product lost multiplicity | 16,468 | 16,468 | 16,468 | 0 |
| Empty predicate became false | 15,668 | 15,668 | 15,668 | 0 |
| Ambiguous projects field | 6,837 | 6,837 | 6,836 | 1 |
| Other semantic disagreements | 67 | 67 | 67 | 0 |
| **Total** | **39,040** | **39,040** | **39,039** | **1** |

The remaining case is `courses_v2/type/2pGPvsQSD7ixzHLtT_inv15.als`, predicate `inv15`, representative 23186. Alloy accepted the printed expression but could not skolemize the higher-order quantification for the comparison. The [source checker](SourceReplay.md) now records that refusal and obtains UNSAT after removing the unused binary declarations `e1` and `e2` on the source side. All 39,040 selected occurrences therefore have a bounded pass when the retry is included.

The 67 disagreements represent 54 distinct declarations. All passed separate checks at six bits with overflow forbidden and four bits with modular arithmetic. The regenerated forms also passed 1,569 witness checks over shape, parent and symmetry evidence. The 18 counting controls all had distinct keys and equal positive distances across engines when compared with their opposite grouping. Native replay matched for all 13 distinct controls.

A separate deterministic sample of 3,007 previously passing declarations had no new disagreement at the four-bit bound. This sample used bodies of up to 1,000 characters from files of at most 30,000 bytes, excluding source containing `univ`. It included 600 each from temporal, counting, branch, product and general syntax buckets, plus all seven remaining numeric matches. It does not measure the full-corpus regression rate.

## Release comparison

Both engines recomputed both endpoints on each matched pair. Rankings used the original eligible reference IDs with freshly prepared endpoints. These counts compare the final combined changes with the release. They differ from the early trial that kept all multi-declaration counts local, which changed paid declaration costs. See [the binder decision](Binders.md).

| Student family | Rows | Student keys changed | Pair distances changed | Ranking distances changed |
|---|---:|---:|---:|---:|
| Overflow-sensitive branches | 13 | 13 | 4 | 322 / 385 |
| Grouped and nested counts | 15 | 7 | 7 | 605 / 1,079 |
| Shared temporal polarity | 3 | 3 | 3 | 18 / 18 |
| Explicit sum | 3 | 3 | 3 | 309 / 309 |
| Nested true literal | 3 | 3 | 3 | 50 / 54 |
| Empty-domain guard | 1 | 1 | 1 | 153 / 153 |
| Printed field owner, unused phase or true disjunct | 12 | 0 | 0 | 0 / 298 |
| **Matched residuals** | **50** | **30** | **21** | **1,457 / 2,296** |
| Separate top-level empty-body cohort | 116 | 116 | 0 | 0 / 1,234 |

No oracle key changed. Among the 50 matched residuals, the minimum distance changed for 21 students and the nearest-reference set changed for 15. No changed student–oracle distance became zero. The other 17 residual occurrences lacked an identical release input. Fast and Certified costs agreed on all 166 matched pairs and all 3,530 ranking comparisons. The corresponding native operation checks all returned MATCHED. Replay agreement alone does not establish semantic equivalence.

Four additional historical tests outside the bounded Java list failed at the same assertions in the original and patched builds. They were `LocalDomainSingletonTest`, `core.OnePaidDeclarationAlignmentTest`, `core.FastNestedPaidScopeTest` and `core.ClosedTemporalPhaseTest`. Their expectations were left intact.
