# CanDis v3.6

Fast and Certified produced matching scores and ordered native edits on all **1,894,168 of 1,894,168** eligible Alloy4Fun ranking comparisons. There were 0 uncheckable or nonmatching pairs and 0 differences from the published ranking scores. The official release uses the same measured JAR as v3.6-preview and adds a fresh exhaustive native replay. [Release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.6) · [Machine-readable results](release.json)

## Native replay

Each of 42,386 incorrect student predicates was compared with the eligible correct references in its own invariant pool. The pool products gave 1,894,189 directed comparisons. Excluding 21 AST-identical student–reference combinations left 1,894,168. Both engines recomputed every enrolled score and replayed their selected edits against the source endpoints. [Independent recount](native/verification.json) · [Five-stage reference ranking](../v3.6-preview/headline/augmenter-run.md)

- **1,867,495 flat pairs** had identical ordered action sequences.
- **26,673 temporal pairs** had identical ordered sequences of component and block effect. The comparator checks endpoint correspondence, source certificates and each engine’s replay under its selected choices.

Compared with v3.5, 1,893,972 pairs had byte-identical ordered program commitments. The source-bound comparison accounted for 196 pairs through a verified renaming of process-local occurrence IDs. It found 0 changed flat programs, 0 changed temporal programs and 0 changes in comparison mode. Both engines retained every ranking score, and every submission kept its set of nearest references. [Native comparison](native/verification.json) · [Every occurrence-ID translation](native/occurrence-translations.jsonl) · [Per-submission ranking comparison](../v3.6-preview/comparison-v3.5/ranking.json)

The native replay took **9 h 41 min 15 s** from the first worker launch to the producer completion record. The timing receipt also gives the preflight interval and the time spent checking the finished ledger. [Measured replay timing](native/timing.json)

The full census covers the enrolled student-to-reference direction. The focused synthetic suites exercise additional directions, including both orientations of dependent-binder edits. [Focused comparisons and scope of the Lean proofs](../v3.6-preview/README.md#binder-alignment-and-native-replay)

## Canonical forms

Across 181 invariant pools, **4,496 AST-distinct correct references yielded 1,816 structural canonical forms** (59.6% fewer). Both engines gave the same result. Within each pool, a structural form is a connected component under zero structural distance. Of the 132,032 reference pairs, 19,271 had direct distance zero. Adding 1,234 verified fixed-command matches gave 1,743 command-scoped components. [Per-pool counts](../v3.6-preview/headline/correct-pools.csv) · [Pool measurements](../v3.6-preview/headline/augmenter-run.md#correct-truth-pools)

## Five-stage experiment

- **Student–oracle pairs.** The study started with 66,080 classified Alloy4Fun submissions. All 61,598 pairs with different syntax trees matched on native replay. Of 19,212 correct pairs, 5,137 had zero structural distance. All 42,386 incorrect pairs had positive distance. [Paired results](../v3.6-preview/headline/canonical-run.md)
- **Ranking time.** The scalar ranking stage took 4 min 42.983 s with 16 workers, including the Fast, Certified, raw-AST and string rankings. The separate native census executes and verifies the selected edit programs for the same ranked pairs. [Timer boundaries and observations](../v3.6-preview/ranking-timing.json)
- **Ablation and capability.** On natural pairs the canonical arm recognized 5,137 correct equivalences and the slotted e-graph arm recognized 2,228. Both recognized all 5,500 controlled positives. All seven arms completed both studies. [Natural ablation](../v3.6-preview/headline/seven-arm-run.md) · [Controlled capability](../v3.6-preview/headline/capability-run.md)
- **Slot typing.** With a 300-second cap, the typed arm completed 530 of 540 synthetic predicates and the untyped arm completed 442. On the 442 both completed, the untyped-to-typed ratio of medians was 24.21× for engine time and 4.98× end to end. [Synthetic observations](../v3.6-preview/headline/synthetic/summary.md) · [Natural slot typing](../v3.6-preview/headline/slot-typing-run.md)

## Reproduce and verify

The measured producer is `8361da8fe97a4efcc0d932bf553b43f8466f7a26`, with canonical pipeline v42, Fast v49 and Certified v33. The experiment JAR SHA-256 is `4e02133f91e5ad398a3f4f2a411e5f514f3faaa8512325a39fc82492855c0fea`. The five-stage run ID is `533bfce3-0609-4236-8ebf-f3937a1a6b0b`. The later native census ID is `d9996a71-0f68-4af0-96e2-810795b67692`. The preview directory preserves the five-stage evidence as it was published. [Measured source](https://github.com/AlexandervonWu/ACGN/tree/8361da8fe97a4efcc0d932bf553b43f8466f7a26) · [Byte-for-byte JAR rebuild](build-verification.json) · [Five-stage receipt](../v3.6-preview/headline/run-receipt.json) · [Official release inventory](SHA256SUMS)

From a full checkout of the v3.6 tag, run the joint verifier with Python 3.11 or later. The verifier reconstructs the census from stored evidence, checks it against the scalar ledger and v3.5, and checks the release summary and README. Pass `--jar /path/to/acgn-experiments.jar` to verify a downloaded JAR as well.

```sh
python3 -B docs/experimental-results/v3.6/verify.py --repo .
```

The separate `acgn-v3.6-temporal-witnesses.zip` asset holds all 26,673 original temporal captures. To reconstruct both engines’ complete ordered block-effect sequences, add `--temporal-witnesses /path/to/acgn-v3.6-temporal-witnesses.zip` to the verification command. [Witness archive checksum](native/temporal-witnesses.json) · [Independent capture verification](native/temporal-verification.json)

The downloadable results archive contains sibling `v3.6` and `v3.6-preview` directories. Run the extracted `v3.6/verify.py --repo /path/to/ACGN` against a checkout at the release tag. For a fresh computation, use the measured default runner for the four core stages and the reproduction instructions for the synthetic grid and the separate exhaustive native census. [Five-stage reproduction](../v3.6-preview/reproduction/README.md) · [Native reproduction](native/reproduce/README.md)

The dataset comprises 17 exercises from the corpus classified by Ana Jovanovic and Allison Sullivan, based on Alloy4Fun data published by Nuno Macedo, Alcino Cunha and Ana C. R. Paiva. [Original dataset](https://doi.org/10.5281/zenodo.8123547) · [Classification study](https://doi.org/10.1007/978-3-031-77382-2_18) · [Pinned classified submissions](https://github.com/NoviceAlloyModels/NoviceAlloyStudy/tree/7ee0846bffdce3e46baf5ed79a4d964071805890/SubmissionsByClassification)
