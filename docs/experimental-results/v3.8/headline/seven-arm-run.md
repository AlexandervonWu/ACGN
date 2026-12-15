# Alloy E-Graph Ablation

- Generated at: `2026-12-15T04:25:59.629231693Z`
- Run ID: `23c379c2-c4f2-4110-ab37-030317ab0b73`
- Git SHA: `fa0511cb21a2d136e43d2ee8468a21a1fdbe0e38` (dirty: false)
- Dataset SHA-256: `12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3`
- Input root: `/home/augustus/.codex/worktrees/v38-normalization/ACGN/classified-data`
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

The first five arms use the same `canonical-equivalences-v5-predicate-rules` rule set; only their term/eclass representation differs. The rules are: operator aliases, NOOP elimination, capture-avoiding let beta reduction, implication elimination, iff elimination, formula ITE elimination, boolean constant negation and double negation, De Morgan, atomic negation duals, temporal negation duals, quantifier negation duals, no-to-all-not quantifier expansion, empty quantifier domains, constant quantifier bodies, safe existential-conjunction prenex, safe universal-disjunction prenex, associativity, commutativity, idempotence, boolean identities and annihilators, boolean complements, membership in none/univ, relational union with none, relational intersection with none.

## Runtime And Memory

Each arm ran in a fresh JVM. Wall time, process CPU, and maximum RSS come from `/usr/bin/time -v`; peak used heap is sampled every 10 ms. Engine CPU uses worker-thread CPU counters around representation construction, saturation, and comparison, excluding parsing. Aggregate task time is summed worker latency and may exceed wall time under parallelism.

| Arm | Successful / eligible | AST-same skipped | Equivalent pairs | Process wall s | Dataset wall s | Pairs/s | Process CPU s | Engine CPU s | Aggregate task s | Avg engine ms | P50 ms | P95 ms | Peak heap MiB | Max RSS MiB | Avg structural KiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 / 61598 | 4482 | 820 | 19.030 | 18.600 | 3311.663 | 184.760 | 3.631 | 3.777 | 0.061 | 0.042 | 0.145 | 670.848 | 1304.734 | 6.303 |
| raw-egraph-debruijn | 61598 / 61598 | 4482 | 2160 | 18.690 | 18.244 | 3376.393 | 190.120 | 4.537 | 4.677 | 0.076 | 0.052 | 0.187 | 599.734 | 1207.090 | 6.313 |
| java-egglog | 61598 / 61598 | 4482 | 820 | 19.480 | 19.010 | 3240.249 | 190.900 | 3.539 | 3.684 | 0.060 | 0.042 | 0.130 | 679.469 | 1307.422 | 6.163 |
| java-egglog-debruijn | 61598 / 61598 | 4482 | 2160 | 18.830 | 18.386 | 3350.324 | 187.410 | 4.470 | 4.634 | 0.075 | 0.051 | 0.170 | 614.824 | 1197.523 | 6.172 |
| slotted-egraph | 61598 / 61598 | 4482 | 2228 | 19.740 | 19.111 | 3223.159 | 210.860 | 19.715 | 20.381 | 0.331 | 0.113 | 0.641 | 926.418 | 1706.551 | 9.243 |
| canonical | 61598 / 61598 | 4482 | 18778 | 44.300 | 43.855 | 1404.585 | 676.790 | 368.760 | 453.666 | 7.365 | 6.156 | 16.545 | 979.437 | 2003.266 | 1.514 |
| typed-slotted-port-egraph | 61598 / 61598 | 4482 | 18778 | 469.030 | 468.433 | 131.498 | 7560.720 | 6528.020 | 7310.184 | 118.676 | 80.479 | 330.054 | 5246.156 | 6832.461 | 2.884 |

## Slotted zero coverage

PASSED across 2228 required zero pairs.

- canonical lost 0, added 16550 correct zeros, and found 0 incorrect zeros.
- typed-slotted-port-egraph lost 0, added 16550 correct zeros, and found 0 incorrect zeros.

