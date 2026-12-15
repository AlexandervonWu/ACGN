# Targeted Equivalence Capability Benchmark

- Generated at: `2026-12-15T04:27:49.934007998Z`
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
| raw-egraph | 61598 | 820 / 18778 (4.37%) | 0 | 16.606172 |
| raw-egraph-debruijn | 61598 | 2160 / 18778 (11.50%) | 0 | 16.145346 |
| java-egglog | 61598 | 820 / 18778 (4.37%) | 0 | 16.476882 |
| java-egglog-debruijn | 61598 | 2160 / 18778 (11.50%) | 0 | 16.017825 |
| slotted-egraph | 61598 | 2228 / 18778 (11.86%) | 0 | 16.324296 |
| canonical | 61598 | 18778 / 18778 (100.00%) | 0 | 10.700201 |
| typed-slotted-port-egraph | 61598 | 18778 / 18778 (100.00%) | 0 | 10.700201 |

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
| alpha | raw-egraph | 3.868000 / 4 / 4 | 0.094388 | 0.107406 | 42.930000 | 7175.720000 |
| alpha | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.077044 | 0.079464 | 28.930000 | 4810.456000 |
| alpha | java-egglog | 3.868000 / 4 / 4 | 0.093504 | 0.102754 | 41.146000 | 6888.612000 |
| alpha | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.084732 | 0.093470 | 27.322000 | 4547.004000 |
| alpha | slotted-egraph | 0.000000 / 0 / 0 | 0.265559 | 0.285185 | 25.322000 | 6995.652000 |
| alpha | canonical | 0.000000 / 0 / 0 | 5.282897 | 6.101861 | 30.984000 | 1982.976000 |
| alpha | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 52.889526 | 58.100719 | 30.984000 | 3879.616000 |
| aci | raw-egraph | 0.000000 / 0 / 0 | 0.035304 | 0.038708 | 24.282000 | 3963.340000 |
| aci | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.040832 | 0.045363 | 24.282000 | 3963.340000 |
| aci | java-egglog | 0.000000 / 0 / 0 | 0.032557 | 0.034300 | 22.490000 | 3670.452000 |
| aci | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.037849 | 0.038834 | 22.490000 | 3670.452000 |
| aci | slotted-egraph | 0.000000 / 0 / 0 | 0.071527 | 0.075507 | 20.988000 | 5562.028000 |
| aci | canonical | 0.000000 / 0 / 0 | 8.224848 | 8.921938 | 22.424000 | 1435.136000 |
| aci | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 38.444773 | 42.565035 | 22.424000 | 3153.408000 |
| binder_permutation | raw-egraph | 5.402000 / 4 / 7 | 0.039591 | 0.040588 | 45.000000 | 7441.324000 |
| binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.040877 | 0.040942 | 42.416000 | 7013.464000 |
| binder_permutation | java-egglog | 5.402000 / 4 / 7 | 0.034464 | 0.035303 | 42.220000 | 6990.872000 |
| binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.040236 | 0.041986 | 39.636000 | 6563.012000 |
| binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.146285 | 0.154923 | 23.364000 | 6573.936000 |
| binder_permutation | canonical | 0.000000 / 0 / 0 | 4.692502 | 5.860859 | 36.956000 | 2365.184000 |
| binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 78.975838 | 88.637353 | 36.956000 | 4229.504000 |
| safe_prenex | raw-egraph | 0.000000 / 0 / 0 | 0.028283 | 0.029131 | 31.302000 | 5104.408000 |
| safe_prenex | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.033216 | 0.033277 | 32.302000 | 5282.408000 |
| safe_prenex | java-egglog | 0.000000 / 0 / 0 | 0.023319 | 0.023397 | 30.150000 | 4915.740000 |
| safe_prenex | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.029230 | 0.030213 | 31.150000 | 5093.740000 |
| safe_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.063762 | 0.065296 | 27.282000 | 7335.988000 |
| safe_prenex | canonical | 0.000000 / 0 / 0 | 3.029602 | 4.387355 | 29.788000 | 1906.432000 |
| safe_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 37.913386 | 40.386688 | 29.788000 | 3820.928000 |
| logical_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.121541 | 0.124317 | 54.366000 | 8745.864000 |
| logical_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.104144 | 0.106445 | 54.698000 | 8804.960000 |
| logical_normalization | java-egglog | 0.000000 / 0 / 0 | 0.076531 | 0.077709 | 43.914000 | 7086.600000 |
| logical_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.064835 | 0.065132 | 44.246000 | 7145.696000 |
| logical_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.156050 | 0.160128 | 43.900000 | 11520.772000 |
| logical_normalization | canonical | 0.000000 / 0 / 0 | 4.073626 | 5.214819 | 29.740000 | 1903.360000 |
| logical_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 44.333676 | 48.215427 | 29.740000 | 3967.360000 |
| temporal_normalization | raw-egraph | 0.000000 / 0 / 0 | 0.038815 | 0.038856 | 47.680000 | 7673.580000 |
| temporal_normalization | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.041082 | 0.042083 | 47.680000 | 7673.580000 |
| temporal_normalization | java-egglog | 0.000000 / 0 / 0 | 0.030397 | 0.031524 | 42.552000 | 6853.288000 |
| temporal_normalization | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.034624 | 0.036289 | 42.552000 | 6853.288000 |
| temporal_normalization | slotted-egraph | 0.000000 / 0 / 0 | 0.081413 | 0.082829 | 42.552000 | 10852.056000 |
| temporal_normalization | canonical | 0.000000 / 0 / 0 | 2.912036 | 4.192906 | 29.860000 | 1911.040000 |
| temporal_normalization | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 29.299283 | 30.996722 | 29.860000 | 3919.488000 |
| alpha_ac | raw-egraph | 2.752000 / 3 / 3 | 0.054047 | 0.055043 | 43.436000 | 7221.940000 |
| alpha_ac | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.058667 | 0.060362 | 35.500000 | 5868.196000 |
| alpha_ac | java-egglog | 2.752000 / 3 / 3 | 0.047508 | 0.048370 | 40.278000 | 6713.732000 |
| alpha_ac | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.059589 | 0.060889 | 32.650000 | 5401.276000 |
| alpha_ac | slotted-egraph | 0.000000 / 0 / 0 | 0.100496 | 0.101591 | 28.650000 | 7850.116000 |
| alpha_ac | canonical | 0.000000 / 0 / 0 | 5.409968 | 6.307041 | 34.228000 | 2190.592000 |
| alpha_ac | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 52.614544 | 57.718191 | 34.228000 | 4387.712000 |
| alpha_binder_permutation | raw-egraph | 3.912000 / 4 / 4 | 0.036583 | 0.037500 | 39.018000 | 6470.300000 |
| alpha_binder_permutation | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.051705 | 0.053640 | 36.930000 | 6095.780000 |
| alpha_binder_permutation | java-egglog | 3.912000 / 4 / 4 | 0.031754 | 0.033473 | 37.234000 | 6183.192000 |
| alpha_binder_permutation | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.056820 | 0.107009 | 35.146000 | 5808.672000 |
| alpha_binder_permutation | slotted-egraph | 0.000000 / 0 / 0 | 0.097054 | 0.101693 | 23.366000 | 6484.736000 |
| alpha_binder_permutation | canonical | 0.000000 / 0 / 0 | 4.218927 | 5.394590 | 30.984000 | 1982.976000 |
| alpha_binder_permutation | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 53.158473 | 58.167826 | 30.984000 | 3879.616000 |
| binder_permutation_prenex | raw-egraph | 3.824000 / 4 / 4 | 0.053373 | 0.054283 | 41.754000 | 6874.484000 |
| binder_permutation_prenex | raw-egraph-debruijn | 1.912000 / 2 / 2 | 0.057013 | 0.057831 | 39.754000 | 6534.484000 |
| binder_permutation_prenex | java-egglog | 3.824000 / 4 / 4 | 0.045843 | 0.046968 | 39.970000 | 6587.376000 |
| binder_permutation_prenex | java-egglog-debruijn | 1.912000 / 2 / 2 | 0.052766 | 0.055176 | 37.970000 | 6247.376000 |
| binder_permutation_prenex | slotted-egraph | 0.000000 / 0 / 0 | 0.096603 | 0.096813 | 26.322000 | 7306.640000 |
| binder_permutation_prenex | canonical | 0.000000 / 0 / 0 | 3.762090 | 4.942269 | 30.896000 | 1977.344000 |
| binder_permutation_prenex | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 52.021171 | 56.318170 | 30.896000 | 3864.128000 |
| ac_logical | raw-egraph | 0.000000 / 0 / 0 | 0.245611 | 0.291601 | 61.436000 | 9846.644000 |
| ac_logical | raw-egraph-debruijn | 0.000000 / 0 / 0 | 0.321370 | 0.360876 | 61.436000 | 9846.644000 |
| ac_logical | java-egglog | 0.000000 / 0 / 0 | 0.212866 | 0.247072 | 45.252000 | 7277.316000 |
| ac_logical | java-egglog-debruijn | 0.000000 / 0 / 0 | 0.233511 | 0.270661 | 45.252000 | 7277.316000 |
| ac_logical | slotted-egraph | 0.000000 / 0 / 0 | 0.443826 | 0.519636 | 45.252000 | 11819.572000 |
| ac_logical | canonical | 0.000000 / 0 / 0 | 19.343407 | 22.487921 | 25.248000 | 1615.872000 |
| ac_logical | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 48.524809 | 55.649871 | 25.248000 | 3532.672000 |
| mixed | raw-egraph | 3.504000 / 4 / 4 | 0.281451 | 0.287325 | 105.326000 | 17062.264000 |
| mixed | raw-egraph-debruijn | 1.752000 / 2 / 2 | 0.338886 | 0.348454 | 103.326000 | 16722.264000 |
| mixed | java-egglog | 3.504000 / 4 / 4 | 0.110203 | 0.111383 | 77.766000 | 12675.312000 |
| mixed | java-egglog-debruijn | 1.752000 / 2 / 2 | 0.126901 | 0.132161 | 75.766000 | 12335.312000 |
| mixed | slotted-egraph | 0.000000 / 0 / 0 | 0.234235 | 0.242058 | 65.520000 | 18233.896000 |
| mixed | canonical | 0.000000 / 0 / 0 | 5.032540 | 6.049521 | 37.448000 | 2396.672000 |
| mixed | typed-slotted-port-egraph | 0.000000 / 0 / 0 | 69.049673 | 76.007322 | 37.448000 | 4815.232000 |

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
