# Alloy E-Graph Ablation

- Generated at: `2026-11-28T08:11:13.669530525Z`
- Run ID: `1efb1b08-7544-484e-86d7-81ab6be806b4`
- Git SHA: `9fadcfbc974813d947cd1a4991b407d6d638116e` (dirty: false)
- Dataset SHA-256: `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`
- Input root: `/home/augustus/.local/state/acgn-experiments/v3.4-five-stage-repaired-62tdbh4r/source/classified-data`
- Predicate-pair limit: full corpus
- Deterministic seed: `55520260811`
- Worker threads per arm: 16
- Logical processors: 16
- Thread policy: `min(requested, logical processors, 32)`
- JVM heap cap per arm: `8g`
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

The first five arms use the same `canonical-equivalences-v3-explicit-laws` rule set; only their term/eclass representation differs. The rules are: operator aliases, NOOP elimination, capture-avoiding let beta reduction, implication elimination, iff elimination, formula ITE elimination, boolean constant negation and double negation, De Morgan, atomic negation duals, temporal negation duals, quantifier negation duals, no-to-all-not quantifier expansion, empty quantifier domains, constant quantifier bodies, safe existential-conjunction prenex, safe universal-disjunction prenex, associativity, commutativity, idempotence, boolean identities and annihilators, boolean complements, membership in none/univ, relational union with none, relational intersection with none.

## Runtime And Memory

Each arm ran in a fresh JVM. Wall time, process CPU, and maximum RSS come from `/usr/bin/time -v`; peak used heap is sampled every 10 ms. Engine CPU uses worker-thread CPU counters around representation construction, saturation, and comparison, excluding parsing. Aggregate task time is summed worker latency and may exceed wall time under parallelism.

| Arm | Successful / eligible | AST-same skipped | Equivalent pairs | Process wall s | Dataset wall s | Pairs/s | Process CPU s | Engine CPU s | Aggregate task s | Avg engine ms | P50 ms | P95 ms | Peak heap MiB | Max RSS MiB | Avg structural KiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 / 61598 | 4482 | 820 | 18.500 | 18.008 | 3420.499 | 180.080 | 3.364 | 3.496 | 0.057 | 0.038 | 0.130 | 783.721 | 1463.617 | 6.303 |
| raw-egraph-debruijn | 61598 / 61598 | 4482 | 2160 | 18.510 | 18.050 | 3412.616 | 182.890 | 4.129 | 4.281 | 0.069 | 0.046 | 0.166 | 777.036 | 1470.656 | 6.313 |
| java-egglog | 61598 / 61598 | 4482 | 820 | 18.480 | 18.018 | 3418.782 | 181.110 | 3.258 | 3.358 | 0.055 | 0.038 | 0.118 | 774.744 | 1469.371 | 6.163 |
| java-egglog-debruijn | 61598 / 61598 | 4482 | 2160 | 19.500 | 19.054 | 3232.743 | 191.290 | 4.015 | 4.155 | 0.067 | 0.046 | 0.151 | 718.460 | 1363.504 | 6.172 |
| slotted-egraph | 61598 / 61598 | 4482 | 2228 | 19.860 | 19.271 | 3196.409 | 209.620 | 18.510 | 19.076 | 0.310 | 0.105 | 0.602 | 1065.909 | 1927.461 | 9.243 |
| canonical | 61598 / 61598 | 4482 | 5137 | 27.500 | 27.070 | 2275.493 | 413.460 | 154.131 | 181.939 | 2.954 | 1.927 | 8.311 | 1016.621 | 2102.863 | 1.807 |
| typed-slotted-port-egraph | 61598 / 61598 | 4482 | 5137 | 375.540 | 374.961 | 164.278 | 6042.760 | 5351.670 | 5843.564 | 94.866 | 64.809 | 271.680 | 6321.753 | 8604.727 | 3.332 |

## Slotted zero coverage

PASSED across 2228 required zero pairs.

