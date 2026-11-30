# Experiment diary

For the current measurements, read the [published v3.4 results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md). For the supported run command, see the [repository guide](../README.md#run-the-experiments).

This archive preserves the default branch’s November 28, 2026 README, including its release notes, experiment results, build instructions, and assurance history. The historical commands and measurements below refer to the revisions described there.

The v3.4 release README also records the exhaustive native replay and changes to the command-scoped rewrite rules. [Original default-branch README](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/README.md) · [Original v3.4 README](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/README.md)

---

# ACGN / CanDis

ACGN is a research codebase for Alloy program representation, generation, and
repair analysis. Its current evaluation stack, **CanDis**, converts Alloy
predicates into temporal prenex normal forms backed by slotted, variadic
e-graphs. It separates certificate-checked legality, deterministic canonical
equality, and the implemented repair metric on the certificate-integrated
quotient instead of treating tree edit distance between canonical representatives
as the repair metric.

The repository contains:

- the original **Alloy Code Generation Network (ACGN)** graph, code-generation,
  learning, reward, and instance-pool implementation;
- **CanDis**, including the canonicalization pipeline, distance metric,
  backtranslation, and reusable JDK-only core;
- six retained raw, De Bruijn, egglog-like, slotted, and bounded-canonical
  ablations plus the exact typed-slotted-port arm;
- the 66,080-file classified Alloy corpus and an augmented nearest-repair
  dataset;
- a standalone React/TypeScript explorer for inspecting the canonicalization
  pipeline, e-classes, certificates, traces, and diagnostics in a browser;
- generated tables, plots, manifests, bounded semantic checks, and memory
  attribution reports.

CanDis is a structural equivalence and repair-distance system, not a complete
Alloy theorem prover. A canonical distance of zero means equality under the
implemented rewrite theory. Bounded Alloy checks and dataset labels provide
separate semantic evidence.

### Latest results · v3.4

Fast Rewrite and Certificate-Integrated matched on all **1,894,168 ordered native ranking replays**. They found **5,137** correct student–oracle zeros, retained all 2,228 original Slotted zeros and assigned zero to none of the 42,386 incorrect submissions. Across 181 reference pools, the two paths found 19,271 structural zeros, including all 8,952 original Slotted zeros.

Typed slots finished 530/540 synthetic predicates before the 300-second deadline, compared with 442/540 for untyped slots. On the same 442 successful predicates the ratio of untyped to typed median engine time was 25.57×. The end-to-end ratio was 4.89×. [Full results and evidence](https://github.com/AlexandervonWu/ACGN/blob/v3.4/docs/experimental-results/v3.4/README.md) · [Paper](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf) · [GitHub release](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.4)

### v3.3 full-corpus results

The supervised study covered all 66,080 Alloy4Fun files. Fast Rewrite and
Certificate-Integrated each recognized **4,499 correct structural zeros**,
including **all 2,228 original slotted zeros**. Each added **2,271** correct
zeros over Slotted and produced zero incorrect merges. The fixed-command
rules verified **259 additional correct pairs** at positive structural
distance. The 181 correct-reference pools contain **4,496 unique ASTs,
2,016 structural forms, and 1,942 fixed-command components**.
[Full results and reproducibility data](https://github.com/AlexandervonWu/ACGN/blob/v3.3/docs/experimental-results/v3.3/README.md) ·
[Paper and release assets](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.3).

### v3.2: Proven Rewrite Rules

The [rule catalog and usage guide](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/proven-rewrite-rules.md) covers the
v3.1 static-domain `always` move and five new families of fixed-command rules.
The former still runs during normalization. The latter run on request, with the
actual command bounds; they do not alter default canonical forms or distances.

Across all **4,496 correct references** in 181 question pools, the measured
fixed-command rules reduced the total from **2,028 to 1,954** equivalence
classes. [Inspect the evidence, reproduce the count, or replay the matches](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-25/README.md).

### v3.1 full-corpus results (2026-11-21)

The [v3.1 full-corpus report](https://github.com/AlexandervonWu/ACGN/blob/v3.1/docs/experimental-results/2026-11-21/README.md) and [headline data](https://github.com/AlexandervonWu/ACGN/blob/v3.1/docs/experimental-results/2026-11-21/headlines.json) describe frozen experiment `6648d7bd4148e6374a5446eaf12a3f1d7633db52`.

- **Paired corpus:** 61,598/61,598 eligible native comparisons matched; all 4,482 AST-identical paired files were separately replayed both ways. Correct distinct-AST zero pairs rose from 4,174 to **4,413**, with no losses or incorrect merges.
- **Complete reference pools:** 42,386 incorrect predicates, 1,894,168 recorded comparisons, 21 raw-AST identities with differing support contexts separately accounted and not measured. No incorrect nearest-zero match among the recorded AST-distinct comparisons. Correct pools contained **11,882** distinct-AST zero pairs, up 275 without losing any v3 pair.
- **Per-invariant reduction:** [Figure, explanation and all 181 rows](https://github.com/AlexandervonWu/ACGN/tree/7e3f41355d5968d93f70f42039921ab3267a400c/docs/experimental-results/2026-11-21-studies). The same 4,496 correct ASTs produced 2,074 canonical forms in v3 and 2,028 in v3.1: **54.89% fewer than raw ASTs**. Twenty-nine pools improved; none lost a reduction.
- **[v3.1 supplemental studies](https://github.com/AlexandervonWu/ACGN/tree/7e3f41355d5968d93f70f42039921ab3267a400c/docs/experimental-results/2026-11-21-studies#supplemental-measurements):** all 20 stages completed. Both canonical paths found 4,413 natural zero pairs (+239 vs v3, none lost) and recovered all 5,500 capability pairs. Natural slot typing preserved 2,228 zero pairs with 45.1% less engine CPU. At 300 s, typed slots finished 530/540 synthetic predicates versus 442/540 untyped; on the 442 both finished, median elapsed time was 0.200 s typed versus 0.864 s untyped (4.31×). [Per-arm results and evidence](https://github.com/AlexandervonWu/ACGN/tree/7e3f41355d5968d93f70f42039921ab3267a400c/docs/experimental-results/2026-11-21-studies/measurements). General public certification remains blocked.

### Historical v3 Research Release

The [v3 release record](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v3.md) summarizes the completed November
15-16 experiments: the full natural corpus and reference-pool evaluation,
ablation and capability studies, and synthetic typed-slot runtime grid.
See [Headline Results](#headline-results) below, the
[complete report](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-16/README.md), and the
[machine-readable data](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-16/headlines.json).

### Retained Experimental Results (2026-11-07)

The [final natural-corpus report](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-07/README.md)
retains the completed 66,080-file evaluation and all original evidence. The
[bounded synthetic slot-typing report](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-07/synthetic-grid/RESULTS.md)
covers every 2..10-variable / 1..N-type combination with balanced, seeded type
assignments, eight workers, and five-minute deadlines. It includes measured
log-speedup surfaces, success rates, median/P95 runtimes, timeout coverage, and
the documented resource-guard continuation. These reports are separate from
historical release measurements below.

The subsequent [distance-parity audit](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/distance-parity-20261107/README.md)
identifies per-instance disagreements in both directions. Fast comparison now
includes exact result types in node-update costs and removes the documented
ACI/local-binder presentation mismatches. These are post-run changes, not new
full-corpus measurements. Common representation coverage and minimum-distance
parity remain explicit implementation targets.

### Assurance status

This repository establishes no general assurance of implementation correctness
or faithfulness to the paper or Lean model. In particular, it does not establish
complete paper-to-Java refinement, whole-artifact correctness, or end-to-end
semantic correctness. Its evidence is limited to the specifically documented
Lean results, certificate checks, invariants, bounded tests, bounded Alloy
analyses, mutation checks, and published experimental observations; each
supports only its stated scope. Terms such as *certificate-integrated*,
*certified*, and *proof-bearing* below name mechanisms or checked evidence
objects within those bounded scopes, not a proof that the Java implementation
is correct or faithful as a whole. The bounded evidence is indexed in the
[Section 3 assurance records](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/section3-repair-audit/README.md), with the
[Lean source tree](https://github.com/AlexandervonWu/ACGN/tree/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/section3-repair-audit/formal/), the
[requirements traceability matrix](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/section3-repair-audit/requirements-traceability.tsv),
and the separate
[rewrite-rule catalog](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/section3-repair-audit/rewrite-rule-traceability.tsv)
available for direct inspection. These links identify evidence; they do not
enlarge any proof or assurance claim.

The [submission container replay package](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/submission-closure/README.md)
adds an executed Java-to-Lean check for 726 finite Seq/Bag/Set constructor
traces, including occurrence fibers, plus generalized AND/OR smart-constructor
proofs. Its eight scoped obligations run in two isolated builds with hashed
evidence. This advances the checked execution boundary while full parser and
Java refinement remain open; it does not change the empirical snapshot below.

The [Java-Lean refinement package](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/java-lean-refinement/README.md) extends
that work with compiler-resolved extraction of the production Boolean
constructor's selector, a symbolic Lean correspondence proof for every
nonempty carrier size, and 2,356 certified construction executions per clean
build. It includes all binary same-head associations through four leaves and
source-mutation rejection controls. Its seven scoped claims do not imply
universal Java, parser, or certificate-factory refinement.

[Ordered obligation repair](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/README.md) preserves the
132-diagnostic starting queue. It distinguishes repaired acceptance checks
from discharged requirements and records newly exposed diagnostics separately.
The [five bounded repairs](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/bounded-five/README.md) add
general nominal-policy, JOIN-guard, root-port, zero-call, and built-in proofs
with direct Java checks and two-build replay. Their five ledger gaps are
resolved under bounded conformance; the full matrix remains incomplete.

The [next five bounded repairs](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/next-five/README.md)
continue with exact flat typing, ordered and multiplicity-preserving dependent
chains, and arbitrary-arity CALL validation and argument order. Each package
retains its own hashed verification inputs and evidence.

The [third five bounded repairs](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/third-five/README.md)
add independent CALL authority, executable occurrence nonreuse, ordered CALL
representation, complete registry admission and arbitrary-length guarded
relational JOIN proofs. The frozen package passes two clean builds with 74
new general Lean theorems and 1,414 generated replay propositions. At v2.14 the
matrix had **102 ready requirements and 118 diagnostics** and remained incomplete.

The [fourth five bounded repairs](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/fourth-five/README.md)
continue with typed recursive flattening, independent relation-view leaf
proofs, dependent-chain indices, container-witness indices, and exact profile
serialization. Original claim statements and trust boundaries are preserved.
The package distinguishes general Lean contracts, bounded Java observations,
and independently replayed certificate fields. At v2.15, its five repairs
brought the matrix to **107 ready requirements and 111 diagnostics**.

The new source-profile checks also exposed and repaired an obsolete context
version pin in the standalone verifier: it now checks the exact version emitted
by the current producer, retaining all field and authority checks. This changes
replay acceptance for those previously rejected valid bundles, not the published
canonical distances or experiments. See the [v2.15 release record](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v2.15.md).

The v2.11 experiment JAR and manifest remain archived. Because the new checks
found real certificate-generation/replay defects, all four experimental stages
were rerun from a clean source commit for v2.15. The current figures below come
from that completed run, with no failures and no incorrect zero-distance
merges. No full formal closure is claimed. The
[v2.14 release record](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v2.14.md) and its
[follow-up specification](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/next-candidates-v2.14.md)
retain the historical evidence and original scope of this continuation.

The [v2.16 validation-only release](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v2.16.md) repairs detection
of temporal operators hidden inside predicate calls. Its clean
[validation refresh](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/publication_runs/659e248c-d3d6-4a2b-8d99-67a0ebcf9eb4/capability_validation/SOUNDNESS.md)
passes all 29 sampled checks, including the six previously inconclusive cases.
The full-corpus measurements below are unchanged. The
[next five bounded tasks](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/next-candidates-v2.16.md)
defined the subsequent law, flat/container wire replay, canonical-table and
source-binding work.

The [v2.17 assurance package](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v2.17.md) implements those tasks
with 85 general Lean theorems and 538 replay propositions over 700 finite
Java observations. Its [two-build closure](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/fifth-five/README.md)
requires complete records, independent expected censuses, strict rejection
controls, source bindings and deterministic evidence. The v2.17 matrix reported
**112 ready requirements and 105 diagnostics**, with bounded direct conformance,
not universal Java/parser refinement. Independent reviews and the retained
integration failures are documented. All 898 existing experimental JAR classes
remain byte-identical; this proof/test-only release retains the empirical
snapshot below and the separate v2.16 validation run.

The eighth, ninth, tenth and eleventh public certification packages each verified five
original requirements in two clean builds. The current Section 3 assessment has **132 of 191 requirements ready** and **84 open diagnostics**. All 151 bounded executable steps passed. The overall result is `INCOMPLETE`.
[Assurance status](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/README.md) · [Eighth](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/eighth-five-results.json) · [Ninth](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/ninth-five-results.json) · [Tenth](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/tenth-five-results.json) · [Eleventh verification results](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/obligation-repair/eleventh-five-results.json)

## Headline Results

For the latest natural-corpus results, see the [v3.3 report](https://github.com/AlexandervonWu/ACGN/blob/v3.3/docs/experimental-results/v3.3/README.md). The previous full study suite ran on November 15-16, 2026, using commit
`2d70f89ab67241cd071387ecedd3b2f432821921`. The
[v3 report](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-16/README.md) includes the
full paired corpus, full-reference Augmenter, seven ablation and capability
arms, natural slot typing, and all 1,080 synthetic runtime trials.

- Native replay: **61,598/61,598 eligible pair comparisons matched**, with zero
  unchecked, invalid, discrepant or error outcomes. All 66,080 source files are
  accounted for; the original 4,482 AST-identical paired rows remain separate.
- Capability: **5,500/5,500** equivalences recovered by both Fast Rewrite and
  Certificate-Integrated IR on the unchanged generated cohort. The shared
  normalization-order regression that reduced both to 5,160 is repaired.
- Natural canonical zeroes: **4,174** distinct-AST student/oracle pairs in each
  canonical path; no incorrect paired zeroes and no lost old canonical zeroes.
- Full-reference ranking: **42,386** incorrect predicates, **1,894,168** recorded
  comparisons, no recorded Fast/certified distance discrepancies, and **11,607**
  unordered distinct-AST zero pairs in each correct truth pool calculation.
  Mean nearest raw-AST distance is **12.267140**, versus **11.505686** for either
  canonical path.
- Natural-study maximum measured file time: **0.357 s Fast Rewrite**, **4.115 s
  Certificate-Integrated**. Both complete all eligible files below 60 seconds
  in this study; this is not a retrospective whole-file timing claim for the
  separate CanonicalBatch or Augmenter runners.
- Synthetic typed slots: **530/540 successes**, versus **442/540 untyped**;
  **10/98** respective timeouts are retained. All ten typed timeouts are at
  **10 bindings / one type**, where type partitioning offers no reduction of
  the slot-permutation space. All **450/450 multi-type typed trials complete**.
  These are expected synthetic scaling limits, not invalid-replay results.
  On the same 442 jointly successful
  predicates, the ratios of untyped/typed medians are **26.62x engine elapsed**
  and **5.12x total elapsed**. These are not CPU-time or timeout-inclusive ratios.

These are revision-bound empirical results, not public certification. The
AST-identical predicates are not semantic exemptions, and the remaining
source-wire and cross-reference native-action obligations stay open. The
[evidence index](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/experimental-results/2026-11-16/evidence-index.json) binds
the reports to their candidate, execution receipts and retained bulk evidence.
Here, **public certification** means the separate end-to-end, independently
checkable source/implementation/proof claim, not permission to publish research
results or a software release. Its unresolved scope is explained in the
[v3 assurance boundary](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/release-v3.md#assurance-boundary).

## Historical Results (September 2026)

The following historical snapshot was regenerated on September 8, 2026. It
contains all seven ablation arms over the same 61,598 nontrivial corpus pairs,
a 5,500-pair capability matrix, the paired student-oracle evaluation, and the
augmented nearest-correct evaluation. Per-problem and per-status tables are in
[`distance_results/summary.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/distance_results/summary.md),
[`alloy4fun-augmented/summary.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/alloy4fun-augmented/summary.md), and
[`egraph_ablation/summary.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/egraph_ablation/summary.md).

The artifact maintains two canonicalization paths. The **Fast Rewrite IR** is
the temporal/prenex `NormalForm` pipeline, bounded local saturation, and direct
`CanonicalDistance` implementation developed for high-throughput repair
experiments. The **Certificate-Integrated IR** adapts the repaired normal form
into typed slotted ports, admits only certificate-backed laws and symmetries,
checks graph invariants, and evaluates the same repair geometry on the
certified quotient. Neither path is deprecated: the Fast Rewrite IR is the
efficient reference implementation of the metric, while the
Certificate-Integrated IR is the fail-closed certificate-checking path within
the implemented boundary.

The three-layer Certificate-Integrated IR treats `CanonicalDistance` as the
repair-metric specification and retains canonical-representative TED as an
explicit baseline. Its manifest identifier remains
`certified-fast-rewrite-repair-distance-v12` for compatibility with existing runs;
that string names the certified port of the **Fast Rewrite metric**. Layer 1
certifies legal scopes and symmetries; Layer 3 preserves the Fast Rewrite IR's
temporal/quantifier/matrix decomposition, unit edits, alpha minimization, and
unordered assignment. One binder-owner mapping is reused by every inherited
temporal phase, narrowing a phase-local alignment space that the certificate
model showed to be too broad. The full certificate-integrated ablation arm
completed all 61,598 eligible pairs with zero failures and zero incorrect
paired-oracle merges. It retained all 4,074 Fast Rewrite IR zeroes and
certified 14 additional `CORRECT` pairs. In the stricter
incorrect-to-any-truth ranking, both paths now have zero false zeroes. The ten
Fast Rewrite-only zeroes from the preceding snapshot were removed by retaining
field-owner identity and enforcing one coherent inherited-temporal alpha
mapping; the certificate-integrated path was unchanged.

### Implementation tradeoff

| Property | Fast Rewrite IR | Certificate-Integrated IR |
| --- | --- | --- |
| Intended use | Large-corpus ranking, iteration, and direct repair-metric evaluation | Fail-closed certificate and invariant validation within the implemented boundary |
| Rewrite/equality authority | Implemented rewrite rules and repaired IR invariants | Typed signatures, explicit ports, structured certificates, strict graph invariants, and certified finite observations |
| Failure policy | Assumes the directly encoded rewrite and scope machinery is valid | Rejects missing, stale, ill-typed, or uncertified semantic evidence |
| Metric | Direct `CanonicalDistance` | The same edit algebra restricted by certified scope and symmetry information |
| Full-corpus wall time | 23.990 s | 2,684.110 s |
| Full-corpus engine CPU | 68.820 s | 40,811.847 s |
| Maximum RSS | 2,061.391 MiB | 8,943.988 MiB |
| `CORRECT` paired-oracle zeroes / incorrect zeroes | 4,074 / 0 | 4,088 / 0 |
| Incorrect-to-any-truth zeroes | 0 | 0, release-gated |

The measured speed difference is about 112x in wall time. It pays for additional
certificate and invariant checks, not a different repair objective: the
Certificate-Integrated IR checks law provenance, scope legality, congruence,
and quiescence before accepting equality within the implemented boundary.
Those checks do not establish correctness of their Java implementation or
faithfulness of that implementation to the paper or Lean model. The Fast Rewrite IR
remains the practical choice for broad exploratory experiments. The
Certificate-Integrated IR is appropriate when fail-closed handling of
unsupported transformations and auditable proof carriers matter. The zero
incorrect merges and bounded Alloy checks are empirical evidence, not an
unbounded semantic proof for either path.

The result directories come from clean source commit
`8ad5fead39b687d2cadc79b01ac27743c1ece990` and are hash-bound by publication
run `db9f89bf-0965-4d74-8080-d9191d5f1aec`. The archived top-level manifest
records the dataset, JVM, 8 GiB heap, 16 workers, reward pool 100, stage
manifests, and every generated output.

### Corpus and paired-oracle distance

Every model contains a student predicate and its oracle predicate. Exact
student/oracle raw-AST matches are removed before distance evaluation and before
truth-pool construction.

| Measure | Result |
| --- | ---: |
| Source Alloy files | 66,080 |
| Raw-AST-identical pairs excluded early | 4,482 |
| Eligible and successfully evaluated pairs | 61,598 |
| Evaluation failures | 0 |
| Eligible `CORRECT` pairs | 19,212 |
| Eligible incorrect pairs | 42,386 |
| Mean predicate-body Levenshtein distance | 39.261064 |
| Mean raw-AST Zhang-Shasha distance | 22.841358 |
| Mean certified repair / Fast Rewrite IR distance | 14.021721 / 13.943342 |
| Mean canonical-representative TED baseline | 32.255544 |
| Mean normalized Levenshtein / AST / certified repair distance | 0.547644 / 0.811451 / 0.711513 |
| Mean raw-AST / repair-observation size | 26.787315 / 17.990130 |
| Compression from the ratio of those means | 32.841% |
| AST-different `CORRECT` pairs at certified distance zero | 4,088 |
| Incorrect zero-distance merges | 0 |
| Certified repair distance range | 0 to 180 |

This paired snapshot uses `canonical-alloy-pipeline-v38-phase-local-bindings`
and the compatibility manifest ID `certified-fast-rewrite-repair-distance-v12`. Normalization
divides by the larger corresponding representation of the student-oracle pair.
The directly executed Fast Rewrite metric remains a co-maintained differential
oracle, and representative TED is a separate baseline rather than the repair
metric.

### Augmented correct pools and nearest repairs

The augmented dataset groups predicates by problem class and invariant ID. Each
truth pool includes the oracle on a co-equal basis with all `CORRECT` student
solutions, then removes raw-AST duplicates. For every incorrect predicate, each
metric is minimized independently over all truths in its group.

| Measure | Result |
| --- | ---: |
| Invariant question groups | 181 |
| Correct truth predicates, including 181 oracles | 19,393 |
| AST-distinct truths | 4,496 |
| Unique Certificate-Integrated truth forms | 2,101 |
| AST-different, certificate-integrated equivalent truth pairs | 11,382 |
| Unique Fast Rewrite truth forms / zero pairs | 2,136 / 10,934 |
| Incorrect predicates ranked | 42,386 |
| Groups using oracle plus correct students / oracle only | 176 / 5 |
| Mean nearest Levenshtein distance | 28.054924 |
| Mean nearest raw-AST distance | 15.987944 |
| Mean nearest certified canonical distance | 11.562709 |
| Mean relative Levenshtein / AST / canonical distance | 0.415603 / 0.608420 / 0.648519 |
| Certified / Fast Rewrite incorrect zeroes | 0 / 0 |

Repair-radius coverage shows how many incorrect predicates have at least one
correct reference within the given edit budget:

| Radius | Raw AST | Canonical |
| ---: | ---: | ---: |
| 1 | 3,479 (8.2%) | 1,676 (4.0%) |
| 2 | 4,962 (11.7%) | 4,417 (10.4%) |
| 5 | 10,106 (23.8%) | 13,156 (31.0%) |
| 10 | 18,242 (43.0%) | 25,143 (59.3%) |

At radii expressed as a fraction of each incorrect predicate's representation
size, the coverage is:

| Relative radius | Levenshtein | Raw AST | Canonical |
| ---: | ---: | ---: | ---: |
| 5% | 1,085 (2.6%) | 2,049 (4.8%) | 226 (0.5%) |
| 10% | 2,939 (6.9%) | 4,110 (9.7%) | 1,077 (2.5%) |
| 20% | 8,169 (19.3%) | 7,476 (17.6%) | 4,971 (11.7%) |
| 50% | 30,080 (71.0%) | 18,668 (44.0%) | 16,031 (37.8%) |

This augmented snapshot uses `canonical-alloy-pipeline-v38-phase-local-bindings`
and the compatibility manifest ID `certified-fast-rewrite-repair-distance-v12`.
All 42,386 incorrect predicates were ranked and rewarded with pool size 100;
both stages reported zero reward failures.

### Seven-arm e-graph ablation

All seven arms processed the same 61,598 eligible pairs with 16 workers in
fresh JVMs. The first five use the same
`canonical-equivalences-v3-explicit-laws` rule program.
`java-egglog` is a Java replica of the execution model used in this study, not
a full textual-language-compatible port of external egglog.

| Arm | `CORRECT` zeroes | Coverage | Mean distance | Wall s | Engine CPU s | Max RSS MiB | Avg units |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Raw fixed-arity e-graph | 820 | 4.268% | 18.364 | 19.370 | 4.255 | 1,524.891 | 58.073 |
| Raw e-graph + De Bruijn | 2,160 | 11.243% | 17.911 | 19.380 | 5.015 | 1,575.672 | 57.752 |
| Java egglog-like variadic | 820 | 4.268% | 18.147 | 19.270 | 4.176 | 1,475.656 | 57.055 |
| Java egglog-like + De Bruijn | 2,160 | 11.243% | 17.690 | 18.860 | 4.881 | 1,456.941 | 56.732 |
| Slotted e-graph | 2,159 | 11.238% | 17.824 | 19.670 | 15.565 | 1,614.004 | 53.168 |
| Fast Rewrite IR | 4,074 | 21.205% | 13.943 | 23.990 | 68.820 | 2,061.391 | 30.001 |
| Certificate-Integrated IR | 4,088 | 21.278% | 14.022 | 2,684.110 | 40,811.847 | 8,943.988 | 29.541 |

Key transitions in the observed zero-distance sets are:

- De Bruijn variables add 1,340 pairs to both the raw and variadic arms, with
  no losses.
- Variadic egglog-like storage alone adds no zeroes over fixed arity on this
  natural corpus.
- Slotted storage retains 2,157 egglog-plus-De-Bruijn zeroes, adds 2, and loses
  3. Those three are documented false negatives, not semantic counterexamples.
- Fast Rewrite IR canonicalization adds 1,915 zeroes over slotted storage and loses none
  of the slotted zeroes.
- The Certificate-Integrated IR retains all 4,074 Fast Rewrite IR zeroes and
  adds 14 `CORRECT` zeroes. Neither canonical arm produces a paired-oracle
  incorrect zero.

The full transition data and pair identities are in
[`equivalence_disagreements.csv`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/egraph_ablation/equivalence_disagreements.csv).

### Targeted capability benchmark

The generated benchmark contains 5,500 parser-AST-different pairs whose
equivalence follows by construction from the implemented rules, with 500 pairs
in each of 11 transformation families.

| Arm | All 5,500 | Eight composed families |
| --- | ---: | ---: |
| Raw fixed-arity e-graph | 2,585 (47.00%) | 2,023 / 4,000 (50.58%) |
| Raw e-graph + De Bruijn | 3,628 (65.96%) | 2,566 / 4,000 (64.15%) |
| Java egglog-like variadic | 2,585 (47.00%) | 2,023 / 4,000 (50.58%) |
| Java egglog-like + De Bruijn | 3,628 (65.96%) | 2,566 / 4,000 (64.15%) |
| Slotted e-graph | 5,500 (100.00%) | 4,000 / 4,000 (100.00%) |
| Fast Rewrite IR | 5,500 (100.00%) | 4,000 / 4,000 (100.00%) |
| Certificate-Integrated IR | 5,500 (100.00%) | 4,000 / 4,000 (100.00%) |

De Bruijn encoding gives complete alpha-equivalence recovery, but the raw and
egglog-like representations do not implement general declaration-block
permutations. The raw and egglog-like arms recover 1 of 500 binder-permutation
cases incidentally, and their De Bruijn variants recover 22 of 500. Slotted and
canonical representations recover all 500 alpha-equivalence and all 500
binder-permutation cases. The slotted, Fast Rewrite IR, and
Certificate-Integrated IR arms recover every generated pair, and all 11
expected first-capable boundaries match the observed matrix. The complete
family matrix is in
[`capability_benchmark/REPORT.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/capability_benchmark/REPORT.md).

**Certified carrier correction.** Two IFF/idempotence witnesses previously
lost the certification checkpoint occurrence when saturation adopted an
equivalent representative. The repaired graph preserves that immutable
carrier separately from mutable representative lineage, so exact Set-fiber
replay remains connected to the certified source without admitting a new
equality. Both canonical arms now recover 500/500 logical-normalization and
500/500 composed AC/logical cases, while the natural corpus retains zero
incorrect paired merges. The hard report gate requires 5,500/5,500 for the
Certificate-Integrated IR, and
[`unexpected_failures.csv`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/capability_benchmark/unexpected_failures.csv) is
empty.

### Bounded semantic evidence

The bounded semantic checker covers the current seven-arm union of 4,088
natural-corpus equivalence claims using each model's own Alloy
`check correct` command:

| Arm | Claims checked | Bounded counterexamples | Errors |
| --- | ---: | ---: | ---: |
| Raw / raw + De Bruijn | 820 / 2,160 | 0 / 0 | 0 / 0 |
| Egglog-like / egglog-like + De Bruijn | 820 / 2,160 | 0 / 0 | 0 / 0 |
| Slotted / Fast Rewrite IR | 2,159 / 4,074 | 0 / 0 | 0 / 0 |
| Certificate-Integrated IR | 4,088 | 0 | 0 |

Four targeted negative probes for capture, comprehension-column permutation,
signature shadowing, and temporal implication all had Alloy counterexamples and
were rejected by every arm, including the Certificate-Integrated IR. This is
bounded evidence, not an unbounded proof. The claim set and performance data
come from clean ablation run `6348d68d-a364-458f-b8ef-834101b8ace6` using the
v38 phase-local-binding pipeline. The
published targeted capability soundness sample had zero
conclusive non-temporal failures across 29 subtype checks; six temporal checks
were retained as inconclusive. One
of those inconclusive raw solver runs reported a counterexample under Alloy's
warned static temporal reduction. The subsequent
[temporal-check repair](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/temporal-capability-solver/README.md) identified
missed temporal operators inside predicate calls, not an absent backend.
The repaired checker uses the bundled Pardinus temporal path; all 29 sampled
checks now finish without counterexamples, errors or inconclusive results.
Those post-release results are recorded separately from the frozen run. See
[`semantic_soundness.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/egraph_ablation/semantic_soundness.md) and
[`capability_benchmark/SOUNDNESS.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/capability_benchmark/SOUNDNESS.md).

### Reward observations

Rewarder results depend on finite sampled instance pools and should not be read
as semantic equivalence proofs. Both current distance stages used pool size 100
and recorded zero reward failures; these values are bound by the publication
manifest.

| Protocol | Pool | Predicates | Mean candidate reward | Headline Pearson result |
| --- | ---: | ---: | ---: | ---: |
| Paired student vs oracle | 100 | 61,598 | 0.554601 | certified distance vs reward: -0.063966 |
| Incorrect vs nearest-correct pool | 100 | 42,386 | 0.352766 | certified distance vs `1 - reward`: 0.067416 |

For the paired run, oracle self-reward averaged 1.000000. On the 42,386
non-`CORRECT` pairs, Levenshtein, raw AST, and certified repair correlations
with candidate reward were -0.090795, -0.081877, and -0.063966. In the
augmented nearest-correct run, their correlations with raw reward error were
0.141856, 0.123954, and 0.067416. All are weak in this sampled configuration.

### Runtime and memory interpretation

The Fast Rewrite IR arm completed the 61,598-pair corpus in 23.990 seconds on
a 32-logical-core host with Java 17, 16 workers, and an 8 GiB heap cap. Its
representation averaged 30.001 units, 25.489 reachable e-classes, and 25.506
reachable e-nodes, with 2,061.391 MiB maximum RSS.

The exact typed slotted-port arm completed the same pairs in 2,684.110 seconds
(22.954 dataset pairs/s). It used 40,811.847 engine CPU seconds, with per-pair engine
latency p50 314.487 ms and p95 2,329.619 ms. Its normalized observations were
slightly smaller at 29.541 units, 18.443 reachable e-classes, and 16.148
reachable e-nodes, while maximum RSS was 8,943.988 MiB. The roughly 112x
wall-time increase is therefore not representation growth: it comes from
certificate validation, exact renaming-orbit enumeration, immutable graph
transactions, strict invariant checks, rebuild-to-quiescence, and complete
finite unfolding. The established repair metric itself is not the dominant
cost.

A deterministic 2,000-file attribution run explains the apparent mismatch:

| Workers | Successful | Wall s | Throughput pairs/s | Peak heap MiB | Post-GC MiB | Max RSS MiB |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1,887 | 3.533 | 534.132 | 299.643 | 82.768 | 606.547 |
| 8 | 1,887 | 1.040 | 1,813.632 | 553.391 | 82.742 | 1,122.309 |
| 32 | 1,887 | 1.045 | 1,805.584 | 544.259 | 82.739 | 1,083.539 |

Peak heap grew 1.816x from 1 to 32 workers, while post-GC heap remained about
82.7 MiB and outputs were identical. The measured peak is dominated by
overlapping parser, MASG, and normalization working sets. Raw-AST construction
alone took 2.965 seconds in the one-worker phase trace; the largest tracked
edit-distance scratch buffer was 1.305 KiB. See
[`canonical_memory/REPORT.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/canonical_memory/REPORT.md).

## Canonicalization and Distance

The production path is ordered because connective elimination and negation
polarity determine which quantifiers can be moved safely:

1. Parse Alloy and build the MASG intermediate representation.
2. Split temporal operators into a temporal tree of phase-local normal forms.
3. Remove internal `NOOP` and `<END>` scaffolding from matrices.
4. Alpha-normalize bindings while retaining source names for readable edits.
5. Beta-reduce `let` expressions with capture avoidance.
6. Eliminate implication, IFF, and formula ITE before prenexing.
7. Push explicit and implicit negations to NNF, including quantifier and
   temporal duals.
8. Prenex within a temporal phase. A separate source rule commutes `all` with
   `always` only when its domain is statically invariant and the binding is safe to move.
9. Store each binding as a primitive carrier, quantifier/cardinality,
   disjointness class, and canonical slot. Move only non-primitive domain
   constraints into the matrix.
10. Reuse typed slot ordinals across compatible sibling universal-conjunction
    or existential-disjunction scopes, using the maximum live arity; nested
    binders and quantifier/connective barriers retain distinct coordinates.
11. Normalize introduced constraints, flatten variadic operators, and saturate
    local equivalences to a fixed point.

Variadic children use three laws: `SEQ` for associativity, `BAG` for
associativity plus commutativity while retaining multiplicity, and `SET` for
associativity, commutativity, and idempotence. Binder permutation groups apply
only within one complete, certified exchange class; continuous compatible
nested declarations may share a class, while a scope barrier cannot.
Named non-temporal references retain their symbol identity, so built-ins such
as `ordering/first` and `ordering/last` cannot collapse.

The Phase I Certificate-Integrated IR next converts every normalized phase through
`TheoryAlloyAdapter`, which creates typed ports and complete binder blocks,
issues structured certificates for Seq=A, Bag=AC, and Set=ACI, inserts every
node through `TypedSlottedPortEGraph.insertNode`, rebuilds to strict quiescence,
and observes a current complete finite-unfolding family. The resulting
`CertifiedSemanticArtifact` is the proof-bearing semantic layer. Full
normalized keys enter `CanonicalObservation` and define equality, digests, and
reproducible serialization.

Repair distance is a separate consumer, but it is not a newly invented
projection metric. `CanonicalDistance` specifies its geometry. `RepairProjection` erases proof,
schema, rebuilding, ambient-support, and port-wrapper plumbing while retaining
semantic operators, declaration tuples, temporal structure, container kinds,
and certified binder actions. `QuotientRepairDistance` preserves the same
temporal/quantifier/matrix edit algebra, using ordered DP for
sequences, multiplicity-aware assignment for bags, minimum assignment for
sets, direct comparison for `one`, and pairwise binder-orbit minimization.
Canonical-representative TED remains available only as
`CanonicalRepresentativeTreeDistance`; no isometry theorem is claimed for it.

Sharing this decomposition does not yet make the two executable distances
identical: their chain and live temporal representations still differ. The
[parity implementation ledger](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/distance-parity-20261107/IMPLEMENTATION.md)
tracks these gaps. In Fast comparison, a node-head update now costs one when
its identity or exact result type changes, not one for each of those changes.
Binding type costs remain at declarations rather than repeated variable uses.

The `CanonicalDistance` specification is the sum of:

1. Zhang-Shasha edit distance over the temporal tree;
2. unit-cost additions, deletions, or modifications of phase-local binding
   tuples, minimized over valid binding permutations;
3. e-graph matrix edit distance under semantically equivalent slot bindings.

`CanonicalBatchTest` reports the certificate-integrated port, the directly executed metric
specification, and representative TED separately. Its unqualified
canonical distance is the established repair metric evaluated with certified
scope legality; the directly executed Fast Rewrite IR and
canonical-representative TED fields are explicit differential diagnostics.

The architectural contracts, exact/bounded guarantees, projection
classification, and controlled comparison are in
[`docs/three-layer-canonical-repair-architecture.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/three-layer-canonical-repair-architecture.md).

The complete ordered rules, side conditions, opcode inventory, and fixed-point
policy are in [`documentation/REWRITE_SYSTEM.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/documentation/REWRITE_SYSTEM.md).
The longer architecture and API guide is
[`documentation/README.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/documentation/README.md).

## ACGN Subsystem

CanDis builds on the original Alloy Code Generation Network infrastructure:

- `ACGN.visitor.MASGVisitor` lowers Alloy parser nodes into the augmented
  multigraph representation in `ACGN.asg`.
- `ACGN.alloy` defines symbols for signatures, fields, declarations, variables,
  references, constants, and graph scaffolding.
- `ACGN.codegen.Generator`, `ACGN.learn.CodeGenAgent`, and `ACGN.learn.Trainer`
  contain the experimental graph-guided generation and learning path.
- `ACGN.learn.Rewarder` compares candidates over sampled Alloy instances;
  `ACGN.util.InstancePool` manages the reusable LFU-backed instance pools used
  by the reward evaluations above.
- `AlloyDataProcessor` contains classification, filtering, graph-output, and
  corpus-counting utilities.

CanDis reuses the MASG front end and Rewarder while keeping canonical-distance
logic in its own packages. Historical ACGN test mains remain useful experiment
harnesses, but `RLAgentFrame` is explicitly marked deprecated and
non-functional in source.

## Repository Layout

```text
src/is/fivefivefive/ACGN/                 original ACGN graph, generator, learner, rewarder
src/is/fivefivefive/CanDis/               runners, compatibility facade, checks, reports
src/is/fivefivefive/CanDis/core/          Fast Rewrite IR and parser-independent repair metric
src/is/fivefivefive/CanDis/core/egraph/   six retained ablation representation engines
src/is/fivefivefive/CanDis/theory/        Certificate-Integrated IR typed e-graph and proofs
src/is/fivefivefive/CanDis/adapter/       Alloy adapters, including certificate-integrated adaptation
src/is/fivefivefive/CanDis/canonical/     canonical equality, hashing, serialization, TED baseline
src/is/fivefivefive/CanDis/metric/        certified port of the established repair metric
src/is/fivefivefive/CanDis/ir/            MASG to canonical IR conversion
src/is/fivefivefive/AlloyDataProcessor/   corpus preprocessing utilities
classified-data/                          source student/oracle dataset
distance_results/                         paired-oracle metrics, JSON, CSV, plots, tables
alloy4fun-augmented/                       correct pools and nearest-repair rankings
egraph_ablation/                           current seven-arm natural-corpus evaluation
capability_benchmark/                      current seven-arm transformation benchmark
canonical_memory/                          worker-scaling and phase attribution
frontend/                                  React/TypeScript e-graph web explorer and IIS assets
documentation/                             CanDis and rewrite-system references
scripts/                                   build and evaluation launchers
lib/                                       Alloy/parser and utility JARs
```

The reusable `CanDis.core` and `CanDis.core.egraph` packages depend only on
`java.base`. Parser and MASG integration remains in the adapter and IR layers.

## Requirements

- A full JDK 17 installation with `java`, `javac`, `jar`, and `jdeps`.
- Bash and standard Linux utilities for the supplied scripts.
- GNU `/usr/bin/time` for process-level ablation timing.
- Python 3 and Matplotlib only when regenerating plots.
- Node.js 26.13.0 LTS (minimum 22.12) and npm only when developing or building the optional
  web explorer; the deployed frontend is static and does not require Node.js.
- Dependency JARs under repository-root `lib/`; there is no Maven or Gradle
  build file.
- Lean 4.35.0 via the checked-in `lean-toolchain`; Alloy 6.2.0 via `lib/alloy.jar`.
- Optional GPU learning: Python 3.12+, PyTorch 2.15.0 and its matched CUDA 13.2
  dependencies, installed with `scripts/setup_rl_cuda.sh`.
- Git LFS for the publication `distances.json` and augmented `index.json`
  payloads.

Commands below assume a Unix classpath separator and run from the repository
root.

The [November dependency refresh](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/dependency-refresh-2026-11.md) records
compatibility changes, bounded checks, and the distinction from archived results.

After cloning, materialize and verify the publication snapshot before using
its pair-level JSON data:

```bash
git lfs install
git lfs pull
./scripts/verify_imported_publication_snapshot.sh
```

The verifier reports exactly 5,808 manifest-bound stage files. If an LFS
pointer is present instead of its object, it stops with the corresponding
`git lfs pull` instruction.

## Build and Test

Compile the complete project:

```bash
BUILD_DIR=/tmp/acgn-build
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
find src -name '*.java' -print > /tmp/acgn-sources.txt
javac -cp 'lib/*' -d "$BUILD_DIR" @/tmp/acgn-sources.txt
export ACGN_CLASSPATH="$BUILD_DIR:lib/*"
```

Run the focused regression suite:

```bash
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.CanonicalAlloyPipelineTest
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.metric.QuotientRepairDistanceTest
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.ablation.EGraphAblationTest
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.EGraphSaturationTest
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.CanonicalBacktranslatorTest
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.MASGVisitorTypeRegressionTest
```

Build the standalone JDK-only core and inspect its dependency boundary:

```bash
./scripts/build_candis_core.sh /tmp/candis-core
jdeps -summary /tmp/candis-core/candis-core.jar
```

The expected dependency summary is `candis-core.jar -> java.base`.
The current source tree's `CanDis.core` sources also reference typed Alloy and
theory classes, so this standalone helper currently fails when it is run
against the checked-out sources. The bounded Java test and experiment scripts
compile the complete producer source set and remain the supported validation
entry points.

## Main Workflows

Use a fresh output directory for exploratory runs. The named result directories
below are checked-in snapshots and a full rerun overwrites them.

### Complete serial workflow

Run the complete workflow in strict sequence with:

```bash
./scripts/run_experiments_serial.sh
```

The launcher waits for each experiment to finish before starting the next. It
then validates that `CanonicalBatchTest`, `Alloy4FunAugmenter`, the seven-arm
ablation, and the capability study each retained both the Fast Rewrite IR and
Certificate-Integrated IR results. A run-level index is written to
`experiment_results_summary.md`; the measurements remain in the four detailed
summaries linked from that file. Use `LIMIT=100` for a bounded smoke run and
the first two stages use a reward pool of 100 by default. Set `REWARD_POOL=0`
only for a deliberately reward-free structural smoke run. Output roots,
workers, heap, capability target, seed, and run-summary path are configurable
through the environment variables listed at the top of the script.

The requested worker count defaults to the number of logical processors and is
capped at 16 by the serial runner; its default heap is `-Xmx8g`. Certificate
construction and Rewarder are more memory-intensive than ordinary parsing and
comparison, so their effective parallelism is additionally computed as:

```text
min(requested workers,
    16,
    max(1, floor(max(384 MiB, max heap - 512 MiB) / 384 MiB)))
```

Thus the serial workflow's `-Xmx8g` and 16-worker defaults admit all 16
memory-intensive workers. A 4 GiB heap would admit nine, and an eight-core host
admits at most eight. The 512 MiB reserve covers parser/report state and GC
headroom. The 384 MiB admission unit is a conservative live-working-set budget,
not a claim that every predicate allocates exactly that amount. Parsing and
other bounded work may still use the full requested thread pool.

For an AI-supervised full-corpus run with stage gates, diagnostics, and
fail-closed Sol Max repair escalation, use the protocol in
[`docs/luna-full-corpus-four-stage-supervisor-prompt.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/luna-full-corpus-four-stage-supervisor-prompt.md).

For backward-compatible machine-readable output, `canonical*` fields denote
the Certificate-Integrated IR and `legacyCanonical*` fields denote the Fast
Rewrite IR. Every newly generated JSON file records this mapping explicitly.

For an archival run, use a new directory outside the Git worktree:

```bash
./scripts/run_publication_experiments.sh \
  --run-root /absolute/path/to/acgn-publication-run \
  --dataset "$PWD/classified-data" \
  --threads 16 --max-heap 8g
```

This entry point refuses a dirty tree, compiles one JAR once, prevents the
ablation/capability launchers from recompiling, and rechecks commit, source,
JAR, dependencies, dataset, command plan, and configuration after every
stage. Its top-level `run-manifest.json` binds every generated file, the
semantic checker to the exact pair files/build/dataset, and each Markdown
report to its machine-readable sources. `--limit 100` is the bounded preflight;
omit it only for the later archival corpus run.

### Paired student-oracle distances

```bash
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.CanonicalBatchTest \
  classified-data distance_results \
  --threads 16 --skip-rewards
```

Use `--limit N` for a smoke run. The runner writes `distances.json` and
`summary.md`. Remove `--skip-rewards` and add `--reward-pool 100` for a
separately rewarded run. Generate paper-table extracts outside the frozen
snapshot with:

```bash
./scripts/regenerate_distance_artifacts.sh \
  distance_results /tmp/acgn-paper-artifacts
```

The checked-in publication snapshot uses a reward pool of 100. Pass
`--reward-pool 0` only for a deliberately structural run. For a rewarded result
tree that retains its plotting script and inputs, the same command writes those
figures to the selected derived-output directory.

### Augmented truth pools and nearest repairs

Start without rewards for the faster structural run:

```bash
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.Alloy4FunAugmenter \
  classified-data alloy4fun-augmented \
  --threads 16 --skip-rewards
```

Remove `--skip-rewards` and add `--reward-pool 100` for the rewarded run. The
augmenter excludes student/oracle AST-identical files before parsing bodies into
canonical work items, before constructing groups, and before building truth
pools. On this corpus it fails fast unless the full selection invariant is
`66,080 - 4,482 = 61,598`.

Principal outputs are `index.json`, `summary.md`, per-question correct pools,
`correct_ast_diff_canonical_equiv.json`,
`correct_ast_diff_fast_rewrite_equiv.json`, nearest-repair rankings,
AST-identity audit CSVs, reward CSVs, and coverage/correlation SVGs. The summary
reports nearest-distance, normalized-distance, repair-coverage, reward, and
correct-pool equivalence statistics for both canonical implementations.

### Seven-arm ablation

```bash
./scripts/run_egraph_ablation.sh \
  --input classified-data \
  --output egraph_ablation \
  --threads 16 --max-heap 8g
```

The suite runs all seven arms sequentially in fresh JVMs. The seventh is
`typed-slotted-port-egraph`, backed by the Certificate-Integrated IR and its
certified port of the established metric in `CanonicalAlloyPipeline`; the
`canonical` arm denotes the co-maintained Fast Rewrite IR with bounded rewrite
saturation, not an approximate repair metric. Each arm uses
`min(requested workers, logical processors, 32)` threads. A smoke run can add
`--limit 100` and use a `/tmp` output directory.

To regenerate combined reports without rerunning engines:

```bash
./scripts/run_egraph_ablation.sh \
  --input classified-data \
  --output egraph_ablation \
  --report-only
```

Report-only mode verifies per-arm output hashes and rejects incompatible
manifests. It also regenerates `canonical_only_vs_slotted.md`,
`minimum_distances.csv`, and `equivalence_disagreements.csv`.

For a controlled **untyped versus typed slot** comparison on the same slotted
baseline engine, use the separate opt-in study:

```bash
./scripts/run_egraph_ablation.sh --slot-typing \
  --input classified-data --output /tmp/acgn-slot-typing \
  --threads 16 --max-heap 8g
```

This compares `slotted-egraph` with `slotted-egraph-typed`, not with the full
Certificate-Integrated pipeline. Neither paired baseline issues certificates.
The seven-arm default is unchanged. See the
[proof scope, tests, and bounded results](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/slot-typing-ablation/README.md)
and the [source-level explanation of the 14 certificate-only matches](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/fast-rewrite-certificate-equality-disagreements.md#source-level-follow-up-2026-11-06).

### Capability and memory studies

```bash
./scripts/run_capability_benchmark.sh \
  --dataset classified-data \
  --output capability_benchmark \
  --natural egraph_ablation \
  --target 500 --seed 55520260811 \
  --threads 16 --max-heap 8g

./scripts/run_canonical_memory_attribution.sh \
  --input classified-data \
  --output canonical_memory \
  --limit 2000 --seed 55520260811
```

### Web explorer

[`frontend/`](https://github.com/AlexandervonWu/ACGN/tree/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/frontend/) is a standalone React/TypeScript client for exploring
source predicates and functions, pipeline phases, variadic e-classes, slot bindings,
certificates, rewrite traces, and diagnostics. Its checked-in mock fixtures make
the interface usable without a backend. The included Java HTTP adapter parses
arbitrary submitted Alloy models and exports any selected predicate or function
as versioned Visualization IR. The explorer can also compare any two discovered
callables with the certificate-integrated repair metric and visualize the
temporal, quantifier, and matrix edit operations. The
browser client visualizes results and does not reimplement Alloy parsing,
canonicalization, certification, or repair distance.

Terminal 1:

```bash
./scripts/run_visualization_server.sh \
  --bind 127.0.0.1 --port 8080 \
  --allow-origin http://localhost:5173 \
  --timeout-seconds 120 --worker-heap 1g
```

Terminal 2:

```bash
cd frontend
cp .env.example .env
npm install
npm test
npm run build
```

The production output is `frontend/dist/`. It includes an IIS 10-compatible
`web.config` for SPA routing and can be copied directly into an IIS site or
application. Live same-origin API mode is the default. A deployment can edit
`frontend/dist/runtime-config.js` to select a separate Java analysis API or
explicitly enable the bundled mock examples without rebuilding. See the
[`frontend deployment guide`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/frontend/README.md) for endpoint contracts,
subpath hosting, security headers, and troubleshooting.

Live parsing and analysis use one bounded child JVM per request. Browser
cancellation destroys that worker, the server enforces a hard timeout, and a
fresh worker prevents failed analyses from contaminating later bundled or
uploaded examples. Visible canonical text is kept readable while the exact
certified serialization remains in the response as `certifiedStableForm`.

### Inspect and validate

Inspect all representations for one model:

```bash
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.EGraphAblationInspector \
  classified-data/<problem>/<status>/<model>.als
```

Rerun bounded checks over every zero-distance claim:

```bash
java -cp "$ACGN_CLASSPATH" is.fivefivefive.CanDis.EGraphSemanticSoundnessCheck \
  --input classified-data --results egraph_ablation --threads 32
```

Smoke-test canonical-form backtranslation against the source predicates:

```bash
java -cp "$ACGN_CLASSPATH" \
  is.fivefivefive.CanDis.CanonicalBacktranslationEquivalenceTest \
  classified-data --limit 100 --scope 3 \
  --output /tmp/acgn-backtranslation/mismatches.json
```

## Dataset Convention

```text
classified-data/
  <problem-class>/
    CORRECT|BOTH|OVERCONSTRAINED|UNDERCONSTRAINED/
      <prefix>_<invariant-id>.als
```

The first path component identifies the question set, the second is the
semantic status, and the filename suffix identifies the attempted invariant.
Each file is expected to contain a student predicate `X` and oracle predicate
`XC` or `Xc`. `OVER` and `UNDER` directory labels are normalized to their full
names. Models are compared or pooled only within the same problem class and
invariant ID.

The current corpus spans 17 problem classes. Do not describe all 66,080 files
as evaluated pairs: 4,482 trivial raw-AST matches are deliberately excluded
from every current distance and ablation run.

## Reproducibility

Bounded artifact gates are available without touching historical result
directories:

```bash
./scripts/run_bounded_ci_java_tests.sh
./scripts/run_certificate_bundle_writer_tests.sh /tmp/acgn-certificate-check
./scripts/run_publication_manifest_tests.sh
./scripts/regenerate_distance_artifacts.sh \
  distance_results /tmp/acgn-paper-artifacts
./scripts/verify_imported_publication_snapshot.sh
git lfs fsck
```

The certificate runner includes a separate-JVM byte-determinism check,
an independently parsed two-source PAIR, a static test-only trust-pin ledger, a
verified parent-path fixture, and an exact real-source coverage census. The
publication-manifest test deliberately mutates a bound report and requires the
drift check to fail. Derived paper tables are written outside the frozen result
trees, whose 5,808 files are checked against relative manifest paths and hashes.

The closure rationale, defect map, bounded test record, and remaining
proof-export boundary are recorded in
[`docs/artifact-closure-audit-2026-08-19.md`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/artifact-closure-audit-2026-08-19.md).

The checked-in publication snapshot records:

- publication run ID `db9f89bf-0965-4d74-8080-d9191d5f1aec`;
- seven-arm run ID `6348d68d-a364-458f-b8ef-834101b8ace6`;
- clean source SHA `8ad5fead39b687d2cadc79b01ac27743c1ece990`;
- dataset SHA-256
  `d6741fbf4c4a9b3714d012d068f84cc918052f1f55211bf4d0443b990736a689`;
- Java 17.0.20, 16 workers, an 8 GiB heap cap, rule set
  `canonical-equivalences-v3-explicit-laws`, host/CPU metadata, schema versions, timestamps,
  and hashes of every generated arm and combined output.

The checked-in capability snapshot uses run ID
`57a6e527-6718-41fd-b53d-3f9c9bbb118d`, the same clean source SHA,
generated-dataset SHA-256
`898d8123ce12ee9a28cb106b801c4d3cb9e1c8aaa2644e0389aedd41e6fb49c3`,
and the same v3 rule set. Its arm manifests and generated-report hashes are
anchored by the capability
[`run-manifest.json`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/capability_benchmark/arms/run-manifest.json).

See [`run-manifest.json`](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/egraph_ablation/run-manifest.json) and the archived
[publication-run provenance](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/publication_runs/db9f89bf-0965-4d74-8080-d9191d5f1aec/README.md).
The archived run also stages the exact original experiment JAR as a release
asset candidate; its SHA-256 is
`a053e40e64faa2ecffb0f4999b57aa661eae51933d6daf93a95d973144a71abf`.

## Interpretation and Limits

- No complete paper-to-Java refinement or whole-artifact correctness result is
  established. The Java implementation has no general correctness or
  faithfulness assurance beyond the specifically bounded evidence identified
  in this README and its linked records.
- Canonical zero denotes equality accepted by the implemented rewrite system;
  the repository does not establish that every such acceptance is semantically
  sound for unbounded Alloy, and the rewrite system is not complete for Alloy
  equivalence.
- Dataset `CORRECT` labels come from SAT-based classification and are not
  produced by the distance engine.
- Semantic validation is bounded by each model's command scope and temporal
  bounds. Absence of a counterexample is evidence, not proof.
- Zhang-Shasha, Levenshtein, canonical, and Rewarder values use different
  representations and should not be compared as if their units were identical.
- Rewarder uses finite instance pools. Pool size and cache state are part of the
  experimental configuration.
- Baseline-arm wall time is parser-heavy; the Certificate-Integrated IR is dominated by
  certificate-bearing graph construction and orbit work. Structural byte
  estimates describe graph objects and are not substitutes for measured RSS.
- The ACGN learning/generation code is research infrastructure; some historical
  entry points, including the old RL frame, are retained for experiments rather
  than presented as a production API.

## Further Documentation

- [Current documentation map and historical evidence policy](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/README.md)
- [Iterative repair learning: search, model structure, scaling results and failure modes](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/repair-search/MULTISTEP-ITERATION-ANALYSIS.md)
- [Repair-learning negative results: evidence, possible causes, and research](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/repair-search/LEARNING-FAILURE-ANALYSIS.md)
- [CanDis architecture, APIs, runners, and generated outputs](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/documentation/README.md)
- [Ordered rewrite system and side conditions](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/documentation/REWRITE_SYSTEM.md)
- [Phase I exact-engine integration, invariants, faults, and reproduction](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/docs/theory-phase-i-artifact-integration.md)
- [Paired-distance summary](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/distance_results/summary.md)
- [Publication-run provenance](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/publication_runs/db9f89bf-0965-4d74-8080-d9191d5f1aec/README.md)
- [Augmented dataset summary](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/alloy4fun-augmented/summary.md)
- [Current seven-arm ablation report](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/egraph_ablation/summary.md)
- [Targeted capability benchmark](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/capability_benchmark/REPORT.md)
- [Canonical memory attribution](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/canonical_memory/REPORT.md)
- [Web explorer development, API, and IIS deployment guide](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/frontend/README.md)

## License

This repository is available under the [MIT License](https://github.com/AlexandervonWu/ACGN/blob/aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25/LICENSE).
