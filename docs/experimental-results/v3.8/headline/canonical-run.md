# Canonical Rewrite Distance Summary

DIAGNOSTIC ONLY: bounded native operation replay; unchecked pairs are not matches. Public certification and publication remain BLOCKED.

- Input root: `/home/augustus/.codex/worktrees/v38-normalization/ACGN/classified-data`
- Thread count: 16
- Memory-intensive worker limit: 14
- Maximum JVM heap bytes: 6442450944
- Certificate-Integrated IR engine: `CanonicalAlloyPipeline` (`canonical-alloy-pipeline-v46-predicate-rules`)
- Fast Rewrite IR engine: `Canonical` / `CanonicalDistance`
- Exact graph: `TypedSlottedPortEGraph`; invariants: `strict-every-transition`; certificates: required
- Primary metric: established repair metric over the certified quotient; compatibility manifest ID `certified-fast-rewrite-repair-distance-v37-predicate-rules`
- Canonical representative TED retained only as baseline: `canonical-representative-ted-v1`
- Co-maintained Fast Rewrite IR metric retained as a differential oracle: yes
- Total files: 66080
- Native operation replay coverage (not certification): {"schema":"acgn-native-operation-comparison-v1","mismatches":0,"uncheckedReasons":{},"examples":[],"invalidReplay":0,"unchecked":0,"matched":61598,"attempted":61598,"certificationStatus":"BLOCKED","errors":0,"coverageUnit":"completed pair comparison attempts; workers may finish ahead of ordered result writing"}
- Successful distances: 61598
- Skipped identical raw AST predicate pairs: 4482
- Failures: 0
- Average Certificate-Integrated IR repair distance: 10.700201
- Average canonical representative TED baseline: 25.303792
- Average Fast Rewrite IR distance: 10.700201
- Average predicate-body Levenshtein distance: 39.261064
- Average raw AST tree distance: 17.086902
- Average raw AST size: 19.668561
- Average Certificate-Integrated IR repair observation size: 14.828485
- Average canonical representative tree size: 27.644972
- Average Fast Rewrite IR NormalForm size: 14.828485
- Average normalized predicate-body Levenshtein distance: 0.547644
- Average normalized raw AST distance: 0.833664
- Average normalized Certificate-Integrated IR distance: 0.571088
- Average normalized canonical representative TED: 0.736788
- Average normalized Fast Rewrite IR distance: 0.571088
- CORRECT models with canonical distance 0 and raw AST distance > 0: 18778
- Incorrect zero-distance merges: 0
- Inexact alpha searches: 0
- Average certified repair metric time: 73.689653 ms
- Average canonical representative TED time: 0.279572 ms
- Min distance: 0
- Max distance: 161

## Repair Observation Compression

Compression rate is `100 * (raw AST size - repair observation size) / raw AST size`. Negative values indicate expansion. Sizes are for the student predicate associated with the directory label; identical-AST pairs are excluded.

