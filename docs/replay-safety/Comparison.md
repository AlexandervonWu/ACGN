# Comparing the v3.8 repairs

The two datasets answer different questions. The original study has matched student and oracle pairs, eligible references and rankings. The additional dataset tests whether each predicate survives preparation, printing and replay against its own source. It also supports native comparisons for eligible pairs. The studies use different units and overlap in source content.

## Original study cohort

The baseline is the published v3.8 study. The comparison used its original inputs, references and command bounds. The first ten repairs changed preparation or emission and restored certified scoring for two students. The subsequent call-rendering fix was checked separately on both preparation modes. The source replay fallback runs outside all of these producers.

Each run examined 66,080 files and excluded the same 4,482 raw-equal inputs from scoring. Both engines agreed on all 61,598 scored pairs. The numbers in the last column count pairs with a changed measurement.

| Paired measurement | v3.8 | After ten repairs | Changed pairs |
|---|---:|---:|---:|
| Structural classes across both roles | 17,041 | 17,067 | 1,653 with at least one changed key |
| Mean structural distance | 10.700201 | 10.780934 | 1,053 |
| Mean distance under the original command | 10.636173 | 10.710380 | 944 |
| Structural zeros | 18,778 | 18,778 | 0 |
| Additional command-only zeros | 303 | 303 | 0 |

Structural distance increased for 880 pairs and decreased for 173. Another 600 pairs changed a structural key at a fixed distance. Of the 2,240 pairs with a changed displayed intermediate representation, 587 retained both structural keys. A text change by itself does not establish a change of canonical form.

Rankings used independently prepared endpoints, 42,820 queries and 4,323 references in 181 pools. Excluding 21 raw matches left 1,849,678 eligible directed comparisons. Exactly 20,186 scores changed across 1,334 queries. The minimum changed for 1,158 queries, the tie-aware order changed for 510 and the set of nearest references changed for 318. In 126 of those 318 cases the new nearest set shared no member with the previous one. No eligible incorrect query acquired a zero. Five of the 124,207 unordered reference distances decreased. All 96,273 reference zeros remained zeros.

These scores and the ordered native replay have separate coverage. The first exhaustive native run, before the local-domain repair, had ten errors among 1,849,678 directed comparisons. They came from two students and five references each. The repair recovered all ten. The targeted follow-up matched all 26,428 comparisons involving the affected domain patterns. The complete ranking scores were recomputed after that repair. The later printer change preserved the paired keys and distances and cleared the remaining source replay failures in both preparation modes. See the [source replay counts](README.md#full-v38-source-replay-after-the-call-rendering-repair). The ranking experiment was not repeated for the printer or the checker.

The [native guard audit](NativeDomainGuards.md) covered the full original inventory for reachability. The 12 affected pairs and their 333 ranking comparisons retained their scores. No reference reached either new guard operation. For the subsequent printer changes, screening the complete display ledger left 1,262 files to regenerate. All 5,048 predicate renderings across both modes retained their exact text, formal bindings and digests and reparsed successfully. The previous checks therefore still apply to those queries.

## Additional-data comparison method

The inventory contains 74,319 paths with 42,697 distinct content hashes. Of those paths, 59,832 have a byte-identical counterpart in the original corpus. To protect resolution of local imports, a duplicate reused a representative only if the content contained no literal `open`. This gave 48,762 independent file executions. Counts by path retain the multiplicity of identical copies. Declaration comparisons use the same source bytes, file, predicate position, name and arity. Whole-predicate rewrites are checked separately when admitted. Large generated run-only files use independent preparation without collecting witness bundles.

The [checker](SourceReplay.md) compares the source predicate with the candidate in its own satisfiable context. A pass is a bounded UNSAT result for their difference. A counterexample, a vacuous context and an uncheckable input have distinct outcomes. Report retained prior passes separately from previously unresolved or newly admitted declarations. A new body check on an earlier timeout increases coverage even if the original run gave no answer for comparison. Inspect any new counterexample separately. A strict native replay match tests ordered operation agreement between engines and has a different denominator.

## Additional-data native comparisons

The pair-bearing subset comprises 65,842 paths, represented by 42,758 executions and 60,336 executed pairs. Counting duplicate paths gives 94,385 pairs. The same pair identities and command scopes were used in both versions.

| Native result | v3.8 | With repairs |
|---|---:|---:|
| Matched ordered replay | 94,382 | 94,385 |
| Invalid replay receipt | 1 | 0 |
| Refused during certification | 2 | 0 |
| Fast and Certified scores agree | 94,383 / 94,383 | 94,385 / 94,385 |

All 94,382 prior matches were preserved. The final run agreed on every ordered replay and distance component. One synthetic guard had lost the first column of a binary variable. Its corrected comparison scores 10. In two copies of a temporal model, sorting an intersection after the proof snapshot moved a JOIN inside a repeated local guard. Both comparisons now have certified scores of 69, equal to their previous Fast scores. The [producer repair and tests](NativeDomainGuards.md) leave verifier requirements unchanged. Relative to the immediately preceding repair build, no previously available pair key, score or fixed-command decision changed.

Compared with stock v3.8, at least one joint key changed on 4,023 pairs and the distance changed on 968. All 51,552 zero scores and all 42,833 nonzero Fast scores retained their zero or nonzero status. Among 97,611 fixed-command checks, 874 previously available distances changed and two previously absent results became available. All existing equivalence decisions and all scopes were preserved. All 13,667 native UNSAT results were retained. These differences measure the complete repair set relative to v3.8. The source replay fallback cannot affect native scoring.

## Rebuild the experiment JAR

The v3.8.1 Java build used OpenJDK 17.0.21.1 on Linux. The release JAR contains the compiled checkout under `src`. Compared with the build used for the first eleven repairs, 1,696 class files were identical. Nine changed class files belong to `NormalForm` and `CanonicalBacktranslator`, including their nested classes. Four regression programs were added. The command-line checker compiles separately. To reproduce the JAR, run the following from a clean checkout with the [pinned libraries](../../lib/README.md). Different JDKs can produce different bytes.

```bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/classes"
find src -name '*.java' -type f | LC_ALL=C sort > "$tmp/sources"
cp=lib/AlloyASG-Release.jar:lib/slf4j-simple-2.0.20.jar:lib/commons-cli-1.11.0.jar:lib/json-java.jar
cp=$cp:lib/slf4j-api-2.0.20.jar:lib/AlloyParser.jar:lib/AlloyASG.jar:lib/alloy.jar
javac -proc:none --release 17 -encoding UTF-8 -cp "$cp" -d "$tmp/classes" @"$tmp/sources"
jar --create --file "$tmp/acgn-experiments.jar" --date=2000-01-01T00:00:00Z -C "$tmp/classes" .
sha256sum "$tmp/acgn-experiments.jar"
./scripts/check_replay_safety.sh "$tmp/classes"
```

Expected SHA-256 with the release toolchain is `6ecbb2d68ecfb4eb9406a5a95b1cc8d43ee8ffecabda736cc312b3787a2117ad`.
