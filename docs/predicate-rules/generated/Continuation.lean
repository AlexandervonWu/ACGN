import FiniteWalks
open RankedRules ResidualLemmas
namespace Continuation

theorem r01be27add6cccf86de2ab79f38cc7ac603e9fa887bf888e7a772fa4e2fdc7656 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (¬ (∃ x4, (∃ x5, (p2 x5) ∧ (p1 x5 x4)))) ∧ (¬ (∃ x6, (∃ x7, (p1 x6 x7) ∧ (p3 x7)))) ∧ (∀ x10, (∃ x11, (p3 x11) ∧ (Walk (fun x8 x9 => (p1 x8 x9)) x11 x10)) ↔ ((p0 x10) ∧ ¬ (p3 x10)))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p2 x12))) → (∃ x13, (p1 x12 x13) ∧ (∀ x14, (p1 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p2 x16) ∧ (p1 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p3 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p1 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r03ac7f8557c3cf0153688e48cbec36b62e2eef278507fb828f138a9a819c9832 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (¬ (∃ x3, ((∃ x4, (p1 x1 x3 x4) ∧ (p0 x4)) ∧ ¬ (∃ x5, (p1 x2 x3 x5) ∧ (p0 x5))))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem r05ce597a06a8527086cb529111009eff316db14d88143750c9043d1b00c96ba3 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p2 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p3 x y → p2 x) (_h7 : ∀ x y, p3 x y → p2 y) :
    ((∃ x1, (((p0 x1)) ∧ (∃ x19, (((p1 x19)) ∧ (∀ x28, (((p2 x28)) → ((∀ x29, (p3 x28 x29) → (∀ x30, (p3 x28 x30) → x30 = x29)) ∧ (∀ x33, (Walk (fun x31 x32 => (p3 x31 x32)) x1 x33) → ((p2 x33) ∧ ¬ (x33 = x1))) ∧ (¬ (∃ x34, (p3 x19 x34))))))) ∧ (∀ x20, (((p1 x20)) ∧ (∀ x21, (((p2 x21)) → ((∀ x22, (p3 x21 x22) → (∀ x23, (p3 x21 x23) → x23 = x22)) ∧ (∀ x26, (Walk (fun x24 x25 => (p3 x24 x25)) x1 x26) → ((p2 x26) ∧ ¬ (x26 = x1))) ∧ (¬ (∃ x27, (p3 x20 x27))))))) → x20 = x19))) ∧ (∀ x2, (((p0 x2)) ∧ (∃ x3, (((p1 x3)) ∧ (∀ x12, (((p2 x12)) → ((∀ x13, (p3 x12 x13) → (∀ x14, (p3 x12 x14) → x14 = x13)) ∧ (∀ x17, (Walk (fun x15 x16 => (p3 x15 x16)) x2 x17) → ((p2 x17) ∧ ¬ (x17 = x2))) ∧ (¬ (∃ x18, (p3 x3 x18))))))) ∧ (∀ x4, (((p1 x4)) ∧ (∀ x5, (((p2 x5)) → ((∀ x6, (p3 x5 x6) → (∀ x7, (p3 x5 x7) → x7 = x6)) ∧ (∀ x10, (Walk (fun x8 x9 => (p3 x8 x9)) x2 x10) → ((p2 x10) ∧ ¬ (x10 = x2))) ∧ (¬ (∃ x11, (p3 x4 x11))))))) → x4 = x3))) → x2 = x1)) ∧ (∀ x35, (((p0 x35)) → (∀ x36, (((p1 x36)) → ((∀ x39, ((p2 x39) ∧ ¬ (x39 = x35)) → (Walk (fun x37 x38 => (p3 x37 x38)) x35 x39)) ∧ (¬ (∃ x42, (Walk (fun x40 x41 => (p3 x40 x41)) x36 x42)))))))) ∧ (∀ x43, (((p2 x43)) → (∀ x44, (p3 x43 x44) → (∀ x45, (p3 x43 x45) → x45 = x44))))) ↔
    ((∀ x46, ((((p2 x46) ∧ ¬ (p1 x46))) → (∃ x47, (p3 x46 x47) ∧ (∀ x48, (p3 x46 x48) → x48 = x47)))) ∧ (¬ (∃ x49, (∃ x50, (p1 x50) ∧ (p3 x50 x49)))) ∧ (∀ x53, (p2 x53) → (∃ x54, (p0 x54) ∧ (x54 = x53 ∨ Walk (fun x51 x52 => (p3 x51 x52)) x54 x53)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p2 x → ∃ y, p0 y ∧ (y = x ∨ Walk p3 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p3 x y → p3 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p3 x y := by grind
      all_goals have facts := FiniteWalks.travel p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r06d4e4a9b494eccd7b6f5590c8b03b03a2f9d0c1b78b3e9abf1dcaa3892b5f8c {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (∀ x4, (((p0 x4)) → (∀ x5, (p1 x5 x4) → (∀ x6, (p1 x6 x4) → x6 = x5)))) ∧ (∀ x7, (((p0 x7)) → (∃ x10, (p2 x10) ∧ (x10 = x7 ∨ Walk (fun x8 x9 => (p1 x8 x9)) x10 x7)))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p1 x12 x11))))) ↔
    ((∀ x13, ((((p0 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p1 x13 x14) ∧ (∀ x15, (p1 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p1 x17 x16)))) ∧ (∀ x20, (p0 x20) → (∃ x21, (p2 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p1 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p2 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r0cbe55ea40c7c8debe3e03b4faa232c87095289dafd93940f7a2bbc02ddbe258 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p2 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p3 x y → p2 x) (_h7 : ∀ x y, p3 x y → p2 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∀ x5, ((p2 x5) ∧ ¬ (x5 = x1)) → (Walk (fun x3 x4 => (p3 x3 x4)) x1 x5)) ∧ (¬ (∃ x8, (Walk (fun x6 x7 => (p3 x6 x7)) x2 x8)))))))) ∧ (∀ x9, (((p2 x9)) → (∀ x10, (p3 x9 x10) → (∀ x11, (p3 x9 x11) → x11 = x10))))) ↔
    ((∀ x12, ((((p2 x12) ∧ ¬ (p1 x12))) → (∃ x13, (p3 x12 x13) ∧ (∀ x14, (p3 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p1 x16) ∧ (p3 x16 x15)))) ∧ (∀ x19, (p2 x19) → (∃ x20, (p0 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p3 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p2 x → ∃ y, p0 y ∧ (y = x ∨ Walk p3 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p3 x y → p3 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p3 x y := by grind [← Walk.edge]
      all_goals have facts := FiniteWalks.travel p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r13994c6ca3719b4e48dab435a0c991cc7d63e6427f16d2c6e029bf7e99ae1839 {U : Type} (p0 : Nat → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p0 t x y → p2 x) (_h1 : ∀ t : Nat, ∀ x y, p0 t x y → p1 y) (_h2 : ∀ t : Nat, ∀ x y z, p0 t x y → p0 t x z → y = z) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((∃ x3, (p0 x1 x2 x3) ∧ (p1 x3))) → (∃ x4 : Nat, x1 ≤ x4 ∧ (¬ (∃ x5, (p0 x4 x2 x5))))))) ↔
    (∀ x6, (((p2 x6)) → (∀ x7 : Nat, 0 ≤ x7 → ((∃ x8, (p0 x7 x6 x8)) → (∃ x9 : Nat, x7 ≤ x9 ∧ (¬ (∃ x10, (p0 x9 x6 x10)))))))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · rintro h x _ t ⟨y,hy⟩
        exact h t x ⟨y,hy,_h1 _ _ _ hy⟩
      · rintro h t x ⟨y,hy,_⟩
        exact h x (_h0 _ _ _ hy) t ⟨y,hy⟩

theorem r147b4343091ed8e035deba5e08250f7ef58950e1a7431360cde13a186141d75c {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (∀ x1, (((p0 x1)) → ((¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)) ∧ ((p2 x1) ∨ (∃ x4, (p1 x4 x1) ∧ (∀ x5, (p1 x5 x1) → x5 = x4))) ∧ ((p3 x1) ∨ (∃ x6, (p1 x1 x6) ∧ (∀ x7, (p1 x1 x7) → x7 = x6)))))) ↔
    ((∀ x8, ((((p0 x8) ∧ ¬ (p3 x8))) → (∃ x9, (p1 x8 x9) ∧ (∀ x10, (p1 x8 x10) → x10 = x9)))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p1 x12 x11)))) ∧ (∀ x15, (p0 x15) → (∃ x16, (p2 x16) ∧ (x16 = x15 ∨ Walk (fun x13 x14 => (p1 x13 x14)) x16 x15)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r1558bc089f7edeb5e5e70239c393bd3814dee3a94aeb4a3515d120f0975d314d {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p1 x2)) ∧ (∀ x2, (p1 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∀ x5, ((p1 x5) ∧ (p0 x1 x5)) → (∀ x6, ((p1 x6) ∧ (p0 x1 x6)) → x6 = x5)))) ∧ (¬ (∃ x7, (∃ x8, (p2 x8) ∧ (p0 x8 x7)))) ∧ (∀ x11, (p1 x11) → (∃ x12, (p3 x12) ∧ (x12 = x11 ∨ Walk (fun x9 x10 => (p0 x9 x10)) x12 x11)))) ↔
    ((∀ x13, ((((p1 x13) ∧ ¬ (p2 x13))) → (∃ x14, (p0 x13 x14) ∧ (∀ x15, (p0 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p2 x17) ∧ (p0 x17 x16)))) ∧ (∀ x20, (p1 x20) → (∃ x21, (p3 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p0 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p3 y ∧ (y = x ∨ Walk p0 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p0 x y → p0 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p0 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p3 p2 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r1797362880851216bbdc523edf3a163c3e578ad0875b1a9ec4325d7a71740bbf {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (∃ x4, (p0 x4) ∧ (p1 x4 x2 x3)) ∧ (p0 x3)) ↔ (∃ x5, (p1 x1 x2 x5) ∧ (p0 x5))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem r1812dd55a994ce3a316fd06b668f20f8ac303df64a3f8c80f1a0f433c5025522 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x6, (p0 x6) → (∃ x7, (p1 x7) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3 x4 x5, (((x3 = x1) ∧ ((p2 x4) ∧ (x5 = x2))) ∧ (p3 x3 x4 x5))))) x7 x6))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (((p1 x9)) ∧ (Walk (fun x10 x11 => (((p0 x10) ∧ (p0 x11)) ∧ (∃ x12, (((p2 x12)) ∧ (p3 x10 x12 x11))))) x9 x8))))) := by
      have h : (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3 x4 x5, (((x3 = x1) ∧ ((p2 x4) ∧ (x5 = x2))) ∧ (p3 x3 x4 x5))))) = (fun x10 x11 => (((p0 x10) ∧ (p0 x11)) ∧ (∃ x12, (((p2 x12)) ∧ (p3 x10 x12 x11))))) := by
        funext x y
        apply propext
        grind
      rw [h]

theorem r1e936a9a9da5baa1acdd49b4bff7b5b62895d6e05c46147e22a448ad2967edaf {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p0 x1 x2) → (∀ x3 : Nat, x1 ≤ x3 → (p0 x3 x2)))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (p0 x4 x5) → (p0 (x4 + 1) x5))) := by
      simp only [Nat.zero_le, true_implies]
      rw [stepAlways]
      exact ⟨fun h t x hx => h t x hx hx, fun h t x hx _ => h t x hx⟩