Exact loss and incorrect-zero paths are recorded in `comparison.json`.

## Observations

- De Bruijn storage adds 1340 zero-distance pairs to the fixed-arity arm, with 0 losses.
- Variadic egglog encoding adds 0 zero-distance pairs over the fixed-arity e-graph, with 0 losses.
- De Bruijn storage adds 1340 zero-distance pairs to the variadic egglog arm, with 0 losses.
- Under De Bruijn storage, variadic egglog encoding adds 0 pairs over the fixed-arity arm, with 0 losses.
- Slot-aware shapes add 71 pairs over the De Bruijn egglog arm, with 3 losses.
- The Fast Rewrite IR adds 16550 zeroes over slotted storage and loses 0.
- The Certificate-Integrated IR adds 0 zeroes over the Fast Rewrite IR and loses 0. Its zero set contains 0 predicates labeled incorrect; the slotted arm contains 0.
- Relative to the full method, the slotted arm uses 0.302% of engine CPU time and 24.977% of maximum RSS. End-to-end wall time is parser-dominated.

## Implementation Tradeoff

The Fast Rewrite IR directly executes the repaired temporal/prenex rewrite system and established metric for high-throughput corpus analysis. The Certificate-Integrated IR checks typed ports, law provenance, binder automorphisms, congruence quiescence, and graph invariants before accepting equality. It therefore provides a stronger fail-closed semantic-assurance boundary while preserving the same repair objective.

On this run, certificate integration costs 10.588x wall time and 17.703x engine CPU, with 3.411x maximum RSS. The Fast Rewrite IR remains an active artifact path for broad experiments; the Certificate-Integrated IR is the audit path when certified admissibility matters more than throughput. Dataset labels and bounded solver checks are empirical evidence, not an unbounded semantic proof.

## Agreement With Dataset Labels

`Equivalent` means eclass equality or canonical distance zero; it is not an additional SAT proof. The dataset's `CORRECT` label is the positive semantic-equivalence class, and every other status is negative.

| Arm | CORRECT zero / CORRECT | CORRECT coverage | Incorrect zero / incorrect | Incorrect zero rate |
| --- | ---: | ---: | ---: | ---: |
| raw-egraph | 820 / 18778 | 4.367% | 0 / 42820 | 0.000% |
| raw-egraph-debruijn | 2160 / 18778 | 11.503% | 0 / 42820 | 0.000% |
| java-egglog | 820 / 18778 | 4.367% | 0 / 42820 | 0.000% |
| java-egglog-debruijn | 2160 / 18778 | 11.503% | 0 / 42820 | 0.000% |
| slotted-egraph | 2228 / 18778 | 11.865% | 0 / 42820 | 0.000% |
| canonical | 18778 / 18778 | 100.000% | 0 / 42820 | 0.000% |
| typed-slotted-port-egraph | 18778 / 18778 | 100.000% | 0 / 42820 | 0.000% |

## Equivalent Discovery Efficiency

A found semantic equivalent is a zero-distance pair carrying the dataset's SAT-validated `CORRECT` label. Rates therefore exclude zero-distance pairs from incorrect classes.

| Arm | Found equivalents | CORRECT coverage | Found / wall s | Found / process CPU s | Found / engine CPU s | Found / GiB max RSS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 820 | 4.367% | 43.090 | 4.438 | 225.805 | 643.564 |
| raw-egraph-debruijn | 2160 | 11.503% | 115.570 | 11.361 | 476.136 | 1832.374 |
| java-egglog | 820 | 4.367% | 42.094 | 4.295 | 231.703 | 642.241 |
| java-egglog-debruijn | 2160 | 11.503% | 114.711 | 11.526 | 483.203 | 1847.012 |
| slotted-egraph | 2228 | 11.865% | 112.867 | 10.566 | 113.010 | 1336.891 |
| canonical | 18778 | 100.000% | 423.883 | 27.746 | 50.922 | 9598.663 |
| typed-slotted-port-egraph | 18778 | 100.000% | 40.036 | 2.484 | 2.877 | 2814.311 |

