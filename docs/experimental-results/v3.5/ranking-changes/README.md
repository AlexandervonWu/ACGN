# Why 60 ranking scores changed in v3.5

Fast and Certificate-Integrated agreed on all 1,894,168 comparisons in each edition. Comparing scores **between** editions found 60 increases, all in the ten-reference rankings of six incorrect submissions for Alloy4Fun’s `classroom_rl/inv15`. In every ranking, the five references tied for first in v3.4 stayed tied for first in v3.5, and reference 397 joined them. The best score increased by three in all six submissions. The [complete per-submission results](summary.json), [five-stage measurements](../headline/), [native change ledger](../native/score-changes.tsv) and [signed census binding](../inputs/signed-ranking-census-binding.json) give the corresponding evidence.

All six submissions have an outer `all p1, p2` declaration and an inner existential on the right of an implication. The v3.4 normal form lifted that existential into the global declaration prefix. The v3.5 normal form keeps it local under the disjunction produced from the implication. For submission `6PBHsfGMiobdZ7ThG` against the first reference, v3.4 paid 2 declaration edits and 24 matrix edits, totaling 26. v3.5 paid 1 and 28, totaling 29. Both engines select the same ordered program within each edition. [Submission](models/classroom_rl/under/6PBHsfGMiobdZ7ThG_inv15.als) · [Reference 390, predicate inv15c](models/classroom_rl/correct/2i6dWF5h8NXKNe3eF_inv15.als)

The change occurs in the prenex normalizer, before the distance calculation. Moving `some p3: Person` out of a disjunction requires evidence that `Person` is inhabited in the enclosing scope. The original criterion accepted an outer binder’s `ONE` or `SOME` cardinality. The source-ownership check requires an authenticated parsed slot. In the representative run, both enclosing binders had cardinality `ONE` and a frame issued by the current owner, but their parsed-binding slots were absent. The prior v45 build already has the new program in all 60 comparisons. Applying only the old cardinality criterion to the measured v3.5 code restores both engines’ entire v3.4 ordered program on all 60. [Ownership observation](owner/owner.log) · [Single-condition counterfactual](reproduction/cardinality-control.patch) · [Source revision and binary hashes](inputs/provenance.json)

## Recount the captured evidence

Python 3.10 or later is sufficient. From this directory, run `python3 -B verify.py`. It checks the file inventory, original Alloy bytes and selectors, complete ranking vectors, ordered programs, stage charges, local owners, one-line control and representative ownership observation. On an assembled release, the following command also joins these rows to the full headline and native score ledgers.

```sh
python3 -B verify.py --dataset "$(git rev-parse --show-toplevel)/classified-data" \
  --headline ../headline --native-score-changes ../native/score-changes.tsv
```

To repeat the join to the historical edition as well, extract `docs/experimental-results/v3.4/ranking-scores.jsonl.gz` from publication commit `9551f35d0f011ef1ac2c6382eaf32574d1322ff8` with `git show`, then pass the resulting file with `--prior-rankings`.

Each line in [pairs.tsv](pairs.tsv) gives the numeric reference ID, submission path, submission predicate and SHA-256, reference path, reference predicate and SHA-256, then the v3.4 and v3.5 scores. Reference selectors distinguish predicates sharing a source file. The four gzip files in [traces](traces/) contain the original full diagnostic rows for the 60 endpoints. Each row contains the programs of both engines, their reported scalar distances, and endpoint and replay checks. The [owner probe](owner/) covers the first comparison. The diagnostic records mark source-certificate checks, endpoint correspondence and fixed-choice replay as checked. Their separate certification-status field is `BLOCKED`.

## Regenerate the diagnostic programs

From the release repository root, prepare the pinned runtimes. A JDK supporting Java 17, Python 3.10+ and the repository’s eight dependency JARs are required. The preparation script accepts a local release JAR as an optional second argument and checks its SHA-256. The examples run one pair on v3.4 and all 60 on v3.5. Remove `--first` or add it to choose the full or representative cohort for any arm.

```sh
capsule=docs/experimental-results/v3.5/ranking-changes
v34=$(scripts/prepare_measured_runtime.sh v3.4)
v35=$(scripts/prepare_measured_runtime.sh v3.5)
work=$(mktemp -d)
python3 -B "$capsule/reproduction/replay.py" v34 --first \
  --jar "$v34/acgn-experiments.jar" --libs "$v34/source/lib" --output "$work/v34"
python3 -B "$capsule/reproduction/replay.py" v35 \
  --jar "$v35/acgn-experiments.jar" --libs "$v35/source/lib" --output "$work/v35"
```

To repeat the causal controls, use the measured v3.5 binary, the Git checkout and the system `patch` command. The driver copies the exact revision of `NormalForm.java` into the output directory, applies the selected patch there, verifies the resulting source hash and loads the new class ahead of the original JAR. The ownership probe records its check on the representative pair.

```sh
for arm in cardinality-control owner-probe; do
  python3 -B "$capsule/reproduction/replay.py" "$arm" --repo . \
    --jar "$v35/acgn-experiments.jar" --libs "$v35/source/lib" --output "$work/$arm"
done
```

The intermediate v45 comparison used commit `66ab1b4933e8217ef4645cfa49c7b9b627a84bf6`. With the measured JDK recorded in the [five-stage run receipt](../headline/run-receipt.json), rebuild that revision in an empty directory and use the same driver.

```sh
mkdir "$work/prior-src" "$work/prior-classes"
git archive 66ab1b4933e8217ef4645cfa49c7b9b627a84bf6 src lib | tar -x -C "$work/prior-src"
(
  cd "$work/prior-src"
  find src -type f -name '*.java' | LC_ALL=C sort > "$work/prior-files"
  javac --release 17 -encoding UTF-8 -cp 'lib/*' -d "$work/prior-classes" @"$work/prior-files"
)
jar --create --file "$work/prior.jar" --date=2000-01-01T00:00:00Z -C "$work/prior-classes" .
python3 -B "$capsule/reproduction/replay.py" prior-v45 \
  --jar "$work/prior.jar" --libs "$work/prior-src/lib" --output "$work/prior-traces"
```

Each replay checks the binary and dependency digests, hashes the Alloy endpoints before the first preparation, and compares the regenerated ordered programs and component charges with the corresponding published rows. Use `--dataset classified-data` to read the original repository corpus. The [native census](../native/) covers all 1,894,168 ranked comparisons.
