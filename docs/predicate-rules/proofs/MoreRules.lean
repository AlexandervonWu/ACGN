-- Generated from the parsed trees of scripts/side_rules/more.txt.
-- Rebuild with python3 -B scripts/side_rules/ranked.py --extended --emit-lean
import RankedRules
namespace MoreRules
open RankedRules
variable {U : Type} (A B C D : U → Prop) (R S T V : U → U → Prop)
  (F : U → U → U → Prop)

-- middleSet 0   A.F.C in D
-- middleSet 1   F in A->D->C
theorem middleSet_1 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1 x2 x3, (F x1 x2 x3) → (A x1 ∧ (D x2 ∧ C x3))) := by grind

-- middleSet 2   all y:B, x:A, z:C | x->y->z in F implies y in D
theorem middleSet_2 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((F x2 x1 x3) → D x1)))) := by grind

-- middleSet 3   all x:A, y:B, z:C | x->y->z in F implies y in D
theorem middleSet_3 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((F x1 x2 x3) → D x2)))) := by grind

-- middleSet 4   all x:A, z:C, y:B | x->y->z in F implies y in D
theorem middleSet_4 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, B x3 → ((F x1 x3 x2) → D x3)))) := by grind

-- middleSet 5   all y:B, z:C, x:A | x->y->z in F implies y in D
theorem middleSet_5 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (∀ x3, A x3 → ((F x3 x1 x2) → D x1)))) := by grind

-- middleSet 6   all y:B, z:C | y->z in A.F implies y in D
theorem middleSet_6 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → ((∃ x3, A x3 ∧ (F x3 x1 x2)) → D x1))) := by grind

-- middleSet 7   all x:A | x.F.C in D
theorem middleSet_7 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → D x2)) := by grind

-- middleSet 8   all x:A, y:B | y in x.F.C implies y in D
theorem middleSet_8 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → D x2))) := by grind

-- middleSet 9   all x:A, y:B | some y.(x.F) implies y in D
theorem middleSet_9 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3)) → D x2))) := by grind

-- middleSet 10   all y:B, x:A | some y.(x.F) implies y in D
theorem middleSet_10 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → ((∃ x3, (F x2 x1 x3)) → D x1))) := by grind

-- middleSet 11   all x:A, y:B, z:C | y->z in x.F implies y in D
theorem middleSet_11 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((F x1 x2 x3) → D x2)))) := by grind

-- middleSet 12   all y:B, x:A, z:C | y->z in x.F implies y in D
theorem middleSet_12 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((F x2 x1 x3) → D x1)))) := by grind

-- middleSet 13   all y:B-D, x:A | no y.(x.F)
theorem middleSet_13 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, (B x1 ∧ ¬ D x1) → (∀ x2, A x2 → (¬ (∃ x3, (F x2 x1 x3))))) := by grind

-- middleSet 14   all x:A, y:B-D | no y.(x.F)
theorem middleSet_14 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, (B x2 ∧ ¬ D x2) → (¬ (∃ x3, (F x1 x2 x3))))) := by grind

-- middleSet 15   no A.F & (B-D)->C
theorem middleSet_15 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (¬ (∃ x1 x2, ((∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ ((B x1 ∧ ¬ D x1) ∧ C x2)))) := by grind

-- middleSet 16   no (B-D).(A.F)
theorem middleSet_16 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (¬ (∃ x1, (∃ x2, (B x2 ∧ ¬ D x2) ∧ (∃ x3, A x3 ∧ (F x3 x2 x1))))) := by grind

-- middleSet 17   no (B-D) & A.F.C
theorem middleSet_17 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (¬ (∃ x1, ((B x1 ∧ ¬ D x1) ∧ (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2)))) := by grind

-- middleSet 18   no F & A->(B-D)->C
theorem middleSet_18 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (¬ (∃ x1 x2 x3, ((F x1 x2 x3) ∧ (A x1 ∧ ((B x2 ∧ ¬ D x2) ∧ C x3))))) := by grind

-- middleSet 19   all x:A | x.F in D->C
theorem middleSet_19 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2 x3, (F x1 x2 x3) → (D x2 ∧ C x3))) := by grind

-- middleSet 20   A.F in D->C
theorem middleSet_20 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1 x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) → (D x1 ∧ C x2)) := by grind

-- middleSet 21   all y:B | some y.(A.F) implies y in D
theorem middleSet_21 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → ((∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2))) → D x1)) := by grind

-- middleSet 22   all y:B | y in A.F.C implies y in D
theorem middleSet_22 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, B x1 → ((∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1)) := by grind

-- middleSet 23   all x:A, z:C | (x.F).z in D
theorem middleSet_23 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) → D x1) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, (F x1 x3 x2) → D x3))) := by grind

-- middleCoverage 0   A.F.C = B
-- middleCoverage 1   B in A.F.C
theorem middleCoverage_1 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2)) := by grind

-- middleCoverage 2   all y:B | some y.(A.F)
theorem middleCoverage_2 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)))) := by grind

-- middleCoverage 3   all y:B | some (F.C).y
theorem middleCoverage_3 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (∃ x3, (F x2 x1 x3) ∧ C x3))) := by grind

-- middleCoverage 4   all y:B | y in A.F.C
theorem middleCoverage_4 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2)) := by grind

-- middleCoverage 5   all y:B | some x:A | y in x.F.C
theorem middleCoverage_5 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (A x2 ∧ (∃ x3, (F x2 x1 x3) ∧ C x3)))) := by grind

-- middleCoverage 6   all y:B | some x:A, z:C | x->y->z in F
theorem middleCoverage_6 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (A x2 ∧ (∃ x3, (C x3 ∧ (F x2 x1 x3)))))) := by grind

-- middleCoverage 7   all y:B | some x:A, z:C | y->z in x.F
theorem middleCoverage_7 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (A x2 ∧ (∃ x3, (C x3 ∧ (F x2 x1 x3)))))) := by grind

-- middleCoverage 8   all y:B | some x:A | some y.(x.F)
theorem middleCoverage_8 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (A x2 ∧ (∃ x3, (F x2 x1 x3))))) := by grind

-- middleCoverage 9   all y:B | some x:A | y in C.~(x.F)
theorem middleCoverage_9 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, (∃ x2, (∃ x3, A x3 ∧ (F x3 x1 x2)) ∧ C x2) ↔ B x1) ↔
    (∀ x1, B x1 → (∃ x2, (A x2 ∧ (∃ x3, C x3 ∧ (F x2 x1 x3))))) := by grind

-- pairProjection 0   all x:A | x.F.C in R.x
-- pairProjection 1   all x:A, y:B, z:C | y->z in x.F implies x->y in ~R
theorem pairProjection_1 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((F x1 x2 x3) → R x2 x1)))) := by grind

-- pairProjection 2   all x:A, y:B, z:C | y->z in x.F implies y->x in R
theorem pairProjection_2 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((F x1 x2 x3) → R x2 x1)))) := by grind

-- pairProjection 3   all x:A, y:B, z:C | x->y->z in F implies y->x in R
theorem pairProjection_3 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((F x1 x2 x3) → R x2 x1)))) := by grind

-- pairProjection 4   all y:B, x:A, z:C | x->y->z in F implies y->x in R
theorem pairProjection_4 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((F x2 x1 x3) → R x1 x2)))) := by grind

-- pairProjection 5   all y:B, z:C, x:A | x->y->z in F implies y->x in R
theorem pairProjection_5 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (∀ x3, A x3 → ((F x3 x1 x2) → R x1 x3)))) := by grind

-- pairProjection 6   all y:B, x:A | some y.(x.F) implies y->x in R
theorem pairProjection_6 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → ((∃ x3, (F x2 x1 x3)) → R x1 x2))) := by grind

