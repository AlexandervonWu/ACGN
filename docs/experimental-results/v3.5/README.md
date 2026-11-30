# CanDis v3.5 experiment evidence

The five-stage study used source `b35202f2d84f64f12f9bc03e1992265304151d40` and JAR SHA-256 `039197415999c9265a818c9311e72adf9b1bfd98881fe8f62c3588f4438341e8`. The natural input contained 66,080 classified Alloy4Fun files. The release uses canonical pipeline v42, Fast distance v46 and Certified repair distance v31. [Study receipt](headline/run-receipt.json) · [Commands](headline/planned-commands.txt) · [Integrated results](headlines.json) · [Measured-source CI](https://github.com/AlexandervonWu/ACGN/actions/runs/46413927490)

## Student and reference results

Of 66,080 student–oracle pairs, 4,482 had identical raw syntax trees. The measured cohort contained 19,212 correct and 42,386 incorrect pairs with different trees. Both implementations gave structural distance zero to 5,137 correct pairs. The original Slotted e-graph found 2,228. On the paired cohort, 61,598 of 61,598 ordered replays matched. [Paired results](headline/canonical-run.md) · [Seven-arm comparison](headline/seven-arm-run.md) · [Capability benchmark](headline/capability-run.md)

The reference comparison covered 132,032 pairs across 181 pools. The structural comparisons identified 19,271 zero-distance pairs. The reference ranking scored all 1,894,168 pairs for 42,386 incorrect submissions, with 0 score disagreements between engines. Compared with v3.4, 60 individual ranked scores changed. [Reference pools](headline/correct-pools.csv) · [Ranking report](headline/augmenter-run.md) · [Comparison with v3.4](headline/independent/ranking.json)

All 60 increases came from six underconstrained submissions for `classroom_rl/inv15`. Each acquired an additional tied nearest reference. Both engines retained the nested existential inside the implication because the enclosing bindings lacked the parsed source evidence required to lift it. An isolated control that restored the v3.4 nonemptiness test reproduced all 60 earlier scores and edit programs. The widening from Fast v45 / Certified v30 to v46 / v31 preserved every score and edit in this group. [Exact predicates, scores and programs](ranking-changes/README.md) · [Binding to the two published censuses](inputs/signed-ranking-census-binding.json)

## Native replay

The separate native census replayed 1,894,168 directed pairs on the measured JAR. It verified matching ordered edits on 1,894,168 pairs, including 1,867,495 flat action sequences and 26,673 temporal block-effect sequences. The historical set of 469 bidirectional paid witnesses produced 938 matches in 938 directions. [Census results](native/summary.json) · [Score bindings](native/score-binding.json) · [Historical controls](headline/paid-rank-witnesses.json)

Across releases, 1,893,912 program commitments were byte-identical. Source-bound reconstruction explained 196 differences in process-local occurrence numbers. The remaining differences comprise 60 changed flat edit programs. [Comparison counts](native/compare-v34/summary.json) · [Individual differences](native/compare-v34/differences.jsonl)

The cross-release recount can be reproduced using the public v3.4 and v3.5 archives. [Recount instructions](native/compare-v34/README.md)

The focused synthetic tests also exercise cases outside the natural ranking cohort. The b35202f2 source passes all 3,876 original and 384 wider binder comparisons, including the 44 previously disagreeing directions. A separate 720-comparison graph neighborhood retains 128 unchecked cases, including 60 score disagreements. [Wider regression output](focused/wider.txt) · [Counts by graph shape](focused/graph-neighborhood.json) · [Source patterns, guards and regression commands](https://github.com/AlexandervonWu/ACGN/blob/b35202f2d84f64f12f9bc03e1992265304151d40/docs/distance-parity-20261107/BINDER_MULTIPLICITY.md)

The seven-or-more-binder extension changed zero natural ranking scores relative to Fast v45 / Certified v30. All 4,280 flat references had at most six retained binders in each engine’s representation. The other 216 references spanned multiple phases. A separate audit directly rescored 6,871 comparisons and used the verified branch conditions to exclude the remaining 1,887,297. [Reference widths, direct scores and coverage by shard](binder-ranking/README.md)

## Slot typing

Each slot-typing arm attempted 540 synthetic predicates with a 300-second limit. Typed slots completed 530 and untyped slots completed 442. On the 442 jointly completed predicates, the ratios of untyped to typed median times were 23.13× for the engine and 4.88× end to end. [Synthetic measurements](headline/synthetic/summary.md) · [Matched natural experiment](headline/slot-typing-run.md)

## Reproduce and verify

The classified submissions come from Ana Jovanovic and Allison Sullivan’s study of Alloy4Fun models. All 66,080 files match the published `correct`, `under`, `over` and `both` directories across 17 exercises. Nuno Macedo, Alcino Cunha and Ana C. R. Paiva published the underlying Alloy4Fun datasets. [Classification paper](https://doi.org/10.1007/978-3-031-77382-2_18) · [Classified submissions at the measured revision](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification) · [Alloy4Fun dataset](https://doi.org/10.5281/zenodo.8123547) · [Dataset provenance](inputs/corpus-provenance.json) · [Upstream recount script](inputs/check_dataset_origin.py)

The five-stage run ID is `c98d6d3d-b818-4aea-80b7-d2b2732d77ac`. The synthetic grid run ID is `b8744567-6ad3-467a-866e-6272fbaf4c52` and the exhaustive native census run ID is `5f7c348f-ad40-4f9a-bf08-246ff798c783`. The five-stage and census directories contain the compact ledgers, input identities and verification programs for each experiment. [Five-stage signoff](headline/independent/result.json) · [Portable census check](native/portable-verification.json) · [Complete SHA-256 inventory](SHA256SUMS) · [CI receipts](ci/summary.json)

Run the joint verifier from the v3.5 repository root.

```sh
python3 -B docs/experimental-results/v3.5/verify.py --repo .
```

For the separately downloaded results archive, extract it and run its `verify.py --repo /path/to/ACGN` with the v3.5 checkout. To independently reconstruct the cross-release comparisons, also pass `--v34 /path/to/full-v3.4-results` pointing to the [archived v3.4 results directory](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4). The ordinary experiment runner, `scripts/run_experiments_serial.sh`, runs the four core stages. The paper and its editable sources are available with the [release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.5).
