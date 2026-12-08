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

/- P and Q may be heterogeneous products of any number of retained columns.
   A projection selects one coordinate from the supplying tuple. Its bound
   ranges over every tuple actually denoted by that operand. -/
theorem retained_left_column (r : P → X → Prop) (s : X → Q → Prop)
    (column : P → A) (carrier : A → Prop)
    (source : ∀ p x, r p x → carrier (column p)) :
    ∀ p q, join r s p q → carrier (column p) := by
  rintro p q ⟨x, hr, _⟩
  exact source p x hr

theorem retained_right_column (r : P → X → Prop) (s : X → Q → Prop)
    (column : Q → A) (carrier : A → Prop)
    (source : ∀ x q, s x q → carrier (column q)) :
    ∀ p q, join r s p q → carrier (column q) := by
  rintro p q ⟨x, _, hs⟩
  exact source x q hs

/-- A retained coordinate observed at a different instant needs the
    source carrier to remain within the carrier at the observation instant. -/
theorem retained_column_at_observation (value atSource atObservation : Rel A)
    (supplied : subset value atSource) (transport : subset atSource atObservation) :
    subset value atObservation :=
  RelativeRelation.transport_membership supplied transport

/-- A ternary field bounded in its middle column keeps this bound after
    joining away both outer columns. Either selector can be arbitrary. -/
theorem retained_middle_after_two_joins (left : L → Prop) (field : L → M × R → Prop)
    (right : R → Prop) (carrier : M → Prop)
    (source : ∀ l pair, field l pair → carrier pair.1) :
    ∀ m, join (fun m r => join (fun _ : Unit => left) field () (m, r))
      (fun r (_ : Unit) => right r) m () → carrier m := by
  intro m hm
  apply retained_left_column _ _ id carrier _ m () hm
  intro m' r hr
  exact retained_right_column _ field Prod.fst carrier source () (m', r) hr

/-- Enumerating a larger proven carrier and testing the original domain
    expresses the original universal quantifier. -/
theorem bounded_forall_with_source_carrier (domain carrier body : A → Prop)
    (source : ∀ a, domain a → carrier a) :
    boundedForall domain body ↔ boundedForall carrier (fun a => domain a → body a) := by
  constructor
  · intro h a _ ha
    exact h a ha
  · intro h a ha
    exact h a (source a ha) ha

/-- A bound on the eliminated coordinate can hold on both sides while
    the surviving coordinate is outside that carrier. -/
theorem consumed_column_counterexample :
    ∃ (r : Bool → Bool → Prop) (s : Bool → Unit → Prop) (carrier : Bool → Prop),
      (∀ p x, r p x → carrier x) ∧ (∀ x q, s x q → carrier x) ∧
      ∃ p, join r s p () ∧ ¬ carrier p := by
  refine ⟨fun p x => p = false ∧ x = true, fun x _ => x = true, fun x => x = true,
    fun _ _ h => h.2, fun _ _ h => h, false, ⟨true, ⟨rfl, rfl⟩, rfl⟩, ?_⟩
  decide

/-- If the actual boundary selector is wider than its nominal classifier,
    narrowing a two-branch supplier to the nominally selected branch may
    lose an output value. The actual selector overlaps its classifier. -/
theorem narrowed_selector_counterexample :
    ∃ (r : Bool → Bool → Prop) (declared actual : Bool → Unit → Prop) (carrier : Bool → Prop),
      (∀ x q, declared x q → actual x q) ∧ (∃ x, declared x ()) ∧
      (∀ p, join r declared p () → carrier p) ∧
      ∃ p, join r actual p () ∧ ¬ carrier p := by
  refine ⟨fun p x => p = x, fun x _ => x = false, fun _ _ => True, fun p => p = false,
    fun _ _ _ => trivial, ⟨false, rfl⟩, ?_, true, ⟨true, rfl, trivial⟩, ?_⟩
  · rintro p ⟨x, hp, hx⟩
    exact hp.trans hx
  · decide

/-- The supplying slot can satisfy a changing carrier at capture time and
    fail it at observation time, even when the join retains the same atom. -/
theorem retained_column_state_counterexample :
    ∃ (r : Bool → Unit → Prop) (s : Unit → Unit → Prop) (carrier : Bool → Bool → Prop),
      (∀ p x, r p x → carrier false p) ∧
      ∃ p, join r s p () ∧ ¬ carrier true p := by
  refine ⟨fun p _ => p = false, fun _ _ => True, fun state p => p = state,
    fun _ _ h => h, false, ⟨(), rfl, trivial⟩, ?_⟩
  decide

end RexGenJoins
