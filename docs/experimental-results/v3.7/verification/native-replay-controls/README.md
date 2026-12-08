# Native replay controls for the declaration repair

The declaration-replay producer at `26fca8c6` checked all **286 directed paid comparisons**. Fast and Certified agreed on the expected distance, the ordered native actions and their SHA-256 for every row. All 280 action commitments that the projected-support producer could check were preserved. Six comparisons went from a declaration-witness refusal to a checked match. They retained the original scalar distance of 11. [Incident and declaration correspondence](../native-declaration-incident.md) · [Per-pair receipt](receipt.tsv)

The 169 targeted controls covered the two reported incidents, alternative references for the same student text, and related declaration patterns in graphs, socialMedia, trainStationNew and trash_fol. Selection used the grouped or nested binder shape, the number of variable names read textually and 25-point score bands. The 172 neighborhood controls include all 37 enrolled student comparisons with the affected reference and all references for the students at ordinals 81, 173 and 587. The two sets overlap on 55 rows. Their union spans 50 shards, 130 student files and 54 reference predicate locations. This is a targeted preflight. The full native census has its own registration and verifier. [Native census verification](../../native/verify_comparison.py)

## What was observed

The v3.6 column comes from its released checked shard rows. The source paths, predicate selectors and ordinals agree across these controls. Relative to v3.6, the repaired v3.7 score stayed equal on 240 pairs, fell on 34 and rose on 12. The ordered action commitment stayed identical on 238. The six declaration cases all appear in shard 1017 at ordinals 81, 173, 587, 679, 1139 and 1553. Each had score 12 and 19 actions in v3.6, with SHA-256 `e2f07dec290182fc884e44b373a1bdc96554d2b53244760ad1899a7b26a17372`. The repaired v3.7 gave each score 11 and 15 actions, with SHA-256 `64a73d49af236d7d562a1c8884076f29a0159a2b0c8483009102137e16585a07`. [Released v3.6 shard bindings](../../../v3.6/native/shard-bindings.json)

The interrupted v3.7 native run `2498db0f-81a0-4ab5-aafd-0202f85a62fc` had stored 125 of the 286 selected rows. Of these, 26 came from completed shards and 99 came from in-progress shard files. There were 123 checked matches and the two recorded refusals at ordinals 81 and 173. The old JAR replay reproduced all 125 outcomes and commitments. It provided the first observations for the other 161 controls, including four more refusals on the same reference. Within the 169 targeted controls, the repaired JAR preserved 166 commitments and recovered three, including ordinal 587. Within the 89 stored rows in that subset it preserved 87 and recovered two. [Exact stored lines](stored.jsonl.gz)

Each receipt row includes the shard and original zero-based ordinal, sample membership, both source filenames and byte hashes, both predicate selectors, the catalog reference ID, and the expected v3.7 score. `oldStored` distinguishes a completed shard, an in-progress shard, and a row first observed through reconstruction (`none`). `storedRowSha256` covers the original JSON line including its terminating LF. The compressed archive concatenates those lines in receipt order. `oldStatus` comes from rerunning the projected-support JAR. Its six blank action counts and digests correspond to `MISSING_DECLARATIONSLICE`. For all checked results the receipt gives one count and digest shared by both independently replayed arms. [Receipt and original files](receipt.tsv)

## Reproduction

Run the following from the release checkout root with Python 3.10 or later and JDK 17. The two JAR variables refer to the independently compiled experiment JARs for the following producer revisions. Build each with the documented source ordering, eight library digests and fixed JAR timestamp. The replay command checks the supplied JAR digest, the driver digest and all library and source bytes before running. [Reproducible build](../../reproduction.md#build-the-measured-jar) · [Native replay driver](../../../v3.5/native/reproduce/runner/ExhaustiveNativeReplay.java)

- Projected support, commit `4c472e5b4b7e58bc9a10dcf69fb8d039902598aa`, JAR SHA-256 `7ba80c7e05dd831b4ebaed0b6c57d0e3821bbe7f5da273499c996bafd3d04da8`.
- Declaration replay repair, commit `26fca8c6ce90f2090c7338e7acf9085431d1396c`, JAR SHA-256 `dc5fd5e904dbd22c151b6aab801c42d98e5504e3d65b87ac8686769f9583250b`.

```bash
control=docs/experimental-results/v3.7/verification/native-replay-controls
scratch=$(mktemp -d)
python3 -B "$control/verify.py" check
python3 -B "$control/verify.py" replay old "$PROJECTED_JAR" "$scratch/old"
python3 -B "$control/verify.py" replay new "$REPAIRED_JAR" "$scratch/new"
```

Each replay compiles the archived native driver and runs the 50 original shard selectors in one JVM with a 500 MiB maximum heap, one reported processor and a reference cache of ten entries. Its new output directory retains the generated plans, raw native receipts and worker log. The checker requires the expected scalar in both arms, equal action counts and hashes, and successful source, endpoint-correspondence and fixed-choice replay checks. The diagnostic timings do not enter the experiment's runtime measurements.

The receipt records the projected-support producer (`4c472e5b`) and the declaration-replay repair (`26fca8c6`). The **third producer** supplies the final census. The first command below authenticates its commit, JAR, native and headline run identifiers, completed native shard counts, and compact-results digest against the registration and completion receipts. It then compares all 286 source selectors, scalar scores, action counts and commitments with the declaration-replay observations. It lists any changed controls with both sets of values for source-level review. The second command checks raw JSONL rows against the fixed `26fca8c6` controls. [Verifier](verify.py)

```bash
python3 -B "$control/verify.py" compact docs/experimental-results/v3.7
python3 -B "$control/verify.py" official "$NATIVE_RESULTS"
```
