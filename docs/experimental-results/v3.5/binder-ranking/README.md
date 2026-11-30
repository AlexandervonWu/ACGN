# Did the v45 to v46 binder change affect natural ranking scores?

The audit found **0 changed natural comparisons** between Fast v45 / Certified v30 and Fast v46 / Certified v31 across all 1,894,168 enrolled directed comparisons in 181 Alloy4Fun pools. The three-way join with v3.4 found 60 changed pairs from v3.4 to v45, 60 from v3.4 to v46, and 0 individual arm scores that v46 restored to the v3.4 value.

**Coverage.** We prepared and source-hashed all 4,496 reference predicates. Each of the original, Fast comparison, and Certified projected views has 4,280 single-phase references with a maximum of six retained binders and 216 multi-phase references. The widening begins at seven binders. Of these, 0 could enter a changed scalar branch in at least one engine, covering 0 directed pairs. We ran both v45 scalar entry points on 6,871 natural comparisons. We retained the five completed shards (6,633 contiguous comparisons) when switching the supplemental full rescore to the audited reference filter. The direct total also includes 238 additional distinct comparisons selected for branch eligibility or calibration. The other 1,887,297 pairs have a reference outside both changed branches. The v46 comparison values came from the complete measured augmenter run. Re-scoring one pair per pool plus all 60 previously observed v3.4 score changes reproduced the same v46 scores on both arms. The receipts distinguish the measured and source-excluded populations.

**Sensitivity.** On the separate seven-binder synthetic control, v45 scores 4 in Fast and 10 in Certified. Both v46 scores are 2. The eligibility filter selects that input in both directions. The small uniform, small changed-range and multiphase controls keep their prior scores.

**Boundary.** Both production scalar entry points receive source-hashed, parser-prepared endpoints. Comparison membership follows the signed, positive incorrect-to-reference ranking cohort and its numeric reference IDs. See the separate native census for replay outcomes.

## Evidence

- `source-audit.md`, `source-index.json` and `scalar-source.diff` document every change on a scalar execution path, including the no-mixed-prefix case and certified projected widths.
- `reference-views.tsv` records the three prepared views of every original reference, including width, dependency-frame presence and per-engine candidate flags. `width-distribution.tsv` gives every observed single-phase width and exact multi-phase counts per view.
- `direct-observations.tsv.gz` stores all directly measured v45 pairs with both arm scores, original identities, v46 comparison scores and selection reason. `direct-inventory.json` retains the source-result shard hashes and original direct counts.
- `source-excluded-coverage.tsv` gives the exact candidate, directly scored and exclusively source-excluded counts per enrolled shard. `differences.tsv` lists every immediate numerical change and its v3.4 value.
- `v46-control-observations.tsv` stores the 241 independent current-edition scalar observations. `controls/` stores the synthetic Alloy source and both directions on each version.

## Repeat the checks

Use Python 3.10 or newer. Supply the published native directory containing the cohort manifest, source and reference catalogs, score binding and fresh ranking vectors. Supply the v3.4 and v3.5 compact ranking files from their respective editions. Run in this directory.

```sh
sha256sum -c SHA256SUMS
python3 -B report.py verify . "$V34_RANKING" "$V35_RANKING" "$CHECK" --native "$NATIVE" --dataset "$CLASSIFIED_DATA"
cmp verification.json "$CHECK/verification.json"
cmp differences.tsv "$CHECK/differences.tsv"
cmp source-excluded-coverage.tsv "$CHECK/source-excluded-coverage.tsv"
cmp width-distribution.tsv "$CHECK/width-distribution.tsv"
```

To check the production source audit from a Git clone containing both measured commits, create an empty directory as the destination and compare its output.

```sh
python3 index-source.py "$CHECKOUT" "$SOURCE_CHECK"
cmp source-index.json "$SOURCE_CHECK/source-index.json"
cmp scalar-source.diff "$SOURCE_CHECK/scalar-source.diff"
```

For an independent rescore on JDK 17, use the retained `lib/` JARs and both production JARs named in `enrollment.json`. The two production-build receipts bind the sources, dependency JARs and compiled artifacts. The recorded build used Ubuntu OpenJDK 17.0.21.1, `javac --release 17 -encoding UTF-8`, sorted source filenames, and `jar --date=2000-01-01T00:00:00Z` on the resulting class directory. Give the following command an empty work directory. It rebuilds the probe, recreates the controls and all 4,496 reference views, regenerates the direct comparison jobs from the published vectors, and recomputes both v45 scores on every directly measured pair.

```sh
python3 recompute.py "$NATIVE" "$CLASSIFIED_DATA" "$LIBS" "$V45_JAR" "$V46_JAR" "$EMPTY_WORK"
```
