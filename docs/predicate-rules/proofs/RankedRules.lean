-- Generated from the parsed trees of scripts/side_rules/families.txt.
-- Rebuild with python3 -B scripts/side_rules/ranked.py --emit-lean
import Init
namespace RankedRules
variable {U : Type} (A B C D : U → Prop) (R S T V : U → U → Prop)

-- Nonempty finite walks, with no assumptions about finiteness of U.
inductive Walk (E : U → U → Prop) : U → U → Prop where
  | edge {x y} : E x y → Walk E x y
  | concat {x y z} : Walk E x y → Walk E y z → Walk E x z

theorem endpoints (E : U → U → Prop) {x y} (p : Walk E x y) :
    (∃ z, E x z) ∧ (∃ z, E z y) := by
  induction p with
  | edge h => exact ⟨⟨_, h⟩, ⟨_, h⟩⟩
  | concat _ _ a b => exact ⟨a.1, b.2⟩

theorem transitive_iff (E : U → U → Prop) :
    (∀ x y, E x y ↔ Walk E x y) ↔ (∀ x y z, E x y → E y z → E x z) := by
  constructor
  · intro h x y z a b
    exact (h x z).mpr (.concat (.edge a) (.edge b))
  · intro h x y
    refine ⟨Walk.edge, ?_⟩
    intro p
    induction p with
    | edge e => exact e
    | concat _ _ a b => exact h _ _ _ a b

-- fieldDomain 0   R in B -> C
-- fieldDomain 1   R.C in B
theorem fieldDomain_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, (∃ x2, R x1 x2 ∧ C x2) → B x1) := by grind

-- fieldDomain 2   all x:A, y:C | x->y in R implies x in B
theorem fieldDomain_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → B x1))) := by grind

-- fieldDomain 3   all x:A, y:C | x !in B implies x->y !in R
theorem fieldDomain_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((¬ B x1) → (¬ R x1 x2)))) := by grind

-- fieldDomain 4   all y:C, x:A | x->y in R implies x in B
theorem fieldDomain_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, C x1 → (∀ x2, A x2 → (R x2 x1 → B x2))) := by grind

-- fieldDomain 5   all y:C | R.y in B
theorem fieldDomain_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, C x1 → (∀ x2, R x2 x1 → B x2)) := by grind

-- fieldDomain 6   all x:A | some x.R implies x in B
theorem fieldDomain_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2) → B x1)) := by grind

-- fieldDomain 7   all x:A | x !in B implies no x.R
theorem fieldDomain_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → ((¬ B x1) → (¬ (∃ x2, R x1 x2)))) := by grind

-- fieldDomain 8   all x:A | x in B or no x.R
theorem fieldDomain_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (B x1 ∨ (¬ (∃ x2, R x1 x2)))) := by grind

-- fieldDomain 9   all x:A-B | no x.R
theorem fieldDomain_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, (A x1 ∧ ¬ B x1) → (¬ (∃ x2, R x1 x2))) := by grind

-- fieldDomain 10   no (A-B).R
theorem fieldDomain_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) := by grind

-- fieldDomain 11   no (A-B) & R.C
theorem fieldDomain_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (¬ (∃ x1, ((A x1 ∧ ¬ B x1) ∧ (∃ x2, R x1 x2 ∧ C x2)))) := by grind

-- fieldDomain 12   no R & ((A-B)->C)
theorem fieldDomain_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (¬ (∃ x1 x2, (R x1 x2 ∧ ((A x1 ∧ ¬ B x1) ∧ C x2)))) := by grind

-- fieldDomain 13   all x:A | all y:x.R | x in B
theorem fieldDomain_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → B x1)) := by grind

-- fieldDomain 14   no x:A-B | some x.R
theorem fieldDomain_14 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ↔
    (¬ (∃ x1, ((A x1 ∧ ¬ B x1) ∧ (∃ x2, R x1 x2)))) := by grind

-- carrierUnion 0   A = B + C
-- carrierUnion 1   A in B + C
theorem carrierUnion_1 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, A x1 → (B x1 ∨ C x1)) := by grind

-- carrierUnion 2   all x:A | x in B or x in C
theorem carrierUnion_2 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, A x1 → (B x1 ∨ C x1)) := by grind

-- carrierUnion 3   all x:A | x in B+C
theorem carrierUnion_3 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, A x1 → (B x1 ∨ C x1)) := by grind

-- carrierUnion 4   all x:A | x !in C implies x in B
theorem carrierUnion_4 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, A x1 → ((¬ C x1) → B x1)) := by grind

-- carrierUnion 5   all x:A-C | x in B
theorem carrierUnion_5 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, (A x1 ∧ ¬ C x1) → B x1) := by grind

-- carrierUnion 6   A-C in B
theorem carrierUnion_6 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (∀ x1, (A x1 ∧ ¬ C x1) → B x1) := by grind

-- carrierUnion 7   no A-(B+C)
theorem carrierUnion_7 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (¬ (∃ x1, (A x1 ∧ ¬ (B x1 ∨ C x1)))) := by grind

-- carrierUnion 8   no (A-B)-C
theorem carrierUnion_8 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (¬ (∃ x1, ((A x1 ∧ ¬ B x1) ∧ ¬ C x1))) := by grind

-- carrierUnion 9   no x:A | x !in B and x !in C
theorem carrierUnion_9 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x, C x → A x) :
    (∀ x1, A x1 ↔ (B x1 ∨ C x1)) ↔
    (¬ (∃ x1, (A x1 ∧ ((¬ B x1) ∧ (¬ C x1))))) := by grind

-- noSelfEdge 0   no R & iden
-- noSelfEdge 1   all x:A | x->x !in R
theorem noSelfEdge_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (¬ R x1 x1)) := by grind

-- noSelfEdge 2   all x:A, y:A | x->y in R implies x != y
theorem noSelfEdge_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → (¬ (x1 = x2))))) := by grind

-- noSelfEdge 3   all x:A, y:A | x = y implies x->y !in R
theorem noSelfEdge_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((x1 = x2) → (¬ R x1 x2)))) := by grind

-- noSelfEdge 4   no x:A | x->x in R
theorem noSelfEdge_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (¬ (∃ x1, (A x1 ∧ R x1 x1))) := by grind

-- noSelfEdge 5   not (some x:A | x->x in R)
theorem noSelfEdge_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (¬ (∃ x1, (A x1 ∧ R x1 x1))) := by grind

-- noSelfEdge 6   all x:A | no x.R & x
theorem noSelfEdge_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ (x2 = x1))))) := by grind

-- noSelfEdge 7   all x:A | no R.x & x
theorem noSelfEdge_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (R x2 x1 ∧ (x2 = x1))))) := by grind

