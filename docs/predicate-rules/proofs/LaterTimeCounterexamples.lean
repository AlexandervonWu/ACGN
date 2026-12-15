namespace LaterTimeCounterexamples

theorem c0e63baedc45d7a6f17950290596b86912db7df1f30f1f04caf23ea87b0c8373c : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    ((∀ x1 : Nat, x1 ≤ k → (¬ (∃ x2, (p0 x1 x2)))) ∧ (¬ (∃ x3, (p1 k x3)))) ↔
    (¬ (∃ x4, ((p0 k x4) ∨ (p1 k x4))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t = 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c1e7f3978cd048c4f970d15dacb7ab6bb9559ac9dd66a4e5be6faf56106915a59 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)),
    (∀ x1, (((p0 k x1)) → (∃ x2 : Nat, x2 ≤ k ∧ ((p1 x2 x1) ∧ ¬ (p0 x2 x1))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p0 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p0 x5 x4))))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun t _ => t > 0) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c23fe3df36d477292dc822e117fcd5c9051d412c44fede275b91d5b881ddca972 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∀ x1 : Nat, x1 ≤ k → (∃ x2 : Nat, x2 ≤ x1 ∧ ((¬ (∃ x3, (p0 x2 x3))) ∧ (¬ (∃ x4, (p1 x2 x4)))))) ↔
    (¬ (∃ x5, ((p0 k x5) ∨ (p1 k x5))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c2a54c0b2772cd77f4056ffa2435fea42ab2a503b50ef9197577fb2e237caeaa6 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∃ x1 : Nat, x1 ≤ k ∧ (¬ (∃ x2, ((p0 x1 x2) ∨ (p1 x1 x2))))) ↔
    (¬ (∃ x3, ((p0 k x3) ∨ (p1 k x3))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c3e3909816004aed3af811508b6524e2d2bf85708bd495caa2e4f40332187edc0 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)),
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((0 < x1 ∧ (p1 (x1 - 1) x2)) → (∀ x3, (p0 x1 x3) ↔ ((p0 x1 x3) ∧ ¬ (x3 = x2))))))) ↔
    (∀ x4 : Nat, k ≤ x4 → (¬ (∃ x5, ((p1 x4 x5) ∧ (p0 (x4 + 1) x5)))))) := by
  intro law
  have h := @law Unit 1 (fun _ _ => True) (fun t _ => t = 0) (by simp <;> grind)
  clear law
  simp at h
  exact h.mpr (by omega) 1 (by decide) (by decide) rfl

