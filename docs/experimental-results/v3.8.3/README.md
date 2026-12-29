# CanDis v3.8.3 five-stage experiment

The [new run](headline/run-receipt.json) used the same 66,080 classified Alloy4Fun files as the idle v3.8.2 run. Both engines gave zero distance to the same 18,778 correct pairs, gave positive distance to all 42,820 incorrect pairs and recognized all 5,500 constructed equivalences. All 1,080 synthetic trials finished within the original deadline. The [paper](../../../paper/README.md) uses the new measurements.

## What changed

| Measurement | v3.8.2 | v3.8.3 |
| --- | ---: | ---: |
| Paired stage, seconds | 1,221.81 | 870.74 |
| Ranking and rewards, seconds | 687.77 | 525.24 |
| Natural Fast process, seconds | 43.81 | 44.11 |
| Natural Certified process, seconds | 459.55 | 256.26 |
| Certified engine CPU, summed worker seconds | 6,378.43 | 3,583.10 |
| Seven natural processes, summed seconds | 598.50 | 394.59 |
| Synthetic slot grid, seconds | 4,826.03 | 120.25 |
| Typed completions out of 540 | 530 | 540 |
| Untyped completions out of 540 | 442 | 540 |
| Manifest creation to start of finalization, seconds | 7,621.46 | 2,179.29 |

The [stage times](load.json) include controller overhead. [Process times](regression.json) measure the Java commands separately. Each study is a single execution with a fixed seed. The 71.4% reduction in total elapsed time comes largely from avoiding the previous grid timeouts. Timing differences of a few tenths of a second on short arms require replication. The [separate Fast control](fast-repeats.json) uses four fresh JVMs in v3.8.2, v3.8.3, v3.8.3, v3.8.2 order. The mean Fast times were 43.68 and 43.87 seconds, respectively. The ranges overlapped and each version won one of the two paired comparisons. The paper retains the original measured values.

The two studies ran on the same machine with OpenJDK 17, 16 workers, a 6 GiB general heap, 12 GiB ranking heap, 16 GiB service limit and seed 55520260811. The grid used eight 768 MiB workers, 300 seconds per trial and seed 20261107. The [sampling log](load-samples.json.gz) contains ten-second host and service counters. Subtracting service CPU time from host busy time gives an estimate of other work. During the natural ablation it averaged 0.52 logical CPUs for v3.8.2 and 0.27 for v3.8.3. These estimates exclude partial sampling intervals at the stage boundaries.

The [implementation review](../../performance/README.md) and [follow-up](../../performance/FollowUp.md) describe immutable graph value reuse, ranking object lifetimes, reward parsing and early rejection of losing slot assignments. The proofs concern the stated algorithms and invariants. They do not verify the full Java implementation.

See the [slot typing investigation](slot-analysis/README.md) for the cases in which typing costs more, including a count of constructed candidates and a separate warm JVM comparison.

## Regression results

* **Paired replay.** After excluding 4,482 identical ASTs, all [61,598 native comparisons](headline/paired-native-replays.csv.gz) matched. There were zero unchecked, invalid or mismatching replays. All paired distances, structural keys, command comparisons and recorded repair commitments agree with v3.8.2. The sum of structural distances remains 664,083. The 303 command-only zeros retain positive structural distances. The [historical controls](headline/historical-native-controls.json) include 105 SAT and 1,234 UNSAT outcomes.
* **Ranking.** The [reference catalog](headline/inputs/references.jsonl.gz) contains 4,323 entries in 181 pools. All [1,849,678 eligible scores](headline/ranking-scores.jsonl.gz), assignments, ties and reward records agree across releases. The nearest scores sum to 607,091. The [fresh independent audit](reference-scalars/summary.json) checks all 124,207 unordered reference pairs and 4,142 oracle links. The [reuse analysis](comparison-reduction/summary.json) recomputes grouping and minimum-score losses.
* **Coverage.** Both engines produced a structural zero for each corrected positive and none of the negatives. The bounded checker tested 18,778 natural claims and 29 controlled examples. All seven arms rejected the four negative probes. The [17 static models with temporal syntax](temporal-controls/outcomes.tsv) also returned UNSAT when checked at one to ten steps. The checker uses the archived solver settings. Global JVM assertions trip a Pardinus precondition on the static translation with both versions, so this supplementary invocation enables assertions for project code and leaves solver assertions at their default.
* **Arm records.** The comparator checked all non-timing values for seven natural, seven capability and two natural slot arms. In 3,322 fields of the typed slot arm only the order of JSON type-count keys differed. Parsing each field as a map gave identical keys and integer counts.
* **Slot grid.** All 972 previously successful trials retained their representation digests and graph statistics. The ten typed and 98 untyped trials that previously timed out now took a median of 4.37 seconds and a maximum of 16.37 seconds. Within each arm, each source and its companion produced identical representations. Every one of the [54 grid cells](headline/synthetic/plots/surface-data.json) contributes ten matched predicates.

