# Native ranking replay for v3.8

The native study covers each incorrect submission and each eligible reference in its invariant pool. Both scalar distances come from the same measured ranking. The native driver prepares each selected predicate independently, keeping the companion predicate in its source file out of normalization. It checks both native programs against those scalar distances, the endpoint correspondence, source certificates and fixed choices. The student-to-oracle study and command-scoped equivalences have separate evidence in the [headline results](../headline).

## Verify the publication

From the repository root, run the following with Python 3.11.4 or later.

```sh
python3 -B scripts/predicate_rules/package_regressions.py --check
python3 -B docs/experimental-results/v3.8/native/verify.py
```

The first command verifies both regression studies. The second verifies the directed ranking replay alone. Both read the classified sources in the checkout. Neither starts a JVM. The [cohort manifest](cohort/manifest.json) records the complete assignment, exclusion count and shard sizes. The [summary](independent/summary.json) reports checked ordered witnesses by mode and the [reference summary](../reference-scalars/summary.json) reports both scalar distances over all unordered within-pool pairs.

For the ranking replay, each compact entry stores a reference ID, program mode, element count and SHA-256 of the ordered program checked in both arms. The verifier reconstructs the input and result bytes in original ordinal order and requires their hashes to match the registered shard receipts. For flat actions this verifies the commitment. A fresh JVM replay can recompute the underlying actions. For temporal blocks the separate release ZIP also contains the original diagnostic, owner tables and effect arrays. To rehash the JAR and verify the entire ZIP, put the two release assets in one directory and run the following.

```sh
python3 -B scripts/predicate_rules/package_regressions.py --check --assets "$ASSETS"
```

The expected files are `acgn-experiments.jar` and `acgn-v3.8-temporal-witnesses.zip`. The [temporal inventory](temporal-witnesses.json) gives the exact byte count, number of captures and ZIP digest. Each capture retains its original path `shard-NNNN/ORDINAL.json.gz`. The verifier checks its original hash, both metric identities, both scores, source-owner attestations and both ordered effect arrays.

## Replay a shard

A new execution requires JDK 17, the measured JAR and the checked-in library files. The driver and execution planner are the registered sources from this measurement. The planner reorders comparisons for caching while retaining the original ordinal of each input. The replay uses the shard's recorded heap ceiling. The following commands reconstruct the first plan, replay one comparison and replay the whole first shard.

```sh
replay=docs/experimental-results/v3.8/native/replay_shard.py
out=$(mktemp -d)
python3 -B "$replay" 0 "$out/plan" --plan-only
python3 -B "$replay" 0 "$out/single" --ordinal 0 \
  --jar "$ASSETS/acgn-experiments.jar" --witnesses "$ASSETS/acgn-v3.8-temporal-witnesses.zip"
python3 -B "$replay" 0 "$out/shard" \
  --jar "$ASSETS/acgn-experiments.jar" --witnesses "$ASSETS/acgn-v3.8-temporal-witnesses.zip"
```

Choose any zero-based shard index in the cohort manifest. Each invocation needs a fresh destination. An ordinal selects a single comparison after the helper verifies the complete original shard. If an independent JVM allocates different local occurrence numbers, a temporal replay requires a single reversible offset in the allowed fields of the program and both source-owner tables. The helper verifies both translations against the original commitments. This exception applies only to a fresh replay. The measured Fast and Certified programs must agree exactly.

## Import completed runs

The publication helper takes the directory containing the completed `headline/` and `native/` controls. The reference study defaults to its sibling with the suffix `-reference-scalars`. The publication checkout must contain the measured corpus and dependencies.

```sh
python3 -B scripts/predicate_rules/package_regressions.py "$STUDY_CONTROL" \
  --reference-run "$REFERENCE_CONTROL" --assets "$ASSETS"
```

The helper stages the portable evidence, checks both studies, verifies the JAR and every temporal witness, and imports the verified files. The asset directory must be outside the checkout and the study directories. A repeated import only accepts identical existing files.
