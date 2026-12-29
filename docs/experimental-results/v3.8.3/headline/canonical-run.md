# Canonical Rewrite Distance Summary

DIAGNOSTIC ONLY: bounded native operation replay; unchecked pairs are not matches. Public certification and publication remain BLOCKED.

- Input root: `runs/v3.8.3-headline-20261229T1303Z/producer/classified-data`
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
- Average Certificate-Integrated IR repair distance: 10.780918
- Average canonical representative TED baseline: 25.442888
- Average Fast Rewrite IR distance: 10.780918
- Average predicate-body Levenshtein distance: 39.261064
- Average raw AST tree distance: 17.087194
- Average raw AST size: 19.668691
- Average Certificate-Integrated IR repair observation size: 14.857901
- Average canonical representative tree size: 27.678837
- Average Fast Rewrite IR NormalForm size: 14.857901
- Average normalized predicate-body Levenshtein distance: 0.547644
- Average normalized raw AST distance: 0.833677
- Average normalized Certificate-Integrated IR distance: 0.572536
- Average normalized canonical representative TED: 0.737923
- Average normalized Fast Rewrite IR distance: 0.572536
- CORRECT models with canonical distance 0 and raw AST distance > 0: 18778
- Incorrect zero-distance merges: 0
- Inexact alpha searches: 0
- Average certified repair metric time: 46.683866 ms
- Average canonical representative TED time: 0.234601 ms
- Min distance: 0
- Max distance: 157

## Repair Observation Compression

Compression rate is `100 * (raw AST size - repair observation size) / raw AST size`. Negative values indicate expansion. Sizes are for the student predicate associated with the directory label; identical-AST pairs are excluded.

