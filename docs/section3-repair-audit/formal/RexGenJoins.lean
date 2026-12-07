import RelativeRelation

/- Relational joins from Wang et al., ABZ 2018, Table 1. P and Q below
   stand for whole tuples of retained columns (Unit for an empty prefix
   or suffix). X stands for the single column consumed by Alloy join. -/
namespace RexGenJoins

def join (r : P → X → Prop) (s : X → Q → Prop) (p : P) (q : Q) :=
  ∃ x, r p x ∧ s x q

theorem product_right (r : P → X → Prop) (s : X → Q → Prop) (t : Z → Prop)
    (p : P) (q : Q) (z : Z) :
    join r (fun x q => s x q ∧ t z) p q ↔ join r s p q ∧ t z := by
  constructor
  · rintro ⟨x, hr, hs, ht⟩
    exact ⟨⟨x, hr, hs⟩, ht⟩
  · rintro ⟨⟨x, hr, hs⟩, ht⟩
    exact ⟨x, hr, hs, ht⟩

theorem product_left (t : Z → Prop) (r : P → X → Prop) (s : X → Q → Prop)
    (z : Z) (p : P) (q : Q) :
    join (fun p x => t z ∧ r p x) s p q ↔ t z ∧ join r s p q := by
  constructor
  · rintro ⟨x, ⟨ht, hr⟩, hs⟩
    exact ⟨ht, x, hr, hs⟩
  · rintro ⟨ht, x, hr, hs⟩
    exact ⟨x, ⟨ht, hr⟩, hs⟩

-- Either a declared nonempty boundary or a column in the retained tuple
-- provides a witness. This includes an empty boundary with an empty result.
theorem project_left (a : X → Prop) (b : Q → Prop)
    (inhabitedWhenNeeded : ∀ q, b q → ∃ x, a x) (q : Q) :
    (∃ x, a x ∧ (a x ∧ b q)) ↔ b q := by
  constructor
  · rintro ⟨_, _, _, hb⟩
    exact hb
  · intro hb
    obtain ⟨x, ha⟩ := inhabitedWhenNeeded q hb
    exact ⟨x, ha, ha, hb⟩

theorem project_right (a : X → Prop) (b : Q → Prop)
    (inhabitedWhenNeeded : ∀ q, b q → ∃ x, a x) (q : Q) :
    (∃ x, (b q ∧ a x) ∧ a x) ↔ b q := by
  constructor
  · rintro ⟨_, ⟨hb, _⟩, _⟩
    exact hb
  · intro hb
    obtain ⟨x, ha⟩ := inhabitedWhenNeeded q hb
    exact ⟨x, ⟨hb, ha⟩, ha⟩

theorem column_gives_witness (a : X → Prop) (b : Q → Prop) (column : Q → X)
    (typed : ∀ q, b q → a (column q)) : ∀ q, b q → ∃ x, a x :=
  fun q h => ⟨column q, typed q h⟩

-- Here a,b are unary on the consumed boundary. Difference on tuples
-- with retained columns does not by itself make their join empty.
theorem disjoint_product_right (a b : X → Prop) (c : Q → Prop) (q : Q)
    (disjoint : ∀ x, a x → b x → False) :
    ¬ ∃ x, a x ∧ (b x ∧ c q) := fun ⟨x, ha, hb, _⟩ => disjoint x ha hb

theorem disjoint_product_left (a b : X → Prop) (c : Q → Prop) (q : Q)
    (disjoint : ∀ x, a x → b x → False) :
    ¬ ∃ x, (c q ∧ b x) ∧ a x := fun ⟨x, ⟨_, hb⟩, ha⟩ => disjoint x ha hb

theorem diff_disjoint (a b : X → Prop) (x : X) :
    ((a x ∧ ¬ b x) → b x → False) ∧ (a x → (b x ∧ ¬ a x) → False) :=
  ⟨fun h => h.2, fun ha h => h.2 ha⟩

theorem unary_converse_left (a : X → Prop) (r : Y → X → Prop) (y : Y) :
    (∃ x, a x ∧ r y x) ↔ ∃ x, r y x ∧ a x :=
  ⟨fun ⟨x, ha, hr⟩ => ⟨x, hr, ha⟩, fun ⟨x, hr, ha⟩ => ⟨x, ha, hr⟩⟩

theorem unary_converse_right (a : X → Prop) (r : X → Y → Prop) (y : Y) :
    (∃ x, r x y ∧ a x) ↔ ∃ x, a x ∧ r x y :=
  (unary_converse_left a (fun y x => r x y) y).symm

abbrev Plus (r : X → X → Prop) := PositivePath r

private theorem end_edges {r : X → X → Prop} {x y : X} (h : Plus r x y) :
    (∃ z, r x z) ∧ (∃ z, r z y) := by
  induction h with
  | single edge => exact ⟨⟨_, edge⟩, ⟨_, edge⟩⟩
  | tail _ edge ih => exact ⟨ih.1, ⟨_, edge⟩⟩

