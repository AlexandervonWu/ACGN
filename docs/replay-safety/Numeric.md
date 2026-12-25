# Integer replay in the v3.8 pipeline

## Static coupling analysis before Java changes

Baseline 9e7c51c82438450cb5eb4c6c4f56b9cccd424d4d. I traced model construction, MASG visitation, both distance paths and the printer. I inspected the pinned adapter constructors and factory using javap. Numeric.lean models the two operator distinctions. Its laws assume unchanged children and the stated interpretation of the emitted primitive operators. Integration with the actual Alloy parser requires Java tests.

### 1. Restore the lost relational sum

The pinned AlloyParser.jar ExprOrFormula.buildExpression drops CAST2INT and CAST2SIGINT by descending to the operand. In a relation context the resolved pair CAST2SIGINT(CAST2INT(r)) denotes the singleton containing the sum, which need not equal r. This is visible even under non-overflowing arithmetic with an empty operand. A late printer cannot distinguish these trees after erasure.

ModelUnit creates a ResolvedCallOrigins per parse, including its normalized replacement path. Constructors report source and adapter via addToMap before setting their children. Use that hook only to defer a restoration for the affected operand edges until construction ends, before ResolvedBindingOrigins.seal snapshots the AST. Match the resolved operator pair through NOOPs by position, never by name, source text or shared Alloy variable identity. Keep the adapter's typed operand, children list and parent pointers consistent. Never modify the Alloy source, use an editable public map as evidence, or retrofit a sealed or deserialized tree. Leave isolated implicit coercions alone so that ordinary literals, cardinalities and scalar operator inputs retain their existing representation. This narrow repair does not claim general recovery of every elided conversion.

MASGVisitor.visit(UnaryExpr) and IRAgent already encode both opcodes. TheoryAlloyAdapter, CanonicalDistance and RepairProjection already classify CAST2INT as integer and handle relation-valued nodes by type. There is no new opcode, serializer field or law in the normalizer. The restored nodes enter the adapter AST and thus may affect raw comparisons, normalized IR, canonical digests, certificates and either score, including ranking and augmentation. Consumers include CanonicalBatchTest, DistanceReplayDiagnostics, Alloy4FunAugmenter and visualization. Rebuild derived artifacts from source when comparing versions. Existing serialized trees have no recoverable source for this fix.

### 2. Render arithmetic and casts

CanonicalBacktranslator.matrixFormula currently maps IPLUS to union, IMINUS to difference and both casts to identity. Split only those cases, preserving the grouping of the existing infix renderer. Use the dedicated Alloy integer operators, an explicit sum and a conversion to an Int relation. Keep PLUS and MINUS unchanged. VisualizationAnalysisService and replay tests consume this text. It never feeds preparation, fast or certified scores, digests, or rule selection. Parsing and checking the generated text can change. Risks include operator syntax, precedence, and mistaken identifier resolution. A solver XOR test should cover both integer policies, distinguishing integers from relations and exercising both argument positions. No reassociation or overflow policy change is authorized by this repair.

### 3. Regression coverage

A new standalone test in the CanDis package can use the existing package APIs to parse small in-memory models, build the adapter and MASG, inspect IR, compare canonical results, reparse in the original module and ask SAT4J for bounded counterexamples. This adds no dependency from production, changes no batch inputs and requires no corpus files.

Additional test boundary from the constructor review. Exercise a scalar-only sum on a non-Int set as an edge case. This bypasses the relation-valued pair, so the older adapter may leave a term which a scalar consumer cannot re-coerce. Keep that check local to the regression main and inspect the actual resolved node before broadening adapter behavior.

### 4. Scalar-only sum follow-up before the adapter extension

The extra control exposed a concrete parse error for `sum posts.img > 0`. The emitted `posts.img > 0` has type User on the left. Pinned Alloy 6.2.0 Expr.typecheck_as_int (javap bytecode offsets 12–39) accepts a small integer directly, inserts CAST2INT for an Int relation, and issues a type error otherwise. Retain a single CAST2INT when the source operand is outside those two implicit cases. The same pre-seal occurrence hook and unary printer suffice. The extra branch can affect keys and scores for this narrow scalar case. It leaves implicit coercions of ordinary Int operands and all bare cardinalities in their original representation. The extra Lean law covers the branch with and without a recoverable implicit conversion.

Two further test-only controls use a set-valued Int field. A comparison to zero in a relation context must preserve the cast pair. A numeric ordering can infer the scalar cast. These check the two branches with a common source type and leave the production paths unchanged.

## Validation

At the baseline, a tracked-source search under src found 151 files constructing ModelUnit, 132 constructing MASGVisitor and 10 calling CanonicalBacktranslator. These counts include tests and describe possible reach. The implementation reuses the two existing unary opcodes without changing MASGVisitor for numeric values.

`lean -DwarningAsError=true docs/replay-safety/Numeric.lean` passed. The additional typed-tree round trip models preservation of operator order and grouping when emitting and reading nested terms. This is an operator model. The tests below check the real parser.

After a full Java 17 build with compiled classes before lib/*, `is.fivefivefive.CanDis.NumericReplayRegressionTest` passed. Eight small source/control pairs had distinct canonical observations and equal positive fast and certified distances. For both overflow policies at scope 3 with four-bit integers, each source differed from its control (16 SAT queries) and no source differed from its reparsed formula (16 UNSAT queries). A separate quantified call test checked the original read's binding slot, the original call, the new parent and child edges and an unmodified cardinality argument. These bounded checks make no claim about untested expressions or published distances.