theorem r2575daef69209d4b041e81cb95c3c03e2fe9239fee056afd992471a79b12a533 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p4 x) (_h1 : ∀ x y, p0 x y → p4 y) (_h2 : ∀ x, p1 x → (p4 x)) (_h3 : ∀ x y, p2 x y → p4 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x, p3 x → (p5 x)) (_h6 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (∃ x3, (p2 x1 x3) ∧ (p3 x3))) ↔ (∃ x4, (p0 x1 x4) ∧ (p1 x4))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6 x5)) → (∃ x7, ((p2 x6 x7) ∧ (p3 x7))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem r263ac21bdb4ade433ea2fca50bfaec197cb28adafb9470482ae63df796872eb8 {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (((p1 x1 x2) → (∃ x3 : Nat, x1 ≤ x3 ∧ (¬ (p1 x3 x2)))) ∧ ((¬ (p1 x1 x2)) → (∃ x4 : Nat, x1 ≤ x4 ∧ (p1 x4 x2))))))) ↔
    (∀ x5, (((p0 x5)) → ((∀ x6 : Nat, 0 ≤ x6 → (∃ x7 : Nat, x6 ≤ x7 ∧ (p1 x7 x5))) ∧ (∀ x8 : Nat, 0 ≤ x8 → (∃ x9 : Nat, x8 ≤ x9 ∧ (¬ (p1 x9 x5))))))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · intro h x hx
        constructor
        · intro t
          by_cases p : p1 t x
          · exact ⟨t,Nat.le_refl _,p⟩
          exact (h t x hx).2 p
        · intro t
          by_cases p : p1 t x
          · exact (h t x hx).1 p
          exact ⟨t,Nat.le_refl _,p⟩
      · exact fun h t x hx => ⟨fun _ => (h x hx).2 t,fun _ => (h x hx).1 t⟩

theorem r2f12b78638b1dc1c1a1c588a970bf6402fd15d5f8d36a2ccc86302d022095a8a {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (∃ x4, (((p0 x4)) ∧ (∀ x11, (Walk (fun x9 x10 => (p1 x9 x10)) x4 x11) ↔ ((p0 x11) ∧ ¬ (x11 = x4)))) ∧ (∀ x5, (((p0 x5)) ∧ (∀ x8, (Walk (fun x6 x7 => (p1 x6 x7)) x5 x8) ↔ ((p0 x8) ∧ ¬ (x8 = x5)))) → x5 = x4)) ∧ (¬ (∃ x12, (∃ x13, (p2 x13) ∧ (p1 x13 x12)))) ∧ (¬ (∃ x14, (∃ x15, (p1 x14 x15) ∧ (p3 x15))))) ↔
    ((∀ x16, ((((p0 x16) ∧ ¬ (p2 x16))) → (∃ x17, (p1 x16 x17) ∧ (∀ x18, (p1 x16 x18) → x18 = x17)))) ∧ (¬ (∃ x19, (∃ x20, (p2 x20) ∧ (p1 x20 x19)))) ∧ (∀ x23, (p0 x23) → (∃ x24, (p3 x24) ∧ (x24 = x23 ∨ Walk (fun x21 x22 => (p1 x21 x22)) x24 x23)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r31f799cba5ec3590be9a5efa37ca3d53a666287eafbfb54c9c7763c23030951d {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x4, ((p0 x4) ∧ ¬ (x4 = x1)) → (Walk (fun x2 x3 => (p2 x2 x3)) x1 x4))))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r335e35389ce3b50040f8e45ecf427d943fc9bcb6006a8279e2b6e9de6eed963f {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x3, (∃ x4, (p0 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p1 x1 x2)) x4 x3)) ↔ (p2 x3)) ∧ (∀ x5, (((p2 x5)) → (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) ∧ (∀ x8, ((((p2 x8) ∧ ¬ (p3 x8))) → (∃ x9, (p1 x8 x9) ∧ (∀ x10, (p1 x8 x10) → x10 = x9))))) ↔
    ((∀ x11, ((((p2 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p2 x18) → (∃ x19, (p0 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p2 x → ∃ y, p0 y ∧ (y = x ∨ Walk p1 y x) := by grind
      all_goals have rr : ∀ x, p2 x → ¬ p3 x → ∃ y, p1 x y ∧ ∀ z, p1 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p2 p0 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind [→ endpoints]

theorem r3538341f8fbba296ec2afc3a42f956208be499dd05e565aa69659eb87fa1e5f8 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (∀ x3, (∃ x4, (p1 x1 x3 x4) ∧ (p0 x4)) ↔ (∃ x5, (p1 x2 x3 x5) ∧ (p0 x5))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      constructor
      · intro h x y hx
        by_cases eq : x = y
        · subst y
          intro z
          exact Iff.rfl
        exact h x y ⟨hx.1,hx.2,eq⟩
      · intro h x y hx
        exact h x y ⟨hx.1,hx.2.1⟩

theorem r3586227d1b2c5712d747e5adf0fbccde26da3482ff1c89a2fe507971236ea819 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p1 x2)) ∧ (∀ x1, (p1 x1) → (∀ x3, ((p1 x3) ∧ (p0 x1 x3)) → (∀ x4, ((p1 x4) ∧ (p0 x1 x4)) → x4 = x3)))) ∧ (∀ x7, (p1 x7) → (∃ x8, (p2 x8) ∧ (x8 = x7 ∨ Walk (fun x5 x6 => (p0 x5 x6)) x8 x7))) ∧ (¬ (∃ x9, (∃ x10, (p3 x10) ∧ (p0 x10 x9))))) ↔
    ((∀ x11, ((((p1 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p0 x11 x12) ∧ (∀ x13, (p0 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p0 x15 x14)))) ∧ (∀ x18, (p1 x18) → (∃ x19, (p2 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p0 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p2 y ∧ (y = x ∨ Walk p0 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p0 x y → p0 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p0 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r36303a891cf47439add00aee275d4c5b6444fe91caac7ac24e052d8ee68ce967 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y z, p2 x y z → p1 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p1 z) (_h4 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x4, (∃ x5, (p0 x5) ∧ (Walk (fun x1 x2 => (((p1 x1) ∧ (p1 x2)) ∧ (∃ x3, (p2 x1 x3 x2)))) x5 x4)) ↔ (p1 x4)) ↔
    (∀ x6, (((p1 x6)) → (∃ x7, (((p0 x7)) ∧ (Walk (fun x8 x9 => (((p1 x8) ∧ (p1 x9)) ∧ (∃ x10, (((p3 x10)) ∧ (p2 x8 x10 x9))))) x7 x6))))) := by
      have h : (fun x1 x2 => (((p1 x1) ∧ (p1 x2)) ∧ (∃ x3, (p2 x1 x3 x2)))) = (fun x8 x9 => (((p1 x8) ∧ (p1 x9)) ∧ (∃ x10, (((p3 x10)) ∧ (p2 x8 x10 x9))))) := by
        funext x y
        apply propext
        grind
      rw [h]
      grind [→ endpoints]

theorem r3d2a1b99203cd62b24014fccc8b765bb42cf6641f0696f2b7fb3b6db19139045 {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∀ x2, (((p0 x2)) → (∃ x3 : Nat, x1 ≤ x3 ∧ (p1 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5 : Nat, 0 ≤ x5 ∧ (p1 x5 x4)))) := by
      simp only [Nat.zero_le, true_and]; exact ⟨by grind, fun h => ⟨0, by simpa⟩⟩

theorem r3dc747f2e7ed1b59328c1b5dd6b5f846d455235643f64ad7d46ad844b69290ab {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (((¬ (∃ x2, (p1 x2 x1))) ↔ (p2 x1)) ∧ ((¬ (∃ x3, (p1 x1 x3))) ↔ (p3 x1)) ∧ (∀ x4, (p1 x1 x4) → (∀ x5, (p1 x1 x5) → x5 = x4))))) ∧ (¬ (∃ x8 x9, ((Walk (fun x6 x7 => (p1 x6 x7)) x8 x9) ∧ (x8 = x9))))) ↔
    ((∀ x10, ((((p0 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p1 x10 x11) ∧ (∀ x12, (p1 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p1 x14 x13)))) ∧ (∀ x17, (p0 x17) → (∃ x18, (p2 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p1 x15 x16)) x18 x17)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r41c5c8a6b2eb7620010bf8ee27151cf0a3598fc2871c8995b0f2ac079facd5f8 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x3 x4, ((x3 = x4) ∧ (Walk (fun x1 x2 => (p0 x1 x2)) x3 x4)))) ∧ (∀ x5, ((((p1 x5) ∧ ¬ (p2 x5))) → (∃ x6, (p1 x6) ∧ (p0 x6 x5)))) ∧ (∀ x7, ((((p1 x7) ∧ ¬ (p3 x7))) → (∃ x8, (p0 x7 x8) ∧ (∀ x9, (p0 x7 x9) → x9 = x8))))) ↔
    ((∀ x10, ((((p1 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p0 x10 x11) ∧ (∀ x12, (p0 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p0 x14 x13)))) ∧ (∀ x17, (p1 x17) → (∃ x18, (p2 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p0 x15 x16)) x18 x17)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p1 p2 p0 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r4d62fb7f3d6bc564466b55eb9b40371031a6fa8035d86fdcc3e643567dd88746 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∃ x7, (p1 x7) ∧ (Walk (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4 x5 x6, (((x4 = x2) ∧ ((p2 x5) ∧ (x6 = x3))) ∧ (p3 x4 x5 x6))))) x7 x1)))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (((p1 x9)) ∧ (Walk (fun x10 x11 => (((p0 x10) ∧ (p0 x11)) ∧ (∃ x12, (((p2 x12)) ∧ (p3 x10 x12 x11))))) x9 x8))))) := by
      have h : (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4 x5 x6, (((x4 = x2) ∧ ((p2 x5) ∧ (x6 = x3))) ∧ (p3 x4 x5 x6))))) = (fun x10 x11 => (((p0 x10) ∧ (p0 x11)) ∧ (∃ x12, (((p2 x12)) ∧ (p3 x10 x12 x11))))) := by
        funext x y
        apply propext
        grind
      rw [h]

theorem r525581ea24ff2f7a5a53f36dfb9585f86709d2f82931b71afd1162d7587bdc51 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x5, (∃ x6, (p1 x6) ∧ (Walk (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4, (p2 x2 x4 x3)))) x6 x5)) ↔ (p0 x5)))) ↔
    (∀ x7, (((p0 x7)) → (∃ x8, (((p1 x8)) ∧ (Walk (fun x9 x10 => (((p0 x9) ∧ (p0 x10)) ∧ (∃ x11, (((p3 x11)) ∧ (p2 x9 x11 x10))))) x8 x7))))) := by
      have h : (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4, (p2 x2 x4 x3)))) = (fun x9 x10 => (((p0 x9) ∧ (p0 x10)) ∧ (∃ x11, (((p3 x11)) ∧ (p2 x9 x11 x10))))) := by
        funext x y
        apply propext
        grind
      rw [h]
      grind [→ endpoints]