-- pairProjection 7   all x:A, y:B | some y.(x.F) implies y->x in R
theorem pairProjection_7 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3)) → R x2 x1))) := by grind

-- pairProjection 8   all x:A, y:B | y in x.F.C implies y->x in R
theorem pairProjection_8 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1))) := by grind

-- pairProjection 9   ~(F.C) in R
theorem pairProjection_9 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1 x2, (∃ x3, (F x2 x1 x3) ∧ C x3) → R x1 x2) := by grind

-- pairProjection 10   F.C in ~R
theorem pairProjection_10 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1 x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1) := by grind

-- pairProjection 11   F in (~R)->C
theorem pairProjection_11 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, (∃ x3, (F x1 x2 x3) ∧ C x3) → R x2 x1)) ↔
    (∀ x1 x2 x3, (F x1 x2 x3) → (R x2 x1 ∧ C x3)) := by grind

-- uniqueThird 0   all y:B, x:A | lone y.(x.F)
-- uniqueThird 1   all x:A, y:B | lone z:C | y->z in x.F
theorem uniqueThird_1 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, (C x3 ∧ (F x1 x2 x3)) → (∀ x4, (C x4 ∧ (F x1 x2 x4)) → x4 = x3)))) := by grind

-- uniqueThird 2   all y:B, x:A | lone z:C | y->z in x.F
theorem uniqueThird_2 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (C x3 ∧ (F x2 x1 x3)) → (∀ x4, (C x4 ∧ (F x2 x1 x4)) → x4 = x3)))) := by grind

-- uniqueThird 3   all x:A, y:B | lone z:C | x->y->z in F
theorem uniqueThird_3 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, (C x3 ∧ (F x1 x2 x3)) → (∀ x4, (C x4 ∧ (F x1 x2 x4)) → x4 = x3)))) := by grind

-- uniqueThird 4   all y:B, x:A | lone z:C | x->y->z in F
theorem uniqueThird_4 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (C x3 ∧ (F x2 x1 x3)) → (∀ x4, (C x4 ∧ (F x2 x1 x4)) → x4 = x3)))) := by grind

-- uniqueThird 5   all x:A, y:B, z:C, w:C | y->z in x.F and y->w in x.F implies z=w
theorem uniqueThird_5 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → (∀ x4, C x4 → (((F x1 x2 x3) ∧ (F x1 x2 x4)) → (x3 = x4)))))) := by grind

-- uniqueThird 6   all y:B, x:A, z:C, w:C | x->y->z in F and x->y->w in F implies z=w
theorem uniqueThird_6 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, C x3 → (∀ x4, C x4 → (((F x2 x1 x3) ∧ (F x2 x1 x4)) → (x3 = x4)))))) := by grind

-- uniqueThird 7   all x:A, y:B | lone y.(x.F)
theorem uniqueThird_7 (_h0 : ∀ x y z, F x y z → C z) :
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, (F x2 x1 x3) → (∀ x4, (F x2 x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, (F x1 x2 x3) → (∀ x4, (F x1 x2 x4) → x4 = x3)))) := by grind

-- ternaryWitness 0   all t:D | some t.R.F
-- ternaryWitness 1   all t:D | some x:A, z:C, y:B | t->x in R and x->y->z in F
theorem ternaryWitness_1 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (A x2 ∧ (∃ x3, (C x3 ∧ (∃ x4, (B x4 ∧ (R x1 x2 ∧ (F x2 x4 x3))))))))) := by grind

-- ternaryWitness 2   all t:D | some x:A, y:B, z:C | t->x in R and x->y->z in F
theorem ternaryWitness_2 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (A x2 ∧ (∃ x3, (B x3 ∧ (∃ x4, (C x4 ∧ (R x1 x2 ∧ (F x2 x3 x4))))))))) := by grind

-- ternaryWitness 3   all t:D | some y:B, x:A, z:C | t->x in R and x->y->z in F
theorem ternaryWitness_3 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (B x2 ∧ (∃ x3, (A x3 ∧ (∃ x4, (C x4 ∧ (R x1 x3 ∧ (F x3 x2 x4))))))))) := by grind

-- ternaryWitness 4   all t:D | some x:A | t->x in R and (some z:C, y:B | x->y->z in F)
theorem ternaryWitness_4 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (A x2 ∧ (R x1 x2 ∧ (∃ x3, (C x3 ∧ (∃ x4, (B x4 ∧ (F x2 x4 x3))))))))) := by grind

-- ternaryWitness 5   all t:D | some x:A | t->x in R and (some y:B, z:C | x->y->z in F)
theorem ternaryWitness_5 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (A x2 ∧ (R x1 x2 ∧ (∃ x3, (B x3 ∧ (∃ x4, (C x4 ∧ (F x2 x3 x4))))))))) := by grind

-- ternaryWitness 6   all t:D | some x:A | t->x in R and some x.F
theorem ternaryWitness_6 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (A x2 ∧ (R x1 x2 ∧ (∃ x3 x4, (F x2 x3 x4)))))) := by grind

-- ternaryWitness 7   all t:D | some x:t.R | some x.F
theorem ternaryWitness_7 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (R x1 x2 ∧ (∃ x3 x4, (F x2 x3 x4))))) := by grind

-- ternaryWitness 8   all t:D | some t.R & (F.C).B
theorem ternaryWitness_8 (_h0 : ∀ x y z, F x y z → A x) (_h1 : ∀ x y z, F x y z → B y) (_h2 : ∀ x y z, F x y z → C z) :
    (∀ x1, D x1 → (∃ x2 x3, (∃ x4, R x1 x4 ∧ (F x4 x2 x3)))) ↔
    (∀ x1, D x1 → (∃ x2, (R x1 x2 ∧ (∃ x3, (∃ x4, (F x2 x3 x4) ∧ C x4) ∧ B x3)))) := by grind

-- inducedEdges 0   all x:A, y:B | y in (x.F).C implies R.x->y in S
-- inducedEdges 1   all y:B, x:A | (some z:C | x->y->z in F) implies (all t:B | t->x in R implies t->y in S)
theorem inducedEdges_1 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → ((∃ x3, (C x3 ∧ (F x2 x1 x3))) → (∀ x4, B x4 → (R x4 x2 → S x4 x1))))) := by grind

-- inducedEdges 2   all y:B, t:B, x:A | (some z:C | x->y->z in F) and t->x in R implies t->y in S
theorem inducedEdges_2 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → (((∃ x4, (C x4 ∧ (F x3 x1 x4))) ∧ R x2 x3) → S x2 x1)))) := by grind

-- inducedEdges 3   all t:B, y:B, x:A | (some z:C | x->y->z in F) and t->x in R implies t->y in S
theorem inducedEdges_3 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → (((∃ x4, (C x4 ∧ (F x3 x2 x4))) ∧ R x1 x3) → S x1 x2)))) := by grind

-- inducedEdges 4   all x:A, z:C, t:B, y:B | t->x in R and x->y->z in F implies t->y in S
theorem inducedEdges_4 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, B x3 → (∀ x4, B x4 → ((R x3 x1 ∧ (F x1 x4 x2)) → S x3 x4))))) := by grind

-- inducedEdges 5   all x:A, z:C, y:B, t:B | t->x in R and x->y->z in F implies t->y in S
theorem inducedEdges_5 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, B x3 → (∀ x4, B x4 → ((R x4 x1 ∧ (F x1 x3 x2)) → S x4 x3))))) := by grind

-- inducedEdges 6   all y:B, x:A, z:C | x->y->z in F implies (all t:B | t->x in R implies t->y in S)
theorem inducedEdges_6 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((F x2 x1 x3) → (∀ x4, B x4 → (R x4 x2 → S x4 x1)))))) := by grind

