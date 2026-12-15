# Synthetic Typed/Untyped Representation Runtime

- Run: `80c01116-219b-493c-a214-61bdbb10a535`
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
| untyped | 540 | 442 | 81.85% | 0.863848 | 46.016492 | 0.673794 | 45.825533 |
| typed | 540 | 530 | 98.15% | 0.200423 | 1.832413 | 0.029477 | 1.655598 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.863848 | 46.016492 | 0.673794 | 45.825533 |
| typed | 442 | 442 | 100.00% | 0.200414 | 1.064138 | 0.028063 | 0.905063 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.824018 | 31.725458 | 0.664267 | 31.564923 |
| typed | 108 | 106 | 98.15% | 0.200424 | 1.804030 | 0.029318 | 1.652959 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.808397 | 32.779403 | 0.639214 | 32.591925 |
| typed | 108 | 106 | 98.15% | 0.200405 | 1.804082 | 0.027578 | 1.651802 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.964077 | 45.018665 | 0.773018 | 44.857540 |
| typed | 108 | 106 | 98.15% | 0.200423 | 2.564677 | 0.030555 | 2.381373 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.848152 | 44.079801 | 0.671274 | 43.895670 |
| typed | 108 | 106 | 98.15% | 0.200429 | 1.802057 | 0.028899 | 1.645785 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.089041 | 57.533151 | 0.901841 | 57.336707 |
| typed | 108 | 106 | 98.15% | 0.200440 | 3.016826 | 0.031894 | 2.848294 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163795 | 0.164484 | 0.014349 | 0.018364 |
| typed | 20 | 20 | 100.00% | 0.163833 | 0.164055 | 0.015590 | 0.021093 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163860 | 0.200463 | 0.015601 | 0.020142 |
| typed | 30 | 30 | 100.00% | 0.163847 | 0.200725 | 0.018195 | 0.026879 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.200260 | 0.200570 | 0.025165 | 0.033614 |
| typed | 40 | 40 | 100.00% | 0.163849 | 0.200524 | 0.019900 | 0.034914 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200427 | 0.231733 | 0.048670 | 0.065543 |
| typed | 50 | 50 | 100.00% | 0.200324 | 0.215630 | 0.024035 | 0.064070 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.400404 | 0.463906 | 0.213995 | 0.282722 |
| typed | 60 | 60 | 100.00% | 0.200419 | 0.400663 | 0.027980 | 0.225814 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.914083 | 1.114653 | 0.724943 | 0.952768 |
| typed | 70 | 70 | 100.00% | 0.200480 | 0.964000 | 0.032005 | 0.807390 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 4.190383 | 6.217383 | 4.007081 | 6.052338 |
| typed | 80 | 80 | 100.00% | 0.200457 | 4.966395 | 0.031516 | 4.792523 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 38.727908 | 57.533151 | 38.549456 | 57.336707 |
| typed | 90 | 90 | 100.00% | 0.200496 | 46.214741 | 0.035678 | 46.030737 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 268.555943 | 268.611290 | 268.371077 | 268.419985 |
| typed | 100 | 90 | 90.00% | 0.200489 | 2.364555 | 0.038294 | 2.174456 |
