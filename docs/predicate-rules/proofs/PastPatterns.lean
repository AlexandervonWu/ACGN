/- The twelve declarations below preserve the parameters, typing hypotheses
   and full formulas of the indexed laws, with evaluation time k in place of
   the initial state. Past operators still see the entire prefix through k.
   In particular, shifting a trace and forgetting its past would not suffice. -/

namespace PastPatterns

/-- The requirement at k supplies a historical witness for every later
    occurrence. An atom absent at k can use k itself as its witness. -/
theorem futureOutside {U : Type} (k : Nat) (p : Nat → U → Prop) :
    (∀ t : Nat, k ≤ t → ∀ x, p t x → ∃ u : Nat, u ≤ t ∧ ¬ p u x) ↔
    (∀ x, p k x → ∃ u : Nat, u ≤ k ∧ ¬ p u x) := by
  constructor
  · exact fun h => h k (Nat.le_refl _)
  · intro h t kt x _
    by_cases hx : p k x
    · obtain ⟨u,uk,hu⟩ := h x hx
      exact ⟨u,Nat.le_trans uk kt,hu⟩
    · exact ⟨k,kt,hx⟩

/-- Choose the latest instant at which the atom was outside. -/
theorem sinceOutside (p : Nat → Prop) (k : Nat) :
    (∃ u : Nat, u ≤ k ∧ ¬ p u ∧ (∀ v : Nat, u < v ∧ v ≤ k → p v)) ↔
    (∃ u : Nat, u ≤ k ∧ ¬ p u) := by
  constructor
  · rintro ⟨u,uk,h,_⟩
    exact ⟨u,uk,h⟩
  · induction k with
    | zero =>
      rintro ⟨u,le,h⟩
      exact ⟨u,le,h,fun _ hv => by omega⟩
    | succ k ih =>
      rintro ⟨u,le,h⟩
      by_cases current : p (k+1)
      · have ne : u ≠ k+1 := fun e => h (e.symm ▸ current)
        obtain ⟨j,jk,hj,after⟩ := ih ⟨u,by omega,h⟩
        refine ⟨j,by omega,hj,?_⟩
        intro v hv
        by_cases last : v = k+1
        · exact last.symm ▸ current
        · exact after v (by omega)
      · exact ⟨k+1,Nat.le_refl _,current,fun _ hv => by omega⟩

/-- Past nonmembership for every current member suffices for the future. -/
theorem r0b8b77be731f5bc82d2cc6740d746716cf0f2e520e05887c16a3460badb96ed7 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1, (((p0 k x1)) → (∃ x2 : Nat, x2 ≤ k ∧ (¬ (p0 x2 x1))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p0 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p0 x5 x4)))))) := by
  exact (futureOutside k p0).symm