-- inducedEdges 7   all t:B, y:B, x:A, z:C | x->y->z in F and t->x in R implies t->y in S
theorem inducedEdges_7 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → (∀ x4, C x4 → (((F x3 x2 x4) ∧ R x1 x3) → S x1 x2))))) := by grind

-- inducedEdges 8   all y:B, t:B, x:A, z:C | x->y->z in F and t->x in R implies t->y in S
theorem inducedEdges_8 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → (∀ x4, C x4 → (((F x3 x1 x4) ∧ R x2 x3) → S x2 x1))))) := by grind

-- inducedEdges 9   all y:B, x:A, t:B | (some z:C | x->y->z in F) and t->x in R implies t->y in S
theorem inducedEdges_9 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∀ x3, B x3 → (((∃ x4, (C x4 ∧ (F x2 x1 x4))) ∧ R x3 x2) → S x3 x1)))) := by grind

-- inducedEdges 10   all y:B, t:B, x:A | (some z:C | x->y->z in F) implies (t->x in R implies t->y in S)
theorem inducedEdges_10 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → ((∃ x4, (C x4 ∧ (F x3 x1 x4))) → (R x2 x3 → S x2 x1))))) := by grind

-- inducedEdges 11   all t:B, y:B, x:A | (some z:C | x->y->z in F) implies (t->x in R implies t->y in S)
theorem inducedEdges_11 (_h0 : ∀ x y, R x y → B x) (_h1 : ∀ x y z, F x y z → C z) :
    (∀ x1, A x1 → (∀ x2, B x2 → ((∃ x3, (F x1 x2 x3) ∧ C x3) → (∀ x4 x5, (R x4 x1 ∧ (x5 = x2)) → S x4 x5)))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, A x3 → ((∃ x4, (C x4 ∧ (F x3 x2 x4))) → (R x1 x3 → S x1 x2))))) := by grind

-- restrictedSources 0   (all y:C | some R.y) and (all y:C | R.y in B)
-- restrictedSources 1   (all x:A-B | no x.R) and (all y:C | some x:B | x->y in R)
theorem restrictedSources_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 → (∃ x4, (B x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 2   (all x:A-B | x.R=none) and (all y:C | y in B.R)
theorem restrictedSources_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (∀ x2, R x1 x2 ↔ False)) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 3   (all x:A | some x.R implies x in B) and (all y:C | y in A.R)
theorem restrictedSources_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → ((∃ x2, R x1 x2) → B x1)) ∧ (∀ x3, C x3 → (∃ x4, A x4 ∧ R x4 x3))) := by grind

-- restrictedSources 4   (all x:A, y:C | x->y in R implies x in B) and (all y:C | some x:A | x->y in R)
theorem restrictedSources_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → B x1))) ∧ (∀ x3, C x3 → (∃ x4, (A x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 5   (all y:C, x:A | x->y in R implies x in B) and (all y:C | some x:A | x->y in R)
theorem restrictedSources_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, C x1 → (∀ x2, A x2 → (R x2 x1 → B x2))) ∧ (∀ x3, C x3 → (∃ x4, (A x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 6   (all x:A, y:C | x->y in R implies x in B) and (all y:C | some x:B | x->y in R)
theorem restrictedSources_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → B x1))) ∧ (∀ x3, C x3 → (∃ x4, (B x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 7   (all x:A-B | no x.R) and (all y:C | some x:A | x->y in R)
theorem restrictedSources_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 → (∃ x4, (A x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 8   (all x:A-B | no x.R) and (all y:C | y in B.R)
theorem restrictedSources_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 9   (all x:A-B | no x.R) and (all y:C | some R.y)
theorem restrictedSources_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedSources 10   (all x:A-B | no x.R) and (C = B.R)
theorem restrictedSources_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 ↔ (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 11   (all x:A-B | no x.R) and (C in B.R)
theorem restrictedSources_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 12   (all x:A-B | no x.R) and (C = A.R)
theorem restrictedSources_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) ∧ (∀ x3, C x3 ↔ (∃ x4, A x4 ∧ R x4 x3))) := by grind

-- restrictedSources 13   (all x:A | x !in B implies no x.R) and (all y:C | some x:B | x->y in R)
theorem restrictedSources_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → ((¬ B x1) → (¬ (∃ x2, R x1 x2)))) ∧ (∀ x3, C x3 → (∃ x4, (B x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 14   (all x:A | x !in B implies no x.R) and (all y:C | some R.y)
theorem restrictedSources_14 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → ((¬ B x1) → (¬ (∃ x2, R x1 x2)))) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedSources 15   (all x:A | some x.R implies x in B) and (all y:C | some R.y)
theorem restrictedSources_15 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → ((∃ x2, R x1 x2) → B x1)) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedSources 16   (all x:A | some x.R implies x in B) and (all y:C | some x:B | x->y in R)
theorem restrictedSources_16 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, A x1 → ((∃ x2, R x1 x2) → B x1)) ∧ (∀ x3, C x3 → (∃ x4, (B x4 ∧ R x4 x3)))) := by grind

-- restrictedSources 17   (all y:C | some x:B | x->y in R) and (all y:C | R.y in B)
theorem restrictedSources_17 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) := by grind

-- restrictedSources 18   (all y:C | some x:B | x->y in R) and (R.C in B)
theorem restrictedSources_18 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ∧ (∀ x3, (∃ x4, R x3 x4 ∧ C x4) → B x3)) := by grind

-- restrictedSources 19   (all y:C | some R.y) and (R in B->C)
theorem restrictedSources_19 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3 x4, R x3 x4 → (B x3 ∧ C x4))) := by grind

-- restrictedSources 20   (no (A-B).R) and (C=B.R)
theorem restrictedSources_20 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 ↔ (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 21   (no (A-B).R) and (C in B.R)
theorem restrictedSources_21 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedSources 22   (no (A-B).R) and (C=A.R)
theorem restrictedSources_22 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 ↔ (∃ x4, A x4 ∧ R x4 x3))) := by grind

-- homogeneousImages 0   all x:R.B | x.R in B
-- homogeneousImages 1   all x:A | x.R in B or x.R in C-B
theorem homogeneousImages_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∀ x2, R x1 x2 → B x2) ∨ (∀ x3, R x1 x3 → (C x3 ∧ ¬ B x3)))) := by grind

-- homogeneousImages 2   all x:A | (some y:B | x->y in R) implies (all z:C | x->z in R implies z in B)
theorem homogeneousImages_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (B x2 ∧ R x1 x2)) → (∀ x3, C x3 → (R x1 x3 → B x3)))) := by grind

-- homogeneousImages 3   all y:C | y in B implies (R.y).R in B
theorem homogeneousImages_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, C x1 → (B x1 → (∀ x2, (∃ x3, R x3 x1 ∧ R x3 x2) → B x2))) := by grind

-- homogeneousImages 4   all y:B | (R.y).R in B
theorem homogeneousImages_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, B x1 → (∀ x2, (∃ x3, R x3 x1 ∧ R x3 x2) → B x2)) := by grind

-- homogeneousImages 5   all x:A, w:A, y:B | x->y in R implies (all z:C | x->z in R implies z in B)
theorem homogeneousImages_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, B x3 → (R x1 x3 → (∀ x4, C x4 → (R x1 x4 → B x4)))))) := by grind

-- homogeneousImages 6   all x:A, y:B, z:C | x->y in R implies (x->z in R implies z in B)
theorem homogeneousImages_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → (R x1 x2 → (R x1 x3 → B x3))))) := by grind

-- homogeneousImages 7   all x:A, y:B, z:C | x->y in R and x->z in R implies z in B
theorem homogeneousImages_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((R x1 x2 ∧ R x1 x3) → B x3)))) := by grind

