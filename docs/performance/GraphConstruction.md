# Reducing repeated work in graph construction

## Proof provenance and interpretation

The existing [immutable projection law](StructuralReuse.lean) covers pure total reads. The [stable read laws](StableReads.lean) allow an evolving consumer, provided the queried values agree. The new [construction proofs](ConstructionReuse.lean), checked with Lean 4.35.0, cover partial projections, replacement across graph scans and validation that discards its successful witness.

* `empty`, `store` and `rebuild` establish the table invariant. A newly computed entry may be saved only if its projection succeeded. Another record can overwrite the bucket, even in the same pass. Starting a pass with an empty destination forgets any rows that disappeared.
* `read_eq` and `three_inputs` give the lookup rule. A hit must identify all immutable inputs. For a stored shape equation these are the witness, owner interface and canonical shape. A miss computes the projection normally, including any failure. The witness alone, owner ID alone or graph revision alone cannot justify reuse.
* `scan_eq` allows arbitrary prechecks and a stateful consumer over all live occurrences, in order. It preserves the first failure and the successful result. The validity of a proof still depends on the proof actually supplied at this visit. No permissions, successful proof checks, leader status, dirty flags or symmetry approvals follow from an endpoint hit.
* `validate_only` applies to a consumer that discards a normalization witness. After all preceding guards have succeeded, a current interface already supplies the same output type. Normalization would return the unchanged invocation and reflexivity. Historical interfaces still require the entire derivation. A caller that needs the proof must still construct it.
* `onto_iff_size` applies to an already validated finite injection. If a target slot were missing, the image plus that slot would have more elements than the codomain. Equal cardinality therefore suffices to establish surjectivity. Raw maps must still be checked for totality, distinct images, target membership and preservation of types.

These are laws about the modeled observations. The source correspondence, including which operations are pure and what each caller observes, needs a separate review. The Lean proofs alone give no performance estimate.

## A. Exact arity policies

**Law in ordinary language.** `bounded_eq` and `bounded_fold` apply to an arbitrary factory and table size. Building a fixed set of values up front yields the same answer on each lookup, including repeated inputs in any order. Requests outside the table still use the original constructor. The cached region must contain only valid, immutable values whose construction has no observable side effects. A failure on an invalid input remains a failure on that input.

**Static coupling review before editing.** In the Fast profile, 4.54% of execution samples and 14.46% of weighted allocation samples contain the call from AlloyOperatorPolicy.forShape to ArityPolicy.exact. That method includes CALL and fixed binary policies and is itself pinned by the call-authority extractor. Keep the operator factory, every opcode decision, its four product coordinates, all getters, the general finite factory and the compiler observations unchanged. ArityPolicy is final. Its finite constructor copies its TreeSet and exposes an unmodifiable sorted view of immutable integers. The other fields are a final enum and integer. Search across the Java tree found no policy monitor, identity map or policy reference comparison. Structural keys, equality, hashing, messages and serialized values depend on its contents. FlatRootPortExtractor references the type and admitted arities. It does not pin the body's syntax. The bounded obligations check the distinct AlloyOperatorPolicy class.

**Change boundary.** Reuse only the exact policies for nullary, unary, binary and ternary operators. All four are constructed by the old finite factory. Larger calls and negative arguments retain the original path. The check in PolicyRepresentationRegressionTest compares factory outputs with independently created finite policies, including order, mutation rejection, extended arities, structural keys and the original error path. The sole new effect for these four valid inputs is sharing an immutable value.

## B. Current invocations during invariant checking

**Static coupling review before editing.** In TypedSlottedPortEGraph, the only consumers of normalizeInvocation are findNormalized and validatePortInvocationsState. The former consumes the witness. The latter discards it after checking a known target, interface equality, leadership, quiescence and the dirty or rebuilding record. Reach the shortcut only after all those checks. The method returns from the OnePort branch after one invocation. SeqPort, BagPort, SetPort and binder recursion still visit every child.

For the `validate_only` law, TypedEClassInterface.equals includes output type as well as ID and slots. TypedInvocation validates its embedding on construction. For matching interfaces, normalizeInvocation creates the original invocation paired with EqualityCertificates.reflexive on an endpoint constructed from that invocation. DerivedEqualityCertificate.verifyLocal checks identical endpoints and absent premises. This valid reflexive constructor does not update CertificateVerificationScope, graph state, trace or diagnostics. A stale invocation still follows the same history chain and failure wrapping. Keep the normalization and proof-consuming paths unchanged. No extractor pins this method. Extend the existing restriction test to reject a lost history entry and recover after restoration. Exercise dirty nonleader and settled leader states through the existing collision scenario.