theorem c4f6efb01853cf768c3efc744a454fa3e2c6d13a6e6464bca6c327a77d73b8238 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∃ x1 : Nat, x1 ≤ k ∧ ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ↔
    (¬ (∃ x4, ((p0 k x4) ∨ (p1 k x4))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c6dfd897c1ca649fa43f294ffe2350964632abc7874317aab5071d699fedc2488 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)),
    (∀ x1, (((p0 k x1)) → ((p1 k x1) → (∃ x2 : Nat, x2 ≤ k ∧ ((p0 x2 x1) ∧ ¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4))))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun t _ => t > 0) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem c91aa27ebd72c8f72d286f58e0ec2981f8b2cb20627d2a0fb0857b1102bc41fa7 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 x)),
    (∀ x1 : Nat, x1 ≤ k → (¬ (∃ x2, (p0 x1 x2)))) ↔
    (¬ (∃ x3, (p0 k x3)))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t = 0) (fun _ => True) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem ca04c2dc18c42f41290139a103ae582ce80b160b0d57bf340b52cab0a38a15d0f : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) (_h1 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)),
    (∀ x1, (((p0 k x1)) → (∀ x2 : Nat, x2 ≤ k → (¬ ((p1 x2 x1) ∨ (p2 x2 x1)))))) ↔
    (¬ (∃ x3, ((p1 k x3) ∨ (p2 k x3))))) := by
  intro law
  have h := @law Unit 1 (fun _ _ => True) (fun t _ => t = 0) (fun _ _ => False) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem ca0e59eadcf53b5e5f8c1cc5c840eb5480521aabdbb57361e3f50002664577ce9 : ¬ (∀ {U : Type} (k : Nat) (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x),
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x2)) → (((∃ x3, (p1 x1 x2 x3) ∧ (∀ x4, (p1 x1 x2 x4) → x4 = x3)) ∧ (¬ (∃ x5, (p1 (x1 + 1) x2 x5)))) → (∀ x6 : Nat, x1 ≤ x6 → (¬ (∃ x7, (p1 (x6 + 1) x2 x7)))))))) ↔
    (∀ x8, (((p0 x8)) → (∀ x9 : Nat, k ≤ x9 → (((¬ (∃ x10, (p1 x9 x8 x10))) ∧ (∃ x11 : Nat, x11 ≤ x9 ∧ (∃ x12, (p1 x11 x8 x12)))) → (∀ x13 : Nat, x9 ≤ x13 → (¬ (∃ x14, (p1 x13 x8 x14))))))))) := by
  intro law
  have h := @law Bool 1 (fun x => x = false) (fun t x y => t ≠ 1 ∧ x = false ∧ y = true) (fun y => y = true) (by simp <;> grind) (by simp <;> grind) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h
  have bad := h.mp (by intro t ht _ he; omega) 1 (by decide) rfl 0 (by decide) (by decide) 2 (by decide)
  omega

theorem ca689685bae2e92734dea0d2bff381b47eed15cb81a849dbd6086c95cece65307 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop),
    ((∀ x1 : Nat, x1 ≤ k → (¬ (∃ x2, (p0 x1 x2)))) ∧ (∃ x3, (p0 (k + 1) x3))) ↔
    ((¬ (∃ x4, (p0 k x4))) ∧ (∃ x5, (p0 (k + 1) x5)))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t ≠ 1)
  clear law
  simp at h
  have bad := h 0 (by decide)
  omega

theorem cb9ea9015cd8f746002d410bf27949bd1ec4b153ba7c86c88949844903cecf70b : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    ((∃ x1 : Nat, x1 ≤ k ∧ (¬ (∃ x2, (p0 x1 x2)))) ∧ (∃ x3 : Nat, x3 ≤ k ∧ (¬ (∃ x4, (p1 x3 x4))))) ↔
    (¬ (∃ x5, ((p0 k x5) ∨ (p1 k x5))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h
  have bad := h 0
  omega

theorem cbc08b4c9356efdfcedf473a800a9e5633905539713bd67d8010b7aa14728f73a : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∀ x1 : Nat, x1 ≤ k → (¬ (∃ x2, ((p0 x1 x2) ∨ (p1 x1 x2))))) ↔
    (¬ (∃ x3, ((p0 k x3) ∨ (p1 k x3))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t = 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem cbfcfe86ab909cf0caa8c968cc621af3e11c7d75415f2f56a23d6d7f35c87f15f : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)),
    (∀ x1 : Nat, k ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∀ x3 : Nat, x3 ≤ x1 → (p0 x3 x2)) ∧ (∀ x4 : Nat, x1 ≤ x4 → (p0 x4 x2)))))) ↔
    (∀ x5 : Nat, k ≤ x5 → (∀ x6, (p0 x5 x6) ↔ (p0 (x5 + 1) x6)))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => True) (by simp <;> grind)
  clear law
  simp at h
  have bad := (h.mpr (fun _ ht => ht) 1 (by decide) (by decide)).1 0 (by decide)
  omega