-- homogeneousImages 8   all x:A | some x.R & B implies x.R-B = none
theorem homogeneousImages_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∀ x3, (R x1 x3 ∧ ¬ B x3) ↔ False))) := by grind

-- homogeneousImages 9   all x:A | no x.R & B or no x.R - B
theorem homogeneousImages_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ ¬ B x3))))) := by grind

-- homogeneousImages 10   all x:A | (some x.R & B) implies (all y:C | x->y in R implies y in B)
theorem homogeneousImages_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∀ x3, C x3 → (R x1 x3 → B x3)))) := by grind

-- homogeneousImages 11   all x:A | (some x.R & B) implies (all y:x.R | y in B)
theorem homogeneousImages_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∀ x3, R x1 x3 → B x3))) := by grind

-- homogeneousImages 12   all x:A, y:B | x->y in R implies (all z:x.R | z in B)
theorem homogeneousImages_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∀ x3, R x1 x3 → B x3)))) := by grind

-- homogeneousImages 13   all y:B, x:A | x->y in R implies (all z:C | x->z in R implies z in B)
theorem homogeneousImages_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → (∀ x3, C x3 → (R x2 x3 → B x3))))) := by grind

-- homogeneousImages 14   all x:A, y:B | x->y in R implies no x.R-B
theorem homogeneousImages_14 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (¬ (∃ x3, (R x1 x3 ∧ ¬ B x3)))))) := by grind

-- homogeneousImages 15   all x:A | some x.R-B implies no x.R & B
theorem homogeneousImages_15 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ ¬ B x2)) → (¬ (∃ x3, (R x1 x3 ∧ B x3))))) := by grind

-- homogeneousImages 16   all x:A | some x.R & B implies no x.R & (C-B)
theorem homogeneousImages_16 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (¬ (∃ x3, (R x1 x3 ∧ (C x3 ∧ ¬ B x3)))))) := by grind

-- homogeneousImages 17   all x:A | no x.R & B or no x.R & (C-B)
theorem homogeneousImages_17 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ (C x3 ∧ ¬ B x3)))))) := by grind

-- homogeneousImages 18   all x:A | x.R & B = none or x.R in B
theorem homogeneousImages_18 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∀ x2, (R x1 x2 ∧ B x2) ↔ False) ∨ (∀ x3, R x1 x3 → B x3))) := by grind

-- homogeneousImages 19   all x:A | x.R & B = x.R or no x.R & B
theorem homogeneousImages_19 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∀ x2, (R x1 x2 ∧ B x2) ↔ R x1 x2) ∨ (¬ (∃ x3, (R x1 x3 ∧ B x3))))) := by grind

-- homogeneousImages 20   all x:A, y:C, z:C | x->y in R and x->z in R implies (y in B iff z in B)
theorem homogeneousImages_20 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, C x3 → ((R x1 x2 ∧ R x1 x3) → (B x2 ↔ B x3))))) := by grind

-- homogeneousImages 21   all x:A | all y:x.R, z:x.R | y in B iff z in B
theorem homogeneousImages_21 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → (B x2 ↔ B x3)))) := by grind

-- composedExceptions 0   all x:A | x.R-B in x.S.T
-- composedExceptions 1   all x:A, y:C | (x->y in R implies y in B) or y in x.S.T
theorem composedExceptions_1 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → B x2) ∨ (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- composedExceptions 2   all x:A, y:C | (x->y in R implies y in x.S.T) or y in B
theorem composedExceptions_2 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → (∃ x3, S x1 x3 ∧ T x3 x2)) ∨ B x2))) := by grind

-- composedExceptions 3   all x:A, y:C | x->y in R implies ((some z:D | z->y in T and x->z in S) or y in B)
theorem composedExceptions_3 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → ((∃ x3, (D x3 ∧ (T x3 x2 ∧ S x1 x3))) ∨ B x2)))) := by grind

-- composedExceptions 4   all x:A, y:C | (x->y in R implies y in B) or (some z:D | x->z in S and z->y in T)
theorem composedExceptions_4 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → B x2) ∨ (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 5   all x:A, y:C | x->y in R implies (y in B or y in x.S.T)
theorem composedExceptions_5 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x2 ∨ (∃ x3, S x1 x3 ∧ T x3 x2))))) := by grind

-- composedExceptions 6   all x:A, y:C | x->y in R implies (y in B or x in S.T.y)
theorem composedExceptions_6 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x2 ∨ (∃ x3, S x1 x3 ∧ T x3 x2))))) := by grind

-- composedExceptions 7   all y:C, x:A | y !in B and x->y in R implies (some z:D | x->z in S and z->y in T)
theorem composedExceptions_7 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, C x1 → (∀ x2, A x2 → (((¬ B x1) ∧ R x2 x1) → (∃ x3, (D x3 ∧ (S x2 x3 ∧ T x3 x1)))))) := by grind

-- composedExceptions 8   all x:A, y:C | y !in B and x->y in R implies (some z:D | x->z in S and z->y in T)
theorem composedExceptions_8 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (((¬ B x2) ∧ R x1 x2) → (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 9   all y:C-B, x:A | x->y in R implies (some z:D | x->z in S and z->y in T)
theorem composedExceptions_9 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, (C x1 ∧ ¬ B x1) → (∀ x2, A x2 → (R x2 x1 → (∃ x3, (D x3 ∧ (S x2 x3 ∧ T x3 x1)))))) := by grind

-- composedExceptions 10   all x:A, y:C-B | x->y in R implies (some z:D | x->z in S and z->y in T)
theorem composedExceptions_10 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (C x2 ∧ ¬ B x2) → (R x1 x2 → (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 11   all x:A, y:C | x->y in R implies y in B+x.S.T
theorem composedExceptions_11 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x2 ∨ (∃ x3, S x1 x3 ∧ T x3 x2))))) := by grind

-- composedExceptions 12   all x:A, y:C | x->y in R implies (y !in B implies y in x.S.T)
theorem composedExceptions_12 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → ((¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))))) := by grind

-- composedExceptions 13   all x:A, y:C | x->y in R implies (y in B or (some z:x.S | z->y in T))
theorem composedExceptions_13 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x2 ∨ (∃ x3, (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 14   all x:A, y:x.R | y !in B implies (some z:D | x->z in S and z->y in T)
theorem composedExceptions_14 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((¬ B x2) → (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 15   all x:A, y:x.R-B | some z:D | x->z in S and z->y in T
theorem composedExceptions_15 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2))))) := by grind

-- composedExceptions 16   all x:A, y:x.R | y in B or (some z:D | x->z in S and z->y in T)
theorem composedExceptions_16 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x2 ∨ (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- composedExceptions 17   all x:A, y:x.R | y in x.S.T+B
theorem composedExceptions_17 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((∃ x3, S x1 x3 ∧ T x3 x2) ∨ B x2))) := by grind

-- composedExceptions 18   all x:A | no x.R-B-x.S.T
theorem composedExceptions_18 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, ((R x1 x2 ∧ ¬ B x2) ∧ ¬ (∃ x3, S x1 x3 ∧ T x3 x2))))) := by grind

-- composedAlternatives 0   all x:A, y:x.R & B | y in x.(S+T).V
-- composedAlternatives 1   all x:A, y:B | x->y in R implies (y in x.S.V or y in x.T.V)
theorem composedAlternatives_1 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → ((∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2))))) := by grind

-- composedAlternatives 2   all y:B, x:A | x->y in R implies (y in x.S.V or y in x.T.V)
theorem composedAlternatives_2 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → ((∃ x3, S x2 x3 ∧ V x3 x1) ∨ (∃ x4, T x2 x4 ∧ V x4 x1))))) := by grind

-- composedAlternatives 3   all x:A, y:x.R | y in B implies (y in x.S.V or y in x.T.V)
theorem composedAlternatives_3 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x2 → ((∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2))))) := by grind

