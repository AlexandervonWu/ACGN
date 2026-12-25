# Boolean literals, products and field selection

## Static coupling review before implementation

Base v3.8 at 9e7c51c8. Searched the tracked Java sources for the opcode switches, visitor constructors, consumers of the printer, and the two paths through ModelUnit. Inspected the pinned parser with javap -private -c on ConstExpr and NodeMap. Counts below measure source files at the base revision. They are bounds on possible reach, not runtime call counts.

### Boolean decoding

* ConstExpr(parent, ExprConstant) calls addToNodeMap before findValue. Its TRUE and FALSE cases both mark isBoolean and return an empty string. Neither blank text nor the position of a predicate is evidence of truth.
* ModelUnit constructs a ResolvedCallOrigins map, including when PredicateNormalizer supplies a replacement body. Its addToMap intercepts the constructor call. Its seal closes the construction window. The public maps are editable and ordinary root models omit constant entries. Capture just the Boolean value by adapter identity during construction in the private map. Read it only on the blank Boolean path of MASGVisitor.visit(ConstExpr). Reject a missing origin there. Keep explicit named Booleans and all non-Boolean paths intact.
* A source search found 132 files with a MASGVisitor construction, including tests. The visitor's changed leaf reaches IRAgent, NormalForm, both distance engines and certificate inputs. This affects nested constants as well as whole predicates. Retain the existing ConstSymbol, node type, exact type recording and visitor lifecycle. No jar patch, change of parser views, persisted fields, special predicate names, or rule changes. Old prepared graphs containing the wrong value need rebuilding.

### Product printer

* MASGVisitor and IRAgent already distinguish ARROW, 15 qualified products and the sequence opcode. CanonicalBacktranslator.matrixFormula sends all 17 through the private arrowFormula. That method drops the qualifiers. The fix maps the existing opcodes to Alloy syntax here, keeping both operand positions and the existing parentheses. The sequence case has implicit seq/Int on the left and needs its own syntax.
* Ten Java files reference CanonicalBacktranslator at the base, including visualization and equivalence tests. No edge from arrowFormula to scoring, canonical keys or certificate construction. Reimport of the emitted text is intentionally affected. Keep NormalForm, the operator policy and generated rule tables untouched.

### Field printer

* GLOBALBINDING is also used for signatures. MASGVisitor indexes fields by name and ExactAlloyType from the source module. IRAgent retains this type in EGraphNode. The field authority object is deliberately internal to core. A bare field name may resolve to another declaration even on successful parsing.
* Use a read-only query on ExactAlloyType for a non-unary relation with a parser module. Search matching reachable declarations only, require an unambiguous type match and use the actual declaring label for overloaded names. This avoids exporting mutable parser objects or interpreting a stable-string serialization. Restriction to the declaring signature preserves every field tuple. Isolate selection from the surrounding expression's type inference with a local let. Test two fields in the same intersection and an unambiguous field. No changes to equals, stableString, the module authority, field registration, serialization or rule application. Additional traversal is confined to rendering.

### Test and replay boundary

* AtomicReplayRegressionTest is a standalone main under CanDis, with no production callers. It exercises the real CompUtil → ModelUnit → MASGVisitor → Canonical.prepareIndependent → CanonicalBacktranslator path and check in-module reparse and bounded XOR. A synthetic Func.setBody(FALSE) is installed before parser adaptation. The opposite Boolean constants must remain distinct after public map edits. A post-seal leaf must lack authority. The solver attaches only to the test.
* The external corpus check reuses the earlier Scan.functions, Scan.visit, Scan.reparse and Solve.add/test routines, with the newly compiled classes first on the classpath. A driver may select the frozen indices, log original and emitted text, and vary solver bounds in isolated executions. It must not replace rendered strings, rewrite source ASTs, change production defaults or load an old production jar. The measured inputs stay read-only. For paired metrics, reuse the earlier audit selectors with their original oracle and reference pools and regenerate both endpoints.

### Additional consumers reviewed before follow-up edits

* DatasetConventions.sameRawAst precedes MASG in CanonicalBatchTest, Alloy4FunAugmenter, export, memory, ablation and benchmark consumers. Their shared rawAstLabel also feeds raw edit distance and RepairCorpusSource. Read the same sealed Boolean when the raw constant text is empty to avoid skipping a true/false pair. This intentionally distinguishes their raw fingerprints. Likewise restored numeric casts can affect raw-tree cohort selection. Retain all released identities on disk and use a frozen cohort to compare scores. Exercise both paths on the same parsed fixture.
* MASGVisitor indexes all reachable signatures and compares the simple field label. Align the new read-only field query with that universe. If several declarations share a label but exact type is insufficient, fail explicitly instead of emitting ambiguous text. Avoid indexing or altering any evidence used by the engines.
* Exercise ISSEQ_ARROW_LONE in an actual local quantifier declaration. A seq binding induces a higher-order domain, so check its printed declaration by reparsing without interpreting solver rejection as success. Use the documented declaration syntax, including the sequence element type. The ordinary product tests continue to check all qualifiers by XOR.
