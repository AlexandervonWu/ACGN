# Printing typed relations, prefix operators and sums

Static reviews made after the [unary SET change](UnarySet.md) and before
the following Java edits. All four changes belong in `CanonicalBacktranslator`.
The source replay checker and the visualization service consume the result.
Preparation, the diagnostic IR, structural keys, native certificates and
distance calculations have no dependency on this printed text.

## 1. Relation carriers

`NormalForm` retains a primitive display name, exact column types and
cardinality separately. In a lifted relation declaration the display name
can identify just the last column. For example, both `A -> C` and `B -> C`
can display as `C`. The matrix still checks membership in the original
domain, including any arrow multiplicities. A unary declaration falsifies
the arity assumption behind that check.

`carrierTypeName` feeds only `sameDeclGroup` and `decl`. Return the union of
the parser-authenticated product alternatives for a SET relation of arity
greater than one. Using the same test at both sites prevents accidental
grouping of different products. A guarded declaration may have a narrower
actual domain. Retain its guard. Do not reconstruct types from variable
names, drop arrow constraints or change local declarations.
`QuantiVar.getExactAlloyType` is independent of the separate fix for
the synthetic guard's variable in the native engine.

## 2. Unary operators on bracketed calls

`unarySymbol` serves transpose, both closures and cardinality. In `^f[x]`
a prefix operator can bind to the name before application. A closing bracket
on the rendered operand is sufficient to detect exposed applications,
including the output of a transparent child. Reuse the delimiter rule
from `rightAssociativeInfix` and preserve the callee, qualification and
argument list. Already parenthesized operands need no additional grouping.

## 3. Typed empty relations

`matrixFormula` renders a global leaf from its name. The built-in `none`
can retain a product arity after normalization, including simplification
of a relation minus itself. A literal `none` reparses at arity one.
Use the built-in semantic identity and exact RELATION or EMPTY_RELATION
arity to emit a product of that many empty factors. Ordinary globals,
unknown type evidence and unary empties keep their current spelling.
The required evidence is already public on `EGraphNode`. No extra type
inference or access to the private guard bookkeeping is necessary.

## 4. Integer summands with local domain guards

`NormalForm.localQuantifier` retains the declaration domain.
`localRelDecl` also generates membership constraints for nontrivial
domains. `applyDomainConstraints` conjoins these with the body, sometimes
more than once on repeated passes. In a SUM, `quantifierNodeFormula`
therefore passes a Boolean conjunction containing an integer to the
ordinary matrix printer. Alloy rejects the conjunction.

Handle this shape only for a local SUM with exactly one integer summand.
Require each other conjunct to be a membership check of a local singleton
variable against its own retained domain. Compare the resolved local name
and rendered domain in the same alias environment. Reject a mismatch
instead of deleting an arbitrary condition. Printing the summand under the
retained declarations gives the same assignment sequence and performs
the same arithmetic. It introduces no additional overflow or masking
operation. An empty domain still contributes the additive identity.

## Proof boundaries

[PrinterDomains.lean](PrinterDomains.lean) models the assignment and
expression laws for these changes. It assumes the resolved carriers cover
the original domains, names resolve consistently and the local membership
tests hold on the retained declarations. The prefix grammar models
delimiters and grouping, with independently valid argument expressions.
Executable tests must check the metadata, parser and actual solver.
