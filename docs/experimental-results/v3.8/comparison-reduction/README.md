# Comparison counts for the Alloy rewrite engine

The [full audit](../reference-scalars/summary.json) checks every unordered reference pair in each invariant pool. This supplementary experiment asks how many of those pairs are needed to establish a common structural form. The [Java replay](OracleFirst.java) reads only the input catalog, the original models and the measured engine. The [analysis](measure.py) subsequently checks every replayed score and proof decision against the exhaustive ledgers.

| Procedure | Pairs inspected | Direct zero | Positive with model proof | Other pairs connected by paths | Components |
| --- | ---: | ---: | ---: | ---: | ---: |
| Exhaustive | 124,207 | 96,273 | 1,408 | 26,526 | 181 |
| Oracle first | 4,142 | 3,635 | 507 | 120,065 | 181 |

The second procedure compares each non-oracle reference with its pool's oracle. It accepts a direct zero after independent preparation. For a positive score it checks for a whole-predicate proof that applies under the resolved model. A command-only match cannot establish the link. With all links proved, a pool of n references needs n − 1 comparisons, including zero for a singleton. This saved 96.67% of pair inspections for this grouping task. Each inspection includes both engines and may also require a proof check. A failed link would leave the grouping unresolved. The replay fails in that case. The full audit remains available to test direct scores, including failures of transitivity in 73 pools.

## Ranking is a different question

The [summary](summary.json) also groups the actual ordered scores of each query, after the 21 AST exclusions. We partition references within each invariant before restricting to eligible candidates. The digest comes from each member's independently prepared form, before selecting the shared representative. Selection by size, digest and catalog order reproduces every exported shared representative. The table retains the first eligible member of each group. Its last two columns count queries.

| Partition | Groups | Query–group pairs | Unequal scores within some group | Higher minimum |
| --- | ---: | ---: | ---: | ---: |
| AST | 4,323 | 1,849,678 | 0 | 0 |
| Initial digest | 383 | 107,491 | 0 | 0 |
| Components of direct zero edges | 285 | 74,781 | 17,496 | 8,076 |
| Shared structural form | 181 | 42,820 | 22,413 | 12,760 |

Within each of the 107,491 query–digest groups every recorded scalar agrees. This retrospective count suggests 94.19% fewer scalar evaluations on this cohort. It gives no runtime estimate or guarantee about new queries or ordered witnesses. Even an optimal fixed choice of one actual reference per pool, eligible for every query in the pool, misses at least 7,643 minima. For each pool the analysis subtracts the largest number of attained minima for any such candidate from the number of queries. Ties count as successes.

## Reproduce

Run from the repository root with Python 3.12. The first command checks the compact records without starting a JVM. For a new source replay, use Bash, JDK 17 and the measured release JAR in the directory named by `ASSETS`.

```bash
bundle=docs/experimental-results/v3.8
testdir=$bundle/comparison-reduction
python3 -B "$testdir/measure.py" --check
jar="$ASSETS/acgn-experiments.jar"
echo "c778e589a6a52d4afb44ac472c15ca24a5768542abfab2d557384a010351f0ce  $jar" | sha256sum -c -
out=$(mktemp -d)
deps=(lib/{AlloyASG-Release,slf4j-simple-2.0.20,commons-cli-1.11.0,json-java,slf4j-api-2.0.20,AlloyParser,AlloyASG,alloy}.jar)
cp_arg="$jar:$(IFS=:; echo "${deps[*]}")"
javac --release 17 -proc:none -cp "$cp_arg" -d "$out" "$testdir/OracleFirst.java"
java -ea -Xmx3g -XX:ActiveProcessorCount=2 -Dorg.slf4j.simpleLogger.defaultLogLevel=warn \
  -cp "$out:$cp_arg" is.fivefivefive.CanDis.augmentation.OracleFirst \
  "$bundle/headline/inputs/references.jsonl.gz" "$out/oracle.tsv"
cmp "$testdir/oracle.tsv" "$out/oracle.tsv"
```

The five tab-separated fields in [oracle.tsv](oracle.tsv) are oracle ID, member ID, Fast score, Certified score and a flag for a positive score resolved by a model proof. A zero flag means the direct score sufficed. The replay does not query the proof list for those pairs.