-- noSelfEdge 8   all x:A | all y:x.R | x != y
theorem noSelfEdge_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (¬ (x1 = x2)))) := by grind

-- noSelfEdge 9   all x:A | all y:R.x | x != y
theorem noSelfEdge_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (∀ x2, R x2 x1 → (¬ (x1 = x2)))) := by grind

-- noSelfEdge 10   no x:A, y:A | x->y in R and x = y
theorem noSelfEdge_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ (R x1 x2 ∧ (x1 = x2))))))) := by grind

-- noSelfEdge 11   R in (A -> A) - iden
theorem noSelfEdge_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1 x2, R x1 x2 → ((A x1 ∧ A x2) ∧ ¬ (x1 = x2))) := by grind

-- noSelfEdge 12   all x:A | x !in x.R
theorem noSelfEdge_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (¬ R x1 x1)) := by grind

-- noSelfEdge 13   all x:A | x !in R.x
theorem noSelfEdge_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (∀ x1, A x1 → (¬ R x1 x1)) := by grind

-- noSelfEdge 14   no x:A | x in x.R
theorem noSelfEdge_14 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (¬ (∃ x1, (A x1 ∧ R x1 x1))) := by grind

-- noSelfEdge 15   no x:A | x in R.x
theorem noSelfEdge_15 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ (x1 = x2)))) ↔
    (¬ (∃ x1, (A x1 ∧ R x1 x1))) := by grind

-- uniformRow 0   all x:R.B | x.R in B
-- uniformRow 1   all x:A | some x.R & B implies x.R in B
theorem uniformRow_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (∀ x3, R x1 x3 → B x3))) := by grind

-- uniformRow 2   all x:A | x in R.B implies x.R in B
theorem uniformRow_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3))) := by grind

-- uniformRow 3   all x:A, y:B | x->y in R implies x.R in B
theorem uniformRow_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∀ x3, R x1 x3 → B x3)))) := by grind

-- uniformRow 4   all y:B, x:A | x->y in R implies x.R in B
theorem uniformRow_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (R x2 x1 → (∀ x3, R x2 x3 → B x3)))) := by grind

-- uniformRow 5   all x:A, y:C | (x->y in R and y in B) implies x.R in B
theorem uniformRow_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)))) := by grind

-- uniformRow 6   all x:A, y:C | x->y in R implies (y in B implies x.R in B)
theorem uniformRow_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x2 → (∀ x3, R x1 x3 → B x3))))) := by grind

-- uniformRow 7   all x:A | (some y:B | x->y in R) implies x.R in B
theorem uniformRow_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (B x2 ∧ R x1 x2)) → (∀ x3, R x1 x3 → B x3))) := by grind

-- uniformRow 8   all x:A | no x.R & B or x.R in B
theorem uniformRow_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((¬ (∃ x2, (R x1 x2 ∧ B x2))) ∨ (∀ x3, R x1 x3 → B x3))) := by grind

-- uniformRow 9   all x:A | some x.R & B implies no x.R-B
theorem uniformRow_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → ((∃ x2, (R x1 x2 ∧ B x2)) → (¬ (∃ x3, (R x1 x3 ∧ ¬ B x3))))) := by grind

-- uniformRow 10   all x:A, y:B | x->y in R implies (all z:C | x->z in R implies z in B)
theorem uniformRow_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∀ x3, C x3 → (R x1 x3 → B x3))))) := by grind

-- uniformRow 11   all x:A | all y:x.R | y in B implies x.R in B
theorem uniformRow_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x2 → (∀ x3, R x1 x3 → B x3)))) := by grind

-- uniformRow 12   no R.B & R.(C-B)
theorem uniformRow_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (¬ (∃ x1, ((∃ x2, R x1 x2 ∧ B x2) ∧ (∃ x3, R x1 x3 ∧ (C x3 ∧ ¬ B x3))))) := by grind

-- uniformRow 13   (R.B).R in B
theorem uniformRow_13 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) (_h2 : ∀ x, B x → C x) :
    (∀ x1, (∃ x2, R x1 x2 ∧ B x2) → (∀ x3, R x1 x3 → B x3)) ↔
    (∀ x1, (∃ x2, (∃ x3, R x2 x3 ∧ B x3) ∧ R x2 x1) → B x1) := by grind

-- joinCoverage 0   all x:A,y:B | some x.R & S.y
-- joinCoverage 1   all x:A,y:B | y in x.R.S
theorem joinCoverage_1 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 2   all y:B,x:A | y in x.R.S
theorem joinCoverage_2 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → (∃ x3, R x2 x3 ∧ S x3 x1))) := by grind

-- joinCoverage 3   all x:A | B in x.R.S
theorem joinCoverage_3 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 4   all x:A | B = x.R.S
theorem joinCoverage_4 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 ↔ (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 5   all x:A | B in x.(R.S)
theorem joinCoverage_5 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 6   all x:A | B = x.(R.S)
theorem joinCoverage_6 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 ↔ (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 7   all x:A,y:B | x->y in R.S
theorem joinCoverage_7 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, R x1 x3 ∧ S x3 x2))) := by grind

-- joinCoverage 8   all x:A,y:B | some z:x.R | z->y in S
theorem joinCoverage_8 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) := by grind

-- joinCoverage 9   all x:A,y:B | some z:S.y | x->z in R
theorem joinCoverage_9 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (S x3 x2 ∧ R x1 x3)))) := by grind

-- joinCoverage 10   A->B in R.S
theorem joinCoverage_10 (_h0 : ∀ x y, S x y → B y) :
    (∀ x1, A x1 → (∀ x2, B x2 → (∃ x3, (R x1 x3 ∧ S x3 x2)))) ↔
    (∀ x1 x2, (A x1 ∧ B x2) → (∃ x3, R x1 x3 ∧ S x3 x2)) := by grind

-- rowException 0   all x:A | x.R - B in x.S.T
-- rowException 1   all x:A | x.R in x.S.T + B
theorem rowException_1 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((∃ x3, S x1 x3 ∧ T x3 x2) ∨ B x2))) := by grind

-- rowException 2   all x:A | x.R - x.S.T in B
theorem rowException_2 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ (∃ x3, S x1 x3 ∧ T x3 x2)) → B x2)) := by grind

-- rowException 3   all x:A | x.R - B in x.(S.T)
theorem rowException_3 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) := by grind

-- rowException 4   all x:A | x.R in x.(S.T) + B
theorem rowException_4 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((∃ x3, S x1 x3 ∧ T x3 x2) ∨ B x2))) := by grind

-- rowException 5   all x:A, y:C | x->y in R implies y in x.S.T or y in B
theorem rowException_5 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → (∃ x3, S x1 x3 ∧ T x3 x2)) ∨ B x2))) := by grind

