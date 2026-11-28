# Synthetic Typed/Untyped Representation Runtime

- Run: `1ded0756-4e92-4245-8560-8df6b23e7d88`
- Complete schedule: `True`
- Deadline: 300.0 seconds per predicate per arm.
- Child heap: 768m; concurrent isolated JVMs: 8.
- Permutation, symmetry, alpha-pass, rewrite-pass, term-size and rebuild caps: disabled in this synthetic path.
- Success means completed representation construction, not semantic equivalence or repair correctness.
- Runtime includes JVM startup, parsing, construction and output; engine excludes parsing/startup but includes adaptation.
- Median/P95 use successes only; P95 is nearest rank. Failures and unfinished trials remain in the rate denominator.
- These independent-success statistics may have survivorship bias; compare the matched subset too.

## All Selected Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 540 | 442 | 81.85% | 0.800732 | 43.729317 | 0.658042 | 43.568916 |
| typed | 540 | 530 | 98.15% | 0.163884 | 1.914413 | 0.026746 | 1.744110 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.800732 | 43.729317 | 0.658042 | 43.568916 |
| typed | 442 | 442 | 100.00% | 0.163873 | 1.114315 | 0.025735 | 0.969377 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.739071 | 29.841925 | 0.592284 | 29.696146 |
| typed | 108 | 106 | 98.15% | 0.163866 | 1.714292 | 0.024739 | 1.538197 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.800673 | 31.124629 | 0.658042 | 30.979062 |
| typed | 108 | 106 | 98.15% | 0.163861 | 1.914413 | 0.025473 | 1.744110 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.939123 | 43.180585 | 0.783229 | 43.019625 |
| typed | 108 | 106 | 98.15% | 0.163897 | 2.364734 | 0.028567 | 2.218965 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.782332 | 42.179531 | 0.641032 | 41.998158 |
| typed | 108 | 106 | 98.15% | 0.163906 | 1.801002 | 0.026557 | 1.662698 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.005972 | 54.083693 | 0.867717 | 53.928358 |
| typed | 108 | 106 | 98.15% | 0.163904 | 3.008694 | 0.028296 | 2.878973 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163832 | 0.164122 | 0.013356 | 0.016678 |
| typed | 20 | 20 | 100.00% | 0.163875 | 0.164324 | 0.014922 | 0.018052 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163817 | 0.164002 | 0.015927 | 0.019698 |
| typed | 30 | 30 | 100.00% | 0.163824 | 0.163942 | 0.017021 | 0.021271 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163817 | 0.200376 | 0.024164 | 0.031363 |
| typed | 40 | 40 | 100.00% | 0.163836 | 0.163981 | 0.019053 | 0.029269 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200374 | 0.203525 | 0.044134 | 0.065080 |
| typed | 50 | 50 | 100.00% | 0.163802 | 0.200444 | 0.020520 | 0.053293 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.363956 | 0.431708 | 0.201264 | 0.287075 |
| typed | 60 | 60 | 100.00% | 0.163885 | 0.400530 | 0.024958 | 0.237846 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.913983 | 1.064174 | 0.731272 | 0.938309 |
| typed | 70 | 70 | 100.00% | 0.163880 | 0.964314 | 0.027289 | 0.802734 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 3.815367 | 5.817494 | 3.667143 | 5.670363 |
| typed | 80 | 80 | 100.00% | 0.163894 | 4.765240 | 0.030037 | 4.606330 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 36.677945 | 54.083693 | 36.511601 | 53.928358 |
| typed | 90 | 90 | 100.00% | 0.164056 | 44.215807 | 0.034743 | 44.060340 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 267.212563 | 269.017825 | 267.059930 | 268.869460 |
| typed | 100 | 90 | 90.00% | 0.200315 | 2.314572 | 0.035895 | 2.154227 |
