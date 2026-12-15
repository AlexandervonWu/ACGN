import OpenLine

namespace OpenTime

variable {U : Type}

theorem escape (P : Nat → U → U → Prop) (A B : U → Prop)
    (dom : ∀ t x y, P t x y → A x) (ran : ∀ t x y, P t x y → B y)
    (fn : ∀ t x y z, P t x y → P t x z → y = z) :
    (∀ t : Nat, 0 ≤ t → ∀ x, A x → (∃ y, P t x y) →
      ∃ u : Nat, t ≤ u ∧ ¬ (∀ y, P u x y ↔ P (u+1) x y)) ↔
    (∀ x y, A x ∧ B y → ¬ ∃ t : Nat, 0 ≤ t ∧
      ∀ u : Nat, t ≤ u → ∀ z, P u x z ↔ z = y) := by
  constructor
  · rintro h x y d ⟨t,ht,stay⟩
    obtain ⟨u,l,diff⟩ := h t ht x d.1 ⟨y,(stay _ (Nat.le_refl _) _).mpr rfl⟩
    exact diff fun z => (stay u l z).trans (stay (u+1) (Nat.le.step l) z).symm
  · rintro h t ht x _ ⟨y,p⟩
    apply Classical.byContradiction
    intro n
    refine h x y ⟨dom _ _ _ p,ran _ _ _ p⟩ ⟨t,ht,?_⟩
    intro u l
    have stable : P u x y := by
      induction l with
      | refl => exact p
      | @step u l ih =>
        have eq : ∀ z, P u x z ↔ P (u+1) x z := Classical.byContradiction fun ne => n ⟨_,l,ne⟩
        exact (eq y).mp ih
    exact fun z => ⟨fun v => fn _ _ _ _ v stable, fun eq => eq.symm ▸ stable⟩

theorem afterLoss (P : Nat → U → U → Prop) (A : U → Prop)
    (fn : ∀ t x y z, P t x y → P t x z → y = z) :
    (∀ t : Nat, 0 ≤ t → ∀ x, A x →
      ((∃ y, P t x y ∧ ∀ z, P t x z → z = y) ∧ ¬ (∃ y, P (t+1) x y)) →
      ∀ u : Nat, t ≤ u → ¬ ∃ y, P (u+1) x y) ↔
    (∀ x, A x → ∀ t : Nat, 0 ≤ t →
      ((¬ ∃ y, P t x y) ∧ (∃ s : Nat, s ≤ t ∧ ∃ y, P s x y)) →
      ∀ u : Nat, t ≤ u → ¬ ∃ y, P u x y) := by
  constructor
  · rintro h x hx t _ ⟨gone,s,l,y,py⟩ u le hu
    have someAt : ∀ v, s ≤ v → v ≤ u → ∃ z, P v x z := by
      intro v sv
      induction sv with
      | refl => exact fun _ => ⟨_,py⟩
      | @step v _ ih =>
        intro hle
        obtain ⟨z,hz⟩ := ih (by omega)
        apply Classical.byContradiction
        intro n
        have step := h v (Nat.zero_le _) x hx ⟨⟨z,hz,fun _ f => fn _ _ _ _ f hz⟩,n⟩
        have eq : u = u - 1 + 1 := by omega
        exact step (u-1) (by omega) (by rw [← eq]; exact hu)
    exact gone (someAt t l le)
  · rintro h t _ x hx ⟨⟨y,hy,_⟩,n⟩ u tu
    exact h x hx (t+1) (Nat.zero_le _) ⟨n,t,Nat.le_succ _,y,hy⟩ (u+1) (by omega)

theorem released (P Q : Nat → Prop) :
    (∀ t : Nat, (P t ∧ ¬ Q t) → ∀ u : Nat, t ≤ u →
      P u ∨ ∃ v : Nat, t ≤ v ∧ v < u ∧ Q v) ↔
    (∀ t : Nat, (P t ∧ ¬ Q t) → P (t+1)) := by
  constructor
  · intro h t d
    rcases h t d _ (Nat.le_succ _) with p | ⟨v,a,b,q⟩
    · exact p
    · have eq : v = t := by omega
      exact False.elim (d.2 (eq ▸ q))
  · intro h t d u le
    induction le with
    | refl => exact .inl d.1
    | @step v vt ih =>
      rcases ih with p | ⟨s,l,b,q⟩
      · by_cases q : Q v
        · exact .inr ⟨v,vt,Nat.lt_succ_self _,q⟩
        exact .inl (h v ⟨p,q⟩)
      exact .inr ⟨s,l,by omega,q⟩

end OpenTime