-- composedAlternatives 4   all x:A, y:B | x->y in R implies (some z:D | z->y in V and z in x.S+x.T)
theorem composedAlternatives_4 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (D x3 ∧ (V x3 x2 ∧ (S x1 x3 ∨ T x1 x3))))))) := by grind

-- composedAlternatives 5   all x:A, y:B | x->y in R implies (some z:D | z->y in V and z in x.(S+T))
theorem composedAlternatives_5 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (D x3 ∧ (V x3 x2 ∧ (S x1 x3 ∨ T x1 x3))))))) := by grind

-- composedAlternatives 6   all x:A, y:B | x->y in R implies y in x.S.V + x.T.V
theorem composedAlternatives_6 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → ((∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2))))) := by grind

-- composedAlternatives 7   all x:A, y:B | x->y in R implies y in (x.S+x.T).V
theorem composedAlternatives_7 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2)))) := by grind

-- composedAlternatives 8   all x:A | x.R & B in x.(S+T).V
theorem composedAlternatives_8 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) := by grind

-- composedAlternatives 9   all x:A, y:x.R & B | y in x.S.V or y in x.T.V
theorem composedAlternatives_9 (_h0 : ∀ x y, S x y → D y) (_h1 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → ((∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2)))) := by grind

-- selectedCoverage 0   all y:C | some B & R.y
-- selectedCoverage 1   C in B.R
theorem selectedCoverage_1 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ↔
    (∀ x1, C x1 → (∃ x2, B x2 ∧ R x2 x1)) := by grind

-- selectedCoverage 2   all y:C | y in B.R
theorem selectedCoverage_2 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ↔
    (∀ x1, C x1 → (∃ x2, B x2 ∧ R x2 x1)) := by grind

-- selectedCoverage 3   B.R=C
theorem selectedCoverage_3 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ↔
    (∀ x1, (∃ x2, B x2 ∧ R x2 x1) ↔ C x1) := by grind

-- selectedCoverage 4   all y:C | some x:B | x->y in R
theorem selectedCoverage_4 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ↔
    (∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) := by grind

-- selectedRows 0   all x:B | some x.R
-- selectedRows 1   B in R.C
theorem selectedRows_1 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1, B x1 → (∃ x2, R x1 x2 ∧ C x2)) := by grind

-- selectedRows 2   B in C.~R
theorem selectedRows_2 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1, B x1 → (∃ x2, C x2 ∧ R x1 x2)) := by grind

-- selectedRows 3   all x:B | x.R != none
theorem selectedRows_3 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1, B x1 → (¬ (∀ x2, R x1 x2 ↔ False))) := by grind

-- selectedRows 4   all x:B | x in R.C
theorem selectedRows_4 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1, B x1 → (∃ x2, R x1 x2 ∧ C x2)) := by grind

-- selectedRows 5   all x:B | some y:C | x->y in R
theorem selectedRows_5 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1, B x1 → (∃ x2, (C x2 ∧ R x1 x2))) := by grind

-- selectedRows 6   iden & (B->B) in R.~R
theorem selectedRows_6 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, B x1 → (∃ x2, R x1 x2)) ↔
    (∀ x1 x2, ((x1 = x2) ∧ (B x1 ∧ B x2)) → (∃ x3, R x1 x3 ∧ R x2 x3)) := by grind

-- carrierEquality 0   A in B
-- carrierEquality 1   A = B
theorem carrierEquality_1 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, A x1 ↔ B x1) := by grind

-- carrierEquality 2   A-B=none
theorem carrierEquality_2 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, (A x1 ∧ ¬ B x1) ↔ False) := by grind

-- carrierEquality 3   all x:A | A in B
theorem carrierEquality_3 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → B x2)) := by grind

-- carrierEquality 4   all x:A | some x & B
theorem carrierEquality_4 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, A x1 → (∃ x2, ((x2 = x1) ∧ B x2))) := by grind

-- carrierEquality 5   all x:A | some y:B | x in y
theorem carrierEquality_5 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, A x1 → (∃ x2, (B x2 ∧ (x1 = x2)))) := by grind

-- carrierEquality 6   all x:A | one y:B | x in y
theorem carrierEquality_6 (_h0 : ∀ x, B x → A x) :
    (∀ x1, A x1 → B x1) ↔
    (∀ x1, A x1 → (∃ x2, (B x2 ∧ (x1 = x2)) ∧ (∀ x3, (B x3 ∧ (x1 = x3)) → x3 = x2))) := by grind

-- domainComplement 0   R in B->C
-- domainComplement 1   all x:A, y:C | no x & B implies x->y !in R
theorem domainComplement_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((¬ (∃ x3, ((x3 = x1) ∧ B x3))) → (¬ R x1 x2)))) := by grind

-- domainComplement 2   no R.C-B
theorem domainComplement_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (¬ (∃ x1, ((∃ x2, R x1 x2 ∧ C x2) ∧ ¬ B x1))) := by grind

-- domainComplement 3   all x:A-B | x.R=none
theorem domainComplement_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, (A x1 ∧ ¬ B x1) → (∀ x2, R x1 x2 ↔ False)) := by grind

-- domainComplement 4   all x:A | x in R.C implies x in B
theorem domainComplement_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2 ∧ C x2) → B x1)) := by grind

-- domainComplement 5   all x:A-B, y:C | x->y !in R
theorem domainComplement_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, (A x1 ∧ ¬ B x1) → (∀ x2, C x2 → (¬ R x1 x2))) := by grind

-- domainComplement 6   all x:A, y:C | x->y in R implies some x & B
theorem domainComplement_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (∃ x3, ((x3 = x1) ∧ B x3))))) := by grind

-- domainComplement 7   all x:A | x.R!=none implies x in B
theorem domainComplement_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((¬ (∀ x2, R x1 x2 ↔ False)) → B x1)) := by grind

-- domainComplement 8   all x:A | x !in B implies x.R=none
theorem domainComplement_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((¬ B x1) → (∀ x2, R x1 x2 ↔ False))) := by grind

-- domainComplement 9   all x:A | no x & B implies no x.R
theorem domainComplement_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((¬ (∃ x2, ((x2 = x1) ∧ B x2))) → (¬ (∃ x3, R x1 x3)))) := by grind

-- domainComplement 10   all x:A | x in B or x.R=none
theorem domainComplement_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (B x1 ∨ (∀ x2, R x1 x2 ↔ False))) := by grind

-- domainComplement 11   all x:A | x.R!=none implies some x & B
theorem domainComplement_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((¬ (∀ x2, R x1 x2 ↔ False)) → (∃ x3, ((x3 = x1) ∧ B x3)))) := by grind

-- domainComplement 12   (A-B).R=none
theorem domainComplement_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1) ↔ False) := by grind

-- domainComplement 13   R.C-B=none
theorem domainComplement_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, ((∃ x2, R x1 x2 ∧ C x2) ∧ ¬ B x1) ↔ False) := by grind

-- domainComplement 14   all y:C | no R.y-B
theorem domainComplement_14 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, C x1 → (¬ (∃ x2, (R x2 x1 ∧ ¬ B x2)))) := by grind

-- incomingRequirement 0   all y:B, x:R.y | some x.S & C
-- incomingRequirement 1   all x:A | some x.R & B implies some x.S & C
theorem incomingRequirement_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∃ x3, (S x1 x3 ∧ C x3)))) := by grind

-- incomingRequirement 2   all x:A, y:A | x->y in R and one (B & y) implies (some z:C | x->z in S)
theorem incomingRequirement_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((R x1 x2 ∧ (∃ x3, (B x3 ∧ (x3 = x2)) ∧ (∀ x4, (B x4 ∧ (x4 = x2)) → x4 = x3))) → (∃ x5, (C x5 ∧ S x1 x5))))) := by grind

