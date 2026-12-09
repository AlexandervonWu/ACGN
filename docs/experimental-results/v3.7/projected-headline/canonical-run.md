# Canonical Rewrite Distance Summary

DIAGNOSTIC ONLY: bounded native operation replay; unchecked pairs are not matches. Public certification and publication remain BLOCKED.

- Input root: `/home/augustus/.codex/worktrees/v37-projected-support/ACGN/classified-data`
- Thread count: 16
- Memory-intensive worker limit: 14
- Maximum JVM heap bytes: 6442450944
- Certificate-Integrated IR engine: `CanonicalAlloyPipeline` (`canonical-alloy-pipeline-v45-projected-support`)
- Fast Rewrite IR engine: `Canonical` / `CanonicalDistance`
- Exact graph: `TypedSlottedPortEGraph`; invariants: `strict-every-transition`; certificates: required
- Primary metric: established repair metric over the certified quotient; compatibility manifest ID `certified-fast-rewrite-repair-distance-v36-projected-support`
- Canonical representative TED retained only as baseline: `canonical-representative-ted-v1`
- Co-maintained Fast Rewrite IR metric retained as a differential oracle: yes
- Total files: 66080
- Native operation replay coverage (not certification): {"schema":"acgn-native-operation-comparison-v1","mismatches":0,"uncheckedReasons":{},"examples":[],"invalidReplay":0,"unchecked":0,"matched":61598,"attempted":61598,"certificationStatus":"BLOCKED","errors":0,"coverageUnit":"completed pair comparison attempts; workers may finish ahead of ordered result writing"}
- Successful distances: 61598
- Skipped identical raw AST predicate pairs: 4482
- Failures: 0
- Average Certificate-Integrated IR repair distance: 13.372512
- Average canonical representative TED baseline: 31.127115
- Average Fast Rewrite IR distance: 13.372512
- Average predicate-body Levenshtein distance: 39.261064
- Average raw AST tree distance: 17.086902
- Average raw AST size: 19.668561
- Average Certificate-Integrated IR repair observation size: 17.456102
- Average canonical representative tree size: 32.620751
- Average Fast Rewrite IR NormalForm size: 17.456102
- Average normalized predicate-body Levenshtein distance: 0.547644
- Average normalized raw AST distance: 0.833664
- Average normalized Certificate-Integrated IR distance: 0.694636
- Average normalized canonical representative TED: 0.892056
- Average normalized Fast Rewrite IR distance: 0.694636
- CORRECT models with canonical distance 0 and raw AST distance > 0: 5249
- Incorrect zero-distance merges: 0
- Inexact alpha searches: 0
- Average certified repair metric time: 95.249206 ms
- Average canonical representative TED time: 0.367809 ms
- Min distance: 0
- Max distance: 166

## Repair Observation Compression

Compression rate is `100 * (raw AST size - repair observation size) / raw AST size`. Negative values indicate expansion. Sizes are for the student predicate associated with the directory label; identical-AST pairs are excluded.