-- rowException 6   all x:A, y:C | (x->y in R and y !in B) implies y in x.S.T
theorem rowException_6 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 ∧ (¬ B x2)) → (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- rowException 7   all x:A, y:C-B | x->y in R implies y in x.S.T
theorem rowException_7 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (C x2 ∧ ¬ B x2) → (R x1 x2 → (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- rowException 8   all x:A | all y:x.R | y in B or y in x.S.T
theorem rowException_8 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x2 ∨ (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- rowException 9   all x:A | all y:x.R-B | y in x.S.T
theorem rowException_9 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) := by grind

-- rowException 10   all x:A | all y:x.R | y !in B implies y in x.S.T
theorem rowException_10 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- rowException 11   all x:A | all y:x.R | y in B or (some z:x.S | z->y in T)
theorem rowException_11 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x2 ∨ (∃ x3, (S x1 x3 ∧ T x3 x2))))) := by grind

-- rowException 12   all x:A, y:C | x->y in R implies y in B or (some z:D | x->z in S and z->y in T)
theorem rowException_12 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → B x2) ∨ (∃ x3, (D x3 ∧ (S x1 x3 ∧ T x3 x2)))))) := by grind

-- rowException 13   all x:A, y:C | x->y in R implies y in B or x in S.T.y
theorem rowException_13 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 → B x2) ∨ (∃ x3, S x1 x3 ∧ T x3 x2)))) := by grind

-- rowException 14   all x:A, y:C-B | x->y in R implies y in x.S.T+B
theorem rowException_14 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (C x2 ∧ ¬ B x2) → (R x1 x2 → ((∃ x3, S x1 x3 ∧ T x3 x2) ∨ B x2)))) := by grind

-- rowException 15   R in S.T + A->B
theorem rowException_15 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, R x y → A x) (_h2 : ∀ x y, S x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ ¬ B x2) → (∃ x3, S x1 x3 ∧ T x3 x2))) ↔
    (∀ x1 x2, R x1 x2 → ((∃ x3, S x1 x3 ∧ T x3 x2) ∨ (A x1 ∧ B x2))) := by grind

-- loneRow 0   R in A -> lone C
-- loneRow 1   all x:A | lone x.R
theorem loneRow_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∀ x3, (C x3 ∧ R x1 x3) → (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → x3 = x2))) := by grind

-- loneRow 2   all x:A, y:C, z:C | (x->y in R and x->z in R) implies y=z
theorem loneRow_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∀ x3, (C x3 ∧ R x1 x3) → (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, C x3 → ((R x1 x2 ∧ R x1 x3) → (x2 = x3))))) := by grind

-- loneRow 3   all x:A | lone y:C | x->y in R
theorem loneRow_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∀ x3, (C x3 ∧ R x1 x3) → (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∀ x2, (C x2 ∧ R x1 x2) → (∀ x3, (C x3 ∧ R x1 x3) → x3 = x2))) := by grind

-- loneRow 4   ~R.R in iden
theorem loneRow_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∀ x3, (C x3 ∧ R x1 x3) → (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1 x2, (∃ x3, R x3 x1 ∧ R x3 x2) → (x1 = x2)) := by grind

-- rowUniqueness 0   all x:A | lone x.R
-- rowUniqueness 1   all x:A, y:C, z:C | (x->y in R and x->z in R) implies y=z
theorem rowUniqueness_1 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → x3 = x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (∀ x3, C x3 → ((R x1 x2 ∧ R x1 x3) → (x2 = x3))))) := by grind

-- rowUniqueness 2   all x:A | lone y:C | x->y in R
theorem rowUniqueness_2 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → x3 = x2))) ↔
    (∀ x1, A x1 → (∀ x2, (C x2 ∧ R x1 x2) → (∀ x3, (C x3 ∧ R x1 x3) → x3 = x2))) := by grind

-- rowUniqueness 3   all x:A | all y:x.R, z:x.R | y=z
theorem rowUniqueness_3 (_h0 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → x3 = x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x1 x3 → (x2 = x3)))) := by grind

-- columnUniqueness 0   all y:C | lone B & R.y
-- columnUniqueness 1   all y:C, x:B, z:B | (x->y in R and z->y in R) implies x=z
theorem columnUniqueness_1 :
    (∀ x1, C x1 → (∀ x2, (B x2 ∧ R x2 x1) → (∀ x3, (B x3 ∧ R x3 x1) → x3 = x2))) ↔
    (∀ x1, C x1 → (∀ x2, B x2 → (∀ x3, B x3 → ((R x2 x1 ∧ R x3 x1) → (x2 = x3))))) := by grind

-- columnUniqueness 2   all x:B, z:B, y:C | (x->y in R and z->y in R) implies x=z
theorem columnUniqueness_2 :
    (∀ x1, C x1 → (∀ x2, (B x2 ∧ R x2 x1) → (∀ x3, (B x3 ∧ R x3 x1) → x3 = x2))) ↔
    (∀ x1, B x1 → (∀ x2, B x2 → (∀ x3, C x3 → ((R x1 x3 ∧ R x2 x3) → (x1 = x2))))) := by grind

-- columnUniqueness 3   all y:C | lone x:B | x->y in R
theorem columnUniqueness_3 :
    (∀ x1, C x1 → (∀ x2, (B x2 ∧ R x2 x1) → (∀ x3, (B x3 ∧ R x3 x1) → x3 = x2))) ↔
    (∀ x1, C x1 → (∀ x2, (B x2 ∧ R x2 x1) → (∀ x3, (B x3 ∧ R x3 x1) → x3 = x2))) := by grind

-- totalColumns 0   R in A some -> C
-- totalColumns 1   all y:C | some R.y
theorem totalColumns_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 → (∃ x2, R x2 x1)) := by grind

-- totalColumns 2   all y:C | y in A.R
theorem totalColumns_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) := by grind

-- totalColumns 3   C in A.R
theorem totalColumns_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) := by grind

-- totalColumns 4   C = A.R
theorem totalColumns_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 ↔ (∃ x2, A x2 ∧ R x2 x1)) := by grind

-- totalColumns 5   all y:C | some x:A | x->y in R
theorem totalColumns_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1))) := by grind

-- uniqueColumns 0   R in A one -> C
-- uniqueColumns 1   all y:C | one R.y
theorem uniqueColumns_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    (∀ x1, C x1 → (∃ x2, R x2 x1 ∧ (∀ x3, R x3 x1 → x3 = x2))) := by grind

-- uniqueColumns 2   all y:C | one x:A | x->y in R
theorem uniqueColumns_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    (∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1) ∧ (∀ x3, (A x3 ∧ R x3 x1) → x3 = x2))) := by grind

