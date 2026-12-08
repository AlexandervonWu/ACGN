# Ordered-repair preflight

CanDis `91d2e4dc79f6ea82de3e9b5cfaefbff2cf918c1d` changes which minimum-cost Fast repair is selected when a target contains a lexical local and multiple matrix-binder blocks. This preflight checks the selected programs on historical regressions and on comparisons affected by earlier saturation guards. The producer JAR has SHA-256 `44a7884de9c91af4f4fa8398f3c15e9b22be49c7ca8c8b772f945efcad9c776a`. Its Fast metric is `typed-fast-distance-v53-local-target-block-order`. The incident at shard 0305, ordinal 93 is exercised directly by the declaration regression and the separate 12,255-pair question control. [Incident and selected operations](../tied-declaration-programs.md) · [Full question control](../target-block-controls/README.md)

**All 17,073 distinct comparisons passed.** Fast and Certified reproduced the expected paid score and agreed on every ordered operation in 16,839 flat programs and 234 temporal block programs. Both engines checked source certificates, endpoint correspondence and fixed-choice replay. The 12,104-pair guard and score-change subgroup included 11,989 flat programs and 115 temporal programs. The archives retain the 39 additional measured ledgers and all 234 temporal source captures. [Verified totals](summary.json) · [Additional ordered programs](additional-observations.zip) · [Temporal source captures](temporal-observations.zip)

## Directed comparisons

The historical 5,634 selectors cover all 1,059 original shards. They include all 1,702 comparisons of shard 1017, three positions from each other shard, 169 binder-focused selections and 650 historical score changes. The new JAR and its predecessor `26fca8c6` checked all 5,634 native programs. All 5,465 flat ordered action sequences and all 169 temporal block sequences retained their earlier counts and SHA-256 commitments. Each source path, predicate role and original shard position is recoverable through the preceding preflight’s selection files. [Original selection and overlap counts](../replay-diagnostic/registration.json) · [Comparison of the two producers](historical-program-comparison.json)

The additional selection used all **1,894,168** directed, paid student-to-reference scores in each of five earlier ledgers. The verifier aligns source paths and reference IDs, checks the Fast and Certified scores and reconstructs the candidate enrollments.

- **6,098 pairs** changed between the prepatch producer `68d6a515` and projected-column producer `4c472e5b`. **3,651 pairs** changed between the initial guard producer `28621cc2` and `4c472e5b`. From prepatch to projected, 5,572 scores rose and 526 fell, with signed changes from −32 to +34. From the initial guard to projected, 128 rose and 3,523 fell, with changes from −37 to +8. The union contains **9,695 pairs**, each included in the preflight. These boundaries cover changes to open-argument and current-state membership evidence, quantified domains and the surviving columns of a relational join. [Guard and projected-column results](../student-guard-changes.md)
- **128,421 paid scores** changed from v3.6 to `4c472e5b`. The 93,866 decreases and 34,555 increases ranged from −54 to +34. They occupy **2,722 strata** defined by exercise, invariant, exact signed change and ten-point band of the resulting score. Each stratum contributes the pair with the smallest SHA-256 of the UTF-8 source path, a tab and the decimal reference ID. The verifier recomputes these choices from the full ledgers. [Selector and input digests](selection.json)
- These selections give **12,104 distinct pairs** across **546 shards**. Of these, **665** already have observations in the historical preflight. The remaining **11,439** were assigned to 39 additional execution lanes. Across both parts, the preflight covers **17,073 distinct directed comparisons**. Each additional selector retains its input position, original shard and ordinal, both predicates, source path, reference ID, expected score and reasons for selection. All support measurements carry zero official census enrollment. [Ordinal and predicate map](extended-selectors.jsonl.gz)

## Direct guard and declaration controls

Seven suites also ran directly from the same JAR. The set-rule suite checks 37 static and seven temporal pairs with both canonicalizers and the bounded Alloy oracle. The closure suite covers direction-sensitive composition, inverse and positive/reflexive closure. The join and projected-column suites exercise altered argument types, empty actuals, primed mutable carriers, static endpoints, opaque surviving columns and a ternary middle column after two joins. The ablation suite checks current and later universes, captured variables and callable actuals. The declaration suites check 26 ordered repair programs and the six earlier source pairs in both directions, including corruption of original-coordinate witnesses. [Source and output digests](guard-controls.json) · [Seven measured execution logs](guard-logs.zip)

## Verification and replay

After restoring the release bundle, run these commands from its repository root. Use a new output directory for each replay. The verifier needs Python 3.11 or later. Native replay uses Java 17, the eight pinned dependency JARs, the measured source catalog and the JAR named above.

```bash
bundle=docs/experimental-results/v3.7
check="$bundle/verification/ordered-repair-preflight/verify.py"
python3 -B "$check" preflight "$bundle" --repo "$PWD"
python3 -B "$check" verify "$bundle" --repo "$PWD"
python3 -B "$check" run "$bundle" "$PWD" "$candidate_jar" /tmp/candis-preflight-lane --lane extra-000
python3 -B "$check" run "$bundle" "$PWD" "$candidate_jar" /tmp/candis-preflight-guards --lane guards
```

The first command reconstructs the full selector union, validates each directed source against its original ordinal and compares both native score and operation commitments. It also opens each retained temporal capture and verifies that its ordered block effects reproduce both observed hashes. The second command additionally checks the same programs in the completed official census. The `run` command can select `diag-0` through `diag-5`, `extra-000` through `extra-038`, or `all`. A fresh temporal run with a different occurrence numbering must reconstruct each original digest through both source-owner tables. The producer-side `bind` command writes the census comparison and retains the precise capture pair needed to check any such numbering change.