| Problem class | Correctness division | Models | Avg raw AST size | Avg repair observation size | Compression rate |
| --- | --- | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 25.447524 | 22.024175 | 13.452582% |
| classroom_fol | CORRECT | 1613 | 17.719777 | 14.607564 | 17.563502% |
| classroom_fol | OVERCONSTRAINED | 383 | 19.600522 | 17.073107 | 12.894632% |
| classroom_fol | UNDERCONSTRAINED | 311 | 26.649518 | 20.877814 | 21.657819% |
| classroom_rl | BOTH | 1219 | 14.843314 | 13.805578 | 6.991268% |
| classroom_rl | CORRECT | 1118 | 11.771020 | 10.783542 | 8.389058% |
| classroom_rl | OVERCONSTRAINED | 547 | 11.683729 | 11.588665 | 0.813644% |
| classroom_rl | UNDERCONSTRAINED | 499 | 15.248497 | 13.036072 | 14.509134% |
| coursesNew | BOTH | 1803 | 23.073766 | 20.193012 | 12.484977% |
| coursesNew | CORRECT | 1338 | 18.127055 | 13.880419 | 23.427064% |
| coursesNew | OVERCONSTRAINED | 327 | 18.122324 | 14.492355 | 20.030375% |
| coursesNew | UNDERCONSTRAINED | 1453 | 21.972471 | 19.008259 | 13.490572% |
| coursesOld | BOTH | 4001 | 23.503624 | 21.425894 | 8.840043% |
| coursesOld | CORRECT | 2148 | 16.009777 | 12.084264 | 24.519468% |
| coursesOld | OVERCONSTRAINED | 763 | 17.989515 | 15.733945 | 12.538249% |
| coursesOld | UNDERCONSTRAINED | 2576 | 21.341615 | 18.217391 | 14.639115% |
| cv_v1 | BOTH | 258 | 20.422481 | 18.255814 | 10.609224% |
| cv_v1 | CORRECT | 106 | 18.990566 | 15.981132 | 15.846995% |
| cv_v1 | OVERCONSTRAINED | 225 | 21.773333 | 17.471111 | 19.759135% |
| cv_v1 | UNDERCONSTRAINED | 219 | 15.365297 | 14.388128 | 6.359584% |
| cv_v2 | BOTH | 71 | 27.169014 | 27.450704 | -1.036807% |
| cv_v2 | CORRECT | 57 | 20.421053 | 19.701754 | 3.522337% |
| cv_v2 | OVERCONSTRAINED | 105 | 25.980952 | 26.447619 | -1.796188% |
| cv_v2 | UNDERCONSTRAINED | 40 | 22.900000 | 23.900000 | -4.366812% |
| graphs | BOTH | 361 | 12.340720 | 12.110803 | 1.863075% |
| graphs | CORRECT | 820 | 13.404878 | 11.980488 | 10.625910% |
| graphs | OVERCONSTRAINED | 645 | 13.258915 | 11.697674 | 11.775023% |
| graphs | UNDERCONSTRAINED | 326 | 12.941718 | 10.527607 | 18.653709% |
| lts | BOTH | 555 | 15.396396 | 14.261261 | 7.372733% |
| lts | CORRECT | 249 | 14.987952 | 12.453815 | 16.907824% |
| lts | OVERCONSTRAINED | 458 | 13.665939 | 11.705240 | 14.347340% |
| lts | UNDERCONSTRAINED | 254 | 15.562992 | 12.665354 | 18.618771% |
| productionLineNew | BOTH | 656 | 20.971037 | 17.899390 | 14.647089% |
| productionLineNew | CORRECT | 693 | 19.378066 | 16.989899 | 12.324075% |
| productionLineNew | OVERCONSTRAINED | 320 | 20.768750 | 18.234375 | 12.202829% |
| productionLineNew | UNDERCONSTRAINED | 557 | 20.484740 | 16.321364 | 20.324277% |
| productionLine_v1 | BOTH | 107 | 14.280374 | 12.392523 | 13.219895% |
| productionLine_v1 | CORRECT | 145 | 14.151724 | 12.572414 | 11.159844% |
| productionLine_v1 | OVERCONSTRAINED | 100 | 15.450000 | 13.120000 | 15.080906% |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 7.960784 | 7.254902 | 8.866995% |
| productionLine_v2 | BOTH | 870 | 20.481609 | 17.596552 | 14.086088% |
| productionLine_v2 | CORRECT | 1124 | 19.501779 | 17.578292 | 9.863139% |
| productionLine_v2 | OVERCONSTRAINED | 638 | 21.119122 | 19.147335 | 9.336500% |
| productionLine_v2 | UNDERCONSTRAINED | 737 | 19.852103 | 17.104478 | 13.840476% |
| socialMedia | BOTH | 4982 | 24.202328 | 19.224006 | 20.569599% |
| socialMedia | CORRECT | 4550 | 18.673626 | 14.909890 | 20.155358% |
| socialMedia | OVERCONSTRAINED | 1597 | 24.428929 | 20.727614 | 15.151360% |
| socialMedia | UNDERCONSTRAINED | 2871 | 22.559387 | 17.757227 | 21.286747% |
| trainStationNew | BOTH | 2325 | 19.703656 | 18.311398 | 7.065989% |
| trainStationNew | CORRECT | 1601 | 15.620237 | 15.617739 | 0.015995% |
| trainStationNew | OVERCONSTRAINED | 689 | 17.805515 | 16.460087 | 7.556244% |
| trainStationNew | UNDERCONSTRAINED | 1302 | 13.921659 | 12.264209 | 11.905550% |
| trainStationOld | BOTH | 357 | 20.532213 | 21.753501 | -5.948158% |
| trainStationOld | CORRECT | 111 | 14.342342 | 15.477477 | -7.914573% |
| trainStationOld | OVERCONSTRAINED | 201 | 14.069652 | 16.054726 | -14.108911% |
| trainStationOld | UNDERCONSTRAINED | 207 | 19.420290 | 16.985507 | 12.537313% |
| trash_fol | BOTH | 377 | 12.641910 | 10.392573 | 17.792698% |
| trash_fol | CORRECT | 1667 | 11.346131 | 8.600480 | 24.199006% |
| trash_fol | OVERCONSTRAINED | 217 | 13.382488 | 11.658986 | 12.878788% |
| trash_fol | UNDERCONSTRAINED | 104 | 17.336538 | 12.798077 | 26.178591% |
| trash_ltl | BOTH | 1486 | 11.643338 | 14.562584 | -25.072246% |
| trash_ltl | CORRECT | 863 | 10.899189 | 12.676709 | -16.308739% |
| trash_ltl | OVERCONSTRAINED | 546 | 10.882784 | 13.250916 | -21.760350% |
| trash_ltl | UNDERCONSTRAINED | 835 | 10.937725 | 12.825150 | -17.256104% |
| trash_rl | BOTH | 591 | 8.737733 | 8.739425 | -0.019365% |
| trash_rl | CORRECT | 1009 | 8.536174 | 7.673935 | 10.101010% |
| trash_rl | OVERCONSTRAINED | 334 | 8.149701 | 8.233533 | -1.028655% |
| trash_rl | UNDERCONSTRAINED | 132 | 13.515152 | 11.310606 | 16.311659% |