-- uniqueColumns 3   (all y:C | some x:A | x->y in R) and (all y:C, x:A, z:A | x->y in R and z->y in R implies x=z)
theorem uniqueColumns_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∀ x4, A x4 → (∀ x5, A x5 → ((R x4 x3 ∧ R x5 x3) → (x4 = x5)))))) := by grind

-- uniqueColumns 4   (all y:C | y in A.R) and (all y:C | one x:A | x->y in R)
theorem uniqueColumns_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, C x1 → (∃ x2, A x2 ∧ R x2 x1)) ∧ (∀ x3, C x3 → (∃ x4, (A x4 ∧ R x4 x3) ∧ (∀ x5, (A x5 ∧ R x5 x3) → x5 = x4)))) := by grind

-- uniqueColumns 5   (R in A lone -> C) and (R in A some -> C)
theorem uniqueColumns_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    (((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∀ x3, (A x3 ∧ R x3 x2) → (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ∧ ((∀ x5 x6, R x5 x6 → A x5 ∧ C x6) ∧ (∀ x6, C x6 → (∃ x7, (A x7 ∧ R x7 x6))))) := by grind

-- uniqueColumns 6   (all y:C | one x:A | x->y in R) and (all y:C | one R.y)
theorem uniqueColumns_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1) ∧ (∀ x3, (A x3 ∧ R x3 x1) → x3 = x2))) ∧ (∀ x4, C x4 → (∃ x5, R x5 x4 ∧ (∀ x6, R x6 x4 → x6 = x5)))) := by grind

-- uniqueColumns 7   (all y:C | one x:A | x->y in R) and (all y:C, x:A, z:A | x->y in R and z->y in R implies x=z)
theorem uniqueColumns_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, C x1 → (∃ x2, (A x2 ∧ R x2 x1) ∧ (∀ x3, (A x3 ∧ R x3 x1) → x3 = x2))) ∧ (∀ x4, C x4 → (∀ x5, A x5 → (∀ x6, A x6 → ((R x5 x4 ∧ R x6 x4) → (x5 = x6)))))) := by grind

-- uniqueColumns 8   (all x:A, z:A, y:C | x->y in R and z->y in R implies x=z) and (all y:C | some R.y)
theorem uniqueColumns_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, C x3 → ((R x1 x3 ∧ R x2 x3) → (x1 = x2))))) ∧ (∀ x4, C x4 → (∃ x5, R x5 x4))) := by grind

-- uniqueColumns 9   (A.R=C) and (all y:C | lone R.y)
theorem uniqueColumns_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, (∃ x2, A x2 ∧ R x2 x1) ↔ C x1) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- uniqueColumns 10   (all y:C | some R.y) and (all y:C | one R.y)
theorem uniqueColumns_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ↔
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3 ∧ (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- uniqueRows 0   R in A -> one C
-- uniqueRows 1   all x:A | one x.R
theorem uniqueRows_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3) ∧ (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∃ x2, R x1 x2 ∧ (∀ x3, R x1 x3 → x3 = x2))) := by grind

-- uniqueRows 2   all x:A | one y:C | x->y in R
theorem uniqueRows_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3) ∧ (∀ x4, (C x4 ∧ R x1 x4) → x4 = x3)))) ↔
    (∀ x1, A x1 → (∃ x2, (C x2 ∧ R x1 x2) ∧ (∀ x3, (C x3 ∧ R x1 x3) → x3 = x2))) := by grind

-- totalRows 0   R in A -> some C
-- totalRows 1   all x:A | some x.R
theorem totalRows_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3)))) ↔
    (∀ x1, A x1 → (∃ x2, R x1 x2)) := by grind

-- totalRows 2   A in R.C
theorem totalRows_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3)))) ↔
    (∀ x1, A x1 → (∃ x2, R x1 x2 ∧ C x2)) := by grind

-- totalRows 3   A = R.C
theorem totalRows_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3)))) ↔
    (∀ x1, A x1 ↔ (∃ x2, R x1 x2 ∧ C x2)) := by grind

-- totalRows 4   all x:A | some y:C | x->y in R
theorem totalRows_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x1, A x1 → (∃ x3, (C x3 ∧ R x1 x3)))) ↔
    (∀ x1, A x1 → (∃ x2, (C x2 ∧ R x1 x2))) := by grind

-- totalUnique 0   R in A one -> some C
-- totalUnique 1   (all x:A | some x.R) and (all y:C | one R.y)
theorem totalUnique_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3))) ∧ (∀ x1, A x1 → (∃ x5, (C x5 ∧ R x1 x5)))) ↔
    ((∀ x1, A x1 → (∃ x2, R x1 x2)) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3 ∧ (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- totalUnique 2   (A = R.C) and (all y:C | one R.y)
theorem totalUnique_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3))) ∧ (∀ x1, A x1 → (∃ x5, (C x5 ∧ R x1 x5)))) ↔
    ((∀ x1, A x1 ↔ (∃ x2, R x1 x2 ∧ C x2)) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3 ∧ (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- totalUnique 3   (A in R.C) and (all y:C | one R.y)
theorem totalUnique_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3))) ∧ (∀ x1, A x1 → (∃ x5, (C x5 ∧ R x1 x5)))) ↔
    ((∀ x1, A x1 → (∃ x2, R x1 x2 ∧ C x2)) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3 ∧ (∀ x5, R x5 x3 → x5 = x4)))) := by grind

-- totalUnique 4   (R in A one -> C) and (R in A -> some C)
theorem totalUnique_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3))) ∧ (∀ x1, A x1 → (∃ x5, (C x5 ∧ R x1 x5)))) ↔
    (((∀ x1 x2, R x1 x2 → A x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (A x3 ∧ R x3 x2) ∧ (∀ x4, (A x4 ∧ R x4 x2) → x4 = x3)))) ∧ ((∀ x5 x6, R x5 x6 → A x5 ∧ C x6) ∧ (∀ x5, A x5 → (∃ x7, (C x7 ∧ R x5 x7))))) := by grind

-- restrictedTotal 0   R in B some -> C
-- restrictedTotal 1   (all y:C | some R.y) and (all y:C | R.y in B)
theorem restrictedTotal_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1, C x1 → (∃ x2, R x2 x1)) ∧ (∀ x3, C x3 → (∀ x4, R x4 x3 → B x4))) := by grind

-- restrictedTotal 2   all y:C | some R.y and R.y in B
theorem restrictedTotal_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    (∀ x1, C x1 → ((∃ x2, R x2 x1) ∧ (∀ x3, R x3 x1 → B x3))) := by grind

-- restrictedTotal 3   (R.C in B) and (C in B.R)
theorem restrictedTotal_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1, (∃ x2, R x1 x2 ∧ C x2) → B x1) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedTotal 4   (R in B -> C) and (C in B.R)
theorem restrictedTotal_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedTotal 5   (all y:C | some x:B | x->y in R) and (all y:C | all x:A | x->y in R implies x in B)
theorem restrictedTotal_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1, C x1 → (∃ x2, (B x2 ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∀ x4, A x4 → (R x4 x3 → B x4)))) := by grind

