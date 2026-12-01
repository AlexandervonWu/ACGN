# Synthetic Typed/Untyped Representation Runtime

- Run: `ee5c55b4-1974-4b8c-b0bc-a6d64567c019`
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
| untyped | 540 | 442 | 81.85% | 0.816049 | 44.616360 | 0.672207 | 44.432460 |
| typed | 540 | 530 | 98.15% | 0.163962 | 1.914642 | 0.029250 | 1.742486 |

## Failure Statuses

- untyped: `{"SUCCESS": 442, "TIMEOUT": 98}`
- typed: `{"SUCCESS": 530, "TIMEOUT": 10}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 442 | 442 | 100.00% | 0.816049 | 44.616360 | 0.672207 | 44.432460 |
| typed | 442 | 442 | 100.00% | 0.163933 | 1.164391 | 0.027763 | 1.010560 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.800622 | 30.610898 | 0.642422 | 30.474039 |
| typed | 108 | 106 | 98.15% | 0.163926 | 1.600913 | 0.027327 | 1.443903 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 90 | 83.33% | 0.800612 | 32.175705 | 0.633322 | 32.051239 |
| typed | 108 | 106 | 98.15% | 0.163971 | 1.914642 | 0.027585 | 1.742486 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.914153 | 43.815580 | 0.773216 | 43.656873 |
| typed | 108 | 106 | 98.15% | 0.164025 | 2.408302 | 0.029534 | 2.268254 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 0.800798 | 42.978324 | 0.654435 | 42.801165 |
| typed | 108 | 106 | 98.15% | 0.163974 | 1.714429 | 0.029167 | 1.573688 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 88 | 81.48% | 1.048077 | 55.735201 | 0.900029 | 55.561357 |
| typed | 108 | 106 | 98.15% | 0.163937 | 2.914855 | 0.032645 | 2.748506 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163869 | 0.164225 | 0.013442 | 0.017061 |
| typed | 20 | 20 | 100.00% | 0.163883 | 0.164161 | 0.015249 | 0.019432 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163867 | 0.164089 | 0.014948 | 0.019634 |
| typed | 30 | 30 | 100.00% | 0.163853 | 0.163988 | 0.018078 | 0.024422 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163840 | 0.164064 | 0.023612 | 0.028712 |
| typed | 40 | 40 | 100.00% | 0.163854 | 0.164718 | 0.019356 | 0.030920 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.200379 | 0.215680 | 0.045309 | 0.070311 |
| typed | 50 | 50 | 100.00% | 0.163868 | 0.200449 | 0.024578 | 0.062692 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.363899 | 0.415944 | 0.202457 | 0.271264 |
| typed | 60 | 60 | 100.00% | 0.163908 | 0.364051 | 0.026685 | 0.219952 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.913994 | 1.114323 | 0.731875 | 0.953108 |
| typed | 70 | 70 | 100.00% | 0.163986 | 0.964164 | 0.030239 | 0.782587 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 3.990232 | 6.002877 | 3.830044 | 5.874615 |
| typed | 80 | 80 | 100.00% | 0.200396 | 4.817282 | 0.032308 | 4.686218 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 37.627286 | 55.735201 | 37.455463 | 55.561357 |
| typed | 90 | 90 | 100.00% | 0.200427 | 44.081651 | 0.034795 | 43.930614 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 2 | 2.00% | 279.093366 | 279.969318 | 278.944508 | 279.803232 |
| typed | 100 | 90 | 90.00% | 0.200416 | 2.408302 | 0.036291 | 2.268254 |
