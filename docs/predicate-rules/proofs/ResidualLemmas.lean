import RankedRules

namespace ResidualLemmas
open RankedRules

variable {U : Type}

theorem reverseWalk (r : U → U → Prop) (x y : U) :
    Walk (fun a b => r b a) x y ↔ Walk r y x := by
  constructor
  · intro h
    induction h with
    | edge h => exact .edge h
    | concat _ _ a b => exact .concat b a
  · intro h
    induction h with
    | edge h => exact .edge h
    | concat _ _ a b => exact .concat b a

theorem stepAlways (p : Nat → U → Prop) :
    (∀ t, ∀ x, p t x → p (t + 1) x) ↔
    (∀ t, ∀ x, p t x → ∀ s, t ≤ s → p s x) := by
  constructor
  · intro h t x hx s hs
    induction hs with
    | refl => exact hx
    | step _ ih => exact h _ x ih
  · intro h t x hx
    exact h t x hx _ (Nat.le_succ _)

theorem onceOutside (p : Nat → U → Prop) :
    (∀ t : Nat, ∀ x, p t x → ∃ u, u ≤ t ∧ ¬ p u x) ↔ (∀ x, ¬ p 0 x) := by
  constructor
  · intro h x hx
    obtain ⟨u, hu, hnu⟩ := h 0 x hx
    exact hnu ((Nat.eq_zero_of_le_zero hu).symm ▸ hx)
  · intro h t x _
    exact ⟨0, Nat.zero_le _, h x⟩

theorem releaseStep (p q : Nat → U → Prop) :
    (∀ t : Nat, ∀ x, p t x → ∀ s : Nat, t ≤ s →
       p s x ∨ ∃ u : Nat, t ≤ u ∧ u < s ∧ q u x) ↔
    (∀ t : Nat, ∀ x, p t x → ¬ p (t+1) x → q t x) := by
  constructor
  · intro h t x hx hn
    rcases h t x hx _ (Nat.le_succ t) with hp | ⟨u, ha, hb, hq⟩
    · exact False.elim (hn hp)
    · have he : u = t := by omega
      exact he ▸ hq
  · intro h t x hx s hs
    induction hs with
    | refl => exact .inl hx
    | @step n hn ih =>
      by_cases hp : p (n+1) x
      · exact .inl hp
      · right
        rcases ih with hprev | ⟨u, ha, hb, hq⟩
        · exact ⟨n, hn, Nat.lt_succ_self _, h n x hprev hp⟩
        · exact ⟨u, ha, Nat.lt_succ_of_lt hb, hq⟩

theorem futureLoss (p : Nat → U → Prop) :
    (∃ t x, p t x ∧ ∃ s, t ≤ s ∧ ¬ p s x) ↔ (∃ t x, p t x ∧ ¬ p (t+1) x) := by
  constructor
  · rintro ⟨t,x,h,s,le,hn⟩
    apply Classical.byContradiction
    intro he
    have stable : ∀ t x, p t x → p (t+1) x := by
      intro t x hx
      exact Classical.byContradiction fun h' => he ⟨t,x,hx,h'⟩
    exact hn ((stepAlways p).mp stable t x h s le)
  · rintro ⟨t,x,h,hn⟩
    exact ⟨t,x,h,t+1,Nat.le_succ _,hn⟩

theorem guardedStep (p q : Nat → U → Prop) (sub : ∀ t x, p t x → q t x) :
    (∀ t x, q t x → p t x → ∀ s, t ≤ s → p s x) ↔ (∀ t x, p t x → p (t+1) x) := by
  rw [stepAlways]
  exact ⟨fun h t x hx => h t x (sub t x hx) hx, fun h t x _ => h t x⟩

theorem eventualTail (p q : Nat → U → Prop) (sub : ∀ t x, p t x → q t x) :
    (∃ t x, q t x ∧ ∃ s, t ≤ s ∧ ∀ r, s ≤ r → p r x) ↔
      (∃ t x, q t x ∧ ∀ r, t ≤ r → p r x) := by
  constructor
  · rintro ⟨t,x,_,s,_,h⟩
    exact ⟨s,x,sub s x (h s (Nat.le_refl _)),h⟩
  · rintro ⟨t,x,h,h'⟩
    exact ⟨t,x,h,t,Nat.le_refl _,h'⟩

theorem guardedTail (p : Nat → U → Prop) :
    (∀ t, (∃ x, p t x) → ∀ s, t ≤ s → ∀ x, p s x → p (s+1) x) ↔
      (∀ t x, p t x → p (t+1) x) :=
  ⟨fun h t x hx => h t ⟨x,hx⟩ t (Nat.le_refl _) x hx, fun h _ _ s _ => h s⟩

end ResidualLemmas