/-- Intersecting a set with its declared carrier keeps every member. -/
theorem r842a04efe561fac7238b170b9550474451b8b1bb597f208ebcee9098634296d0 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, ((((p0 k x1) ∧ (p1 k x1))) → (∃ x2 : Nat, x2 ≤ k ∧ (¬ (p1 x2 x1))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by
  rw [futureOutside]
  constructor
  · exact fun h x hx => h x ⟨_h0 k x hx,hx⟩
  · exact fun h x hx => h x hx.2

/-- The guarded carrier quantifier ranges over every current member. -/
theorem r9110129336e567ff41fb40914f832a8ddf9470490fb69bed0aef8a8a20db4bf5 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 k x1)) → ((p1 k x1) → (∃ x2 : Nat, x2 ≤ k ∧ (¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by
  rw [futureOutside]
  constructor
  · exact fun h x hx => h x (_h0 k x hx) hx
  · exact fun h x _ hx => h x hx

/-- An occurrence now also witnesses eventual membership. -/
theorem r93dbcd324eec3d94f7ee24fdb639212285f1493a5982cf763688a77fc0c0c1f4 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 k x1)) → ((∃ x2 : Nat, k ≤ x2 ∧ (p1 x2 x1)) → (∃ x3 : Nat, x3 ≤ k ∧ (¬ (p1 x3 x1)))))) ↔
    (∀ x4 : Nat, k ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by
  rw [futureOutside]
  constructor
  · exact fun h x hx => h x (_h0 k x hx) ⟨k,Nat.le_refl _,hx⟩
  · intro h x _ _
    by_cases hx : p1 k x
    · exact h x hx
    · exact ⟨k,Nat.le_refl _,hx⟩

/-- The most recent absence witnesses the since clause. -/
theorem r0bd29b71efb8cf345f2d7fc45517d04c19dd7559cf8254f200cdc260d4863275 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 k x1)) → (∃ x2 : Nat, x2 ≤ k ∧ (¬ (p1 x2 x1)) ∧ (∀ x3 : Nat, x2 < x3 ∧ x3 ≤ k → (p1 x3 x1))))) ↔
    (∀ x4 : Nat, k ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by
  rw [futureOutside]
  constructor
  · intro h x hx
    exact (sinceOutside (fun t => p1 t x) k).mp (h x (_h0 k x hx))
  · intro h x _
    apply (sinceOutside (fun t => p1 t x) k).mpr
    by_cases hx : p1 k x
    · exact h x hx
    · exact ⟨k,Nat.le_refl _,hx⟩

/-- Only a current member can lack an outside witness in the future. -/
theorem re75c12bc7a13dfab5829ad620944b7492e12df2d4915f28d6f3f5af536f9130b {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 k x1)) → (∀ x2 : Nat, k ≤ x2 → ((p1 x2 x1) → (∃ x3 : Nat, x3 ≤ x2 ∧ (¬ (p1 x3 x1))))))) ↔
    (∀ x4 : Nat, k ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by
  constructor
  · intro h
    apply (futureOutside k p1).mpr
    exact fun x hx => h x (_h0 k x hx) k (Nat.le_refl _) hx
  · exact fun h x _ t kt hx => h t kt x hx

/-- The two future instants can coincide, and both range from k onward. -/
theorem r2c15e4ea057c927f0c021a007fd77b96f2f2720790791f9e4d34725a7bf96aed {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → (∀ x3 : Nat, x1 ≤ x3 → ((p1 x3 x2) → (∃ x4 : Nat, x4 ≤ x3 ∧ (¬ (p1 x4 x2)))))))) ↔
    (∀ x5 : Nat, k ≤ x5 → (∀ x6, (((p1 x5 x6)) → (∃ x7 : Nat, x7 ≤ x5 ∧ (¬ (p1 x7 x6)))))) := by
  constructor
  · exact fun h t kt x hx => h t kt x (_h0 t x hx) t (Nat.le_refl _) hx
  · exact fun h t kt x _ s ts hx => h s (Nat.le_trans kt ts) x hx

/-- A singleton has nonempty intersection exactly at membership. -/
theorem r685eb9603cc7a55976e344382fbd44bb19a6316410f79700c1537ab30f11ac0f {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (∀ x3 : Nat, x3 ≤ x1 → (∃ x4, ((x4 = x2) ∧ (p1 x3 x4)))))))) ↔
    (∀ x5 : Nat, k ≤ x5 → (∀ x6, (((p1 x5 x6)) → (∀ x7 : Nat, x7 ≤ x5 → (p1 x7 x6))))) := by
  constructor
  · intro h t kt x hx u ut
    obtain ⟨y,e,hy⟩ := h t kt x (_h0 t x hx) hx u ut
    exact e ▸ hy
  · exact fun h t kt x _ hx u ut => ⟨x,rfl,h t kt x hx u ut⟩

/-- The since and triggered clauses are Boolean duals on the same prefix. -/
theorem r6e246020476b7add491e9549f94442dc80bf90262bb13bf88be42cac566c070b {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → (∃ x3 : Nat, x3 ≤ x1 ∧ (¬ (∃ x4, ((x4 = x2) ∧ (p1 x3 x4)))) ∧ (∀ x5 : Nat, x3 < x5 ∧ x5 ≤ x1 → (p0 x5 x2)))))) ↔
    (∀ x6 : Nat, k ≤ x6 → (∀ x7, (((p0 x6 x7)) → (¬ (∀ x8 : Nat, x8 ≤ x6 → (p1 x8 x7) ∨ (∃ x9 : Nat, x8 < x9 ∧ x9 ≤ x6 ∧ (¬ (p0 x9 x7)))))))) := by
  simp <;> grind