-- incomingRequirement 3   all y:B, x:A | x->y in R implies (some z:C | x->z in S)
theorem incomingRequirement_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → (∃ x3, (C x3 ∧ S x2 x3))))) := by grind

-- incomingRequirement 4   all x:A, y:B | x->y in R implies (some z:C | x->z in S)
theorem incomingRequirement_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (C x3 ∧ S x1 x3))))) := by grind

-- incomingRequirement 5   all x:A, y:B | x->y in R implies some x.S & C
theorem incomingRequirement_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (S x1 x3 ∧ C x3))))) := by grind

-- incomingRequirement 6   all y:B, x:A | x->y in R implies some x.S & C
theorem incomingRequirement_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3))))) := by grind

-- incomingRequirement 7   all x:R.B | some x.S & C
theorem incomingRequirement_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∧ C x3))) := by grind

-- incomingRequirement 8   R.B in S.C
theorem incomingRequirement_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∃ x3, S x1 x3 ∧ C x3)) := by grind

-- incomingRequirement 9   all x:A | x in R.B implies x in S.C
theorem incomingRequirement_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2 ∧ B x2) → (∃ x3, S x1 x3 ∧ C x3))) := by grind

-- incomingRequirement 10   all x:A | some x.R & B implies (some z:C | x->z in S)
theorem incomingRequirement_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x, B x → A x) :
    (∀ x1, B x1 → (∀ x2, R x2 x1 → (∃ x3, (S x2 x3 ∧ C x3)))) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∃ x3, (C x3 ∧ S x1 x3)))) := by grind

-- partitionedRows 0   (all x:B | some x.R) and (all x:C | no x.R)
-- partitionedRows 1   R in B->some A
theorem partitionedRows_1 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1 x2, R x1 x2 → B x1 ∧ A x2) ∧ (∀ x1, B x1 → (∃ x3, (A x3 ∧ R x1 x3)))) := by grind

-- partitionedRows 2   B = R.A
theorem partitionedRows_2 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    (∀ x1, B x1 ↔ (∃ x2, R x1 x2 ∧ A x2)) := by grind

-- partitionedRows 3   (all x:B | some x.R) and no C.R
theorem partitionedRows_3 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (¬ (∃ x3, (∃ x4, C x4 ∧ R x4 x3)))) := by grind

-- partitionedRows 4   (all x:B | some x.R) and (all x:C | x.R=none)
theorem partitionedRows_4 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (∀ x4, R x3 x4 ↔ False))) := by grind

-- partitionedRows 5   (all x:B | some y:A | x->y in R) and (all x:C, y:A | x->y !in R)
theorem partitionedRows_5 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (∃ x2, (A x2 ∧ R x1 x2))) ∧ (∀ x3, C x3 → (∀ x4, A x4 → (¬ R x3 x4)))) := by grind

-- partitionedRows 6   (all x:B | x.R!=none) and (all x:C | x.R=none)
theorem partitionedRows_6 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (¬ (∀ x2, R x1 x2 ↔ False))) ∧ (∀ x3, C x3 → (∀ x4, R x3 x4 ↔ False))) := by grind

-- partitionedRows 7   (B in R.A) and C.R=none
theorem partitionedRows_7 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (∃ x2, R x1 x2 ∧ A x2)) ∧ (∀ x3, (∃ x4, C x4 ∧ R x4 x3) ↔ False)) := by grind

-- partitionedRows 8   (all x:A | no x.R implies x in C) and (all x:A | some x.R implies x in B)
theorem partitionedRows_8 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, A x1 → ((¬ (∃ x2, R x1 x2)) → C x1)) ∧ (∀ x3, A x3 → ((∃ x4, R x3 x4) → B x3))) := by grind

-- partitionedRows 9   all x:A | x in B iff some x.R
theorem partitionedRows_9 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (∃ x2, R x1 x2))) := by grind

-- partitionedRows 10   all x:A | x in C iff no x.R
theorem partitionedRows_10 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    (∀ x1, A x1 → (C x1 ↔ (¬ (∃ x2, R x1 x2)))) := by grind

-- partitionedRows 11   (all x:B | some x.R) and C.R=none
theorem partitionedRows_11 (_h0 : (∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, R x y → A y) :
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (¬ (∃ x4, R x3 x4)))) ↔
    ((∀ x1, B x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, (∃ x4, C x4 ∧ R x4 x3) ↔ False)) := by grind

-- rowExclusion 0   all x:A | no (x.R & B) or no (x.R & C)
-- rowExclusion 1   no R.B & R.C
theorem rowExclusion_1 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (¬ (∃ x1, ((∃ x2, R x1 x2 ∧ B x2) ∧ (∃ x3, R x1 x3 ∧ C x3)))) := by grind

-- rowExclusion 2   no B.~R & C.~R
theorem rowExclusion_2 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (¬ (∃ x1, ((∃ x2, B x2 ∧ R x1 x2) ∧ (∃ x3, C x3 ∧ R x1 x3)))) := by grind

-- rowExclusion 3   all y:B, z:C, x:A | (x->y in R implies x->z !in R) and (x->z in R implies x->y !in R)
theorem rowExclusion_3 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (∀ x3, A x3 → ((R x3 x1 → (¬ R x3 x2)) ∧ (R x3 x2 → (¬ R x3 x1)))))) := by grind

-- rowExclusion 4   all x:A | some x.R & B implies no x.R & C
theorem rowExclusion_4 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (¬ (∃ x3, (R x1 x3 ∧ C x3))))) := by grind

-- rowExclusion 5   all y:B, x:A | x->y in R implies (all z:C | x->z !in R)
theorem rowExclusion_5 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → (∀ x3, C x3 → (¬ R x2 x3))))) := by grind

-- rowExclusion 6   all x:A, y:B, z:C | x->y in R implies x->z !in R
theorem rowExclusion_6 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (¬ (∃ x3, (R x1 x3 ∧ C x3))))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∀ x3, C x3 → (R x1 x2 → (¬ R x1 x3))))) := by grind

-- disjointFields 0   all x:A | no x.R & x.S
-- disjointFields 1   no R & S
theorem disjointFields_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (¬ (∃ x1 x2, (R x1 x2 ∧ S x1 x2))) := by grind

-- disjointFields 2   no R.~S & iden
theorem disjointFields_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (¬ (∃ x1 x2, ((∃ x3, R x1 x3 ∧ S x2 x3) ∧ (x1 = x2)))) := by grind

-- disjointFields 3   no S.~R & iden
theorem disjointFields_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (¬ (∃ x1 x2, ((∃ x3, S x1 x3 ∧ R x2 x3) ∧ (x1 = x2)))) := by grind

-- disjointFields 4   all x:A, y:C | x->y in R implies x->y !in S
theorem disjointFields_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (¬ S x1 x2)))) := by grind

-- disjointFields 5   all x:A, y:C | x->y in S implies x->y !in R
theorem disjointFields_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (S x1 x2 → (¬ R x1 x2)))) := by grind

-- disjointFields 6   all y:C | no R.y & S.y
theorem disjointFields_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (∀ x1, C x1 → (¬ (∃ x2, (R x2 x1 ∧ S x2 x1)))) := by grind

-- disjointFields 7   all x:A | x.R & x.S = none
theorem disjointFields_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ S x1 x2) ↔ False)) := by grind

-- disjointFields 8   all x:A | no y:C | x->y in R and x->y in S
theorem disjointFields_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, S x y → A x) (_h2 : ∀ x y, R x y → C y) (_h3 : ∀ x y, S x y → C y) :
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ S x1 x2)))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (C x2 ∧ (R x1 x2 ∧ S x1 x2))))) := by grind

