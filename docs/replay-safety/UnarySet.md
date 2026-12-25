# Unary set declarations in printed Alloy

## Static coupling review before editing Java

Reviewed at `abab73e6`. An undecorated unary declaration ranges over singletons.
An explicit `set` declaration also admits the empty set and sets of two or more
atoms. A bare domain of larger arity already ranges over relations. Arrow
multiplicities may further constrain those relations.

* `core/NormalForm.domainDescriptor` (6491–6509) and `cardinalityOf`
  (6522–6536) distinguish explicit SETOF from an ordinary bare unary domain.
  The prefix lowering at 5129–5142 stores that cardinality in `QuantiVar`
  and includes it in the binding key. This suffices for printing, even if the
  original domain was widened and a subset guard moved into the matrix.
* `CanonicalBacktranslator.formula` calls `applyQuantifiers` on the live matrix
  prefix, including temporal children. The only call to `cardinalityPrefix`
  is in `decl` (267). Its SET arm (843–845) emits an empty string for every
  arity. This silently imposes a singleton requirement on unary set binders.
  In particular, `some s: set A | not lone s` can hold for two atoms. Its
  abbreviated spelling cannot hold. A guard `s in A` cannot restore omitted
  empty or multiple choices.
* Change only the prefix spelling for SET with known unary type evidence.
  `ExactAlloyType.relationArity()` requires a relation or empty relation.
  Integers are unary carriers in `domainDescriptor`. Leave unknown evidence,
  higher arities and other cardinalities unchanged. Grouping already requires
  the same cardinality, carrier and declared type. Local declarations use the
  matrix printer's own SETOF operator.
* The source checker and visualization service consume this text. The
  canonical key, witness, distance and ranking code read prepared forms,
  independently of this output. Keep preparation, grouping, diagnostic IR
  and the two engines unchanged.

## Verification plan

[UnarySet.lean](UnarySet.lean) addresses the denotation of assignment domains,
including guard movement and counterexamples to erasure. The correspondence
between Java metadata and the parsed Alloy syntax needs separate executable
checks. Reparse emitted declarations and compare the available assignments
with positive and negative controls. Audit both recorded preparation modes
of the original study for prefix declarations whose spelling could change.