theorem r53362cec26be1de59b6edf5b652ee90fe5c2c50be042f7580c342dec0347266b {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p2 x y → p1 x) (_h4 : ∀ x y, p2 x y → p1 y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∀ x1, (p0 x1) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (¬ (∃ x3, (∃ x4, (p3 x4) ∧ (p2 x4 x3)))) ∧ (∀ x5, (((p1 x5)) → (∀ x6, (p2 x5 x6) → (∀ x7, (p2 x5 x7) → x7 = x6)))) ∧ (∀ x10, ((p1 x10) ∧ ¬ (p0 x10)) → (∃ x11, (p0 x11) ∧ (Walk (fun x8 x9 => (p2 x8 x9)) x11 x10)))) ↔
    ((∀ x12, ((((p1 x12) ∧ ¬ (p3 x12))) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p3 x16) ∧ (p2 x16 x15)))) ∧ (∀ x19, (p1 x19) → (∃ x20, (p0 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p2 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p0 y ∧ (y = x ∨ Walk p2 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p2 x y → p2 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p2 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r540fbd81d671dd0665cd212c1fbf6ed29f5254ccdbd1ac6ddbd511b13379c9dc {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, ((((p0 x2) ∧ ¬ (p2 x2))) → (∃ x3, (p0 x3) ∧ (p1 x3 x2)))) ∧ (∀ x4, ((((p0 x4) ∧ ¬ (p3 x4))) → (∃ x5, (p1 x4 x5) ∧ (∀ x6, (p1 x4 x6) → x6 = x5)))) ∧ (¬ (∃ x9 x10, ((x9 = x10) ∧ (Walk (fun x7 x8 => (p1 x7 x8)) x9 x10))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p2 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints, ← Walk.edge]

theorem r5724a2e6df7705d8d718a03c84227d09d2fc759854c27c6220b7150f1d9f38f3 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x2) ∧ (¬ (x1 = x2))) → (Walk (fun x3 x4 => (p2 x3 x4)) x2 x1)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r578d1ed9eebc54b1c5e0dce7b9265e913dea1369721983f3f951e87ed8478788 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → ((∃ x2, (p2 x1 x2) ∧ (∀ x3, (p2 x1 x3) → x3 = x2)) ∧ (¬ (∀ x4, (p3 x4) → (p2 x1 x4)))))) ∧ (∀ x5, ((((p0 x5) ∧ ¬ (p3 x5))) → (∃ x8, (p3 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5)))) ∧ (¬ (∃ x9, (∃ x10, (p1 x10) ∧ (p2 x10 x9))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p1 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p1 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p3 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p2 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p2 x y → p2 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p2 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r5869c4d5f16eac2a8f6c0e7cfa1ac4e3dbe47687aeb8ab5c355e37f54a1cfc9d {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p2 x y → p1 x) (_h4 : ∀ x y, p2 x y → p1 y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∃ x1, (p0 x1) ∧ (∀ x2, (p0 x2) → x2 = x1)) ∧ (∀ x3, ((((p1 x3) ∧ ¬ (p0 x3))) → (∃ x6, (p0 x6) ∧ (Walk (fun x4 x5 => (p2 x4 x5)) x6 x3)))) ∧ (∀ x7, (((p1 x7)) → (¬ (Walk (fun x8 x9 => (p2 x8 x9)) x7 x7)))) ∧ (∀ x10, (((p1 x10)) → ((¬ (p3 x10)) → (∃ x11, (p2 x10 x11) ∧ (∀ x12, (p2 x10 x12) → x12 = x11)))))) ↔
    ((∀ x13, ((((p1 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p2 x13 x14) ∧ (∀ x15, (p2 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p2 x17 x16)))) ∧ (∀ x20, (p1 x20) → (∃ x21, (p0 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p2 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p1 x → ∃ y, p0 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p1 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p1 p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r58714fa0c3326db70af57561153513f0b447f7d49bfafd33d400324b060b0a0a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x4, (p0 x4) → (∃ x5, (p1 x5) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (p2 x1 x3 x2)))) x5 x4))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p3 x10)) ∧ (p2 x8 x10 x9))))) x7 x6))))) := by
      have h : (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (p2 x1 x3 x2)))) = (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p3 x10)) ∧ (p2 x8 x10 x9))))) := by
        funext x y
        apply propext
        grind
      rw [h]

