# Targeted Equivalence Capability Benchmark

- Generated at: `2026-11-28T08:12:46.012573278Z`
- RNG seed: `55520260811`
- Valid, parser-AST-different pairs: 5500
- Ground truth: equivalence by construction using only the implemented rule set
- Seed source: zero-parameter predicates from Alloy4Fun `CORRECT` folders

Dataset labels and generated ground truth are distinct: `CORRECT` is used only to select real seed predicates; benchmark equivalence follows from each recorded transformation and side condition.

## Recovery By Family

| Transformation family | raw-egraph | raw-egraph-debruijn | java-egglog | java-egglog-debruijn | slotted-egraph | canonical | typed-slotted-port-egraph |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Alpha-equivalence | 0/500 (0.00%) | 500/500 (100.00%) | 0/500 (0.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Associativity / commutativity / idempotence | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Binder-block permutations | 1/500 (0.20%) | 22/500 (4.40%) | 1/500 (0.20%) | 22/500 (4.40%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Safe prenex transformations | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Negation / logical normalization | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Temporal normalization | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Composed: alpha + AC | 0/500 (0.00%) | 500/500 (100.00%) | 0/500 (0.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Composed: alpha + binder permutation | 0/500 (0.00%) | 22/500 (4.40%) | 0/500 (0.00%) | 22/500 (4.40%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Composed: binder permutation + prenex | 22/500 (4.40%) | 22/500 (4.40%) | 22/500 (4.40%) | 22/500 (4.40%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Composed: AC + logical normalization | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| Composed: mixed 2-4 transformations | 62/500 (12.40%) | 62/500 (12.40%) | 62/500 (12.40%) | 62/500 (12.40%) | 500/500 (100.00%) | 500/500 (100.00%) | 500/500 (100.00%) |
| All composed families | 584/2500 (23.36%) | 1106/2500 (44.24%) | 584/2500 (23.36%) | 1106/2500 (44.24%) | 2500/2500 (100.00%) | 2500/2500 (100.00%) | 2500/2500 (100.00%) |
| All families | 2585/5500 (47.00%) | 3628/5500 (65.96%) | 2585/5500 (47.00%) | 3628/5500 (65.96%) | 5500/5500 (100.00%) | 5500/5500 (100.00%) | 5500/5500 (100.00%) |

## Expected Capability Boundary

Expectations are annotations only and do not affect generation or evaluation. Observed first means the earliest listed arm with 100% recovery.

| Transformation | Expected first capable | Observed first capable | Match | Failures at expected arm |
| --- | --- | --- | --- | ---: |
| Alpha-equivalence | raw-egraph-debruijn | raw-egraph-debruijn | yes | 0 |
| Associativity / commutativity / idempotence | raw-egraph | raw-egraph | yes | 0 |
| Binder-block permutations | slotted-egraph | slotted-egraph | yes | 0 |
| Safe prenex transformations | raw-egraph | raw-egraph | yes | 0 |
| Negation / logical normalization | raw-egraph | raw-egraph | yes | 0 |
| Temporal normalization | raw-egraph | raw-egraph | yes | 0 |
| Composed: alpha + AC | raw-egraph-debruijn | raw-egraph-debruijn | yes | 0 |
| Composed: alpha + binder permutation | slotted-egraph | slotted-egraph | yes | 0 |
| Composed: binder permutation + prenex | slotted-egraph | slotted-egraph | yes | 0 |
| Composed: AC + logical normalization | raw-egraph | raw-egraph | yes | 0 |
| Composed: mixed 2-4 transformations | slotted-egraph | slotted-egraph | yes | 0 |

## Natural-Corpus Context

The generated benchmark isolates specific capabilities; the natural corpus reflects their observed mixture and prevalence.

| Arm | Successful pairs | CORRECT zero coverage | Incorrect zeroes | Avg distance |
| --- | ---: | ---: | ---: | ---: |
| raw-egraph | 61598 | 820 / 19212 (4.27%) | 0 | 16.606172 |
| raw-egraph-debruijn | 61598 | 2160 / 19212 (11.24%) | 0 | 16.145346 |
| java-egglog | 61598 | 820 / 19212 (4.27%) | 0 | 16.476882 |
| java-egglog-debruijn | 61598 | 2160 / 19212 (11.24%) | 0 | 16.017825 |
| slotted-egraph | 61598 | 2228 / 19212 (11.60%) | 0 | 16.324296 |
| canonical | 61598 | 5137 / 19212 (26.74%) | 0 | 13.470778 |
| typed-slotted-port-egraph | 61598 | 5137 / 19212 (26.74%) | 0 | 13.470778 |

## Bounded Soundness Sanity Check

- Sampled family/subtype cases: 29
- Conclusive failures: 0
- Completed bounded temporal checks: 8
- Inconclusive checks: 0
- Raw solver-reported counterexamples among inconclusive checks: 0

Only completed checks contribute bounded evidence, not semantic proofs. Inconclusive checks remain unresolved; backend notes and per-command bounds are retained in `SOUNDNESS.md` and `soundness.csv`.

## Distance And Cost

Wall time below is aggregate per-pair engine latency; CPU is summed worker-thread CPU. Process RSS belongs to the separate full-corpus ablation.

| Family | Arm | Avg / P50 / P95 distance | Engine CPU s | Aggregate engine wall s | Avg representation units | Avg estimated bytes |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| alpha | raw-egraph | 3.868000 / 4 / 4 | 0.075574 | 0.079438 | 42.930000 | 7175.808000 |
| alpha | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.057828 | 0.058619 | 28.930000 | 4810.544000 |
| alpha | java-egglog | 3.868000 / 4 / 4 | 0.070102 | 0.075536 | 41.146000 | 6888.700000 |
| alpha | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.051503 | 0.053967 | 27.322000 | 4547.092000 |
| alpha | slotted-egraph | 0.000000 / 0 / 0 | 0.311331 | 0.327505 | 25.322000 | 6995.740000 |
| alpha | canonical | 0.000000 / 0 / 0 | 7.271095 | 7.539760 | 30.984000 | 1982.976000 |
| alpha | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 49.790402 | 54.362351 | 30.984000 | 3879.616000 |
| aci | raw-egraph | 0.000000 / 0 / 0 | 0.033735 | 0.034814 | 24.282000 | 3963.400000 |
| aci | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.035368 | 0.038286 | 24.282000 | 3963.400000 |
| aci | java-egglog | 0.000000 / 0 / 0 | 0.032764 | 0.033459 | 22.490000 | 3670.512000 |
| aci | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.035017 | 0.037352 | 22.490000 | 3670.512000 |
| aci | slotted-egraph | 0.000000 / 0 / 0 | 0.073872 | 0.076488 | 20.988000 | 5562.088000 |
| aci | canonical | 0.000000 / 0 / 0 | 3.244838 | 3.564953 | 22.424000 | 1435.136000 |
| aci | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 31.378363 | 34.309564 | 22.424000 | 3153.408000 |
| binder_permutation | raw-egraph | 5.402000 / 4 / 7 | 0.036100 | 0.038339 | 45.000000 | 7441.452000 |
| binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.036526 | 0.038051 | 42.416000 | 7013.592000 |
| binder_permutation | java-egglog | 5.402000 / 4 / 7 | 0.032635 | 0.032696 | 42.220000 | 6991.000000 |
| binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.035228 | 0.035252 | 39.636000 | 6563.140000 |
| binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.116018 | 0.121305 | 23.364000 | 6574.064000 |
| binder_permutation | canonical | 0.000000 / 0 / 0 | 1.688891 | 2.022370 | 36.956000 | 2365.184000 |
| binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 74.371777 | 82.416898 | 36.956000 | 4229.504000 |
| safe_prenex | raw-egraph | 0.000000 / 0 / 0 | 0.023617 | 0.024488 | 31.302000 | 5104.504000 |
| safe_prenex | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.028669 | 0.029546 | 32.302000 | 5282.504000 |
| safe_prenex | java-egglog | 0.000000 / 0 / 0 | 0.022762 | 0.025192 | 30.150000 | 4915.836000 |
| safe_prenex | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.025102 | 0.025126 | 31.150000 | 5093.836000 |
| safe_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.052578 | 0.052689 | 27.282000 | 7336.084000 |
| safe_prenex | canonical | 0.000000 / 0 / 0 | 1.023522 | 1.428630 | 29.788000 | 1906.432000 |
| safe_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 35.358413 | 37.305749 | 29.788000 | 3820.928000 |
| logical_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.084783 | 0.088340 | 54.366000 | 8745.900000 |
| logical_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.083910 | 0.084756 | 54.698000 | 8804.996000 |
| logical_normalization | java-egglog | 0.000000 / 0 / 0 | 0.060602 | 0.063458 | 43.914000 | 7086.636000 |
| logical_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.061419 | 0.064000 | 44.246000 | 7145.732000 |
| logical_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.157899 | 0.163375 | 43.900000 | 11520.808000 |
| logical_normalization | canonical | 0.000000 / 0 / 0 | 1.705619 | 2.078542 | 29.740000 | 1903.360000 |
| logical_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 40.685843 | 43.848462 | 29.740000 | 3967.360000 |
| temporal_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.035409 | 0.036974 | 47.680000 | 7673.660000 |
| temporal_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.041054 | 0.041154 | 47.680000 | 7673.660000 |
| temporal_normalization | java-egglog | 0.000000 / 0 / 0 | 0.031966 | 0.033619 | 42.552000 | 6853.368000 |
| temporal_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.033789 | 0.033819 | 42.552000 | 6853.368000 |
| temporal_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.071829 | 0.072897 | 42.552000 | 10852.136000 |
| temporal_normalization | canonical | 0.000000 / 0 / 0 | 1.377826 | 1.751217 | 29.860000 | 1911.040000 |
| temporal_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 27.056305 | 28.442063 | 29.860000 | 3919.488000 |
| alpha_ac | raw-egraph | 2.752000 / 3 / 3 | 0.043197 | 0.043908 | 43.436000 | 7221.936000 |
| alpha_ac | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.047485 | 0.048388 | 35.500000 | 5868.192000 |
| alpha_ac | java-egglog | 2.752000 / 3 / 3 | 0.042276 | 0.043125 | 40.278000 | 6713.728000 |
| alpha_ac | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.039856 | 0.039898 | 32.650000 | 5401.272000 |
| alpha_ac | slotted-egraph | 0.000000 / 0 / 0 | 0.086295 | 0.086424 | 28.650000 | 7850.112000 |
| alpha_ac | canonical | 0.000000 / 0 / 0 | 2.218463 | 2.597968 | 34.228000 | 2190.592000 |
| alpha_ac | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 48.699920 | 52.952804 | 34.228000 | 4387.712000 |
| alpha_binder_permutation | raw-egraph | 3.912000 / 4 / 4 | 0.030939 | 0.032355 | 39.018000 | 6470.400000 |
| alpha_binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.041620 | 0.042707 | 36.930000 | 6095.880000 |
| alpha_binder_permutation | java-egglog | 3.912000 / 4 / 4 | 0.028690 | 0.028859 | 37.234000 | 6183.292000 |
| alpha_binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.040478 | 0.041028 | 35.146000 | 5808.772000 |
| alpha_binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.088011 | 0.091259 | 23.366000 | 6484.836000 |
| alpha_binder_permutation | canonical | 0.000000 / 0 / 0 | 1.481523 | 1.883470 | 30.984000 | 1982.976000 |
| alpha_binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 48.949856 | 53.035733 | 30.984000 | 3879.616000 |
| binder_permutation_prenex | raw-egraph | 3.824000 / 4 / 4 | 0.045890 | 0.046712 | 41.754000 | 6874.504000 |
| binder_permutation_prenex | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.052008 | 0.052134 | 39.754000 | 6534.504000 |
| binder_permutation_prenex | java-egglog | 3.824000 / 4 / 4 | 0.043861 | 0.044928 | 39.970000 | 6587.396000 |
| binder_permutation_prenex | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.044378 | 0.044480 | 37.970000 | 6247.396000 |
| binder_permutation_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.089012 | 0.090387 | 26.322000 | 7306.660000 |
| binder_permutation_prenex | canonical | 0.000000 / 0 / 0 | 1.398886 | 1.790206 | 30.896000 | 1977.344000 |
| binder_permutation_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 48.393033 | 51.956934 | 30.896000 | 3864.128000 |
| ac_logical | raw-egraph | 0.000000 / 0 / 0 | 0.264143 | 0.309905 | 61.436000 | 9846.796000 |
| ac_logical | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.220960 | 0.249288 | 61.436000 | 9846.796000 |
| ac_logical | java-egglog | 0.000000 / 0 / 0 | 0.193912 | 0.239614 | 45.252000 | 7277.468000 |
| ac_logical | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.196895 | 0.238855 | 45.252000 | 7277.468000 |
| ac_logical | slotted-egraph | 0.000000 / 0 / 0 | 0.393002 | 0.428856 | 45.252000 | 11819.724000 |
| ac_logical | canonical | 0.000000 / 0 / 0 | 7.872251 | 8.723705 | 25.248000 | 1615.872000 |
| ac_logical | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 41.205435 | 45.748673 | 25.248000 | 3532.672000 |
| mixed | raw-egraph | 3.504000 / 4 / 4 | 0.268004 | 0.269777 | 105.326000 | 17062.340000 |
| mixed | raw-egraph-debruijn | 1.752000 / 2 / 2 | 0.249560 | 0.251570 | 103.326000 | 16722.340000 |
| mixed | java-egglog | 3.504000 / 4 / 4 | 0.166467 | 0.174175 | 77.766000 | 12675.388000 |
| mixed | java-egglog-debruijn | 1.752000 / 2 / 2 | 0.120026 | 0.122035 | 75.766000 | 12335.388000 |
| mixed | slotted-egraph | 0.000000 / 0 / 0 | 0.213854 | 0.218714 | 65.520000 | 18233.972000 |
| mixed | canonical | 0.000000 / 0 / 0 | 1.869869 | 2.379014 | 37.448000 | 2396.672000 |
| mixed | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 64.278375 | 70.136908 | 37.448000 | 4815.232000 |

## Pair-Level Transitions

| Family | Transition | Retained | Newly zero | No longer zero |
| --- | --- | ---: | ---: | ---: |
| alpha | raw-egraph -> raw-egraph-debruijn | 0 | 500 | 0 |
| alpha | raw-egraph -> java-egglog | 0 | 0 | 0 |
| alpha | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| alpha | java-egglog -> java-egglog-debruijn | 0 | 500 | 0 |
| alpha | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| alpha | slotted-egraph -> canonical | 500 | 0 | 0 |
| alpha | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| aci | raw-egraph -> raw-egraph-debruijn | 500 | 0 | 0 |
| aci | raw-egraph -> java-egglog | 500 | 0 | 0 |
| aci | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| aci | java-egglog -> java-egglog-debruijn | 500 | 0 | 0 |
| aci | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| aci | slotted-egraph -> canonical | 500 | 0 | 0 |
| aci | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| binder_permutation | raw-egraph -> raw-egraph-debruijn | 1 | 21 | 0 |
| binder_permutation | raw-egraph -> java-egglog | 1 | 0 | 0 |
| binder_permutation | raw-egraph-debruijn -> java-egglog-debruijn | 22 | 0 | 0 |
| binder_permutation | java-egglog -> java-egglog-debruijn | 1 | 21 | 0 |
| binder_permutation | java-egglog-debruijn -> slotted-egraph | 22 | 478 | 0 |
| binder_permutation | slotted-egraph -> canonical | 500 | 0 | 0 |
| binder_permutation | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| safe_prenex | raw-egraph -> raw-egraph-debruijn | 500 | 0 | 0 |
| safe_prenex | raw-egraph -> java-egglog | 500 | 0 | 0 |
| safe_prenex | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| safe_prenex | java-egglog -> java-egglog-debruijn | 500 | 0 | 0 |
| safe_prenex | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| safe_prenex | slotted-egraph -> canonical | 500 | 0 | 0 |
| safe_prenex | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| logical_normalization | raw-egraph -> raw-egraph-debruijn | 500 | 0 | 0 |
| logical_normalization | raw-egraph -> java-egglog | 500 | 0 | 0 |
| logical_normalization | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| logical_normalization | java-egglog -> java-egglog-debruijn | 500 | 0 | 0 |
| logical_normalization | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| logical_normalization | slotted-egraph -> canonical | 500 | 0 | 0 |
| logical_normalization | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| temporal_normalization | raw-egraph -> raw-egraph-debruijn | 500 | 0 | 0 |
| temporal_normalization | raw-egraph -> java-egglog | 500 | 0 | 0 |
| temporal_normalization | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| temporal_normalization | java-egglog -> java-egglog-debruijn | 500 | 0 | 0 |
| temporal_normalization | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| temporal_normalization | slotted-egraph -> canonical | 500 | 0 | 0 |
| temporal_normalization | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| alpha_ac | raw-egraph -> raw-egraph-debruijn | 0 | 500 | 0 |
| alpha_ac | raw-egraph -> java-egglog | 0 | 0 | 0 |
| alpha_ac | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| alpha_ac | java-egglog -> java-egglog-debruijn | 0 | 500 | 0 |
| alpha_ac | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| alpha_ac | slotted-egraph -> canonical | 500 | 0 | 0 |
| alpha_ac | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| alpha_binder_permutation | raw-egraph -> raw-egraph-debruijn | 0 | 22 | 0 |
| alpha_binder_permutation | raw-egraph -> java-egglog | 0 | 0 | 0 |
| alpha_binder_permutation | raw-egraph-debruijn -> java-egglog-debruijn | 22 | 0 | 0 |
| alpha_binder_permutation | java-egglog -> java-egglog-debruijn | 0 | 22 | 0 |
| alpha_binder_permutation | java-egglog-debruijn -> slotted-egraph | 22 | 478 | 0 |
| alpha_binder_permutation | slotted-egraph -> canonical | 500 | 0 | 0 |
| alpha_binder_permutation | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| binder_permutation_prenex | raw-egraph -> raw-egraph-debruijn | 22 | 0 | 0 |
| binder_permutation_prenex | raw-egraph -> java-egglog | 22 | 0 | 0 |
| binder_permutation_prenex | raw-egraph-debruijn -> java-egglog-debruijn | 22 | 0 | 0 |
| binder_permutation_prenex | java-egglog -> java-egglog-debruijn | 22 | 0 | 0 |
| binder_permutation_prenex | java-egglog-debruijn -> slotted-egraph | 22 | 478 | 0 |
| binder_permutation_prenex | slotted-egraph -> canonical | 500 | 0 | 0 |
| binder_permutation_prenex | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| ac_logical | raw-egraph -> raw-egraph-debruijn | 500 | 0 | 0 |
| ac_logical | raw-egraph -> java-egglog | 500 | 0 | 0 |
| ac_logical | raw-egraph-debruijn -> java-egglog-debruijn | 500 | 0 | 0 |
| ac_logical | java-egglog -> java-egglog-debruijn | 500 | 0 | 0 |
| ac_logical | java-egglog-debruijn -> slotted-egraph | 500 | 0 | 0 |
| ac_logical | slotted-egraph -> canonical | 500 | 0 | 0 |
| ac_logical | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |
| mixed | raw-egraph -> raw-egraph-debruijn | 62 | 0 | 0 |
| mixed | raw-egraph -> java-egglog | 62 | 0 | 0 |
| mixed | raw-egraph-debruijn -> java-egglog-debruijn | 62 | 0 | 0 |
| mixed | java-egglog -> java-egglog-debruijn | 62 | 0 | 0 |
| mixed | java-egglog-debruijn -> slotted-egraph | 62 | 438 | 0 |
| mixed | slotted-egraph -> canonical | 500 | 0 | 0 |
| mixed | canonical -> typed-slotted-port-egraph | 500 | 0 | 0 |

## Generation Skips

No generation attempts were skipped.

## Reproduce

```bash
./scripts/run_capability_benchmark.sh --dataset classified-data --output capability_benchmark --target 500 --seed 55520260811
```
