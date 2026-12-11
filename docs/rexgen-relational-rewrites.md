# Relational Algebra Equivalences in CanDis v3.7 (RexGen / ABZ '18)

**CanDis v3.7** generalizes the static relational-algebra pruning rules (Table 1), syntactic containment tests (Table 2), and running-example identities from:

> Kaiyuan Wang, Allison Sullivan, Manos Koukoutos, Darko Marinov, and Sarfraz Khurshid.
> *Systematic Generation of Non-Equivalent Expressions for Relational Algebra.*
> In ABZ 2018, LNCS 10817, pp. 105–120, Springer, 2018.
> [DOI: 10.1007/978-3-319-91271-4_8](https://doi.org/10.1007/978-3-319-91271-4_8)

These four generalized production families (`R0-REL-035`–`R0-REL-038`)—together with their machine-checked **Lean 4.35.0** proofs and soundness guards—constitute the semantic diff of **CanDis v3.7 over v3.6**.

> **Quick links:**
> [v3.6 → v3.7 Impact](#impact-summary) ·
> [Algebraic Foundations & Soundness Guards](#foundations-and-guards) ·
> [Table 1 Coverage](#table-1-coverage) ·
> [Table 2 Containment Tests](#table-2-containment-tests) ·
> [Six Running Examples](#the-six-running-examples) ·
> [Lean Modules & Verification](#verification)

---

<a id="impact-summary"></a>

## From RexGen Pruning to Verified E-Graph Rewriting

RexGen (ABZ '18) introduced three pruning modes for bottom-up generation of non-equivalent relational expressions: **static pruning** (40+ algebraic rules in Table 1 + 8 syntactic containment approximations in Table 2), **dynamic pruning** (incremental scope-bounded Alloy Analyzer checks), and **modulo-instance pruning** (equivalence on AUnit test valuations). RexGen validated its static rules empirically by checking that dynamic pruning after `Static Pr.` matched `AC Pr.` across 12 Alloy models within finite scopes.

CanDis v3.7 adapts this relational-algebra theory to **unconditional canonicalization and slotted e-graph saturation**:
- Every equation is lifted from syntactic pruning patterns to **generalized, well-typed open expressions** (including results of earlier normalization rounds).
- Every rule and every counterexample to an unsound generalization is **proved in Lean 4.35.0** over arbitrary relation types and state universes.
- Model-specific or scope-bounded equivalences (such as RexGen's dynamic/modulo pruning or `Node->Node = univ->univ`) are **never** merged into unconditional structural keys; command-dependent equivalences remain isolated in the separate fixed-command layer.

### Measured Corpus Effect (v3.6 → v3.7)

| Metric (Alloy4Fun, 61,598 distinct-AST pairs / 181 pools) | v3.6 | v3.7 | Change |
| --- | ---: | ---: | ---: |
| Correct student–oracle structural zeros (`d = 0`) | 5,137 | **5,249** | **+112** (0 lost, 0 incorrect) |
| Within-pool direct reference zeros (132,032 pairs) | 19,271 | **19,938** | **+667** (0 lost) |
| Structural canonical forms (out of 4,496 unique ASTs) | 1,816 | **1,741** | **−75** (changed in 43/181 pools) |
| Fixed-command consolidated components | 1,743 | **1,684** | **−59** (changed in 26/181 pools) |
| Machine-checked rewrite-register scope | — | **66 Lean decls (11 modules)** | **89** bounded Java test entry points |

---

<a id="foundations-and-guards"></a>

## Algebraic Foundations and Soundness Guards

Let $P, Q$ be tuple sets of common arity, $R, S$ be relations, $R^\smile$ (`~R`) be converse, and $R\mathbin{;}S$ (`R.S`) be left-to-right relational join (consuming the last column of the left operand and the first column of the right operand). Write $I_U = \{(x,x) \mid x \in U\}$ for the identity relation on the current state's universe $U$, and $R^*_U = I_U \cup R^+$ for reflexive transitive closure in that state.

### Core Algebraic Laws Proved in Lean 4.35.0

- **Containment and difference (`RexGenSets.lean`):** If $P \subseteq Q$, then $P \cup Q = Q$, $P \cap Q = P$, and $P \setminus Q = \varnothing$. More generally, $Q \subseteq T \implies (P \setminus Q) \cup T = P \cup T$, and $P \subseteq Q \implies P \setminus (Q \cap T) = P \setminus T$ for tuples of any fixed arity.
- **Product, join, and converse (`RexGenJoins.lean`):** A common product factor distributes over union, intersection, and difference on the complementary coordinate. Composition distributes over union on either side. Converse reverses binary composition: $(R \mathbin{;} S)^\smile = S^\smile \mathbin{;} R^\smile$.
- **Positive paths and transitivity (`RexGenClosure.lean`, `RelationalAlgebra.lean`):** If $T$ is transitive, $T^+ = T$. Intersections of transitive relations and long-path compositions $R \mathbin{;} R^+$ are transitive, yielding $(R^+ \cap S^+)^+ = R^+ \cap S^+$ and $(R \mathbin{;} R^+)^+ = R \mathbin{;} R^+$.
- **Off-diagonal star invariance (`RelationalAlgebra.lean`, `RelativeRelation.lean`):** If every diagonal pair in $P \cap I_U$ lies in $R^+$, then $P \cap R^*_U = P \cap R^+$ (witnessed e.g. by $P = S^\smile$ with $S \subseteq R$). If two relations differ only on $I_U$, their stars on $U$ agree: $(R^*_U \setminus S)^*_U = (R^+ \setminus S)^*_U$ for arbitrary $S$, and $(R \setminus D)^*_U = (R \cup D)^*_U = R^*_U$ and $D^*_U = I_U$ for any $D \subseteq I_U$.
- **Heterogeneous domain/range projections (`RelationalAlgebra.lean`):** For $R \subseteq S$ and $R \subseteq A \times B$ (even with $A \ne B$), `R.(A.S) = R.B` and `(S.B).R = A.R`, because each $(x,y) \in R$ witnesses both $x \in A$ and $(x,y) \in S$.

### Five Soundness Boundaries Where Alloy Requires Extra Guards

Translating RexGen's printed identities into Alloy 6 revealed five critical soundness boundaries, each backed by Lean countermodels and Java regression controls:

| # | Boundary | Why Naive Rule Fails in Alloy | CanDis v3.7 Guard | Lean / Java Evidence |
| --- | --- | --- | --- | --- |
| 1 | **Converse of binary join** | `(r.s)~` reverses operand order; `(~r).(~s) ≠ ~(r.s)` in general | Orient strictly as `~(r.s) = (~s).(~r)` (`R0-REL-015`) | `Phase5SourceRules.lean`, `RexGenJoins.lean` |
| 2 | **Join–intersection factoring** | `A.r & A.s` can match different witnesses in `A`, whereas `A.(r & s)` requires one shared witness | Admit only when unary `A` has cardinality $\le 1$ (`R0-REL-036`) | `unrestricted_intersection_counterexample` (`RexGenJoins.lean`) |
| 3 | **State-relative universe $U$** | In temporal Alloy, mutable signatures (`var sig`) or primed relations (`A'`, `r'`) can contain atoms outside the observing state's `univ`, falsifying `A' in univ`, `r.(*r) = ^r`, and `(c->c) in d*` | Require endpoint/carrier support in the *observing state*; fixes five ablation arms (`v4`) + both production engines | `RelativeRelation.lean`, `missing_current_identity`, `stale_diagonal_counterexample`, [mutable-univ audit](experimental-results/v3.7/verification/mutable-univ.md) |
| 4 | **Callable actual arguments** | Alloy can pass `none` or a wider overlapping relation to a `one`-declared formal parameter, falsifying `x in none -> false` and `x in B -> true` | Derive nonemptiness/carrier bounds from actual-value evidence (quantifiers / static sigs), never bare callable formal annotations | `RelativeRelation.lean`, [open-actuals audit](experimental-results/v3.7/verification/open-actuals.md), `RexGenJoinsTest.java` |
| 5 | **Projected join-column support** | After tightening callable guards, opaque selectors lost column bounds on `c.grades.last` (12 pairs in `coursesOld/inv13`) | Recover surviving column bounds from every tuple of the supplying relation at the observing state | [`RexGenJoins.lean#L174`](section3-repair-audit/formal/RexGenJoins.lean#L174), `ProjectedJoinSupportTest.java` |

> **Known certificate-reader boundary:** A callable formal read beneath a temporal operator (e.g., `pred p[x:B] { after (x in univ) }` vs. `pred q[x:B] { no none }`, or an unused formal `x:A` alongside `all t:T, m:M | after (T.(t->m) in M)` on mutable signatures `T, M`) hits `An inherited repaired binding has no certified owner phase` during certified repair-projection lookup because root callable parameters have no entry in the quantified-prefix owner index. Fast Rewrite still returns a distance; Certificate-Integrated declines to emit a certified distance on that boundary.

---

<a id="table-1-coverage"></a>

## RexGen Table 1 Coverage

Row numbers follow main equations from top to bottom of Table 1 in Wang et al. (ABZ 2018, p. 111 / PDF p. 7); indented symmetric variants belong to their preceding row. `REL` abbreviates `R0-REL`. Full Lean declaration and Java test links live in [`rewrite-rule-traceability.tsv`](section3-repair-audit/rewrite-rule-traceability.tsv).

| Table 1 Rows | Pattern (Alloy Notation) | CanDis Rule Family | Guard / Restriction |
| --- | --- | --- | --- |
| **1–2, 9** | Associativity, commutativity, repeated union/intersection operands | `R0-CORE-017`–`019` | Licensed container ports (`Set`/`Bag`/`Seq`); join flattening requires interior arity $\ge 2$ |
| **3–6** | Inclusion absorption (`a+b=b`, `a&b=a`, `a-b=none`) & restored union (`(a-b)+b = a+b`) | `REL-021, 024, 026, 027, 032, 037` | Proved equal-arity containment (`Table 2`) and carrier support in both operand orders |
| **7** | Factoring (`×`, `&`, `.` over `+`, `&`) | `REL-002`–`004, 006, 036` | Union of joins factors unconditionally; **intersection of joins requires unary `lone`/`one` shared operand** (`REL-036`) |
| **8, 27** | Transpose through binary ops (`+`, `&`, `-`, `.`) | `REL-001, 015` | Distributes in order over `+`, `&`, `-`; **reverses operand order for binary join** (`~(r.(~s)) = s.(~r)`) |
| **10–16** | Difference laws (`a-(b+c)`, `a-(a&b)`, `a-(a-b)`, `a-(b-a)`, `(a+b)-a`, `(a op b)-(a op c)`, `(a&b)-c`) | `REL-005, 008`–`011, 025`–`027, 037` | Oriented toward a canonical form when guards match |
| **17, 37** | Product projection (`a.(a->b) = b`, `A.(A->b) = b`, mirrors) | `REL-036` | Unary nonempty boundary (`card(a) >= 1`), OR authenticated static primitive signature `A` bounding a column of every type alternative of `b` (handles empty `A` cleanly) |
| **18, 30** | Unary join with transpose (`a.(~r) = r.a`, `(~r).a = a.r`) | `REL-036` | `arity(a) = 1`, binary `r` |
| **19–21** | Full carrier with closures (`A.(*r) = A`, `A.(^r) = A.r`, mirrors) | `REL-036` | Actual carrier support checked (`subset` sigs may omit atoms of Alloy upper type); star requires current-state carrier `A` |
| **22–26** | Closure composition, nesting, double converse, converse–closure (`r.(*r)=^r`, `^(*r)=*r`, `*(^r)=*r`, `~~r=r`, `~(*r)=*(~r)`, `~(^r)=^(~r)`) | `REL-016, 035` | Mixed star products (`r.(*r)`, `(*r).r`) require endpoint support in the observing state's universe $U$ |
| **28** | Closure of binary product (`^(a->b) = a->b`) | `REL-035` | Unary operands `a`, `b` (including empty relations) |
| **29** | Join next to product (`a.(b->c) = (a.b)->c`, mirror) | `REL-036` | `arity(a) + arity(b) > 2` (prevents illegal zero-arity intermediate) |
| **31–34** | Path-length & closure composition (`(^r).r = r.(^r)`, `(^r).(^r) = r.(^r)`, `(*r).(*r) = *r`, `(*r).(^r) = ^r`) | `REL-035` | Both `(^r).r` and `(^r).(^r)` normalize to `r.(^r)` (paths of length $\ge 2$); star compositions require support at the endpoint adjacent to `*` |
| **35–36** | Disjoint difference on join boundary (`(a-b).(b->c) = none`, `a.((b-a)->c) = none`, mirrors) | `REL-036` | Disjoint boundary operands must be unary (higher-arity tuple disjointness does not prevent matching join columns) |

---

<a id="table-2-containment-tests"></a>

## RexGen Table 2 Containment Tests ($a \subseteq b$)

| # | RexGen Table 2 Test | CanDis Family | Implementation Evidence & Soundness Guard |
| --- | --- | --- | --- |
| **1** | $b \cong A,\; a : A$ | `REL-032, 037` | Authenticated full signature identity, parser-owned type ancestry, and temporal availability at the observing state |
| **2** | $a \cong b$ | `REL-020, 021` | Open-term matching respects each occurrence's typed slot map |
| **3** | $b \cong a \cup c$ or $c \cup a$ | `REL-021` | Structural member of union container |
| **4** | $a \cong b \cap c$ or $c \cap b$ | `REL-021` | Structural factor of intersection container |
| **5** | $a \cong b \setminus c$ | `REL-021` | Left operand of difference |
| **6** | $a \cong c^+,\; b \cong c^*$ | `REL-037` | Positive closure contained in reflexive closure (`positive_subset_reflexive`) |
| **7** | $a \cong c \mathbin{.} c \mathbin{.} \cdots \mathbin{.} c,\; b \cong c^+$ or $c^*$ | `REL-037` | Nonempty homogeneous binary join chain (`edge_subset_positive`, `join_subset_positive`) |
| **8** | $a \cong c \times c,\; b \cong d^*$, $\mathrm{card}(a) \le 1$, $\mathrm{arity}(c)=1$ | `REL-037` | Unary `one`/`lone` square lies on $I_U$ (`diagonal_subset_reflexive`, including empty `c`); atoms must belong to the star's observing universe $U$, and callable formal annotations alone do not supply the bound |

---

<a id="the-six-running-examples"></a>

## The Six Running Examples (ABZ '18 Section 2)

Page 4 of Wang et al. (ABZ 2018) lists six equivalences discovered by dynamic pruning on the directed-tree model (`sig Node { edges: set Node }`):

| ABZ '18 Section 2 Equivalence | CanDis v3.7 Status | Rule Family & Reason |
| --- | --- | --- |
| `(~edges).Node = Node.edges` | **Proved & admitted** | `R0-REL-036` (unary converse join) |
| `edges.(Node.edges) = edges.Node` | **Proved & admitted** | `R0-REL-038` (heterogeneous domain projection when both columns of `edges` lie in `Node`) |
| `(~edges)&(^edges) = (~edges)&(*edges)` | **Proved & admitted** | `R0-REL-038` (every diagonal pair of `~edges` is already in `^edges`) |
| `*((^edges)-edges) = *((*edges)-edges)` | **Proved & admitted** | `R0-REL-038` (inner closures differ only on $I_U$) |
| `^(edges.(^edges)) = edges.(^edges)` | **Proved & admitted** | `R0-REL-038` (long paths `r.(^r)` are already transitive) |
| `Node->Node = univ->univ` | **Intentionally NOT merged** | Depends on the single-signature assumption `Node = univ`; rejected unconditionally with a native Alloy countermodel |

This sixth example illustrates CanDis's core architectural boundary: finite-scope dynamic pruning or test-suite agreement cannot authorize an unconditional structural merge.

---

<a id="verification"></a>

## Lean 4.35.0 Modules and Verification

The four new production families reference **66 distinct Lean declarations** across 11 compiled rewrite-register modules (69 catalog rows: 24 shared ablation + 45 production-only), paired with **89 bounded Java test entry points** and separate SAT4J bounded checks.

| Lean 4.35.0 Module | Scope |
| --- | --- |
| [`RelationalAlgebra.lean`](section3-repair-audit/formal/RelationalAlgebra.lean) | Transitive intersections, off-diagonal star invariance, converse–star intersections, heterogeneous domain/range projections (`R0-REL-038`) |
| [`RelativeRelation.lean`](section3-repair-audit/formal/RelativeRelation.lean) | State-relative universe $U$, guarded `univ`/`none` membership, mutable-signature & open-call counterexamples |
| [`RexGenClosure.lean`](section3-repair-audit/formal/RexGenClosure.lean) | Closure composition, nesting, converse, identity, binary-product closure, and endpoint-support countermodels (`R0-REL-035`) |
| [`RexGenJoins.lean`](section3-repair-audit/formal/RexGenJoins.lean) | Product projection, unary converse joins, carrier images, singleton join-intersection factoring, projected join-column support (`R0-REL-036`) |
| [`RexGenSets.lean`](section3-repair-audit/formal/RexGenSets.lean) | Difference/restored-union rewrites, path-chain and diagonal subset witnesses, stale-diagonal counterexample (`R0-REL-037`) |

```bash
# Compile all 11 Lean 4.35.0 rewrite modules and check theorem dependencies
bash scripts/run_rewrite_rule_lean_checks.sh

# Run all 89 bounded Java test entry points (positives, guard failures, union-find checks)
bash scripts/run_bounded_ci_java_tests.sh
```

The default release runner selects the published **v3.7** JAR (`91d2e4dc`), and the manuscript reports the full v3.7 corpus, ablation, synthetic, and exhaustive native-replay measurements. To test local source edits, set `ACGN_PIPELINE=workspace`.

[Full v3.7 results & verifier](experimental-results/v3.7/README.md) · [Complete rewrite catalog](experimental-results/v3.7/canonicalization-rewrites.md) · [Traceability TSV](section3-repair-audit/rewrite-rule-traceability.tsv) · [Runner guide](../documentation/README.md) · [Manuscript sources](../paper/README.md)
