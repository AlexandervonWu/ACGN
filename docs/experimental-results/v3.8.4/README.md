# CanDis v3.8.4 five-stage experiment

The [headline run](headline/run-receipt.json) used all 66,080 classified Alloy4Fun files from [v3.8.3](../v3.8.3/README.md). Fast and Certified agreed on every scored pair and all 5,500 constructed equivalences. Mixed-type and nested prefix pruning, assignment reuse and invariant domain checks preserved the observed outputs. The [paper](../../../paper/README.md) reports these measurements.

## What changed

| Measurement | v3.8.3 | v3.8.4 |
| --- | ---: | ---: |
| Paired stage, s | 870.74 | 868.73 |
| Ranking and rewards including preparation, s | 525.24 | 621.30 |
| Single ranking JVM, s | 522.31 | 526.65 |
| Natural Fast process, s | 44.11 | 44.25 |
| Natural Certified process, s | 256.26 | 253.12 |
| Natural untyped Slotted process, s | 19.04 | 19.55 |
| Natural typed Slotted process, s | 19.59 | 19.09 |
| Synthetic slot stage, s | 120.25 | 86.18 |
| Typed / untyped completions out of 540 each | 540 / 540 | 540 / 540 |
| Manifest creation to start of finalization, s | 2,179.29 | 2,261.18 |

The synthetic stage took 28.3% less time. Total elapsed time rose by 81.89 s. The [v3.8.4 plan](headline/reproduction/plan.json) waited for at least 15 GiB of available memory for 90 consecutive seconds before starting ranking. Time before the ranking JVM increased from 2.01 to 92.09 s. Both [v3.8.3](../v3.8.3/headline/ranking-schedule.json) and [v3.8.4](headline/ranking-schedule.json) used one 12 GiB ranking JVM with all groups. Its elapsed time increased by 4.33 s. The [stage times](load.json) include controller overhead. The [arm times](regression.json) measure the Java processes separately. These are single runs.

Both studies used Java 17, 16 workers, a 6 GiB general heap and seed 55520260811. The grid used eight 768 MiB workers, a 300 s deadline per trial and seed 20261107. The [sampled counters](load-samples.json.gz) include other work on the host. Subtracting service CPU from busy CPU estimates an average of 0.24 and 0.35 logical CPUs occupied by other tasks over the two full runs.

The [matched controls](../../performance/SlotReuse.md) compare three development binaries on balanced schedules. The control baselines precede and follow nested pruning. They differ from the published v3.8.3 baseline in this table. The [additional dataset audit](../../performance/SlotReuse.md#natural-correctness-checks) checks typed Slotted decisions separately from the original headline corpus. It retains the earlier Alloy solver verdicts.

## Regression results

* After 4,482 identical AST exclusions, all [61,598 native replays](headline/paired-native-replays.csv.gz) matched. The same 18,778 correct pairs received zero and all 42,820 incorrect pairs received positive scores. The structural distances sum to 664,083. Among the positive cases, 303 command-scoped zeros have positive structural distances. The [historical controls](headline/historical-native-controls.json) retain 105 SAT and 1,234 UNSAT outcomes.
* The [raw comparison](regression.json) found no changed values in the paired ledgers, all seven natural and seven capability arms, or the two slot arms. In the typed slot arm, 8,230 JSON fields had reordered map keys with identical counts. All 1,080 completed synthetic trials retained their representation digests and graph statistics. All 540 source–companion comparisons agreed within their arm.
* The [reference catalog](headline/inputs/references.jsonl.gz) contains 4,323 entries in 181 pools. All [1,849,678 ordered scores](headline/ranking-scores.jsonl.gz), assignments, ties and reward records agree with v3.8.3. The nearest scores sum to 607,091. An [independent replay](reference-scalars/summary.json) checked 124,207 reference pairs, 4,142 oracle links and [17 temporal controls](temporal-controls/outcomes.tsv). The [reuse calculation](comparison-reduction/summary.json) checks score preservation under grouping.
* The bounded checker covered 18,778 natural claims and 29 controlled examples. Each of the seven arms rejected the four negative probes. The v3.8.4 run covers native witnesses for the paired cohort and scores for every ranked comparison. Separate [exhaustive ranked witness replay](../v3.8/README.md) and [tier and transfer experiments](../v3.8-discovery/README.md) use v3.8. The bounded checks and Lean invariants have narrower scope than end-to-end certification.

## Verify the published data

Use Python 3.12 and GNU coreutils from the full v3.8.4 checkout.

```bash
bash scripts/verify_v384_release.sh
```

This verifies [SHA256SUMS](SHA256SUMS), recounts the portable evidence, compares ledgers with v3.8.3, matches all 1,080 representations to the trace, recomputes balanced timing summaries and checks the paper tables. The [export record](headline/reproduction/portable-lineage.json) binds the [original measurement inventory](headline/reproduction/measurement-SHA256SUMS) to the [portable inventory](headline/HEADLINE-SHA256SUMS). The measured edition remains `slot-reuse` in the headline JSON and protocol. Its run ID is `a6cf4981-ede2-4730-8f65-c6450ee810f3`.

The [runtime pin](../../../scripts/pipelines/v3.8.4.env) identifies producer `ab4f342b4cdfb487e0c514adb47ce28f8f07c87b` and JAR SHA-256 `a7cb0b8d67cc860b8c7863dfeea8677bbf946df9355bedbc7dd1a0bb292dbc4d`. The publication revision adds evidence, the runner selection, checks and the manuscript. It retains the same Java, library, classified input and synthetic grid trees as the producer.

## Repeat the checks

The [serial runner](../../../documentation/README.md) defaults to the four natural and controlled stages. The paper includes the slot experiments and further diagnostic checks. The [recorded commands](headline/planned-commands.txt) and [supervisor](headline/reproduction/supervisor.py) document their configuration. Adapt storage and service locations to the host.

Set `JAR` to the verified release download and run the independent controls with Java 17 from the repository root.

```bash
set -eu
study=docs/experimental-results/v3.8.4
work=$(mktemp -d)
python3 -B "$study/replay_controls.py" --jar "$JAR" --output "$work/replay" --workers 6
cmp "$work/replay/comparison-reduction/oracle.tsv" "$study/comparison-reduction/oracle.tsv"
cmp "$work/replay/temporal-controls/outcomes.tsv" "$study/temporal-controls/outcomes.tsv"
cmp <(gzip -dc "$work/replay/reference-scalars/scores.tsv.gz") <(gzip -dc "$study/reference-scalars/scores.tsv.gz")
```

The compact archive includes the cross-version report and current ledgers. Repeating the comparison of unabridged outputs also requires both full runs, including their ranking indices. Set `BEFORE` and `AFTER` to their artifact directories containing `run-manifest.json`.

```bash
python3 -B "$study/compare_runs.py" "$BEFORE" "$AFTER" "$work/regression.json"
cmp "$work/regression.json" "$study/regression.json"
```
