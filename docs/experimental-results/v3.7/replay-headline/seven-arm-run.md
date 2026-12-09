# Alloy E-Graph Ablation

- Generated at: `2026-12-08T07:47:02.875195318Z`
- Run ID: `334226a7-0078-4e4a-bb4a-2c73dcd1c2c3`
- Git SHA: `26fca8c6ce90f2090c7338e7acf9085431d1396c` (dirty: false)
- Dataset SHA-256: `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`
- Input root: `/home/augustus/.codex/worktrees/v37-native-replay/ACGN/classified-data`
- Predicate-pair limit: full corpus
- Deterministic seed: `55520260811`
- Worker threads per arm: 16
- Logical processors: 16
- Thread policy: `min(requested, logical processors, 32)`
- JVM heap cap per arm: `6g`
- Java: `17.0.21.1`

## Arms

1. **Conventional e-graph:** fixed-arity Alloy constructors, the shared rule program, union-find, hash-consing, and congruence rebuilding.
2. **Conventional e-graph + De Bruijn:** the same fixed-arity engine, with bound variables stored as nameless nearest-binder indices.
3. **Java egglog core:** variadic Alloy constructors plus union facts, semi-naive rule rounds, and congruence rebuilding. This is a Java replica of the egglog execution core used here, not a textual-language-compatible port of every egglog feature.
4. **Java egglog + De Bruijn:** the same variadic engine and rules, with nameless bound-variable storage.
5. **Slotted e-graph:** the same raw terms and rules represented as shape-hash-consed renamed eclass invocations with exposed slots, slot redundancy, and finite permutation groups.
6. **Fast Rewrite IR:** the co-maintained temporal/prenex/slotted implementation, with bounded rewrite saturation and direct execution of the reference repair metric.
7. **Certificate-Integrated IR:** the complete `CanonicalAlloyPipeline`, using certified insertion, exact-support typed slots, strict invariant checks, congruence rebuild, and finite-unfolding observation.

## Shared Rule Program

The first five arms use the same `canonical-equivalences-v4-current-universe` rule set; only their term/eclass representation differs. The rules are: operator aliases, NOOP elimination, capture-avoiding let beta reduction, implication elimination, iff elimination, formula ITE elimination, boolean constant negation and double negation, De Morgan, atomic negation duals, temporal negation duals, quantifier negation duals, no-to-all-not quantifier expansion, empty quantifier domains, constant quantifier bodies, safe existential-conjunction prenex, safe universal-disjunction prenex, associativity, commutativity, idempotence, boolean identities and annihilators, boolean complements, membership in none/univ, relational union with none, relational intersection with none.

## Runtime And Memory

Each arm ran in a fresh JVM. Wall time, process CPU, and maximum RSS come from `/usr/bin/time -v`; peak used heap is sampled every 10 ms. Engine CPU uses worker-thread CPU counters around representation construction, saturation, and comparison, excluding parsing. Aggregate task time is summed worker latency and may exceed wall time under parallelism.

| Arm | Successful / eligible | AST-same skipped | Equivalent pairs | Process wall s | Dataset wall s | Pairs/s | Process CPU s | Engine CPU s | Aggregate task s | Avg engine ms | P50 ms | P95 ms | Peak heap MiB | Max RSS MiB | Avg structural KiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 / 61598 | 4482 | 820 | 18.610 | 18.175 | 3389.103 | 184.460 | 3.663 | 3.772 | 0.061 | 0.041 | 0.141 | 671.876 | 1311.227 | 6.303 |
| raw-egraph-debruijn | 61598 / 61598 | 4482 | 2160 | 18.960 | 18.540 | 3322.399 | 190.440 | 4.507 | 4.667 | 0.076 | 0.051 | 0.181 | 711.078 | 1386.086 | 6.313 |
| java-egglog | 61598 / 61598 | 4482 | 820 | 18.950 | 18.539 | 3322.587 | 184.670 | 3.526 | 3.670 | 0.060 | 0.040 | 0.127 | 647.572 | 1256.703 | 6.163 |
| java-egglog-debruijn | 61598 / 61598 | 4482 | 2160 | 19.060 | 18.628 | 3306.706 | 188.760 | 4.358 | 4.498 | 0.073 | 0.049 | 0.164 | 637.036 | 1253.855 | 6.172 |
| slotted-egraph | 61598 / 61598 | 4482 | 2228 | 19.190 | 18.630 | 3306.442 | 207.560 | 19.364 | 20.047 | 0.325 | 0.111 | 0.628 | 892.439 | 1649.250 | 9.243 |
| canonical | 61598 / 61598 | 4482 | 5249 | 27.630 | 27.233 | 2261.883 | 426.760 | 162.816 | 191.805 | 3.114 | 2.097 | 8.480 | 851.987 | 1850.352 | 1.799 |
| typed-slotted-port-egraph | 61598 / 61598 | 4482 | 5249 | 386.910 | 386.381 | 159.423 | 6206.570 | 5381.870 | 6021.004 | 97.747 | 66.315 | 278.341 | 5349.363 | 6946.273 | 3.313 |