## C. Shape equation endpoints

**Orientation law.** `previous_orientation` says that whenever the orientation check succeeded, the two endpoints of the oriented result equal the expected pair in order. Later proofs can be checked against those endpoints. The result is precisely the original choice among retaining the live proof, reversing it, or rejecting it, including the forward tie when both orientations match. This applies to expected endpoint *values* and gives no permission to reuse the previous proof or accept a replacement without checking it.

**Static coupling review before editing.** The preliminary Certified profile placed about one fifth of execution samples in checkInvariants calling EffectiveShapeCollisionCertificate.orientShapeEquation. The strict scan holds the graph monitor. Every row has an immutable TypedEClassInterface, CanonicalShape and ShapeWitness. The projection acts on the shape using the instantiating renaming, then embeds the owner's exposed slots into the witness's ambient support. TypedENode copies the ordered ports, PortValue and TypedEmbedding are sealed, binder freshening is determined by descriptor and context, and TypedCertificateEndpoint.equals uses kind, context, sort and expression key. EqualityCertificates.orient compares only those values. A reverse orientation exchanges endpoints. Existing verified equations therefore already retain suitable endpoints, without retaining a second acted node tree. Matching the owner interface also fixes its ID. The immutable parent key includes only that ID and the shape.

The proof-dependent inputs are different. requireShapeCertificate reads and verifies the live equation. The orientation helper verifies it again before orienting. Keep both calls even when a projection hits. Leave certificate scope, policy checks, symmetry admission, exact live-owner and parent-use scans, restriction histories, status checks, all trace and hash-cons state intact. CoherentWitnessFamily.capture, collision derivations, batch admission and rebuild still derive their own expectations. No new public methods or dependencies on policy settings. The Java extractor inventories contain no whole-class pin for TypedSlottedPortEGraph. The [collision proof](../section3-repair-audit/formal/Phase4CollisionBuckets.lean) warns that the same revision can carry different witnesses.

Use a graph-private identity table from the previous successful scan. Check shape and owner-interface identity in addition to witness identity. A repeated witness may evict a different row but cannot turn that row into a hit. Rebuild a fresh table during each pass and publish it only at the end. Failed checks may leave an older table. Its entries still require the same three guards. Only references to already immutable objects survive, bounded by the previous verified row count. The new tests in TheoryRebuildTest should exercise reversed, missing and mismatched live proofs, recovery after a failed check, sharing a witness across shapes, and both scoped and ordinary verification.

**Owner guard test review.** The `three_inputs` law requires all three observations to match. Keeping the shape and witness fixed while moving them to another owner changes the required invocation endpoint. Use the existing TheoryRebuildTest fixture and its existing removeStoredRecord and installStoredRecord reflection helpers. Both update owner, hash, use and certificate indexes together. Choose a fresh registered empty class as destination. This test observes checkInvariants and the live owner key without exposing or assuming a cache representation. No additional production seam is needed.

## Regression boundaries

The bounded test script already compiles every Java file and runs main methods with assertions in a disposable directory. Register both rendering and matching tests there and check their general Lean laws alongside ConstructionReuse. The published v3.8.4 receipt binds all source files including tests. Its check must still use the recorded source tree after any later change. As for v3.8.3, use the receipt's immutable Git producer when available, retaining the checked-out corpus and published data. Keep source-only verification of an original release. This affects historical validation only and leaves the original receipt, artifacts and defaults untouched.

## Candidate and directly matched results

The v3.8.5 candidate is commit `0b6e624fe70fe6300d2d6dec65a414403db85073`, JAR SHA-256 `a2a50755c49c503a80dfc9f06ef81c576fd8a922090533440abf8dfd11c0baaa`. Its four production files implement the changes above plus [formula rendering](FormulaRendering.md) and [ordered matching](RankedMatch.md). The finite-injection lemma is a separate result. No TypedRenaming change is part of this binary. The [matched design](MatchedReleases.md) pairs the candidate with v3.8.4 under the same conditions. Each JVM used a fresh process, 16 worker threads and the fixed corpus. The results describe the combined patch. They cannot apportion time savings to individual edits.