theorem r59d93930fb4d9e40b63c204d62cb3f4b3441e370f8f37c7e8db580878df10f03 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → (((p2 x5) ∧ (¬ (x4 = x5))) → (Walk (fun x6 x7 => (p1 x6 x7)) x5 x4)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p1 x8 x9) ∧ (∀ x10, (p1 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p2 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p2 y ∧ (y = x ∨ Walk p1 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p1 x y ∧ ∀ z, p1 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r59ea9fa44c7d6cd8cb1267d2d92d8e26531923ad7070cf62c4a6ffb103acca5f {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p1 x2 x1))) ↔ (p2 x1)))) ∧ (∀ x3, (((p0 x3)) → ((¬ (∃ x4, (p1 x3 x4))) ↔ (p3 x3)))) ∧ (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) → (∀ x7, (p1 x5 x7) → x7 = x6)))) ∧ (¬ (∃ x10 x11, ((Walk (fun x8 x9 => (p1 x8 x9)) x10 x11) ∧ (x10 = x11))))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p3 x12))) → (∃ x13, (p1 x12 x13) ∧ (∀ x14, (p1 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p3 x16) ∧ (p1 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p2 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p1 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r5ac9863c5cf403be497e5bbe255fd351c593a60b5b09602ad3c62be002f664d9 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x4, (p1 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r5ceed62246972898167174a763a24a242d408befa660a91b3c8cf536b124f32e {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (∃ x4, (((p0 x4)) ∧ (∀ x11, (Walk (fun x9 x10 => (p1 x9 x10)) x4 x11) ↔ ((p0 x11) ∧ ¬ (x11 = x4)))) ∧ (∀ x5, (((p0 x5)) ∧ (∀ x8, (Walk (fun x6 x7 => (p1 x6 x7)) x5 x8) ↔ ((p0 x8) ∧ ¬ (x8 = x5)))) → x5 = x4)) ∧ (¬ (∃ x12, (∃ x13, (p2 x13) ∧ (p1 x13 x12)))) ∧ (¬ (∃ x14, (∃ x15, (p1 x14 x15) ∧ (p3 x15)))) ∧ (∀ x18, (∃ x19, (p3 x19) ∧ (Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)) ↔ ((p0 x18) ∧ ¬ (p3 x18)))) ↔
    ((∀ x20, ((((p0 x20) ∧ ¬ (p2 x20))) → (∃ x21, (p1 x20 x21) ∧ (∀ x22, (p1 x20 x22) → x22 = x21)))) ∧ (¬ (∃ x23, (∃ x24, (p2 x24) ∧ (p1 x24 x23)))) ∧ (∀ x27, (p0 x27) → (∃ x28, (p3 x28) ∧ (x28 = x27 ∨ Walk (fun x25 x26 => (p1 x25 x26)) x28 x27)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r6259c5289b7fc052217236c567910cc1dd80f13b9c96767345195e25043a40bb {U : Type} (p0 : Nat → U → Prop) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ ((p0 x1 x2) → (∃ x3 : Nat, x1 ≤ x3 ∧ (¬ (p0 x3 x2))))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p0 x4 x5)) ∧ (¬ (p0 (x4 + 1) x5))))) := by
      simp only [Nat.zero_le, true_and]
      rw [← futureLoss]
      constructor
      · rintro ⟨t,x,h,f⟩
        exact ⟨t,x,h,f h⟩
      · rintro ⟨t,x,h,f⟩
        exact ⟨t,x,h,fun _ => f⟩

theorem r6464c09ecfa51abe33537464ef10840d769f6c097ef4ccd7a580c03808c1b006 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p1 x2 x1))) ↔ (p2 x1)))) ∧ (∀ x3, (((p0 x3)) → ((¬ (∃ x4, (p1 x3 x4))) ↔ (p3 x3)))) ∧ (∀ x5, ((((p0 x5) ∧ ¬ (p2 x5))) → (∃ x8, (p2 x8) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x8 x5)))) ∧ (∀ x9, (((p0 x9)) → (∀ x10, (p1 x9 x10) → (∀ x11, (p1 x9 x11) → x11 = x10)))) ∧ (¬ (∃ x14 x15, ((Walk (fun x12 x13 => (p1 x12 x13)) x14 x15) ∧ (x14 = x15))))) ↔
    ((∀ x16, ((((p0 x16) ∧ ¬ (p3 x16))) → (∃ x17, (p1 x16 x17) ∧ (∀ x18, (p1 x16 x18) → x18 = x17)))) ∧ (¬ (∃ x19, (∃ x20, (p3 x20) ∧ (p1 x20 x19)))) ∧ (∀ x23, (p0 x23) → (∃ x24, (p2 x24) ∧ (x24 = x23 ∨ Walk (fun x21 x22 => (p1 x21 x22)) x24 x23)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p2 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r6748fe50035bbc71f0793e405facadfbfe7709f581b19bb3a8beffb92eb47a37 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (∃ x4, (p1 x1 x3 x4) ∧ True) ↔ (∃ x5, (p1 x2 x3 x5) ∧ True)))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem r674f7a7af95ca16c3b02a279b2c9a54e52d8160ac56dff3bed494028bc5b2dc7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : Nat → U → U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p2 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p2 t x y → p1 y) (_h2 : ∀ t : Nat, ∀ x y z, p2 t x y → p2 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 0 x1 x2) → (∀ x3 : Nat, 0 ≤ x3 → (p2 x3 x1 x2))) ∧ ((¬ (p2 0 x1 x2)) → (∀ x4 : Nat, 0 ≤ x4 → (¬ (p2 x4 x1 x2))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6 x7, (p2 (x5 + 1) x6 x7) ↔ (p2 x5 x6 x7))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · intro h t x y
        have hx : p2 t x y → p0 x ∧ p1 y := by grind
        have hy : p2 (t+1) x y → p0 x ∧ p1 y := by grind
        grind
      · intro h x y _
        have stable : ∀ s, p2 s x y ↔ p2 0 x y := by
          intro s
          induction s with
          | zero => exact Iff.rfl
          | succ s ih => exact (h s x y).trans ih
        grind

theorem r6aa7fbf03e84c023a2654158fe8f83d4f3e4400db4bc9aacbd1a311fefd0c0c7 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x1 x2 x3) ∧ (p0 x3)) ↔ (∃ x4, (∃ x5, (p0 x5) ∧ (p1 x5 x2 x4)) ∧ (p0 x4))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem r6cab950fa705491dbbd39b8b05120c40b6822bc9c997c0988b7f339d39b884f4 {U : Type} (p0 : Nat → U → Prop) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∃ x3 : Nat, x1 ≤ x3 ∧ (¬ (∃ x4, ((x4 = x2) ∧ (p0 x3 x4)))))))) ↔
    (∃ x5 : Nat, 0 ≤ x5 ∧ (∃ x6, (((p0 x5 x6)) ∧ (¬ (p0 (x5 + 1) x6))))) := by
      simp only [Nat.zero_le, true_and, exists_eq_left]; exact futureLoss _

theorem r6dbcda98bc2a4de007acce101576c75fe4481562332f2b4cc85d4020f9ece752 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (∀ x3 : Nat, (x1 + 1) ≤ x3 → (p1 x3 x2)))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (p1 x4 x5) → (p1 (x4 + 1) x5))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · intro h t x hx
        exact h t x (_h0 t x hx) hx _ (Nat.le_refl _)
      · intro h t x _ hx s hs
        exact (stepAlways p1).mp h t x hx s (by omega)

