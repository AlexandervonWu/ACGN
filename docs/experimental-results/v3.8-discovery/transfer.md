# Transfer of indexed laws across exercises and model directories

The replay evaluates all 18,778 corrected positive student–oracle pairs with
different sets of indexed laws and templates. It leaves the rest of the Fast
pipeline unchanged. Only Tier 4 varies.

Each exercise is a model directory and the left predicate name. The second
partition groups all exercises in the same model directory. Each pair is
scored once per partition. When scoring a fold, the matcher can use a theorem
key only if another fold has a seed for that key. A directed template has the
same restriction, applied independently. A reconstructed formula must still
pass the usual proof check. A template by itself never authorizes equality.

These tests measure sensitivity to the seed inventory. Rule design, earlier
tiers, proof development and the corrected labels used this corpus. Related
versions of the same teaching problem can occur in separate directories.
The results cover positives only and provide no estimate of accuracy on a
new problem. Choosing a different representative during normalization can
change later comparisons in either direction.

## Method

1. Reproduce the [candidate generator](../../../scripts/predicate_rules/indexed_alternatives.py)
   using the original audited ledger, theorem index and reclassification map.
   An instrumented temporary copy of [IndexedTemplates.java](../../../scripts/predicate_rules/IndexedTemplates.java)
   prints each seed's templates after running all the generator's checks.
   There are 3,340 seeds for 1,354 keys. Of these, 3,278 seeds yield
   substitutions for all 1,331 structural keys. The 62 remaining seeds
   refer to scoped-only proofs. They supply no structural templates.
2. Check the exact census of 2,812 directed templates. For each key and
   each template, record its sole donor fold if there is one. Items with
   multiple donor folds always have a donor outside the evaluated fold.
3. Compile two temporary overlays against the measured release JAR. One
   filters encoded templates before substitution. The other filters the
   central theorem lookup for both joint edges and single-root rewrites.
   [Transfer.java](Transfer.java) uses the measured pair reader and creates
   a fresh visitor forest for each pair. Neither a command match nor a
   reference-pool representative can supply a zero.
4. Compare the sets of zero-distance paths with the positive Tier 3 rows
   of `middle.tsv.gz`. Count retained, gained and lost matches separately.
   The summaries weight each pair equally.

## Evidence and replay

The compressed TSV files have no header. Each row of
`transfer-seeds.tsv.gz` contains the reclassified path, theorem key and
comma-separated zero-based row numbers in [IndexedPatterns.java](../../../src/is/fivefivefive/CanDis/augmentation/rules/IndexedPatterns.java).
An empty last field denotes a scoped-only seed. Each row of
`transfer-scores.tsv.gz` (exercise exclusion) and
`transfer-model-scores.tsv.gz` (model exclusion) contains the input path,
Fast distance and comma-separated theorem keys from the reported root
witnesses. A witness can occur on one side of a comparison with positive
distance. The witness lists do not assign credit for a match.

Use Python 3.10 or newer from the repository root. The first command
checks the seed membership, both score ledgers, fold boundaries and
their uncompressed hashes independently. The next two commands also
require the Tier 3 results and verify the tables and `transfer.json`.

```sh
D=docs/experimental-results/v3.8-discovery
python3 -B "$D/transfer.py" --check-ledgers
python3 -B "$D/tiers.py" --check
python3 -B "$D/transfer.py" --check
```

To regenerate the seed memberships and both score ledgers in temporary
storage and compare all records, use JDK 17, the pinned dependencies,
the corrected corpus and the measured release JAR. The JVM runs with six
active processors and a four GiB heap. Set `TMPDIR` to choose the storage
location.

```sh
python3 -B "$D/transfer.py" --replay /path/to/acgn-experiments.jar --check
```