-- restrictedTotal 6   (no (A-B).R) and (all y:C | some R.y)
theorem restrictedTotal_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedTotal 7   (no (A-B).R) and (all y:C | some x:B | x->y in R)
theorem restrictedTotal_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∃ x4, (B x4 ∧ R x4 x3)))) := by grind

-- restrictedTotal 8   (no (A-B).R) and (all y:C | y in B.R)
theorem restrictedTotal_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((¬ (∃ x1, (∃ x2, (A x2 ∧ ¬ B x2) ∧ R x2 x1))) ∧ (∀ x3, C x3 → (∃ x4, B x4 ∧ R x4 x3))) := by grind

-- restrictedTotal 9   (R.C in B) and (all y:C | some R.y)
theorem restrictedTotal_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1, (∃ x2, R x1 x2 ∧ C x2) → B x1) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedTotal 10   (no (A-B) & R.C) and (all y:C | some R.y)
theorem restrictedTotal_10 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((¬ (∃ x1, ((A x1 ∧ ¬ B x1) ∧ (∃ x2, R x1 x2 ∧ C x2)))) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedTotal 11   (all y:C | all x:A | x->y in R implies x in B) and (all y:C | some R.y)
theorem restrictedTotal_11 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    ((∀ x1, C x1 → (∀ x2, A x2 → (R x2 x1 → B x2))) ∧ (∀ x3, C x3 → (∃ x4, R x4 x3))) := by grind

-- restrictedTotal 12   A.R - (A-B).R = C
theorem restrictedTotal_12 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    ((∀ x1 x2, R x1 x2 → B x1 ∧ C x2) ∧ (∀ x2, C x2 → (∃ x3, (B x3 ∧ R x3 x2)))) ↔
    (∀ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ ¬ (∃ x3, (A x3 ∧ ¬ B x3) ∧ R x3 x1)) ↔ C x1) := by grind

-- bothColumns 0   R in B -> D
-- bothColumns 1   R.C in B and A.R in D
theorem bothColumns_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ D x2)) ↔
    ((∀ x1, (∃ x2, R x1 x2 ∧ C x2) → B x1) ∧ (∀ x3, (∃ x4, A x4 ∧ R x4 x3) → D x3)) := by grind

-- bothColumns 2   all x:A, y:C | x->y in R implies x in B and y in D
theorem bothColumns_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ D x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (B x1 ∧ D x2)))) := by grind

-- bothColumns 3   all x:A | some x.R implies (x in B and x.R in D)
theorem bothColumns_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ D x2)) ↔
    (∀ x1, A x1 → ((∃ x2, R x1 x2) → (B x1 ∧ (∀ x3, R x1 x3 → D x3)))) := by grind

-- bothColumns 4   R in B -> C and R in A -> D
theorem bothColumns_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1 x2, R x1 x2 → (B x1 ∧ D x2)) ↔
    ((∀ x1 x2, R x1 x2 → (B x1 ∧ C x2)) ∧ (∀ x3 x4, R x3 x4 → (A x3 ∧ D x4))) := by grind

-- emptyField 0   no R
-- emptyField 1   all x:A, y:C | x->y !in R
theorem emptyField_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (¬ R x1 x2))) := by grind

-- emptyField 2   no x:A, y:C | x->y in R
theorem emptyField_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (C x2 ∧ R x1 x2))))) := by grind

-- emptyField 3   not (some x:A, y:C | x->y in R)
theorem emptyField_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (C x2 ∧ R x1 x2))))) := by grind

-- emptyField 4   all x:A | no x.R
theorem emptyField_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1, A x1 → (¬ (∃ x2, R x1 x2))) := by grind

-- emptyField 5   all y:C | no R.y
theorem emptyField_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (∀ x1, C x1 → (¬ (∃ x2, R x2 x1))) := by grind

-- emptyField 6   no A.R
theorem emptyField_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (∃ x2, A x2 ∧ R x2 x1))) := by grind

-- emptyField 7   no R.C
theorem emptyField_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1 x2, R x1 x2)) ↔
    (¬ (∃ x1, (∃ x2, R x1 x2 ∧ C x2))) := by grind

-- forbiddenTarget 0   no A.R & B
-- forbiddenTarget 1   no R.B
theorem forbiddenTarget_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (¬ (∃ x1, (∃ x2, R x1 x2 ∧ B x2))) := by grind

-- forbiddenTarget 2   all x:A, y:C | x->y in R implies y !in B
theorem forbiddenTarget_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (R x1 x2 → (¬ B x2)))) := by grind

-- forbiddenTarget 3   all x:A, y:C | y in B implies x->y !in R
theorem forbiddenTarget_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → (B x2 → (¬ R x1 x2)))) := by grind

-- forbiddenTarget 4   all x:A, y:B | x->y !in R
theorem forbiddenTarget_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (¬ R x1 x2))) := by grind

-- forbiddenTarget 5   all y:B | no R.y
theorem forbiddenTarget_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, B x1 → (¬ (∃ x2, R x2 x1))) := by grind

-- forbiddenTarget 6   all x:A | no x.R & B
theorem forbiddenTarget_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ B x2)))) := by grind

-- forbiddenTarget 7   all y:C | some R.y implies y !in B
theorem forbiddenTarget_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, C x1 → ((∃ x2, R x2 x1) → (¬ B x1))) := by grind

-- forbiddenTarget 8   all x:A | all y:x.R | y !in B
theorem forbiddenTarget_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (¬ B x2))) := by grind

-- forbiddenTarget 9   no R & (A->B)
theorem forbiddenTarget_9 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ B x1))) ↔
    (¬ (∃ x1 x2, (R x1 x2 ∧ (A x1 ∧ B x2)))) := by grind

-- closedSubset 0   all x:A | x in B implies x.R in B
-- closedSubset 1   B.R in B
theorem closedSubset_1 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (∀ x1, (∃ x2, B x2 ∧ R x2 x1) → B x1) := by grind

-- closedSubset 2   all x:B | x.R in B
theorem closedSubset_2 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (∀ x1, B x1 → (∀ x2, R x1 x2 → B x2)) := by grind

-- closedSubset 3   all x:B, y:C | x->y in R implies y in B
theorem closedSubset_3 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (∀ x1, B x1 → (∀ x2, C x2 → (R x1 x2 → B x2))) := by grind

-- closedSubset 4   all x:A, y:C | x->y in R and x in B implies y in B
theorem closedSubset_4 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 ∧ B x1) → B x2))) := by grind

