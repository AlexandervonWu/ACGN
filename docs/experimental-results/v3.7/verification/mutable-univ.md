# Mutable-universe membership before and after the guard repair

On pre-repair producer `68d6a515`, the five structural ablation comparators assigned distance zero to `A' in univ` and `no none` when `A` is a mutable top-level signature. Fast and Certified each assigned distance 4. JavaEgglog and Slotted normalized both predicates to `PREDICATE(CONST(true))`. The same baseline branch folded negative membership to false. [Minimal Alloy fixture](mutable-univ.als) · [Baseline membership dispatch](../../../../src/is/fivefivefive/CanDis/core/egraph/AlloyRewriteSystem.java#L283) · [Per-arm observations](mutable-univ-results.txt)

SAT4J found a counterexample to `check same for 3 but 1..3 steps`. In the recorded trace, `A={A$0}` in state 0 and `A={A$1,A$2}` in state 1. State 1 loops. At state 0 the new atoms belong to `A'` and are absent from the current universe. The positive production distances preserve this distinction. The baseline zero therefore cannot be used as a global Alloy equivalence. [Native command, states and distances](mutable-univ-results.txt)

The four cardinality tests on `none` give their expected constants in all seven arms. `no none` and `lone none` evaluate to true, and `some none` and `one none` evaluate to false. SAT4J returned UNSAT for counterexamples to all four equivalences at the same bounds. The shared ablation rules simplify union and intersection with `none`. They retain `A'+univ` and `A'&univ`. For `A'+univ=univ` versus true, all seven distances were 6. For `A'&univ=A'` versus true, all seven were 7. SAT4J returned SAT for both checks. [Baseline constant and lattice branches](../../../../src/is/fivefivefive/CanDis/core/egraph/AlloyRewriteSystem.java#L256) · [Captured normal forms](mutable-univ-results.txt)

## Repaired rule

All seven arms assign distance 4 to `A' in univ` versus true on the corrected producer. A module-wide fixed universe permits this containment across states. Otherwise the normalizer needs evidence that the actual unary relation lies in the universe of the observing state. The same premise applies to negative membership. The regression suite exercises open arguments, opaque calls, shadowed variables and genuine current-state quantifier bounds. [Repaired output](mutable-univ-repaired.txt) · [Seven-arm checks](../../../../src/is/fivefivefive/CanDis/ablation/AblationUniverseMembershipTest.java) · [Support laws and counterexamples](../../../section3-repair-audit/formal/RelativeRelation.lean)

## Natural corpus

A read-only lexical scan covered all 66,080 classified Alloy files. After stripping comments and quoted strings, 4,307 files declared a mutable top-level signature directly. Exactly one of those files contained the `univ` token. Its student predicate reads `some f: File | eventually (f not in univ)`. On the earlier producer JavaEgglog and Slotted reduced that future membership to false. Both corrected normalizers retain the test. SAT4J found a satisfying trace for `run {inv5} for 3 but 1..3 steps`, in which the initially bound file `File$0` disappears. The recorded student–oracle distances were 12 for each of the five ablation comparators and 4 for Fast and Certified. Thus this case exposes a rewritten subterm while all seven pair scores remain positive. The scan counted direct declarations and literal tokens. Imported declarations and expressions that simplify to `univ` require a separate analysis. [Classified source](../../../../classified-data/trash_ltl/over/Eqz4jCpKro7rTzZhD_inv5.als) · [Replayed scores and trace](mutable-univ-results.txt)

## Reproduce

Use JDK 17 from the repository root and set `MEASURED_JAR` to the measured binary. The driver reads the corrected JAR digest from the five-stage run receipt. To replay the control before the repair, use the earlier JAR with SHA-256 `fee6e6754ff4853a3773d9a7d79d68aa5ffe3573abd24176174c86a3eb7111b7`. The dependency order below matches the frozen run. The displayed trace is one satisfying instance. Alloy may choose other atom names or another satisfying trace. [Control driver](MutableUnivControl.java)

```bash
set -o pipefail
control=docs/experimental-results/v3.7/verification
cp="$MEASURED_JAR:lib/AlloyASG-Release.jar:lib/slf4j-simple-2.0.20.jar:lib/commons-cli-1.11.0.jar:lib/json-java.jar:lib/slf4j-api-2.0.20.jar:lib/AlloyParser.jar:lib/AlloyASG.jar:lib/alloy.jar"
java -Xmx400m -XX:ActiveProcessorCount=1 -Dorg.slf4j.simpleLogger.defaultLogLevel=warn \
  -cp "$cp" "$control/MutableUnivControl.java" . | sed '/^Adding key:/d'
```

The following source scan reproduces the file counts.

```python
from pathlib import Path
import re

files = sorted(Path("classified-data").rglob("*.als"))
with_mutable_root = 0
candidates = []
for path in files:
    source = re.sub(r'(?s:/\*.*?\*/)|(?m://[^\n]*|--[^\n]*)|"(?:[^"\\]|\\.)*"',
                    ' ', path.read_text())
    signatures = re.finditer(r'\bvar\s+(?:(?:one|some|lone|abstract)\s+)*sig\b\s+([^{}]+)(?=\{)', source)
    if any(not re.search(r'\b(?:in|extends)\b', sig[1]) for sig in signatures):
        with_mutable_root += 1
        if re.search(r'\buniv\b', source):
            candidates.append(str(path))
print(len(files), with_mutable_root, candidates)
```
