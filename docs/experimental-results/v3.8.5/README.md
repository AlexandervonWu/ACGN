# CanDis v3.8.5 five-stage experiment

The [headline run](headline/run-receipt.json) used the same 66,080 classified Alloy4Fun files as [v3.8.4](../v3.8.4/README.md). The [paper](../../../paper/README.md) reports the new results. The [construction study](../../performance/GraphConstruction.md) connects the Lean invariants to the implementation and the matched timing controls.

## What changed

The engine now writes formula keys into one buffer, forwards single-substitution matches and shares immutable arity policies. The graph avoids constructing discarded reflexivity witnesses and reuses immutable endpoints from a successful equation check. Every scan still checks the current proof.

| Single full run | v3.8.4 | v3.8.5 |
| --- | ---: | ---: |
| Paired stage, s | 868.728 | 756.253 |
| Ranking and rewards including admission, s | 621.297 | 567.152 |
| Ranking JVM, s | 526.646 | 472.931 |
| Natural Fast JVM, s | 44.25 | 38.64 |
| Natural Certified JVM, s | 253.12 | 180.62 |
| Natural untyped Slotted JVM, s | 19.55 | 19.69 |
| Natural typed Slotted JVM, s | 19.09 | 19.15 |
| Synthetic slot stage, s | 86.184 | 86.180 |
| Typed / untyped completions out of 540 each | 540 / 540 | 540 / 540 |
| Manifest creation to start of finalization, s | 2,261.177 | 2,000.248 |

The [measured interval](load.json) fell by 260.929 s (11.54%). Both studies waited for at least 15 GiB of available memory for 90 consecutive seconds before launching [one 12 GiB ranking JVM](headline/ranking-schedule.json). The JVM row uses the recorded stage start and end inside the schedule. Natural experiments used Java 17, 16 workers, a 6 GiB general heap and seed 55520260811. The grid used eight 768 MiB workers, a 300 s deadline per trial and seed 20261107.

Other host work differed between the two full runs. In [separate paired trials](../../performance/GraphConstruction.md#matched-ranking-result), both binaries ran in each order on the same physical corpus, with setup, waiting and output checks excluded. Across four pairs per task, elapsed time fell 12.01% for Fast, 28.55% for Certified and 8.91% for ranking. Separate [Slotted controls](../../performance/GraphConstruction.md#secondary-performance-checks) found no repeatable increase in either natural slot arm.

## Regression results

* After 4,482 identical AST exclusions, all [61,598 native replays](headline/paired-native-replays.csv.gz) matched. The same 18,778 correct pairs received zero and all 42,820 incorrect pairs received positive scores. The structural distances sum to 664,083. Among the positive cases, 303 command-scoped zeros have positive structural distances. The [historical controls](headline/historical-native-controls.json) retain 105 SAT and 1,234 UNSAT outcomes.
* The [raw comparison](regression.json) found no changed values in the paired ledgers, all seven natural and seven capability arms, or the two slot arms. In the typed slot arm, 6,415 JSON fields had reordered map keys with identical counts. All 1,080 completed synthetic trials retained their representation digests and graph statistics. All 540 source–companion comparisons agreed within their arm.
* The [reference catalog](headline/inputs/references.jsonl.gz) contains 4,323 entries in 181 pools. All [1,849,678 ordered scores](headline/ranking-scores.jsonl.gz), assignments, ties and reward records agree with v3.8.4. The nearest scores sum to 607,091. An [independent replay](reference-scalars/summary.json) checked 124,207 reference pairs, 4,142 oracle links and [17 temporal controls](temporal-controls/outcomes.tsv). The [reuse calculation](comparison-reduction/summary.json) checks score preservation under grouping.
* The bounded checker covered 18,778 natural claims and 29 controlled examples. Each of the seven arms rejected the four negative probes. The v3.8.5 run covers native witnesses for the paired cohort and scores for every ranked comparison. Separate [exhaustive ranked witness replay](../v3.8/README.md) and [tier and transfer experiments](../v3.8-discovery/README.md) use v3.8. The bounded checks and Lean invariants have narrower scope than end-to-end certification.

The native-replay, ranking-score and reference-form ledgers match the previous release byte for byte after decompression. Some JSON objects in the paired comparison and correct-pool decision ledgers have a different key order. The verifier compares those rows in sequence with every field and array preserved.

## Verify the published data

Use Python 3.12 and GNU coreutils from the full v3.8.5 checkout.

```bash
bash scripts/verify_v385_release.sh
```

This verifies [SHA256SUMS](SHA256SUMS), recounts the portable evidence, compares ledgers with v3.8.4, matches all 1,080 representations to the trace, recomputes balanced timing summaries and checks the paper tables. The [export record](headline/reproduction/portable-lineage.json) binds the [original measurement inventory](headline/reproduction/measurement-SHA256SUMS) to the [portable inventory](headline/HEADLINE-SHA256SUMS). The measured edition remains `graph-build` in the headline JSON and protocol. Its run ID is `39442537-ba6a-4d8b-b959-59d38dee3c42`.

The [runtime pin](../../../scripts/pipelines/v3.8.5.env) identifies producer `0b6e624fe70fe6300d2d6dec65a414403db85073` and JAR SHA-256 `a2a50755c49c503a80dfc9f06ef81c576fd8a922090533440abf8dfd11c0baaa`. The publication revision adds evidence, the runner selection, checks and the manuscript. It retains the same Java, library, classified input and synthetic grid trees as the producer.

## Repeat the checks

The [serial runner](../../../documentation/README.md) defaults to the four natural and controlled stages. The paper includes the slot experiments and further diagnostic checks. The [recorded commands](headline/planned-commands.txt) and [supervisor](headline/reproduction/supervisor.py) document their configuration. Adapt storage and service locations to the host.

Set `JAR` to the verified release download and run the independent controls with Java 17 from the repository root.

```bash
set -eu
study=docs/experimental-results/v3.8.5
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