## Slotted zero coverage

PASSED across 2228 required zero pairs.

- canonical lost 0, added 3021 correct zeros, and found 0 incorrect zeros.
- typed-slotted-port-egraph lost 0, added 3021 correct zeros, and found 0 incorrect zeros.

Exact loss and incorrect-zero paths are recorded in `comparison.json`.

## Observations

- De Bruijn storage adds 1340 zero-distance pairs to the fixed-arity arm, with 0 losses.
- Variadic egglog encoding adds 0 zero-distance pairs over the fixed-arity e-graph, with 0 losses.
- De Bruijn storage adds 1340 zero-distance pairs to the variadic egglog arm, with 0 losses.
- Under De Bruijn storage, variadic egglog encoding adds 0 pairs over the fixed-arity arm, with 0 losses.
- Slot-aware shapes add 71 pairs over the De Bruijn egglog arm, with 3 losses.
- The Fast Rewrite IR adds 3021 zeroes over slotted storage and loses 0.
- The Certificate-Integrated IR adds 0 zeroes over the Fast Rewrite IR and loses 0. Its zero set contains 0 predicates labeled incorrect; the slotted arm contains 0.
- Relative to the full method, the slotted arm uses 0.360% of engine CPU time and 23.743% of maximum RSS. End-to-end wall time is parser-dominated.

## Implementation Tradeoff

The Fast Rewrite IR directly executes the repaired temporal/prenex rewrite system and established metric for high-throughput corpus analysis. The Certificate-Integrated IR checks typed ports, law provenance, binder automorphisms, congruence quiescence, and graph invariants before accepting equality. It therefore provides a stronger fail-closed semantic-assurance boundary while preserving the same repair objective.

On this run, certificate integration costs 14.003x wall time and 33.055x engine CPU, with 3.754x maximum RSS. The Fast Rewrite IR remains an active artifact path for broad experiments; the Certificate-Integrated IR is the audit path when certified admissibility matters more than throughput. Dataset labels and bounded solver checks are empirical evidence, not an unbounded semantic proof.

## Agreement With Dataset Labels

`Equivalent` means eclass equality or canonical distance zero; it is not an additional SAT proof. The dataset's `CORRECT` label is the positive semantic-equivalence class, and every other status is negative.

| Arm | CORRECT zero / CORRECT | CORRECT coverage | Incorrect zero / incorrect | Incorrect zero rate |
| --- | ---: | ---: | ---: | ---: |
| raw-egraph | 820 / 19212 | 4.268% | 0 / 42386 | 0.000% |
| raw-egraph-debruijn | 2160 / 19212 | 11.243% | 0 / 42386 | 0.000% |
| java-egglog | 820 / 19212 | 4.268% | 0 / 42386 | 0.000% |
| java-egglog-debruijn | 2160 / 19212 | 11.243% | 0 / 42386 | 0.000% |
| slotted-egraph | 2228 / 19212 | 11.597% | 0 / 42386 | 0.000% |
| canonical | 5249 / 19212 | 27.321% | 0 / 42386 | 0.000% |
| typed-slotted-port-egraph | 5249 / 19212 | 27.321% | 0 / 42386 | 0.000% |

## Equivalent Discovery Efficiency

A found semantic equivalent is a zero-distance pair carrying the dataset's SAT-validated `CORRECT` label. Rates therefore exclude zero-distance pairs from incorrect classes.

| Arm | Found equivalents | CORRECT coverage | Found / wall s | Found / process CPU s | Found / engine CPU s | Found / GiB max RSS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 820 | 4.268% | 44.062 | 4.445 | 223.831 | 640.378 |
| raw-egraph-debruijn | 2160 | 11.243% | 113.924 | 11.342 | 479.301 | 1595.745 |
| java-egglog | 820 | 4.268% | 43.272 | 4.440 | 232.560 | 668.161 |
| java-egglog-debruijn | 2160 | 11.243% | 113.326 | 11.443 | 495.684 | 1764.031 |
| slotted-egraph | 2228 | 11.597% | 116.102 | 10.734 | 115.061 | 1383.339 |
| canonical | 5249 | 27.321% | 189.975 | 12.300 | 32.239 | 2904.840 |
| typed-slotted-port-egraph | 5249 | 27.321% | 13.566 | 0.846 | 0.975 | 773.793 |