theorem r6e390ef3e06ce48f1d89410485053774c5748755c72f4ece460f945f9b57307a {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x3 x4, ((x3 = x4) ∧ (Walk (fun x1 x2 => (p0 x1 x2)) x3 x4)))) ∧ (∀ x7, (p1 x7) → (∃ x8, (p2 x8) ∧ (x8 = x7 ∨ Walk (fun x5 x6 => (p0 x5 x6)) x8 x7))) ∧ (¬ (∃ x9, (∃ x10, (p3 x10) ∧ (p0 x10 x9)))) ∧ (¬ (∃ x11, (∃ x12, (p0 x11 x12) ∧ (p2 x12)))) ∧ (∀ x13, (((p1 x13)) → (∀ x14, (p0 x13 x14) → (∀ x15, (p0 x13 x15) → x15 = x14))))) ↔
    ((∀ x16, ((((p1 x16) ∧ ¬ (p3 x16))) → (∃ x17, (p0 x16 x17) ∧ (∀ x18, (p0 x16 x18) → x18 = x17)))) ∧ (¬ (∃ x19, (∃ x20, (p3 x20) ∧ (p0 x20 x19)))) ∧ (∀ x23, (p1 x23) → (∃ x24, (p2 x24) ∧ (x24 = x23 ∨ Walk (fun x21 x22 => (p0 x21 x22)) x24 x23)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p2 y ∧ (y = x ∨ Walk p0 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p0 x y → p0 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p0 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r6ea01b86b8e0cef285736f2583f731b882baf26bf3eb20e5e37eccf2070f1873 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x4, ((p0 x4) ∧ ¬ (x4 = x1)) → (Walk (fun x2 x3 => (p2 x2 x3)) x1 x4))))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9))))) ∧ (∀ x11, (((p0 x11)) → ((p3 x11) → (¬ (∃ x12, (p2 x11 x12))))))) ↔
    ((∀ x13, ((((p0 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p2 x13 x14) ∧ (∀ x15, (p2 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p2 x17 x16)))) ∧ (∀ x20, (p0 x20) → (∃ x21, (p1 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p2 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r70103a898d2f3560bf0e1c9e0ee2e3ab118432ae4f8300d08500c032d24df6a7 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x2) ∧ (¬ (x2 = x1))) → (Walk (fun x3 x4 => (p2 x3 x4)) x2 x1)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r70cad15ca09ae7fb8baca55e2b193c85f367e091cd52e509df23d65faf181d8a {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (((¬ (∃ x2, (p1 x2 x1))) ↔ (p2 x1)) ∧ ((¬ (∃ x3, (p1 x1 x3))) ↔ (p3 x1))))) ∧ (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) → (∀ x6, (p1 x4 x6) → x6 = x5)))) ∧ (¬ (∃ x9 x10, ((Walk (fun x7 x8 => (p1 x7 x8)) x9 x10) ∧ (x9 = x10))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p2 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r7cd46290ad58f5e0d087e9e4b1ea8e59408a327dca569b645846d1f4c45c549b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x5, (p2 x5 x1) ↔ (x5 = x2))) ∧ (∀ x3, (((p1 x3)) ∧ (∀ x4, (p2 x4 x1) ↔ (x4 = x3))) → x3 = x2)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by
      simp only [and_imp, iff_def] <;> grind

theorem r82e744b1dea3c4c1edad74c255bae820695af16b07efba2ecc259d2b31f10a91 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∃ x3 : Nat, x1 ≤ x3 ∧ (p0 x3 x2)) → (∀ x4 : Nat, x1 ≤ x4 → (p0 x4 x2)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (p0 x5 x6) → (p0 (x5 + 1) x6))) := by
      simp only [Nat.zero_le, true_implies]
      rw [stepAlways]
      exact ⟨fun h t x hx => h t x hx ⟨t,Nat.le_refl _,hx⟩, fun h t x hx _ => h t x hx⟩

theorem r876a4e2681c99bff224592e910fdb793eeeffe6ccd0d3f753a387c63d6c2bbf7 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p2 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p3 x y → p2 x) (_h7 : ∀ x y, p3 x y → p2 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (∃ x3, (p2 x3) ∧ (p3 x3 x1))) ∧ (¬ (∃ x4, (p3 x2 x4)))))) ∧ (∀ x5, (((p2 x5)) → (¬ (Walk (fun x6 x7 => (p3 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p2 x8)) → ((¬ (p1 x8)) → (∃ x9, (p3 x8 x9) ∧ (∀ x10, (p3 x8 x10) → x10 = x9))))) ∧ (∀ x11, (((p2 x11)) → ((¬ (p0 x11)) → (∃ x12, (p2 x12) ∧ (p3 x12 x11)))))) ↔
    ((∀ x13, ((((p2 x13) ∧ ¬ (p1 x13))) → (∃ x14, (p3 x13 x14) ∧ (∀ x15, (p3 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p1 x17) ∧ (p3 x17 x16)))) ∧ (∀ x20, (p2 x20) → (∃ x21, (p0 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p3 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p2 p0 p3 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem r8c44a985f28358cfe32b4f3fe95298c6787f7a854ce684b7060d8716a93d8990 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p2 x y → p1 x) (_h4 : ∀ x y, p2 x y → p1 y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∃ x1, (p0 x1) ∧ (∀ x2, (p0 x2) → x2 = x1)) ∧ (∀ x3, ((((p1 x3) ∧ ¬ (p0 x3))) → (∃ x6, (p0 x6) ∧ (Walk (fun x4 x5 => (p2 x4 x5)) x6 x3)))) ∧ (∀ x7, (((p1 x7)) → (¬ (Walk (fun x8 x9 => (p2 x8 x9)) x7 x7)))) ∧ (∀ x10, ((((p1 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p2 x10 x11) ∧ (∀ x12, (p2 x10 x12) → x12 = x11))))) ↔
    ((∀ x13, ((((p1 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p2 x13 x14) ∧ (∀ x15, (p2 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p2 x17 x16)))) ∧ (∀ x20, (p1 x20) → (∃ x21, (p0 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p2 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p1 x → ∃ y, p0 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p1 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p1 p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r8eac1ec3a695a8283baa29b1af0a55ce4aa36a927e745a14389663a3e224a96f {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2) ∧ (∀ x3, (p2 x1 x3) → x3 = x2)))) ∧ (¬ (∃ x4, (∃ x5, (p1 x5) ∧ (p2 x5 x4)))) ∧ (¬ (∃ x6, (∃ x7, (p2 x6 x7) ∧ (p3 x7)))) ∧ (∀ x10, (p0 x10) → (∃ x11, (p3 x11) ∧ (x11 = x10 ∨ Walk (fun x8 x9 => (p2 x8 x9)) x11 x10)))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p1 x12))) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p1 x16) ∧ (p2 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p3 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p2 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p2 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p2 x y → p2 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p2 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r8ee9c51f0851a779c01c32a5b0b6221e6f793f114bea1e5d25e5fbad81b8a034 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : Nat → U → U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p2 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p2 t x y → p1 y) (_h2 : ∀ t : Nat, ∀ x y z, p2 t x y → p2 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p1 x3)) → (((p2 x1 x2 x3) → (∀ x4 : Nat, x1 ≤ x4 → (p2 x4 x2 x3))) ∧ ((¬ (p2 x1 x2 x3)) → (∀ x5 : Nat, x1 ≤ x5 → (¬ (p2 x5 x2 x3)))))))) ↔
    (∀ x6 : Nat, 0 ≤ x6 → (∀ x7 x8, (p2 (x6 + 1) x7 x8) ↔ (p2 x6 x7 x8))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · intro h t x y
        constructor
        · intro h1
          apply Classical.byContradiction
          intro n
          exact (h t x y ⟨_h0 _ _ _ h1, _h1 _ _ _ h1⟩).2 n _ (Nat.le_succ _) h1
        · intro h1
          exact (h t x y ⟨_h0 _ _ _ h1, _h1 _ _ _ h1⟩).1 h1 _ (Nat.le_succ _)
      · intro h t x y _
        have stable : ∀ s, p2 s x y ↔ p2 0 x y := by
          intro s
          induction s with
          | zero => exact Iff.rfl
          | succ s ih => exact (h s x y).trans ih
        exact ⟨fun h _ _ => (stable _).mpr ((stable _).mp h),
               fun n _ _ h => n ((stable _).mpr ((stable _).mp h))⟩

theorem r8f7c5a8ea970687611814198cf5017f389e644c222a581b40364e5eb23d51a11 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1) ∧ (¬ (x1 = x2))) → (Walk (fun x3 x4 => (p2 x3 x4)) x1 x2)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r915bf2359de7e3a184e1538ddeec7ad0d0110df17577097fe7aa58136947adf4 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x4, (p1 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, ((((p0 x8) ∧ ¬ (p3 x8))) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem r93216f2ec2b3542c4803ff67f168f5ad8d7d8331972975d1017dc7bdcfd617ac {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x2)) → (∃ x3 x4, ((True ∧ True) ∧ (((p3 x3 x2) ∧ (p4 x1 x3)) ∨ ((p3 x4 x2) ∧ (p5 x1 x4)))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p4 x5 x7) ∨ (p5 x5 x7)) ∧ (p3 x7 x6)))) := by
      simp only [true_and, true_implies]
      constructor
      · grind
      · intro h x y
        intros
        obtain ⟨z,hz⟩ := h x y (by grind)
        exact ⟨z,z,by grind⟩

theorem r9431494f7ebaf798993329c883e067bbbdbbbdb15c945b637c6db7815b72a578 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∃ x3 x4, ((True ∧ True) ∧ (((p3 x3 x2) ∧ (p4 x1 x3)) ∨ ((p3 x4 x2) ∧ (p5 x1 x4)))))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p4 x5 x7) ∨ (p5 x5 x7)) ∧ (p3 x7 x6)))) := by
      simp only [true_and]
      constructor
      · grind
      · intro h x hx y
        intros
        obtain ⟨z,hz⟩ := h x y (by grind)
        exact ⟨z,z,by grind⟩

theorem r956a84e805af600452b46f2777471f33a4c08d2329f227266be251e6a0a72212 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((∃ x2, (p0 x1 x2) ∧ (p1 x2))) → (p2 x1))) ∧ (∀ x3, (((p3 x3)) → (∀ x4, (((p1 x4)) → ((∀ x5, (p0 x3 x5) ↔ (x5 = x4)) → (p2 x3))))))) ↔
    (∀ x6 x7, (p0 x6 x7) → ((p2 x6) ∧ (p1 x7))) := by
      simp only [and_imp, iff_def] <;> grind