| [Measurement](matched-releases/graphs-results.json) | v3.8.4 mean, s | Candidate mean, s | Change | Paired 95% interval |
| --- | ---: | ---: | ---: | ---: |
| Fast elapsed | 43.934 | 38.658 | −12.01% | −14.52% to −9.44% |
| Fast engine CPU | 351.926 | 244.479 | −30.54% | −34.90% to −25.90% |
| Fast process CPU | 659.547 | 530.080 | −19.63% | −21.95% to −17.24% |
| Certified elapsed | 252.637 | 180.509 | −28.55% | −30.32% to −26.73% |
| Certified engine CPU | 3,532.230 | 2,499.038 | −29.25% | −30.73% to −27.74% |
| Certified process CPU | 4,157.252 | 3,029.600 | −27.13% | −29.23% to −24.96% |

All four paired comparisons favored the candidate in each arm, including both orders. In all sixteen JVMs the 61,598 outputs matched the released per-row ledger after excluding timing and normalizing map key order. The engine CPU reduction is larger than the Fast elapsed reduction because parsing, scheduling and other process work remain. The intervals reflect variation across four blocks on this machine.

The candidate tests exercised exactly the same new owner-move and equation-replacement checks on the v3.8.4 binary and on the patched graph. The graph tests passed all 532 rebuild, 4,234 state, 19 insertion and 424 unfolding checks. CertificateVerificationScopeTest passed 34 checks along with 2,930 guarded join-chain checks. The immutable arity and foundation suites passed 4,459 and 1,053 checks. Rendering agreed for 67 shapes and 4,489 ordered comparisons. The ranked matcher agreed across the rule-family sweep and its focused tests. All eight performance proof files checked with Lean 4.35.0, with only standard logical axioms in the new theorems.

## Full experiment

The [raw comparison](matched-releases/study/regression.json) and [independent audit](matched-releases/study/independent/result.json) describe the fresh five-stage study. Candidate run `39442537-ba6a-4d8b-b959-59d38dee3c42` used the same 66,080 classified files, dependency order, seeds, heaps, scopes, timeouts and single ranking JVM as v3.8.4. The [service timings](matched-releases/study/load.json) include the resource guard in each ranking stage. From manifest creation to the start of finalization the release took 2,261.177 s and the candidate took 2,000.248 s, a reduction of 260.929 s (11.54%). This is a single repeat of the full experiment.

| Stage or arm | v3.8.4, s | Candidate, s |
| --- | ---: | ---: |
| Paired canonicalization and native replay | 868.728 | 756.253 |
| Ranking including preparation and admission | 621.297 | 567.152 |
| Ranking JVM only | 526.646 | 472.931 |
| Natural seven-arm stage | 396.019 | 317.740 |
| Fast arm | 44.25 | 38.64 |
| Certified arm | 253.12 | 180.62 |
| Constructed seven-arm stage | 46.194 | 40.181 |
| Natural slot stage | 40.334 | 42.334 |
| Synthetic slot stage | 86.184 | 86.180 |

* All 61,598 native replays matched, with 18,778 structural zeros. The native replay CSV contents also matched the prior run byte for byte after decompression. The 303 positive structural distances with zero command comparison stayed separate.
* All 1,849,678 ordered scores across 42,820 incorrect predicates agreed, as did assignments, ties, rewards, pool forms, reference membership and AST exclusions. The [independent controls](matched-releases/study/reference-checks.json) rechecked 124,207 pairs, 4,142 oracle links and 17 temporal cases. The three output ledgers matched the v3.8.4 controls.
* All seven natural and constructed arms, both natural slot arms and all 1,080 synthetic representations and graph statistics retained their compared values. This includes the 5,500 constructed cases per arm and 540 source–companion comparisons. The native replay verdicts concern the measured pairs. The invariant proofs concern the abstract operations, with the Java assumptions checked separately.

### Secondary performance checks

The repeated study raised two questions. Raw constructed engine CPU rose from 0.957 to 1.093 s even as its JVM elapsed time fell. Both slot arms rose slightly in the natural slot stage. EGraphAblationStudy dispatches them through RawEGraph or SlottedEGraph and the AlloyTerm adapter. The candidate leaves all three unchanged. The source scan found no direct references to the changed classes from the term adapter or these independent e-graph implementations. The two-second difference in the slot stage is also about one supervisor polling interval. Test both observations directly with the same [eight pairs for each slot arm](matched-releases/controlslots.json) and [eight constructed raw pairs](matched-releases/raw.json). The offline driver uses the matching arm's existing output ledger and supplies the pinned candidate digest. No production change is involved.

