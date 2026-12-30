# Synthetic Typed/Untyped Representation Runtime

- Run: `2670fda4-e03f-4f73-b0d8-9dbc7612bfee`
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
| untyped | 540 | 540 | 100.00% | 0.203193 | 4.114835 | 0.064463 | 3.947695 |
| typed | 540 | 540 | 100.00% | 0.200241 | 0.400368 | 0.023702 | 0.246912 |

## Failure Statuses

- untyped: `{"SUCCESS": 540}`
- typed: `{"SUCCESS": 540}`

## Matched Successful Predicates

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 540 | 540 | 100.00% | 0.203193 | 4.114835 | 0.064463 | 3.947695 |
| typed | 540 | 540 | 100.00% | 0.200241 | 0.400368 | 0.023702 | 0.246912 |

## By Family

### alpha

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.200387 | 2.464618 | 0.055699 | 2.279150 |
| typed | 108 | 108 | 100.00% | 0.182620 | 0.463768 | 0.022425 | 0.285250 |

### boolean_aci

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.200410 | 2.401143 | 0.056668 | 2.267273 |
| typed | 108 | 108 | 100.00% | 0.200269 | 0.363816 | 0.021811 | 0.183611 |

### future_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.215550 | 3.514854 | 0.068901 | 3.349342 |
| typed | 108 | 108 | 100.00% | 0.200245 | 0.400358 | 0.023653 | 0.240445 |

### implication

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.203435 | 3.314731 | 0.056066 | 3.180943 |
| typed | 108 | 108 | 100.00% | 0.163843 | 0.615694 | 0.023390 | 0.441771 |

### past_temporal

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 108 | 108 | 100.00% | 0.247684 | 4.601649 | 0.085932 | 4.442154 |
| typed | 108 | 108 | 100.00% | 0.200276 | 0.431620 | 0.026129 | 0.268697 |

## By Binding Count

### 2

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 20 | 20 | 100.00% | 0.163722 | 0.166583 | 0.012494 | 0.015779 |
| typed | 20 | 20 | 100.00% | 0.163689 | 0.200385 | 0.015407 | 0.020035 |

### 3

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 30 | 30 | 100.00% | 0.163745 | 0.200380 | 0.013699 | 0.018147 |
| typed | 30 | 30 | 100.00% | 0.163764 | 0.200381 | 0.016931 | 0.022183 |

### 4

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 40 | 40 | 100.00% | 0.163713 | 0.200372 | 0.014887 | 0.020322 |
| typed | 40 | 40 | 100.00% | 0.163781 | 0.200387 | 0.017859 | 0.021809 |

### 5

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 50 | 50 | 100.00% | 0.163765 | 0.200376 | 0.019724 | 0.024227 |
| typed | 50 | 50 | 100.00% | 0.163747 | 0.200451 | 0.019277 | 0.028295 |

### 6

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 60 | 60 | 100.00% | 0.163763 | 0.200397 | 0.024122 | 0.030455 |
| typed | 60 | 60 | 100.00% | 0.163858 | 0.200358 | 0.021019 | 0.028966 |

### 7

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 70 | 70 | 100.00% | 0.200325 | 0.207542 | 0.035757 | 0.054695 |
| typed | 70 | 70 | 100.00% | 0.200256 | 0.203533 | 0.023716 | 0.061627 |

### 8

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 80 | 80 | 100.00% | 0.247643 | 0.313869 | 0.090953 | 0.138198 |
| typed | 80 | 80 | 100.00% | 0.200255 | 0.363716 | 0.024783 | 0.181405 |

### 9

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 90 | 90 | 100.00% | 0.514003 | 0.800448 | 0.366419 | 0.630730 |
| typed | 90 | 90 | 100.00% | 0.200321 | 0.763916 | 0.028169 | 0.588750 |

### 10

| Pipeline | Predicates | Successes | Success rate | Median runtime (s) | P95 runtime (s) | Median engine (s) | P95 engine (s) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| untyped | 100 | 100 | 100.00% | 3.240644 | 4.802068 | 3.080764 | 4.628512 |
| typed | 100 | 100 | 100.00% | 0.200322 | 4.801767 | 0.030376 | 4.626203 |
