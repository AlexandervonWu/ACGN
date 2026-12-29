# Synthetic Typed/Untyped Representation Runtime

- Run: `00f341d5-78c6-42c5-99bd-721a57bafc8d`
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
| untyped | 540 | 540 | 100.00% | 0.247619 | 5.265187 | 0.090829 | 5.105598 |
| typed | 540 | 540 | 100.00% | 0.200330 | 1.114397 | 0.026753 | 0.965558 |

## Failure Statuses

- untyped: `{"SUCCESS": 540}`
- typed: `{"SUCCESS": 540}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 540 | 540 | 100.00% | 0.247619 | 5.265187 | 0.090829 | 5.105598 |
| typed | 540 | 540 | 100.00% | 0.200330 | 1.114397 | 0.026753 | 0.965558 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.219619 | 3.364942 | 0.078107 | 3.161245 |
| typed | 108 | 108 | 100.00% | 0.200341 | 1.114032 | 0.024222 | 0.961096 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.235589 | 3.217366 | 0.079634 | 3.047380 |
| typed | 108 | 108 | 100.00% | 0.200273 | 1.164002 | 0.025439 | 0.996353 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.260594 | 4.602007 | 0.094038 | 4.441977 |
| typed | 108 | 108 | 100.00% | 0.200334 | 1.564383 | 0.027329 | 1.397368 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.231631 | 4.365224 | 0.081704 | 4.186871 |
| typed | 108 | 108 | 100.00% | 0.200334 | 1.114397 | 0.026379 | 0.963984 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.288879 | 5.915964 | 0.113608 | 5.730744 |
| typed | 108 | 108 | 100.00% | 0.200349 | 1.800911 | 0.029466 | 1.649571 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163829 | 0.200414 | 0.013405 | 0.016387 |
| typed | 20 | 20 | 100.00% | 0.163828 | 0.200362 | 0.016093 | 0.019371 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163749 | 0.200370 | 0.015128 | 0.019015 |
| typed | 30 | 30 | 100.00% | 0.163819 | 0.200417 | 0.017992 | 0.023102 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163773 | 0.200317 | 0.016586 | 0.021009 |
| typed | 40 | 40 | 100.00% | 0.163805 | 0.200438 | 0.019032 | 0.025873 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.163874 | 0.200472 | 0.020324 | 0.028321 |
| typed | 50 | 50 | 100.00% | 0.163919 | 0.200455 | 0.023217 | 0.029248 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.200294 | 0.200439 | 0.026559 | 0.032574 |
| typed | 60 | 60 | 100.00% | 0.200319 | 0.200452 | 0.023936 | 0.038457 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.200383 | 0.215512 | 0.042748 | 0.066035 |
| typed | 70 | 70 | 100.00% | 0.200367 | 0.263772 | 0.027196 | 0.084550 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 0.313854 | 0.400483 | 0.146308 | 0.251867 |
| typed | 80 | 80 | 100.00% | 0.200397 | 0.463856 | 0.031861 | 0.282333 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 0.765117 | 1.400806 | 0.600777 | 1.222573 |
| typed | 90 | 90 | 100.00% | 0.200421 | 1.416142 | 0.034740 | 1.259845 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 100 | 100.00% | 4.315085 | 8.867427 | 4.121679 | 8.704350 |
| typed | 100 | 100 | 100.00% | 0.200394 | 9.318702 | 0.038112 | 9.100927 |
