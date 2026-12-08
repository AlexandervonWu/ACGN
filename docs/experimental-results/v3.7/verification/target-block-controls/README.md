# Native declaration order in productionLineNew/inv2

The first disagreement in the `26fca8c6` native census occurred at shard 305, ordinal 93. Fast and Certified both measured **18**, comprising 3 declaration edits by cost, 15 matrix edits by cost and no temporal edits. Their independently checked programs diverged at the second action. Fast inserted a target `Workstation` declaration. Certified deleted a source `Worker` declaration. They retained different variables and produced 20 and 21 actions respectively. The v3.6 release had measured 19 with a common 22-action program. Replays on the earlier v3.7 JARs `68d6a515`, `28621cc2` and `4c472e5b` reproduce the two `26fca8c6` programs exactly. [Student predicate](../../../../../classified-data/productionLineNew/under/77h4WNXbxMPhHMYpX_inv2.als) · [Reference predicate](../../../../../classified-data/productionLineNew/correct/cgyZ26b8eDPPuTGrk_inv2.als) · [Released v3.6 rows for shard 305](../../../v3.6/native/raw/rows-006.zip)

The source rewrite that exposed the tie occurs inside `#(w.~workers) = 1`. The unary join with the transpose becomes `workers.w`. This removes a transpose from the student's normalized matrix and leaves the reference unchanged. The target has two outer declaration blocks and a further local `one ws:Workstation`. The local variable cannot bind the student's outer matrix variable. Its presence had suppressed Fast's tie-breaking rule for the order of the outer target blocks. With the eligible outer blocks in source order, the Fast arm chooses the same 21-action program as the earlier Certified arm. [Relational proof](../../../../section3-repair-audit/formal/RexGenJoins.lean) · [Distance implementation](../../../../../src/is/fivefivefive/CanDis/core/CanonicalDistance.java) · [Source-level regression](../../../../../src/is/fivefivefive/CanDis/DeclarationOrbitWitnessTest.java)

## Cohort and source controls

On commit `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d`, **all 12,255 pairs passed**. Fast and Certified reproduced every expected scalar and agreed on every ordered action. Of the previously observed programs, 12,254 retained both counts and digests. Only shard 305, ordinal 93 changed. Its two arms now reproduce the earlier Certified digest `7a7b1377958cca59347c21de389b65939411e07ed584ef030fb51d864713441f`. The measured JAR SHA-256 is `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`. Within the 271 pairs sharing either endpoint, this is the only changed program. All 271 agreed with the separate source-candidate preflight. The complete question counts come from the pinned JAR.

The natural cohort crosses **215 students with 57 reference predicates**, giving 12,255 directed paid comparisons on shards 302–308. In three complete shards, the original `26fca8c6` census supplies 5,985 checked rows. A separately registered diagnostic replayed the other four complete shards, including the stopping pair, and supplies 6,270 observations. The resulting 12,254 matched programs and one disagreement cover the entire question. The focused neighborhood consists of all 215 comparisons sharing the incident reference and all 57 sharing the student, counting the incident once. Its 271 observations include 270 previously matched programs.

The receipt identifies both JARs, the selected source bytes, original ordinals and execution-plan digests. It records the raw ledger digests and the SHA-256 of consensus evidence in ordinal order for every shard. The stable per-row projection includes the expected scalar, native verdict and both arms' action counts and SHA-256. The verifier checks the original selectors against the v3.6 raw release, rehashes the source files, checks both scores and the native replay flags, and recomputes the full-question and same-endpoint differences. It also recomputes both engines' ordered action digests for the stored incident from the actual arrays. [Receipt](receipt.json) · [Before and after action arrays](incident-actions.json) · [Verifier](verify.py)

The source formulas are semantically different. At Alloy scope 4, SAT4J found a model with one `Workstation` and zero `Worker` atoms in which the student is true and the reference is false. It found no counterexample in the reverse direction or to their equivalence with `some Worker`. It also found no counterexample to equivalence between the selected reference and the exercise oracle, or to the transpose-join rewrite used in the student's matrix. All five checks use the original declarations. These model-search results apply at the stated scope. [Executable source controls](TargetBlockControl.java)

## Reproduction

Use the documented ordered library classpath and OpenJDK 17. Build both pinned JARs with the fixed-timestamp recipe. `BEFORE_JAR` denotes the `26fca8c6` JAR and `ORDERED_JAR` denotes `91d2e4dc`. Run the following from the release repository root. [Build recipe](../../reproduction.md#build-the-measured-jar)

```bash
c=docs/experimental-results/v3.7/verification/target-block-controls
tmp=$(mktemp -d)
libs=(AlloyASG-Release.jar slf4j-simple-2.0.20.jar commons-cli-1.11.0.jar
      json-java.jar slf4j-api-2.0.20.jar AlloyParser.jar AlloyASG.jar alloy.jar)
paths=("${libs[@]/#/lib/}")
deps=$(IFS=:; echo "${paths[*]}")
javac --release 17 -encoding UTF-8 -cp "$ORDERED_JAR:$deps" -d "$tmp" "$c/TargetBlockControl.java"
main=is.fivefivefive.CanDis.TargetBlockControl
java -Xmx350m -XX:ActiveProcessorCount=1 -cp "$tmp:$ORDERED_JAR:$deps" "$main"
java -Xmx350m -XX:ActiveProcessorCount=1 -cp "$tmp:$BEFORE_JAR:$deps" "$main" --actions "$tmp/before.json"
java -Xmx350m -XX:ActiveProcessorCount=1 -cp "$tmp:$ORDERED_JAR:$deps" "$main" --actions "$tmp/after.json"
python3 -B "$c/verify.py" --actions "$tmp/before.json" "$tmp/after.json"
```

The full release verifier also checks the independent final native census against all 12,255 preflight programs. It restores the seven earlier native shards from their sparse archive, hashes the normalized rows, and looks up the final score, ordered program size and digest by student and reference ID. After verifying the complete release's registration and integrity, this step can be run on its own.

```bash
python3 -B "$c/verify.py" --compact docs/experimental-results/v3.7
```

To verify the per-shard and neighborhood comparisons, supply directories containing the complete raw `shard-NNNN.jsonl` files. For the earlier producer, use the three completed official shards and the four completed diagnostic shards. For `91d2e4dc`, use the dedicated full-question replay. Its two workers each used one reported processor, a 350 MiB maximum heap, a 95 MiB initial heap and a reference-preparation cache of ten. The verifier compares scalar and action evidence in original ordinal order, so the same command accepts a fresh full-shard replay on each pinned JAR.

```bash
python3 -B "$c/verify.py" --before "$EARLIER_COMPLETED" "$EARLIER_DIAGNOSTIC" --after "$ORDERED_RAW"
```


To regenerate the two full sets from the released cohort manifest, catalogs and ranking scores, run the commands below. Each verifies the frozen input and execution-plan digest before starting the native worker. The portable shard worker runs sequentially with its standard 400 MiB heap and cache of two. Its timing is separate from the measured diagnostic. Use `--cohort` and `--scores` to point to the registered original files when replaying outside the published bundle.

```bash
python3 -B "$c/verify.py" --replay before --jar "$BEFORE_JAR" --output "$tmp/earlier-question"
python3 -B "$c/verify.py" --replay after --jar "$ORDERED_JAR" --output "$tmp/ordered-question"
```