-- closedSubset 5   all x:B | all y:x.R | y in B
theorem closedSubset_5 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (∀ x1, B x1 → (∀ x2, R x1 x2 → B x2)) := by grind

-- closedSubset 6   no B.R - B
theorem closedSubset_6 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 → (∀ x2, R x1 x2 → B x2))) ↔
    (¬ (∃ x1, ((∃ x2, B x2 ∧ R x2 x1) ∧ ¬ B x1))) := by grind

-- symmetric 0   R = ~R
-- symmetric 1   R in ~R
theorem symmetric_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1 x2, R x1 x2 → R x2 x1) := by grind

-- symmetric 2   ~R in R
theorem symmetric_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1 x2, R x2 x1 → R x1 x2) := by grind

-- symmetric 3   R & ~R = R
theorem symmetric_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1 x2, (R x1 x2 ∧ R x2 x1) ↔ R x1 x2) := by grind

-- symmetric 4   no R - ~R
theorem symmetric_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (¬ (∃ x1 x2, (R x1 x2 ∧ ¬ R x2 x1))) := by grind

-- symmetric 5   all x:A, y:A | x->y in R implies y->x in R
theorem symmetric_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → R x2 x1))) := by grind

-- symmetric 6   all x:A, y:A | x->y in R iff y->x in R
theorem symmetric_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 ↔ R x2 x1))) := by grind

-- symmetric 7   all x:A | x.R = R.x
theorem symmetric_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 ↔ R x2 x1)) := by grind

-- symmetric 8   all x:A | all y:x.R | y->x in R
theorem symmetric_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ R x2 x1) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → R x2 x1)) := by grind

-- asymmetric 0   no R & ~R
-- asymmetric 1   all x:A, y:A | x->y in R implies y->x !in R
theorem asymmetric_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ R x2 x1))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → (¬ R x2 x1)))) := by grind

-- asymmetric 2   all x:A | no x.R & R.x
theorem asymmetric_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ R x2 x1))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (R x1 x2 ∧ R x2 x1)))) := by grind

-- asymmetric 3   all x:A | all y:x.R | y->x !in R
theorem asymmetric_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ R x2 x1))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (¬ R x2 x1))) := by grind

-- asymmetric 4   no x:A, y:A | x->y in R and y->x in R
theorem asymmetric_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (R x1 x2 ∧ R x2 x1))) ↔
    (¬ (∃ x1, (A x1 ∧ (∃ x2, (A x2 ∧ (R x1 x2 ∧ R x2 x1)))))) := by grind

-- complete 0   R = A -> A
-- complete 1   A -> A in R
theorem complete_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1 x2, (A x1 ∧ A x2) → R x1 x2) := by grind

-- complete 2   all x:A, y:A | x->y in R
theorem complete_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → R x1 x2)) := by grind

-- complete 3   all x:A | A in x.R
theorem complete_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → R x1 x2)) := by grind

-- complete 4   all x:A | A = x.R
theorem complete_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 ↔ R x1 x2)) := by grind

-- complete 5   all x:A | A in R.x
theorem complete_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → R x2 x1)) := by grind

-- complete 6   all x:A | A = R.x
theorem complete_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (A x1 ∧ A x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 ↔ R x2 x1)) := by grind

-- noTwoStep 0   no R.R
-- noTwoStep 1   all x:A, y:A, z:A | x->y in R implies y->z !in R
theorem noTwoStep_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, A x3 → (R x1 x2 → (¬ R x2 x3))))) := by grind

-- noTwoStep 2   all x:A, y:A | x->y in R implies no y.R
theorem noTwoStep_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → (¬ (∃ x3, R x2 x3))))) := by grind

-- noTwoStep 3   all x:A | no x.R.R
theorem noTwoStep_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (¬ (∃ x2, (∃ x3, R x1 x3 ∧ R x3 x2)))) := by grind

-- noTwoStep 4   all x:A | all y:x.R | no y.R
theorem noTwoStep_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (¬ (∃ x3, R x2 x3)))) := by grind

-- noTwoStep 5   all y:A | some R.y implies no y.R
theorem noTwoStep_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (∀ x1, A x1 → ((∃ x2, R x2 x1) → (¬ (∃ x3, R x1 x3)))) := by grind

-- noTwoStep 6   no A.R & R.A
theorem noTwoStep_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (¬ (∃ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2))) ↔
    (¬ (∃ x1, ((∃ x2, A x2 ∧ R x2 x1) ∧ (∃ x3, R x1 x3 ∧ A x3)))) := by grind

-- twoStepOnly 0   all x:A | x.S = x.R.R - x.R - x
-- twoStepOnly 1   S = R.R - R - iden
theorem twoStepOnly_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1 x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x1 = x2))) := by grind

-- twoStepOnly 2   all x:A | x.S = x.R.R - (x.R + x)
theorem twoStepOnly_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ ((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ (R x1 x2 ∨ (x2 = x1))))) := by grind

-- twoStepOnly 3   all x:A, y:A | x->y in S iff (y in x.R.R and x->y !in R and x!=y)
theorem twoStepOnly_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((∃ x3, R x1 x3 ∧ R x3 x2) ∧ (¬ R x1 x2) ∧ (¬ (x1 = x2)))))) := by grind

-- twoStepOnly 4   all x:A, y:A | x->y in S iff (x->y !in R and x!=y and y in x.R.R)
theorem twoStepOnly_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ R x1 x2) ∧ (¬ (x1 = x2)) ∧ (∃ x3, R x1 x3 ∧ R x3 x2))))) := by grind

-- twoStepOnly 5   all x:A, y:A | x->y in S iff (some z:A | x->z in R and z->y in R and x->y !in R and x!=y)
theorem twoStepOnly_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ (∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2 ∧ (¬ R x1 x2) ∧ (¬ (x1 = x2)))))))) := by grind

-- twoStepOnly 6   all x:A, y:A | x->y in S iff (some z:A | x->z in R and z->y in R and x!=y and x->y !in R)
theorem twoStepOnly_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ (∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2 ∧ (¬ (x1 = x2)) ∧ (¬ R x1 x2))))))) := by grind

-- twoStepOnly 7   all x:A, y:A | x->y in S iff ((some z:A | x->z in R and z->y in R) and x!=y and x->y !in R)
theorem twoStepOnly_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2))) ∧ (¬ (x1 = x2)) ∧ (¬ R x1 x2))))) := by grind

-- twoStepOnly 8   all x:A, y:A | x->y in S iff (x!=y and x->y !in R and (some z:A | x->z in R and z->y in R))
theorem twoStepOnly_8 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x y, S x y → A x) (_h3 : ∀ x y, S x y → A y) :
    (∀ x1, A x1 → (∀ x2, S x1 x2 ↔ (((∃ x3, R x1 x3 ∧ R x3 x2) ∧ ¬ R x1 x2) ∧ ¬ (x2 = x1)))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (S x1 x2 ↔ ((¬ (x1 = x2)) ∧ (¬ R x1 x2) ∧ (∃ x3, (A x3 ∧ (R x1 x3 ∧ R x3 x2))))))) := by grind