The new run checks ordered native witnesses for student–oracle comparisons and scores for all ranked comparisons. The separate exhaustive [ranked witness replay](../v3.8/README.md) and [tier and transfer experiments](../v3.8-discovery/README.md) are from v3.8. The additional Alloy dataset belongs to the [separate replay study](../../replay-safety/Additional.md). Neither the bounded checks nor diagnostic agreement establish end-to-end certification.

## Verify the published data

Use a full v3.8.3 checkout with Python 3.12 and GNU coreutils. Run from the repository root.

```bash
bash scripts/verify_v383_release.sh
```

The verifier checks [SHA256SUMS](SHA256SUMS), recomputes the portable manifest identity, checks the corpus and recounts paired replay, rankings, reference partitions, typed and untyped trials, and the paper tables. The [portable export record](headline/reproduction/portable-lineage.json) binds the [measurement inventory](headline/reproduction/measurement-SHA256SUMS) to the [published inventory](headline/HEADLINE-SHA256SUMS). Only copies were relocated. The original study, JAR, Java sources, corpus and trial measurements were preserved.

The [pin](../../../scripts/pipelines/v3.8.3.env) identifies the measured source at `4806008e6eebc2dea9cad349f6bde258850dd7e6` and the standalone JAR with SHA-256 `0797d2d9f9aa96e017f48ae0119fccc5932b64095a02b2d55ddbf568c8106094`. The publication revision adds the runtime selector, reviewed compiler observations, evidence, manuscript and checks. The measured Java tree, libraries and both input trees are unchanged.

## Repeat the checks

The [default runner](../../../documentation/README.md) runs the four natural and controlled stages. The published five-stage run additionally executes the slot experiments and the diagnostic checks. See the [protocol](headline/reproduction/plan.json), [exact recorded commands](headline/planned-commands.txt) and [resource controls](headline/reproduction/supervisor.py). The recorded launch files describe the original service layout. Adapt the service and storage paths when replaying those commands.

To run the independent controls with a verified release download, set `JAR` to the path of `acgn-experiments.jar`. Use Java 17. Run the following commands from the repository root.

```bash
set -eu
study=docs/experimental-results/v3.8.3
work=$(mktemp -d)
python3 -B "$study/replay_controls.py" --jar "$JAR" --output "$work/replay" --workers 6
cmp "$work/replay/comparison-reduction/oracle.tsv" "$study/comparison-reduction/oracle.tsv"
cmp "$work/replay/temporal-controls/outcomes.tsv" "$study/temporal-controls/outcomes.tsv"
cmp <(gzip -dc "$work/replay/reference-scalars/scores.tsv.gz") <(gzip -dc "$study/reference-scalars/scores.tsv.gz")
```

The cross-version comparison also reads the original unabridged output directories, including the complete ranking indices. The portable package includes the comparison report and current compact ledgers. To repeat the raw comparison, set `BEFORE` and `AFTER` to the respective directories containing `run-manifest.json` and set `OLD_JAR` to the v3.8.2 JAR.

```bash
python3 -B "$study/compare_runs.py" "$BEFORE" "$AFTER" "$work/regression.json"
python3 -B "$study/repeat_fast.py" --jars "$OLD_JAR" "$JAR" \
  --pairs "$BEFORE/egraph_ablation/canonical/pairs.csv" --out "$work/repeats"
```
