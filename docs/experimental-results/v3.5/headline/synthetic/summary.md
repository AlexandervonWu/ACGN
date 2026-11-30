# Synthetic Typed/Untyped Representation Runtime

- Run: `b8744567-6ad3-467a-866e-6272fbaf4c52`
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
| untyped | 540 | 442 | 81.85% | 0.800756 | 45.331294 | 0.651367 | 45.145906 |
| typed | 540 | 530 | 98.15% | 0.163944 | 1.964365 | 0.029151 | 1.796250 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.800756 | 45.331294 | 0.651367 | 45.145906 |
| typed | 442 | 442 | 100.00% | 0.163927 | 1.064465 | 0.028157 | 0.935612 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.800683 | 30.812089 | 0.642412 | 30.682999 |
| typed | 108 | 106 | 98.15% | 0.163975 | 1.801126 | 0.028017 | 1.641228 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.800645 | 32.275508 | 0.639114 | 32.124525 |
| typed | 108 | 106 | 98.15% | 0.163904 | 1.914599 | 0.026904 | 1.748855 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.914097 | 44.433887 | 0.746392 | 44.288836 |
| typed | 108 | 106 | 98.15% | 0.163979 | 2.432451 | 0.029317 | 2.288140 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.800635 | 42.847640 | 0.641578 | 42.708445 |
| typed | 108 | 106 | 98.15% | 0.164014 | 2.000998 | 0.029357 | 1.857504 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.019960 | 56.985632 | 0.884685 | 56.850495 |
| typed | 108 | 106 | 98.15% | 0.163916 | 3.114705 | 0.031984 | 2.954066 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163803 | 0.164493 | 0.014219 | 0.016901 |
| typed | 20 | 20 | 100.00% | 0.163779 | 0.164503 | 0.016381 | 0.019407 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163858 | 0.164483 | 0.015808 | 0.021252 |
| typed | 30 | 30 | 100.00% | 0.163845 | 0.164113 | 0.018355 | 0.022391 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163865 | 0.164148 | 0.023576 | 0.029406 |
| typed | 40 | 40 | 100.00% | 0.163836 | 0.164047 | 0.020287 | 0.032770 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200341 | 0.200649 | 0.046674 | 0.070016 |
| typed | 50 | 50 | 100.00% | 0.163821 | 0.200585 | 0.024032 | 0.060924 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.363941 | 0.431901 | 0.205741 | 0.282731 |
| typed | 60 | 60 | 100.00% | 0.163919 | 0.431809 | 0.026779 | 0.268820 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.864181 | 1.114195 | 0.715460 | 0.929739 |
| typed | 70 | 70 | 100.00% | 0.164104 | 0.964847 | 0.030342 | 0.831090 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 3.990492 | 5.965772 | 3.821917 | 5.797342 |
| typed | 80 | 80 | 100.00% | 0.164036 | 4.715678 | 0.032893 | 4.574507 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 38.011843 | 56.985632 | 37.867224 | 56.850495 |
| typed | 90 | 90 | 100.00% | 0.200358 | 45.529565 | 0.036552 | 45.362820 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 276.964424 | 279.622235 | 276.818671 | 279.476070 |
| typed | 100 | 90 | 90.00% | 0.200436 | 2.432451 | 0.038008 | 2.288140 |