-- unionJoin 0   all x:A, y:x.R & B | y in x.(S+T).V
-- unionJoin 1   all y:B, x:A | x->y in R implies y in x.S.V or y in x.T.V
theorem unionJoin_1 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, B x1 → (∀ x2, A x2 → ((R x2 x1 → (∃ x3, S x2 x3 ∧ V x3 x1)) ∨ (∃ x4, T x2 x4 ∧ V x4 x1)))) := by grind

-- unionJoin 2   all x:A, y:B | x->y in R implies y in x.S.V or y in x.T.V
theorem unionJoin_2 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → ((R x1 x2 → (∃ x3, S x1 x3 ∧ V x3 x2)) ∨ (∃ x4, T x1 x4 ∧ V x4 x2)))) := by grind

-- unionJoin 3   all x:A, y:B | x->y in R implies y in x.(S+T).V
theorem unionJoin_3 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2)))) := by grind

-- unionJoin 4   all x:A, y:B | x->y in R implies (some z:D | (x->z in S or x->z in T) and z->y in V)
theorem unionJoin_4 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, B x2 → (R x1 x2 → (∃ x3, (D x3 ∧ ((S x1 x3 ∨ T x1 x3) ∧ V x3 x2)))))) := by grind

-- unionJoin 5   all x:A, y:C | x->y in R and y in B implies (some z:D | (x->z in S or x->z in T) and z->y in V)
theorem unionJoin_5 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((R x1 x2 ∧ B x2) → (∃ x3, (D x3 ∧ ((S x1 x3 ∨ T x1 x3) ∧ V x3 x2)))))) := by grind

-- unionJoin 6   all x:A | all y:x.R | y in B implies y in x.S.V or y in x.T.V
theorem unionJoin_6 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((B x2 → (∃ x3, S x1 x3 ∧ V x3 x2)) ∨ (∃ x4, T x1 x4 ∧ V x4 x2)))) := by grind

-- unionJoin 7   all x:A | all y:x.R | y !in B or y in x.S.V or y in x.T.V
theorem unionJoin_7 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → ((¬ B x2) ∨ (∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2)))) := by grind

-- unionJoin 8   all x:A | x.R & B in x.S.V + x.T.V
theorem unionJoin_8 (_h0 : ∀ x y, R x y → C y) (_h1 : ∀ x y, S x y → D y) (_h2 : ∀ x y, T x y → D y) :
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → (∃ x3, (S x1 x3 ∨ T x1 x3) ∧ V x3 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (R x1 x2 ∧ B x2) → ((∃ x3, S x1 x3 ∧ V x3 x2) ∨ (∃ x4, T x1 x4 ∧ V x4 x2)))) := by grind

-- forbiddenJoin 0   all x:A & B | no x.R.S & D
-- forbiddenJoin 1   no B.R.S & D
theorem forbiddenJoin_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, (A x1 ∧ B x1) → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) ↔
    (¬ (∃ x1, ((∃ x2, (∃ x3, B x3 ∧ R x3 x2) ∧ S x2 x1) ∧ D x1))) := by grind

-- forbiddenJoin 2   all x:B | no x.R.S & D
theorem forbiddenJoin_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, (A x1 ∧ B x1) → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) ↔
    (∀ x1, B x1 → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) := by grind

-- forbiddenJoin 3   all x:A, y:x.R | x in B implies (no z:y.S | z in D)
theorem forbiddenJoin_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, (A x1 ∧ B x1) → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (B x1 → (¬ (∃ x3, (S x2 x3 ∧ D x3)))))) := by grind

-- forbiddenJoin 4   all x:A, y:C | x in B and x->y in R implies (all z:D | y->z !in S)
theorem forbiddenJoin_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, (A x1 ∧ B x1) → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) ↔
    (∀ x1, A x1 → (∀ x2, C x2 → ((B x1 ∧ R x1 x2) → (∀ x3, D x3 → (¬ S x2 x3))))) := by grind

-- forbiddenJoin 5   all x:B, y:x.R.S | y !in D
theorem forbiddenJoin_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, (A x1 ∧ B x1) → (¬ (∃ x2, ((∃ x3, R x1 x3 ∧ S x3 x2) ∧ D x2)))) ↔
    (∀ x1, B x1 → (∀ x2, (∃ x3, R x1 x3 ∧ S x3 x2) → (¬ D x2))) := by grind

-- emptyRows 0   all x:A | x in B iff no x.R
-- emptyRows 1   B = A - R.C
theorem emptyRows_1 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, B x1 ↔ (A x1 ∧ ¬ (∃ x2, R x1 x2 ∧ C x2))) := by grind

-- emptyRows 2   all x:A | x in B iff x !in R.C
theorem emptyRows_2 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2 ∧ C x2)))) := by grind

-- emptyRows 3   all x:A | x in B iff (all y:C | x->y !in R)
theorem emptyRows_3 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (∀ x2, C x2 → (¬ R x1 x2)))) := by grind

-- emptyRows 4   all x:A | x !in B iff some x.R
theorem emptyRows_4 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → ((¬ B x1) ↔ (∃ x2, R x1 x2))) := by grind

-- emptyRows 5   (all x:A | no x.R implies x in B) and no B.R
theorem emptyRows_5 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C y) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    ((∀ x1, A x1 → ((¬ (∃ x2, R x1 x2)) → B x1)) ∧ (¬ (∃ x3, (∃ x4, B x4 ∧ R x4 x3)))) := by grind

-- emptyColumns 0   all x:A | x in B iff no R.x
-- emptyColumns 1   B = A - C.R
theorem emptyColumns_1 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, B x1 ↔ (A x1 ∧ ¬ (∃ x2, C x2 ∧ R x2 x1))) := by grind

-- emptyColumns 2   all x:A | x in B iff x !in C.R
theorem emptyColumns_2 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, C x2 ∧ R x2 x1)))) := by grind

-- emptyColumns 3   all x:A | x in B iff (all y:C | y->x !in R)
theorem emptyColumns_3 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (∀ x2, C x2 → (¬ R x2 x1)))) := by grind

-- emptyColumns 4   all x:A | x !in B iff some R.x
theorem emptyColumns_4 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, A x1 → ((¬ B x1) ↔ (∃ x2, R x2 x1))) := by grind

