# Bounded source replay

## Static coupling analysis

The corpus comparison used a separate Solve helper. It checked the source body
against the reparsed expression or a whole-predicate rewrite. Its caller prepared
each predicate independently. Joint distance and native replay are separate
consumers of prepared structures. The existing CanonicalBacktranslationEquivalenceTest
is a generated-module example with a different command scope. The scoring
pipeline and that example need no edits to support this corpus checker.

Keep the comparison in scripts/source-replay. Its command-line adapter and the isolated worker for defined fields
should need CanDis for preparation, printing and rule selection. The solver can
operate on Alloy trees, return status through JSON, and keep the existing
parameter bindings, disjointness, temporal coverage, context check and scope.
The projection helper needs only Alloy expressions and declarations. The
checker has no write path into canonicalization, rendering, certification or
distance. The isolated worker rechecks the typed rule list when applicable. The additional checker can compile separately against
the release JAR. This preserves the historical producer, parser and output format.

## Fallback contract

Run the original comparison first. Split grouped errors to isolate the failing
query. Only a single higher-order skolemization refusal in a satisfiable, static
context can activate projection. Do not replace a counterexample, a timeout,
an unrelated error or an uncheckable context. Record the original diagnostic,
which declarations were removed, and the retry outcome separately.

[UnusedRelation.lean](UnusedRelation.lean) proves that a dependent suffix of
universal subset declarations unused in the matrix may be dropped. Every
upper bound, including an empty one, admits the empty relation. This argument
does not apply to a ONE declaration. Such a declaration may have no assignment.
The checker requires a trailing sequence of single, unrestricted, higher-arity
relation declarations with plain bounds. A retained declaration blocks all
earlier deletions. Test variable identity in the resolved matrix, preserve the
prefix declarations and their disjointness, and leave the emitted side intact.
Multiplicity-bearing arrows may impose extra constraints even when the outer
expression reports SETOF. Reject them and any unsupported bound.

Lean proves the law for any surrounding context. AST recognition, name resolution
and the Java implementation remain separate obligations. SAT and UNSAT are
bounded results under the reachable facts. No rule about the meaning of an
unresolved declaration is inferred from a successful preparation.

## Running the checker

Run from the repository root. The default builds the checkout in a temporary
directory. To check a specific build, set `ACGN_EXPERIMENT_JAR` to its JAR.
In either case the checker compiles separately against the selected classes
and the repository libraries. Keep each input beside its imported modules.

```sh
./scripts/run_source_replay.sh model.als another.als > results.jsonl
ACGN_EXPERIMENT_JAR=/path/to/acgn-experiments.jar \
    ./scripts/run_source_replay.sh model.als > results-from-jar.jsonl
```

The output has one JSON object per input. Match `preds[i]` with `checks[i]`
within the same file. The original resolved body is `before`, the printed
candidate is `after` and `params` maps parameters in declaration order.
A `body` check tests the reparsed candidate. When whole-predicate rules fire,
`root` tests the rewritten typed body separately. Missing checks require
inspection of the preparation or parse errors. A successful process exit
means that the checker returned its records. It says nothing about the
individual results.

The checker tests the reachable facts first. For a satisfiable context it asks
whether some legal parameter assignment makes the two predicates differ.
Alloy uses SAT4J at scope 3, bitwidth 4, maximum sequence length 3 and
forbids integer overflow. A temporal comparison asks whether the difference
holds at any state of a trace of one to three states. Groups of up to 16
comparisons share a disjunction. A satisfiable group or translation error is
split until each result can be attributed to its own predicate.

| Result | Interpretation |
|---|---|
| `UNSAT` | No difference found at these bounds in a satisfiable context. |
| `SAT` | Bounded counterexample. Inspect `bodyWitness` or `rootWitness` for the model excerpt. |
| `VACUOUS` | The reachable facts have no model at these bounds. |
| `ERROR` | The comparison or context could not be checked. |

A `bodyFallback` or `rootFallback` object distinguishes an assisted result
from a direct one. It records the Lean law, the original error and the
locations and arities when declarations were projected. The retry can still return
a counterexample or fail. An error on retry also retains `bodyRetryError`
or `rootRetryError`.

For example, in the additional-data `inv15` case the resolved matrix no longer
uses the binary variables `e1` and `e2`. Alloy nevertheless tries to quantify
over relations in the original difference. The direct comparison fails during
skolemization. The recorded retry drops both unused declarations, keeps the
original facts and compares against exactly the same printed body. It returns
`UNSAT` in a satisfiable context.

## Other refusals

The [relation replay review](RelationReplay.md) lists the side conditions
for the exact and sufficient checks. These checks use the same scope, integer
policy, facts, formal bindings and trace bounds as the direct query. The
checker keeps all temporal operations in place. A satisfiable direct
difference always wins.

* If a context cannot be skolemized, the checker tries a deeper Skolem
  encoding. For static facts it can also reduce supported relation bounds
  and existential witnesses. The context must still be solved. A different
  [defined-field translation failure](SymbolicBounds.md) permits a retry in a
  child JVM with ordinary bounds after a check of the diagnostic and source.
  See `contextFallback` for the original error and retry.
* An exact reduction can expose a genuine counterexample. For instance,
  all subsets of a given relation are contained in another exactly when
  the original relation is contained in it. Negated inclusion fails at
  the empty subset. These arguments require unrestricted subsets.
* For paired quantifiers the checker can ask whether a common assignment
  distinguishes the two guarded matrices. Each side retains its own domain,
  multiplicity and dependencies. If no assignment distinguishes the
  matrices, the quantified propositions agree. Different witnesses alone
  do not establish a difference between the two propositions. Such an
  outcome is recorded under `bodyPointwise` or `rootPointwise` and remains
  inconclusive.
* A [quantifier prefix](QuantifierFamilies.lean) may include grouped
  names, disjointness, or alternating universal and existential choices.
  The checker can expose one nested path through positive connectives.
  It checks each side's own restrictions under a common sequence of
  choices. For nullary temporal predicates, it can compare below matching
  ALWAYS or EVENTUALLY wrappers by asking for a disagreement at any
  reachable state. The corresponding variables stay fixed within the
  quantified matrix. The original model and time bounds remain in effect.
  Inconclusive evidence is recorded under `bodyPrefix` or `rootPrefix`.
* For eligible predicates whose calls prevent translation, [call
  abstraction](OpenCalls.md) checks the comparison under arbitrary
  consistent interpretations of matching calls. Only an UNSAT result
  with the required side conditions transfers. A recursive definition
  rejected by the default Alloy semantics keeps its direct error even
  when this supplemental check succeeds. See `bodyOpenCall` or
  `rootOpenCall`.

A general Lean law establishes each implication under its stated
hypotheses. Recognizing those hypotheses in a resolved Java AST and the
correctness of the Alloy solver are separate assumptions. None of these
checks establish unbounded equivalence.