theorem r963188bcae6bf616992ce89d69cc912ed6fa2c09e9facf4257561d939008a977 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2) ∧ (∀ x3, (p2 x1 x3) → x3 = x2)))) ∧ (¬ (∃ x4, (∃ x5, (p1 x5) ∧ (p2 x5 x4)))) ∧ (¬ (∃ x6, ((p3 x6) ∧ (∃ x7, ((p0 x7) ∧ ¬ (p3 x7)) ∧ (p2 x7 x6))))) ∧ (∀ x10, (p0 x10) → (∃ x11, (p3 x11) ∧ (x11 = x10 ∨ Walk (fun x8 x9 => (p2 x8 x9)) x11 x10)))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p1 x12))) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p1 x16) ∧ (p2 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p3 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p2 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p2 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p2 x y → p2 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p2 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r9732da44d67cbe546fb1fc4f706d64a0c5dfb39ac99b4cdc6a5155b7a5953a84 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p4 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x, p3 x → (p4 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → ((∃ x3, ((p1 x1 x2 x3) ∧ (p2 x3)) ∧ (∀ x4, ((p1 x1 x2 x4) ∧ (p2 x4)) → x4 = x3)) → (∃ x5 : Nat, x5 ≤ x1 ∧ (∃ x6, ((p1 x5 x2 x6) ∧ (p3 x6)) ∧ (∀ x7, ((p1 x5 x2 x7) ∧ (p3 x7)) → x7 = x6)) ∧ (∀ x8 : Nat, x5 < x8 ∧ x8 ≤ x1 → (∃ x9, (p1 x8 x2 x9)))))))) ↔
    (∀ x10, (((p0 x10)) → (∀ x11 : Nat, 0 ≤ x11 → ((∃ x12, ((p1 x11 x10 x12) ∧ (p2 x12))) → (∃ x13 : Nat, x13 ≤ x11 ∧ (∃ x14, ((p1 x13 x10 x14) ∧ (p3 x14))) ∧ (∀ x15 : Nat, x13 < x15 ∧ x15 ≤ x11 → (∃ x16, (p1 x15 x10 x16)))))))) := by
      constructor <;> simp only [and_imp, forall_exists_index, Nat.zero_le, true_implies] <;> grind

theorem r9972fbe163b38602a63c016ec9d61e17eea76905de06755f488ccc57bdf409de {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x5, (x5 = x2) ↔ (p2 x5 x1))) ∧ (∀ x3, (((p1 x3)) ∧ (∀ x4, (x4 = x3) ↔ (p2 x4 x1))) → x3 = x2)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by
      simp only [and_imp, iff_def] <;> grind

theorem r9a9ca048a2d2bcc846e8c72300afccbc031fd4f96f9f86769d3c0b840c772eec {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)))) ∧ (∀ x3, (((p2 x3)) → (∀ x4, (p1 x3 x4) → (∀ x5, (p1 x3 x5) → x5 = x4)))) ∧ (∀ x8, ((p2 x8) ∧ ¬ (p3 x8)) → (∃ x9, (p3 x9) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x9 x8)))) ↔
    ((∀ x10, ((((p2 x10) ∧ ¬ (p0 x10))) → (∃ x11, (p1 x10 x11) ∧ (∀ x12, (p1 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p0 x14) ∧ (p1 x14 x13)))) ∧ (∀ x17, (p2 x17) → (∃ x18, (p3 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p1 x15 x16)) x18 x17)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p2 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p0 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem r9b7072ae10e223baba7fe9d6f9563ce9528592332aa7f6ff80f312cebe47774a {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x2) ∧ (¬ (x1 = x2))) → (Walk (fun x3 x4 => (p2 x3 x4)) x2 x1)))) ∧ (∀ x5, (((p0 x5)) → ((¬ (p3 x5)) → (∃ x6, (p2 x5 x6) ∧ (∀ x7, (p2 x5 x7) → x7 = x6))))) ∧ (∀ x8, (((p0 x8)) → (¬ (Walk (fun x9 x10 => (p2 x9 x10)) x8 x8))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem ra44df4983748748da5141a83388ca1484dafb9229f5d24b7f265e6a1f2e29a0e {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x3, (∃ x4, (p0 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p1 x1 x2)) x4 x3)) ↔ (p2 x3)) ∧ (¬ (∃ x7 x8, ((Walk (fun x5 x6 => (p1 x5 x6)) x7 x8) ∧ (x7 = x8)))) ∧ (∀ x9, ((((p2 x9) ∧ ¬ (p3 x9))) → (∃ x10, (p1 x9 x10) ∧ (∀ x11, (p1 x9 x11) → x11 = x10))))) ↔
    ((∀ x12, ((((p2 x12) ∧ ¬ (p3 x12))) → (∃ x13, (p1 x12 x13) ∧ (∀ x14, (p1 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p3 x16) ∧ (p1 x16 x15)))) ∧ (∀ x19, (p2 x19) → (∃ x20, (p0 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p1 x17 x18)) x20 x19)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p2 x → ∃ y, p0 y ∧ (y = x ∨ Walk p1 y x) := by grind
      all_goals have rr : ∀ x, p2 x → ¬ p3 x → ∃ y, p1 x y ∧ ∀ z, p1 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p2 p0 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind [→ endpoints]

theorem ra606f77034a43b453a93c7581f3bb85bfd29596a4b16e9a22a90b1bc2b2bb545 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x3, (p0 x3) → (∃ x4, (p1 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p2 x1 x2)) x4 x3))) ∧ ((∀ x5 x6, (p2 x5 x6) → (p0 x5) ∧ (p0 x6)) ∧ (∀ x6, (p0 x6) → (∀ x7, ((p0 x7) ∧ (p2 x7 x6)) → (∀ x8, ((p0 x8) ∧ (p2 x8 x6)) → x8 = x7))) ∧ (∀ x5, (p0 x5) → (∀ x9, ((p0 x9) ∧ (p2 x5 x9)) → (∀ x10, ((p0 x10) ∧ (p2 x5 x10)) → x10 = x9)))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p2 x12 x11))))) ↔
    ((∀ x13, ((((p0 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p2 x13 x14) ∧ (∀ x15, (p2 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p2 x17 x16)))) ∧ (∀ x20, (p0 x20) → (∃ x21, (p1 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p2 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p2 x y → p2 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p2 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem ra749dea8a8c0d4b8ae6d25db72b6ff7c325441a98046ac57c46a9fa4964bfbb7 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (p2 x1)))) ∧ (∀ x3, (((p0 x3)) → (¬ (Walk (fun x4 x5 => (p1 x4 x5)) x3 x3)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p1 x6 x7) → (∀ x8, (p1 x6 x8) → x8 = x7)))) ∧ (∀ x9, (((p0 x9)) → ((¬ (∃ x10, (p1 x9 x10))) → (p3 x9))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p2 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem ra792ade05ae1dff24a4dfd0588148abc7dd47c1a95b65ce9eafca66cf6d5a0f6 {U : Type} (p0 : Nat → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p0 t x y → p2 x) (_h1 : ∀ t : Nat, ∀ x y, p0 t x y → p1 y) (_h2 : ∀ t : Nat, ∀ x y z, p0 t x y → p0 t x z → y = z) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (∃ x4, (p0 x1 x2 x4) ∧ (p0 x1 x3 x4)) → (x2 = x3))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((p1 x6)) → (∀ x7, (p0 x5 x7 x6) → (∀ x8, (p0 x5 x8 x6) → x8 = x7))))) := by
      constructor <;> simp only [and_imp, forall_exists_index, Nat.zero_le, true_implies] <;> grind

