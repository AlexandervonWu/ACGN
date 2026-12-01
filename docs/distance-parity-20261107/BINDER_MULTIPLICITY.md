# Binder multiplicity regression

The workspace compares Fast metric v49 and Certified repair metric v33. The published v3.5 results below were measured with v46/v31. Both score from their own representations. For a native match, the checker replays both selected programs, binds their costs to the independently computed scalar components and compares their actions in original binder coordinates. Temporal actions use the existing ordered block comparison.

## Results

The measured v3.5 engines replayed matching ordered native edits on 1,894,168 of 1,894,168 ranked student-to-reference pairs. The synthetic comparisons below exercise additional binder and range patterns. [Full-corpus results](../experimental-results/v3.5/README.md#native-replay) · [Synthetic results by graph shape](../experimental-results/v3.5/focused/graph-neighborhood.json) · [Why the widened rule changed zero natural ranking scores](../experimental-results/v3.5/binder-ranking/README.md)

All **3,876 directed comparisons** in the 360-predicate synthetic cohort replay as `MATCHED` and retain both engines’ v43/v28 component scores and ordered programs. The separate wider cohort now has **384 of 384 native matches**. The 340 prior matches retained their scores and programs, and all 44 former disagreements gained a source-checked replay. Fast’s score decreased on all 44 and Certified’s decreased on four.

### Dependent declaration replay in v49/v33

Both engines now replay the same ordered edits on all 720 graph comparisons. All 600 previous v48/v32 matches retain their four score components and both ordered programs. The other 120 directions gain verified traces, including all 52 previously unequal scores. The separate range holdout has 128 matches, including all 32 comparisons between directly nested and flat or nested scopes. Its 32 previous matches retain their scores and edits.

The temporal-import regression includes 480 directed comparisons with a restricted range `A-B` and 614 with wider prefixes. Fast v48 and Certified v32 matched on 400 restricted-range comparisons and 320 wider comparisons. They disagreed on ordered blocks in the remaining 80 and 294 comparisons respectively. Of these, 16 and 226 also differed in their score components. Fast v49 and Certified v33 matched in all 1,094 directions. The verifier reproduced both complete ordered programs and all four score components for each of the 720 prior matches. [Frozen Alloy expressions](../../scripts/binder-multiplicity/temporal-import-endpoints.json) · [Per-pair v48/v32 scores and program hashes](../../scripts/binder-multiplicity/temporal-import-v48.tsv)

For a homogeneous `all` or `some` prefix, each dependent declaration keeps its original range guard and the exact earlier occurrences the range reads. The native engines can present this guarded tuple in different coordinate orders while keeping each guard attached to its issuer. They first minimize declaration edits, then independently evaluate matrix edits for each eligible mapping. Original ordinals break ties. If the retained widths differ, the unmatched declarations pay explicit insertions or deletions. The checker ties the selected mapping to each native declaration and matrix program and to the original typed scopes. An imported temporal read must use the issuing phase’s paid correspondence.

Lean proves that this projection preserves the meaning of arbitrary-width dependent universal and existential scopes, including directly nested same-kind quantifiers. The selection proofs cover original-slot permutations, injections between unequal widths, paid gaps and the declaration-cost pruning rule. For registered binder reads, name-based and index-based lookup produce the same ordered update charges under any fixed partial map. The import proof characterizes the complete ordered list of descendant reads under the issuer-selected permutation and proves that deleted and inserted slots cannot acquire an inherited link. A substituted origin anywhere in the list fails replay. Equality of the independent Java matrix implementations on every Alloy input is a separate obligation. [Scope semantics](DependentCoScope.lean) · [Selection](DependentCoScopeSelection.lean) · [Unequal widths](DependentCoScopeGaps.lean) · [Pruning](DependentCoScopePruning.lean) · [Temporal imports](DependentCoScopeImports.lean)

The executable search has explicit time, size and receipt budgets. The arbitrary-width theorems describe the modeled scope and edit rules. A Java replay result requires two executed native traces on the actual input.

### Earlier checkpoints

At the v42/v27 checkpoint, 572 comparisons gained a checked replay in three groups.

- **336 flat ↔ temporal.** Both endpoints issue an independent prefix over the same carrier. Fast now uses the lexical multiplicity order within each issuing phase. The phase tree and inherited reads still determine where each declaration acts. All 336 Certified programs kept their original ordered blocks.
- **224 independent ↔ dependent domains.** A declaration such as `y: set x.r` contributes a membership guard to the matrix. Each arm replays its selected alignment against the original declaration, the slot it reads and the matrix action covering that guard. For `all x: one A, y: set A | x.r = y`, changing the range of `y` to `x` costs nine matrix edits. Changing it to `x.r` costs eleven. The declaration charge is zero in both directions.
- **12 unchanged dependent prefixes.** When the original dependency chain is the same, each binder retains its predecessor even at zero declaration cost. The four self-comparisons cost zero. Reversing the two matrix references costs two in the other eight directions.

### Multiplicity edits in wider dependent scopes (v46/v31)

A single Alloy quantifier can declare several variables whose ranges read earlier variables in that quantifier. When those ranges stay fixed, each changed multiplicity costs one on the original binder. This also applies to uniform changes such as seven `one` declarations becoming seven `set` declarations. The diagonal alignment must attain the minimum declaration cost. Both engines then evaluate the body under that fixed alignment, including the owners of unchanged declarations.

Above six binders, the checker admits a direct alignment when each declaration is distinguished by its exact carrier, source range and ordered list of already identified owners. This works for chains and for forks with distinguishable branches. Wider scopes with repeated sibling domains, changed ranges or a cheaper gapped alignment retain the previous replay boundary. The direct path accepts up to 64 retained binders. Certificate construction has its own resource limits, including the existing budget for typed renamings.

For example, consider `all a:one A, b:set a.r, c:lone b.r, d:set c.r, e:lone d.r, f:set e.r, g:one f.r`. With each binder live, changing `g` to `set f.r` costs one in each direction. Also changing the body read `g.s=a` to `g.s=b` costs one more. Each engine emits the original seven owner links in its replay.

### Changed dependent ranges and gapped declaration paths in v45/v30

Eight directed comparisons in the v44/v29 follow-up had different scores across engines. They are four Alloy pairs, each tested forward and backward. Each row below gives the same results in either direction.

- Changing two earlier variables used in declaration ranges cost 16 in Fast and 8 in Certified. Both now score **6**, from four multiplicity updates and two changed owner reads.
- Changing one input of a union in a range cost 17 and 9. Both now score **5**, from four multiplicity updates and one changed owner read.
- Changing the field in a range from `x.r` to `x.s` cost 17 and 8. Both now score **5**, from four multiplicity updates and one field update.
- Rotating `[one, set, lone, one]` to `[set, lone, one, set]` on a fixed fork cost 9 and 6. Both now score **10**, from two declaration edits and eight matrix edits. Previously both engines sorted the multiplicities and charged only one declaration edit.

The rotation illustrates the order in which CanDis chooses edits. It first minimizes declaration cost in original slot order. Deleting source slot 0 and inserting target slot 3 leaves three zero-cost pairs, `1→0`, `2→1`, and `3→2`. Replaying the matrix with those links costs eight. Four positional updates would leave the matrix unchanged, but their declaration cost exceeds the minimum of two. The regression oracle enumerates all 70 order-preserving partial mappings per direction and checks both native programs against the original reads, fields and guard owners.

#### Escalated tests at the v45/v30 checkpoint

The 720 directed graph comparisons include 160 v44/v29 native matches. Every one retained its score components and both ordered programs. Twenty-four of those matches also gained certificates tying the selected guard edits to the original declarations. Of the 560 prior refusals, 432 now have checked native programs. The number of unequal scores fell from 324 to 60. Both engines had previously agreed on 168 of the newly checkable cases. Replaying the original slots lowered 72 of those scores and raised 16.

The 128 refusals at that checkpoint comprised 48 comparisons with distinct source roots, 40 with indistinguishable siblings and 40 with indistinguishable siblings before a range change. In those three groups, respectively 20, 16 and 24 still have different scores. For example, `x: A` and `y: B` with `B in A` have different source domains but share a lowered carrier. Even with these two roots fixed, exchanging two children can tie editing their two range reads. The v45/v30 guard evidence did not uniquely identify the owners for that comparison.

Additional tests exercised 112 rotations of four- and five-binder graphs and 40 rotations of six-binder graphs. All 44 prior matches survived in the 112-case grid, another 44 matched, and six score disagreements remained on indistinguishable siblings. All 40 six-binder directions gained native matches. In 26 directions, declaration-minimal paths had different matrix costs, and the engines selected the lower one.

A separate 128-comparison holdout covered relational difference, projection order and nested scopes. All 16 prior matches kept their scores and programs, and 16 reordered unions gained a verified replay. The number of score disagreements fell from 64 to 56. They occurred in ranges under relational difference, ordered joins and cross-scope comparisons. The 138-comparison focused ranking sample and the 1,725-comparison escalated sample each reproduced the published scores and ordered native programs. Eight temporal comparisons in the escalated sample required reconstruction at the archived occurrence numbers. The historical ranking baseline for those two samples is the measured v3.4 JAR.

### Same-scope dependent declarations in v44/v29

The 44 v43/v28 disagreements in the wider cohort now replay as `MATCHED` in both directions. They represent 22 distinct pairs. The source ranges fix the owner correspondence in each pair. Each changed multiplicity costs one. Keeping the body costs zero matrix edits, and reversing the three owner reads in these fixtures costs three.

- The 16 chain comparisons each change three multiplicities. Eight cost 3 with the same body and eight cost 6 with the three changed reads.
- Four fork comparisons change one multiplicity and cost 1. Eight change two multiplicities and cost 2 or 5, with four comparisons at each cost.
- The other 16 fork comparisons change three multiplicities. Eight cost 3 and eight cost 6.

For example, both versions of the predicate below retain two distinct ranges that read `x`. Changing only the multiplicity of `x` costs one in both engines and both directions. Previously Fast scored this body 5 and Certified scored it 7.

```alloy
sig A { r, s: set A }
pred p { all x: some A, y: lone x, z: set x.s | x.r = y and z.s = x }
pred q { all x: set  A, y: lone x, z: set x.s | x.r = y and z.s = x }
```

For a flat `all` or `some` prefix with mixed multiplicities on at least one endpoint, the admission check uses the original declaration ranges, Alloy types, retained domain guards and the ordered occurrences of earlier binders in each range. It requires a unique correspondence between owners. A fork can qualify when its children read different fields, or when a later declaration distinguishes otherwise identical children. The diagonal path must also attain the minimum declaration edit cost after accounting for insertions and deletions. A tied diagonal can qualify when the source fixes the owners. A cheaper gapped path or indistinguishable siblings leave this rule inapplicable. New graphs and chains with more than two edits must originate in a single quantifier occurrence on each side. This rule covers up to six retained binders. Focused tests exercise four, five and six edits, and a seven-binder refusal.

In a separate 40-comparison test with four to six live binders, all 28 rigid graphs replayed with the expected declaration and body costs. The 12 other comparisons retained their prior refusal. Four had indistinguishable siblings, six changed the range expression or its owners, and two had a cheaper gapped path. Those last eight were the disagreements addressed in v45/v30. A second 40-case test allowed unused variables. Twenty previous refusals gained checked replays, and both existing matches kept their programs. In two newly matched directions, normalization retained three binders. Fast and Certified went from 11 and 9 to 7, with three declaration edits and four matrix edits.

### Wider temporal prefixes in v43/v28

All 3,876 original cohort pairs retained their v42/v27 score components and both ordered native programs. On a separate 384 distinct directed comparisons, 340 now have checked native matches. All 304 earlier matches retained both engines’ complete ordered programs and scores. The 36 additional matches comprise 28 with three independent binders inherited by a temporal child, and eight with two stable, distinct declaration ranges over the same carrier.

For example, both predicates below have the same `after` body and the same ranges. Changing the two multiplicities now costs exactly two declaration edits in both directions. Previously Fast scored the pair 2 and Certified scored it 5. Certified had charged three additional matrix edits after aligning the wrong pair of binder references.

```alloy
sig A { r: set A }
sig B in A {}
pred p { all x: one A, y: one (A-B) | after (x.r=y) }
pred q { all x: some A, y: lone (A-B) | after (x.r=y) }
```

The scorer can compare the original slot order when both endpoints retain the same issuing phase, ranges and inherited binders. Each engine scores and replays the selected presentation independently. At v43/v28, the wider cohort had 44 score disagreements recorded as `UNCHECKABLE`. Sixteen involved three paid edits along a dependency chain and 28 involved a fork where two binders read the same predecessor.

On the accepted build, all 138 comparisons across 12 complete published ranking pools reproduced the measured v3.4 scores and native programs (95 flat, 43 temporal). All eight pools with a tie for nearest reference kept the same tied references. Running both builds took 28 seconds.

At the v43/v28 checkpoint, two additional synthetic grids tested the limits of that change. In 480 two-binder comparisons with a retained range difference, 312 old mismatches gained a checked replay, 88 prior matches survived, and 80 old mismatches remained. Eight prior matches took a cheaper program. In 614 comparisons around the three-binder rule, 276 old mismatches gained a checked replay, 44 prior matches survived, and 294 old mismatches remained. Eighteen prior matches took a cheaper program. Neither grid introduced a score disagreement or changed a prior matched program at equal cost.

### Earlier scores and independent controls

The v41/v26 checkpoint had already repaired 672 v39 score disagreements, covering 336 pairs in both directions. Forty previously agreeing v39 scores also changed in that earlier repair. Thirty-six decreased and four increased from two to four when the source dependency required two declaration edits. All 1,776 v39 native matches survived. Of those, 1,768 kept their ordered programs and eight disjoint declarations with reversed bodies took a lower-cost alignment. The current regression still checks both historical fingerprints.

At that checkpoint the published ranking study used the frozen v3.4 JAR. The workspace checks covered the synthetic cohorts and the 938 recorded historical ranking replays. On the 1,480 auxiliary comparisons both engines retained all component costs and statuses, including both ordered programs on all 1,462 matches. At the v42/v27 checkpoint, the wider set had 304 matches, 36 mismatches and 44 refusals.

### Side effects at the v42/v27 checkpoint

- Across 1,536 binary flat ↔ temporal comparisons, all replayed as `MATCHED`. Fast corrected 128 earlier score disagreements. The 216 earlier matches retained their full native traces. In a further 230 three-binder temporal comparisons, Fast corrected 31 earlier score disagreements and all 230 matched.
- Across 2,048 binary independent ↔ dependent comparisons, Fast corrected 256 earlier score disagreements and all 2,048 matched. A separate set of 256 three-binder range changes kept every score. Ninety-six had a unique, unchanged declaration alignment and gained a checked replay. The other 160 stayed `UNCHECKABLE`.
- A 116-comparison three-binder chain test preserved all 58 earlier matched programs. Thirty-six unchanged-chain comparisons gained a checked replay and 22 rewired or forked chains stayed `UNCHECKABLE`. On four of the new matches, both engines' scores rose from two to three. For example, in `all x: set A, y: one x.r, z: one y.r`, changing `x.r=y and y.s=z` to `x.r=z and z.s=y` costs three matrix edits. The cheaper old alignment exchanged `y` and `z` even though `z` reads `y`.

## Patterns and regression controls

- **Independent `all` and `some` binders.** A change from `one, one` to `set, set` pays for both declarations. A source-authorized exchange on the `one` side can align a reversed body without a matrix charge. The controls include equal carriers, distinct carriers, and a changed domain.
- **Dependent domains.** In `all x: set A, y: lone x | x.r = y`, changing `y` to `set x` costs one in either direction. Position-preserving updates retain the chain of original domain owners. Swapping which cardinality belongs to `x` and `y` costs two, even when the sorted lists of cardinalities coincide.
- **Rigid quantifiers and retained locals.** A paid comparison can examine the two declaration orders of an independent adjacent pair. An intervening `one` or `lone` keeps its original position. The tests exercise changes on both sides of a barrier and reject orders that cross the barrier or substitute a different domain.
- **Grouped and disjoint declarations.** Each emitted binder carries its own charge. Changing `y` in `all disj x,z: one A, y: one A` to `set A` costs one. Changing the shared declaration of `x,z` to `set A` costs two. Their disjointness and the matrix guard remain part of the comparison.
- **Temporal owners.** An independent or guarded declaration prefix can reuse its issuing phase’s paid alignment wherever descendants import the same original binders. Tests exercise `after`, nested phases and branches, and reject a substituted owner or receipt.

## Dependent-domain example

This pair exchanges the cardinalities of an owner and its dependent and reverses two matrix references.

```alloy
sig A { r: set A }
pred p { all x: lone A, y: set x | y.r = x }
pred q { all x: set A, y: lone x | x.r = y }
```

Both directions cost four in the workspace, with two declaration updates and two matrix edits. Both v39 engines returned two after sorting the declarations, which hid the two updates. The original edge from `y` to its domain owner `x` rules out that alignment.

## Run a focused regression

For a binder change, run the focused Java tests, the independent eight-comparison source oracle and the Fast declaration-path regression. The last test replays all 32 directed cases that lacked a Fast declaration path in v3.5. For the eight directions where recovering a path widened the score gap, it enumerates source binder maps and checks both engines’ scores and ordered matrix edits against the minimum. It also rejects altered declaration evidence and checks the exact programs of nearby cases that already matched. The command checks the pinned libraries, compiles the workspace once and stops at the first failure. Use a fresh output directory, or omit the path to create one under the system temporary directory.

```sh
scripts/run_focused_binder_regression.sh /tmp/acgn-binders-quick
```

The eight score regressions involve four pairs tested in both directions. In two pairs, sorting the declarations by multiplicity made Certified charge four reads in an unchanged predicate body. Replaying the original declaration order costs five in both engines. In the other two pairs, Fast’s lexical order paired the wrong owners across dependent ranges. Exchanging the two projected singleton coordinates keeps every predicate-body edit and saves four range-guard edits, giving scores of 13 and 14. Each engine replays its full program. All eight directions now replay as `MATCHED`. The 54-direction path suite checks the recovered paths, both engines’ original-slot programs and forged receipts.

The output directory contains a log for each test, its elapsed time in `timing.tsv`, the native comparison receipts, the graph oracle’s results and the compiled classes. Reuse those classes for the following checks.

- The ranking sample covers all 138 student-to-reference comparisons in 12 selected v3.4 pools, including 95 flat and 43 temporal replays. The sampled submissions are distinct from the historical replay controls. The runner reads the original ranking and native ledgers from Git commit `9551f35d`.
- The wider cohort contains 384 distinct directed comparisons across 15 families. It checks both engines' full ordered programs on the 304 previous matches and the 36 repaired comparisons. For the 36, it independently derives the declaration charge from the Alloy multiplicities, checks which original slots each program links, and requires zero temporal and matrix cost. An unchanged body keeps its slots. In the reversed three-binder body, the all-`one` endpoint exchanges `x` and `y`. For the 44 repaired chain and fork comparisons it derives charges for declaration changes and original body reads, and checks both ordered programs against the source.
- The 720-comparison graph neighborhood varies source ranges, multiplicities, bodies, and universal or existential quantifiers. It requires equal scores and checked ordered edits in all 720 directions. It also verifies the score and program fingerprints of the 600 v48/v32 matches, the 592 enrolled by v3.5 and the 160 that already matched in v44/v29.
- The escalated natural sample selects a separate complete ranking for every model and error category by hashing submission paths. It covers 1,725 comparisons in 51 pools across all 17 models. For published temporal receipts with process-local variable numbers, the verifier checks the complete program and both source-owner tables against the archived capture, then reconstructs the literal published commitment.
- The original synthetic cohort covers 3,876 directed comparisons. It took 5 minutes 32 seconds with three workers on the accepted build while other regressions ran.

```sh
python3 -B scripts/verify_focused_ranking.py \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-ranking-sample
python3 -B scripts/verify_binder_multiplicity_cohort.py --wider \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-binder-wider
python3 -B scripts/verify_binder_multiplicity_cohort.py \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-binder-cohort
python3 -B scripts/binder-multiplicity/test_graph_neighborhood.py \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-graph-neighborhood
python3 -B scripts/binder-multiplicity/test_coscoped_stress.py \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-binder-stress
python3 -B scripts/binder-multiplicity/test_temporal_imports.py \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-temporal-imports
python3 -B scripts/verify_focused_ranking.py --escalated \
  --classes /tmp/acgn-binders-quick/classes --output /tmp/acgn-ranking-escalated
```

## Reproduce the cohort

From the repository root, run this command with JDK 17 and a fresh output path.

```sh
python3 scripts/verify_binder_multiplicity_cohort.py --output /tmp/acgn-binder-cohort
```

The workspace parity suite (`scripts/run_distance_parity_tests.sh --workspace`) also runs the focused guard, temporal presentation and dependent-declaration tests. These cover a duplicate explicit membership, a changed declaration owner, malformed matrix programs and a crossed phase boundary.

The cohort runner regenerates the 360 predicates and 3,876 directed pairs and checks both input digests. It independently scores and replays each pair, verifies all four score components against the v41/v26 baseline, checks each dependent range against its selected matrix action and fingerprints both programs on every pair. For temporal blocks it relabels positive parser-assigned occurrence identifiers by first appearance, preserving which entries share an occurrence across both arms.

To recheck saved evidence or exercise the verifier's rejection of equal-cost tampering, run

```sh
python3 scripts/verify_binder_multiplicity_cohort.py --verify-rows /tmp/acgn-binder-cohort
python3 scripts/binder-multiplicity/test_tied_program.py /tmp/acgn-binder-cohort
```
