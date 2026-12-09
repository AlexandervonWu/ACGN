# Synthetic Typed/Untyped Representation Runtime

- Run: `8659068c-6f08-404b-8d67-edd4124e7672`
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
| untyped | 540 | 442 | 81.85% | 0.864910 | 48.088649 | 0.699840 | 47.898984 |
| typed | 540 | 530 | 98.15% | 0.200594 | 1.914212 | 0.030817 | 1.733431 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.864910 | 48.088649 | 0.699840 | 47.898984 |
| typed | 442 | 442 | 100.00% | 0.200571 | 1.201223 | 0.029398 | 1.016607 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.831871 | 31.775112 | 0.663071 | 31.610124 |
| typed | 108 | 106 | 98.15% | 0.200629 | 1.864284 | 0.030526 | 1.683151 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.864566 | 35.015110 | 0.688306 | 34.810636 |
| typed | 108 | 106 | 98.15% | 0.200537 | 1.864634 | 0.028561 | 1.682201 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.914236 | 44.928259 | 0.734271 | 44.728758 |
| typed | 108 | 106 | 98.15% | 0.200582 | 2.364489 | 0.031160 | 2.205134 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.848053 | 43.179658 | 0.676590 | 43.015470 |
| typed | 108 | 106 | 98.15% | 0.200606 | 1.800915 | 0.029807 | 1.629405 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.048082 | 56.652879 | 0.875554 | 56.483331 |
| typed | 108 | 106 | 98.15% | 0.200665 | 3.114711 | 0.033866 | 2.917831 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.164045 | 0.200560 | 0.013741 | 0.018617 |
| typed | 20 | 20 | 100.00% | 0.164060 | 0.200555 | 0.016059 | 0.019326 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.164066 | 0.200872 | 0.015981 | 0.021668 |
| typed | 30 | 30 | 100.00% | 0.164053 | 0.200626 | 0.019509 | 0.029282 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.200496 | 0.200795 | 0.025555 | 0.031195 |
| typed | 40 | 40 | 100.00% | 0.200455 | 0.200859 | 0.021315 | 0.035662 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200775 | 0.232303 | 0.048169 | 0.067776 |
| typed | 50 | 50 | 100.00% | 0.200478 | 0.231845 | 0.024596 | 0.068490 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.364558 | 0.514063 | 0.206913 | 0.305847 |
| typed | 60 | 60 | 100.00% | 0.200558 | 0.400642 | 0.028869 | 0.236569 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.914517 | 1.165015 | 0.738577 | 0.994157 |
| typed | 70 | 70 | 100.00% | 0.200637 | 1.016272 | 0.031477 | 0.852581 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 4.365141 | 6.266114 | 4.166031 | 6.102590 |
| typed | 80 | 80 | 100.00% | 0.201367 | 5.033389 | 0.036236 | 4.865319 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 39.596657 | 56.652879 | 39.423528 | 56.483331 |
| typed | 90 | 90 | 100.00% | 0.201271 | 44.929945 | 0.040828 | 44.738280 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 296.111022 | 297.220201 | 295.945747 | 297.065766 |
| typed | 100 | 90 | 90.00% | 0.200872 | 2.201570 | 0.040075 | 2.037444 |
