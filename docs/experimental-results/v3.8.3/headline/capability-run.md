# Targeted Equivalence Capability Benchmark

- Generated at: `2026-12-29T13:37:11.836445943Z`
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
| raw-egraph | 61598 | 820 / 18778 (4.37%) | 0 | 16.606481 |
| raw-egraph-debruijn | 61598 | 2160 / 18778 (11.50%) | 0 | 16.145687 |
| java-egglog | 61598 | 820 / 18778 (4.37%) | 0 | 16.477191 |
| java-egglog-debruijn | 61598 | 2160 / 18778 (11.50%) | 0 | 16.018166 |
| slotted-egraph | 61598 | 2228 / 18778 (11.86%) | 0 | 16.324686 |
| canonical | 61598 | 18778 / 18778 (100.00%) | 0 | 10.780918 |
| typed-slotted-port-egraph | 61598 | 18778 / 18778 (100.00%) | 0 | 10.780918 |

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
| alpha | raw-egraph | 3.868000 / 4 / 4 | 0.095138 | 0.102714 | 42.930000 | 7175.720000 |
| alpha | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.067928 | 0.069506 | 28.930000 | 4810.456000 |
| alpha | java-egglog | 3.868000 / 4 / 4 | 0.098061 | 0.113504 | 41.146000 | 6888.612000 |
| alpha | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.065594 | 0.067693 | 27.322000 | 4547.004000 |
| alpha | slotted-egraph | 0.000000 / 0 / 0 | 0.235215 | 0.243429 | 25.322000 | 6995.652000 |
| alpha | canonical | 0.000000 / 0 / 0 | 6.011963 | 6.730602 | 30.984000 | 1982.976000 |
| alpha | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 34.864295 | 38.283175 | 30.984000 | 3879.616000 |
| aci | raw-egraph | 0.000000 / 0 / 0 | 0.030521 | 0.031748 | 24.282000 | 3963.340000 |
| aci | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.034344 | 0.035948 | 24.282000 | 3963.340000 |
| aci | java-egglog | 0.000000 / 0 / 0 | 0.035219 | 0.037095 | 22.490000 | 3670.452000 |
| aci | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.036045 | 0.038619 | 22.490000 | 3670.452000 |
| aci | slotted-egraph | 0.000000 / 0 / 0 | 0.075333 | 0.084523 | 20.988000 | 5562.028000 |
| aci | canonical | 0.000000 / 0 / 0 | 7.792902 | 8.563521 | 22.424000 | 1435.136000 |
| aci | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 24.473992 | 26.433713 | 22.424000 | 3153.408000 |
| binder_permutation | raw-egraph | 5.402000 / 4 / 7 | 0.036497 | 0.037417 | 45.000000 | 7441.324000 |
| binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.039242 | 0.039280 | 42.416000 | 7013.464000 |
| binder_permutation | java-egglog | 5.402000 / 4 / 7 | 0.045398 | 0.048563 | 42.220000 | 6990.872000 |
| binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.039426 | 0.039539 | 39.636000 | 6563.012000 |
| binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.089853 | 0.090271 | 23.364000 | 6573.936000 |
| binder_permutation | canonical | 0.000000 / 0 / 0 | 4.514697 | 5.442425 | 36.956000 | 2365.184000 |
| binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 43.715616 | 48.417708 | 36.956000 | 4229.504000 |
| safe_prenex | raw-egraph | 0.000000 / 0 / 0 | 0.025863 | 0.025899 | 31.302000 | 5104.408000 |
| safe_prenex | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.030659 | 0.030729 | 32.302000 | 5282.408000 |
| safe_prenex | java-egglog | 0.000000 / 0 / 0 | 0.023731 | 0.024522 | 30.150000 | 4915.740000 |
| safe_prenex | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.029911 | 0.030983 | 31.150000 | 5093.740000 |
| safe_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.052040 | 0.052091 | 27.282000 | 7335.988000 |
| safe_prenex | canonical | 0.000000 / 0 / 0 | 2.854873 | 4.151153 | 29.788000 | 1906.432000 |
| safe_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 22.271741 | 23.418310 | 29.788000 | 3820.928000 |
| logical_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.110992 | 0.118815 | 54.366000 | 8745.864000 |
| logical_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.087099 | 0.089003 | 54.698000 | 8804.960000 |
| logical_normalization | java-egglog | 0.000000 / 0 / 0 | 0.052485 | 0.055988 | 43.914000 | 7086.600000 |
| logical_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.060005 | 0.063279 | 44.246000 | 7145.696000 |
| logical_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.132106 | 0.134566 | 43.900000 | 11520.772000 |
| logical_normalization | canonical | 0.000000 / 0 / 0 | 4.047261 | 5.244700 | 29.740000 | 1903.360000 |
| logical_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 25.956081 | 27.857552 | 29.740000 | 3967.360000 |
| temporal_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.036632 | 0.037673 | 47.680000 | 7673.580000 |
| temporal_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.041806 | 0.043793 | 47.680000 | 7673.580000 |
| temporal_normalization | java-egglog | 0.000000 / 0 / 0 | 0.032277 | 0.032305 | 42.552000 | 6853.288000 |
| temporal_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.034933 | 0.035035 | 42.552000 | 6853.288000 |
| temporal_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.067172 | 0.068130 | 42.552000 | 10852.056000 |
| temporal_normalization | canonical | 0.000000 / 0 / 0 | 2.679545 | 4.051394 | 29.860000 | 1911.040000 |
| temporal_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 17.616351 | 18.568214 | 29.860000 | 3919.488000 |
| alpha_ac | raw-egraph | 2.752000 / 3 / 3 | 0.048119 | 0.048909 | 43.436000 | 7221.940000 |
| alpha_ac | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.051239 | 0.053780 | 35.500000 | 5868.196000 |
| alpha_ac | java-egglog | 2.752000 / 3 / 3 | 0.046261 | 0.047117 | 40.278000 | 6713.732000 |
| alpha_ac | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.047979 | 0.049241 | 32.650000 | 5401.276000 |
| alpha_ac | slotted-egraph | 0.000000 / 0 / 0 | 0.083568 | 0.088917 | 28.650000 | 7850.116000 |
| alpha_ac | canonical | 0.000000 / 0 / 0 | 5.687011 | 6.678585 | 34.228000 | 2190.592000 |
| alpha_ac | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 32.651135 | 35.370428 | 34.228000 | 4387.712000 |
| alpha_binder_permutation | raw-egraph | 3.912000 / 4 / 4 | 0.031079 | 0.031850 | 39.018000 | 6470.300000 |
| alpha_binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.044126 | 0.044398 | 36.930000 | 6095.780000 |
| alpha_binder_permutation | java-egglog | 3.912000 / 4 / 4 | 0.033879 | 0.035196 | 37.234000 | 6183.192000 |
| alpha_binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.044474 | 0.044852 | 35.146000 | 5808.672000 |
| alpha_binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.085206 | 0.093239 | 23.366000 | 6484.736000 |
| alpha_binder_permutation | canonical | 0.000000 / 0 / 0 | 4.386194 | 5.232052 | 30.984000 | 1982.976000 |
| alpha_binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 30.237962 | 33.057943 | 30.984000 | 3879.616000 |
| binder_permutation_prenex | raw-egraph | 3.824000 / 4 / 4 | 0.048699 | 0.050280 | 41.754000 | 6874.484000 |
| binder_permutation_prenex | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.056510 | 0.057638 | 39.754000 | 6534.484000 |
| binder_permutation_prenex | java-egglog | 3.824000 / 4 / 4 | 0.043698 | 0.045698 | 39.970000 | 6587.376000 |
| binder_permutation_prenex | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.050998 | 0.051948 | 37.970000 | 6247.376000 |
| binder_permutation_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.086481 | 0.091274 | 26.322000 | 7306.640000 |
| binder_permutation_prenex | canonical | 0.000000 / 0 / 0 | 3.728944 | 4.934729 | 30.896000 | 1977.344000 |
| binder_permutation_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 29.012093 | 30.906508 | 30.896000 | 3864.128000 |
| ac_logical | raw-egraph | 0.000000 / 0 / 0 | 0.302811 | 0.332480 | 61.436000 | 9846.644000 |
| ac_logical | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.269480 | 0.317165 | 61.436000 | 9846.644000 |
| ac_logical | java-egglog | 0.000000 / 0 / 0 | 0.198060 | 0.251170 | 45.252000 | 7277.316000 |
| ac_logical | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.219414 | 0.281776 | 45.252000 | 7277.316000 |
| ac_logical | slotted-egraph | 0.000000 / 0 / 0 | 0.404976 | 0.492226 | 45.252000 | 11819.572000 |
| ac_logical | canonical | 0.000000 / 0 / 0 | 19.001063 | 21.808698 | 25.248000 | 1615.872000 |
| ac_logical | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 37.843781 | 43.064001 | 25.248000 | 3532.672000 |
| mixed | raw-egraph | 3.504000 / 4 / 4 | 0.266024 | 0.268640 | 105.326000 | 17062.264000 |
| mixed | raw-egraph-debruijn | 1.752000 / 2 / 2 | 0.358942 | 0.360090 | 103.326000 | 16722.264000 |
| mixed | java-egglog | 3.504000 / 4 / 4 | 0.104792 | 0.107249 | 77.766000 | 12675.312000 |
| mixed | java-egglog-debruijn | 1.752000 / 2 / 2 | 0.126512 | 0.132083 | 75.766000 | 12335.312000 |
| mixed | slotted-egraph | 0.000000 / 0 / 0 | 0.182293 | 0.186093 | 65.520000 | 18233.896000 |
| mixed | canonical | 0.000000 / 0 / 0 | 4.659650 | 5.896206 | 37.448000 | 2396.672000 |
| mixed | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 39.125613 | 42.556709 | 37.448000 | 4815.232000 |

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