theorem ra849c59ddbf1b9cba64e94050beb555ce1439c49d13fc514f9ffb3554c7955da {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p2 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p3 x y → p2 x) (_h7 : ∀ x y, p3 x y → p2 y) :
    ((∃ x1, (((p0 x1)) ∧ (∃ x19, (((p1 x19)) ∧ (∀ x28, (((p2 x28)) → ((∀ x29, (p3 x28 x29) → (∀ x30, (p3 x28 x30) → x30 = x29)) ∧ (∀ x33, (Walk (fun x31 x32 => (p3 x31 x32)) x1 x33) → (p2 x33)) ∧ (¬ (∃ x34, (p3 x19 x34))))))) ∧ (∀ x20, (((p1 x20)) ∧ (∀ x21, (((p2 x21)) → ((∀ x22, (p3 x21 x22) → (∀ x23, (p3 x21 x23) → x23 = x22)) ∧ (∀ x26, (Walk (fun x24 x25 => (p3 x24 x25)) x1 x26) → (p2 x26)) ∧ (¬ (∃ x27, (p3 x20 x27))))))) → x20 = x19))) ∧ (∀ x2, (((p0 x2)) ∧ (∃ x3, (((p1 x3)) ∧ (∀ x12, (((p2 x12)) → ((∀ x13, (p3 x12 x13) → (∀ x14, (p3 x12 x14) → x14 = x13)) ∧ (∀ x17, (Walk (fun x15 x16 => (p3 x15 x16)) x2 x17) → (p2 x17)) ∧ (¬ (∃ x18, (p3 x3 x18))))))) ∧ (∀ x4, (((p1 x4)) ∧ (∀ x5, (((p2 x5)) → ((∀ x6, (p3 x5 x6) → (∀ x7, (p3 x5 x7) → x7 = x6)) ∧ (∀ x10, (Walk (fun x8 x9 => (p3 x8 x9)) x2 x10) → (p2 x10)) ∧ (¬ (∃ x11, (p3 x4 x11))))))) → x4 = x3))) → x2 = x1)) ∧ (∀ x35, (((p0 x35)) → (∀ x36, (((p1 x36)) → ((∀ x39, ((p2 x39) ∧ ¬ (x39 = x35)) → (Walk (fun x37 x38 => (p3 x37 x38)) x35 x39)) ∧ (¬ (∃ x42, (Walk (fun x40 x41 => (p3 x40 x41)) x36 x42)))))))) ∧ (∀ x43, (((p2 x43)) → (∀ x44, (p3 x43 x44) → (∀ x45, (p3 x43 x45) → x45 = x44))))) ↔
    ((∀ x46, ((((p2 x46) ∧ ¬ (p1 x46))) → (∃ x47, (p3 x46 x47) ∧ (∀ x48, (p3 x46 x48) → x48 = x47)))) ∧ (¬ (∃ x49, (∃ x50, (p1 x50) ∧ (p3 x50 x49)))) ∧ (∀ x53, (p2 x53) → (∃ x54, (p0 x54) ∧ (x54 = x53 ∨ Walk (fun x51 x52 => (p3 x51 x52)) x54 x53)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p2 x → ∃ y, p0 y ∧ (y = x ∨ Walk p3 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p3 x y → p3 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p1 x ∧ p3 x y := by grind
      all_goals have facts := FiniteWalks.travel p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem ra8dcc1725f1988272eeaa2dcdc974b64578eec3727e82f8f4c7fb25d4fd314ca {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, ((((p0 x1 x2) ∧ (p1 x1 x2))) → (∀ x3 : Nat, x1 ≤ x3 → (p1 x3 x2))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (p1 x4 x5) → (p1 (x4 + 1) x5))) := by
      simp only [Nat.zero_le, true_implies, and_imp]; exact guardedStep _ _ _h0

theorem rae037f6b481fc38b9beabf332f895801182b67e500b377ffd5851140ad13c816 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p1 x2)) ∧ (∀ x2, (p1 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∀ x5, ((p1 x5) ∧ (p0 x1 x5)) → (∀ x6, ((p1 x6) ∧ (p0 x1 x6)) → x6 = x5)))) ∧ (∀ x9, (p1 x9) → (∃ x10, (p2 x10) ∧ (x10 = x9 ∨ Walk (fun x7 x8 => (p0 x7 x8)) x10 x9))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p0 x12 x11))))) ↔
    ((∀ x13, ((((p1 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p0 x13 x14) ∧ (∀ x15, (p0 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p0 x17 x16)))) ∧ (∀ x20, (p1 x20) → (∃ x21, (p2 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p0 x18 x19)) x21 x20)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p2 y ∧ (y = x ∨ Walk p0 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p0 x y → p0 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p0 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem rb1b3e40ee64e0e08a27ed69159398fff4d27114a33fad492193c90262ea4cc63 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x3 x4, ((x3 = x4) ∧ (Walk (fun x1 x2 => (p0 x1 x2)) x3 x4)))) ∧ (∀ x5, ((p1 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p1 x6) ∧ (p0 x6 x5))) ∧ (∀ x7, ((((p1 x7) ∧ ¬ (p3 x7))) → (∃ x8, (p0 x7 x8) ∧ (∀ x9, (p0 x7 x9) → x9 = x8))))) ↔
    ((∀ x10, ((((p1 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p0 x10 x11) ∧ (∀ x12, (p0 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p0 x14 x13)))) ∧ (∀ x17, (p1 x17) → (∃ x18, (p2 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p0 x15 x16)) x18 x17)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p1 p2 p0 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rbca69859c3e2683df6525c0c3639ffcbbb1c031a8cd9466c7d1c11a59ee83d0a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x5, (p2 x1 x5) ↔ (x5 = x2))) ∧ (∀ x3, (((p1 x3)) ∧ (∀ x4, (p2 x1 x4) ↔ (x4 = x3))) → x3 = x2)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x6 x7) ∧ (∀ x8, (p2 x6 x8) → x8 = x7)))) := by
      simp only [and_imp, iff_def] <;> grind

