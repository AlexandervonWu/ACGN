# Replaying temporal formulas in static models

The semantic run reported 17 warnings about reducing a temporal formula to a static formula. We selected the 17 measured correct submissions with temporal operators and no mutable declarations. Individual replays reproduced one warning on each original check. Sixteen use `always` and one uses `eventually`. Their operands have the same truth value at every state.

We also used the producer's `CapabilitySoundnessCheck.prepareCommand` to expose temporal mode by conjoining `after true` to the checked formula. This preserves its meaning on infinite traces and keeps the predicates, signatures and scopes unchanged. All 17 original checks and all 17 temporal checks returned UNSAT. The temporal bounds were one to ten steps. This supplemental check does not change any measured run output.

Reproduce from the release root with JDK 17, the measured JAR in `$ASSETS` and the ordered dependencies from the [reproduction guide](../reproduction.md).

```bash
set -euo pipefail
controls=docs/experimental-results/v3.8/temporal-controls
jars=(lib/{AlloyASG-Release,slf4j-simple-2.0.20,commons-cli-1.11.0,json-java,slf4j-api-2.0.20,AlloyParser,AlloyASG,alloy}.jar)
cp_arg="$ASSETS/acgn-experiments.jar:$(IFS=:; echo "${jars[*]}")"
work=$(mktemp -d)
javac --release 17 -proc:none -cp "$cp_arg" -d "$work" "$controls/CheckStaticTemporal.java"
java -Xmx384m -Dorg.slf4j.simpleLogger.defaultLogLevel=warn -cp "$work:$cp_arg" \
    is.fivefivefive.CanDis.CheckStaticTemporal "$controls/paths.txt" > "$work/outcomes.tsv"
cmp "$controls/outcomes.tsv" "$work/outcomes.tsv"
```
