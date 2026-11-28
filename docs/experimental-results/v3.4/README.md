# CanDis v3.4 full-corpus and synthetic results

The five-stage run measured 66,080 Alloy4Fun source files at commit `9fadcfbc974813d947cd1a4991b407d6d638116e`. It ran the paired benchmark, full reference ranking, natural ablation, controlled capabilities and slot typing. The slot-typing study includes a fresh synthetic grid and the matched natural ablation. [Paper](paper-v3.4.pdf) · [Editable sources](../../../paper/) · [Measured configuration](run-receipt.json)

## Natural and controlled results

- Both rewrite paths assigned distance zero to **5,137 of 19,212 correct distinct-AST student–oracle comparisons**. All 2,228 original Slotted zeros were retained and 2,909 more correct pairs reached zero. All 42,386 incorrect comparisons had positive distance. All 61,598 eligible paired native replays matched. The corpus also contains 4,482 AST-identical files.
- The 4,496 correct references form 181 invariant pools and give 132,032 within-pool comparisons. There were 19,271 direct structural zeros, including all 8,952 original Slotted zeros. The zero-edge graph has 1,816 connected components. Adding verified command-specific edges yields 1,743 components. For example, the two classroom predicates have structural distance seven in each arm, and their original command admits no counterexample to equivalence. [Source predicates and command](classroom-example.json)
- Fixed commands recognized another 259 correct student–oracle pairs at positive structural distance.
- Across 1,894,168 ranked comparison scores, both paths agreed on each scalar. For an incorrect submission, the mean nearest-reference distance was 12.267 raw-AST edits and 11.478 rewrite edits. At an inclusive radius of ten, the corresponding counts were 23,087 and 25,036. [Coverage figure](repair-coverage.pdf) · [Counts for all plotted radii](repair-coverage.csv)
- Both paths recognized all 5,500 controlled transformations. Bounded Alloy checks tested 5,137 distinct natural zero claims under their original commands. All seven arms rejected the 4 negative probes. [Capability results](capability.json) · [Natural ablation](seven-arm-run.md)

Compared with the tagged v3.3 measurements, the current run retained all 4,499 correct student–oracle structural zeros and all 12,194 direct reference zeros. It recognized 638 and 7,077 additional pairs in the two cohorts. All seven direct reference zeros lost between v3.1 and v3.3 returned. [The seven source pairs](../v3.3/changed-v31-pool-zeros.json)

Against the later historical-retention run, the respective gains were 0 and 0, with zero losses in both cohorts. [Additional source pairs since v3.3](v3.3-additional-direct-zeros.jsonl.gz) · [Historical-retention measurements](../historical-retention/README.md)

## Synthetic slot typing

The grid used 270 source pairs, 540 predicates and 1,080 trials across 54 combinations of binding count and type count. Each arm received 300 seconds per predicate. Typed slots completed **530/540**, with 10 timeouts. Untyped slots completed **442/540**, with 98 timeouts. The 442 predicates that completed in both arms gave a 25.57× untyped-to-typed engine-time ratio and a 4.89× end-to-end ratio, each computed from the two medians. The speed surfaces include only the 44 complete matched cells. [Complete synthetic ledger](synthetic/trials.jsonl.gz) · [Grid counts and timings](synthetic/plots/cells.csv) · [Timing summary](synthetic/summary.json)

## Native replay, historical checks and provenance

The v3.4 gate replayed 469 previously divergent ranking pairs in both directions (938 native comparisons). The separate v3.4 native supplement checked all 1,894,168 freshly ranked pairs on the same build. The arms agreed on 1,867,495 ordered action sequences and 26,673 ordered temporal block-effect sequences. [Fresh all-ranking native evidence](independent/native/README.md) The earlier exhaustive study at `177500afd23b74d3d3695b9c38fb6ad0c0709838` checked all 1,894,168 native ranking programs from frozen normalized inputs after repairing 386 equal-score witness disagreements. [Current regression checks](paid-rank-witnesses.json) · [Archived exhaustive native replay](../exhaustive-ranking-replay/README.md)

The natural run ID is `b9346c8a-e9f1-49b6-a752-4cf87d686533`. The synthetic run ID is `1ded0756-4e92-4245-8560-8df6b23e7d88`. [All headline measurements](headlines.json) · [Full raw-manifest inventory](run-manifest.json.gz) · [SHA-256 checksums](SHA256SUMS)

Comparing v3.4 with the earlier repaired native census at `177500af`, 1,893,972 of 1,894,168 source-matched pairs had identical ordered program commitments and 196 differed. [Ordinal comparison](independent/native-comparison/summary.json) · [All changed source pairs](independent/native-comparison/differences.csv)

For all 196 changed pairs, the checker reconstructed both recorded hashes by restoring the process-local labels of verified variable occurrences. The ordered edits and temporal block effects agreed after accounting for those labels. [Exact temporal preimages](temporal-analysis/verified-temporal/README.md)

An earlier v3.4 attempt stopped in the reward worker during the paired benchmark. The release uses only the subsequent completed run. [Stopped attempt 1](stopped-attempts/a0a44ec5-a11f-478c-be66-367370e56ff4/partial-summary.json)

The stopped ledger contains 69 complete paired rows, including one reward error. Fresh solver translations in the repaired build use independent Pardinus state. [Original exception, repair and replay](solver-concurrency/README.md)

## Verify

From the release checkout run `python3 -B docs/experimental-results/v3.4/verify.py --repo .`. The verifier recounts source pairs, scoped controls, rank scores, historical paid witnesses and all synthetic trials from the compact ledgers. It also runs the independent native-program census and the preserved solver-incident check. The original five-stage commands and per-stage source manifests are retained alongside the report. [Commands](planned-commands.txt) · [Reproduction sources](reproduction/)