## Distance Averages Overall And By Problem Class And Status

Raw columns use edit-distance units. Relative columns divide each distance by the larger corresponding representation of the student-oracle pair: body characters for Levenshtein, raw AST nodes for AST distance, and canonical-form size for canonical distance. Identical raw-AST pairs skipped by the test are excluded.

| Problem class | Semantic correctness class | Comparisons | Avg Levenshtein | Avg raw AST | Avg Fast Rewrite IR | Avg representative TED | Avg Certificate-Integrated IR | Avg relative Levenshtein | Avg relative raw AST | Avg relative Fast Rewrite IR | Avg relative representative TED | Avg relative Certificate-Integrated IR |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **All problem classes** | **All statuses** | **61598** | **39.261064** | **17.086902** | **13.372512** | **31.127115** | **13.372512** | **0.547644** | **0.833664** | **0.694636** | **0.892056** | **0.694636** |
| classroom_fol | BOTH | 1696 | 54.403302 | 23.034788 | 19.123231 | 38.491745 | 19.123231 | 0.624351 | 0.887834 | 0.827977 | 0.981083 | 0.827977 |
| classroom_fol | CORRECT | 1613 | 34.698078 | 14.737756 | 9.600124 | 21.824551 | 9.600124 | 0.537345 | 0.839291 | 0.524591 | 0.715965 | 0.524591 |
| classroom_fol | OVERCONSTRAINED | 383 | 44.506527 | 17.605744 | 14.898172 | 31.002611 | 14.898172 | 0.596239 | 0.848067 | 0.793971 | 0.979471 | 0.793971 |
| classroom_fol | UNDERCONSTRAINED | 311 | 56.729904 | 22.768489 | 16.665595 | 36.742765 | 16.665595 | 0.606512 | 0.839564 | 0.754148 | 0.947339 | 0.754148 |
| classroom_rl | BOTH | 1219 | 35.016407 | 13.497129 | 11.689910 | 26.514356 | 11.689910 | 0.574684 | 0.803115 | 0.743041 | 0.942965 | 0.743041 |
| classroom_rl | CORRECT | 1118 | 21.346154 | 8.852415 | 5.581395 | 14.512522 | 5.581395 | 0.439188 | 0.699531 | 0.403698 | 0.632278 | 0.403698 |
| classroom_rl | OVERCONSTRAINED | 547 | 23.131627 | 9.968921 | 9.488117 | 22.702011 | 9.488117 | 0.487860 | 0.731131 | 0.687247 | 0.895492 | 0.687247 |
| classroom_rl | UNDERCONSTRAINED | 499 | 30.961924 | 12.152305 | 10.204409 | 24.236473 | 10.204409 | 0.495818 | 0.714155 | 0.677549 | 0.862771 | 0.677549 |
| coursesNew | BOTH | 1803 | 53.808098 | 23.124792 | 18.384359 | 42.525236 | 18.384359 | 0.614704 | 0.941881 | 0.870485 | 1.056580 | 0.870485 |
| coursesNew | CORRECT | 1338 | 38.111360 | 16.027653 | 11.306428 | 24.690583 | 11.306428 | 0.589369 | 0.895927 | 0.760800 | 0.996327 | 0.760800 |
| coursesNew | OVERCONSTRAINED | 327 | 43.134557 | 17.171254 | 12.727829 | 28.795107 | 12.727829 | 0.664941 | 0.915757 | 0.804733 | 1.055032 | 0.804733 |
| coursesNew | UNDERCONSTRAINED | 1453 | 44.737784 | 19.990365 | 16.146593 | 37.088094 | 16.146593 | 0.528858 | 0.856754 | 0.807076 | 0.965677 | 0.807076 |
| coursesOld | BOTH | 4001 | 57.329168 | 23.793302 | 19.550612 | 46.105974 | 19.550612 | 0.614074 | 0.925301 | 0.864366 | 1.065466 | 0.864366 |
| coursesOld | CORRECT | 2148 | 38.013501 | 14.661080 | 8.990689 | 20.742086 | 8.990689 | 0.591233 | 0.892638 | 0.691343 | 0.941761 | 0.691343 |
| coursesOld | OVERCONSTRAINED | 763 | 46.423329 | 18.336828 | 13.766710 | 32.699869 | 13.766710 | 0.647316 | 0.919405 | 0.766224 | 1.038577 | 0.766224 |
| coursesOld | UNDERCONSTRAINED | 2576 | 47.348602 | 19.390916 | 15.889363 | 36.557453 | 15.889363 | 0.531564 | 0.814440 | 0.809168 | 0.976645 | 0.809168 |
| cv_v1 | BOTH | 258 | 53.255814 | 24.891473 | 21.798450 | 53.406977 | 21.798450 | 0.661750 | 0.948298 | 0.824423 | 1.027154 | 0.824423 |
| cv_v1 | CORRECT | 106 | 27.886792 | 15.877358 | 9.009434 | 23.839623 | 9.009434 | 0.405510 | 0.719290 | 0.478493 | 0.638772 | 0.478493 |
| cv_v1 | OVERCONSTRAINED | 225 | 48.715556 | 22.284444 | 16.577778 | 42.995556 | 16.577778 | 0.591220 | 0.844972 | 0.696588 | 0.915258 | 0.696588 |
| cv_v1 | UNDERCONSTRAINED | 219 | 44.013699 | 18.602740 | 14.872146 | 38.228311 | 14.872146 | 0.687474 | 0.900143 | 0.725971 | 0.977718 | 0.725971 |
| cv_v2 | BOTH | 71 | 59.929577 | 34.309859 | 35.563380 | 76.042254 | 35.563380 | 0.599896 | 1.025868 | 0.965691 | 1.024739 | 0.965691 |
| cv_v2 | CORRECT | 57 | 30.473684 | 17.140351 | 15.526316 | 43.333333 | 15.526316 | 0.430811 | 0.762514 | 0.637453 | 0.882409 | 0.637453 |
| cv_v2 | OVERCONSTRAINED | 105 | 53.790476 | 30.571429 | 30.952381 | 70.447619 | 30.952381 | 0.572770 | 0.992836 | 0.876539 | 1.011840 | 0.876539 |
| cv_v2 | UNDERCONSTRAINED | 40 | 51.525000 | 29.625000 | 31.950000 | 68.725000 | 31.950000 | 0.590867 | 1.066017 | 0.991102 | 1.126016 | 0.991102 |
| graphs | BOTH | 361 | 24.570637 | 12.360111 | 10.202216 | 26.387812 | 10.202216 | 0.648332 | 0.920265 | 0.758983 | 1.006959 | 0.758983 |
| graphs | CORRECT | 820 | 25.169512 | 11.375610 | 8.264634 | 22.615854 | 8.264634 | 0.594930 | 0.798086 | 0.623751 | 0.955467 | 0.623751 |
| graphs | OVERCONSTRAINED | 645 | 17.427907 | 10.218605 | 8.567442 | 25.815504 | 8.567442 | 0.479910 | 0.713761 | 0.657442 | 0.985185 | 0.657442 |
| graphs | UNDERCONSTRAINED | 326 | 24.696319 | 12.245399 | 9.073620 | 22.153374 | 9.073620 | 0.617945 | 0.877245 | 0.756310 | 1.001397 | 0.756310 |
| lts | BOTH | 555 | 50.536937 | 26.234234 | 21.518919 | 36.945946 | 21.518919 | 0.641920 | 0.923262 | 0.789811 | 0.993224 | 0.789811 |
| lts | CORRECT | 249 | 29.991968 | 14.582329 | 9.767068 | 19.550201 | 9.767068 | 0.550300 | 0.747385 | 0.537382 | 0.765548 | 0.537382 |
| lts | OVERCONSTRAINED | 458 | 46.735808 | 23.364629 | 20.290393 | 36.010917 | 20.290393 | 0.615166 | 0.856865 | 0.799973 | 1.020590 | 0.799973 |
| lts | UNDERCONSTRAINED | 254 | 39.291339 | 19.862205 | 17.173228 | 33.110236 | 17.173228 | 0.556787 | 0.783206 | 0.785020 | 1.006375 | 0.785020 |
| productionLineNew | BOTH | 656 | 45.213415 | 20.420732 | 16.977134 | 38.423780 | 16.977134 | 0.509207 | 0.874209 | 0.772897 | 0.944775 | 0.772897 |
| productionLineNew | CORRECT | 693 | 34.992785 | 15.523810 | 9.821068 | 21.784993 | 9.821068 | 0.445274 | 0.744545 | 0.477908 | 0.666598 | 0.477908 |
| productionLineNew | OVERCONSTRAINED | 320 | 39.903125 | 17.987500 | 13.628125 | 32.221875 | 13.628125 | 0.459963 | 0.780481 | 0.643349 | 0.812166 | 0.643349 |
| productionLineNew | UNDERCONSTRAINED | 557 | 44.946140 | 22.021544 | 17.922801 | 39.256732 | 17.922801 | 0.528572 | 0.948695 | 0.774924 | 0.957162 | 0.774924 |
| productionLine_v1 | BOTH | 107 | 32.962617 | 15.785047 | 11.177570 | 30.467290 | 11.177570 | 0.531859 | 0.904081 | 0.704924 | 1.002612 | 0.704924 |
| productionLine_v1 | CORRECT | 145 | 24.048276 | 11.868966 | 9.248276 | 23.020690 | 9.248276 | 0.434531 | 0.765052 | 0.682386 | 0.875260 | 0.682386 |
| productionLine_v1 | OVERCONSTRAINED | 100 | 27.890000 | 14.100000 | 12.820000 | 33.160000 | 12.820000 | 0.451724 | 0.785496 | 0.772228 | 0.983201 | 0.772228 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 24.973856 | 9.032680 | 7.241830 | 17.124183 | 7.241830 | 0.578122 | 0.708447 | 0.658159 | 0.797770 | 0.658159 |
| productionLine_v2 | BOTH | 870 | 44.462069 | 19.970115 | 16.163218 | 36.719540 | 16.163218 | 0.499213 | 0.853255 | 0.752669 | 0.938204 | 0.752669 |
| productionLine_v2 | CORRECT | 1124 | 40.614769 | 16.917260 | 12.183274 | 26.784698 | 12.183274 | 0.477882 | 0.760295 | 0.544660 | 0.779765 | 0.544660 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 45.692790 | 19.641066 | 15.780564 | 35.943574 | 15.780564 | 0.495962 | 0.844679 | 0.714870 | 0.891290 | 0.714870 |
| productionLine_v2 | UNDERCONSTRAINED | 737 | 46.293080 | 20.054274 | 16.748982 | 35.320217 | 16.748982 | 0.540061 | 0.880948 | 0.746865 | 0.930811 | 0.746865 |
| socialMedia | BOTH | 4982 | 50.487756 | 22.307507 | 16.604175 | 41.383782 | 16.604175 | 0.581993 | 0.859294 | 0.783319 | 1.031563 | 0.783319 |
| socialMedia | CORRECT | 4550 | 28.614945 | 14.883736 | 9.687253 | 23.494945 | 9.687253 | 0.419222 | 0.695863 | 0.517838 | 0.670027 | 0.517838 |
| socialMedia | OVERCONSTRAINED | 1597 | 46.153413 | 22.495304 | 17.846587 | 43.027552 | 17.846587 | 0.543362 | 0.841129 | 0.762971 | 1.002871 | 0.762971 |
| socialMedia | UNDERCONSTRAINED | 2871 | 43.909091 | 18.908743 | 15.663184 | 40.497736 | 15.663184 | 0.533680 | 0.785731 | 0.793606 | 1.054407 | 0.793606 |
| trainStationNew | BOTH | 2325 | 43.576774 | 17.474839 | 16.410753 | 39.409892 | 16.410753 | 0.588892 | 0.819806 | 0.763743 | 0.922274 | 0.763743 |
| trainStationNew | CORRECT | 1601 | 25.845097 | 11.334791 | 7.020612 | 16.669582 | 7.020612 | 0.461784 | 0.658098 | 0.370043 | 0.468801 | 0.370043 |
| trainStationNew | OVERCONSTRAINED | 689 | 33.788099 | 15.364296 | 10.830189 | 27.309144 | 10.830189 | 0.506348 | 0.767370 | 0.557614 | 0.744684 | 0.557614 |
| trainStationNew | UNDERCONSTRAINED | 1302 | 27.489247 | 10.981567 | 15.790323 | 35.552227 | 15.790323 | 0.509954 | 0.682687 | 0.808885 | 0.894039 | 0.808885 |
| trainStationOld | BOTH | 357 | 56.574230 | 29.459384 | 27.638655 | 60.675070 | 27.638655 | 0.629920 | 1.059249 | 0.898743 | 1.025223 | 0.898743 |
| trainStationOld | CORRECT | 111 | 29.864865 | 13.441441 | 7.648649 | 18.549550 | 7.648649 | 0.531537 | 0.877128 | 0.436753 | 0.610537 | 0.436753 |
| trainStationOld | OVERCONSTRAINED | 201 | 37.885572 | 17.547264 | 14.845771 | 33.407960 | 14.845771 | 0.570660 | 1.019222 | 0.719520 | 0.965646 | 0.719520 |
| trainStationOld | UNDERCONSTRAINED | 207 | 47.159420 | 21.826087 | 16.893720 | 37.772947 | 16.893720 | 0.602022 | 0.976935 | 0.779141 | 0.916040 | 0.779141 |
| trash_fol | BOTH | 377 | 27.262599 | 11.514589 | 8.161804 | 17.498674 | 8.161804 | 0.613723 | 0.916050 | 0.743485 | 0.910304 | 0.743485 |
| trash_fol | CORRECT | 1667 | 26.151170 | 11.079184 | 5.072585 | 11.678464 | 5.072585 | 0.649266 | 0.966178 | 0.417746 | 0.552682 | 0.417746 |
| trash_fol | OVERCONSTRAINED | 217 | 35.138249 | 12.834101 | 9.589862 | 21.442396 | 9.589862 | 0.684851 | 0.904688 | 0.743298 | 0.949718 | 0.743298 |
| trash_fol | UNDERCONSTRAINED | 104 | 38.865385 | 15.557692 | 10.096154 | 21.471154 | 10.096154 | 0.655198 | 0.892703 | 0.736853 | 0.871325 | 0.736853 |
| trash_ltl | BOTH | 1486 | 29.627187 | 10.890983 | 10.971063 | 22.517497 | 10.971063 | 0.538142 | 0.868419 | 0.678752 | 0.858067 | 0.678752 |
| trash_ltl | CORRECT | 863 | 20.166860 | 8.126304 | 4.095017 | 8.348783 | 4.095017 | 0.385829 | 0.736275 | 0.264727 | 0.332159 | 0.264727 |
| trash_ltl | OVERCONSTRAINED | 546 | 23.205128 | 8.930403 | 6.952381 | 18.216117 | 6.952381 | 0.470347 | 0.801440 | 0.507436 | 0.821823 | 0.507436 |
| trash_ltl | UNDERCONSTRAINED | 835 | 25.899401 | 9.972455 | 10.464671 | 20.402395 | 10.464671 | 0.485105 | 0.862441 | 0.743630 | 0.900295 | 0.743630 |
| trash_rl | BOTH | 591 | 18.964467 | 8.086294 | 6.438240 | 15.135364 | 6.438240 | 0.577751 | 0.876816 | 0.680079 | 0.883340 | 0.680079 |
| trash_rl | CORRECT | 1009 | 18.356789 | 8.499504 | 4.437066 | 11.483647 | 4.437066 | 0.582256 | 0.916752 | 0.479395 | 0.741811 | 0.479395 |
| trash_rl | OVERCONSTRAINED | 334 | 20.359281 | 8.149701 | 6.254491 | 15.053892 | 6.254491 | 0.612100 | 0.872160 | 0.655978 | 0.910396 | 0.655978 |
| trash_rl | UNDERCONSTRAINED | 132 | 28.045455 | 12.848485 | 8.530303 | 21.621212 | 8.530303 | 0.617090 | 0.893899 | 0.684526 | 0.921046 | 0.684526 |

