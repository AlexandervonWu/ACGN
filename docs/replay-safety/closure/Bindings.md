# Local binder domains and generated reads

[Bindings.lean](Bindings.lean) proves the laws before either change. The
observation of a body on admissible assignments can represent quantification,
counting, a comprehension or a partial value. A retained declaration enforces
membership for every tuple of every slot, including grouped, dependent and
empty relations. A guard that holds on all such assignments is redundant
when conjoined with the body or used as an antecedent. The law requires the
same instance, valuation and time point. The countercondition `weakened`
explains why it cannot justify removing the guard after lifting to a wider
carrier. `residual` and `strictResidual` show that cloning only domains
without residual quantifiers contributes no formula quantifiers to the residual budget.

## Static coupling before changing local declarations

The control flow is `prenexWithBoundaryAllowance` → `localQuantifier` →
`localRelDecl`. This path keeps the full normalized domain and its original
multiplicity as child zero of the declaration. The backtranslator's
`relDeclFormula` consumes that child. A redundant guard currently calls
`domainConstraint`, cloning the entire domain for each variable. A binder
in that domain then occurs under another scope, while a nested formula
quantifier also increases the prenex residual. With zero recorded reductions,
three first-pass counts went from 4 to 6, 3 to 4 and 4 to 5.

Keep the original declaration, binding frame, local alpha seed and inferred
type. The initial conservative check excluded all domains with binders.
Sibling comparison showed that this changed valid comprehension guards with
no nested calls. Narrow the check to the two mechanisms below.

## Static coupling before narrowing the guard check

Use the existing formula residual counter and a read-only descendant test
in `localRelDecl`. A comprehension or sum inside a domain contributes no residual
by itself. For formula and comprehension bodies, keep the guard unless
the domain has a formula quantifier or a call occurs below a domain binder.
This includes single-slot declarations. An ambient call outside a nested
binder remains eligible. A call inside a binder may still use only ambient
slots. The conservative test avoids reimplementing scope resolution to
distinguish these.

For a [SUM body](WitnessRepairs.md), the retained declaration enforces the
restriction and the body must stay scalar.

The second condition protects occurrence ownership. A cloned call retains
its occurrence ID but a fresh slot in the clone can alter its typed support.
`TheoryAlloyAdapter.recordCallOccurrence` checks that support using
`CallOccurrenceCertificate.sameParserOccurrencePayloadAs`. The proof
`cloneSupport` assumes lexical scope and unchanged ambient slots. It
covers any payload depending only on the slots read by the call. No change
to these checks, slot allocation or residual limits is required.

The local declaration remains the source of its own restriction.
`descopeUnusedBindings` runs before prenex. Later
`eliminateSingleMembershipQuantifier` inspects the actual declaration.
A future lift uses `prenexRelDecl`, which still emits required guards.
`lifted` and `project` show the respective obligations if a later pass
widens a carrier or drops an unused slot. The local optimization grants no
permission to widen a domain or assume an inhabitant.

## Static coupling before changing generated read evidence

`domainConstraint` creates a fresh variable for a guard, shared by the
local and lifted paths. `hasSourceBoundDomainEvidence` checks the variable,
alpha name, original semantic identity, original name, exact parser type
and matching ancestry. `bindingTypeEvidence` already accepts parser integer
slots. The generator previously fell back to the printed carrier for them.
An integer binder then met a synthetic unary relation on Int in the next
pass, which `inheritBindingTypeEvidence` rejected correctly.

Accept the parser-authenticated integer kind under all the same identity
checks at generation. Keep the new occurrence's own lineage and copy only
the slot identity and exact evidence. The proof treats evidence as an
opaque payload, with an explicit authorization predicate and a separate
fallback. Neither parser authority nor a conversion from a display name is
inferred by Lean. No change to the consumer's mismatch rejection, type
equality, arity calculation or certificate verification is required.

## Static coupling before the regression test

`LocalBindingReplayTest` runs the existing `SourceReplay.run` and
`SourceReplayChecker` APIs from the same package. It exercises the real
parser, producer, verifier, renderer and bounded differences against an
isolated temporary model. A fresh parser session compares intentionally
weakened forms against their originals as negative controls. The test
touches no production code, replay policy or corpus inputs.

## Limit of the local change

A separate synthetic *lifted* group can still fail the strict reduction
check. For a signature `A` with `next: set A`, consider

```alloy
all p,q: { y:A | all z:y.next | z.next = y.next } | p.next = q.next
```

Here both the prior producer and this change lift two slots, copying
the inner universal into two mandatory guards. Removing one outer
quantifier does not decrease the residual. This case lies outside the
reported corpus failures. The producer still refuses this transformation.

The initial fixture's field named `next` collided with the implicit
`integer/next` function when a negative control normalized to a bare field.
Renaming only this fixture field to `links` preserves the domain, declaration
shape and every comparison while avoiding a dependency on bare-name
resolution. No parser or replay behavior is changed.