| Problem class | Correctness division | Models | Avg raw AST size | Avg repair observation size | Compression rate |
| --- | --- | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 25.447524 | 20.404481 | 19.817419% |
| classroom_fol | CORRECT | 1592 | 17.467965 | 7.697864 | 55.931533% |
| classroom_fol | OVERCONSTRAINED | 400 | 20.580000 | 16.850000 | 18.124393% |
| classroom_fol | UNDERCONSTRAINED | 315 | 26.463492 | 19.044444 | 28.035029% |
| classroom_rl | BOTH | 1219 | 14.843314 | 13.091879 | 11.799492% |
| classroom_rl | CORRECT | 1086 | 11.427256 | 8.176796 | 28.444803% |
| classroom_rl | OVERCONSTRAINED | 567 | 12.328042 | 11.403880 | 7.496423% |
| classroom_rl | UNDERCONSTRAINED | 511 | 15.185910 | 12.661448 | 16.623711% |
| coursesNew | BOTH | 1804 | 23.079268 | 19.991131 | 13.380569% |
| coursesNew | CORRECT | 1273 | 18.127258 | 7.490181 | 58.680014% |
| coursesNew | OVERCONSTRAINED | 345 | 17.965217 | 12.066667 | 32.833172% |
| coursesNew | UNDERCONSTRAINED | 1499 | 21.880587 | 18.311541 | 16.311473% |
| coursesOld | BOTH | 4001 | 23.503624 | 21.530367 | 8.395542% |
| coursesOld | CORRECT | 2137 | 16.018250 | 7.700983 | 51.923695% |
| coursesOld | OVERCONSTRAINED | 764 | 18.000000 | 14.638743 | 18.673647% |
| coursesOld | UNDERCONSTRAINED | 2586 | 21.310131 | 17.588167 | 17.465704% |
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
| lts | OVERCONSTRAINED | 461 | 13.800434 | 11.713666 | 15.121031% |
| lts | UNDERCONSTRAINED | 256 | 15.472656 | 12.546875 | 18.909366% |
| productionLineNew | BOTH | 666 | 21.001502 | 17.436937 | 16.972903% |
| productionLineNew | CORRECT | 647 | 18.819165 | 8.622875 | 54.180355% |
| productionLineNew | OVERCONSTRAINED | 338 | 20.973373 | 18.032544 | 14.021724% |
| productionLineNew | UNDERCONSTRAINED | 575 | 20.852174 | 16.486957 | 20.934112% |
| productionLine_v1 | BOTH | 107 | 14.280374 | 12.140187 | 14.986911% |
| productionLine_v1 | CORRECT | 144 | 14.173611 | 9.944444 | 29.838315% |
| productionLine_v1 | OVERCONSTRAINED | 101 | 15.405941 | 13.039604 | 15.359897% |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 7.960784 | 7.228758 | 9.195402% |
| productionLine_v2 | BOTH | 870 | 20.481609 | 17.268966 | 15.685504% |
| productionLine_v2 | CORRECT | 1123 | 19.479964 | 9.659840 | 50.411410% |
| productionLine_v2 | OVERCONSTRAINED | 638 | 21.119122 | 18.517241 | 12.320024% |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 19.884824 | 16.369919 | 17.676320% |
| socialMedia | BOTH | 4982 | 24.202529 | 19.119631 | 21.001518% |
| socialMedia | CORRECT | 4524 | 18.702918 | 8.597922 | 54.028979% |
| socialMedia | OVERCONSTRAINED | 1597 | 24.433312 | 20.235441 | 17.180933% |
| socialMedia | UNDERCONSTRAINED | 2897 | 22.478771 | 17.091474 | 23.966155% |
| trainStationNew | BOTH | 2449 | 19.565129 | 17.544712 | 10.326620% |
| trainStationNew | CORRECT | 1461 | 15.455852 | 8.919233 | 42.292193% |
| trainStationNew | OVERCONSTRAINED | 697 | 17.823529 | 16.261119 | 8.765999% |
| trainStationNew | UNDERCONSTRAINED | 1310 | 13.964885 | 11.946565 | 14.452826% |
| trainStationOld | BOTH | 362 | 20.497238 | 21.649171 | -5.619946% |
| trainStationOld | CORRECT | 97 | 14.608247 | 12.319588 | 15.666902% |
| trainStationOld | OVERCONSTRAINED | 209 | 13.827751 | 15.870813 | -14.775087% |
| trainStationOld | UNDERCONSTRAINED | 208 | 19.437500 | 17.043269 | 12.317586% |
| trash_fol | BOTH | 377 | 12.641910 | 9.904509 | 21.653378% |
| trash_fol | CORRECT | 1648 | 11.344660 | 5.538835 | 51.176722% |
| trash_fol | OVERCONSTRAINED | 217 | 13.382488 | 11.377880 | 14.979339% |
| trash_fol | UNDERCONSTRAINED | 123 | 16.430894 | 12.113821 | 26.274122% |
| trash_ltl | BOTH | 1488 | 11.636425 | 14.529570 | -24.862836% |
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
| **All problem classes** | **All statuses** | **61598** | **39.261064** | **17.087194** | **10.780918** | **25.442888** | **10.780918** | **0.547644** | **0.833677** | **0.572536** | **0.737923** | **0.572536** |
| classroom_fol | BOTH | 1696 | 54.403302 | 23.034788 | 19.239976 | 41.235849 | 19.239976 | 0.624351 | 0.887834 | 0.901225 | 1.120864 | 0.901225 |
| classroom_fol | CORRECT | 1592 | 33.713568 | 14.506281 | 0.000000 | 0.000000 | 0.000000 | 0.535383 | 0.839303 | 0.000000 | 0.000000 | 0.000000 |
| classroom_fol | OVERCONSTRAINED | 400 | 48.215000 | 18.472500 | 15.752500 | 34.302500 | 15.752500 | 0.603278 | 0.849395 | 0.835143 | 1.052594 | 0.835143 |
| classroom_fol | UNDERCONSTRAINED | 315 | 56.187302 | 22.580952 | 18.279365 | 39.511111 | 18.279365 | 0.603433 | 0.837339 | 0.868685 | 1.037335 | 0.868685 |
| classroom_rl | BOTH | 1219 | 35.016407 | 13.497129 | 11.669401 | 27.628384 | 11.669401 | 0.574684 | 0.803115 | 0.813053 | 1.090371 | 0.813053 |
| classroom_rl | CORRECT | 1086 | 20.139963 | 8.533149 | 0.000000 | 0.000000 | 0.000000 | 0.435722 | 0.697248 | 0.000000 | 0.000000 | 0.000000 |
| classroom_rl | OVERCONSTRAINED | 567 | 25.469136 | 10.532628 | 10.447972 | 27.022928 | 10.447972 | 0.493046 | 0.733931 | 0.764303 | 1.089569 | 0.764303 |
| classroom_rl | UNDERCONSTRAINED | 511 | 30.636008 | 12.084149 | 11.434442 | 26.604697 | 11.434442 | 0.494193 | 0.714320 | 0.767686 | 0.963252 | 0.767686 |
| coursesNew | BOTH | 1804 | 53.810976 | 23.125277 | 18.844235 | 43.627494 | 18.844235 | 0.614691 | 0.941762 | 0.901879 | 1.113054 | 0.901879 |
| coursesNew | CORRECT | 1273 | 38.026709 | 15.994501 | 0.000000 | 0.000000 | 0.000000 | 0.585537 | 0.893377 | 0.000000 | 0.000000 | 0.000000 |
| coursesNew | OVERCONSTRAINED | 345 | 42.565217 | 17.115942 | 8.965217 | 20.057971 | 8.965217 | 0.668904 | 0.922953 | 0.584493 | 0.738697 | 0.584493 |
| coursesNew | UNDERCONSTRAINED | 1499 | 44.663109 | 19.890594 | 16.627752 | 39.586391 | 16.627752 | 0.532148 | 0.858340 | 0.874286 | 1.113941 | 0.874286 |
| coursesOld | BOTH | 4001 | 57.329168 | 23.793302 | 20.384654 | 47.863034 | 20.384654 | 0.614074 | 0.925301 | 0.893257 | 1.114264 | 0.893257 |
| coursesOld | CORRECT | 2137 | 38.057089 | 14.669630 | 0.000000 | 0.000000 | 0.000000 | 0.591751 | 0.892821 | 0.000000 | 0.000000 | 0.000000 |
| coursesOld | OVERCONSTRAINED | 764 | 46.435864 | 18.356021 | 11.339005 | 27.569372 | 11.339005 | 0.647224 | 0.919863 | 0.613862 | 0.811565 | 0.613862 |
| coursesOld | UNDERCONSTRAINED | 2586 | 47.269528 | 19.358469 | 16.217711 | 38.795437 | 16.217711 | 0.531373 | 0.814446 | 0.861472 | 1.125735 | 0.861472 |
| cv_v1 | BOTH | 258 | 53.255814 | 24.891473 | 20.038760 | 49.348837 | 20.038760 | 0.661750 | 0.948298 | 0.856538 | 1.082984 | 0.856538 |
| cv_v1 | CORRECT | 106 | 27.886792 | 15.877358 | 0.000000 | 0.000000 | 0.000000 | 0.405510 | 0.719290 | 0.000000 | 0.000000 | 0.000000 |
| cv_v1 | OVERCONSTRAINED | 225 | 48.715556 | 22.284444 | 17.906667 | 45.320000 | 17.906667 | 0.591220 | 0.844972 | 0.854706 | 1.098883 | 0.854706 |
| cv_v1 | UNDERCONSTRAINED | 219 | 44.013699 | 18.602740 | 13.776256 | 33.812785 | 13.776256 | 0.687474 | 0.900143 | 0.735342 | 0.944972 | 0.735342 |
| cv_v2 | BOTH | 71 | 59.929577 | 34.309859 | 36.112676 | 77.591549 | 36.112676 | 0.599896 | 1.025868 | 1.025167 | 1.111255 | 1.025167 |
| cv_v2 | CORRECT | 57 | 30.473684 | 17.140351 | 0.000000 | 0.000000 | 0.000000 | 0.430811 | 0.762514 | 0.000000 | 0.000000 | 0.000000 |
| cv_v2 | OVERCONSTRAINED | 105 | 53.790476 | 30.571429 | 31.257143 | 71.609524 | 31.257143 | 0.572770 | 0.992836 | 0.953571 | 1.105001 | 0.953571 |
| cv_v2 | UNDERCONSTRAINED | 40 | 51.525000 | 29.625000 | 31.450000 | 66.150000 | 31.450000 | 0.590867 | 1.066017 | 1.027746 | 1.112374 | 1.027746 |
| graphs | BOTH | 361 | 24.570637 | 12.360111 | 10.024931 | 25.113573 | 10.024931 | 0.648332 | 0.920265 | 0.771950 | 1.033117 | 0.771950 |
| graphs | CORRECT | 819 | 25.186813 | 11.379731 | 0.000000 | 0.000000 | 0.000000 | 0.594985 | 0.797840 | 0.000000 | 0.000000 | 0.000000 |
| graphs | OVERCONSTRAINED | 645 | 17.427907 | 10.218605 | 9.020155 | 24.886822 | 9.020155 | 0.479910 | 0.713761 | 0.710843 | 1.035911 | 0.710843 |
| graphs | UNDERCONSTRAINED | 327 | 24.654434 | 12.232416 | 8.541284 | 20.804281 | 8.541284 | 0.617738 | 0.877620 | 0.725731 | 0.984551 | 0.725731 |
| lts | BOTH | 555 | 50.536937 | 26.234234 | 17.688288 | 33.821622 | 17.688288 | 0.641920 | 0.923262 | 0.888260 | 1.084327 | 0.888260 |
| lts | CORRECT | 244 | 29.438525 | 14.200820 | 0.000000 | 0.000000 | 0.000000 | 0.544868 | 0.736516 | 0.000000 | 0.000000 | 0.000000 |
| lts | OVERCONSTRAINED | 461 | 47.015184 | 23.555315 | 14.347072 | 30.162690 | 14.347072 | 0.616150 | 0.860810 | 0.783449 | 1.075915 | 0.783449 |
| lts | UNDERCONSTRAINED | 256 | 39.046875 | 19.738281 | 13.632813 | 30.058594 | 13.632813 | 0.559382 | 0.784899 | 0.775834 | 1.054989 | 0.775834 |
| productionLineNew | BOTH | 666 | 44.803303 | 20.330330 | 15.884384 | 39.563063 | 15.884384 | 0.505750 | 0.870483 | 0.848928 | 1.106242 | 0.848928 |
| productionLineNew | CORRECT | 647 | 34.255023 | 14.959815 | 0.000000 | 0.000000 | 0.000000 | 0.446794 | 0.743375 | 0.000000 | 0.000000 | 0.000000 |
| productionLineNew | OVERCONSTRAINED | 338 | 40.218935 | 18.150888 | 15.911243 | 36.230769 | 15.911243 | 0.465074 | 0.783436 | 0.856176 | 1.075213 | 0.856176 |
| productionLineNew | UNDERCONSTRAINED | 575 | 45.422609 | 22.299130 | 15.434783 | 39.869565 | 15.434783 | 0.523683 | 0.942820 | 0.830465 | 1.101576 | 0.830465 |
| productionLine_v1 | BOTH | 107 | 32.962617 | 15.785047 | 11.355140 | 29.345794 | 11.355140 | 0.531859 | 0.904081 | 0.847412 | 1.131397 | 0.847412 |
| productionLine_v1 | CORRECT | 144 | 24.138889 | 11.902778 | 0.000000 | 0.000000 | 0.000000 | 0.435161 | 0.765945 | 0.000000 | 0.000000 | 0.000000 |
| productionLine_v1 | OVERCONSTRAINED | 101 | 27.722772 | 14.029703 | 11.465347 | 29.524752 | 11.465347 | 0.450655 | 0.784019 | 0.819006 | 1.131739 | 0.819006 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 24.973856 | 9.032680 | 7.202614 | 18.209150 | 7.202614 | 0.578122 | 0.708447 | 0.754322 | 1.005209 | 0.754322 |
| productionLine_v2 | BOTH | 870 | 44.462069 | 19.970115 | 15.602299 | 36.545977 | 15.602299 | 0.499213 | 0.853255 | 0.841064 | 1.061641 | 0.841064 |
| productionLine_v2 | CORRECT | 1123 | 40.527159 | 16.896705 | 0.000000 | 0.000000 | 0.000000 | 0.477562 | 0.760163 | 0.000000 | 0.000000 | 0.000000 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 45.692790 | 19.641066 | 15.962382 | 36.617555 | 15.962382 | 0.495962 | 0.844679 | 0.834376 | 1.035746 | 0.834376 |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 46.418699 | 20.081301 | 14.443089 | 34.154472 | 14.443089 | 0.540464 | 0.880986 | 0.759742 | 1.020544 | 0.759742 |
| socialMedia | BOTH | 4982 | 50.487756 | 22.308109 | 17.585508 | 42.989562 | 17.585508 | 0.581993 | 0.859305 | 0.862069 | 1.119011 | 0.862069 |
| socialMedia | CORRECT | 4524 | 28.658930 | 14.899867 | 0.000000 | 0.000000 | 0.000000 | 0.418803 | 0.695219 | 0.000000 | 0.000000 | 0.000000 |
| socialMedia | OVERCONSTRAINED | 1597 | 46.153413 | 22.504696 | 18.502818 | 44.923607 | 18.502818 | 0.543362 | 0.841623 | 0.856236 | 1.125790 | 0.856236 |
| socialMedia | UNDERCONSTRAINED | 2897 | 43.703141 | 18.847428 | 15.495340 | 38.510528 | 15.495340 | 0.533307 | 0.785929 | 0.839606 | 1.101421 | 0.839606 |
| trainStationNew | BOTH | 2449 | 42.564312 | 17.185790 | 15.964067 | 39.499388 | 15.964067 | 0.579591 | 0.811713 | 0.842316 | 1.076437 | 0.842316 |
| trainStationNew | CORRECT | 1461 | 25.922656 | 11.212868 | 0.000000 | 0.000000 | 0.000000 | 0.465273 | 0.655160 | 0.000000 | 0.000000 | 0.000000 |
| trainStationNew | OVERCONSTRAINED | 697 | 33.845050 | 15.397418 | 13.971306 | 34.614060 | 13.971306 | 0.507995 | 0.768915 | 0.825491 | 1.100460 | 0.825491 |
| trainStationNew | UNDERCONSTRAINED | 1310 | 27.528244 | 11.036641 | 11.057252 | 26.587023 | 11.057252 | 0.509974 | 0.684148 | 0.808351 | 1.033324 | 0.808351 |
| trainStationOld | BOTH | 362 | 56.801105 | 29.301105 | 27.350829 | 58.986188 | 27.350829 | 0.633667 | 1.058430 | 0.898709 | 1.011468 | 0.898709 |
| trainStationOld | CORRECT | 97 | 28.391753 | 13.680412 | 0.000000 | 0.000000 | 0.000000 | 0.511358 | 0.866851 | 0.000000 | 0.000000 | 0.000000 |
| trainStationOld | OVERCONSTRAINED | 209 | 37.248804 | 17.148325 | 14.655502 | 32.124402 | 14.655502 | 0.570652 | 1.016066 | 0.727278 | 0.965165 | 0.727278 |
| trainStationOld | UNDERCONSTRAINED | 208 | 47.057692 | 21.807692 | 17.038462 | 38.211538 | 17.038462 | 0.600710 | 0.976000 | 0.786969 | 0.928366 | 0.786969 |
| trash_fol | BOTH | 377 | 27.262599 | 11.514589 | 7.557029 | 18.140584 | 7.557029 | 0.613723 | 0.916050 | 0.692474 | 0.976785 | 0.692474 |
| trash_fol | CORRECT | 1648 | 26.213592 | 11.074636 | 0.000000 | 0.000000 | 0.000000 | 0.648090 | 0.965788 | 0.000000 | 0.000000 | 0.000000 |
| trash_fol | OVERCONSTRAINED | 217 | 35.138249 | 12.834101 | 8.935484 | 20.801843 | 8.935484 | 0.684851 | 0.904688 | 0.694770 | 0.938283 | 0.694770 |
| trash_fol | UNDERCONSTRAINED | 123 | 36.065041 | 14.926829 | 10.463415 | 23.414634 | 10.463415 | 0.670038 | 0.909277 | 0.802021 | 0.995755 | 0.802021 |
| trash_ltl | BOTH | 1488 | 29.620968 | 10.886425 | 11.557796 | 23.067876 | 11.557796 | 0.538171 | 0.868804 | 0.715434 | 0.876256 | 0.715434 |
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
- Pearson correlation, Certificate-Integrated IR distance vs candidate reward: -0.070179