## Reward Comparison

- Rewarded files: 61598
- Reward failures: 0
- Reward pool size: 100
- Rewards enabled: true
- Average candidate reward: 0.554601
- Average ground-truth self reward: 1.000000
- Average reward gap: 0.445399
- Pearson correlation sample: non-CORRECT rewarded predicates (42386 files)
- Pearson correlation, Certificate-Integrated IR distance vs candidate reward: -0.065518

- Pearson correlation, canonical representative TED vs candidate reward: -0.064781
- Pearson correlation, Fast Rewrite IR distance vs candidate reward: -0.065518
- Pearson correlation, Levenshtein vs candidate reward: -0.090795
- Pearson correlation, raw AST tree distance vs candidate reward: -0.087821

- Pearson correlation, normalized raw AST distance vs candidate reward: -0.071160
- Pearson correlation, normalized Certificate-Integrated IR distance vs candidate reward: -0.092317

- Pearson correlation, normalized canonical representative TED vs candidate reward: -0.105438

- Pearson correlation, normalized Fast Rewrite IR distance vs candidate reward: -0.092317

## By Problem Class And Status

| Problem class | Status | Files | Successes | Skipped | Failures | Avg distance | Avg reward | Corr(distance,reward) | Min | Max |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| classroom_fol | BOTH | 1696 | 1696 | 0 | 0 | 19.123231 | 0.221406 | -0.100038 | 1 | 54 |
| classroom_fol | CORRECT | 1884 | 1613 | 271 | 0 | 9.600124 | 1.000000 | 0.000000 | 0 | 39 |
| classroom_fol | OVERCONSTRAINED | 383 | 383 | 0 | 0 | 14.898172 | 0.418354 | 0.140483 | 1 | 57 |
| classroom_fol | UNDERCONSTRAINED | 311 | 311 | 0 | 0 | 16.665595 | 0.275754 | 0.400556 | 1 | 43 |
| classroom_rl | BOTH | 1219 | 1219 | 0 | 0 | 11.689910 | 0.258242 | -0.023910 | 1 | 57 |
| classroom_rl | CORRECT | 1764 | 1118 | 646 | 0 | 5.581395 | 1.000000 | 0.000000 | 0 | 43 |
| classroom_rl | OVERCONSTRAINED | 547 | 547 | 0 | 0 | 9.488117 | 0.422926 | 0.126745 | 1 | 47 |
| classroom_rl | UNDERCONSTRAINED | 499 | 499 | 0 | 0 | 10.204409 | 0.174385 | 0.329742 | 1 | 31 |
| coursesNew | BOTH | 1803 | 1803 | 0 | 0 | 18.384359 | 0.246501 | -0.195070 | 1 | 61 |
| coursesNew | CORRECT | 1371 | 1338 | 33 | 0 | 11.306428 | 1.000000 | 0.000000 | 0 | 39 |
| coursesNew | OVERCONSTRAINED | 327 | 327 | 0 | 0 | 12.727829 | 0.540050 | -0.048829 | 1 | 59 |
| coursesNew | UNDERCONSTRAINED | 1453 | 1453 | 0 | 0 | 16.146593 | 0.425532 | -0.160107 | 1 | 51 |
| coursesOld | BOTH | 4001 | 4001 | 0 | 0 | 19.550612 | 0.203963 | -0.155703 | 1 | 166 |
| coursesOld | CORRECT | 2284 | 2148 | 136 | 0 | 8.990689 | 1.000000 | 0.000000 | 0 | 43 |
| coursesOld | OVERCONSTRAINED | 763 | 763 | 0 | 0 | 13.766710 | 0.446171 | -0.147710 | 1 | 69 |
| coursesOld | UNDERCONSTRAINED | 2576 | 2576 | 0 | 0 | 15.889363 | 0.415217 | -0.148884 | 1 | 58 |
| cv_v1 | BOTH | 258 | 258 | 0 | 0 | 21.798450 | 0.228550 | 0.020234 | 4 | 50 |
| cv_v1 | CORRECT | 155 | 106 | 49 | 0 | 9.009434 | 1.000000 | 0.000000 | 0 | 41 |
| cv_v1 | OVERCONSTRAINED | 225 | 225 | 0 | 0 | 16.577778 | 0.147501 | -0.100181 | 2 | 42 |
| cv_v1 | UNDERCONSTRAINED | 219 | 219 | 0 | 0 | 14.872146 | 0.194329 | 0.257521 | 3 | 37 |
| cv_v2 | BOTH | 71 | 71 | 0 | 0 | 35.563380 | 0.205966 | -0.055391 | 3 | 97 |
| cv_v2 | CORRECT | 64 | 57 | 7 | 0 | 15.526316 | 1.000000 | 0.000000 | 0 | 50 |
| cv_v2 | OVERCONSTRAINED | 105 | 105 | 0 | 0 | 30.952381 | 0.299230 | 0.172616 | 1 | 98 |
| cv_v2 | UNDERCONSTRAINED | 40 | 40 | 0 | 0 | 31.950000 | 0.437210 | 0.531878 | 3 | 95 |
| graphs | BOTH | 361 | 361 | 0 | 0 | 10.202216 | 0.304664 | 0.097870 | 1 | 36 |
| graphs | CORRECT | 1058 | 820 | 238 | 0 | 8.264634 | 0.999999 | 0.000000 | 0 | 51 |
| graphs | OVERCONSTRAINED | 645 | 645 | 0 | 0 | 8.567442 | 0.443294 | -0.063808 | 1 | 30 |
| graphs | UNDERCONSTRAINED | 326 | 326 | 0 | 0 | 9.073620 | 0.487304 | 0.190637 | 1 | 29 |
| lts | BOTH | 555 | 555 | 0 | 0 | 21.518919 | 0.189667 | 0.344865 | 1 | 64 |
| lts | CORRECT | 577 | 249 | 328 | 0 | 9.767068 | 1.000000 | 0.000000 | 0 | 35 |
| lts | OVERCONSTRAINED | 458 | 458 | 0 | 0 | 20.290393 | 0.321068 | 0.244632 | 1 | 64 |
| lts | UNDERCONSTRAINED | 254 | 254 | 0 | 0 | 17.173228 | 0.172204 | 0.280936 | 1 | 64 |
| productionLineNew | BOTH | 656 | 656 | 0 | 0 | 16.977134 | 0.294607 | -0.166603 | 1 | 70 |
| productionLineNew | CORRECT | 818 | 693 | 125 | 0 | 9.821068 | 1.000000 | 0.000000 | 0 | 80 |
| productionLineNew | OVERCONSTRAINED | 320 | 320 | 0 | 0 | 13.628125 | 0.329941 | -0.292513 | 1 | 55 |
| productionLineNew | UNDERCONSTRAINED | 557 | 557 | 0 | 0 | 17.922801 | 0.552549 | -0.195117 | 1 | 79 |
| productionLine_v1 | BOTH | 107 | 107 | 0 | 0 | 11.177570 | 0.144778 | 0.519866 | 1 | 24 |
| productionLine_v1 | CORRECT | 239 | 145 | 94 | 0 | 9.248276 | 1.000000 | 0.000000 | 0 | 33 |
| productionLine_v1 | OVERCONSTRAINED | 100 | 100 | 0 | 0 | 12.820000 | 0.047098 | 0.158983 | 1 | 29 |
| productionLine_v1 | UNDERCONSTRAINED | 153 | 153 | 0 | 0 | 7.241830 | 0.440088 | -0.203769 | 2 | 23 |
| productionLine_v2 | BOTH | 870 | 870 | 0 | 0 | 16.163218 | 0.307091 | -0.118219 | 1 | 84 |
| productionLine_v2 | CORRECT | 1326 | 1124 | 202 | 0 | 12.183274 | 1.000000 | 0.000000 | 0 | 76 |
| productionLine_v2 | OVERCONSTRAINED | 638 | 638 | 0 | 0 | 15.780564 | 0.352790 | -0.387645 | 1 | 68 |
| productionLine_v2 | UNDERCONSTRAINED | 737 | 737 | 0 | 0 | 16.748982 | 0.693635 | -0.009949 | 1 | 75 |
| socialMedia | BOTH | 4982 | 4982 | 0 | 0 | 16.604175 | 0.187684 | 0.026793 | 1 | 92 |
| socialMedia | CORRECT | 4945 | 4550 | 395 | 0 | 9.687253 | 0.999560 | 0.000000 | 0 | 119 |
| socialMedia | OVERCONSTRAINED | 1597 | 1597 | 0 | 0 | 17.846587 | 0.108430 | -0.001207 | 1 | 95 |
| socialMedia | UNDERCONSTRAINED | 2871 | 2871 | 0 | 0 | 15.663184 | 0.645759 | 0.210265 | 1 | 86 |
| trainStationNew | BOTH | 2325 | 2325 | 0 | 0 | 16.410753 | 0.372981 | 0.058055 | 1 | 95 |
| trainStationNew | CORRECT | 1953 | 1601 | 352 | 0 | 7.020612 | 1.000000 | 0.000000 | 0 | 91 |
| trainStationNew | OVERCONSTRAINED | 689 | 689 | 0 | 0 | 10.830189 | 0.796660 | -0.098201 | 1 | 55 |
| trainStationNew | UNDERCONSTRAINED | 1302 | 1302 | 0 | 0 | 15.790323 | 0.648703 | -0.050798 | 1 | 47 |
| trainStationOld | BOTH | 357 | 357 | 0 | 0 | 27.638655 | 0.276158 | 0.114676 | 2 | 95 |
| trainStationOld | CORRECT | 185 | 111 | 74 | 0 | 7.648649 | 0.999996 | 0.000000 | 0 | 31 |
| trainStationOld | OVERCONSTRAINED | 201 | 201 | 0 | 0 | 14.845771 | 0.550904 | -0.029471 | 1 | 58 |
| trainStationOld | UNDERCONSTRAINED | 207 | 207 | 0 | 0 | 16.893720 | 0.330656 | -0.096561 | 1 | 54 |
| trash_fol | BOTH | 377 | 377 | 0 | 0 | 8.161804 | 0.302927 | 0.283140 | 1 | 55 |
| trash_fol | CORRECT | 1982 | 1667 | 315 | 0 | 5.072585 | 1.000000 | 0.000000 | 0 | 19 |
| trash_fol | OVERCONSTRAINED | 217 | 217 | 0 | 0 | 9.589862 | 0.337689 | 0.261496 | 1 | 24 |
| trash_fol | UNDERCONSTRAINED | 104 | 104 | 0 | 0 | 10.096154 | 0.487209 | -0.023157 | 1 | 20 |
| trash_ltl | BOTH | 1486 | 1486 | 0 | 0 | 10.971063 | 0.366455 | 0.167923 | 1 | 31 |
| trash_ltl | CORRECT | 1440 | 863 | 577 | 0 | 4.095017 | 1.000000 | 0.000000 | 0 | 18 |
| trash_ltl | OVERCONSTRAINED | 546 | 546 | 0 | 0 | 6.952381 | 0.633484 | -0.135152 | 1 | 22 |
| trash_ltl | UNDERCONSTRAINED | 835 | 835 | 0 | 0 | 10.464671 | 0.578260 | 0.115369 | 1 | 29 |
| trash_rl | BOTH | 591 | 591 | 0 | 0 | 6.438240 | 0.342525 | 0.238513 | 1 | 34 |
| trash_rl | CORRECT | 1649 | 1009 | 640 | 0 | 4.437066 | 1.000000 | 0.000000 | 0 | 28 |
| trash_rl | OVERCONSTRAINED | 334 | 334 | 0 | 0 | 6.254491 | 0.366014 | -0.098529 | 1 | 24 |
| trash_rl | UNDERCONSTRAINED | 132 | 132 | 0 | 0 | 8.530303 | 0.370073 | -0.206550 | 1 | 23 |
