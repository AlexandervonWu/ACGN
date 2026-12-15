import OrderedRules

namespace OpenGraph
open RankedRules FiniteWalks

variable {U : Type} {R : U → U → Prop} {x y z : U}

theorem includeWalk {F G : U → U → Prop} (sub : ∀ x y, F x y → G x y)
    (h : Walk F x y) : Walk G x y := by
  induction h with
  | edge e => exact .edge (sub _ _ e)
  | concat _ _ a b => exact .concat a b

theorem preserve (P : U → Prop) (F : U → U → Prop) (step : ∀ x y, P x → F x y → P y) :
    ∀ x y, P x → Walk F x y → P y := by
  intro x y hx path
  induction path with
  | edge e => exact step _ _ hx e
  | concat _ _ a b => exact b (a hx)

theorem cycle (R : U → U → Prop) (x : U) :
    Walk R x x ↔ ∃ y, R x y ∧ Walk R y x := by
  constructor
  · intro h
    obtain ⟨y,f,rfl | p⟩ := head h
    · exact ⟨_,f,.edge f⟩
    exact ⟨_,f,p⟩
  · rintro ⟨_,f,h⟩
    exact .concat (.edge f) h

theorem stepStar (R : U → U → Prop) (x y : U) :
    (∃ z, R x z ∧ (z = y ∨ Walk R z y)) ↔ Walk R x y := by
  refine ⟨?_,head⟩
  rintro ⟨z,e,rfl | p⟩
  · exact .edge e
  exact .concat (.edge e) p

theorem onlyCycle (R : U → U → Prop) (x : U) :
    (∃ y, Walk R x y ∧ Walk R y x) ↔ Walk R x x :=
  ⟨fun ⟨_,p,q⟩ => .concat p q, fun h => ⟨_,h,h⟩⟩

theorem walks (F : U → U → Prop) :
    (∀ x y, F x y → Walk F x y) ∧
    (∀ x y, Walk F x y → ∃ z, F x z ∧ (z = y ∨ Walk F z y)) ∧
    (∀ x y, F x y → F y x → Walk F x x) ∧
    (∀ x y, F x y → Walk F y x → Walk F x x) := by
  refine ⟨fun _ _ e => .edge e,?_,fun _ _ e f => .concat (.edge e) (.edge f),
    fun _ _ e p => .concat (.edge e) p⟩
  exact fun _ _ h => head h

theorem through (F : U → U → Prop) :
    (∀ x y, (∃ z, F x z ∧ Walk F z y) → F x y) ↔
      (∀ x y, F x y ↔ Walk F x y) := by
  constructor
  · intro h x y
    refine ⟨Walk.edge,fun p => ?_⟩
    obtain ⟨z,e,rfl | rest⟩ := head p
    · exact e
    exact h _ _ ⟨z,e,rest⟩
  · rintro h x y ⟨_,e,p⟩
    exact (h x y).mpr (.concat (.edge e) p)

theorem inEdge (A : U → Prop) (F : U → U → Prop)
    (dom : ∀ x y, F x y → A x) (y : U) :
    (∃ x, A x ∧ Walk F x y) ↔ ∃ x, F x y := by
  constructor
  · rintro ⟨x,_,p⟩
    exact (endpoints _ p).2
  · rintro ⟨x,h⟩
    exact ⟨x,dom _ _ h,.edge h⟩

theorem connected (A : U → Prop) (F : U → U → Prop)
    (ran : ∀ x y, F x y → A y) :
    (∀ x, A x → ∀ y, A y ↔ x = y ∨ Walk F x y) ↔
    ((∃ x, A x ∧ ∀ y, A y → y = x) ∨ ∀ x, A x → ∀ y, A y → Walk F x y) := by
  constructor
  · intro h
    by_cases one : ∃ x, A x ∧ ∀ y, A y → y = x
    · exact .inl one
    right
    intro x ax y ay
    rcases (h x ax y).mp ay with rfl | p
    · have other : ∃ z, A z ∧ z ≠ x := by
        apply Classical.byContradiction
        intro none
        exact one ⟨x,ax,fun z az => Classical.byContradiction (fun ne => none ⟨z,az,ne⟩)⟩
      obtain ⟨z,az,ne⟩ := other
      exact .concat (((h x ax z).mp az).resolve_left (Ne.symm ne))
        (((h z az x).mp ax).resolve_left ne)
    exact p
  · intro h x ax y
    constructor
    · intro ay
      rcases h with ⟨z,_,u⟩ | all
      · exact .inl ((u x ax).trans (u y ay).symm)
      exact .inr (all x ax y ay)
    · rintro (rfl | p)
      · exact ax
      obtain ⟨v,hv⟩ := (endpoints _ p).2
      exact ran _ _ hv

theorem withId (F : U → U → Prop) (x y : U) :
    Walk (fun a b => F a b ∨ a = b) x y ↔ x = y ∨ Walk F x y := by
  constructor
  · intro h
    induction h with
    | edge e => exact e.elim (fun f => .inr (.edge f)) Or.inl
    | concat _ _ a b =>
      rcases a with rfl | p
      · exact b
      rcases b with rfl | q
      · exact .inr p
      exact .inr (.concat p q)
  · rintro (rfl | p)
    · exact .edge (.inr rfl)
    exact includeWalk (fun _ _ e => .inl e) p

theorem undirected (F : U → U → Prop) :
    let E := fun x y => F x y ∨ F y x
    (∀ x y, Walk F x y → Walk E x y ∧ Walk E y x) ∧
    (∀ x y z, Walk E x y → Walk E y z → Walk E x z) := by
  refine ⟨?_,fun _ _ _ p q => .concat p q⟩
  intro x y p
  exact ⟨includeWalk (fun _ _ e => .inl e) p, includeWalk (fun _ _ e => .inr e)
    ((ResidualLemmas.reverseWalk F y x).mpr p)⟩

theorem pairIn (F : U → U → Prop) (x y z : U) :
    (∀ a b, ((a = x ∧ b = y) ∨ (a = x ∧ b = z)) → F a b) ↔ F x y ∧ F x z := by
  grind

end OpenGraph
