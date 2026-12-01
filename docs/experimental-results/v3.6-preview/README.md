# CanDis v3.6-preview

The preview aligns Fast and Certified edits for co-scoped binders, including declarations whose domains read earlier binders. Both engines matched on all 61,598 measured student–oracle traces and agreed on every one of 1,894,168 scalar ranking comparisons. [Verification report](verification.json) · [Run receipt](headline/run-receipt.json)

## Headline experiment

- **Student–oracle comparisons.** The runner processed 66,080 classified Alloy4Fun submissions and skipped 4,482 raw-AST-identical pairs. Both engines found structural distance zero on 5,137 of 19,212 correct pairs and positive distance on all 42,386 incorrect pairs. Every eligible pair had a matching ordered native replay. [Paired results](headline/canonical-run.md)
- **Canonical forms.** Across 181 invariant pools, both engines reduced **4,496 AST-distinct correct references to 1,816 structural canonical forms** (59.6% fewer). Each pool contains the oracle and correct student predicates. A form is a connected component under structural distance zero. There were 19,271 direct zero-distance pairs among 132,032 within-pool comparisons. The structural zeros include all 8,952 found by the slotted baseline and 10,319 additional pairs. Adding 1,234 verified fixed-command rule matches yielded 1,743 command-scoped components. [Per-pool counts](headline/correct-pools.csv) · [Per-exercise totals](headline/augmenter-run.md#correct-truth-pools)
- **Reference ranking.** Ranking scored the same 1,894,168 student-to-reference pairs in each engine. Against v3.5, 0 scores changed across 0 submissions. The minimum score changed for 0 submissions and the set of nearest references changed for 0. [Ranking report](headline/augmenter-run.md) · [Endpoint-by-endpoint comparison against v3.5](comparison-v3.5/ranking.json)
- **Ranking wall time.** Ranking 42,386 submissions with 16 workers took **4 min 42.983 s**, compared with 4 min 07.686 s in v3.5. The preview’s full augmenter, including parsing, pools, rewards and report writing, took 12 min 44.257 s. The timing receipt contains the exact log lines and timer boundary. [Ranking timings](ranking-timing.json)
- **Ablation and controlled capability.** On natural pairs, the canonical arm recognized 5,137 correct equivalences and the slotted e-graph arm recognized 2,228. On 5,500 positive examples generated from natural seeds, those arms recognized 5,500 and 5,500, respectively. All seven arms completed both studies. [Natural ablation](headline/seven-arm-run.md) · [Capability benchmark](headline/capability-run.md)
- **Slot typing.** On natural pairs the untyped and typed slotted arms found 2,228 and 2,228 correct equivalences, respectively. With a 300-second limit on each synthetic trial, typed slots completed 530 of 540 predicates and untyped slots completed 442. Across the 442 predicates both completed, the ratio of untyped to typed medians was 24.21× for engine time and 4.98× end to end. [Natural slot typing](headline/slot-typing-run.md) · [Synthetic observations](headline/synthetic/summary.md)

The v3.5 comparison also recorded 0 changed paired-result rows, 0 changed within-pool rows and 0 changed natural ablation rows. The preview reran 938 historical native ranking directions and 1,339 archived SAT/UNSAT command checks. The exhaustive native replay of all 1,894,168 ranked pairs was last measured for v3.5. [Changed rows](comparison-v3.5/summary.json) · [v3.5 native census](https://github.com/AlexandervonWu/ACGN/blob/v3.5/docs/experimental-results/v3.5/README.md#native-replay)

## Binder alignment and native replay

A declaration can read an earlier binder in its own scope. Reordering solely by multiplicity can therefore select different owners for the same occurrence. The repair aligns declarations using their source positions and dependencies, then charges matrix edits under the selected mapping. Insertions, deletions and references from a nested temporal phase retain their original owners. Predicate parameters keep their signature positions, including parameters unused by the body.

- On the 720 directed graph comparisons, v3.5 returned `UNCHECKABLE` on 128 and the engines disagreed on 60 scores. The preview returned `MATCHED` on all 720. All 592 v3.5 matches kept both engines’ scores and ordered edits. Against the intervening Fast v48 build, all 600 previous matches were preserved. A separate source check executed all 32 previously missing declaration paths.
- All 3,876 original synthetic comparisons, 384 wider comparisons and 1,725 focused natural directions retained their scores and ordered edits. The 938 historical directed witnesses reproduced the archived native replay ledger byte for byte.
- In an additional suite of 954 distinct directed source pairs, all 516 matches from the Fast v48 build kept both engines’ scores and ordered edits. The other 438 now match, including all 188 former score disagreements. The 1,094 temporal-import comparisons, 301 parameter comparisons and 1,480 additional synthetic comparisons also matched. The suites have overlapping inputs.

The Lean development treats the number of co-scoped declarations as a variable. For homogeneous `all` or `some` scopes it proves that projecting declarations and their domain guards together preserves the quantified formula. It also proves the ordering and edit accounting for finite mappings with gaps, the lower bound used for pruning, and how inherited reads follow their source binders. Equal fixed-map matrix costs are a hypothesis of the cross-selection theorem. Java uses a bounded search of up to 64 declarations per side and 100,000 visits on its paid-alignment path. These results establish agreement on the tested inputs and the stated properties of the Lean model. A proof of agreement for arbitrary Java executions remains open. [Scope projection](lean/docs/distance-parity-20261107/DependentCoScope.lean) · [Mapping selection](lean/docs/distance-parity-20261107/DependentCoScopeSelection.lean) · [Gaps](lean/docs/distance-parity-20261107/DependentCoScopeGaps.lean) · [Pruning](lean/docs/distance-parity-20261107/DependentCoScopePruning.lean) · [Inherited reads](lean/docs/distance-parity-20261107/DependentCoScopeImports.lean)

For example, the following enrolled pair changes four multiplicities and which binders supply two domains. In both directions v3.5 scored it 15 in Fast and 6 in Certified. The preview scores it 6 in both engines, with four units of declaration cost and two of matrix cost. Both native programs replay as `MATCHED`.

```alloy
sig A { r, s: set A }
sig B in A {}

pred leftExample {
  all b0: set (A), b1: set (B), b2: set (b1.r), b3: set (b0.s) |
    b3.s=b0 and some b0.r and some b1.r and some b2.r and some b3.r
}

pred rightExample {
  all a0: one (A), a1: one (B), a2: one (a0.r), a3: one (a1.s) |
    a3.s=a0 and some a0.r and some a1.r and some a2.r and some a3.r
}
```

[Graph comparisons](focused/neighborhood/comparison.json) · [Original 3,876 comparisons](focused/original/comparison.json) · [Wider holdouts](focused/supplement/release-evidence.json) · [Declaration-path check](focused/java/fast-declaration-paths.log)

## Reproduce and verify

On a Linux checkout of the preview tag, run the four core stages with the measured JAR using the command below. The portable reproduction guide covers the complete five-stage experiment, including the synthetic slot-typing grid. [Five-stage reproduction and independent verification](reproduction/README.md)

```sh
ACGN_PIPELINE=v3.6-preview ./scripts/run_experiments_serial.sh
```

The measured producer is `8361da8fe97a4efcc0d932bf553b43f8466f7a26`, with canonical pipeline v42, Fast v49 and Certified v33. The JAR SHA-256 is `4e02133f91e5ad398a3f4f2a411e5f514f3faaa8512325a39fc82492855c0fea`. The preview tag adds the experiment evidence, the runner pin and a correction to three regression drivers that call the binder-admission check by reflection. The published JAR rebuilds from the measured producer above. To verify the evidence from the repository root with Python 3.11 or later, run the following. [Machine-readable headline results](headline/five-stage-headlines.json) · [SHA-256 inventory](SHA256SUMS)

```sh
bundle=docs/experimental-results/v3.6-preview
python3 -B "$bundle/reproduction/preview-evidence.py" verify --bundle "$bundle" --git-roundtrip
```

The natural input is the classified corpus by Ana Jovanovic and Allison Sullivan, drawn from the Alloy4Fun dataset published by Nuno Macedo, Alcino Cunha and Ana C. R. Paiva. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification study](https://doi.org/10.1007/978-3-031-77382-2_18) · [Pinned classified dataset](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification)
