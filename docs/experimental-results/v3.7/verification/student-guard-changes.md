# Student–oracle scores across the v3.7 guard revisions

## Initial guard at `28621cc2`

The first guarded v3.7 producer (`28621cc2`) retained **all 5,249** student–oracle zero distances from the prepatch producer (`68d6a515`). It also retained all **5,137** zeros from the published v3.6 comparison (`8361da8f`) and gained 112. Every zero occurred among the 19,212 AST-distinct correct submissions. All 42,386 incorrect submissions had positive distances in all three runs. There were no lost student–oracle zero matches to adjudicate.

The comparison joined all 61,598 eligible submissions by relative source path and required identical student and oracle predicate names, classification and raw AST distance. Both v3.7 Stage 1 ledgers recorded matched native operations and identical Fast and Certified distances on every row. The 4,482 submissions with identical predicate ASTs were excluded from every denominator. [v3.6 paired ledger](../../v3.6-preview/headline/paired-comparisons.jsonl.gz) · [Identity-based comparison code](../comparison-v3.6/compare.py)

From prepatch to the initial guard revision, 61,490 distances stayed the same. Of the 108 positive distances that changed, 106 increased and two decreased. Forty-one correct submissions increased. Among incorrect submissions, 65 increased and two decreased. The affected exercises were `coursesOld` (60), `socialMedia` (36), `coursesNew` (5), `productionLine_v1` (4), `trash_ltl` (2) and `cv_v1` (1). From v3.6 to the initial guard revision, 2,972 scores decreased, 1,130 increased and 57,496 stayed the same. [Comparison and reproduction](../reproduction.md)

### Temporal and callable cases at the initial guard revision

- The previously reported `trash_ltl/inv5` student with `eventually (f not in univ)` scored **5 → 4 → 4** across v3.6, prepatch v3.7 and the initial guard revision. The `inv17` correct pair that had exposed an observation-ordering failure scored **0 → 0 → 0** in the completed runs. [Mutable-universe case](mutable-univ.md) · [Observation-ordering case](temporal-diagnostic.json)
- Two other `trash_ltl` pairs changed. For `inv8`, the patched student form retains the existential domain `z:f.link` under `all f:File`. The previous form lifted `z` into a `File` prefix. The score changed from **24 to 30**. For `inv14`, the patched form quantifies over `Trash'` where the earlier form quantified over current `File` with a membership guard. The score changed from **15 to 22**. Both submissions are classified `BOTH`. [inv8 source](../../../../classified-data/trash_ltl/both/6MQ7bCjd8Xmvg3c6f_inv8.als) · [inv14 source](../../../../classified-data/trash_ltl/both/R5ePyZKg48xt7vYCE_inv14.als)
- A correct `coursesOld/inv13` submission scored **7 to 32** when the normalizer retained the quantified domain `s:c.grades.last`. The oracle kept its `Person` prefix in both runs. Another submission in the same exercise scored **18 to 13**. Its earlier student form was `true`; its intermediate form retains `max[Person.(c.grades)] in Grade` under the course quantifier. These are changes to the structural cost of positive-distance pairs. The standalone empty-argument and wider-argument controls have separate native counterexamples. [Correct inv13 source](../../../../classified-data/coursesOld/correct/5XxofwNEBpyCivAKL_inv13.als) · [Underconstrained inv13 source](../../../../classified-data/coursesOld/under/KNvwqk5LaFy5SFY9p_inv13.als) · [Open-argument controls](open-actuals.md)

## Projected-column support at `4c472e5b`

The projected-column producer's completed Stage 1 recorded **5,249 correct student–oracle zeros and no incorrect zeros**. Source-identity comparison with v3.6 preserved all 5,137 correct zeros, gained 112 and lost none. Comparisons with `68d6a515` and `28621cc2` each preserved all 5,249, with no gains or losses. All 42,386 incorrect submissions had positive distances in every revision. Fast and Certified agreed on all 61,598 eligible pairs in this stage, and each recorded a checked native-operation match.

Against `28621cc2`, 48 positive paired scores decreased and none increased. The decreases comprised 23 correct submissions (450 total distance units) and 25 incorrect submissions (360 units). The other 61,550 scores stayed the same. Among the cases above, the final scores were 24 for `trash_ltl/inv8`, 22 for `inv14`, 7 for the correct `coursesOld/inv13` example and 13 for the underconstrained example.

Stage 2 ranked the 42,386 incorrect submissions against their assigned reference pools. Of 1,894,168 aligned positive scores, 3,523 decreased and 128 increased from `28621cc2`. Their sum decreased by 58,787 units. The changes affected 401 submissions. The best score changed for 130, and the set of nearest references changed for 289. Fast and Certified agreed on every entry. All 469 historical paid-witness pairs retained their intermediate scores. [Direct reference-pair comparison](reference-guard-changes.md)

The projected-column run ID is `07ffdf65-df5f-44d5-bba0-9811cf0e309b`, at commit `4c472e5b4b7e58bc9a10dcf69fb8d039902598aa`. The Stage 1 paired-ledger SHA-256 is `af6f85b630acc67bed0b8511f4f6070bc21a2c1514e1fb9458b67bf8673db637`. The Stage 2 ranking index SHA-256 is `3ec916fb1e9e32f8cdb01da633008d69b70be6a34d107c4c120f14eff46c3026`. Both match the stage entries in the run manifest.

## Fresh run at `26fca8c6`

Run `bff13833-44ff-4f9e-882b-dd196400b838` reproduced the projected-column scores on all 61,598 student–oracle pairs and all 1,894,168 ranked comparisons. It also reproduced all 592,882 scores in the arm comparison. The 5,249 correct zeros include every v3.6 match, and all 42,386 incorrect cases retained positive scores. The full five-stage manifest SHA-256 is `cfc510951878f4a37919a5534f3cb8f858099869202b700ae2008595a8616ac4`. [Source-matched decisions](../replay-history/same-scores.json) · [Measured run receipt](../replay-headline/run-receipt.json)

## Ordered-repair run at `91d2e4dc`

The attested five-stage run `924ec356-e39a-478d-8393-5ab1934518eb` preserved all 61,598 paired decisions, all 1,894,168 ranked scores and all 592,882 individual arm scores relative to `26fca8c6`. It retained every previous correct zero and gave every incorrect submission a positive score. The synthetic grid retained each success or timeout across all 1,080 trials. Its full manifest SHA-256 is `e03b2acc81a7450b902dc9916acba99729702cf365f8aa4ad4bc0c773e01650b`. [Paired, ranking, arm and synthetic decisions](../comparison-replay/same-scores.json) · [Run receipt](../headline/run-receipt.json)
