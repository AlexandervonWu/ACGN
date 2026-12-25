import Std

/-! Counting and scope laws for scope-preserving normalization.
A value of α may itself be the entire assignment tuple. A dependent domain
or disjointness requirement can be included in the admissibility predicate. -/
namespace BinderReplay

def Lone {α : Type} (P : α → Prop) : Prop :=
  ∀ x y, P x → P y → x = y

def One {α : Type} (P : α → Prop) : Prop :=
  (∃ x, P x) ∧ Lone P

theorem lone_congr {α : Type} {P Q : α → Prop} (h : ∀ x, P x ↔ Q x) :
    Lone P ↔ Lone Q :=
  ⟨fun f x y a b => f x y ((h x).mpr a) ((h y).mpr b),
   fun f x y a b => f x y ((h x).mp a) ((h y).mp b)⟩

theorem one_congr {α : Type} {P Q : α → Prop} (h : ∀ x, P x ↔ Q x) :
    One P ↔ One Q :=
  and_congr (exists_congr h) (lone_congr h)

/-- Keep a tuple as one assignment. With its domain retained, an additional
copy of the admissibility guard inside the same binder is redundant. -/
theorem retainTuple {α : Type} (D P : α → Prop) :
    (One (fun t => D t ∧ P t) ↔ One (fun t => D t ∧ (D t ∧ P t))) ∧
    (Lone (fun t => D t ∧ P t) ↔ Lone (fun t => D t ∧ (D t ∧ P t))) := by
  have h : ∀ t, D t ∧ P t ↔ D t ∧ (D t ∧ P t) := by
    intro t
    exact ⟨fun a => ⟨a.1, a⟩, fun a => a.2⟩
  exact ⟨one_congr h, lone_congr h⟩

/-- Keep distinct counting sites nested, even on equal carriers. -/
theorem retainNested {α β : Type} {P Q : α → β → Prop}
    (h : ∀ x y, P x y ↔ Q x y) :
    (One (fun x => One (P x)) ↔ One (fun x => One (Q x))) ∧
    (Lone (fun x => Lone (P x)) ↔ Lone (fun x => Lone (Q x))) :=
  ⟨one_congr (fun x => one_congr (h x)), lone_congr (fun x => lone_congr (h x))⟩

/-- Three pairs across two rows. Exactly one row contains exactly one pair.
Only one row has at most one pair. Neither tuple count agrees with nesting. -/
theorem count_counterexample :
    let R := fun x y : Bool => x = true ∨ y = true
    (One (fun x => One (R x)) ∧ ¬ One (fun t : Bool × Bool => R t.1 t.2)) ∧
    (Lone (fun x => Lone (R x)) ∧ ¬ Lone (fun t : Bool × Bool => R t.1 t.2)) := by
  dsimp only
  have bad : ¬ Lone (fun t : Bool × Bool => t.1 = true ∨ t.2 = true) := by
    intro h
    have e := h (true, false) (false, true) (Or.inl rfl) (Or.inr rfl)
    contradiction
  have row : ∀ x : Bool, Lone (fun y => x = true ∨ y = true) → x = false := by
    intro x h
    cases x with
    | false => rfl
    | true => exact h true false (Or.inl rfl) (Or.inl rfl)
  have single : One (fun y : Bool => false = true ∨ y = true) := by
    refine ⟨⟨true, Or.inr rfl⟩, ?_⟩
    intro x y hx hy
    exact (hx.resolve_left (by decide)).trans (hy.resolve_left (by decide)).symm
  exact ⟨⟨⟨⟨false, single⟩, fun x y hx hy => (row x hx.2).trans (row y hy.2).symm⟩,
           fun h => bad h.2⟩,
         ⟨fun x y hx hy => (row x hx).trans (row y hy).symm, bad⟩⟩

/-- Sharing the inner universal is valid while the outer guard stays outside. -/
theorem guardedAll {α : Type} (G : Prop) (P Q : α → Prop) :
    (G ∧ (∀ x, P x) ∧ (∀ x, Q x)) ↔ (G ∧ ∀ x, P x ∧ Q x) :=
  ⟨fun h => ⟨h.1, fun x => ⟨h.2.1 x, h.2.2 x⟩⟩,
   fun h => ⟨h.1, fun x => (h.2 x).1, fun x => (h.2 x).2⟩⟩

theorem inhabitedAll {α : Type} (w : α) (G : Prop) (P : α → Prop) :
    (G ∧ ∀ x, P x) ↔ (∀ x, G ∧ P x) :=
  ⟨fun h x => ⟨h.1, h.2 x⟩, fun h => ⟨(h w).1, fun x => (h x).2⟩⟩

theorem guardedSome {α : Type} (G : Prop) (P Q : α → Prop) :
    (G → (∃ x, P x) ∨ (∃ x, Q x)) ↔ (G → ∃ x, P x ∨ Q x) := by
  simp only [exists_or]

theorem inhabitedSome {α : Type} (w : α) (G : Prop) (P : α → Prop) :
    (G → ∃ x, P x) ↔ (∃ x, G → P x) := by
  constructor
  · intro h
    by_cases g : G
    · obtain ⟨x, hx⟩ := h g
      exact ⟨x, fun _ => hx⟩
    · exact ⟨w, fun a => False.elim (g a)⟩
  · rintro ⟨x, hx⟩ g
    exact ⟨x, hx g⟩

theorem empty_counterexamples :
    (¬ (False ∧ ∀ _ : Empty, True)) ∧ (∀ _ : Empty, False ∧ True) ∧
    (False → ∃ _ : Empty, True) ∧ ¬ (∃ _ : Empty, False → True) :=
  ⟨fun h => h.1, fun x => (nomatch x), fun h => False.elim h, fun ⟨x, _⟩ => nomatch x⟩

end BinderReplay

namespace BinderReplay

/-- Multiple declarations bound by a single count range over one dependent
assignment. Regroup declaration syntax without moving any range or scope. -/
theorem keepOwner {α : Type} {β : α → Type} (range : (x : α) → β x → Prop)
    (P Q : (x : α) → β x → Prop) (h : ∀ x y, range x y → (P x y ↔ Q x y)) :
    let tuple := fun (R : (x : α) → β x → Prop) (t : Sigma β) => range t.1 t.2 ∧ R t.1 t.2
    (One (tuple P) ↔ One (tuple Q)) ∧ (Lone (tuple P) ↔ Lone (tuple Q)) := by
  intro tuple
  have step : ∀ t, tuple P t ↔ tuple Q t := by
    intro t
    exact ⟨fun a => ⟨a.1, (h _ _ a.1).mp a.2⟩, fun a => ⟨a.1, (h _ _ a.1).mpr a.2⟩⟩
  exact ⟨one_congr step, lone_congr step⟩
end BinderReplay