theorem rbe39f9c8a17140318ab3ef3eb55e5b1236abb0f5819acb1d8434f34e4c7fa0e2 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (∃ x4, (((p0 x4)) ∧ ((∀ x12, (Walk (fun x10 x11 => (p1 x10 x11)) x4 x12) ↔ ((p0 x12) ∧ ¬ (x12 = x4))) ∧ (¬ (∃ x13, (p1 x13 x4))))) ∧ (∀ x5, (((p0 x5)) ∧ ((∀ x8, (Walk (fun x6 x7 => (p1 x6 x7)) x5 x8) ↔ ((p0 x8) ∧ ¬ (x8 = x5))) ∧ (¬ (∃ x9, (p1 x9 x5))))) → x5 = x4)) ∧ (¬ (∃ x14, (∃ x15, (p2 x15) ∧ (p1 x15 x14)))) ∧ (¬ (∃ x16, (∃ x17, (p1 x16 x17) ∧ (p3 x17))))) ↔
    ((∀ x18, ((((p0 x18) ∧ ¬ (p2 x18))) → (∃ x19, (p1 x18 x19) ∧ (∀ x20, (p1 x18 x20) → x20 = x19)))) ∧ (¬ (∃ x21, (∃ x22, (p2 x22) ∧ (p1 x22 x21)))) ∧ (∀ x25, (p0 x25) → (∃ x26, (p3 x26) ∧ (x26 = x25 ∨ Walk (fun x23 x24 => (p1 x23 x24)) x26 x25)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem rbfcfe86ab909cf0caa8c968cc621af3e11c7d75415f2f56a23d6d7f35c87f15f {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∀ x3 : Nat, x3 ≤ x1 → (p0 x3 x2)) ∧ (∀ x4 : Nat, x1 ≤ x4 → (p0 x4 x2)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (p0 x5 x6) ↔ (p0 (x5 + 1) x6))) := by
      simp only [Nat.zero_le, true_implies]
      constructor
      · intro h t x
        exact ⟨fun v => (h t x v).2 _ (Nat.le_succ t),
               fun v => (h _ x v).1 _ (Nat.le_succ t)⟩
      · intro h t x v
        have stable : ∀ s, p0 s x ↔ p0 0 x := by
          intro s
          induction s with
          | zero => exact Iff.rfl
          | succ s ih => exact (h s x).symm.trans ih
        have hp (s) := (stable s).mpr ((stable t).mp v)
        exact ⟨fun s _ => hp s, fun s _ => hp s⟩

theorem rc7b74d841db43077ab142a76cd55a7df84ceac40a62a58a430488fc236e7be08 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x2) → (Walk (fun x3 x4 => (p2 x3 x4)) x2 x1)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem rcf5eb325bf92db25edf4bbc270701772c236bed3104c198d460ab9dd5fbb37c9 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x1 x2 x3) ∧ (p0 x3)) ↔ (∃ x4, (p0 x4) ∧ (∃ x5, (p1 x4 x2 x5) ∧ (p0 x5)))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem rd5d47281c0144e65768142fb84b5cfb23c1521983209ff783b039e385736fe42 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x4, (p1 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1)))) ∧ (∀ x5, ((((p0 x5) ∧ ¬ (p3 x5))) → (∃ x6, (p2 x5 x6) ∧ (∀ x7, (p2 x5 x7) → x7 = x6)))) ∧ (∀ x8, (((p0 x8)) → (¬ (Walk (fun x9 x10 => (p2 x9 x10)) x8 x8))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem rdaf43c1b60adf1a41cf3c508c49e7250fc482ece81a9b44fc57563fec7449eb0 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p0 x2) ∧ (p2 x2 x1)))) ∧ (∀ x3, ((((p0 x3) ∧ ¬ (p3 x3))) → (∃ x4, (p2 x3 x4) ∧ (∀ x5, (p2 x3 x5) → x5 = x4)))) ∧ (¬ (∃ x8 x9, ((x8 = x9) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x9))))) ↔
    ((∀ x10, ((((p0 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p2 x10 x11) ∧ (∀ x12, (p2 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p2 x14 x13)))) ∧ (∀ x17, (p0 x17) → (∃ x18, (p1 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p2 x15 x16)) x18 x17)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p1 p2 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rdf0ebf02aa8b4b56f5b30f8a1dd358c55e0b58093f831a38ff8836803a8ca484 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1) ∧ (¬ (x2 = x1))) → (Walk (fun x3 x4 => (p2 x3 x4)) x1 x2)))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem re17e1e98fb1f85157d4e3d79c845e92ac7f4577459548b717a2bf3250acb89d2 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p1 x2)) ∧ (∀ x2, (p1 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∀ x5, ((p1 x5) ∧ (p0 x1 x5)) → (∀ x6, ((p1 x6) ∧ (p0 x1 x6)) → x6 = x5)))) ∧ (∀ x9, (p1 x9) → (∃ x10, (p2 x10) ∧ (x10 = x9 ∨ Walk (fun x7 x8 => (p0 x7 x8)) x10 x9))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p0 x12 x11)))) ∧ (∀ x13, (((p1 x13)) → (¬ (Walk (fun x14 x15 => (p0 x14 x15)) x13 x13))))) ↔
    ((∀ x16, ((((p1 x16) ∧ ¬ (p3 x16))) → (∃ x17, (p0 x16 x17) ∧ (∀ x18, (p0 x16 x18) → x18 = x17)))) ∧ (¬ (∃ x19, (∃ x20, (p3 x20) ∧ (p0 x20 x19)))) ∧ (∀ x23, (p1 x23) → (∃ x24, (p2 x24) ∧ (x24 = x23 ∨ Walk (fun x21 x22 => (p0 x21 x22)) x24 x23)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p1 x → ∃ y, p2 y ∧ (y = x ∨ Walk p0 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p0 x y → p0 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p3 x ∧ p0 x y := by grind
      all_goals have facts := FiniteWalks.travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem re2fe2794246d925369560cee18c6fbd63ecfbc8ffe9bc19e7331e3fbd003d26f {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (∀ x4, (((p0 x4)) → ((¬ (∃ x5, (p1 x4 x5))) → (p2 x4)))) ∧ (∀ x6, (((p0 x6)) → ((¬ (∃ x7, (p1 x7 x6))) → (p3 x6)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p2 x8)) → (∃ x9, (p1 x8 x9) ∧ (∀ x10, (p1 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p2 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p2 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p3 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p3 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem re307dfd97d172988ac8996e60f62794cada6e3b781928e929e82382e71905f0b {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∀ x3, (p1 x1 x3) → x3 = x2)))) ∧ (∀ x4, (((p0 x4)) → (¬ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) ∧ (∃ x7, (((p0 x7)) ∧ (∀ x14, (Walk (fun x12 x13 => (p1 x12 x13)) x7 x14) ↔ ((p0 x14) ∧ ¬ (x14 = x7)))) ∧ (∀ x8, (((p0 x8)) ∧ (∀ x11, (Walk (fun x9 x10 => (p1 x9 x10)) x8 x11) ↔ ((p0 x11) ∧ ¬ (x11 = x8)))) → x8 = x7)) ∧ (¬ (∃ x15, (∃ x16, (p2 x16) ∧ (p1 x16 x15)))) ∧ (¬ (∃ x17, (∃ x18, (p1 x17 x18) ∧ (p3 x18))))) ↔
    ((∀ x19, ((((p0 x19) ∧ ¬ (p2 x19))) → (∃ x20, (p1 x19 x20) ∧ (∀ x21, (p1 x19 x21) → x21 = x20)))) ∧ (¬ (∃ x22, (∃ x23, (p2 x23) ∧ (p1 x23 x22)))) ∧ (∀ x26, (p0 x26) → (∃ x27, (p3 x27) ∧ (x27 = x26 ∨ Walk (fun x24 x25 => (p1 x24 x25)) x27 x26)))) := by
      constructor <;> intro goal
      all_goals have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind [→ endpoints]
      all_goals have fn : ∀ x y z, p1 x y → p1 x z → y = z := by grind
      all_goals have stop : ¬ ∃ y x, p2 x ∧ p1 x y := by grind
      all_goals have facts := FiniteWalks.travel p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv fn stop
      all_goals grind [→ endpoints]

theorem re4a64b2b14ccc09cd0580fb7dd0e59690d78cb70c078d2b36a2518947174209a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → ((∃ x4, (p2 x1 x3 x4)) → (∃ x5, (p2 x2 x3 x5))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p2 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p2 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem re563118ef81e7330b93d358836ddcb7f96bca6e70432ec6d27bb31f94dfeca00 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∃ x3 : Nat, x3 ≤ x1 ∧ (p0 x3 x2)) → (∀ x4 : Nat, x1 ≤ x4 → (p0 x4 x2)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (p0 x5 x6) → (p0 (x5 + 1) x6))) := by
      simp only [Nat.zero_le, true_implies]
      rw [stepAlways]
      exact ⟨fun h t x hx => h t x hx ⟨t,Nat.le_refl _,hx⟩, fun h t x hx _ => h t x hx⟩

theorem re8e6050ff544080cbb845a2dfd70f9e274e099a1a71f0226bff817437bf58acc {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) ∧ (¬ (∀ x3, (∃ x4, (p1 x1 x3 x4) ∧ (p0 x4)) ↔ (∃ x5, (p1 x2 x3 x5) ∧ (p0 x5))))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      simp only [and_imp, forall_exists_index, iff_def] <;> grind

theorem rf30eaa75be4fe1d7d44a1d4b928b41099fa7c3ea590ea587bb5d2a26f25d9e0b {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (∀ x1, (((p0 x1)) → (((¬ (∃ x2, (p1 x2 x1))) ↔ (p2 x1)) ∧ ((¬ (∃ x3, (p1 x1 x3))) ↔ (p3 x1)) ∧ (∀ x4, (p1 x1 x4) → (∀ x5, (p1 x1 x5) → x5 = x4)) ∧ (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x1 x1))))) ↔
    ((∀ x8, ((((p0 x8) ∧ ¬ (p3 x8))) → (∃ x9, (p1 x8 x9) ∧ (∀ x10, (p1 x8 x10) → x10 = x9)))) ∧ (¬ (∃ x11, (∃ x12, (p3 x12) ∧ (p1 x12 x11)))) ∧ (∀ x15, (p0 x15) → (∃ x16, (p2 x16) ∧ (x16 = x15 ∨ Walk (fun x13 x14 => (p1 x13 x14)) x16 x15)))) := by
      constructor <;> intro goal
      · have cv := FiniteWalks.coverage p0 p2 p1 hf (by grind) (by grind) (by grind)
        have h := FiniteWalks.chain p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind)
        grind
      · have facts := FiniteWalks.travel p0 p2 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind [→ endpoints]

theorem rf3d4c9a9f008e47ff6b436738cc227b7419022100434d592f3e2776ef04db4f4 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (∀ x4, (((p0 x4)) → ((¬ (p2 x4)) → (∃ x5, (p1 x4 x5) ∧ (∀ x6, (p1 x4 x6) → x6 = x5))))) ∧ (∀ x7 x8, (((p0 x7) ∧ (p0 x8)) → (((p3 x8) ∧ (¬ (x7 = x8))) → (Walk (fun x9 x10 => (p1 x9 x10)) x8 x7))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p2 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p2 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p3 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p2 x → ∃ y, p1 x y ∧ ∀ z, p1 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p3 p2 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem rf93e45073e1119dd2d1d6bc2ba6ac5cf851e6b586ec41a583398af018e81f216 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x4, ((p0 x4) ∧ ¬ (x4 = x1)) → (Walk (fun x2 x3 => (p2 x2 x3)) x1 x4))))) ∧ (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (p3 x8)) ↔ (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))))) ↔
    ((∀ x11, ((((p0 x11) ∧ ¬ (p3 x11))) → (∃ x12, (p2 x11 x12) ∧ (∀ x13, (p2 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p3 x15) ∧ (p2 x15 x14)))) ∧ (∀ x18, (p0 x18) → (∃ x19, (p1 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p2 x16 x17)) x19 x18)))) := by
      constructor <;> intro goal <;> have cv : ∀ x, p0 x → ∃ y, p1 y ∧ (y = x ∨ Walk p2 y x) := by grind
      all_goals have rr : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y ∧ ∀ z, p2 x z → z = y := by grind
      all_goals have path := FiniteWalks.chain p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv rr
      all_goals grind

theorem rfd9533d99eea664cc81925ad271dfe2b1c570735dc0c6526ecdf3574f0ae898b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (Walk (fun x3 x4 => (((p0 x3) ∧ (p0 x4)) ∧ ((p1 x3 x4) ∨ (p1 x4 x3)))) x1 x2))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x5 x8)))) := by
      have h : (fun x3 x4 => (((p0 x3) ∧ (p0 x4)) ∧ ((p1 x3 x4) ∨ (p1 x4 x3)))) = (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) := by
        funext x y
        apply propext
        grind
      rw [h]
      grind [→ endpoints]

end Continuation
