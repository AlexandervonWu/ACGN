# Avoiding repeated work in CanDis

The [matched v3.8.3 and v3.8.4 comparisons](MatchedReleases.md) separate JVM work from resource admission. The [graph construction follow-up](GraphConstruction.md) measures [v3.8.5](../experimental-results/v3.8.5/README.md) against v3.8.4 with independent replay and a full five-stage rerun.

The [v3.8.4 study](../experimental-results/v3.8.4/README.md) compares the combined changes with v3.8.3 on the full headline experiment.

The [assignment reuse study](SlotReuse.md) addresses the synthetic slowdown
with a synchronous permutation visitor and invariant domain prefixes.

The [nested prefix study](NestedPrefix.md) checks recursive commutative
comparisons against full scoring on the original and additional datasets.

The [mixed-type prefix study](MixedPrefix.md) extends pruning to independent
declarations of different types. It compares the new visitor with v3.8.3
and includes a full scoring check of every skipped mixed-type grid candidate.

The [v3.8.3 study](../experimental-results/v3.8.3/README.md) checks the initial changes below and the [follow-up optimizations](FollowUp.md) against the idle v3.8.2 run. The [compiler review](CompilerGuards.md) identifies which source observations changed. The development notes below describe the stages leading to the measured candidate.

The v3.8.2 headline rerun uses the released binary, with an independent checkout for this investigation. None of the changes here apply to that measurement. The original corpus has 66,080 inputs and 61,598 measured pairs. Ranking uses one 12 GiB JVM. Other natural arms use 6 GiB with 16 workers. Synthetic trials use eight 768 MiB JVMs and a 300 s limit per trial.

## Initial observations and static coupling analysis

The first paired sample at 163 s recorded 1,056 young collections taking 14.53 s and no full collection. These service JVM counters show allocation pressure. They cannot attribute collection time to a specific method. The earlier v3.8.2 natural study took 493.12 s in Certified versus 46.31 s in Fast. Both the paired native checks and Certified prepare graphs. Fast alone does not exercise the full certificate path.

### Certified graph

* In `TypedSlottedPortEGraph.checkInvariants`, the domain check and each of n record checks take fresh copies through `TypedRenamedUnionFind.interfaces`. Each copy constructs a LinkedHashMap of n entries. One snapshot per validation reduces the number of copied entries from n(n+1) to n. The graph owns its union-find privately and serializes insertions, restrictions and checks on its monitor. No external callback occurs between these reads. Keep the snapshot local and create it after union-find validation. Keep all domain, record, use, history and certificate checks.
* `compressAllParentPaths` after insertion creates an identity invocation, leader and proof even for roots. The output is discarded. Only the nonroot branch of `pathToRoot` writes an assignment. A root already has its immutable, empty provenance path by `ParentAssignment.isRoot`. Preserve registration checks, all nonroot compression and the post-insertion check. External finds still produce full evidence. No change to certificate formats, trace order, term equality, graph ownership or the independent verifier.

### Rewards

`Rewarder.computeReward` resolves the same candidate on every visited positive and negative solution, up to 200 resolutions per call with two full pools. Both `CanonicalBatchTest` and `Alloy4FunAugmenter` use this API, as does RL evaluation. A CompModule and the candidate text are fixed within one call. `RepairEvaluator` already evaluates one expression on multiple solutions. A call-local expression can be resolved on first use. Keep per-solution evaluation and LFU effects, positive catch, negative exception propagation, iteration limits, empty-pool behavior and two separate semantic solver commands. Never share an expression across modules or calls.

### Pending investigations

* During ranking, path-specific preparation maps can retain both validated endpoints of every correct input until parsing finishes. Duplicate students and all but the first successful oracle in each group need no retained preparation for ranking. Any change must preserve the earliest successful file in input order, even after retries, and every validation result and duplicate count.
* The synthetic control intentionally enumerates up to 10! renamings. The typed arm enumerates permutations inside type blocks. Keep both enumeration policies, their order, the cap where applicable, and timeouts. The current search reconstructs group labels at every leaf. These depend only on the block and target ordinal. Every visitor can retain its map, so sharing mutable maps is unsafe.

### Retaining only required ranking inputs

Static check before changing `Alloy4FunAugmenter`:

1. The canonical and exact maps key on relative path, group, prelude, body and raw AST. Distinct files never share a key in the corpus. A retry of a failed file can reuse a partial entry. With direct preparation a retry must redo that part. Keep raw AST interning and all initial validations, including both endpoint preparations for every eligible correct file. Never reuse the prepared value of a different source file.
2. The completion consumer writes each result to its original index. Only failures can be retried. Ignore failures and AST-identical exclusions for candidate selection. A successful late retry at a smaller index must displace the previous winner. The consumer is the sole owner after Future.get. No synchronization or shared worker cache is needed.
3. `groups` iterates in input order. `oracleSource` selects the first successful correct file in each group, with an existing fallback if there are none. `buildReferences` takes the first student per raw AST fingerprint, excluding any matching the selected oracle. Discard a prepared value only when another successful file precedes it under this exact selection. Do not merge oracle and student buckets. Retain source, AST and size fields and all group counts. Deduplicate before dereferencing a losing preparation. Later stages already release all non-reference preparations.
4. No new public API, schema, comparator, scoring or pool membership rule. Check complete pool membership and order, parse retries, identical exclusions, candidate rewards, both full ranking ledgers, ties and nearest references. Inspect actual peak memory independently of completion time.