-- Each image requires only one bounded endpoint of an edge.
theorem carrier_plus_left (a : X → Prop) (r : X → X → Prop)
    (domain : ∀ {x y}, r x y → a x) (y : X) :
    (∃ x, a x ∧ Plus r x y) ↔ ∃ x, a x ∧ r x y := by
  constructor
  · rintro ⟨_, _, h⟩
    obtain ⟨x, edge⟩ := (end_edges h).2
    exact ⟨x, domain edge, edge⟩
  · rintro ⟨x, ha, edge⟩
    exact ⟨x, ha, .single edge⟩

theorem carrier_plus_right (a : X → Prop) (r : X → X → Prop)
    (rangeBound : ∀ {x y}, r x y → a y) (x : X) :
    (∃ y, Plus r x y ∧ a y) ↔ ∃ y, r x y ∧ a y := by
  constructor
  · rintro ⟨_, h, _⟩
    obtain ⟨y, edge⟩ := (end_edges h).1
    exact ⟨y, edge, rangeBound edge⟩
  · rintro ⟨y, edge, ha⟩
    exact ⟨y, .single edge, ha⟩

theorem carrier_plus_left_range (a : X → Prop) (r : X → X → Prop)
    (rangeBound : ∀ {x y}, r x y → a y) (y : X) :
    (∃ x, a x ∧ Plus r x y) ↔ ∃ x, a x ∧ r x y := by
  constructor
  · rintro ⟨x, hx, h⟩
    cases h with
    | single edge => exact ⟨x, hx, edge⟩
    | tail path edge =>
      obtain ⟨_, prev⟩ := (end_edges path).2
      exact ⟨_, rangeBound prev, edge⟩
  · rintro ⟨x, ha, edge⟩; exact ⟨x, ha, .single edge⟩

theorem carrier_plus_right_domain (a : X → Prop) (r : X → X → Prop)
    (domain : ∀ {x y}, r x y → a x) (x : X) :
    (∃ y, Plus r x y ∧ a y) ↔ ∃ y, r x y ∧ a y := by
  constructor
  · rintro ⟨y, h, hy⟩
    induction h with
    | single edge => exact ⟨_, edge, hy⟩
    | tail _ edge ih => exact ih (domain edge)
  · rintro ⟨y, edge, hy⟩; exact ⟨y, .single edge, hy⟩

-- In temporal Alloy the diagonal is restricted to the *current* universe,
-- while edges may mention atoms from another state.

theorem carrier_star_left (u a : X → Prop) (r : X → X → Prop)
    (current : ∀ x, a x → u x) (rangeBound : ∀ {x y}, r x y → a y) (y : X) :
    (∃ x, a x ∧ RelativeRelation.star u r x y) ↔ a y := by
  constructor
  · rintro ⟨x, ha, ⟨eq, _⟩ | path⟩
    · exact eq ▸ ha
    · obtain ⟨_, edge⟩ := (end_edges path).2
      exact rangeBound edge
  · exact fun ha => ⟨y, ha, Or.inl ⟨rfl, current y ha⟩⟩

theorem carrier_star_right (u a : X → Prop) (r : X → X → Prop)
    (current : ∀ x, a x → u x) (domain : ∀ {x y}, r x y → a x) (x : X) :
    (∃ y, RelativeRelation.star u r x y ∧ a y) ↔ a x := by
  constructor
  · rintro ⟨y, ⟨eq, _⟩ | path, ha⟩
    · exact eq.symm ▸ ha
    · obtain ⟨_, edge⟩ := (end_edges path).1
      exact domain edge
  · exact fun ha => ⟨x, Or.inl ⟨rfl, current x ha⟩, ha⟩

theorem noncurrent_star_counterexample :
    ¬ (∃ x : Unit, RelativeRelation.star (fun _ => False) (fun _ _ => False) x ()) := by
  rintro ⟨x, ⟨_, h⟩ | path⟩
  · exact h
  · obtain ⟨_, h⟩ := (end_edges path).1
    exact h

-- Factoring intersection can identify two witnesses only when uniqueness is
-- known for the shared join boundary; the symmetric input uses the same lemma.
theorem singleton_intersection (a : X → Prop) (b c : X → Prop)
    (unique : ∀ x y, a x → a y → x = y) :
    ((∃ x, a x ∧ b x) ∧ (∃ x, a x ∧ c x)) ↔ ∃ x, a x ∧ b x ∧ c x := by
  constructor
  · rintro ⟨⟨x, hx, hb⟩, ⟨y, hy, hc⟩⟩
    cases unique x y hx hy
    exact ⟨x, hx, hb, hc⟩
  · rintro ⟨x, hx, hb, hc⟩
    exact ⟨⟨x, hx, hb⟩, ⟨x, hx, hc⟩⟩

theorem unrestricted_intersection_counterexample :
    ((∃ x : Bool, x = true) ∧ (∃ x : Bool, x = false)) ∧
    ¬ ∃ x : Bool, x = true ∧ x = false := by decide

end RexGenJoins
