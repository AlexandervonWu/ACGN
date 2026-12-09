# Synthetic Typed/Untyped Representation Runtime

- Run: `3425e939-a250-48fc-a37e-ec1b0d05a195`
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
| untyped | 540 | 442 | 81.85% | 0.864450 | 45.730225 | 0.688422 | 45.550031 |
| typed | 540 | 530 | 98.15% | 0.200667 | 2.001251 | 0.030067 | 1.830286 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.864450 | 45.730225 | 0.688422 | 45.550031 |
| typed | 442 | 442 | 100.00% | 0.200648 | 1.164549 | 0.028480 | 0.999760 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.805942 | 31.211805 | 0.652081 | 31.050360 |
| typed | 108 | 106 | 98.15% | 0.200654 | 1.800977 | 0.028048 | 1.628374 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.848259 | 32.575425 | 0.665465 | 32.375044 |
| typed | 108 | 106 | 98.15% | 0.200637 | 2.001251 | 0.029368 | 1.830286 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.964323 | 45.015788 | 0.758199 | 44.844740 |
| typed | 108 | 106 | 98.15% | 0.200647 | 2.401171 | 0.030042 | 2.244172 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.848615 | 44.328776 | 0.671274 | 44.162892 |
| typed | 108 | 106 | 98.15% | 0.200678 | 2.001161 | 0.029868 | 1.825769 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.064387 | 57.083386 | 0.887058 | 56.902132 |
| typed | 108 | 106 | 98.15% | 0.200715 | 2.965768 | 0.033436 | 2.761485 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.164093 | 0.200641 | 0.014520 | 0.017201 |
| typed | 20 | 20 | 100.00% | 0.164002 | 0.200655 | 0.015704 | 0.018275 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.164256 | 0.200729 | 0.015386 | 0.021574 |
| typed | 30 | 30 | 100.00% | 0.164590 | 0.200836 | 0.018695 | 0.025495 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.200468 | 0.200892 | 0.024950 | 0.032195 |
| typed | 40 | 40 | 100.00% | 0.200454 | 0.200916 | 0.020124 | 0.032836 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.211852 | 0.264020 | 0.052933 | 0.073250 |
| typed | 50 | 50 | 100.00% | 0.200622 | 0.215733 | 0.024739 | 0.061771 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.400466 | 0.464325 | 0.211142 | 0.282508 |
| typed | 60 | 60 | 100.00% | 0.200594 | 0.400807 | 0.027685 | 0.232737 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.914361 | 1.164295 | 0.745504 | 0.957902 |
| typed | 70 | 70 | 100.00% | 0.200765 | 1.000965 | 0.031632 | 0.819395 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 4.083823 | 6.066491 | 3.894401 | 5.910916 |
| typed | 80 | 80 | 100.00% | 0.200749 | 5.065597 | 0.032988 | 4.911216 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 38.427064 | 57.083386 | 38.218693 | 56.902132 |
| typed | 90 | 90 | 100.00% | 0.200712 | 46.180282 | 0.039240 | 46.022769 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 267.353827 | 270.171645 | 267.195975 | 270.019186 |
| typed | 100 | 90 | 90.00% | 0.200780 | 2.314986 | 0.037604 | 2.159889 |