## Minimum Edit Distance

For the five retained e-graph baselines, this is the minimum unit-cost rooted-tree edit distance over concrete root witnesses retained during saturation; slotted witnesses are normalized under alpha-renaming and declaration permutation groups, while the two De Bruijn arms index bound variables before e-graph storage and distance. Eclass equality has distance zero. Both canonical arms use the established repair metric. The Certificate-Integrated IR obtains admissible scope and operator alignments from the certified semantic artifact; normalized finite-unfolding keys define equality but are not edited to obtain distance.

| Arm | Pairs | All avg | CORRECT avg | Incorrect avg | P50 | P95 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 | 16.606 | 12.906 | 18.283 | 14 | 37 |
| raw-egraph-debruijn | 61598 | 16.145 | 12.508 | 17.794 | 14 | 36 |
| java-egglog | 61598 | 16.477 | 12.811 | 18.139 | 14 | 36 |
| java-egglog-debruijn | 61598 | 16.018 | 12.422 | 17.648 | 14 | 36 |
| slotted-egraph | 61598 | 16.324 | 12.638 | 17.995 | 14 | 37 |
| canonical | 61598 | 13.373 | 8.416 | 15.619 | 11 | 33 |
| typed-slotted-port-egraph | 61598 | 13.373 | 8.416 | 15.619 | 11 | 33 |

## Relative To Full Method

Ratios below use engine CPU time and maximum RSS; values below 1 use less than the exact typed slotted-port arm.

| Arm | Engine CPU ratio | Max RSS ratio | Representation-unit ratio |
| --- | ---: | ---: | ---: |
| raw-egraph | 0.001 | 0.189 | 1.360 |
| raw-egraph-debruijn | 0.001 | 0.200 | 1.360 |
| java-egglog | 0.001 | 0.181 | 1.329 |
| java-egglog-debruijn | 0.001 | 0.181 | 1.329 |
| slotted-egraph | 0.004 | 0.237 | 1.192 |
| canonical | 0.030 | 0.266 | 1.000 |
| typed-slotted-port-egraph | 1.000 | 1.000 | 1.000 |

## Pair-Level Transitions

These edges isolate variable encoding, variadic representation, slots, and the full method.

| Transition | Retained zeroes | Newly zero | No longer zero |
| --- | ---: | ---: | ---: |
| raw-egraph -> raw-egraph-debruijn | 820 | 1340 | 0 |
| raw-egraph -> java-egglog | 820 | 0 | 0 |
| raw-egraph-debruijn -> java-egglog-debruijn | 2160 | 0 | 0 |
| java-egglog -> java-egglog-debruijn | 820 | 1340 | 0 |
| java-egglog-debruijn -> slotted-egraph | 2157 | 71 | 3 |
| slotted-egraph -> canonical | 2228 | 3021 | 0 |
| canonical -> typed-slotted-port-egraph | 5249 | 0 | 0 |

## Representation

| Arm | Avg units | Avg eclasses | Avg enodes | Avg estimated bytes | Peak estimated bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 39.154 | 36.596 | 39.154 | 6453.866 | 38200 |
| raw-egraph-debruijn | 39.142 | 36.603 | 39.142 | 6464.213 | 39776 |
| java-egglog | 38.265 | 35.757 | 38.265 | 6310.689 | 30750 |
| java-egglog-debruijn | 38.250 | 35.761 | 38.250 | 6320.601 | 31990 |
| slotted-egraph | 34.311 | 31.844 | 34.311 | 9465.052 | 41286 |
| canonical | 28.783 | 24.735 | 24.735 | 1842.118 | 12480 |
| typed-slotted-port-egraph | 28.783 | 18.734 | 16.281 | 3392.354 | 17264 |

The structural byte count is an implementation-level estimate for graph objects; Max RSS is the primary measured memory result. Fast Rewrite IR units retain the repaired canonical-form size; Certificate-Integrated IR units count its normalized finite-unfolding key. E-class and e-node columns for the certificate-integrated arm are reachable strict graph counts across both predicates.

## Reproduce

```bash
./scripts/run_egraph_ablation.sh --input /home/augustus/.codex/worktrees/v37-native-replay/ACGN/classified-data --output /media/augustus/Shitgames/slopcache/v3.7-full-replay-20261208T063126Z/headline/artifacts/egraph_ablation --threads 16 --max-heap 6g
```

Use `--limit N` for a smoke run. Use `--report-only` to regenerate the combined JSON, disagreement CSV, and Markdown from retained per-arm files without rerunning the engines.