| Problem class | Correctness division | Models | Avg raw AST size | Avg repair observation size | Compression rate |
| --- | --- | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 25.447524 | 20.396816 | 19.847540% |
| classroom_fol | CORRECT | 1592 | 17.467965 | 7.697864 | 55.931533% |
| classroom_fol | OVERCONSTRAINED | 400 | 20.580000 | 16.855000 | 18.100097% |
| classroom_fol | UNDERCONSTRAINED | 315 | 26.463492 | 19.050794 | 28.011036% |
| classroom_rl | BOTH | 1219 | 14.843314 | 13.105004 | 11.711064% |
| classroom_rl | CORRECT | 1086 | 11.427256 | 8.176796 | 28.444803% |
| classroom_rl | OVERCONSTRAINED | 567 | 12.328042 | 11.417989 | 7.381974% |
| classroom_rl | UNDERCONSTRAINED | 511 | 15.185910 | 12.661448 | 16.623711% |
| coursesNew | BOTH | 1804 | 23.079268 | 19.751663 | 14.418158% |
| coursesNew | CORRECT | 1273 | 18.127258 | 7.490181 | 58.680014% |
| coursesNew | OVERCONSTRAINED | 345 | 17.965217 | 12.052174 | 32.913843% |
| coursesNew | UNDERCONSTRAINED | 1499 | 21.880587 | 18.183456 | 16.896857% |
| coursesOld | BOTH | 4001 | 23.503624 | 21.167958 | 9.937472% |
| coursesOld | CORRECT | 2137 | 16.018250 | 7.697239 | 51.947066% |
| coursesOld | OVERCONSTRAINED | 764 | 18.000000 | 14.509162 | 19.393543% |
| coursesOld | UNDERCONSTRAINED | 2586 | 21.310131 | 17.507347 | 17.844959% |
| cv_v1 | BOTH | 258 | 20.422481 | 18.228682 | 10.742076% |
| cv_v1 | CORRECT | 106 | 18.990566 | 11.292453 | 40.536513% |
| cv_v1 | OVERCONSTRAINED | 225 | 21.773333 | 17.457778 | 19.820372% |
| cv_v1 | UNDERCONSTRAINED | 219 | 15.365297 | 14.388128 | 6.359584% |
| cv_v2 | BOTH | 71 | 27.169014 | 27.450704 | -1.036807% |
| cv_v2 | CORRECT | 57 | 20.421053 | 18.631579 | 8.762887% |
| cv_v2 | OVERCONSTRAINED | 105 | 25.980952 | 26.447619 | -1.796188% |
| cv_v2 | UNDERCONSTRAINED | 40 | 22.900000 | 23.900000 | -4.366812% |
| graphs | BOTH | 361 | 12.340720 | 11.853186 | 3.950617% |
| graphs | CORRECT | 819 | 13.411477 | 7.067155 | 47.305171% |
| graphs | OVERCONSTRAINED | 645 | 13.258915 | 11.306977 | 14.721703% |
| graphs | UNDERCONSTRAINED | 327 | 12.926606 | 10.149847 | 21.480956% |
| lts | BOTH | 555 | 15.396396 | 14.120721 | 8.285547% |
| lts | CORRECT | 244 | 14.840164 | 11.327869 | 23.667495% |
| lts | OVERCONSTRAINED | 461 | 13.800434 | 11.715835 | 15.105313% |
| lts | UNDERCONSTRAINED | 256 | 15.472656 | 12.535156 | 18.985105% |
| productionLineNew | BOTH | 666 | 21.001502 | 17.418919 | 17.058697% |
| productionLineNew | CORRECT | 647 | 18.819165 | 8.622875 | 54.180355% |
| productionLineNew | OVERCONSTRAINED | 338 | 20.973373 | 18.032544 | 14.021724% |
| productionLineNew | UNDERCONSTRAINED | 575 | 20.852174 | 16.480000 | 20.967473% |
| productionLine_v1 | BOTH | 107 | 14.280374 | 12.140187 | 14.986911% |
| productionLine_v1 | CORRECT | 144 | 14.173611 | 9.944444 | 29.838315% |
| productionLine_v1 | OVERCONSTRAINED | 101 | 15.405941 | 13.029703 | 15.424165% |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 7.960784 | 7.228758 | 9.195402% |
| productionLine_v2 | BOTH | 870 | 20.481609 | 17.268966 | 15.685504% |
| productionLine_v2 | CORRECT | 1123 | 19.479964 | 9.659840 | 50.411410% |
| productionLine_v2 | OVERCONSTRAINED | 638 | 21.119122 | 18.517241 | 12.320024% |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 19.884824 | 16.369919 | 17.676320% |
| socialMedia | BOTH | 4982 | 24.202328 | 19.106584 | 21.054770% |
| socialMedia | CORRECT | 4524 | 18.702918 | 8.597922 | 54.028979% |
| socialMedia | OVERCONSTRAINED | 1597 | 24.428929 | 20.223544 | 17.214775% |
| socialMedia | UNDERCONSTRAINED | 2897 | 22.478771 | 17.089748 | 23.973833% |
| trainStationNew | BOTH | 2449 | 19.565129 | 18.256840 | 6.686841% |
| trainStationNew | CORRECT | 1461 | 15.455852 | 8.919233 | 42.292193% |
| trainStationNew | OVERCONSTRAINED | 697 | 17.823529 | 16.261119 | 8.765999% |
| trainStationNew | UNDERCONSTRAINED | 1310 | 13.964885 | 11.950382 | 14.425495% |
| trainStationOld | BOTH | 362 | 20.497238 | 21.649171 | -5.619946% |
| trainStationOld | CORRECT | 97 | 14.608247 | 12.319588 | 15.666902% |
| trainStationOld | OVERCONSTRAINED | 209 | 13.827751 | 15.870813 | -14.775087% |
| trainStationOld | UNDERCONSTRAINED | 208 | 19.437500 | 17.024038 | 12.416522% |
| trash_fol | BOTH | 377 | 12.641910 | 9.946950 | 21.317667% |
| trash_fol | CORRECT | 1648 | 11.344660 | 5.538835 | 51.176722% |
| trash_fol | OVERCONSTRAINED | 217 | 13.382488 | 11.400922 | 14.807163% |
| trash_fol | UNDERCONSTRAINED | 123 | 16.430894 | 12.162602 | 25.977239% |
| trash_ltl | BOTH | 1488 | 11.636425 | 14.521505 | -24.793532% |
| trash_ltl | CORRECT | 814 | 11.040541 | 11.751843 | -6.442639% |
| trash_ltl | OVERCONSTRAINED | 586 | 10.762799 | 13.196246 | -22.609799% |
| trash_ltl | UNDERCONSTRAINED | 842 | 10.895487 | 12.204276 | -12.012208% |
| trash_rl | BOTH | 591 | 8.737733 | 8.592217 | 1.665376% |
| trash_rl | CORRECT | 1006 | 8.505964 | 5.948310 | 30.068949% |
| trash_rl | OVERCONSTRAINED | 335 | 8.226866 | 8.161194 | 0.798258% |
| trash_rl | UNDERCONSTRAINED | 134 | 13.477612 | 11.179104 | 17.054264% |