theorem cc038f3a0e1bf2946e6771643b4b0242a67031069bcab7f7f55aa14057ecd0b53 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∀ x1 : Nat, x1 ≤ k → (∃ x2 : Nat, x2 ≤ x1 ∧ (¬ (∃ x3, ((p0 x2 x3) ∨ (p1 x2 x3)))))) ↔
    (¬ (∃ x4, ((p0 k x4) ∨ (p1 k x4))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t > 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem cc683042382d86d44ff7444aa4689ace3b1691d080af9a61e7567652c49433dcb : ¬ (∀ {U : Type} (k : Nat) (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)),
    (∃ x1 : Nat, x1 ≤ k ∧ (∀ x2 : Nat, x2 ≤ x1 → (∀ x3, (((p0 x3)) → (¬ (p1 x2 x3))))) ∧ (∀ x4 : Nat, x1 < x4 ∧ x4 ≤ k → (∃ x5, (((p0 x5)) ∧ (p1 x4 x5))))) ↔
    (¬ (∃ x6, (p1 k x6)))) := by
  intro law
  have h := @law Unit 1 (fun _ => True) (fun t _ => t > 0) (by simp <;> grind)
  clear law
  simp at h
  obtain ⟨y,le,ne⟩ := h 0 (by decide)
  omega

theorem cd10e09ab7a69187c3f565e5beb630ff2fedaca5088ec5aae60af7aeb2693990e : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    ((∀ x1 : Nat, x1 ≤ k → ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ∧ (∃ x4 : Nat, x4 ≤ k ∧ ((¬ (∃ x5, (p0 x4 x5))) ∧ (¬ (∃ x6, (p1 x4 x6)))))) ↔
    (¬ (∃ x7, ((p0 k x7) ∨ (p1 k x7))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t = 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem cdd0fb5c4244249a202a4d874c696bd6a8754880b90fb4634e2a0cf1fc9bfea9f : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)),
    (∀ x1, (((p0 k x1)) → ((p1 k x1) → (∀ x2 : Nat, x2 ≤ k → (∃ x3 : Nat, x3 ≤ x2 ∧ (¬ (p1 x3 x1))))))) ↔
    (∀ x4 : Nat, k ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5))))))) := by
  intro law
  have h := @law Unit 2 (fun _ _ => True) (fun t _ => t ≠ 1) (by simp <;> grind)
  clear law
  simp at h
  have bad := h.mpr (by intro t ht _; omega) 0 (by decide)
  omega

theorem ce2d6fa14954f6b1e9b0891b14591c6613af70525c0be8ddf36d013daef21270e : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)),
    (∀ x1 : Nat, x1 ≤ k → ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ↔
    (¬ (∃ x4, ((p0 k x4) ∨ (p1 k x4))))) := by
  intro law
  have h := @law Unit 1 (fun t _ => t = 0) (fun _ _ => False) (fun _ _ => True) (by simp <;> grind) (by simp <;> grind)
  clear law
  simp at h <;> grind

theorem ce6be7265e684c86680cd2506a0abdb13348fe0e50bc2229cc8b89113748d52ae : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)),
    (∀ x1, (((p0 k x1)) → ((p1 k x1) → (∀ x2 : Nat, x2 ≤ k → (¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4))))))) := by
  intro law
  have h := @law Unit 1 (fun _ _ => True) (fun t _ => t > 0) (by simp <;> grind)
  clear law
  simp at h
  have bad := h 1 (by decide)
  omega

theorem cee2e4553190b4b1f69338f65bbb9901c2301027113c13b70b73241956270c032 : ¬ (∀ {U : Type} (k : Nat) (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)),
    (∃ x1 : Nat, x1 ≤ k ∧ (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (¬ (p1 x1 x2)))))) ↔
    (∀ x3 : Nat, k ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4))))))) := by
  intro law
  have h := @law Bool 1 (fun _ _ => True) (fun t x => x = decide (0 < t)) (by simp <;> grind)
  clear law
  simp at h
  obtain ⟨t,le,test⟩ := h
  have bad := test 0 (by omega)
  omega

end LaterTimeCounterexamples