## Minimum Edit Distance

For the five retained e-graph baselines, this is the minimum unit-cost rooted-tree edit distance over concrete root witnesses retained during saturation; slotted witnesses are normalized under alpha-renaming and declaration permutation groups, while the two De Bruijn arms index bound variables before e-graph storage and distance. Eclass equality has distance zero. Both canonical arms use the established repair metric. The Certificate-Integrated IR obtains admissible scope and operator alignments from the certified semantic artifact; normalized finite-unfolding keys define equality but are not edited to obtain distance.

| Arm | Pairs | All avg | CORRECT avg | Incorrect avg | P50 | P95 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 | 16.606 | 12.850 | 18.253 | 14 | 37 |
| raw-egraph-debruijn | 61598 | 16.145 | 12.447 | 17.767 | 14 | 36 |
| java-egglog | 61598 | 16.477 | 12.753 | 18.110 | 14 | 36 |
| java-egglog-debruijn | 61598 | 16.018 | 12.359 | 17.622 | 14 | 36 |
| slotted-egraph | 61598 | 16.324 | 12.562 | 17.974 | 14 | 37 |
| canonical | 61598 | 10.700 | 0.000 | 15.393 | 9 | 31 |
| typed-slotted-port-egraph | 61598 | 10.700 | 0.000 | 15.393 | 9 | 31 |

## Relative To Full Method

Ratios below use engine CPU time and maximum RSS; values below 1 use less than the exact typed slotted-port arm.

| Arm | Engine CPU ratio | Max RSS ratio | Representation-unit ratio |
| --- | ---: | ---: | ---: |
| raw-egraph | 0.001 | 0.191 | 1.617 |
| raw-egraph-debruijn | 0.001 | 0.177 | 1.616 |
| java-egglog | 0.001 | 0.191 | 1.580 |
| java-egglog-debruijn | 0.001 | 0.175 | 1.579 |
| slotted-egraph | 0.003 | 0.250 | 1.417 |
| canonical | 0.056 | 0.293 | 1.000 |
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
| slotted-egraph -> canonical | 2228 | 16550 | 0 |
| canonical -> typed-slotted-port-egraph | 18778 | 0 | 0 |

## Representation

| Arm | Avg units | Avg eclasses | Avg enodes | Avg estimated bytes | Peak estimated bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 39.154 | 36.596 | 39.154 | 6453.866 | 38200 |
| raw-egraph-debruijn | 39.142 | 36.603 | 39.142 | 6464.213 | 39776 |
| java-egglog | 38.265 | 35.757 | 38.265 | 6310.689 | 30750 |
| java-egglog-debruijn | 38.250 | 35.761 | 38.250 | 6320.601 | 31990 |
| slotted-egraph | 34.311 | 31.844 | 34.311 | 9465.052 | 41286 |
| canonical | 24.218 | 21.013 | 21.013 | 1549.935 | 12096 |
| typed-slotted-port-egraph | 24.218 | 16.841 | 14.775 | 2953.068 | 16848 |

The structural byte count is an implementation-level estimate for graph objects; Max RSS is the primary measured memory result. Fast Rewrite IR units retain the repaired canonical-form size; Certificate-Integrated IR units count its normalized finite-unfolding key. E-class and e-node columns for the certificate-integrated arm are reachable strict graph counts across both predicates.

## Reproduce

```bash
./scripts/run_egraph_ablation.sh --input /home/augustus/.codex/worktrees/v38-normalization/ACGN/classified-data --output /media/augustus/Shitgames/slopcache/v3.8-resume/headline/artifacts/egraph_ablation --threads 16 --max-heap 6g
```

Use `--limit N` for a smoke run. Use `--report-only` to regenerate the combined JSON, disagreement CSV, and Markdown from retained per-arm files without rerunning the engines.