- canonical lost 0, added 2909 correct zeros, and found 0 incorrect zeros.
- typed-slotted-port-egraph lost 0, added 2909 correct zeros, and found 0 incorrect zeros.

Exact loss and incorrect-zero paths are recorded in `comparison.json`.

## Observations

- De Bruijn storage adds 1340 zero-distance pairs to the fixed-arity arm, with 0 losses.
- Variadic egglog encoding adds 0 zero-distance pairs over the fixed-arity e-graph, with 0 losses.
- De Bruijn storage adds 1340 zero-distance pairs to the variadic egglog arm, with 0 losses.
- Under De Bruijn storage, variadic egglog encoding adds 0 pairs over the fixed-arity arm, with 0 losses.
- Slot-aware shapes add 71 pairs over the De Bruijn egglog arm, with 3 losses.
- The Fast Rewrite IR adds 2909 zeroes over slotted storage and loses 0.
- The Certificate-Integrated IR adds 0 zeroes over the Fast Rewrite IR and loses 0. Its zero set contains 0 predicates labeled incorrect; the slotted arm contains 0.
- Relative to the full method, the slotted arm uses 0.346% of engine CPU time and 22.400% of maximum RSS. End-to-end wall time is parser-dominated.

## Implementation Tradeoff

The Fast Rewrite IR directly executes the repaired temporal/prenex rewrite system and established metric for high-throughput corpus analysis. The Certificate-Integrated IR checks typed ports, law provenance, binder automorphisms, congruence quiescence, and graph invariants before accepting equality. It therefore provides a stronger fail-closed semantic-assurance boundary while preserving the same repair objective.

On this run, certificate integration costs 13.656x wall time and 34.722x engine CPU, with 4.092x maximum RSS. The Fast Rewrite IR remains an active artifact path for broad experiments; the Certificate-Integrated IR is the audit path when certified admissibility matters more than throughput. Dataset labels and bounded solver checks are empirical evidence, not an unbounded semantic proof.

## Agreement With Dataset Labels

`Equivalent` means eclass equality or canonical distance zero; it is not an additional SAT proof. The dataset's `CORRECT` label is the positive semantic-equivalence class, and every other status is negative.

| Arm | CORRECT zero / CORRECT | CORRECT coverage | Incorrect zero / incorrect | Incorrect zero rate |
| --- | ---: | ---: | ---: | ---: |
| raw-egraph | 820 / 19212 | 4.268% | 0 / 42386 | 0.000% |
| raw-egraph-debruijn | 2160 / 19212 | 11.243% | 0 / 42386 | 0.000% |
| java-egglog | 820 / 19212 | 4.268% | 0 / 42386 | 0.000% |
| java-egglog-debruijn | 2160 / 19212 | 11.243% | 0 / 42386 | 0.000% |
| slotted-egraph | 2228 / 19212 | 11.597% | 0 / 42386 | 0.000% |
| canonical | 5137 / 19212 | 26.738% | 0 / 42386 | 0.000% |
| typed-slotted-port-egraph | 5137 / 19212 | 26.738% | 0 / 42386 | 0.000% |

## Equivalent Discovery Efficiency

A found semantic equivalent is a zero-distance pair carrying the dataset's SAT-validated `CORRECT` label. Rates therefore exclude zero-distance pairs from incorrect classes.

| Arm | Found equivalents | CORRECT coverage | Found / wall s | Found / process CPU s | Found / engine CPU s | Found / GiB max RSS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 820 | 4.268% | 44.324 | 4.554 | 243.727 | 573.702 |
| raw-egraph-debruijn | 2160 | 11.243% | 116.694 | 11.810 | 523.184 | 1503.982 |
| java-egglog | 820 | 4.268% | 44.372 | 4.528 | 251.718 | 571.455 |
| java-egglog-debruijn | 2160 | 11.243% | 110.769 | 11.292 | 537.991 | 1622.174 |
| slotted-egraph | 2228 | 11.597% | 112.185 | 10.629 | 120.368 | 1183.667 |
| canonical | 5137 | 26.738% | 186.800 | 12.424 | 33.329 | 2501.488 |
| typed-slotted-port-egraph | 5137 | 26.738% | 13.679 | 0.850 | 0.960 | 611.325 |

