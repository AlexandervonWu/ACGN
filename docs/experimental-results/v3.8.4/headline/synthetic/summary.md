# Synthetic Typed/Untyped Representation Runtime

- Run: `6b400154-13b1-4b76-9786-b541d8cdd3d5`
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
| untyped | 540 | 540 | 100.00% | 0.205449 | 4.064875 | 0.063201 | 3.915093 |
| typed | 540 | 540 | 100.00% | 0.200257 | 0.415719 | 0.023896 | 0.262323 |

## Failure Statuses

- untyped: `{"SUCCESS": 540}`
- typed: `{"SUCCESS": 540}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 540 | 540 | 100.00% | 0.205449 | 4.064875 | 0.063201 | 3.915093 |
| typed | 540 | 540 | 100.00% | 0.200257 | 0.415719 | 0.023896 | 0.262323 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.200482 | 2.401253 | 0.056070 | 2.248058 |
| typed | 108 | 108 | 100.00% | 0.164080 | 0.431711 | 0.022807 | 0.262323 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.203386 | 2.464401 | 0.062208 | 2.287370 |
| typed | 108 | 108 | 100.00% | 0.200246 | 0.363880 | 0.022630 | 0.180213 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.216072 | 3.514973 | 0.066875 | 3.356270 |
| typed | 108 | 108 | 100.00% | 0.200288 | 0.400358 | 0.024644 | 0.221189 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.215535 | 3.314918 | 0.061975 | 3.153659 |
| typed | 108 | 108 | 100.00% | 0.200234 | 0.600487 | 0.022949 | 0.441111 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.247628 | 4.565362 | 0.093052 | 4.358750 |
| typed | 108 | 108 | 100.00% | 0.200297 | 0.431710 | 0.026420 | 0.280529 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163748 | 0.164167 | 0.012135 | 0.015314 |
| typed | 20 | 20 | 100.00% | 0.163731 | 0.164408 | 0.015187 | 0.018633 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163754 | 0.200370 | 0.013861 | 0.019541 |
| typed | 30 | 30 | 100.00% | 0.163769 | 0.200431 | 0.016650 | 0.021423 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163709 | 0.200291 | 0.014921 | 0.019043 |
| typed | 40 | 40 | 100.00% | 0.163757 | 0.200333 | 0.017524 | 0.021756 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.163787 | 0.200400 | 0.018816 | 0.026849 |
| typed | 50 | 50 | 100.00% | 0.163790 | 0.200495 | 0.019300 | 0.027728 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.200293 | 0.200457 | 0.024830 | 0.032511 |
| typed | 60 | 60 | 100.00% | 0.200226 | 0.200407 | 0.021461 | 0.028572 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.200321 | 0.215543 | 0.037466 | 0.058782 |
| typed | 70 | 70 | 100.00% | 0.200275 | 0.200551 | 0.023047 | 0.054347 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 0.263602 | 0.313824 | 0.094695 | 0.149714 |
| typed | 80 | 80 | 100.00% | 0.200277 | 0.313789 | 0.026717 | 0.174533 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 0.563817 | 0.800530 | 0.389166 | 0.628746 |
| typed | 90 | 90 | 100.00% | 0.200303 | 0.764045 | 0.028100 | 0.601423 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 100 | 100.00% | 3.232659 | 4.765295 | 3.080659 | 4.601665 |
| typed | 100 | 100 | 100.00% | 0.200347 | 4.665549 | 0.030200 | 4.505099 |