/-- Stepwise retention propagates from every future instant by induction. -/
theorem re563118ef81e7330b93d358836ddcb7f96bca6e70432ec6d27bb31f94dfeca00 {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∃ x3 : Nat, x3 ≤ x1 ∧ (p0 x3 x2)) → (∀ x4 : Nat, x1 ≤ x4 → (p0 x4 x2)))))) ↔
    (∀ x5 : Nat, k ≤ x5 → (∀ x6, (p0 x5 x6) → (p0 (x5 + 1) x6))) := by
  constructor
  · intro h t kt x hx
    exact h t kt x hx ⟨t,Nat.le_refl _,hx⟩ (t+1) (Nat.le_succ t)
  · intro h t kt x hx _ u tu
    induction tu with
    | refl => exact hx
    | @step v tv ih => exact h v (Nat.le_trans kt tv) x ih

/-- For a single-valued relation, a nonempty image in a set meets that set. -/
theorem r3235716d0bf0a170b486c31b07ee875e5fb0e02f49560abfefb9223efcf9c6fe {U : Type} (k : Nat) (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p3 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x2)) → ((∃ x3, (p1 x1 x2 x3)) → (∃ x4 : Nat, x4 ≤ x1 ∧ ((∃ x5, (p1 x4 x2 x5)) ∧ (∀ x6, (p1 x4 x2 x6) → (p2 x6)))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8 : Nat, k ≤ x8 → ((∃ x9, (p1 x8 x7 x9)) → (∃ x10 : Nat, x10 ≤ x8 ∧ (∃ x11, ((p1 x10 x7 x11) ∧ (p2 x11)))))))) := by
  constructor
  · intro h x hx t kt ht
    obtain ⟨s,st,⟨y,hy⟩,sub⟩ := h t kt x hx ht
    exact ⟨s,st,y,hy,sub y hy⟩
  · intro h t kt x hx ht
    obtain ⟨s,st,y,hy,ey⟩ := h x hx t kt ht
    refine ⟨s,st,⟨y,hy⟩,?_⟩
    intro z hz
    exact _h2 s x y z hy hz ▸ ey

/-- A single-valued relation has at most one value at each since witness. -/
theorem r9732da44d67cbe546fb1fc4f706d64a0c5dfb39ac99b4cdc6a5155b7a5953a84 {U : Type} (k : Nat) (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p4 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x, p3 x → (p4 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x2)) → ((∃ x3, ((p1 x1 x2 x3) ∧ (p2 x3)) ∧ (∀ x4, ((p1 x1 x2 x4) ∧ (p2 x4)) → x4 = x3)) → (∃ x5 : Nat, x5 ≤ x1 ∧ (∃ x6, ((p1 x5 x2 x6) ∧ (p3 x6)) ∧ (∀ x7, ((p1 x5 x2 x7) ∧ (p3 x7)) → x7 = x6)) ∧ (∀ x8 : Nat, x5 < x8 ∧ x8 ≤ x1 → (∃ x9, (p1 x8 x2 x9)))))))) ↔
    (∀ x10, (((p0 x10)) → (∀ x11 : Nat, k ≤ x11 → ((∃ x12, ((p1 x11 x10 x12) ∧ (p2 x12))) → (∃ x13 : Nat, x13 ≤ x11 ∧ (∃ x14, ((p1 x13 x10 x14) ∧ (p3 x14))) ∧ (∀ x15 : Nat, x13 < x15 ∧ x15 ≤ x11 → (∃ x16, (p1 x15 x10 x16)))))))) := by
  constructor
  · rintro h x hx t kt ⟨y,hy,ey⟩
    obtain ⟨s,st,⟨z,hz,_⟩,tail⟩ :=
      h t kt x hx ⟨y,⟨hy,ey⟩,fun w hw => _h2 t x w y hw.1 hy⟩
    exact ⟨s,st,⟨z,hz⟩,tail⟩
  · rintro h t kt x hx ⟨y,hy,_⟩
    obtain ⟨s,st,⟨z,hz,ez⟩,tail⟩ := h x hx t kt ⟨y,hy⟩
    exact ⟨s,st,⟨z,⟨hz,ez⟩,fun w hw => _h2 s x w z hw.1 hz⟩,tail⟩

end PastPatterns