-- emptyColumns 5   (all x:A | no R.x implies x in B) and no R.B
theorem emptyColumns_5 (_h0 : ∀ x, B x → A x) (_h1 : ∀ x y, R x y → C x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    ((∀ x1, A x1 → ((¬ (∃ x2, R x2 x1)) → B x1)) ∧ (¬ (∃ x3, (∃ x4, R x3 x4 ∧ B x4)))) := by grind

-- sources 0   all x:A | x in B iff no R.x
-- sources 1   all x:A | x in B iff x !in A.^R
theorem sources_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, A x2 ∧ (Walk (fun s t => R s t) x2 x1))))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sources 2   all x:A | x in B iff no ^R.x
theorem sources_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, (Walk (fun s t => R s t) x2 x1))))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sources 3   B = A - A.^R
theorem sources_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x2 x1)))) ↔
    (∀ x1, B x1 ↔ (A x1 ∧ ¬ (∃ x2, A x2 ∧ (Walk (fun s t => R s t) x2 x1)))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sinks 0   all x:A | x in B iff no x.R
-- sinks 1   all x:A | x in B iff no x.^R
theorem sinks_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, (Walk (fun s t => R s t) x1 x2))))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sinks 2   all x:A | x in B iff x !in (^R).A
theorem sinks_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, (Walk (fun s t => R s t) x1 x2) ∧ A x2)))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sinks 3   all x:A | x !in B iff some x.^R
theorem sinks_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, A x1 → ((¬ B x1) ↔ (∃ x2, (Walk (fun s t => R s t) x1 x2)))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- sinks 4   B = A - (^R).A
theorem sinks_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) (_h2 : ∀ x, B x → A x) :
    (∀ x1, A x1 → (B x1 ↔ (¬ (∃ x2, R x1 x2)))) ↔
    (∀ x1, B x1 ↔ (A x1 ∧ ¬ (∃ x2, (Walk (fun s t => R s t) x1 x2) ∧ A x2))) := by
  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h
  grind [→ endpoints]

-- stronglyConnected 0   all x:A | A = x.*R
-- stronglyConnected 1   all x:A | A in x.*R
theorem stronglyConnected_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- stronglyConnected 2   all x:A | A-x in x.^R
theorem stronglyConnected_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (A x2 ∧ ¬ (x2 = x1)) → (Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- stronglyConnected 3   all x:A | A = x.^R + x
theorem stronglyConnected_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 ↔ ((Walk (fun s t => R s t) x1 x2) ∨ (x2 = x1)))) := by grind [→ endpoints]

-- stronglyConnected 4   all x:A, y:A | y in x.*R
theorem stronglyConnected_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) := by grind [→ endpoints]

-- stronglyConnected 5   all x:A, y:A | x!=y implies y in x.^R
theorem stronglyConnected_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((¬ (x1 = x2)) → (Walk (fun s t => R s t) x1 x2)))) := by grind [→ endpoints]

-- stronglyConnected 6   A->A in *R
theorem stronglyConnected_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1 x2, (A x1 ∧ A x2) → (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2)) := by grind [→ endpoints]

-- stronglyConnected 7   (A->A - iden) in ^R
theorem stronglyConnected_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => R s t) x1 x2))) ↔
    (∀ x1 x2, ((A x1 ∧ A x2) ∧ ¬ (x1 = x2)) → (Walk (fun s t => R s t) x1 x2)) := by grind [→ endpoints]

-- weaklyConnected 0   all x:A | A = x.*(R+~R)
-- weaklyConnected 1   all x:A | A in x.*(R+~R)
theorem weaklyConnected_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) := by grind [→ endpoints]

-- weaklyConnected 2   all x:A | A-x in x.^(R+~R)
theorem weaklyConnected_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, (A x2 ∧ ¬ (x2 = x1)) → (Walk (fun s t => (R s t ∨ R t s)) x1 x2))) := by grind [→ endpoints]

-- weaklyConnected 3   all x:A | A = x.^(R+~R) + x
theorem weaklyConnected_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 ↔ ((Walk (fun s t => (R s t ∨ R t s)) x1 x2) ∨ (x2 = x1)))) := by grind [→ endpoints]

-- weaklyConnected 4   all x:A, y:A | y in x.*(R+~R)
theorem weaklyConnected_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) := by grind [→ endpoints]

-- weaklyConnected 5   all x:A, y:A | x!=y implies y in x.^(R+~R)
theorem weaklyConnected_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → ((¬ (x1 = x2)) → (Walk (fun s t => (R s t ∨ R t s)) x1 x2)))) := by grind [→ endpoints]

-- weaklyConnected 6   A->A in *(R+~R)
theorem weaklyConnected_6 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1 x2, (A x1 ∧ A x2) → (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2)) := by grind [→ endpoints]

-- weaklyConnected 7   (A->A - iden) in ^(R+~R)
theorem weaklyConnected_7 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1, A x1 → (∀ x2, A x2 ↔ (x1 = x2 ∨ Walk (fun s t => (R s t ∨ R t s)) x1 x2))) ↔
    (∀ x1 x2, ((A x1 ∧ A x2) ∧ ¬ (x1 = x2)) → (Walk (fun s t => (R s t ∨ R t s)) x1 x2)) := by grind [→ endpoints]

-- transitive 0   R = ^R
-- transitive 1   R.R in R
theorem transitive_1 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (Walk (fun s t => R s t) x1 x2)) ↔
    (∀ x1 x2, (∃ x3, R x1 x3 ∧ R x3 x2) → R x1 x2) := by rw [transitive_iff]; grind

-- transitive 2   all x:A,y:A,z:A | x->y in R and y->z in R implies x->z in R
theorem transitive_2 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (Walk (fun s t => R s t) x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (∀ x3, A x3 → ((R x1 x2 ∧ R x2 x3) → R x1 x3)))) := by rw [transitive_iff]; grind

-- transitive 3   all x:A | x.R.R in x.R
theorem transitive_3 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (Walk (fun s t => R s t) x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, (∃ x3, R x1 x3 ∧ R x3 x2) → R x1 x2)) := by rw [transitive_iff]; grind

-- transitive 4   all x:A, y:x.R | y.R in x.R
theorem transitive_4 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (Walk (fun s t => R s t) x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, R x1 x2 → (∀ x3, R x2 x3 → R x1 x3))) := by rw [transitive_iff]; grind

-- transitive 5   all x:A, y:A | x->y in R implies y.R in x.R
theorem transitive_5 (_h0 : ∀ x y, R x y → A x) (_h1 : ∀ x y, R x y → A y) :
    (∀ x1 x2, R x1 x2 ↔ (Walk (fun s t => R s t) x1 x2)) ↔
    (∀ x1, A x1 → (∀ x2, A x2 → (R x1 x2 → (∀ x3, R x2 x3 → R x1 x3)))) := by rw [transitive_iff]; grind

end RankedRules