-- subsetReachability 0   all x:B, y:C | y in x.*R
-- subsetReachability 1   B->C in *R
theorem subsetReachability_1 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1 x2, (B x1 ∧ C x2) → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2)) := by grind [→ endpoints]

-- subsetReachability 2   all disj x,y:A | x in B and y in C implies y in x.^R
theorem subsetReachability_2 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1 x2, A x1 → A x2 → x1 ≠ x2 → ((B x1 ∧ C x2) → (Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- subsetReachability 3   all x:A, y:A | x in B and y in C implies x->y in *R
theorem subsetReachability_3 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((B x1 ∧ C x2) → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- subsetReachability 4   all x:B, y:C | y in x.^R or y=x
theorem subsetReachability_4 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → ((Walk (fun s t => R s t) x1 x2) ∨ (x2 = x1)))) := by grind [→ endpoints]

-- subsetReachability 5   all x:A, y:A | x!=y and one (x & B) and one (y & C) implies y in x.^R
theorem subsetReachability_5 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (((¬ (x1 = x2)) ∧ (∃ x3, ((x3 = x1) ∧ B x3) ∧ (∀ x4, ((x4 = x1) ∧ B x4) → x4 = x3)) ∧ (∃ x5, ((x5 = x2) ∧ C x5) ∧ (∀ x6, ((x6 = x2) ∧ C x6) → x6 = x5))) → (Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- subsetReachability 6   all x:A, y:A | x in B and y in C and x!=y implies y in x.^R
theorem subsetReachability_6 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((B x1 ∧ C x2 ∧ (¬ (x1 = x2))) → (Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- subsetReachability 7   all x:B | C in x.*R
theorem subsetReachability_7 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- subsetReachability 8   all x:B | C-x in x.^R
theorem subsetReachability_8 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, (C x2 ∧ ¬ (x2 = x1)) → (Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- subsetReachability 9   all x:B, y:C | x!=y implies y in x.^R
theorem subsetReachability_9 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → ((¬ (x1 = x2)) → (Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- subsetReachability 10   all x:B, y:C | x->y in *R
theorem subsetReachability_10 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- subsetReachability 11   all x:B, y:C | x->y in ^R or x=y
theorem subsetReachability_11 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → ((Walk (fun s t => R s t) x1 x2) ∨ (x1 = x2)))) := by grind [→ endpoints]

-- subsetReachability 12   all y:C, x:B | y in x.*R
theorem subsetReachability_12 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, C x1 → (∀ x2, B x2 → (x2 = x1 ∨ Walk (fun s t => R s t) x2 x1))) := by grind [→ endpoints]

-- subsetReachability 13   all x:B | C in x.^R+x
theorem subsetReachability_13 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, B x1 → (∀ x2, C x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → ((Walk (fun s t => R s t) x1 x2) ∨ (x2 = x1)))) := by grind [→ endpoints]

-- acyclic 0   all x:A | x !in x.^R
-- acyclic 1   no x:A | x in x.^R
theorem acyclic_1 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (¬ (∃ x1, (A x1 ∧ (Walk (fun s t => R s t) x1 x1)))) := by grind [→ endpoints]

-- acyclic 2   no iden & ^R
theorem acyclic_2 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (¬ (∃ x1 x2, ((x1 = x2) ∧ (Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- acyclic 3   all x:A | no x.^R & x
theorem acyclic_3 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, ((Walk (fun s t => R s t) x1 x2) ∧ (x2 = x1))))) := by grind [→ endpoints]

-- acyclic 4   all x:A | x->x !in ^R
theorem acyclic_4 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) := by grind [→ endpoints]

-- acyclic 5   all x:A | x !in ^R.x
theorem acyclic_5 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) := by grind [→ endpoints]

-- acyclic 6   no x:A | x->x in ^R
theorem acyclic_6 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (¬ (∃ x1, (A x1 ∧ (Walk (fun s t => R s t) x1 x1)))) := by grind [→ endpoints]

-- acyclic 7   iden - ^R = iden
theorem acyclic_7 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (∀ x1 x2, ((x1 = x2) ∧ ¬ (Walk (fun s t => R s t) x1 x2)) ↔ (x1 = x2)) := by grind [→ endpoints]

-- acyclic 8   not (some x:A | x in x.^R)
theorem acyclic_8 (_h0 : ∀ x y, R x y → A x) :
    (∀ x1, A x1 → (¬ (Walk (fun s t => R s t) x1 x1))) ↔
    (¬ (∃ x1, (A x1 ∧ (Walk (fun s t => R s t) x1 x1)))) := by grind [→ endpoints]

-- joinImage 0   all x:A,y:B | some x.R & S.y
-- joinImage 1   all y:B, x:A | some z:x.R.S | z=y
theorem joinImage_1 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∃ x3, ((∃ x4, R x2 x4 ∧ S x4 x3) ∧ (x3 = x1))))) := by grind

-- joinImage 2   all x:C | x in A implies (all y:B | y in x.R.S)
theorem joinImage_2 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, C x1 → (A x1 → (∀ x2, B x2 → (∃ x3, R x1 x3 ∧ S x3 x2)))) := by grind

-- joinImage 3   all y:B, x:C | x in A implies y in x.R.S
theorem joinImage_3 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (A x2 → (∃ x3, R x2 x3 ∧ S x3 x1)))) := by grind

-- joinImage 4   all x:A, y:B | some x.R.S & y
theorem joinImage_4 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, ((∃ x4, R x1 x4 ∧ S x4 x3) ∧ (x3 = x2))))) := by grind

-- joinImage 5   all y:B | A in R.S.y
theorem joinImage_5 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∃ x3, R x2 x3 ∧ S x3 x1))) := by grind

-- joinImage 6   A <: (R.S) = A->B
theorem joinImage_6 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1 x2, (A x1 ∧ (∃ x3, R x1 x3 ∧ S x3 x2)) ↔ (A x1 ∧ B x2)) := by grind

-- joinImage 7   all x:C | x in A implies x.R.S = B
theorem joinImage_7 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, C x1 → (A x1 → (∀ x2, (∃ x3, R x1 x3 ∧ S x3 x2) ↔ B x2))) := by grind

-- joinImage 8   all x:A, y:B | some z:x.R | z in S.y
theorem joinImage_8 (_h0 : ∀ x, A x → C x) (_h1 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) := by grind

-- twoHopExclusion 0   all x:A | x.S = x.R.R - x.R - x
-- twoHopExclusion 1   all x:A, y:A | x->y in S iff (x!=y and x->y !in R and y in x.R.R)
theorem twoHopExclusion_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ (x1 = x2)) ∧ (¬ R x1 x2) ∧ (∃ x3, R x1 x3 ∧ R x3 x2))))) := by grind

-- twoHopExclusion 2   all x:A, y:A | x->y in S iff (y in x.R.R and x!=y and x->y !in R)
theorem twoHopExclusion_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((∃ x3, R x1 x3 ∧ R x3 x2) ∧ (¬ (x1 = x2)) ∧ (¬ R x1 x2))))) := by grind

-- twoHopExclusion 3   all x:A, y:A | x->y in S iff (x->y !in R and y in x.R.R and x!=y)
theorem twoHopExclusion_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ R x1 x2) ∧ (∃ x3, R x1 x3 ∧ R x3 x2) ∧ (¬ (x1 = x2)))))) := by grind

-- twoHopExclusion 4   all x:A, y:A | x->y in S iff (x!=y and y in x.R.R and x->y !in R)
theorem twoHopExclusion_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ (x1 = x2)) ∧ (∃ x3, R x1 x3 ∧ R x3 x2) ∧ (¬ R x1 x2))))) := by grind

-- twoHopExclusion 5   all x:A, y:A | x->y in S iff (x->y !in R and (some z:A | x->z in R and z->y in R) and x!=y)
theorem twoHopExclusion_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ R x1 x2) ∧ (∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2))) ∧ (¬ (x1 = x2)))))) := by grind