### Reusing slot labels

`SlotPermutationSearch.forEach` allocates a fresh search for one scoped term. Only `SlotCanonicalizer.canonicalizeOnce` consumes it in production. The ordinal is local to the immutable, ordered type partition and block index. Permutation generation starts with 0 through n−1 and swaps elements, preserving these bounds. Tabulate the n labels once on block creation. For ten variables in a single untyped block, this constructs 10 label strings in place of 36,288,000 per exhaustive traversal. No change to traversal, admissible mappings, callback lifetime, stopping rule, normalization order, or the commutative comparator. `SlotPermutationSearchTest` already checks injectivity, type preservation, counts and uniqueness. Also check exact labels and order across repeated visits to an inner block.

## Results on the original v3.8 cohort

The reference was the published v3.8.2 JAR, SHA-256 `02df8f0dd4ad18ed4398819a10e4d5f6c4d963337a21ea76a84ec94093bc77c2`. Its measured producer was `82fe2c72`. The candidate was built separately from the v3.8.2 tag at `37b8cb94` with the changes in this patch. The source trees under `src` at those two commits were identical. All times below are single observations on the same machine with OpenJDK 17.0.21.1. Mean host work outside the measurement service was 0.31 logical CPUs for the release and 0.34 for the candidate.

| Measurement | Release | Candidate | Change |
|---|---:|---:|---:|
| Paired throughput, files per second | 54.15 | 60.02 | +10.8% |
| Ranking input parsing, s | 123.22 | 103.76 | −15.8% |
| Ranking queries alone, s | 213.58 | 187.07 | −12.4% |
| Reward evaluation in ranking, s | 286.59 | 274.22 | −4.3% |
| Sum of seven reported augmenter phases, s | 682.94 | 624.60 | −8.5% |
| Certified natural wall time, s | 459.55 | 407.57 | −11.3% |
| Certified engine CPU across workers, s | 6,378.43 | 5,663.34 | −11.2% |
| Natural untyped slot wall time, s | 19.38 | 19.63 | +1.3% |
| Natural typed slot wall time, s | 19.63 | 19.28 | −1.8% |

The reported phases overlap with other rows in the table. Do not add them together. The comparisons measure all changes together, with the candidate second. Cache warming, JVM variation and other machine effects remain possible. The corresponding ranking input peak in sampled old generation fell from 7.74 to 1.70 GiB. The complete augmenter reached 7.74 and 2.82 GiB respectively. Peak sampled process RSS was much closer at 13.11 and 13.00 GiB. Keep the 12 GiB heap budget. Samples were 10 s apart for the release and 5 s for the candidate.

In the paired run, observed collection pauses fell from 112.90 to 98.34 s. Full collections stayed at 178, occupying about 6.4 s. Both augmenters performed 17 full collections. During the release augmenter, the JVM reported explicit System.gc() requests around all 17. SAT4J's reduceDB contains such a request. The counters alone do not identify the invoking stack. No GC behavior was disabled. Two low-throughput intervals in the release involved coursesOld/inv15 blocking the earliest of 64 outstanding positions. The candidate showed no such progress messages. The submission bound and ordered emission are unchanged.

The slot timings do not show a consistent natural improvement. A separate one-block probe visited all 10! assignments, consuming each map's hash. Three fresh JVMs per binary, each warmed with three eight-variable traversals, gave median visitor times of 477 and 279 ms. Thread allocation fell from 3.83 to 1.80 decimal GB per traversal. The timing excludes constructing, sorting and comparing the renamed term. No reduction in full-grid timeouts is established for the candidate.

## Checks and boundaries

Run `lean docs/performance/StableReads.lean` and `lean docs/performance/ReferenceSelection.lean` with the repository toolchain. These theorems establish the traversal and selection laws. The Java correspondence depends on the ownership, stable resolution, unique successful index and file-order conditions above. The proofs do not verify JVM execution or Alloy's implementation.

The focused checks include TheoryStateTest, TheoryRebuildTest, TheoryCoherentInsertionTest, TheoryDeterminismTest, Phase4ProducerTransitionEvidenceTest, CertificateVerificationScopeTest, RewarderConcurrencyTest, PerformanceRegressionTest, FastRewriteParityTest, NativeOperationComparisonTest and NativeOperationGateTest. Compile the independent verifier sources for the certificate checks. The new graph, reward and enumeration fixtures pass against both binaries. NativeDeclarationTraceCoherenceTest replayed 28 directions from release receipts and exercised 288 negative controls. SlotTypingSyntheticTest, SlotTypingAblationTest, SlotPermutationSearchTest, SlotBindingBlocksTest and SlotRewriteOrderTest cover the bounded frontier, the uncapped nine-binding witness and order preservation.

The candidate matched all non-timing fields on 61,598 paired observations and three 61,598-row natural arms. All 42,820 ordered query records and 1,849,678 eligible scores matched. Reference lists, AST exclusions, pool equivalences and reward values were unchanged after parsing. Seven arms over the same 5,500 capability inputs had zero changed non-timing rows. Only the released binary underwent the full timed synthetic grid in this study.