The [raw replication](matched-releases/raw-results.json) averaged 0.981 and 0.974 s of engine CPU (−0.55%, interval −5.69% to +4.87%). The [natural replications](matched-releases/controlslots-results.json) gave elapsed changes of −0.18% untyped (−2.05% to +1.74%) and +0.25% typed (−1.25% to +1.78%). Engine CPU was lower by 0.24% and 0.32% respectively, with intervals spanning zero. None of these one-run increases reproduced as a clear regression. All 48 processes retained the baseline results.

## Matched ranking result

The [four balanced ranking pairs](matched-releases/ranking-results.json) retained all 1,849,678 ordered scores and every reward. [All eight trials](matched-releases/ranking-membership.json) had the same 181 reference pools and no parse retries. Every start observed at least 90 s of admission time outside the JVM timer.

| Observation | v3.8.4 mean, s | Candidate mean, s | Change | Paired 95% interval |
| --- | ---: | ---: | ---: | ---: |
| Ranking JVM | 519.935 | 473.591 | −8.91% | −9.78% to −8.04% |
| Process CPU | 5,371.456 | 4,616.660 | −14.05% | −14.62% to −13.48% |
| Parsing and preparation | 72.346 | 57.444 | −20.60% | −21.37% to −19.82% |
| Comparing correct pairs | 54.350 | 52.587 | −3.24% | −5.62% to −0.81% |
| Ranking incorrect predicates | 116.090 | 85.657 | −26.22% | −27.10% to −25.32% |
| Computing rewards | 273.063 | 274.071 | +0.37% | −1.21% to +1.97% |

The JVM saved 46.34 s on average. The incorrect-predicate phase accounted for 30.43 s and parsing for 14.90 s. Computing rewards still occupied about 58% of the candidate process. Its small difference varied in sign.

## Where the work went

The [recorded samples](matched-releases/profile-results.json) come from diagnostic JVMs held out of the timing comparisons. Each row counts a method or adjacent project frames at most once per sample, including descendants. Rows overlap. Execution shares use Java Flight Recorder execution sample counts. Allocation shares use sampled allocation weights, rounded by the JDK text exporter. Zero means no weight observed in the sample.

| Site | Execution share, release → candidate | Allocation share, release → candidate |
| --- | ---: | ---: |
| Fast, formula rendering | 11.26% → 1.81% | 22.16% → 3.55% |
| Fast, ranked unification | 9.66% → 6.79% | 13.53% → 5.02% |
| Fast, exact arity in operator selection | 4.54% → 0.01% | 14.46% → 0.00% |
| Certified, invariant scan | 34.14% → 13.12% | 30.54% → 9.15% |
| Certified, full shape orientation under the scan | 19.77% → 0.52% | 17.96% → 0.62% |
| Certified, checking port invocations | 5.04% → 0.12% | 5.60% → 0.08% |

The replacement shape check itself occupied 0.32% of Certified execution samples. A graph retains at most one table from a successful scan. While checking, the old and new tables can both be live. Neither table is copied into certificates or traces. The drop in the total invariant scan, which includes the new checks, supports a real reduction in work. Overall allocation weights fell from about 833 to 459 GB in Fast and 6.82 to 4.78 TB in Certified. These are cumulative allocation estimates over a whole run. They do not measure the live heap.

## Local regression gates

A separate, clean checkout of the pinned candidate passed the following tests. The Lean proof files use Lean 4.35.0. The predicate development suite also uses the project's pinned proof toolchain.

```bash
for proof in docs/performance/*.lean; do lean "$proof"; done
bash scripts/run_bounded_ci_java_tests.sh
bash scripts/predicate_rules/check.sh --development
bash scripts/run_slot_typing_ablation_tests.sh
bash scripts/run_slot_typing_synthetic_tests.sh
bash scripts/verify_v384_release.sh
```

The predicate check retained 501 ranked stable-form equalities, 622 descending alternatives and equal forms for 1,331 structural and 23 command-scoped indexed proofs. Verification of v3.8.4 used its original producer and reproduced the six historical paper tables. The v3.8.5 release pins this candidate as the default and uses the full rerun for the [paper tables](../../paper/README.md).

The [verification script](matched-releases/verify.py) checks the stored block totals, independent evidence hashes and counters, membership ledgers and stage samples. The full raw checks use [compare_runs.py](../experimental-results/v3.8.4/compare_runs.py) against the two sealed artifact directories and [replay_controls.py](../experimental-results/v3.8.4/replay_controls.py) on the fresh study and candidate JAR. Comparing the three controls checks the TSV content, including decompression for the reference scores.