## Distance Averages Overall And By Problem Class And Status

Raw columns use edit-distance units. Relative columns divide each distance by the larger corresponding representation of the student-oracle pair: body characters for Levenshtein, raw AST nodes for AST distance, and canonical-form size for canonical distance. Identical raw-AST pairs skipped by the test are excluded.

| Problem class | Semantic correctness class | Comparisons | Avg Levenshtein | Avg raw AST | Avg Fast Rewrite IR | Avg representative TED | Avg Certificate-Integrated IR | Avg relative Levenshtein | Avg relative raw AST | Avg relative Fast Rewrite IR | Avg relative representative TED | Avg relative Certificate-Integrated IR |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **All problem classes** | **All statuses** | **61598** | **39.261064** | **17.086902** | **10.700201** | **25.303792** | **10.700201** | **0.547644** | **0.833664** | **0.571088** | **0.736788** | **0.571088** |
| classroom_fol | BOTH | 1696 | 54.403302 | 23.034788 | 19.231132 | 41.234080 | 19.231132 | 0.624351 | 0.887834 | 0.901169 | 1.120832 | 0.901169 |
| classroom_fol | CORRECT | 1592 | 33.713568 | 14.506281 | 0.000000 | 0.000000 | 0.000000 | 0.535383 | 0.839303 | 0.000000 | 0.000000 | 0.000000 |
| classroom_fol | OVERCONSTRAINED | 400 | 48.215000 | 18.472500 | 15.757500 | 34.325000 | 15.757500 | 0.603278 | 0.849395 | 0.835158 | 1.052772 | 0.835158 |
| classroom_fol | UNDERCONSTRAINED | 315 | 56.187302 | 22.580952 | 18.285714 | 39.549206 | 18.285714 | 0.603433 | 0.837339 | 0.868929 | 1.037748 | 0.868929 |
| classroom_rl | BOTH | 1219 | 35.016407 | 13.497129 | 11.685808 | 27.660377 | 11.685808 | 0.574684 | 0.803115 | 0.813254 | 1.090235 | 0.813254 |
| classroom_rl | CORRECT | 1086 | 20.139963 | 8.533149 | 0.000000 | 0.000000 | 0.000000 | 0.435722 | 0.697248 | 0.000000 | 0.000000 | 0.000000 |
| classroom_rl | OVERCONSTRAINED | 567 | 25.469136 | 10.532628 | 10.465608 | 27.111111 | 10.465608 | 0.493046 | 0.733931 | 0.764450 | 1.091109 | 0.764450 |
| classroom_rl | UNDERCONSTRAINED | 511 | 30.636008 | 12.084149 | 11.430528 | 26.700587 | 11.430528 | 0.494193 | 0.714320 | 0.767441 | 0.964423 | 0.767441 |
| coursesNew | BOTH | 1804 | 53.810976 | 23.125277 | 18.486696 | 43.208426 | 18.486696 | 0.614691 | 0.941762 | 0.899364 | 1.114955 | 0.899364 |
| coursesNew | CORRECT | 1273 | 38.026709 | 15.994501 | 0.000000 | 0.000000 | 0.000000 | 0.585537 | 0.893377 | 0.000000 | 0.000000 | 0.000000 |
| coursesNew | OVERCONSTRAINED | 345 | 42.565217 | 17.115942 | 8.924638 | 19.866667 | 8.924638 | 0.668904 | 0.922953 | 0.584110 | 0.735942 | 0.584110 |
| coursesNew | UNDERCONSTRAINED | 1499 | 44.663109 | 19.890594 | 16.492328 | 39.625751 | 16.492328 | 0.532148 | 0.858340 | 0.873599 | 1.119457 | 0.873599 |
| coursesOld | BOTH | 4001 | 57.329168 | 23.793302 | 19.725069 | 46.583854 | 19.725069 | 0.614074 | 0.925301 | 0.887684 | 1.110887 | 0.887684 |
| coursesOld | CORRECT | 2137 | 38.057089 | 14.669630 | 0.000000 | 0.000000 | 0.000000 | 0.591751 | 0.892821 | 0.000000 | 0.000000 | 0.000000 |
| coursesOld | OVERCONSTRAINED | 764 | 46.435864 | 18.356021 | 11.191099 | 26.506545 | 11.191099 | 0.647224 | 0.919863 | 0.613306 | 0.804852 | 0.613306 |
| coursesOld | UNDERCONSTRAINED | 2586 | 47.269528 | 19.358469 | 15.955530 | 38.417633 | 15.955530 | 0.531373 | 0.814446 | 0.857844 | 1.125260 | 0.857844 |
| cv_v1 | BOTH | 258 | 53.255814 | 24.891473 | 20.038760 | 49.348837 | 20.038760 | 0.661750 | 0.948298 | 0.856538 | 1.082984 | 0.856538 |
| cv_v1 | CORRECT | 106 | 27.886792 | 15.877358 | 0.000000 | 0.000000 | 0.000000 | 0.405510 | 0.719290 | 0.000000 | 0.000000 | 0.000000 |
| cv_v1 | OVERCONSTRAINED | 225 | 48.715556 | 22.284444 | 17.906667 | 45.320000 | 17.906667 | 0.591220 | 0.844972 | 0.854706 | 1.098883 | 0.854706 |
| cv_v1 | UNDERCONSTRAINED | 219 | 44.013699 | 18.602740 | 13.757991 | 33.730594 | 13.757991 | 0.687474 | 0.900143 | 0.734612 | 0.943260 | 0.734612 |
| cv_v2 | BOTH | 71 | 59.929577 | 34.309859 | 36.112676 | 77.591549 | 36.112676 | 0.599896 | 1.025868 | 1.025167 | 1.111255 | 1.025167 |
| cv_v2 | CORRECT | 57 | 30.473684 | 17.140351 | 0.000000 | 0.000000 | 0.000000 | 0.430811 | 0.762514 | 0.000000 | 0.000000 | 0.000000 |
| cv_v2 | OVERCONSTRAINED | 105 | 53.790476 | 30.571429 | 31.257143 | 71.609524 | 31.257143 | 0.572770 | 0.992836 | 0.953571 | 1.105001 | 0.953571 |
| cv_v2 | UNDERCONSTRAINED | 40 | 51.525000 | 29.625000 | 31.450000 | 66.150000 | 31.450000 | 0.590867 | 1.066017 | 1.027746 | 1.112374 | 1.027746 |
| graphs | BOTH | 361 | 24.570637 | 12.360111 | 10.024931 | 25.116343 | 10.024931 | 0.648332 | 0.920265 | 0.771950 | 1.033115 | 0.771950 |
| graphs | CORRECT | 819 | 25.186813 | 11.379731 | 0.000000 | 0.000000 | 0.000000 | 0.594985 | 0.797840 | 0.000000 | 0.000000 | 0.000000 |
| graphs | OVERCONSTRAINED | 645 | 17.427907 | 10.218605 | 9.020155 | 24.886822 | 9.020155 | 0.479910 | 0.713761 | 0.710843 | 1.035911 | 0.710843 |
| graphs | UNDERCONSTRAINED | 327 | 24.654434 | 12.232416 | 8.541284 | 20.804281 | 8.541284 | 0.617738 | 0.877620 | 0.725731 | 0.984551 | 0.725731 |
| lts | BOTH | 555 | 50.536937 | 26.234234 | 17.688288 | 33.821622 | 17.688288 | 0.641920 | 0.923262 | 0.888260 | 1.084327 | 0.888260 |
| lts | CORRECT | 244 | 29.438525 | 14.200820 | 0.000000 | 0.000000 | 0.000000 | 0.544868 | 0.736516 | 0.000000 | 0.000000 | 0.000000 |
| lts | OVERCONSTRAINED | 461 | 47.015184 | 23.555315 | 14.338395 | 30.134490 | 14.338395 | 0.616150 | 0.860810 | 0.783215 | 1.075437 | 0.783215 |
| lts | UNDERCONSTRAINED | 256 | 39.046875 | 19.738281 | 13.597656 | 29.976563 | 13.597656 | 0.559382 | 0.784899 | 0.775118 | 1.053895 | 0.775118 |
| productionLineNew | BOTH | 666 | 44.803303 | 20.330330 | 15.867868 | 39.530030 | 15.867868 | 0.505750 | 0.870483 | 0.848986 | 1.106454 | 0.848986 |
| productionLineNew | CORRECT | 647 | 34.255023 | 14.959815 | 0.000000 | 0.000000 | 0.000000 | 0.446794 | 0.743375 | 0.000000 | 0.000000 | 0.000000 |
| productionLineNew | OVERCONSTRAINED | 338 | 40.218935 | 18.150888 | 15.911243 | 36.254438 | 15.911243 | 0.465074 | 0.783436 | 0.856176 | 1.075283 | 0.856176 |
| productionLineNew | UNDERCONSTRAINED | 575 | 45.422609 | 22.299130 | 15.448696 | 39.866087 | 15.448696 | 0.523683 | 0.942820 | 0.831238 | 1.101200 | 0.831238 |
| productionLine_v1 | BOTH | 107 | 32.962617 | 15.785047 | 11.355140 | 28.252336 | 11.355140 | 0.531859 | 0.904081 | 0.847412 | 1.095185 | 0.847412 |
| productionLine_v1 | CORRECT | 144 | 24.138889 | 11.902778 | 0.000000 | 0.000000 | 0.000000 | 0.435161 | 0.765945 | 0.000000 | 0.000000 | 0.000000 |
| productionLine_v1 | OVERCONSTRAINED | 101 | 27.722772 | 14.029703 | 11.455446 | 28.584158 | 11.455446 | 0.450655 | 0.784019 | 0.818963 | 1.100308 | 0.818963 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 24.973856 | 9.032680 | 7.202614 | 18.163399 | 7.202614 | 0.578122 | 0.708447 | 0.754322 | 1.003390 | 0.754322 |
| productionLine_v2 | BOTH | 870 | 44.462069 | 19.970115 | 15.602299 | 36.545977 | 15.602299 | 0.499213 | 0.853255 | 0.841064 | 1.061641 | 0.841064 |
| productionLine_v2 | CORRECT | 1123 | 40.527159 | 16.896705 | 0.000000 | 0.000000 | 0.000000 | 0.477562 | 0.760163 | 0.000000 | 0.000000 | 0.000000 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 45.692790 | 19.641066 | 15.962382 | 36.617555 | 15.962382 | 0.495962 | 0.844679 | 0.834376 | 1.035746 | 0.834376 |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 46.418699 | 20.081301 | 14.443089 | 34.154472 | 14.443089 | 0.540464 | 0.880986 | 0.759742 | 1.020544 | 0.759742 |
| socialMedia | BOTH | 4982 | 50.487756 | 22.307507 | 17.572059 | 42.979727 | 17.572059 | 0.581993 | 0.859294 | 0.861983 | 1.118907 | 0.861983 |
| socialMedia | CORRECT | 4524 | 28.658930 | 14.899867 | 0.000000 | 0.000000 | 0.000000 | 0.418803 | 0.695219 | 0.000000 | 0.000000 | 0.000000 |
| socialMedia | OVERCONSTRAINED | 1597 | 46.153413 | 22.495304 | 18.489668 | 44.906700 | 18.489668 | 0.543362 | 0.841129 | 0.855661 | 1.125531 | 0.855661 |
| socialMedia | UNDERCONSTRAINED | 2897 | 43.703141 | 18.847428 | 15.496030 | 38.526061 | 15.496030 | 0.533307 | 0.785929 | 0.839765 | 1.101618 | 0.839765 |
| trainStationNew | BOTH | 2449 | 42.564312 | 17.185790 | 15.726827 | 39.329114 | 15.726827 | 0.579591 | 0.811713 | 0.821641 | 1.057571 | 0.821641 |
| trainStationNew | CORRECT | 1461 | 25.922656 | 11.212868 | 0.000000 | 0.000000 | 0.000000 | 0.465273 | 0.655160 | 0.000000 | 0.000000 | 0.000000 |
| trainStationNew | OVERCONSTRAINED | 697 | 33.845050 | 15.397418 | 13.971306 | 34.545194 | 13.971306 | 0.507995 | 0.768915 | 0.825491 | 1.099171 | 0.825491 |
| trainStationNew | UNDERCONSTRAINED | 1310 | 27.528244 | 11.036641 | 11.058779 | 26.373282 | 11.058779 | 0.509974 | 0.684148 | 0.808286 | 1.027110 | 0.808286 |
| trainStationOld | BOTH | 362 | 56.801105 | 29.301105 | 27.350829 | 58.986188 | 27.350829 | 0.633667 | 1.058430 | 0.898709 | 1.011468 | 0.898709 |
| trainStationOld | CORRECT | 97 | 28.391753 | 13.680412 | 0.000000 | 0.000000 | 0.000000 | 0.511358 | 0.866851 | 0.000000 | 0.000000 | 0.000000 |
| trainStationOld | OVERCONSTRAINED | 209 | 37.248804 | 17.148325 | 14.655502 | 32.124402 | 14.655502 | 0.570652 | 1.016066 | 0.727278 | 0.965165 | 0.727278 |
| trainStationOld | UNDERCONSTRAINED | 208 | 47.057692 | 21.807692 | 16.908654 | 37.769231 | 16.908654 | 0.600710 | 0.976000 | 0.781944 | 0.921300 | 0.781944 |
| trash_fol | BOTH | 377 | 27.262599 | 11.514589 | 7.599469 | 18.352785 | 7.599469 | 0.613723 | 0.916050 | 0.693889 | 0.981972 | 0.693889 |
| trash_fol | CORRECT | 1648 | 26.213592 | 11.074636 | 0.000000 | 0.000000 | 0.000000 | 0.648090 | 0.965788 | 0.000000 | 0.000000 | 0.000000 |
| trash_fol | OVERCONSTRAINED | 217 | 35.138249 | 12.834101 | 8.958525 | 20.917051 | 8.958525 | 0.684851 | 0.904688 | 0.695315 | 0.941099 | 0.695315 |
| trash_fol | UNDERCONSTRAINED | 123 | 36.065041 | 14.926829 | 10.512195 | 23.731707 | 10.512195 | 0.670038 | 0.909277 | 0.803647 | 1.002662 | 0.803647 |
| trash_ltl | BOTH | 1488 | 29.620968 | 10.886425 | 11.550403 | 23.038306 | 11.550403 | 0.538171 | 0.868804 | 0.715530 | 0.876041 | 0.715530 |
| trash_ltl | CORRECT | 814 | 19.889435 | 8.133907 | 0.000000 | 0.000000 | 0.000000 | 0.378219 | 0.720739 | 0.000000 | 0.000000 | 0.000000 |
| trash_ltl | OVERCONSTRAINED | 586 | 23.464164 | 8.889078 | 8.223549 | 18.341297 | 8.223549 | 0.474666 | 0.813067 | 0.600391 | 0.812290 | 0.600391 |
| trash_ltl | UNDERCONSTRAINED | 842 | 25.783848 | 9.941805 | 9.799287 | 19.418052 | 9.799287 | 0.484202 | 0.864229 | 0.709990 | 0.898048 | 0.709990 |
| trash_rl | BOTH | 591 | 18.964467 | 8.086294 | 6.194585 | 15.456853 | 6.194585 | 0.577751 | 0.876816 | 0.647385 | 0.929870 | 0.647385 |
| trash_rl | CORRECT | 1006 | 18.301193 | 8.469185 | 0.000000 | 0.000000 | 0.000000 | 0.581832 | 0.916504 | 0.000000 | 0.000000 | 0.000000 |
| trash_rl | OVERCONSTRAINED | 335 | 20.522388 | 8.226866 | 5.749254 | 14.026866 | 5.749254 | 0.612630 | 0.872541 | 0.608168 | 0.876918 | 0.608168 |
| trash_rl | UNDERCONSTRAINED | 134 | 27.895522 | 12.820896 | 9.141791 | 21.738806 | 9.141791 | 0.618205 | 0.895483 | 0.739459 | 0.934429 | 0.739459 |

