# Additional Alloy data on CanDis v3.8.1

Every eligible native pair replayed, and every emitted predicate with valid source semantics and a satisfiable context received a bounded verdict. No previous pass was lost. These results compare the candidate with tag `v3.8` at `9e7c51c8`. The original study and its rankings are [reported separately](Comparison.md).

## What was checked

The input contained 74,319 paths and 42,697 distinct file hashes. There were 48,762 independent executions. The driver reused equal bytes only in the absence of the literal `open`, so a local import could still resolve differently in two directories. All paths, sizes, hashes and declaration identities were reconciled. The columns below distinguish the number of checks on representatives from their number of occurrences across paths. Repeated paths do not add independent evidence.

| Measurement | Representatives | Path occurrences |
|---|---:|---:|
| Input files | 48,762 | 74,319 |
| Files failing to load | 581 | 599 |
| Declarations in loaded files | 510,792 | 911,713 |
| No canonical candidate | 1,530 | 1,976 |
| Emitted and successfully reparsed | 509,262 | 909,737 |
| Invalid source predicate under the replay profile | 11 | 15 |
| Emitted body in an unsatisfiable context | 921 | 1,129 |
| Body differences ruled out | 508,330 | 908,593 |
| Whole-predicate rule differences ruled out | 78,144 | 123,667 |
| Whole-predicate rules in an unsatisfiable context | 17 | 27 |
| Matched native pairs | 60,336 | 94,385 |

Body, whole-predicate and native rows measure overlapping populations. All emitted bodies reparsed. The 909,737 body results partition into 908,593 passes, 1,129 vacuous cases and 15 invalid inputs. There were no satisfiable differences, missing verdicts on valid comparisons, or new replay failures. No timeout or resource refusal counted as a pass.

The [source checker](SourceReplay.md) uses the reachable facts, original formal domains, scope 3, integer width 4, maximum sequence 3 and forbidden overflow. Temporal comparisons range over all states of traces of length 1 through 3. The solver checks for a difference between the original and reparsed candidate. It checks any admitted typed whole-predicate rewrite independently. A satisfiable context is required for either pass. Grouped negative results discharge every member of the disjunction. A positive result or refusal requires isolation.

## Comparison with v3.8

The following table partitions the 908,593 passing body occurrences by previous outcome. The newly completed file has two identical paths. Its 266,550 checks increased coverage and did not contribute to the matched comparison.

| Previous outcome | Passed in v3.8.1 |
|---|---:|
| Already passed | 341,135 |
| Counterexample | 32,203 |
| No solver verdict within prior budget | 260,869 |
| Printed expression did not reparse | 7,672 |
| Solver error | 76 |
| No canonical candidate | 88 |
| File missing from previous output | 266,550 |

Every prior whole-predicate pass was retained. The 27 vacuous whole-predicate checks stayed vacuous. Among 251 file paths with unsatisfiable contexts, the emitted bodies contributed 1,129 vacuous results. Under the standard Alloy profile, 14 predicate occurrences required unsupported recursion and one had invalid domain disjointness. Arbitrary interpretations of recursive calls served only as a diagnostic. The comparison preserved the default recursion policy.

Preparation failed before emission for 1,976 declarations. These comprised 1,178 unpinned imported declarations, 638 ambiguous callable aliases, 70 unresolved imports, 52 null dereferences, 16 non-relational arity requests, 11 strings parsed as numbers, eight signature evidence mismatches and three prenex progress failures. The independent typed API separately returned 62 replacements for alias cases. Each bounded difference was UNSAT and its negated control was SAT. Those checks overlap this group and do not count as printed-body passes.

Independent witness collection retained all 174,095 prior successes. Of 142 remaining certificate diagnostics, 118 were already incomplete and 24 previously had no candidate. None belonged to a file with an eligible native pair. Large generated run-only files used independent preparation without witness collection.

## How difficult cases were resolved

The frozen comparison records 866,470 direct body passes and 42,123 assisted passes. A pass is assisted if the context or the comparison needed additional reasoning. There were 42,112 body retries or independent reductions, including 42,030 pointwise relation checks. Eleven more passes used a context retry alone. The release checker handles higher-order refusals and supported context retries. The full study also used independent solver checks for two expensive declarations, each occurring twice.

* For `isGroup`, a simultaneous vector of arbitrary atoms covers the clause assignments. Projecting onto the required coordinates preserves each guard. The solver excluded differences between the two conjunctions under every such assignment. The proof requires coverage in both directions, including predicates with fewer quantified variables. No formal relation was restricted to a named signature.
* For `validSchedule`, a nested universal conjunction splits into a residual condition and a guarded inner condition. Both differences were UNSAT with the original facts and formal parameters. SAT4J and Glucose agreed, and negated controls admitted witnesses.

The [composition proofs](ReplayComposition.lean) show why these checks suffice. The published counts use these proofs for the four occurrences. They make no claim about the completion of redundant monolithic attempts. Further controls tested [context transfer](ContextTransfer.lean), [singleton joins](SingletonPrefix.lean) and disjunction congruence. Direct retries confirmed the cases using those controls. The proofs establish general logical implications. The implementation checks that the parsed expressions and assignments meet their hypotheses.

For the seven generated modules, the driver verified all 251,293 transition instances against their method and partition structure. It regenerated six modules in full. In the largest, every one of the 16,641 sequence transitions reachable by the changed guard producer reproduced its candidate exactly. The remaining simple transitions were outside the changed operations. The driver compared each emitted body using the original module, with no reuse of a verdict across different transitions.

## Native replay and scores

The [native audit](NativeDomainGuards.md) found two producer errors in three pair occurrences. One generated guard carried the wrong arity. In two copies of a temporal model, reordering an intersection after proof capture moved a JOIN. Preserving the typed occurrence and ordering the local guard before recording its proof recovered all three. The verifier and distance costs were unchanged.

All 94,382 earlier matches were retained. Fast and Certified agreed on ordered actions and all score components for 94,385 of 94,385 pairs. The loaded-class audit matched all 729 producer classes used in the native run to the final JAR byte for byte. Relative to the immediately preceding repaired build, no existing key, distance or command decision changed. Relative to stock v3.8, 4,023 pairs changed at least one joint key and 968 changed numeric distance. No pair changed zero status. See the [command and ranking results](Comparison.md) for their own denominators.
