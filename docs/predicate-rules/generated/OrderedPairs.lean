import OrderedRules
open RankedRules ResidualLemmas OrderedRules
namespace OrderedPairs

theorem r10d0c9c442fabf241475caeee564ee91638d8d81f270b484dea06e9771146573 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x3) ∧ (p2 x3 x2))) → (¬ (∃ x7, (p2 x1 x7) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x4 x5))) x7 x2))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r10ddb642715150431c1428d8ff0342b5a755552e41840dd084c3498f231ea0fc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∃ x, p2 x) (_h6 : ∀ x y, p2 x → p2 y → x = y) (_h7 : ∀ x y z, p3 x y z → p2 x) (_h8 : ∀ x y z, p3 x y z → p6 y) (_h9 : ∀ x y z, p3 x y z → p6 z) (_h10 : ∀ x y, p4 x y → p0 x) (_h11 : ∀ x y, p4 x y → p5 y) (_h12 : ∀ x, p2 x → ¬ p5 x) (_h13 : ∀ x, p2 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p2 i ∧ p3 i x y)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x5, ((∃ x6, (p1 x1 x6) ∧ (Walk (fun x2 x3 => (∃ x4, (p2 x4) ∧ (p3 x4 x2 x3))) x6 x5)) ∧ (∃ x7, (p4 x1 x7) ∧ (p1 x7 x5))))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p4 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p1 x9 x10) ↔ (p1 x8 x10)) ∨ (∀ x14, (p1 x9 x14) → (∃ x15, (p1 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p2 x13) ∧ (p3 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p2 i ∧ p3 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p2 i ∧ p3 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p4 p1 (fun x y => ∃ i, p2 i ∧ p3 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r1755ce3b5dab5825c1b61c624623cd3fc975582178bd9f700eb0d635ef6d6fba {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x7, (∃ x8, (Walk (fun x2 x3 => (p1 x2 x3)) x1 x8) ∧ (p2 x8 x7)) → ((∃ x9, (p2 x1 x9) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x5 x4))) x9 x7)) ∨ (p2 x1 x7))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ ((p1 x10 x11) ∧ (p0 x11))) → ((∀ x12, (p2 x11 x12) ↔ (p2 x10 x12)) ∨ (∀ x16, (p2 x11 x16) → (∃ x17, (p2 x10 x17) ∧ (Walk (fun x13 x14 => (∃ x15, (p3 x15) ∧ (p4 x15 x14 x13))) x17 x16)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · have localStep : ∀ x y b, p1 x y → p2 y b →
            (∃ a, p2 x a ∧ Walk (fun x y => ∃ i, p3 i ∧ p4 i x y) b a) ∨ p2 x b := by
          intro x y b h v
          have fact := goal x (by grind) b ⟨y,Walk.edge h,v⟩
          grind
        grind
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r1fb569af36ae0805a08c1f8a32f764732dc6c90515296f91ac3b1e7b8733cae9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x1 x2) ∧ (p0 x2))) → ((∀ x3, (p2 x1 x3) ↔ (p2 x2 x3)) ∨ (∀ x7, (p2 x1 x7) → (∃ x8, (p2 x2 x8) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x4 x5))) x8 x7)))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p1 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p2 x10 x11) ↔ (p2 x9 x11)) ∨ (∀ x15, (p2 x10 x15) → (∃ x16, (p2 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p3 x14) ∧ (p4 x14 x13 x12))) x16 x15)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r281d9fae9b9a6f5074ee4c9c328fbaf770629f059db30a2b046242ad7843e125 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p0 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p7 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4))))) → (∃ x6, ((p5 x1 x6) ∧ (p6 x2 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p6 x8 x12) ∧ (p5 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem r2a1d91fec28a92c874a4c01bfcb62f9f3c852d8a9ddb372f01797e28e4c2565b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x1 x2) ∧ (p0 x2))) → (¬ (∀ x6, (p2 x2 x6) → (∃ x7, (p2 x1 x7) ∧ (Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4))) x7 x6)))))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r2b7869c628bf6f63f5fa8346c03000952de55a05c288b499007e6d35a7a4d16b {U : Type} (p0 : U → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p0 x y z → p6 x) (_h1 : ∀ x y z, p0 x y z → p7 y) (_h2 : ∀ x y z, p0 x y z → p1 z) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x y z, p3 x y z → p2 x) (_h6 : ∀ x y z, p3 x y z → p1 y) (_h7 : ∀ x y z, p3 x y z → p1 z) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p8 y) (_h10 : ∀ x y, p5 x y → p7 x) (_h11 : ∀ x y, p5 x y → p8 y) (_h12 : ∀ x, p1 x → ¬ p2 x) (_h13 : ∀ x, p1 x → ¬ p6 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p1 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p6 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p6 x → ¬ p7 x) (_h20 : ∀ x, p6 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p1 (fun x y => ∃ i, p2 i ∧ p3 i x y)) :
    (∀ x4 x5, (∃ x6, (p0 x4 x5 x6) ∧ ((p1 x6) ∧ ¬ (∃ x7, (p1 x7) ∧ (Walk (fun x1 x2 => (∃ x3, (p2 x3) ∧ (p3 x3 x2 x1))) x7 x6)))) → (∃ x8, (p4 x4 x8) ∧ (p5 x5 x8))) ↔
    (∀ x9 x10, (((p6 x9) ∧ (p7 x10)) → ((∀ x11, ((p1 x11) ∧ ¬ (∃ x12, (∃ x13, (p2 x13) ∧ (p3 x13 x11 x12)) ∧ (p1 x12))) → (p0 x9 x10 x11)) → (∃ x14, ((p5 x10 x14) ∧ (p4 x9 x14)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p1 (fun x y => ∃ i, p2 i ∧ p3 i x y) line (by grind)
      have singleton : ∀ x, (p1 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p2 i ∧ p3 i x y) x y) ∧ p1 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [reverseWalk (fun x y => ∃ i, p2 i ∧ p3 i x y), terminal, singleton, exists_eq_right, forall_eq]
      grind

theorem r2f7b0c0bab5e69843d2b17e6f9abab330111e19e1463bb05c813c06550c85f3e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x1 x2) ∧ (p0 x2))) → (∀ x6, (p2 x1 x6) → (∃ x7, (p2 x2 x7) ∧ (x7 = x6 ∨ Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4))) x7 x6))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r31c0900891b0169832badb85fb1871e5106e511da7c59da37852a994a643eded {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → U → Prop) (p6 : U → U → Prop) (p7 : U → U → Prop) (p8 : U → Prop) (_h0 : ∃ x, p3 x) (_h1 : ∀ x y, p3 x → p3 y → x = y) (_h2 : ∀ x y z, p4 x y z → p3 x) (_h3 : ∀ x y z, p4 x y z → p2 y) (_h4 : ∀ x y z, p4 x y z → p2 z) (_h5 : ∀ x y z, p5 x y z → p0 x) (_h6 : ∀ x y z, p5 x y z → p1 y) (_h7 : ∀ x y z, p5 x y z → p2 z) (_h8 : ∀ x y, p6 x y → p0 x) (_h9 : ∀ x y, p6 x y → p8 y) (_h10 : ∀ x y, p7 x y → p1 x) (_h11 : ∀ x y, p7 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p2 x) (_h14 : ∀ x, p0 x → ¬ p3 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p1 x → ¬ p2 x) (_h17 : ∀ x, p1 x → ¬ p3 x) (_h18 : ∀ x, p1 x → ¬ p8 x) (_h19 : ∀ x, p2 x → ¬ p3 x) (_h20 : ∀ x, p2 x → ¬ p8 x) (_h21 : ∀ x, p3 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((∀ x7, (x7 = x3) ↔ ((p2 x7) ∧ ¬ (∃ x8, (p2 x8) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x5 x4))) x8 x7)))) ∧ (p5 x1 x2 x3)) → (¬ (∀ x9, ((p6 x1 x9) ∧ (p7 x2 x9)) ↔ False))))))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ (p1 x11)) → ((∀ x12, ((p2 x12) ∧ ¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p4 x14 x12 x13)) ∧ (p2 x13))) → (p5 x10 x11 x12)) → (∃ x15, ((p7 x11 x15) ∧ (p6 x10 x15)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      have eqLast : ∀ z : U, (∀ v : U, v = z ↔ v = e) ↔ z = e := by
        intro z
        exact ⟨fun h => (h z).mp rfl, fun h => by simp [h]⟩
      simp only [eqLast, reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y), terminal, singleton, forall_eq]
      grind

theorem r4951351422ec9df0f10e888daff62b2018bf03b8286ac86010aa5c8140cf6189 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p0 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p7 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4)))) → (∃ x6, (p5 x1 x6) ∧ (p6 x2 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p6 x8 x12) ∧ (p5 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem r5d3f677c0d5aca20b2aa7515c020e7b1a6ba3aeab31f7df9a5dd4536ef7f76da {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p0 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4)))) → ((∃ x6, (p5 x2 x6) ∧ (p6 x1 x6)) ∧ (p7 x2))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p5 x8 x12) ∧ (p6 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem r6730d040e74e3bea94f5126029b20285940b6775e8dedd105a362156ee8654f8 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p0 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4))))) → (∃ x6, ((p5 x2 x6) ∧ (p6 x1 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p5 x8 x12) ∧ (p6 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem r699a0baae5dc625cc0807ae6cdf1b97d31c3f78a205ba79a8a2f7a9f4079fa35 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x5, (∃ x6, (p1 x1 x6) ∧ (p2 x6 x5)) → ((∃ x7, (p2 x1 x7) ∧ (Walk (fun x2 x3 => (∃ x4, (p3 x4) ∧ (p4 x4 x3 x2))) x7 x5)) ∨ (p2 x1 x5))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · have localStep : ∀ x y b, p1 x y → p2 y b →
            (∃ a, p2 x a ∧ Walk (fun x y => ∃ i, p3 i ∧ p4 i x y) b a) ∨ p2 x b := by
          intro x y b h v
          have fact := goal x (by grind) b ⟨y,h,v⟩
          grind
        grind
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r6cc2bceb6b9295a176df7879f067ef5b1aaf2c3c23987ce56c1f57be53caf079 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x7, ((∃ x8, (Walk (fun x2 x3 => (p1 x2 x3)) x1 x8) ∧ (p2 x8 x7)) ∧ (∃ x9, (p2 x1 x9) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x4 x5))) x9 x7))))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ ((p1 x10 x11) ∧ (p0 x11))) → ((∀ x12, (p2 x11 x12) ↔ (p2 x10 x12)) ∨ (∀ x16, (p2 x11 x16) → (∃ x17, (p2 x10 x17) ∧ (Walk (fun x13 x14 => (∃ x15, (p3 x15) ∧ (p4 x15 x14 x13))) x17 x16)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r6e3ae5564ce9c14f629e0afd8c339615ec68717dfda3ab086684a3c315d0ab63 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → U → U → Prop) (p6 : U → U → Prop) (p7 : U → U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∃ x, p4 x) (_h4 : ∀ x y, p4 x → p4 y → x = y) (_h5 : ∀ x y z, p5 x y z → p4 x) (_h6 : ∀ x y z, p5 x y z → p3 y) (_h7 : ∀ x y z, p5 x y z → p3 z) (_h8 : ∀ x y, p6 x y → p0 x) (_h9 : ∀ x y, p6 x y → p8 y) (_h10 : ∀ x y, p7 x y → p1 x) (_h11 : ∀ x y, p7 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p4 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p1 x → ¬ p3 x) (_h17 : ∀ x, p1 x → ¬ p4 x) (_h18 : ∀ x, p1 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p4 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p4 x → ¬ p8 x) (line : Line p3 (fun x y => ∃ i, p4 i ∧ p5 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∃ x3, (p2 x2 x1 x3) ∧ ((p3 x3) ∧ ¬ (∃ x4, (∃ x5, (p4 x5) ∧ (p5 x5 x3 x4)) ∧ (p3 x4)))) → (¬ (∀ x6, ((p6 x1 x6) ∧ (p7 x2 x6)) ↔ False))))))) ↔
    (∀ x7 x8, (((p1 x7) ∧ (p0 x8)) → ((∀ x9, ((p3 x9) ∧ ¬ (∃ x10, (∃ x11, (p4 x11) ∧ (p5 x11 x9 x10)) ∧ (p3 x10))) → (p2 x7 x8 x9)) → (∃ x12, ((p6 x8 x12) ∧ (p7 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p3 (fun x y => ∃ i, p4 i ∧ p5 i x y) line (by grind)
      have singleton : ∀ x, (p3 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p4 i ∧ p5 i x y) x y) ∧ p3 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem r74e078396adb7d79c8b8899d0aebd5a026038a6ed7efe6171d233b0432b29312 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x1 x2) ∧ (p0 x2))) → (¬ (∀ x6, (p2 x2 x6) → (∃ x7, (p2 x1 x7) ∧ (Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4))) x7 x6)))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r93424d604d738355051066d421a729c657fc2f48d5b877cbd35a7fc93522f548 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x7, (∃ x8, (Walk (fun x2 x3 => (p1 x2 x3)) x1 x8) ∧ (p2 x8 x7)) → ((p2 x1 x7) ∨ (∃ x9, (p2 x1 x9) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x5 x4))) x9 x7)))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ ((p1 x10 x11) ∧ (p0 x11))) → ((∀ x12, (p2 x11 x12) ↔ (p2 x10 x12)) ∨ (∀ x16, (p2 x11 x16) → (∃ x17, (p2 x10 x17) ∧ (Walk (fun x13 x14 => (∃ x15, (p3 x15) ∧ (p4 x15 x14 x13))) x17 x16)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · have localStep : ∀ x y b, p1 x y → p2 y b →
            (∃ a, p2 x a ∧ Walk (fun x y => ∃ i, p3 i ∧ p4 i x y) b a) ∨ p2 x b := by
          intro x y b h v
          have fact := goal x (by grind) b ⟨y,Walk.edge h,v⟩
          grind
        grind
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rb2f82d5178a6cee89c31de3ee5eafe69c0352333899742398b94fca076f28e4d {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p0 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p7 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4))))) → (∃ x6, (((p5 x1 x6)) ∧ (p6 x2 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p6 x8 x12) ∧ (p5 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem rb9672cd1c85a03a4209d14478eeeaed1fc076ef4d5f76b75b5c7b5a1e13d2e7d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x5, (∃ x6, (p1 x1 x6) ∧ (p2 x6 x5)) → (∃ x7, (p2 x1 x7) ∧ (x7 = x5 ∨ Walk (fun x2 x3 => (∃ x4, (p3 x4) ∧ (p4 x4 x3 x2))) x7 x5))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · have localStep : ∀ x y b, p1 x y → p2 y b →
            (∃ a, p2 x a ∧ Walk (fun x y => ∃ i, p3 i ∧ p4 i x y) b a) ∨ p2 x b := by
          intro x y b h v
          have fact := goal x (by grind) b ⟨y,h,v⟩
          grind
        grind
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rb9cebcee3cfda2f24e13636588e3985c7d44b27fe62da9b0fd95825b29a2b948 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p0 x2) → (∀ x6, (p2 x1 x6) → (∃ x7, (p2 x2 x7) ∧ (x7 = x6 ∨ Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4))) x7 x6)))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rbacd477dae8e432aa61635aca827d51c87e203b505bdfe820188ba9932a9bcbb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (Walk (fun x3 x4 => (p1 x3 x4)) x1 x2)) → ((∀ x5, (p2 x2 x5) ↔ (p2 x1 x5)) ∨ (∀ x9, (p2 x2 x9) → (∃ x10, (p2 x1 x10) ∧ (Walk (fun x6 x7 => (∃ x8, (p3 x8) ∧ (p4 x8 x7 x6))) x10 x9)))))) ↔
    (∀ x11 x12, (((p0 x11) ∧ ((p1 x11 x12) ∧ (p0 x12))) → ((∀ x13, (p2 x12 x13) ↔ (p2 x11 x13)) ∨ (∀ x17, (p2 x12 x17) → (∃ x18, (p2 x11 x18) ∧ (Walk (fun x14 x15 => (∃ x16, (p3 x16) ∧ (p4 x16 x15 x14))) x18 x17)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rc30b0bd0a02ad366a72e8631668efc40a8910fc7be69470b41b8dd68802693e8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((p0 x2) → (¬ (∀ x6, (p2 x2 x6) → (∃ x7, (p2 x1 x7) ∧ (Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4))) x7 x6))))))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ ((p1 x8 x9) ∧ (p0 x9))) → ((∀ x10, (p2 x9 x10) ↔ (p2 x8 x10)) ∨ (∀ x14, (p2 x9 x14) → (∃ x15, (p2 x8 x15) ∧ (Walk (fun x11 x12 => (∃ x13, (p3 x13) ∧ (p4 x13 x12 x11))) x15 x14)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rd5ec42a019f3929e4f450930cb3f11df35533880083d8cd7b07a6463c447b5f6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (Walk (fun x3 x4 => (p1 x3 x4)) x1 x2)) → (∀ x8, (p2 x2 x8) → ((∃ x9, (p2 x1 x9) ∧ (Walk (fun x5 x6 => (∃ x7, (p3 x7) ∧ (p4 x7 x6 x5))) x9 x8)) ∨ (p2 x1 x8))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ ((p1 x10 x11) ∧ (p0 x11))) → ((∀ x12, (p2 x11 x12) ↔ (p2 x10 x12)) ∨ (∀ x16, (p2 x11 x16) → (∃ x17, (p2 x10 x17) ∧ (Walk (fun x13 x14 => (∃ x15, (p3 x15) ∧ (p4 x15 x14 x13))) x17 x16)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rd9878b5727fe81af800c5426ad94e57eda769c6fd1bba67a5025fc2e04f7d12c {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p0 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p7 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x6, (p1 x1 x2 x6) ∧ ((p2 x6) ∧ ¬ (∃ x7, (p2 x7) ∧ (Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x4 x3))) x7 x6))))) → (∃ x8, ((p5 x1 x8) ∧ (p6 x2 x8))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ (p7 x10)) → ((∀ x11, ((p2 x11) ∧ ¬ (∃ x12, (∃ x13, (p3 x13) ∧ (p4 x13 x11 x12)) ∧ (p2 x12))) → (p1 x9 x10 x11)) → (∃ x14, ((p6 x10 x14) ∧ (p5 x9 x14)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y), terminal, singleton, exists_eq_right, forall_eq]
      grind

theorem rda59d823f90130442521ece589495f78db2b32a397ba907a1841d5e56ea1c6cd {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p0 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4))))) → (∃ x6, ((p5 x2 x6) ∧ (p6 x1 x6))))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p5 x8 x12) ∧ (p6 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

theorem re3e77af5d080297c58995f326a726dfe2235af864061ff83b218c5e7d562f562 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((Walk (fun x3 x4 => (p1 x3 x4)) x1 x2)) → ((∀ x5, (p2 x2 x5) ↔ (p2 x1 x5)) ∨ (∀ x9, (p2 x2 x9) → (∃ x10, (p2 x1 x10) ∧ (Walk (fun x6 x7 => (∃ x8, (p3 x8) ∧ (p4 x8 x7 x6))) x10 x9)))))))) ↔
    (∀ x11 x12, (((p0 x11) ∧ ((p1 x11 x12) ∧ (p0 x12))) → ((∀ x13, (p2 x12 x13) ↔ (p2 x11 x13)) ∨ (∀ x17, (p2 x12 x17) → (∃ x18, (p2 x11 x18) ∧ (Walk (fun x14 x15 => (∃ x16, (p3 x16) ∧ (p4 x16 x15 x14))) x18 x17)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem re6ab93db73c1ede45470eaca47fc5da5bcab95f4c8d770f30bc0cb7a36bd4c7c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∃ x, p4 x) (_h8 : ∀ x y, p4 x → p4 y → x = y) (_h9 : ∀ x y z, p5 x y z → p4 x) (_h10 : ∀ x y z, p5 x y z → p6 y) (_h11 : ∀ x y z, p5 x y z → p6 z) (_h12 : ∀ x, p2 x → ¬ p4 x) (_h13 : ∀ x, p2 x → ¬ p6 x) (_h14 : ∀ x, p4 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p4 i ∧ p5 i x y)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((((p2 x2)) ∧ ((∃ x3, (p3 x2 x3)) ∧ (∀ x7, (p3 x2 x7) → (∃ x8, (p3 x1 x8) ∧ (Walk (fun x4 x5 => (∃ x6, (p4 x6) ∧ (p5 x6 x4 x5))) x8 x7))))) ∧ (p1 x1 x2)))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p1 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p3 x10 x11) ↔ (p3 x9 x11)) ∨ (∀ x15, (p3 x10 x15) → (∃ x16, (p3 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p4 x14) ∧ (p5 x14 x13 x12))) x16 x15)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p4 i ∧ p5 i x y)]
      obtain ⟨comp,dag,asym⟩ := comparisons p6 (fun x y => ∃ i, p4 i ∧ p5 i x y) line
      constructor <;> intro goal
      · grind [← Walk.edge]
      · have m := monotone p0 p1 p3 (fun x y => ∃ i, p4 i ∧ p5 i x y) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rfa58c7fc98e241b503b13969506e6ba304aa752919b3b1a857da405e6b76ecda {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p7 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∃ x, p3 x) (_h4 : ∀ x y, p3 x → p3 y → x = y) (_h5 : ∀ x y z, p4 x y z → p3 x) (_h6 : ∀ x y z, p4 x y z → p2 y) (_h7 : ∀ x y z, p4 x y z → p2 z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p8 y) (_h10 : ∀ x y, p6 x y → p0 x) (_h11 : ∀ x y, p6 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p3 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p3 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p3 x → ¬ p7 x) (_h20 : ∀ x, p3 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) (line : Line p2 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x1 x2 x3) ∧ ((p2 x3) ∧ ¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p4 x5 x3 x4)) ∧ (p2 x4)))) → (∃ x6, (p5 x2 x6) ∧ (p6 x1 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p7 x8)) → ((∀ x9, ((p2 x9) ∧ ¬ (∃ x10, (∃ x11, (p3 x11) ∧ (p4 x11 x9 x10)) ∧ (p2 x10))) → (p1 x7 x8 x9)) → (∃ x12, ((p5 x8 x12) ∧ (p6 x7 x12)))))) := by
      obtain ⟨e,he,stop,uniq,terminal⟩ := last p2 (fun x y => ∃ i, p3 i ∧ p4 i x y) line (by grind)
      have singleton : ∀ x, (p2 x ∧ ¬ ∃ y, ((fun x y => ∃ i, p3 i ∧ p4 i x y) x y) ∧ p2 y) ↔ x = e := by
        intro x
        exact ⟨fun h => uniq x h.1 h.2, fun eq => eq.symm ▸ And.intro he stop⟩
      simp only [singleton, exists_eq_right, forall_eq]
      grind

end OrderedPairs