- Pearson correlation, canonical representative TED vs candidate reward: -0.065074
- Pearson correlation, Fast Rewrite IR distance vs candidate reward: -0.070179
- Pearson correlation, Levenshtein vs candidate reward: -0.092311
- Pearson correlation, raw AST tree distance vs candidate reward: -0.090359

- Pearson correlation, normalized raw AST distance vs candidate reward: -0.071902
- Pearson correlation, normalized Certificate-Integrated IR distance vs candidate reward: -0.074752

- Pearson correlation, normalized canonical representative TED vs candidate reward: -0.068633

- Pearson correlation, normalized Fast Rewrite IR distance vs candidate reward: -0.074752

## By Problem Class And Status

| Problem class | Status | Files | Successes | Skipped | Failures | Avg distance | Avg reward | Corr(distance,reward) | Min | Max |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 1696 | 0 | 0 | 19.239976 | 0.221406 | -0.113353 | 1 | 51 |
| classroom_fol | CORRECT | 1863 | 1592 | 271 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| classroom_fol | OVERCONSTRAINED | 400 | 400 | 0 | 0 | 15.752500 | 0.443074 | 0.266239 | 1 | 56 |
| classroom_fol | UNDERCONSTRAINED | 315 | 315 | 0 | 0 | 18.279365 | 0.284950 | 0.359353 | 1 | 44 |
| classroom_rl | BOTH | 1219 | 1219 | 0 | 0 | 11.669401 | 0.258242 | -0.091569 | 1 | 56 |
| classroom_rl | CORRECT | 1732 | 1086 | 646 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| classroom_rl | OVERCONSTRAINED | 567 | 567 | 0 | 0 | 10.447972 | 0.443281 | 0.297542 | 1 | 38 |
| classroom_rl | UNDERCONSTRAINED | 511 | 511 | 0 | 0 | 11.434442 | 0.193773 | 0.312230 | 1 | 33 |
| coursesNew | BOTH | 1804 | 1804 | 0 | 0 | 18.844235 | 0.246919 | -0.200084 | 1 | 78 |
| coursesNew | CORRECT | 1306 | 1273 | 33 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| coursesNew | OVERCONSTRAINED | 345 | 345 | 0 | 0 | 8.965217 | 0.564048 | -0.159714 | 1 | 58 |
| coursesNew | UNDERCONSTRAINED | 1499 | 1499 | 0 | 0 | 16.627752 | 0.443160 | -0.225344 | 1 | 67 |
| coursesOld | BOTH | 4001 | 4001 | 0 | 0 | 20.384654 | 0.203963 | -0.175000 | 1 | 157 |
| coursesOld | CORRECT | 2273 | 2137 | 136 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| coursesOld | OVERCONSTRAINED | 764 | 764 | 0 | 0 | 11.339005 | 0.446896 | -0.240411 | 1 | 67 |
| coursesOld | UNDERCONSTRAINED | 2586 | 2586 | 0 | 0 | 16.217711 | 0.417479 | -0.204959 | 1 | 79 |
| cv_v1 | BOTH | 258 | 258 | 0 | 0 | 20.038760 | 0.228550 | 0.257537 | 2 | 44 |
| cv_v1 | CORRECT | 155 | 106 | 49 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| cv_v1 | OVERCONSTRAINED | 225 | 225 | 0 | 0 | 17.906667 | 0.147501 | -0.171771 | 3 | 39 |
| cv_v1 | UNDERCONSTRAINED | 219 | 219 | 0 | 0 | 13.776256 | 0.194329 | 0.379695 | 3 | 36 |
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
| lts | OVERCONSTRAINED | 461 | 461 | 0 | 0 | 14.347072 | 0.325486 | 0.168150 | 2 | 52 |
| lts | UNDERCONSTRAINED | 256 | 256 | 0 | 0 | 13.632813 | 0.178671 | 0.020651 | 1 | 52 |
| productionLineNew | BOTH | 666 | 666 | 0 | 0 | 15.884384 | 0.305198 | 0.192403 | 1 | 67 |
| productionLineNew | CORRECT | 772 | 647 | 125 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLineNew | OVERCONSTRAINED | 338 | 338 | 0 | 0 | 15.911243 | 0.365625 | 0.040496 | 1 | 56 |
| productionLineNew | UNDERCONSTRAINED | 575 | 575 | 0 | 0 | 15.434783 | 0.566556 | -0.027721 | 1 | 80 |
| productionLine_v1 | BOTH | 107 | 107 | 0 | 0 | 11.355140 | 0.144778 | 0.492944 | 4 | 25 |
| productionLine_v1 | CORRECT | 238 | 144 | 94 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLine_v1 | OVERCONSTRAINED | 101 | 101 | 0 | 0 | 11.465347 | 0.056533 | 0.143242 | 1 | 29 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 153 | 0 | 0 | 7.202614 | 0.440088 | 0.150731 | 2 | 23 |
| productionLine_v2 | BOTH | 870 | 870 | 0 | 0 | 15.602299 | 0.307091 | 0.156249 | 1 | 82 |
| productionLine_v2 | CORRECT | 1325 | 1123 | 202 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 638 | 0 | 0 | 15.962382 | 0.352790 | -0.167768 | 1 | 66 |
| productionLine_v2 | UNDERCONSTRAINED | 738 | 738 | 0 | 0 | 14.443089 | 0.694051 | 0.085913 | 1 | 75 |
| socialMedia | BOTH | 4982 | 4982 | 0 | 0 | 17.585508 | 0.187684 | 0.057310 | 1 | 91 |
| socialMedia | CORRECT | 4919 | 4524 | 395 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| socialMedia | OVERCONSTRAINED | 1597 | 1597 | 0 | 0 | 18.502818 | 0.108430 | 0.026945 | 1 | 93 |
| socialMedia | UNDERCONSTRAINED | 2897 | 2897 | 0 | 0 | 15.495340 | 0.648248 | 0.239730 | 1 | 84 |
| trainStationNew | BOTH | 2449 | 2449 | 0 | 0 | 15.964067 | 0.404729 | 0.076451 | 1 | 88 |
| trainStationNew | CORRECT | 1813 | 1461 | 352 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trainStationNew | OVERCONSTRAINED | 697 | 697 | 0 | 0 | 13.971306 | 0.798994 | 0.166156 | 1 | 55 |
| trainStationNew | UNDERCONSTRAINED | 1310 | 1310 | 0 | 0 | 11.057252 | 0.650848 | -0.182764 | 1 | 47 |
| trainStationOld | BOTH | 362 | 362 | 0 | 0 | 27.350829 | 0.286156 | 0.090817 | 1 | 95 |
| trainStationOld | CORRECT | 171 | 97 | 74 | 0 | 0.000000 | 0.999999 | 0.000000 | 0 | 0 |
| trainStationOld | OVERCONSTRAINED | 209 | 209 | 0 | 0 | 14.655502 | 0.568093 | -0.055549 | 1 | 58 |
| trainStationOld | UNDERCONSTRAINED | 208 | 208 | 0 | 0 | 17.038462 | 0.333874 | -0.113888 | 1 | 54 |
| trash_fol | BOTH | 377 | 377 | 0 | 0 | 7.557029 | 0.302927 | 0.262337 | 1 | 55 |
| trash_fol | CORRECT | 1963 | 1648 | 315 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_fol | OVERCONSTRAINED | 217 | 217 | 0 | 0 | 8.935484 | 0.337689 | 0.246311 | 1 | 24 |
| trash_fol | UNDERCONSTRAINED | 123 | 123 | 0 | 0 | 10.463415 | 0.566420 | 0.273235 | 2 | 20 |
| trash_ltl | BOTH | 1488 | 1488 | 0 | 0 | 11.557796 | 0.367306 | 0.128672 | 1 | 34 |
| trash_ltl | CORRECT | 1391 | 814 | 577 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_ltl | OVERCONSTRAINED | 586 | 586 | 0 | 0 | 8.223549 | 0.658502 | 0.047407 | 1 | 22 |
| trash_ltl | UNDERCONSTRAINED | 842 | 842 | 0 | 0 | 9.799287 | 0.581766 | 0.079523 | 1 | 29 |
| trash_rl | BOTH | 591 | 591 | 0 | 0 | 6.194585 | 0.342525 | 0.144647 | 1 | 34 |
| trash_rl | CORRECT | 1646 | 1006 | 640 | 0 | 0.000000 | 1.000000 | 0.000000 | 0 | 0 |
| trash_rl | OVERCONSTRAINED | 335 | 335 | 0 | 0 | 5.749254 | 0.367906 | -0.042207 | 1 | 24 |
| trash_rl | UNDERCONSTRAINED | 134 | 134 | 0 | 0 | 9.141791 | 0.379475 | -0.167782 | 1 | 23 |
