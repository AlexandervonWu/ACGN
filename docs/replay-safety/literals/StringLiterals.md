# String literals in the source and replay paths

## Proof boundary

The pinned Alloy lexer retains the two outer quotes of a string and decodes its three supported escapes. The printable payload must quote embedded double quotes, backslashes and line feeds exactly once. The lexer itself rejects empty strings and raw line terminators. The proof covers arbitrary finite lists of UTF-16 units under the three escape operations. Source admission also requires a literal accepted by the pinned lexer.

`StringLiterals.lean` proves that scanning a quoted payload recovers both the payload and any remaining input. It proves injectivity for source spelling and for four hexadecimal digits per UTF-16 unit, plus disjointness from integer and Boolean labels. The authority theorem requires the original occurrence and the active unary String sort. The interning and replay theorems require agreement of full values. Arbitrary clients of ordered, repeated arguments obtain the same decoded sequence after printing. The model abstracts the trusted parser table, the 16 visible digit glyphs and the Java implementation. It does not prove the Alloy lexer, parser, VM, SHA-256 or a solver sound.

## Coupling review before the producer patch

1. The parser's ConstExpr stores the original decoded string, including quotes, in a mutable value. ResolvedBindingOrigins.capture already sees every original expression and adapter by identity. Capture only ExprConstant.Op.STRING there. Require a sealed table, matching owning module, unchanged decoded value and exact built-in String type. A synthetic quoted adapter and mutations must fail. Leave the resolved-call capture, match and sealing rules alone.
2. MASGVisitor currently calls Integer.parseInt on all non-Boolean constants except iden. Reserve unused signed-byte tag 120 for strings and keep the existing constant class and zero arity. AugmentedNode compares the numeric pair, so allocate a fresh local index per distinct escaped spelling via uniqueNode. Reuse that node for duplicates, recording every leaf visit. No hash becomes an ID. Existing tags and constant kinds keep their meanings.
3. IRAgent already translates ConstSymbol to CONSTANT, attaches source text, source type and exact occurrence type, and classifies non-Boolean leaves as atomic. Give the new kind a reserved semantic identity through EGraphNode. The ordinary identity setter must not issue it. Existing same-opcode clones, adoption and graph copies already preserve semanticIdentity. Require complete, live unary String evidence, source text and identity agreement at use. Raw quoted text remains in the existing source slot used by the backtranslator and IR printer.
4. TheoryAlloyAdapter.semanticHead strips whitespace and the qualifier this/ from ordinary atom names. OperatorDeclaration also disallows whitespace in visible operator names. Use a string-specific domain and four hex digits per quoted UTF-16 unit in the typed constant branch. This keeps spaces, tabs, qualified-looking text and escape sequences distinct without relaxing operator admission.
5. RepairProjection.repairSemanticPayload must keep the entire printable literal. Its certified symbol spelling must agree with the typed adapter. Fast cost identity uses the reserved full spelling. NativeOperationComparison already checks occurrence, atom, type and semantic identity against the original before translating a nonidentity constant label to its raw text. Temporal correspondence compares raw payloads directly. No verifier, rewrite law, distance, solver limit or result classifier changes.
6. Changes are coupled to one source leaf and its two projections. Continue to reject mismatched originals. Keep generated and synthetic constants on their existing paths. The special closed-call extension for integer literals is out of scope unless a concrete checked predicate requires it.

## Coupling review before the standalone checks

Use the local in-memory parser, a single visitor spanning multiple predicates and the public pipeline entry points. The test is package-local to the consumer so it can read the same normalized forms as the replay checker. Compare equal and distinct pairs in both directions with the native comparison and verify exact source reparse, witness flags and rejection controls. The integration script invokes the class explicitly. No test model, status override or fixture enters the producer.

### Test selection follow-up

The in-memory model may contain synthesized predicates. Scanning the first constant of every predicate can select the default Boolean body. Traverse the adapter tree for the expected decoded spelling when testing the string occurrence. Keep a failing assertion if that leaf is absent, unissued or not typed as String. No production change follows from this test setup.

### Follow-up review for the authority boundary

The generalized attachment theorem additionally requires the parser owner in the exact type to match the issuing model. The padding theorem covers quotes anywhere in a token surrounded by arbitrary material. These apply to synthetic graph construction as well as the normal parser route.

- A constructor or mutable ConstExpr can provide a quoted token with leading whitespace or parentheses. The ordinary printer trims both. Reject any quote in a non-string constant before ordinary identifier cleanup. This leaves field, signature and variable identifiers alone.
- The live unary String occurrence is tied to its original model by ExactAlloyType.isParserAuthenticatedBy. Retain that model transiently only for an issued string symbol. Require it at graph attachment and prevent an attached node from changing module via the public type setter. The existing internal clone transfer preserves the immutable identity. Match the intrinsic unary String type independently of the editable source type label.
- Publicly supplied integer symbols, forged identities, cross-module attachment and lost parser authority must fail closed. Keep all legacy non-string paths, the parser hooks, repair projections and the CI-pinned adapter method unchanged in this follow-up.
- Test with ordinary unpadded and padded fakes, cross-module handoff, a forged source type, attempted relabeling, and positive pure string literals apart from field comparisons. These are new controls alongside the same ordered replay tests.