## Minimum Edit Distance

For the five retained e-graph baselines, this is the minimum unit-cost rooted-tree edit distance over concrete root witnesses retained during saturation; slotted witnesses are normalized under alpha-renaming and declaration permutation groups, while the two De Bruijn arms index bound variables before e-graph storage and distance. Eclass equality has distance zero. Both canonical arms use the established repair metric. The Certificate-Integrated IR obtains admissible scope and operator alignments from the certified semantic artifact; normalized finite-unfolding keys define equality but are not edited to obtain distance.

| Arm | Pairs | All avg | CORRECT avg | Incorrect avg | P50 | P95 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 | 16.606 | 12.906 | 18.283 | 14 | 37 |
| raw-egraph-debruijn | 61598 | 16.145 | 12.508 | 17.794 | 14 | 36 |
| java-egglog | 61598 | 16.477 | 12.811 | 18.139 | 14 | 36 |
| java-egglog-debruijn | 61598 | 16.018 | 12.422 | 17.648 | 14 | 36 |
| slotted-egraph | 61598 | 16.324 | 12.638 | 17.995 | 14 | 37 |
| canonical | 61598 | 13.471 | 8.468 | 15.739 | 11 | 33 |
| typed-slotted-port-egraph | 61598 | 13.471 | 8.468 | 15.739 | 11 | 33 |

## Relative To Full Method

Ratios below use engine CPU time and maximum RSS; values below 1 use less than the exact typed slotted-port arm.

| Arm | Engine CPU ratio | Max RSS ratio | Representation-unit ratio |
| --- | ---: | ---: | ---: |
| raw-egraph | 0.001 | 0.170 | 1.354 |
| raw-egraph-debruijn | 0.001 | 0.171 | 1.354 |
| java-egglog | 0.001 | 0.171 | 1.323 |
| java-egglog-debruijn | 0.001 | 0.158 | 1.323 |
| slotted-egraph | 0.003 | 0.224 | 1.187 |
| canonical | 0.029 | 0.244 | 1.000 |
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
| slotted-egraph -> canonical | 2228 | 2909 | 0 |
| canonical -> typed-slotted-port-egraph | 5137 | 0 | 0 |

## Representation

| Arm | Avg units | Avg eclasses | Avg enodes | Avg estimated bytes | Peak estimated bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| raw-egraph | 39.154 | 36.596 | 39.154 | 6453.876 | 38200 |
| raw-egraph-debruijn | 39.142 | 36.604 | 39.142 | 6464.223 | 39776 |
| java-egglog | 38.265 | 35.757 | 38.265 | 6310.699 | 30750 |
| java-egglog-debruijn | 38.250 | 35.761 | 38.250 | 6320.611 | 31990 |
| slotted-egraph | 34.311 | 31.844 | 34.311 | 9465.067 | 41286 |
| canonical | 28.916 | 24.923 | 24.923 | 1850.612 | 12480 |
| typed-slotted-port-egraph | 28.916 | 18.834 | 16.394 | 3411.745 | 17264 |

The structural byte count is an implementation-level estimate for graph objects; Max RSS is the primary measured memory result. Fast Rewrite IR units retain the repaired canonical-form size; Certificate-Integrated IR units count its normalized finite-unfolding key. E-class and e-node columns for the certificate-integrated arm are reachable strict graph counts across both predicates.

## Reproduce

```bash
./scripts/run_egraph_ablation.sh --input /home/augustus/.local/state/acgn-experiments/v3.4-five-stage-repaired-62tdbh4r/source/classified-data --output /home/augustus/.local/state/acgn-experiments/v3.4-five-stage-repaired-62tdbh4r/run/artifacts/egraph_ablation --threads 16 --max-heap 8g
```

Use `--limit N` for a smoke run. Use `--report-only` to regenerate the combined JSON, disagreement CSV, and Markdown from retained per-arm files without rerunning the engines.