-- twoHopExclusion 6   all x:A, y:A | x->y in S iff ((some z:A | x->z in R and z->y in R) and x->y !in R and x!=y)
theorem twoHopExclusion_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2))) ∧ (¬ R x1 x2) ∧ (¬ (x1 = x2)))))) := by grind

-- twoHopExclusion 7   all x:A, y:A | x->y in S iff (x!=y and (some z:A | x->z in R and z->y in R) and x->y !in R)
theorem twoHopExclusion_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ (x1 = x2)) ∧ (∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2))) ∧ (¬ R x1 x2))))) := by grind

-- twoHopExclusion 8   all x:A, y:A | x->y in S iff (y !in x.R+x and (some z:x.R | z->y in R))
theorem twoHopExclusion_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ (R x1 x2 ∨ (x2 = x1))) ∧ (∃ x3, (R x1 x3 ∧ R x3 x2)))))) := by grind

-- twoHopExclusion 9   (all x:A | x->x !in S) and (all x:A, y:A | x!=y implies (x->y in S iff y in x.R.R-x.R))
theorem twoHopExclusion_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    ((∀ x1, A x1 → (¬ S x1 x1)) ∧ (∀ x2, A x2 → (∀ x3, A x3 → ((¬ (x2 = x3)) → (S x2 x3 ↔ ((∃ x4, R x2 x4 ∧ R x4 x3) ∧ ¬ R x2 x3)))))) := by grind

-- twoHopExclusion 10   (all x:A | x->x !in S) and (all x:A, y:A | x->y in S iff y in x.R.R and x->y !in R and x!=y)
theorem twoHopExclusion_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    ((∀ x1, A x1 → (¬ S x1 x1)) ∧ (∀ x2, A x2 → (∀ x3, A x3 → (S x2 x3 ↔ ((∃ x4, R x2 x4 ∧ R x4 x3) ∧ (¬ R x2 x3) ∧ (¬ (x2 = x3))))))) := by grind

-- separateSteps 0   no R.R
-- separateSteps 1   all x:A.R | no x.R
theorem separateSteps_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, (∃ x2, A x2 ∧ R x2 x1) → (¬ (∃ x3, R x1 x3))) := by grind

-- separateSteps 2   all x:A, y:A | x->y in R implies not (some z:A | y->z in R)
theorem separateSteps_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → (¬ (∃ x3, (A x3 ∧ R x2 x3)))))) := by grind

-- separateSteps 3   not (some x:A, y:A, z:A | x->y in R and y->z in R)
theorem separateSteps_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ (∃ x3, (A x3 ∧ (R x1 x2 ∧ R x2 x3)))))))) := by grind

-- separateSteps 4   not (some x,y,z:A | x->y in R and y->z in R)
theorem separateSteps_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ (∃ x3, (A x3 ∧ (R x1 x2 ∧ R x2 x3)))))))) := by grind

-- separateSteps 5   no x,y,z:A | x->y in R and y->z in R
theorem separateSteps_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ (∃ x3, (A x3 ∧ (R x1 x2 ∧ R x2 x3)))))))) := by grind

-- separateSteps 6   all x:A, y:A, z:A | y->z in R implies x->y !in R
theorem separateSteps_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, A x3 → (R x2 x3 → (¬ R x1 x2))))) := by grind

-- separateSteps 7   all x:A | no x.R or no R.x
theorem separateSteps_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → ((¬ (∃ x2, R x1 x2)) ∨ (¬ (∃ x3, R x3 x1)))) := by grind

-- separateSteps 8   all x:A | some x.R implies no R.x
theorem separateSteps_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2) → (¬ (∃ x3, R x3 x1)))) := by grind

-- separateSteps 9   all x:A | no x.R & R.A
theorem separateSteps_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ (∃ x3, R x2 x3 ∧ A x3))))) := by grind

-- separateSteps 10   R.R=none->none
theorem separateSteps_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2) ↔ (False ∧ False)) := by grind

-- separateSteps 11   no R.A & A.R
theorem separateSteps_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (¬ (∃ x1, ((∃ x2, R x1 x2 ∧ A x2) ∧ (∃ x3, A x3 ∧ R x3 x1)))) := by grind

-- separateSteps 12   all x:A | x.R.R=none
theorem separateSteps_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (∃ x3, R x1 x3 ∧ R x3 x2) ↔ False)) := by grind

-- singlePreimage 0   all y:C | one R.y
-- singlePreimage 1   (all x:A, z:A, y:C | x->y in R and z->y in R implies x=z) and (all y:C | some x:A | x->y in R)
theorem singlePreimage_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((R x1 x3 ∧ R x2 x3) → (x1 = x2))))) ∧ (∀ x4, C x4 → (∃ x5, (A x5 ∧ R x5 x4)))) := by grind

-- singlePreimage 2   (all y:C | y in A.R) and (all y:C | lone R.y)
theorem singlePreimage_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- singlePreimage 3   (all y:C | y in A.R) and (all y:C, x:A, z:A | x->y in R and z->y in R implies x=z)
theorem singlePreimage_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, A x4 → (∀ x5, A x5 → ((R x4 x3 ∧ R x5 x3) → (x4 = x5)))))) := by grind

-- singlePreimage 4   (all y:C | some x:A | x->y in R) and (all x:A, z:A, y:C | x->y in R and z->y in R implies x=z)
theorem singlePreimage_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1))) ∧ (∀ x3, A x3 → (∀ x4, A x4 → (∀ x5, C x5 → ((R x3 x5 ∧ R x4 x5) → (x3 = x4)))))) := by grind

-- singlePreimage 5   (all y:C | some R.y) and (all y:C | lone R.y)
theorem singlePreimage_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- singlePreimage 6   (all y:C | some x:A | x->y in R) and (all y:C | lone R.y)
theorem singlePreimage_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- singlePreimage 7   (C in A.R) and (R.~R in iden)
theorem singlePreimage_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) ∧ (∀ x3 x4, (∃ x5, R x3 x5 ∧ R x4 x5) → (x3 = x4))) := by grind

-- singlePreimage 8   (C=A.R) and (R.~R in iden)
theorem singlePreimage_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    ((∀ x1, C x1 ↔ (∃ x2, A x2 ∧ R x2 x1)) ∧ (∀ x3 x4, (∃ x5, R x3 x5 ∧ R x4 x5) → (x3 = x4))) := by grind

-- singlePreimage 9   all y:C | some R.y and lone R.y
theorem singlePreimage_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) ↔
    (∀ x1, C x1 → ((∃ x2, R x2 x1) ∧ (∀ x3, R x3 x1 → (∀ x4, R x4 x1 → x4 = x3)))) := by grind

-- groupedEmptiness 0   no R
-- groupedEmptiness 1   not (some x,y:A | x->y in R)
theorem groupedEmptiness_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ R x1 x2))))) := by grind

-- groupedEmptiness 2   no x,y:A | x->y in R
theorem groupedEmptiness_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ R x1 x2))))) := by grind

-- groupedEmptiness 3   not (some x,y:A | y->x in R)
theorem groupedEmptiness_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ R x2 x1))))) := by grind

-- groupedEmptiness 4   no x,y:A | y->x in R
theorem groupedEmptiness_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ R x2 x1))))) := by grind

-- groupedEmptiness 5   all x:A | x.R=none
theorem groupedEmptiness_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 ↔ False)) := by grind

-- groupedEmptiness 6   all x:A | R.x=none
theorem groupedEmptiness_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, R x2 x1 ↔ False)) := by grind

-- groupedEmptiness 7   R=none->none
theorem groupedEmptiness_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1 x2, R x1 x2 ↔ (False ∧ False)) := by grind

end MoreRules
