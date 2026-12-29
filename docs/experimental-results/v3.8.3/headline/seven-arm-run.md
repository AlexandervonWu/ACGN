# Alloy E-Graph Ablation

- Generated at: `2026-12-29T13:35:41.092355690Z`
- Run ID: `ee5342e8-cdc9-4894-910f-8ebf27cae0da`
- Git SHA: `4806008e6eebc2dea9cad349f6bde258850dd7e6` (dirty: false)
- Dataset SHA-256: `12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3`
- Input root: `runs/v3.8.3-headline-20261229T1303Z/producer/classified-data`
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
| raw-egraph | 61598 / 61598 | 4482 | 820 | 18.700 | 18.232 | 3378.540 | 187.280 | 3.583 | 3.699 | 0.060 | 0.042 | 0.141 | 718.691 | 1368.824 | 6.303 |
| raw-egraph-debruijn | 61598 / 61598 | 4482 | 2160 | 18.960 | 18.520 | 3325.981 | 192.250 | 4.698 | 4.831 | 0.078 | 0.051 | 0.188 | 724.919 | 1398.254 | 6.313 |
| java-egglog | 61598 / 61598 | 4482 | 820 | 18.560 | 18.088 | 3405.495 | 187.220 | 3.478 | 3.608 | 0.059 | 0.041 | 0.127 | 595.238 | 1158.570 | 6.163 |
| java-egglog-debruijn | 61598 / 61598 | 4482 | 2160 | 18.660 | 18.196 | 3385.256 | 187.990 | 4.442 | 4.570 | 0.074 | 0.050 | 0.164 | 729.988 | 1402.918 | 6.173 |
| slotted-egraph | 61598 / 61598 | 4482 | 2228 | 19.340 | 18.736 | 3287.720 | 204.320 | 12.788 | 13.275 | 0.216 | 0.107 | 0.479 | 834.229 | 1656.434 | 9.243 |
| canonical | 61598 / 61598 | 4482 | 18778 | 44.110 | 43.661 | 1410.813 | 670.580 | 359.691 | 449.874 | 7.303 | 6.119 | 16.231 | 971.663 | 1999.215 | 1.515 |
| typed-slotted-port-egraph | 61598 / 61598 | 4482 | 18778 | 256.260 | 255.721 | 240.880 | 4237.490 | 3583.103 | 3930.975 | 63.817 | 44.627 | 171.031 | 5405.420 | 6756.914 | 2.890 |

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
- Relative to the full method, the slotted arm uses 0.357% of engine CPU time and 24.515% of maximum RSS. End-to-end wall time is parser-dominated.

## Implementation Tradeoff

The Fast Rewrite IR directly executes the repaired temporal/prenex rewrite system and established metric for high-throughput corpus analysis. The Certificate-Integrated IR checks typed ports, law provenance, binder automorphisms, congruence quiescence, and graph invariants before accepting equality. It therefore provides a stronger fail-closed semantic-assurance boundary while preserving the same repair objective.

On this run, certificate integration costs 5.810x wall time and 9.962x engine CPU, with 3.380x maximum RSS. The Fast Rewrite IR remains an active artifact path for broad experiments; the Certificate-Integrated IR is the audit path when certified admissibility matters more than throughput. Dataset labels and bounded solver checks are empirical evidence, not an unbounded semantic proof.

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
| raw-egraph | 820 | 4.367% | 43.850 | 4.378 | 228.874 | 613.432 |
| raw-egraph-debruijn | 2160 | 11.503% | 113.924 | 11.235 | 459.752 | 1581.859 |
| java-egglog | 820 | 4.367% | 44.181 | 4.380 | 235.779 | 724.755 |
| java-egglog-debruijn | 2160 | 11.503% | 115.756 | 11.490 | 486.222 | 1576.600 |
| slotted-egraph | 2228 | 11.865% | 115.202 | 10.904 | 174.226 | 1377.340 |
| canonical | 18778 | 100.000% | 425.708 | 28.003 | 52.206 | 9618.112 |
| typed-slotted-port-egraph | 18778 | 100.000% | 73.277 | 4.431 | 5.241 | 2845.777 |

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
| raw-egraph | 0.001 | 0.203 | 1.615 |
| raw-egraph-debruijn | 0.001 | 0.207 | 1.615 |
| java-egglog | 0.001 | 0.171 | 1.579 |
| java-egglog-debruijn | 0.001 | 0.208 | 1.578 |
| slotted-egraph | 0.004 | 0.245 | 1.416 |
| canonical | 0.100 | 0.296 | 1.000 |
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
./scripts/run_egraph_ablation.sh --input runs/v3.8.3-headline-20261229T1303Z/producer/classified-data --output storage/experiments/v3.8.3-headline-20261229T1303Z/headline/artifacts/egraph_ablation --threads 16 --max-heap 6g
```

Use `--limit N` for a smoke run. Use `--report-only` to regenerate the combined JSON, disagreement CSV, and Markdown from retained per-arm files without rerunning the engines.
