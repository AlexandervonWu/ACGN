# Relational algebra equivalences in CanDis v3.7

Kaiyuan Wang, Allison Sullivan, Manos Koukoutos, Darko Marinov and Sarfraz Khurshid give static pruning rules in Table 1 and eight sufficient tests for containment in Table 2 of *Systematic Generation of Non-equivalent Expressions for Relational Algebra* (ABZ 2018, LNCS 10817, pp. 105–120). CanDis uses the equations in its typed normalization and e-class saturation passes. Where the printed formula needs an extra premise or a change of operand order, the entries below give the version that was proved. [Published chapter](https://doi.org/10.1007/978-3-319-91271-4_8)

## Equations over relations

Let $P,Q$ be sets of tuples of a common arity. Let $R,S$ be relations, $R^\smile$ be converse, and $R\mathbin{;}S$ be composition in left-to-right order. For Alloy relations of higher arity, join consumes the last column on the left and the first on the right. Cartesian product concatenates tuples. The symbols below stand for arbitrary well-typed expressions, including subexpressions built by earlier rewrites.

- **Containment and difference.** If $P\subseteq Q$, then $P\cup Q=Q$, $P\cap Q=P$ and $P\setminus Q=\varnothing$. More generally, if $Q\subseteq T$, then $(P\setminus Q)\cup T=P\cup T$. If $P\subseteq Q$, then $P\setminus(Q\cap T)=P\setminus T$. These statements apply to tuples of any fixed width.
- **Product, join and converse.** A common product factor can be factored through union, intersection or difference on its other coordinate. Composition distributes over union on either side. Intersection requires a shared join witness, for instance an at-most-one unary boundary. Converse satisfies $(R\mathbin{;}S)^\smile=S^\smile\mathbin{;}R^\smile$.
- **Positive paths and transitivity.** $R^+$ relates the endpoints of paths of one or more edges. If $T$ is transitive, then $T^+=T$. An intersection of transitive relations is transitive, as is $R\mathbin{;}R^+$. Hence $(R^+\cap S^+)^+=R^+\cap S^+$ and $(R\mathbin{;}R^+)^+=R\mathbin{;}R^+$ even when $R$ and $S$ differ.
- **Reflexive paths and observation.** Write $I_U=\{(x,x)\mid x\in U\}$ and $R^*_U=I_U\cup R^+$. If every diagonal pair seen by $P\cap I_U$ belongs to $R^+$, then $P\cap R^*_U=P\cap R^+$. One witness is $P=S^\smile$ with $S\subseteq R$. If two relations differ only by pairs in $I_U$, their stars on $U$ agree. In particular, $(R^*_U\setminus S)^*_U=(R^+\setminus S)^*_U$ for **any** $S$, and $(R\setminus D)^*_U=(R\cup D)^*_U=R^*_U$ for every $D\subseteq I_U$. Such a $D$ also satisfies $D^*_U=I_U$. The matcher recognizes subrelations of the current identity through intersection, restriction, difference and union.
- **Endpoint support.** If the range of $R$ is contained in $U$, then $R\mathbin{;}R^*_U=R^+$. Domain support gives the mirror equation. The same range and domain conditions give $R^+\mathbin{;}R^*_U=R^+$ and $R^*_U\mathbin{;}R^+=R^+$ respectively. Either endpoint condition gives $R^*_U\mathbin{;}R^*_U=R^*_U$. In static relational algebra, taking $R\subseteq U\times U$ discharges both premises. In temporal Alloy, a primed edge can point to an atom absent from the current $U$. A single such edge can distinguish $R\mathbin{;}R^*_U$ from $R^+$.
- **Domain and range across different carriers.** Suppose $R\subseteq S$ and $R\subseteq A\times B$. In Alloy notation, `R.(A.S) = R.B` and `(S.B).R = A.R`. The domain and range carriers may differ. To see the first equation, take $(x,y)\in R$. Then $x\in A$ and $(x,y)\in S$, so $y\in A.S$. The mirror uses $y\in B$. Product projection uses a related witness condition: `A.(A->P) = P` whenever every tuple in $P$ guarantees an atom in the unary $A$.

A quantifier can establish a bound on the actual value it introduces. At a call site, Alloy can pass an empty relation or a wider relation that overlaps the declared signature. The formal parameter declaration alone therefore supplies neither a nonemptiness proof nor a carrier bound. For a universe test, the matcher also needs support in the state where it observes the relation. [Guarded membership laws and two-state counterexamples](section3-repair-audit/formal/RelativeRelation.lean)

A callable formal read beneath a temporal operator still has a certificate-reader boundary. For example, with `var sig A {}` and `sig B {}`, preparing the certified comparison of `pred p[x:B] { after (x in univ) }` with `pred q[x:B] { no none }` reaches `An inherited repaired binding has no certified owner phase`. The repair projection looks up inherited reads in the index of quantified-prefix owners. This root parameter has no entry there, so the comparison finishes without a certified distance.

The Lean statements quantify over relations and atom types. The executable matchers discharge sufficient premises from the available expression, slot, type and declaration evidence. [General algebra](section3-repair-audit/formal/RelationalAlgebra.lean) · [State-relative identity](section3-repair-audit/formal/RelativeRelation.lean) · [Set and subset laws](section3-repair-audit/formal/RexGenSets.lean) · [Join and product laws](section3-repair-audit/formal/RexGenJoins.lean) · [Path composition](section3-repair-audit/formal/RexGenClosure.lean)

## Table 1 coverage

The row numbers below count main equations from the top of Table 1. Indented symmetric cases belong to their preceding equation. Expressions use Alloy notation. In the rule IDs below, REL abbreviates the catalog prefix R0-REL. The catalog gives Lean declarations, Java methods and regression tests for each family. [Machine-checked catalog](section3-repair-audit/rewrite-rule-traceability.tsv)

- **Rows 1–2 and 9, association, commutation and repeated operands.** The existing R0-CORE-017–019 families flatten licensed operator instances, canonicalize commutative operands and deduplicate union or intersection. Product order and join order are significant. Join reassociation requires a valid intermediate relation and a licensed middle operand.
- **Rows 3–6, inclusion and restored union.** A proved inclusion absorbs a union or intersection operand, or reduces a difference to typed empty. Restoring the removed set in a union turns `(a-b)+b` into `a+b`. REL-021, 024, 026, 027, 032 and 037 cover the set and carrier cases, including both operand orders. Repetition of an existing summand also follows from the union's idempotence.
- **Row 7, factoring.** REL-002–004 handle product and intersection factors. REL-006 factors a shared operand out of a union of joins on either side. For an intersection of joins the printed formula needs a common witness. REL-036 allows it for a shared unary operand with at most one atom. For a counterexample to unrestricted factoring, take two distinct atoms in the shared set and use different atoms to reach the same target in the two relations.
- **Rows 8 and 27, transpose through a binary operation.** REL-001 distributes transpose through union, intersection and difference. REL-015 reverses the order of a binary join. Thus `~(r.(~s)) = s.(~r)`. The same-order join variants printed in these two rows have Lean counterexamples.
- **Rows 10–16, subtraction.** REL-005, 008–011, 025–027 and 037 cover successive removals, removing a repeated intersection factor, subtracting nested differences, subtracting a summand, factoring a shared product or intersection coordinate and moving difference across intersection. For instance, `a-(b-a)=a` and `a-(a-b)=a&b`. CanDis orients these laws toward a common expression when their guards match. Earlier rewrites in a surrounding expression can affect which patterns remain visible.
- **Rows 17 and 37, projection from a product.** REL-036 admits `a.(a->b)=b` and its mirror when the boundary is unary and proved nonempty. For row 37, the matcher can also prove projection when the boundary is an authenticated static primitive signature and every parser type alternative of the retained relation has a column bounded by that signature. Every retained tuple then supplies its own boundary witness, including the case where an empty boundary forces an empty retained relation.
- **Rows 18 and 30, unary joins with transpose.** With unary `a` and binary `r`, REL-036 admits both `a.(~r)=r.a` and `(~r).a=a.r`.
- **Rows 19–21, full carrier and paths.** REL-036 admits `A.(^r)=A.r` and its mirror when either endpoint of `r` is supported in `A`. For a current carrier `A`, range support gives `A.(*r)=A` and domain support gives `(*r).A=A`. A subset signature can omit atoms of its Alloy upper type, so the matcher checks the actual carrier.
- **Rows 22–26, composition, nesting and transpose of closures.** REL-035 admits `r.(*r)=^r` and its mirror. Nesting gives `^(*r)=*r` and `*(^r)=*r`. Double converse cancels, and REL-016 commutes converse with either closure. The identity part of star ranges over the universe at the state of evaluation. Mixed products require endpoint support there.
- **Row 28, closure of a product.** The positive closure of a binary rectangle `A->B` equals that rectangle, including when it is empty. REL-035 admits an ordinary product of two unary operands.
- **Row 29, join next to a product.** REL-036 moves `a.(b->c)` to `(a.b)->c` and handles the mirrored placement when the inner join has positive arity. Two unary boundary operands would produce an illegal zero-arity intermediate.
- **Rows 31–34, path length.** REL-035 normalizes `(^r).r` and `(^r).(^r)` to `r.(^r)`. Both sides require at least two edges. Two stars compose to one star when either endpoint of the relation is supported in the current universe. Composing star and positive closure requires support at the endpoint adjacent to the star.
- **Rows 35–36, difference on a join boundary.** REL-036 produces typed empty for `(a-b).(b->c)`, `a.((b-a)->c)` and their mirrors when the disjoint operands are unary. For tuples of higher arity, disjointness of whole tuples can coexist with matching join columns.

## Table 2 containment tests

1. An authenticated full signature contains relations supported by its actual carrier. CanDis checks signature identity or parser-owned type ancestry and temporal availability (REL-032, 037).
2. A relation contains itself. Matching an open term uses its occurrence's slot map (REL-020, 021).
3. Either summand is contained in a union (REL-021).
4. An intersection is contained in either factor (REL-021).
5. A difference is contained in its left operand (REL-021).
6. `^r` is contained in `*r` (REL-037).
7. A nonempty join chain made solely of the same binary relation is contained in its positive and reflexive closures. The proof appends paths at each matched join (REL-037).
8. The square of a unary relation with at most one atom lies on the identity diagonal of any binary relation's reflexive closure. The square’s atoms must belong to the universe at the state of the star. This also covers an empty square (REL-037). Authenticated one/lone signatures and live unary quantified declarations can supply the upper bound. A callable can receive an actual argument outside its formal parameter’s declared multiplicity, so that annotation alone cannot supply this evidence.

## The six running examples

Five of the six observations in section 2 have general proofs, with carrier bounds where needed. REL-036 covers unary converse. REL-038 covers intersection of a converse with star, star of a difference after removing the original edges, positive closure of paths of length at least two, and `r.(A.r)=r.A` when both columns of `r` lie in `A`. The sixth observation uses the example's assumption that `Node=univ`. CanDis retains distinct products for `Node->Node` and `univ->univ` in general. The native Alloy control supplies a countermodel. Finite-scope equivalence and agreement on a sample of instances do not authorize a global merge.

The complete release inventory also includes the earlier relational, Boolean, temporal and binder families. [Canonicalization beyond alpha-renaming and ACI](experimental-results/v3.7/canonicalization-rewrites.md)

## Verification

The Lean gate compiles the catalog with the repository's pinned Lean 4.35.0 and inspects the dependencies of its theorem declarations. The Java tests exercise the parsed Fast Rewrite and Certificate-Integrated paths, e-class retention and negative controls. SAT4J supplies bounded checks separate from the proofs. The implementation's guards are sufficient tests. A positive distance can remain when the available evidence does not establish a premise.

```sh
bash scripts/run_rewrite_rule_lean_checks.sh
bash scripts/run_bounded_ci_java_tests.sh
```

The ordinary release runner selects the published v3.6 JAR. To run from these v3.7 sources, set `ACGN_PIPELINE=workspace`. The v3.6 corpus measurements in the manuscript describe the published v3.6 rules. [Runner options](../documentation/README.md) · [Manuscript sources](../paper/README.md)
