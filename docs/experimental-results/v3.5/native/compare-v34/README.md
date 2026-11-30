# Replay the comparison with v3.4

Run the checker with Python 3.10 or newer. It reads both public native archives, the score and selector tables, and the temporal witnesses for changed commitments. It reconstructs all 1,894,168 ordered source/reference rows in both editions. For each reported occurrence-number translation, it checks both arms’ complete effect programs and both endpoints’ owner tables, then reconstructs each edition’s literal program hash from the other edition’s numbering.

From a CanDis Git checkout containing the historical commit, extract the three required paths. Each native chunk has its own hash in the historical native summary.

```sh
prior=$(mktemp -d)
rev=9551f35d0f011ef1ac2c6382eaf32574d1322ff8
old=docs/experimental-results/v3.4
git archive "$rev" "$old/independent/native" "$old/temporal-analysis/verified-temporal" "$old/ranking-scores.jsonl.gz" | tar -x -C "$prior"
```

From the **v3.5 native release directory**, run

```sh
python3 -B compare-v34/verify.py --v34 "$prior/$old"
```

The printed receipt includes the SHA-256 of `compare-v34/summary.json`, the count of comparisons in each category and the reconstructed input hashes. `withinRunCompactOutcomes` counts the v3.5 Fast/Certified replay outcomes. `counts` compares ordered commitments across editions. `verifiedOccurrenceTranslation` counts only pairs with a complete source-bound translation that reproduces both raw hashes. `differentTemporalCommitment` records differences without an applicable prior source-bound translation. `otherDifferenceExamples` gives the endpoints and scores of up to three changes beyond verified translations.

The checker pins these historical inputs under `docs/experimental-results/v3.4`. The offset and capture hashes also appear in the pinned temporal summary. [Historical release tree](https://github.com/AlexandervonWu/ACGN/tree/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4)

- `independent/native/summary.json` — `0ad52d05cea4b67861f93c8b977f01faf07225691219f5bbcee06a3f89417f8f`
- `independent/native/cohort-manifest.json` — `074fbe5573ccf33de100f85cc14a7d0f33c297271b933401ee061d066da99ff5`
- `ranking-scores.jsonl.gz` — `d2e711efc659f546ba48cf6343989a59adc2dd33ad739d8bc3177428b36dd229`
- `temporal-analysis/verified-temporal/summary.json` — `3f5d1d887b588c9633bab5d3e74d1a139e6f757727f9ec745b9dc02b59422de1`
- `temporal-analysis/verified-temporal/offsets.json` — `b2d3ae05e1ace8201d6b28169140fe9d78c1110adeea80ea6ed08fc722a85bca`
- `temporal-analysis/verified-temporal/fresh-cold-receipts.zip` — `6af4003169af7031911105f0c7d484b338746466788f01c1798663003eb90573`. [Public v3.4 temporal captures](https://raw.githubusercontent.com/AlexandervonWu/ACGN/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/temporal-analysis/verified-temporal/fresh-cold-receipts.zip)

The released recount records the measured revision, JAR, run ID, both archived input hashes and the checker hash. [Portable recount](portable-recount.json)

For the 60 changed scores, the second checker joins the three published diagnostic captures to the paired selectors, both editions’ public ranking leaves and ordered action hashes, and the signed v3.5 shard binding. Run it from the same directory with the accompanying v3.5 `ranking-changes` and `inputs` directories.

```sh
python3 -B compare-v34/verify_changed_rankings.py --v34 "$prior/$old" \
  --ranking-changes ../ranking-changes --binding ../inputs/signed-ranking-census-binding.json
```

The separate receipt records the SHA-256 of the signed binding that the checker inspected. [Changed score recount](changed-ranking-recount.json)
