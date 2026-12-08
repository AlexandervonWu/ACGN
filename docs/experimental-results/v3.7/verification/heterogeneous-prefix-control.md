# Heterogeneous prefix replay control

The classroom `inv14` submission and its oracle score **17 in both directions** in the published v3.6 JAR and all four checked v3.7 producers. The decomposition is declaration cost 3, matrix cost 14, and temporal cost 0. Fast and Certified agree on all 22 ordered actions. The same holds after renaming the three carriers using the original fixture's substitutions. [Natural source](../../../../classified-data/classroom_fol/both/Z4ALKzmgFaiaFhcbW_inv14.als) · [Historical test](../../../../src/is/fivefivefive/CanDis/HeterogeneousPrefixReplayTest.java)

The measured producers were `8361da8f` (v3.6), `68d6a515`, `28621cc2`, `4c472e5b`, and `26fca8c6`. All five emitted identical action arrays for the four comparisons. The SHA-256 of those four arrays with their direction and model labels, serialized by the command below, is `bf5720b3225759dee78a278c77be0074c2d44aef57e65309f0bf4c4f277d6d26`.

## Where the extra unit comes from

At the fixture's original checkpoint `5eec7656`, both engines reported **16 = 3 + 13**. Their retained declaration program deletes the student's `s`, updates its existential class binder `c` to the oracle's universal class binder, deletes the student's group binder `g`, and keeps the student's `t` against the oracle's `p`. The historical matrix nevertheless mapped `s` to `p`. Its supplemental presentation exchanged the oracle's independent `Class` and `Person` universals, kept `s` against `p`, and deleted `t`. That exchanged presentation is valid in Alloy. It used different keeps and deletes from the retained declaration program.

The current matrix uses the retained keep `t ↔ p`. In the student's `(t -> s) in Tutors` and the oracle's `((Teaches.c) -> p) in Tutors`, comparing the second tuple coordinate `s` to `p` therefore costs one. The historical matrix charged zero at that same coordinate. This is the only matrix action whose charge changes, at `$/0/0/0/1` in each endpoint. The other thirteen units of matrix cost and all three units of declaration cost remain. The Fast and Certified executable and supplemental declaration paths now agree. The current producer emits no supplemental exchange for this pair.

The transition is the November 14 cross-reference repair. Building adjacent commits against their own source and dependencies gave **16 = 3 + 13** at its parent `c70cfdbc` and **17 = 3 + 14** at `7080ad81`. Fast stopped retaining a cheaper, independently chosen matrix map for these paid declaration paths. Certified also began charging the full selected mapping when its prior matrix choice used a different surviving slot. The integration's mainline parent `fce90392` still produced 16, and the merged tree `c08b0245` produced 17. The same student and oracle matrix terms occur at both scores. The unit change predates v3.6 and the v3.7 relational rewrite family. [Cross-reference repair and supporting proofs](https://github.com/AlexandervonWu/ACGN/commit/7080ad815fe701b5a10cfc60d3e3ec6434367d32)

## Formula and forgery checks

The student matrix states that for every `s` there is a `c` such that, for all `t` and `g`, at least one of `t->s in Tutors`, `c->s->g not in Groups`, and `t->c not in Teaches` holds. This follows by expanding the two implications and negating the existential. The oracle permits exchanging `all c:Class, p:Person` with `all p:Person, c:Class` because neither declaration depends on the other. SAT4J found no counterexample through scope 4 to either formula's own matrix form. It found a model for each direction in which the student and oracle differ. These four solver queries are included in the [current release control](HeterogeneousPrefixControl.java).

The unchanged historical test passed 157 assertions, including all 104 negative controls, at `5eec7656`. With the current JAR, a scratch copy changing only the expected costs from 16/13 to 17/14 passed the score assertion and then stopped when it requested the historical supplemental exchange. The release control exercises the same thirteen mutation categories using the evidence available today. Across the natural and renamed models, both directions, and both engines, it checked eight genuine heterogeneous exchanges against the current source-bound presentation verifier. It then rejected 80 substitutions there, covering eight endpoint fields, a missing presentation, and a repeated coordinate. Another 24 mutations of the actual emitted journals were rejected during endpoint replay, covering a foreign declaration occurrence, a changed payment, and a changed zero-cost keep. The release harness reaches the private presentation verifier by reflection so it can test a genuine exchange on the oracle independently of the selected journal.

## Reproduction

From the repository root, set `V36_JAR`, `JAR_68D6`, `JAR_2862`, `JAR_4C47`, and `JAR_26FC` to the corresponding producer JARs. Use the checked-in eight dependencies under `lib/` and JDK 17. The control writes only to a fresh temporary directory.

```sh
out=$(mktemp -d)
control=docs/experimental-results/v3.7/verification/HeterogeneousPrefixControl.java
javac --release 17 -cp "$JAR_26FC:lib/*" -d "$out" "$control"
java -Xmx410m -cp "$out:$JAR_26FC:lib/*" is.fivefivefive.CanDis.HeterogeneousPrefixControl
i=0
for jar in "$V36_JAR" "$JAR_68D6" "$JAR_2862" "$JAR_4C47" "$JAR_26FC"; do
    i=$((i + 1))
    java -Xmx410m -cp "$out:$jar:lib/*" is.fivefivefive.CanDis.HeterogeneousPrefixControl --actions "$out/$i.json"
    jq -cS . "$out/$i.json" | sha256sum
done
```

To replay the original test on its own source generation, keep the shell in the current repository root so it can resolve the original corpus path.

```sh
history=$(mktemp -d)
git archive 5eec7656 src lib | tar -x -C "$history"
mkdir "$history/classes"
find "$history/src" -name '*.java' | sort > "$history/sources"
javac --release 17 -cp "$history/lib/*" -d "$history/classes" @"$history/sources"
java -Xmx410m -cp "$history/classes:$history/lib/*" is.fivefivefive.CanDis.HeterogeneousPrefixReplayTest "$history/output"
jq '{checks,negativeControls,directions}' "$history/output/summary.json"
```
