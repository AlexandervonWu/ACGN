# Synthetic Typed/Untyped Representation Runtime

- Run: `c1a11bd0-770c-4519-aaf7-da8cc49b00e8`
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
| untyped | 540 | 442 | 81.85% | 0.832163 | 45.816256 | 0.668296 | 45.666690 |
| typed | 540 | 530 | 98.15% | 0.200516 | 1.914360 | 0.029255 | 1.715303 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.832163 | 45.816256 | 0.668296 | 45.666690 |
| typed | 442 | 442 | 100.00% | 0.200488 | 1.164512 | 0.028156 | 0.970071 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.800950 | 31.211982 | 0.651397 | 31.026857 |
| typed | 108 | 106 | 98.15% | 0.200497 | 1.764430 | 0.026031 | 1.591855 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.802481 | 32.676812 | 0.639206 | 32.529500 |
| typed | 108 | 106 | 98.15% | 0.200472 | 1.764637 | 0.026587 | 1.598656 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.964164 | 44.778955 | 0.771032 | 44.585708 |
| typed | 108 | 106 | 98.15% | 0.200545 | 2.514544 | 0.029936 | 2.326659 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.848293 | 43.579172 | 0.677010 | 43.393704 |
| typed | 108 | 106 | 98.15% | 0.200553 | 1.864230 | 0.029480 | 1.708075 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.047967 | 56.836150 | 0.880605 | 56.689892 |
| typed | 108 | 106 | 98.15% | 0.200501 | 3.114935 | 0.031245 | 2.945292 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163972 | 0.164388 | 0.013817 | 0.016268 |
| typed | 20 | 20 | 100.00% | 0.163901 | 0.164265 | 0.015983 | 0.020301 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163897 | 0.164453 | 0.015626 | 0.020163 |
| typed | 30 | 30 | 100.00% | 0.164059 | 0.200639 | 0.017915 | 0.024026 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.164096 | 0.200670 | 0.023638 | 0.030670 |
| typed | 40 | 40 | 100.00% | 0.164028 | 0.200735 | 0.019818 | 0.033496 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200698 | 0.232100 | 0.048722 | 0.070184 |
| typed | 50 | 50 | 100.00% | 0.200307 | 0.207624 | 0.024356 | 0.060151 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.364278 | 0.464003 | 0.192536 | 0.279532 |
| typed | 60 | 60 | 100.00% | 0.200517 | 0.400571 | 0.028148 | 0.241383 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.914454 | 1.114192 | 0.738595 | 0.939019 |
| typed | 70 | 70 | 100.00% | 0.200672 | 0.964365 | 0.029677 | 0.788224 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 4.058455 | 6.202344 | 3.888859 | 6.048665 |
| typed | 80 | 80 | 100.00% | 0.200563 | 4.715457 | 0.030997 | 4.526252 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 38.152508 | 56.836150 | 37.987821 | 56.689892 |
| typed | 90 | 90 | 100.00% | 0.200735 | 45.930807 | 0.036585 | 45.709522 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 271.629079 | 272.331960 | 271.471006 | 272.171419 |
| typed | 100 | 90 | 90.00% | 0.200677 | 2.514544 | 0.037992 | 2.326659 |
