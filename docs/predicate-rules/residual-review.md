# Review of 476 positive structural distances

The paired stage at `9304b4e4` completed before the study stopped during ranking input parsing. On the same 19,081 correct paths, every earlier zero survived and 13,356 more pairs reached zero. The [476 remaining rows](residual-review.csv) were already positive at `2157a02f`. No recorded command match disappeared. Every one of these pairs passed the original exercise check.

Of the 476 distances, 126 rose, 26 fell and 324 stayed the same. In all 152 changes only the reference root was rewritten. Replacing that root alone reproduced the new score in each case. A shorter formula can be farther away in edit distance. For example, `2EbtAyho6Cz2PfkEC_inv4.als` compares a count with a nonemptiness test. Rewriting the reference to `Component = parts.Product` raised its distance from 7 to 21. The count can wrap at a larger scope. The structural engine retains an earlier equality when an independent simplification separates the two forms. It does not minimize all positive distances across every possible representative.

The CSV records the current path, disposition, structural proof for retained pairs or original command match for counterexamples, earlier and stopped scores, and the stopped reference rewrites. No saved path, label or distance selects a production rewrite.

## Retained pairs

| Pairs | Evidence for the structural step |
| ---: | --- |
| 41 | Count-free classifier laws on station rows and columns. Four are from inv3, one from inv4 and 36 from inv5. The selected signature is contained in the carrier. Comprehensions, two implication arms and distinct witnesses must identify the same field, direction and tuple multiplicity. |
| 46 | [12 past-time equivalences](proofs/PastPatterns.lean) hold at every observation time on arbitrary traces. |
| 82 | The resolved ordering instance supplies the line premise for 29 proofs. A separate ordering on another carrier cannot supply it. |
| 1 | An explicit model fact supplies coverage of the signal projection. |
| 1 | A declared singleton belongs to a different top-level signature, providing an atom outside the product carrier even without integers. |
| 2 | [Worker coverage and workstation paths](proofs/GeneralCount.lean) hold for every positive integer width. The proof uses singleton counting and the finite acyclic path conditions. |

The 173 pairs share structural forms without executing an exercise check. The order and coverage rules require their model facts. The positive-width rules require the integer profile to supply that premise.

## Pairs with counterexamples

The [move ledger](reclassified.csv) and [directional witnesses](directional-checks.jsonl.gz) include 303 corrections from this review. At scope 17 with four-bit integers, 241 pairs disagree. One additional pair fails at two bits and one admits an empty universe at zero bits. The remaining 60 have [21 refuted temporal generalizations](proofs/LaterTimeCounterexamples.lean). Their original initial-state equalities remain valid. An Alloy trace satisfying the original facts distinguishes each pair at step 1 or 2. These files are classified by disagreement at any observation time.

The two engines agreed on the 173 structural zeros and on positive distances for all 434 files moved across both reviews. This is targeted regression evidence. The stopped study supplies no final ranking or release result.
