# Certified equivalence discovery in CanDis v3.8

These supplementary measurements accompany the [revised paper](../../../paper/README.md).
They use the [released engine](../../../scripts/pipelines/v3.8.env), corrected corpus
and enrolled paths of the [five-stage study](../v3.8/README.md). The new scripts
leave the original study and release artifacts unchanged. The discovery loop
produced both [reusable proofs](../../predicate-rules/generated/README.md)
and [counterexamples](../../predicate-rules/reclassification.md). The 21 Lean
refutations reject proposed extensions to arbitrary observation times. They
cover 60 of the 434 corrected files.

## Matched rule tiers

| Configuration | Matches among 18,778 correct | Gained | Lost | Matches among 42,820 incorrect |
| --- | ---: | ---: | ---: | ---: |
| Typed slotted baseline with binders and ACI | 2,228 | — | — | 0 |
| Production compositional normalizer including RexGen laws | 5,249 | 3,021 | 0 | 0 |
| Add nonindexed predicate laws | 15,626 | 10,377 | 0 | 0 |
| Add the indexed predicate library | 18,778 | 3,152 | 0 | 0 |

The [typed slot comparison](../v3.8/headline/natural-slot-typing.json)
establishes exact agreement on the **set** of zeros with the untyped Slotted
baseline. We use its untyped counterpart in the [per-file ledger](../v3.8/headline/ablation-distances.csv.gz)
only to identify those paths. The first transition changes the representation,
search and rule set. Its gain cannot be assigned solely to [RexGen](../../rexgen-relational-rewrites.md).

The [driver](RuleTiers.java) loads each enrolled pair through the measured
batch parser. Tier 2 calls `Canonical.prepareOriginal` on each side. Tier 3 uses
joint preparation with Escape, tuple classifiers, side rules and Ranked/More
families. A [temporary overlay](replay.sh) disables indexed proposals, their
proof lookup and indexed joint edges. Tier 4 runs in a separate JVM without
the overlay. The driver requires Fast and Certified scores to agree in
tiers 2–4. The full engine must also reproduce every archived paired score.
The [middle ledger](middle.tsv.gz) stores the path and the two middle scores
in that order, tab-separated without a header. The [analysis](tiers.py)
joins the ledgers by path, checks the cohort and counts both directions
of each [transition](tiers.json). No command-specific matches enter this analysis.

## Reuse and transfer

The [reuse analysis](reuse.py) counts a law once per model directory and
invariant name, combining the two individual root lists and the joint
list across all 61,598 pairs. We count a family once and each nonzero variant
relative to its reference. Aliases of the same indexed law share a key.
The [per-law data](reuse.csv) identify each exercise and the [summary](reuse.json)
separates student, oracle and joint uses. These are recorded witnesses.
Several can support the same equality.

| Unit | At least two exercises | At least two exercises on correct pairs | At least two directories | Median explicit premises |
| --- | ---: | ---: | ---: | ---: |
| 42 side rules | 20 | 15 | 20 | 1 |
| 58 families | 50 | 34 | 46 | 2 |
| 501 variants | 212 | 142 | 183 | 2 |
| 1,354 indexed laws | 179 | 121 | 128 | 4 |

The 11 side rules and 23 indexed laws restricted to commands remain in the
inventory. They cannot appear as structural witnesses. The [premise analysis](premises.py)
uses each registered Lean header, specializing the common side theorem to
each guard. The [inventory](premises.csv) and [histograms](premises.json)
distinguish original hypotheses from the three later width hypotheses.
Family and variant totals are alternative weightings. The number of binders
measures statement syntax. It does not bound proof or matching cost.

The [transfer replay](transfer.md) filters both indexed proof keys and
directed templates using their original examples. We keep Tier 3 fixed.
On the 18,778 positive pairs, withholding one exercise at a time adds
586 matches and loses one relative to Tier 3, reaching 16,211 (86.33%).
Withholding an entire model directory adds 540 and loses seven,
reaching 16,159 (86.05%). The [fold counts](transfer.json) include
[176 exercises](transfer-exercises.csv) with distinct positive pairs in
[17 directories](transfer-models.csv). The model comparison retains 16,158
exercise-level matches, gains one and loses 53. The tests isolate transfer
of the index. Development of the other tiers and label review used the
whole corpus. The 100% figure measures certified closure on this corpus.

All eight losses relative to Tier 3 have the same witness. The [control](losses.py)
repeats each affected comparison and disables just the indexed statement
beginning `78ec28d4` from the [Lean source](../../predicate-rules/generated/Statements00504.lean).
The [two traces per loss](losses.json) show that the oracle then selects
the fieldDomain family instead. Each score falls from five to zero.
The full index matches all eight. Representative selection explains why
adding valid laws need not monotonically increase coverage in a filtered run.

## Reproduction

From the repository root with Python 3.12, verify the recorded tables and ledgers.

```sh
D=docs/experimental-results/v3.8-discovery
for program in tiers reuse premises transfer; do
  python3 -B "$D/$program.py" --check || exit 1
done
python3 -B paper/tables/render_evaluation.py docs/experimental-results/v3.8/headline --check
```

For an independent source replay use JDK 17, the pinned libraries under
`lib/`, the corrected source files, and the [v3.8 experiment JAR](https://github.com/AlexandervonWu/ACGN/releases/download/v3.8/acgn-experiments.jar).
Set JAR to its path and TMPDIR to a scratch directory. The tier replay
uses two successive 16-worker JVMs with a 6 GiB heap each. The transfer
replay uses six workers and a 4 GiB heap. The last command needs the
Lean 4.36.0 toolchain under Elan.

```sh
bash "$D/replay.sh" "$JAR" --check
python3 -B "$D/transfer.py" --replay "$JAR" --check
python3 -B "$D/losses.py" "$JAR"
python3 -B scripts/predicate_rules/proofs.py
```

The [ranking and grouping replay](../v3.8/comparison-reduction/README.md)
checks the 383 independent digests, 285 zero components, 181 shared forms,
107,491 equal-score groups and 12,760 increased minima separately.
