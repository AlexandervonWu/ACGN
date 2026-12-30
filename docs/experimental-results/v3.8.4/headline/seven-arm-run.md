# Alloy E-Graph Ablation

- Generated at: `2026-12-30T03:57:18.206556373Z`
- Run ID: `c41948eb-3e07-4d53-97cf-0aa0c1a5fda8`
- Git SHA: `ab4f342b4cdfb487e0c514adb47ce28f8f07c87b` (dirty: false)
- Dataset SHA-256: `12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3`
- Input root: `runs/slot-reuse-20261230T0304Z/producer/classified-data`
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
| raw-egraph | 61598 / 61598 | 4482 | 820 | 18.900 | 18.433 | 3341.756 | 183.700 | 3.612 | 3.730 | 0.061 | 0.041 | 0.143 | 656.553 | 1257.902 | 6.303 |
| raw-egraph-debruijn | 61598 / 61598 | 4482 | 2160 | 19.130 | 18.671 | 3299.178 | 192.040 | 4.393 | 4.553 | 0.074 | 0.049 | 0.176 | 662.368 | 1300.996 | 6.313 |
| java-egglog | 61598 / 61598 | 4482 | 820 | 18.740 | 18.290 | 3367.885 | 186.650 | 3.604 | 3.745 | 0.061 | 0.042 | 0.130 | 603.842 | 1179.188 | 6.163 |
| java-egglog-debruijn | 61598 / 61598 | 4482 | 2160 | 19.160 | 18.701 | 3293.782 | 186.920 | 4.239 | 4.406 | 0.072 | 0.048 | 0.156 | 626.162 | 1231.051 | 6.173 |
| slotted-egraph | 61598 / 61598 | 4482 | 2228 | 19.370 | 18.790 | 3278.173 | 207.650 | 12.721 | 13.219 | 0.215 | 0.108 | 0.456 | 812.386 | 1483.105 | 9.243 |
| canonical | 61598 / 61598 | 4482 | 18778 | 44.250 | 43.825 | 1405.536 | 666.750 | 353.211 | 445.301 | 7.229 | 6.121 | 15.988 | 997.281 | 2123.145 | 1.515 |
| typed-slotted-port-egraph | 61598 / 61598 | 4482 | 18778 | 253.120 | 252.579 | 243.876 | 4170.890 | 3551.053 | 3883.261 | 63.042 | 43.821 | 169.857 | 5417.788 | 6659.898 | 2.890 |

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
- Relative to the full method, the slotted arm uses 0.358% of engine CPU time and 22.269% of maximum RSS. End-to-end wall time is parser-dominated.

## Implementation Tradeoff

The Fast Rewrite IR directly executes the repaired temporal/prenex rewrite system and established metric for high-throughput corpus analysis. The Certificate-Integrated IR checks typed ports, law provenance, binder automorphisms, congruence quiescence, and graph invariants before accepting equality. It therefore provides a stronger fail-closed semantic-assurance boundary while preserving the same repair objective.

On this run, certificate integration costs 5.720x wall time and 10.054x engine CPU, with 3.137x maximum RSS. The Fast Rewrite IR remains an active artifact path for broad experiments; the Certificate-Integrated IR is the audit path when certified admissibility matters more than throughput. Dataset labels and bounded solver checks are empirical evidence, not an unbounded semantic proof.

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
| raw-egraph | 820 | 4.367% | 43.386 | 4.464 | 227.025 | 667.524 |
| raw-egraph-debruijn | 2160 | 11.503% | 112.912 | 11.248 | 491.739 | 1700.113 |
| java-egglog | 820 | 4.367% | 43.757 | 4.393 | 227.497 | 712.084 |
| java-egglog-debruijn | 2160 | 11.503% | 112.735 | 11.556 | 509.533 | 1796.709 |
| slotted-egraph | 2228 | 11.865% | 115.023 | 10.730 | 175.145 | 1538.307 |
| canonical | 18778 | 100.000% | 424.362 | 28.163 | 53.164 | 9056.695 |
| typed-slotted-port-egraph | 18778 | 100.000% | 74.186 | 4.502 | 5.288 | 2887.232 |

## Minimum Edit Distance

For the five retained e-graph baselines, this is the minimum unit-cost rooted-tree edit distance over concrete root witnesses retained during saturation; slotted witnesses are normalized under alpha-renaming and declaration permutation groups, while the two De Bruijn arms index bound variables before e-graph storage and distance. Eclass equality has distance zero. Both canonical arms use the established repair metric. The Certificate-Integrated IR obtains admissible scope and operator alignments from the certified semantic artifact; normalized finite-unfolding keys define equality but are not edited to obtain distance.

| Arm | Pairs | All avg | CORRECT avg | Incorrect avg | P50 | P95 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 | 16.606 | 12.850 | 18.254 | 14 | 37 |
| raw-egraph-debruijn | 61598 | 16.146 | 12.447 | 17.768 | 14 | 36 |
| java-egglog | 61598 | 16.477 | 12.753 | 18.111 | 14 | 36 |
| java-egglog-debruijn | 61598 | 16.018 | 12.359 | 17.623 | 14 | 36 |
| slotted-egraph | 61598 | 16.325 | 12.562 | 17.975 | 14 | 37 |
| canonical | 61598 | 10.781 | 0.000 | 15.509 | 9 | 31 |
| typed-slotted-port-egraph | 61598 | 10.781 | 0.000 | 15.509 | 9 | 31 |

## Relative To Full Method

Ratios below use engine CPU time and maximum RSS; values below 1 use less than the exact typed slotted-port arm.

| Arm | Engine CPU ratio | Max RSS ratio | Representation-unit ratio |
| --- | ---: | ---: | ---: |
| raw-egraph | 0.001 | 0.189 | 1.615 |
| raw-egraph-debruijn | 0.001 | 0.195 | 1.615 |
| java-egglog | 0.001 | 0.177 | 1.579 |
| java-egglog-debruijn | 0.001 | 0.185 | 1.578 |
| slotted-egraph | 0.004 | 0.223 | 1.416 |
| canonical | 0.099 | 0.319 | 1.000 |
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
| raw-egraph | 39.154 | 36.597 | 39.154 | 6453.911 | 38200 |
| raw-egraph-debruijn | 39.142 | 36.604 | 39.142 | 6464.258 | 39776 |
| java-egglog | 38.265 | 35.757 | 38.265 | 6310.733 | 30750 |
| java-egglog-debruijn | 38.250 | 35.762 | 38.250 | 6320.645 | 31990 |
| slotted-egraph | 34.311 | 31.845 | 34.311 | 9465.124 | 41286 |
| canonical | 24.239 | 21.035 | 21.035 | 1551.319 | 12352 |
| typed-slotted-port-egraph | 24.239 | 16.856 | 14.800 | 2959.792 | 19184 |

The structural byte count is an implementation-level estimate for graph objects; Max RSS is the primary measured memory result. Fast Rewrite IR units retain the repaired canonical-form size; Certificate-Integrated IR units count its normalized finite-unfolding key. E-class and e-node columns for the certificate-integrated arm are reachable strict graph counts across both predicates.

## Reproduce

```bash
./scripts/run_egraph_ablation.sh --input runs/slot-reuse-20261230T0304Z/producer/classified-data --output storage/experiments/slot-reuse-20261230T0304Z/headline/artifacts/egraph_ablation --threads 16 --max-heap 6g
```

Use `--limit N` for a smoke run. Use `--report-only` to regenerate the combined JSON, disagreement CSV, and Markdown from retained per-arm files without rerunning the engines.
