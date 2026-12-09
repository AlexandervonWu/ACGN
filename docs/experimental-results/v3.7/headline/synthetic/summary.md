# Synthetic Typed/Untyped Representation Runtime

- Run: `759bc7e1-8127-4dd7-b628-e18824269029`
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
| untyped | 540 | 442 | 81.85% | 0.848122 | 45.929713 | 0.671852 | 45.749367 |
| typed | 540 | 530 | 98.15% | 0.200485 | 1.964530 | 0.029562 | 1.793746 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.848122 | 45.929713 | 0.671852 | 45.749367 |
| typed | 442 | 442 | 100.00% | 0.200473 | 1.164199 | 0.028741 | 0.965036 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.815807 | 31.174396 | 0.652204 | 31.004686 |
| typed | 108 | 106 | 98.15% | 0.200475 | 1.864332 | 0.027723 | 1.701693 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.800908 | 32.725177 | 0.644602 | 32.535800 |
| typed | 108 | 106 | 98.15% | 0.200489 | 1.964530 | 0.028184 | 1.793746 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.964108 | 45.048332 | 0.778895 | 44.892835 |
| typed | 108 | 106 | 98.15% | 0.200502 | 2.514561 | 0.031440 | 2.342926 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.832003 | 43.979206 | 0.666360 | 43.808479 |
| typed | 108 | 106 | 98.15% | 0.200473 | 1.914423 | 0.029575 | 1.735343 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.063952 | 56.733651 | 0.872844 | 56.551127 |
| typed | 108 | 106 | 98.15% | 0.200480 | 3.008504 | 0.033168 | 2.845067 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163932 | 0.200387 | 0.014214 | 0.018987 |
| typed | 20 | 20 | 100.00% | 0.163964 | 0.200559 | 0.015738 | 0.019184 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163874 | 0.200609 | 0.015420 | 0.020148 |
| typed | 30 | 30 | 100.00% | 0.163871 | 0.200559 | 0.018436 | 0.025488 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.200412 | 0.200587 | 0.025301 | 0.032951 |
| typed | 40 | 40 | 100.00% | 0.200335 | 0.200607 | 0.020688 | 0.030442 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200533 | 0.231850 | 0.049635 | 0.073128 |
| typed | 50 | 50 | 100.00% | 0.200482 | 0.231702 | 0.026524 | 0.072393 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.400395 | 0.513862 | 0.208190 | 0.308410 |
| typed | 60 | 60 | 100.00% | 0.200490 | 0.415743 | 0.028200 | 0.240955 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.914214 | 1.114149 | 0.741872 | 0.918169 |
| typed | 70 | 70 | 100.00% | 0.200471 | 1.064121 | 0.030001 | 0.905660 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 4.140193 | 6.009490 | 3.955302 | 5.843003 |
| typed | 80 | 80 | 100.00% | 0.200538 | 4.765558 | 0.032696 | 4.602962 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 38.099855 | 56.733651 | 37.919672 | 56.551127 |
| typed | 90 | 90 | 100.00% | 0.200641 | 45.779650 | 0.037719 | 45.595568 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 269.403790 | 271.901803 | 269.243689 | 271.734468 |
| typed | 100 | 90 | 90.00% | 0.200544 | 2.314982 | 0.037960 | 2.162906 |