## Reward Comparison

- Rewarded files: 61598
- Reward failures: 0
- Reward pool size: 100
- Rewards enabled: true
- Average candidate reward: 0.554601
- Average ground-truth self reward: 1.000000
- Average reward gap: 0.445399
- Pearson correlation sample: non-CORRECT rewarded predicates (42820 files)
- Pearson correlation, Certificate-Integrated IR distance vs candidate reward: -0.067507

- Pearson correlation, canonical representative TED vs candidate reward: -0.061177
- Pearson correlation, Fast Rewrite IR distance vs candidate reward: -0.067507
- Pearson correlation, Levenshtein vs candidate reward: -0.092311
- Pearson correlation, raw AST tree distance vs candidate reward: -0.090329

- Pearson correlation, normalized raw AST distance vs candidate reward: -0.071825
- Pearson correlation, normalized Certificate-Integrated IR distance vs candidate reward: -0.079875

- Pearson correlation, normalized canonical representative TED vs candidate reward: -0.070612

- Pearson correlation, normalized Fast Rewrite IR distance vs candidate reward: -0.079875

## By Problem Class And Status

| Problem class | Status | Files | Successes | Skipped | Failures | Avg distance | Avg reward | Corr(distance,reward) | Min | Max |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 1696 | 0 | 0 | 19.231132 | 0.221406 | -0.114975 | 1 | 51 |
| classroom_fol | CORRECT | 1863 | 1592 | 271 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| classroom_fol | OVERCONSTRAINED | 400 | 400 | 0 | 0 | 15.757500 | 0.443074 | 0.265635 | 1 | 56 |
| classroom_fol | UNDERCONSTRAINED | 315 | 315 | 0 | 0 | 18.285714 | 0.284950 | 0.360951 | 1 | 44 |
| classroom_rl | BOTH | 1219 | 1219 | 0 | 0 | 11.685808 | 0.258242 | -0.090208 | 1 | 56 |
| classroom_rl | CORRECT | 1732 | 1086 | 646 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| classroom_rl | OVERCONSTRAINED | 567 | 567 | 0 | 0 | 10.465608 | 0.443281 | 0.296176 | 1 | 38 |
| classroom_rl | UNDERCONSTRAINED | 511 | 511 | 0 | 0 | 11.430528 | 0.193773 | 0.312681 | 1 | 33 |
| coursesNew | BOTH | 1804 | 1804 | 0 | 0 | 18.486696 | 0.246919 | -0.206409 | 1 | 58 |
| coursesNew | CORRECT | 1306 | 1273 | 33 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| coursesNew | OVERCONSTRAINED | 345 | 345 | 0 | 0 | 8.924638 | 0.564048 | -0.159146 | 1 | 58 |
| coursesNew | UNDERCONSTRAINED | 1499 | 1499 | 0 | 0 | 16.492328 | 0.443160 | -0.220617 | 1 | 50 |
| coursesOld | BOTH | 4001 | 4001 | 0 | 0 | 19.725069 | 0.203963 | -0.167250 | 1 | 161 |
| coursesOld | CORRECT | 2273 | 2137 | 136 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| coursesOld | OVERCONSTRAINED | 764 | 764 | 0 | 0 | 11.191099 | 0.446896 | -0.255665 | 1 | 67 |
| coursesOld | UNDERCONSTRAINED | 2586 | 2586 | 0 | 0 | 15.955530 | 0.417479 | -0.198337 | 1 | 52 |
| cv_v1 | BOTH | 258 | 258 | 0 | 0 | 20.038760 | 0.228550 | 0.257537 | 2 | 44 |
| cv_v1 | CORRECT | 155 | 106 | 49 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| cv_v1 | OVERCONSTRAINED | 225 | 225 | 0 | 0 | 17.906667 | 0.147501 | -0.171771 | 3 | 39 |
| cv_v1 | UNDERCONSTRAINED | 219 | 219 | 0 | 0 | 13.757991 | 0.194329 | 0.381983 | 3 | 36 |
| cv_v2 | BOTH | 71 | 71 | 0 | 0 | 36.112676 | 0.205966 | -0.003091 | 5 | 97 |
| cv_v2 | CORRECT | 64 | 57 | 7 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| cv_v2 | OVERCONSTRAINED | 105 | 105 | 0 | 0 | 31.257143 | 0.299230 | 0.186039 | 8 | 98 |
| cv_v2 | UNDERCONSTRAINED | 40 | 40 | 0 | 0 | 31.450000 | 0.437210 | 0.553269 | 6 | 95 |
| graphs | BOTH | 361 | 361 | 0 | 0 | 10.024931 | 0.304664 | 0.126608 | 2 | 36 |
| graphs | CORRECT | 1057 | 819 | 238 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| graphs | OVERCONSTRAINED | 645 | 645 | 0 | 0 | 9.020155 | 0.443294 | 0.218605 | 1 | 31 |
| graphs | UNDERCONSTRAINED | 327 | 327 | 0 | 0 | 8.541284 | 0.488870 | 0.072125 | 1 | 29 |
| lts | BOTH | 555 | 555 | 0 | 0 | 17.688288 | 0.189667 | 0.202609 | 1 | 56 |
| lts | CORRECT | 572 | 244 | 328 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| lts | OVERCONSTRAINED | 461 | 461 | 0 | 0 | 14.338395 | 0.325486 | 0.167124 | 2 | 52 |
| lts | UNDERCONSTRAINED | 256 | 256 | 0 | 0 | 13.597656 | 0.178671 | 0.017936 | 1 | 52 |
| productionLineNew | BOTH | 666 | 666 | 0 | 0 | 15.867868 | 0.305198 | 0.189337 | 1 | 67 |
| productionLineNew | CORRECT | 772 | 647 | 125 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLineNew | OVERCONSTRAINED | 338 | 338 | 0 | 0 | 15.911243 | 0.365625 | 0.040496 | 1 | 56 |
| productionLineNew | UNDERCONSTRAINED | 575 | 575 | 0 | 0 | 15.448696 | 0.566556 | -0.029046 | 1 | 80 |
| productionLine_v1 | BOTH | 107 | 107 | 0 | 0 | 11.355140 | 0.144778 | 0.492944 | 4 | 25 |
| productionLine_v1 | CORRECT | 238 | 144 | 94 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLine_v1 | OVERCONSTRAINED | 101 | 101 | 0 | 0 | 11.455446 | 0.056533 | 0.144138 | 1 | 29 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 153 | 0 | 0 | 7.202614 | 0.440088 | 0.150731 | 2 | 23 |
| productionLine_v2 | BOTH | 870 | 870 | 0 | 0 | 15.602299 | 0.307091 | 0.156249 | 1 | 82 |
| productionLine_v2 | CORRECT | 1325 | 1123 | 202 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 638 | 0 | 0 | 15.962382 | 0.352790 | -0.167768 | 1 | 66 |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 738 | 0 | 0 | 14.443089 | 0.694051 | 0.085913 | 1 | 75 |
| socialMedia | BOTH | 4982 | 4982 | 0 | 0 | 17.572059 | 0.187684 | 0.057944 | 1 | 91 |
| socialMedia | CORRECT | 4919 | 4524 | 395 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| socialMedia | OVERCONSTRAINED | 1597 | 1597 | 0 | 0 | 18.489668 | 0.108430 | 0.027269 | 1 | 93 |
| socialMedia | UNDERCONSTRAINED | 2897 | 2897 | 0 | 0 | 15.496030 | 0.648248 | 0.239576 | 1 | 84 |
| trainStationNew | BOTH | 2449 | 2449 | 0 | 0 | 15.726827 | 0.404729 | 0.043519 | 1 | 88 |
| trainStationNew | CORRECT | 1813 | 1461 | 352 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trainStationNew | OVERCONSTRAINED | 697 | 697 | 0 | 0 | 13.971306 | 0.798994 | 0.166156 | 1 | 55 |
| trainStationNew | UNDERCONSTRAINED | 1310 | 1310 | 0 | 0 | 11.058779 | 0.650848 | -0.193818 | 1 | 47 |
| trainStationOld | BOTH | 362 | 362 | 0 | 0 | 27.350829 | 0.286156 | 0.090817 | 1 | 95 |
| trainStationOld | CORRECT | 171 | 97 | 74 | 0 | 0.000000 | 0.999999 | 0.000000 | 0 | 0 |
| trainStationOld | OVERCONSTRAINED | 209 | 209 | 0 | 0 | 14.655502 | 0.568093 | -0.055549 | 1 | 58 |
| trainStationOld | UNDERCONSTRAINED | 208 | 208 | 0 | 0 | 16.908654 | 0.333874 | -0.104460 | 1 | 54 |
| trash_fol | BOTH | 377 | 377 | 0 | 0 | 7.599469 | 0.302927 | 0.273708 | 1 | 55 |
| trash_fol | CORRECT | 1963 | 1648 | 315 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_fol | OVERCONSTRAINED | 217 | 217 | 0 | 0 | 8.958525 | 0.337689 | 0.247192 | 1 | 24 |
| trash_fol | UNDERCONSTRAINED | 123 | 123 | 0 | 0 | 10.512195 | 0.566420 | 0.269769 | 2 | 20 |
| trash_ltl | BOTH | 1488 | 1488 | 0 | 0 | 11.550403 | 0.367306 | 0.130487 | 1 | 31 |
| trash_ltl | CORRECT | 1391 | 814 | 577 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_ltl | OVERCONSTRAINED | 586 | 586 | 0 | 0 | 8.223549 | 0.658502 | 0.047407 | 1 | 22 |
| trash_ltl | UNDERCONSTRAINED | 842 | 842 | 0 | 0 | 9.799287 | 0.581766 | 0.079523 | 1 | 29 |
| trash_rl | BOTH | 591 | 591 | 0 | 0 | 6.194585 | 0.342525 | 0.144647 | 1 | 34 |
| trash_rl | CORRECT | 1646 | 1006 | 640 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_rl | OVERCONSTRAINED | 335 | 335 | 0 | 0 | 5.749254 | 0.367906 | -0.042207 | 1 | 24 |
| trash_rl | UNDERCONSTRAINED | 134 | 134 | 0 | 0 | 9.141791 | 0.379475 | -0.167782 | 1 | 23 |
