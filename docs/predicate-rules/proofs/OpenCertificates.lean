import Countermodels

open Countermodels OpenCount OpenSets OpenTime OpenLine RankedRules ResidualLemmas FiniteWalks OpenGraph OrderedRules
namespace OpenCertificates

-- Branch counts
theorem r4251f862d2e151ad557d14f9c94d05d6e43d6181b63de2ce669bf1c9ff7452ef : ∃ (p0 : (Fin 35) → Prop) (p1 : (Fin 35) → Prop) (p2 : (Fin 35) → Prop) (p3 : (Fin 35) → (Fin 35) → Prop),
    ((∀ x, p1 x → (p0 x)) ∧ (∃ x, p1 x) ∧ (∀ x y, p1 x → p1 y → x = y) ∧ (∀ x, p2 x → (p0 x)) ∧ (∃ x, p2 x) ∧ (∀ x y, p2 x → p2 y → x = y) ∧ (∀ x y, p3 x y → p0 x) ∧ (∀ x y, p3 x y → p0 y)) ∧
    (∀ x1, (((p0 x1)) → ((((p1 x1) ∧ (p2 x1) ∧ (¬ (∃ x2, (p3 x1 x2))) ∧ (¬ (∃ x3, (p3 x3 x1)))) ∨ ((p1 x1) ∧ (¬ (p2 x1)) ∧ (¬ (∃ x4, (p3 x4 x1))) ∧ (CountEq (fun x5 => (p3 x1 x5)) 1)) ∨ ((p2 x1) ∧ (¬ (p1 x1)) ∧ (¬ (∃ x6, (p3 x1 x6))) ∧ (CountEq (fun x7 => (p3 x7 x1)) 1)) ∨ ((¬ (p2 x1)) ∧ (¬ (p1 x1)) ∧ (CountEq (fun x8 => (p3 x1 x8)) 1) ∧ (CountEq (fun x9 => (p3 x9 x1)) 1))) ∧ (¬ (Walk (fun x10 x11 => (p3 x10 x11)) x1 x1)) ∧ (¬ (Walk (fun x12 x13 => (p3 x12 x13)) x1 x1))))) ∧
    ¬ ((∀ x14, ((((p0 x14) ∧ ¬ (p2 x14))) → (∃ x15, (p3 x14 x15) ∧ (∀ x16, (p3 x14 x16) → x16 = x15)))) ∧ (¬ (∃ x17, (∃ x18, (p2 x18) ∧ (p3 x18 x17)))) ∧ (∀ x21, (p0 x21) → (∃ x22, (p1 x22) ∧ (x22 = x21 ∨ Walk (fun x19 x20 => (p3 x19 x20)) x22 x21)))) := by
      refine ⟨works, first, lastNode, next,⟨by unfold first works; intros; omega,⟨0,rfl⟩,by unfold first; grind,by unfold lastNode works; intros; omega,⟨18,rfl⟩,by unfold lastNode; grind,dom,ran⟩,?_,fun h => notOne h.1⟩
      intro x hx
      obtain ⟨h,n⟩ := fan x hx
      refine ⟨?_,n,n⟩
      · rcases h with a | b | c
        · exact .inr (.inl ⟨a.1,a.2.1,a.2.2.1,a.2.2.2.2⟩)
        · exact .inr (.inr (.inl ⟨b.1,b.2.1,b.2.2.1,b.2.2.2.2⟩))
        exact .inr (.inr (.inr c))

-- Branch counts
theorem r5908ebce2a47e349b5ca18c734a2c51185f5df27d92d66d2ed1ce94bab0e204d : ∃ (p0 : (Fin 35) → Prop) (p1 : (Fin 35) → Prop) (p2 : (Fin 35) → (Fin 35) → Prop) (p3 : (Fin 35) → Prop),
    ((∀ x, p1 x → (p0 x)) ∧ (∃ x, p1 x) ∧ (∀ x y, p1 x → p1 y → x = y) ∧ (∀ x y, p2 x y → p0 x) ∧ (∀ x y, p2 x y → p0 y) ∧ (∀ x, p3 x → (p0 x)) ∧ (∃ x, p3 x) ∧ (∀ x y, p3 x → p3 y → x = y)) ∧
    (∀ x1, (((p0 x1)) → ((((p1 x1) ∧ (CountEq (fun x2 => (p2 x1 x2)) 1) ∧ (CountEq (fun x3 => (p2 x3 x1)) 0)) ∨ ((p3 x1) ∧ (CountEq (fun x4 => (p2 x1 x4)) 0) ∧ (CountEq (fun x5 => (p2 x5 x1)) 1)) ∨ ((CountEq (fun x6 => (p2 x1 x6)) 1) ∧ (CountEq (fun x7 => (p2 x7 x1)) 1)) ∨ ((p1 x1) ∧ (p3 x1) ∧ (CountEq (fun x8 => (p2 x1 x8)) 0) ∧ (CountEq (fun x9 => (p2 x9 x1)) 0))) ∧ (¬ (Walk (fun x10 x11 => (p2 x10 x11)) x1 x1)) ∧ (¬ (Walk (fun x12 x13 => (p2 x12 x13)) x1 x1))))) ∧
    ¬ ((∀ x14, ((((p0 x14) ∧ ¬ (p3 x14))) → (∃ x15, (p2 x14 x15) ∧ (∀ x16, (p2 x14 x16) → x16 = x15)))) ∧ (¬ (∃ x17, (∃ x18, (p3 x18) ∧ (p2 x18 x17)))) ∧ (∀ x21, (p0 x21) → (∃ x22, (p1 x22) ∧ (x22 = x21 ∨ Walk (fun x19 x20 => (p2 x19 x20)) x22 x21)))) := by
      refine ⟨works, first, next, lastNode,⟨by unfold first works; intros; omega,⟨0,rfl⟩,by unfold first; grind,dom,ran,by unfold lastNode works; intros; omega,⟨18,rfl⟩,by unfold lastNode; grind⟩,?_,fun h => notOne h.1⟩
      intro x hx
      obtain ⟨h,n⟩ := fan x hx
      refine ⟨?_,n,n⟩
      · rcases h with a | b | c
        · exact .inl ⟨a.1,a.2.2.2.2,a.2.2.2.1⟩
        · exact .inr (.inl ⟨b.1,b.2.2.2⟩)
        exact .inr (.inr (.inl c.2.2))

-- Component order
theorem r5be22db19ff7f7ad835df205244f94393c520b847dfc4b87b44e4d5f4f5c1a83 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p2 x y → p0 x) (_h6 : ∀ x y, p2 x y → p5 y) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x1 x2) ∧ (p2 x1 x3)) → ((∀ x4, (p1 x3 x4) ↔ (x4 = x2)) ∨ (∀ x8, (p1 x3 x8) → (Walk (fun x5 x6 => (∃ x7, (p3 x7) ∧ (p4 x7 x6 x5))) x2 x8))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p2 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p1 x10 x11) ↔ (p1 x9 x11)) ∨ (∀ x15, (p1 x10 x15) → (∃ x16, (p1 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p3 x14) ∧ (p4 x14 x13 x12))) x16 x15)))))) := by
      constructor
      · intro h x y d
        obtain ⟨b,hb⟩ := _h3 _ d.1
        rcases h x b y ⟨d.1,hb,d.2.1⟩ with same | less
        · exact .inl (by grind)
        · exact .inr (fun z hz => ⟨b,hb,less _ hz⟩)
      · intro h x b y d
        by_cases hy : p0 y
        · rcases h x y ⟨d.1,d.2.2,hy⟩ with same | less
          · exact .inl (by grind)
          right
          intro a ha
          obtain ⟨c,hc,w⟩ := less _ ha
          exact (_h4 x c b hc d.2.1) ▸ w
        exact .inr (fun _ ha => False.elim (hy (_h1 _ _ ha)))

-- Component order
theorem r7806a4efafca01e5e5dd96a317bafbf444b9180fd6cdc649150a8c63fdc75c98 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → (∀ x6, (∃ x7, (p1 x1 x7) ∧ (p2 x7 x6)) → ((∃ x8, (p2 x1 x8) ∧ (Walk (fun x3 x4 => (∃ x5, (p3 x5) ∧ (p4 x5 x4 x3))) x8 x6)) ∨ (p2 x1 x6)))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p1 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p2 x10 x11) ↔ (p2 x9 x11)) ∨ (∀ x15, (p2 x10 x15) → (∃ x16, (p2 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p3 x14) ∧ (p4 x14 x13 x12))) x16 x15)))))) := by
      constructor
      · intro h x y d
        obtain ⟨b,hb⟩ := _h5 _ d.2.2
        rcases h x d.1 0 (Nat.zero_le _) b ⟨y,d.2.1,hb⟩ with ⟨a,ha,w⟩ | eq
        · exact .inr (fun z hz => ⟨a,ha,(_h6 _ _ _ hb hz) ▸ w⟩)
        · exact .inl (by grind)
      · rintro h x hx _ _ b ⟨y,e,hb⟩
        rcases h x y ⟨hx,e,_h3 _ _ hb⟩ with same | less
        · exact .inr ((same b).mp hb)
        exact .inl (less b hb)

-- Component order
theorem r78ebd119a1910a0c6dd55ff51cda544a74c1cc4095be3e6fedad4a5589ab11c9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p0 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) (line : Line p6 (fun x y => ∃ i, p3 i ∧ p4 i x y)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, (((∃ x7, (p2 x1 x7) ∧ (Walk (fun x4 x5 => (∃ x6, (p3 x6) ∧ (p4 x6 x4 x5))) x7 x3))) ∧ (∀ x8, (p2 x2 x8) ↔ (x8 = x3))))))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p1 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p2 x10 x11) ↔ (p2 x9 x11)) ∨ (∀ x15, (p2 x10 x15) → (∃ x16, (p2 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p3 x14) ∧ (p4 x14 x13 x12))) x16 x15)))))) := by
      simp only [reverseWalk (fun x y => ∃ i, p3 i ∧ p4 i x y)]
      obtain ⟨cmp,dag,anti⟩ := comparisons p6 (fun x y => ∃ i, p3 i ∧ p4 i x y) line
      constructor
      · intro h x y d
        obtain ⟨a,ha⟩ := _h5 _ d.1
        obtain ⟨b,hb⟩ := _h5 _ d.2.2
        rcases cmp a b (_h4 _ _ ha) (_h4 _ _ hb) with eq | ab | ba
        · exact .inl (by grind)
        · exact False.elim (h x d.1 y d.2.1 ⟨b,⟨a,ha,ab⟩,by grind⟩)
        exact .inr (fun z hz => ⟨a,ha,(_h6 _ _ _ hb hz) ▸ ba⟩)
      · rintro h x hx y e ⟨b,⟨a,ha,ab⟩,one⟩
        have hb := (one b).mpr rfl
        rcases h x y ⟨hx,e,_h3 _ _ hb⟩ with same | less
        · have eq := _h6 _ _ _ ((same b).mp hb) ha
          subst b
          exact dag _ (_h4 _ _ ha) ab
        obtain ⟨c,hc,bc⟩ := less _ hb
        exact anti _ _ (_h4 _ _ ha) (_h4 _ _ hb) ab ((_h6 _ _ _ hc ha) ▸ bc)

-- Finite production lines
theorem r01ba939413c3995a12a1bb0979d2e58f331e1c36a5b0fdcc752636130a559830 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)))) ∧ (∀ x3, (((p2 x3)) → (∀ x4, (p1 x3 x4) → (∀ x5, (p1 x3 x5) → x5 = x4)))) ∧ (∀ x8, ((p2 x8) ∧ ¬ (p3 x8)) → (∃ x9, (p3 x9) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x9 x8))) ∧ (∀ x10, ((((p2 x10) ∧ ¬ (p0 x10))) → (∀ x13, (p0 x13) → (Walk (fun x11 x12 => (p1 x11 x12)) x10 x13))))) ↔
    ((∀ x14, ((((p2 x14) ∧ ¬ (p0 x14))) → (∃ x15, (p1 x14 x15) ∧ (∀ x16, (p1 x14 x16) → x16 = x15)))) ∧ (¬ (∃ x17, (∃ x18, (p0 x18) ∧ (p1 x18 x17)))) ∧ (∀ x21, (p2 x21) → (∃ x22, (p3 x22) ∧ (x22 = x21 ∨ Walk (fun x19 x20 => (p1 x19 x20)) x22 x21)))) := by
      constructor <;> intro h
      · have cv : ∀ x, p2 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by
          intro x hx
          by_cases d : p3 x
          · exact ⟨x,d,.inl rfl⟩
          obtain ⟨z,hz,f⟩ := h.2.2.1 x ⟨hx,d⟩
          exact ⟨z,hz,.inr f⟩
        have facts := travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind) (by grind)
        grind
      · have facts := travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p2 p0 p1 hf (by grind) (by grind) (by grind)
        have edges := walks p1
        grind [→ endpoints]

-- Finite production lines
theorem r5fd776aada69f5c2f70fd7fc4937b77d69b4ffb1495d4a3e0113ba522dd891c9 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∃ x1, (((p0 x1)) ∧ ((p1 x1) ∧ (¬ (∃ x4, (p0 x4) ∧ (p2 x4 x1))))) ∧ (∀ x2, (((p0 x2)) ∧ ((p1 x2) ∧ (¬ (∃ x3, (p0 x3) ∧ (p2 x3 x2))))) → x2 = x1)) ∧ (∀ x5 x6, (((p0 x5) ∧ (p0 x6)) → (((p1 x6) ∧ (¬ (x5 = x6))) → (Walk (fun x7 x8 => (p2 x7 x8)) x6 x5)))) ∧ (∀ x9, (((p0 x9)) → (¬ (Walk (fun x10 x11 => (p2 x10 x11)) x9 x9)))) ∧ (∀ x12, (((p0 x12)) → ((¬ (p3 x12)) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))))) ↔
    ((∀ x15, ((((p0 x15) ∧ ¬ (p3 x15))) → (∃ x16, (p2 x15 x16) ∧ (∀ x17, (p2 x15 x17) → x17 = x16)))) ∧ (¬ (∃ x18, (∃ x19, (p3 x19) ∧ (p2 x19 x18)))) ∧ (∀ x22, (p0 x22) → (∃ x23, (p1 x23) ∧ (x23 = x22 ∨ Walk (fun x20 x21 => (p2 x20 x21)) x23 x22)))) := by
      constructor <;> intro h
      · have final := OpenLine.stop p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p3 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem r618833cba748f1ecc514dc50da261dea95214d14819e0c7f7115cfca6052a789 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)))) ∧ (∀ x3, (((p2 x3)) → (∀ x4, (p1 x3 x4) → (∀ x5, (p1 x3 x5) → x5 = x4)))) ∧ (∀ x8, ((p2 x8) ∧ ¬ (p3 x8)) → (∃ x9, (p3 x9) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x9 x8))) ∧ (∀ x10, (((p2 x10)) → (¬ (p1 x10 x10))))) ↔
    ((∀ x11, ((((p2 x11) ∧ ¬ (p0 x11))) → (∃ x12, (p1 x11 x12) ∧ (∀ x13, (p1 x11 x13) → x13 = x12)))) ∧ (¬ (∃ x14, (∃ x15, (p0 x15) ∧ (p1 x15 x14)))) ∧ (∀ x18, (p2 x18) → (∃ x19, (p3 x19) ∧ (x19 = x18 ∨ Walk (fun x16 x17 => (p1 x16 x17)) x19 x18)))) := by
      constructor <;> intro h
      · have cv : ∀ x, p2 x → ∃ y, p3 y ∧ (y = x ∨ Walk p1 y x) := by
          intro x hx
          by_cases d : p3 x
          · exact ⟨x,d,.inl rfl⟩
          obtain ⟨z,hz,f⟩ := h.2.2.1 x ⟨hx,d⟩
          exact ⟨z,hz,.inr f⟩
        have facts := travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) cv (by grind) (by grind)
        grind
      · have facts := travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p2 p0 p1 hf (by grind) (by grind) (by grind)
        have edges := walks p1
        grind [→ endpoints]

-- Finite production lines
theorem r75661183fcad6975707907eb1d50303fd548c019ff24c113d0825e28692229cb {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∃ x, p1 x) (_h4 : ∀ x y, p1 x → p1 y → x = y) (_h5 : ∀ x, p2 x → (p3 x)) (_h6 : ∃ x, p2 x) (_h7 : ∀ x y, p2 x → p2 y → x = y) :
    ((¬ (∃ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)))) ∧ (¬ (∃ x3, (∃ x4, (p2 x4) ∧ (p0 x4 x3)))) ∧ (∀ x5, (((p3 x5)) → ((¬ (∀ x6, (x6 = x5) ↔ (p1 x6))) → (∃ x7, (p0 x7 x5) ∧ (∀ x8, (p0 x8 x5) → x8 = x7))))) ∧ (∀ x9, (((p3 x9)) → ((¬ (∀ x10, (x10 = x9) ↔ (p2 x10))) → (∃ x11, (p0 x9 x11) ∧ (∀ x12, (p0 x9 x12) → x12 = x11))))) ∧ (∀ x13, (((p3 x13)) → (¬ (Walk (fun x14 x15 => (p0 x14 x15)) x13 x13))))) ↔
    ((∀ x16, ((((p3 x16) ∧ ¬ (p2 x16))) → (∃ x17, (p0 x16 x17) ∧ (∀ x18, (p0 x16 x18) → x18 = x17)))) ∧ (¬ (∃ x19, (∃ x20, (p2 x20) ∧ (p0 x20 x19)))) ∧ (∀ x23, (p3 x23) → (∃ x24, (p1 x24) ∧ (x24 = x23 ∨ Walk (fun x21 x22 => (p0 x21 x22)) x24 x23)))) := by
      simp only [OpenLine.singleton p1 (by grind), OpenLine.singleton p2 (by grind)]
      constructor <;> intro h
      · have cv := coverage p3 p1 p0 hf (by grind) (by grind) (by grind)
        have final := OpenLine.stop p3 p2 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p3 p1 p2 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p3 p2 p0 hf (by grind) (by grind) (by grind)
        have edges := walks p0
        grind [→ endpoints]

-- Finite production lines
theorem r7728f502ffac4e0dbe074b58f9d29001ac5360a45b4a57797f2ee815a321026f {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → ((∃ x2, (p2 x1 x2) ∧ (∀ x3, (p2 x1 x3) → x3 = x2)) ∧ (¬ (p2 x1 x1))))) ∧ (∀ x6, (p0 x6) → (∃ x7, (p3 x7) ∧ (x7 = x6 ∨ Walk (fun x4 x5 => (p2 x4 x5)) x7 x6))) ∧ (¬ (∃ x8, (∃ x9, (p1 x9) ∧ (p2 x9 x8))))) ↔
    ((∀ x10, ((((p0 x10) ∧ ¬ (p1 x10))) → (∃ x11, (p2 x10 x11) ∧ (∀ x12, (p2 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p1 x14) ∧ (p2 x14 x13)))) ∧ (∀ x17, (p0 x17) → (∃ x18, (p3 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p2 x15 x16)) x18 x17)))) := by
      constructor <;> intro h
      · grind
      · have facts := travel p0 p3 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p1 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem r7efb6c184a6deceacf26541c1a8ae2cd2057ec508145470310fd04f48aa6d490 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p1 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p1 x2)) ∧ (∀ x2, (p1 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∀ x5, ((p1 x5) ∧ (p0 x1 x5)) → (∀ x6, ((p1 x6) ∧ (p0 x1 x6)) → x6 = x5)))) ∧ (∀ x11, (p1 x11) → ((∃ x12, (p2 x12) ∧ (x12 = x11 ∨ Walk (fun x7 x8 => (p0 x7 x8)) x12 x11)) ∧ (∃ x13, (p3 x13) ∧ (x13 = x11 ∨ Walk (fun x9 x10 => (p0 x10 x9)) x13 x11)))) ∧ (¬ (∃ x16 x17, ((x16 = x17) ∧ (Walk (fun x14 x15 => (p0 x14 x15)) x16 x17))))) ↔
    ((∀ x18, ((((p1 x18) ∧ ¬ (p3 x18))) → (∃ x19, (p0 x18 x19) ∧ (∀ x20, (p0 x18 x20) → x20 = x19)))) ∧ (¬ (∃ x21, (∃ x22, (p3 x22) ∧ (p0 x22 x21)))) ∧ (∀ x25, (p1 x25) → (∃ x26, (p2 x26) ∧ (x26 = x25 ∨ Walk (fun x23 x24 => (p0 x23 x24)) x26 x25)))) := by
      simp only [reverseWalk p0]
      constructor <;> intro h
      · have rows : ∀ x, p1 x → ¬ p3 x → ∃ y, p0 x y := by grind [→ endpoints]
        have final := OpenLine.stop p1 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p1 p2 p3 p0 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p1 p3 p0 hf (by grind) (by grind) (by grind)
        have edges := walks p0
        grind [→ endpoints]

-- Finite production lines
theorem r8d0fe84335c445c3e2a3f51d2eca1b63fc7994933ba4673913b496708414c481 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x3, (p0 x3) → (∃ x4, (p1 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p2 x1 x2)) x4 x3))) ∧ (¬ (∃ x7, (∃ x8, (p3 x8) ∧ (Walk (fun x5 x6 => (p2 x5 x6)) x8 x7)))) ∧ (∀ x9, (((p0 x9)) → (∀ x10, (p2 x9 x10) → (∀ x11, (p2 x9 x11) → x11 = x10))))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p3 x12))) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p3 x16) ∧ (p2 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p1 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p2 x17 x18)) x20 x19)))) := by
      constructor <;> intro h
      · have final : ¬ ∃ y x, p3 x ∧ p2 x y := by
          rintro ⟨y,x,hx,f⟩
          exact h.2.1 ⟨y,x,hx,.edge f⟩
        have facts := travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) final
        grind
      · have facts := travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p3 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem r9da27556530181e5ce6b428ef4ae518b64dc9874f9200590465393f1a923f096 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∃ x1, (((p0 x1)) ∧ ((p1 x1) ∧ (¬ (∃ x4, (p2 x1 x4))))) ∧ (∀ x2, (((p0 x2)) ∧ ((p1 x2) ∧ (¬ (∃ x3, (p2 x2 x3))))) → x2 = x1)) ∧ (∃ x5, (((p0 x5)) ∧ ((p3 x5) ∧ (¬ (∃ x8, (p0 x8) ∧ (p2 x8 x5))))) ∧ (∀ x6, (((p0 x6)) ∧ ((p3 x6) ∧ (¬ (∃ x7, (p0 x7) ∧ (p2 x7 x6))))) → x6 = x5)) ∧ (∀ x9 x10, (((p0 x9) ∧ (p0 x10)) → (((p3 x10) ∧ (¬ (x9 = x10))) → (Walk (fun x11 x12 => (p2 x11 x12)) x10 x9)))) ∧ (∀ x13, (((p0 x13)) → (¬ (Walk (fun x14 x15 => (p2 x14 x15)) x13 x13)))) ∧ (∀ x16, (((p0 x16)) → ((¬ (p1 x16)) → (∃ x17, (p2 x16 x17) ∧ (∀ x18, (p2 x16 x18) → x18 = x17)))))) ↔
    ((∀ x19, ((((p0 x19) ∧ ¬ (p1 x19))) → (∃ x20, (p2 x19 x20) ∧ (∀ x21, (p2 x19 x21) → x21 = x20)))) ∧ (¬ (∃ x22, (∃ x23, (p1 x23) ∧ (p2 x23 x22)))) ∧ (∀ x26, (p0 x26) → (∃ x27, (p3 x27) ∧ (x27 = x26 ∨ Walk (fun x24 x25 => (p2 x24 x25)) x27 x26)))) := by
      constructor <;> intro h
      · have final := OpenLine.stop p0 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p0 p3 p1 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p1 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem rab6c8298bf72e4708bd18bd4fd36d3734416ae27e02e86e461fa001ca9c7a2d2 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → ((¬ (∀ x2, (x2 = x1) ↔ (p1 x2))) → (∃ x3, (p2 x3 x1) ∧ (∀ x4, (p2 x4 x1) → x4 = x3))))) ∧ (∀ x5, (((p0 x5)) → ((¬ (∀ x6, (x6 = x5) ↔ (p3 x6))) → (∃ x7, (p2 x5 x7) ∧ (∀ x8, (p2 x5 x8) → x8 = x7))))) ∧ (∀ x9, (((p0 x9)) → (¬ (Walk (fun x10 x11 => (p2 x10 x11)) x9 x9))))) ↔
    ((∀ x12, ((((p0 x12) ∧ ¬ (p3 x12))) → (∃ x13, (p2 x12 x13) ∧ (∀ x14, (p2 x12 x14) → x14 = x13)))) ∧ (¬ (∃ x15, (∃ x16, (p3 x16) ∧ (p2 x16 x15)))) ∧ (∀ x19, (p0 x19) → (∃ x20, (p1 x20) ∧ (x20 = x19 ∨ Walk (fun x17 x18 => (p2 x17 x18)) x20 x19)))) := by
      simp only [OpenLine.singleton p1 (by grind), OpenLine.singleton p3 (by grind)]
      constructor <;> intro h
      · have cv := coverage p0 p1 p2 hf (by grind) (by grind) (by grind)
        have final := OpenLine.stop p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p3 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem rcb783d715e6ba1602c23eb7c2cb651ca1acbdab37e0bfaf9b2c836f29dca44a9 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x5, (p0 x5) → ((∃ x6, (p1 x6) ∧ (x6 = x5 ∨ Walk (fun x1 x2 => (p2 x1 x2)) x6 x5)) ∧ (∃ x7, (p3 x7) ∧ (x7 = x5 ∨ Walk (fun x3 x4 => (p2 x4 x3)) x7 x5)))) ∧ (∀ x8, (((p0 x8)) → ((¬ (Walk (fun x9 x10 => (p2 x9 x10)) x8 x8)) ∧ (∀ x11, (p2 x8 x11) → (∀ x12, (p2 x8 x12) → x12 = x11)))))) ↔
    ((∀ x13, ((((p0 x13) ∧ ¬ (p3 x13))) → (∃ x14, (p2 x13 x14) ∧ (∀ x15, (p2 x13 x15) → x15 = x14)))) ∧ (¬ (∃ x16, (∃ x17, (p3 x17) ∧ (p2 x17 x16)))) ∧ (∀ x20, (p0 x20) → (∃ x21, (p1 x21) ∧ (x21 = x20 ∨ Walk (fun x18 x19 => (p2 x18 x19)) x21 x20)))) := by
      simp only [reverseWalk p2]
      constructor <;> intro h
      · have rows : ∀ x, p0 x → ¬ p3 x → ∃ y, p2 x y := by grind [→ endpoints]
        have final := OpenLine.stop p0 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p0 p1 p3 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p0 p3 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        grind [→ endpoints]

-- Finite production lines
theorem rcce243f352adc959f1b8e30ead752ae295be62f1601af7d7ccc684be2b4aa9ef {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p2 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p3 x y → p2 x) (_h7 : ∀ x y, p3 x y → p2 y) :
    ((∃ x1, (p0 x1) ∧ (∀ x2, (p0 x2) → x2 = x1)) ∧ (∃ x3, (p1 x3) ∧ (∀ x4, (p1 x4) → x4 = x3)) ∧ (∀ x5, (((p2 x5)) → ((p0 x5) → (¬ (∃ x6, (p2 x6) ∧ (p3 x6 x5)))))) ∧ (∀ x7 x8, (((p2 x7) ∧ (p2 x8)) → ((p3 x8 x7) → (¬ (∃ x9, ((p2 x9) ∧ ¬ (x9 = x8)) ∧ (p3 x9 x7)))))) ∧ (∀ x10, (((p2 x10)) → (¬ (Walk (fun x11 x12 => (p3 x11 x12)) x10 x10)))) ∧ (∀ x13, (((p2 x13)) → (((p1 x13) → (¬ (∃ x14, (p3 x13 x14)))) ∧ ((¬ (p1 x13)) → (∃ x15, (p3 x13 x15) ∧ (∀ x16, (p3 x13 x16) → x16 = x15))))))) ↔
    ((∀ x17, ((((p2 x17) ∧ ¬ (p1 x17))) → (∃ x18, (p3 x17 x18) ∧ (∀ x19, (p3 x17 x19) → x19 = x18)))) ∧ (¬ (∃ x20, (∃ x21, (p1 x21) ∧ (p3 x21 x20)))) ∧ (∀ x24, (p2 x24) → (∃ x25, (p0 x25) ∧ (x25 = x24 ∨ Walk (fun x22 x23 => (p3 x22 x23)) x25 x24)))) := by
      constructor <;> intro h
      · have cv := fromInjective p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p2 p0 p1 p3 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p2 p1 p3 hf (by grind) (by grind) (by grind)
        have edges := walks p3
        grind [→ endpoints]

-- Finite production lines
theorem rce8421ecfe01d130decc08dcbfd3db0a5b4e5131867f73764a5a6c6eb7c24b6a {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∀ x3, (p0 x3) → (∃ x4, (p0 x4) ∧ (Walk (fun x1 x2 => (p1 x1 x2)) x4 x3)))) ∧ (∀ x7, (∃ x8, (p0 x8) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x8 x7)) ↔ ((p2 x7) ∧ ¬ (p0 x7))) ∧ ((∃ x9, (∃ x12, (p0 x12) ∧ (p1 x12 x9)) ∧ (∀ x10, (∃ x11, (p0 x11) ∧ (p1 x11 x10)) → x10 = x9)) → ((∀ x15, (p3 x15) → (∃ x16, (p0 x16) ∧ (Walk (fun x13 x14 => (p1 x13 x14)) x16 x15))) ∧ (¬ (∀ x17, (p3 x17) ↔ (p0 x17))))) ∧ (¬ (∃ x18, (∃ x19, (p3 x19) ∧ (p1 x19 x18)))) ∧ (∀ x20, ((((p2 x20) ∧ ¬ (p3 x20))) → ((∃ x21, (p1 x20 x21) ∧ (∀ x22, (p1 x20 x22) → x22 = x21)) ∧ (¬ (Walk (fun x23 x24 => (p1 x23 x24)) x20 x20)) ∧ (∀ x27, (p3 x27) → (Walk (fun x25 x26 => (p1 x25 x26)) x20 x27))))) ∧ (∀ x28, ((((p2 x28) ∧ ¬ (p0 x28))) → (¬ (∀ x31, (p0 x31) → (Walk (fun x29 x30 => (p1 x29 x30)) x28 x31)))))) ↔
    ((∀ x32, ((((p2 x32) ∧ ¬ (p3 x32))) → (∃ x33, (p1 x32 x33) ∧ (∀ x34, (p1 x32 x34) → x34 = x33)))) ∧ (¬ (∃ x35, (∃ x36, (p3 x36) ∧ (p1 x36 x35)))) ∧ (∀ x39, (p2 x39) → (∃ x40, (p0 x40) ∧ (x40 = x39 ∨ Walk (fun x37 x38 => (p1 x37 x38)) x40 x39)))) := by
      constructor <;> intro h
      · refine ⟨?_,h.2.2.2.1,?_⟩
        · exact fun x d => (h.2.2.2.2.1 x d).1
        intro x ax
        by_cases hs : p0 x
        · exact ⟨x,hs,.inl rfl⟩
        obtain ⟨y,hy,p⟩ := (h.2.1 x).mpr ⟨ax,hs⟩
        exact ⟨y,hy,.inr p⟩
      · have facts := travel p2 p0 p3 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p2 p3 p1 hf (by grind) (by grind) (by grind)
        have edges := walks p1
        grind [→ endpoints]

-- Finite production lines
theorem rf1e179851455dcc1f09cfc9969a6c6882766a6bceff02a28a93883344f07cc32 {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x y, p1 x y → p2 x) (_h4 : ∀ x y, p1 x y → p2 y) (_h5 : ∀ x, p3 x → (p2 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((¬ (∃ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)))) ∧ (∀ x3, (((p2 x3)) → ((¬ (∀ x4, (x4 = x3) ↔ (p3 x4))) → (∃ x5, (p1 x5 x3) ∧ (∀ x6, (p1 x6 x3) → x6 = x5))))) ∧ (∀ x7, (((p2 x7)) → ((¬ (∀ x8, (x8 = x7) ↔ (p0 x8))) → (∃ x9, (p1 x7 x9) ∧ (∀ x10, (p1 x7 x10) → x10 = x9))))) ∧ (∀ x11, (((p2 x11)) → (¬ (Walk (fun x12 x13 => (p1 x12 x13)) x11 x11))))) ↔
    ((∀ x14, ((((p2 x14) ∧ ¬ (p0 x14))) → (∃ x15, (p1 x14 x15) ∧ (∀ x16, (p1 x14 x16) → x16 = x15)))) ∧ (¬ (∃ x17, (∃ x18, (p0 x18) ∧ (p1 x18 x17)))) ∧ (∀ x21, (p2 x21) → (∃ x22, (p3 x22) ∧ (x22 = x21 ∨ Walk (fun x19 x20 => (p1 x19 x20)) x22 x21)))) := by
      simp only [OpenLine.singleton p3 (by grind), OpenLine.singleton p0 (by grind)]
      constructor <;> intro h
      · have cv := coverage p2 p3 p1 hf (by grind) (by grind) (by grind)
        have final := OpenLine.stop p2 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind)
        grind
      · have facts := travel p2 p3 p0 p1 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p2 p0 p1 hf (by grind) (by grind) (by grind)
        have edges := walks p1
        grind [→ endpoints]

-- Finite production lines
theorem rfc76728cd9722765852950d66b43d28fa5e4a50a4a4fe3292c642c4816dabc3b {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∃ x, p0 x) (_h2 : ∀ x y, p0 x → p0 y → x = y) (_h3 : ∀ x, p1 x → (p3 x)) (_h4 : ∃ x, p1 x) (_h5 : ∀ x y, p1 x → p1 y → x = y) (_h6 : ∀ x y, p2 x y → p3 x) (_h7 : ∀ x y, p2 x y → p3 y) :
    ((∀ x3, (p0 x3) → (∃ x4, (p1 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p2 x1 x2)) x4 x3))) ∧ (∀ x7, (p1 x7) → (∃ x8, (x7 = x8 ∨ Walk (fun x5 x6 => (p2 x5 x6)) x7 x8) ∧ (p0 x8))) ∧ ((∀ x9 x10, (p2 x9 x10) → ((p3 x9) ∧ ¬ (p0 x9)) ∧ (p3 x10)) ∧ (∀ x10, (p3 x10) → (∀ x11, (((p3 x11) ∧ ¬ (p0 x11)) ∧ (p2 x11 x10)) → (∀ x12, (((p3 x12) ∧ ¬ (p0 x12)) ∧ (p2 x12 x10)) → x12 = x11))) ∧ (∀ x9, ((p3 x9) ∧ ¬ (p0 x9)) → (∃ x13, ((p3 x13) ∧ (p2 x9 x13)) ∧ (∀ x14, ((p3 x14) ∧ (p2 x9 x14)) → x14 = x13)))) ∧ ((∀ x15 x16, (p2 x15 x16) → (p3 x15) ∧ ((p3 x16) ∧ ¬ (p1 x16))) ∧ (∀ x16, ((p3 x16) ∧ ¬ (p1 x16)) → (∃ x17, ((p3 x17) ∧ (p2 x17 x16)) ∧ (∀ x18, ((p3 x18) ∧ (p2 x18 x16)) → x18 = x17))) ∧ (∀ x15, (p3 x15) → (∀ x19, (((p3 x19) ∧ ¬ (p1 x19)) ∧ (p2 x15 x19)) → (∀ x20, (((p3 x20) ∧ ¬ (p1 x20)) ∧ (p2 x15 x20)) → x20 = x19)))) ∧ (¬ (∃ x23 x24, ((x23 = x24) ∧ (Walk (fun x21 x22 => (p2 x21 x22)) x23 x24))))) ↔
    ((∀ x25, ((((p3 x25) ∧ ¬ (p0 x25))) → (∃ x26, (p2 x25 x26) ∧ (∀ x27, (p2 x25 x27) → x27 = x26)))) ∧ (¬ (∃ x28, (∃ x29, (p0 x29) ∧ (p2 x29 x28)))) ∧ (∀ x32, (p3 x32) → (∃ x33, (p1 x33) ∧ (x33 = x32 ∨ Walk (fun x30 x31 => (p2 x30 x31)) x33 x32)))) := by
      constructor <;> intro h
      · have cv := coverage p3 p1 p2 hf (by grind) (by grind) (by grind)
        have term := h.2.2.1.1
        refine ⟨?_,by grind,cv⟩
        intro x d
        obtain ⟨y,⟨_,hy⟩,u⟩ := h.2.2.1.2.2 x d
        exact ⟨y,hy,fun z hz => u z ⟨_h7 _ _ hz,hz⟩⟩
      · have facts := travel p3 p1 p0 p2 hf (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind) (by grind)
        have finish := OpenLine.sink p3 p0 p2 hf (by grind) (by grind) (by grind)
        have edges := walks p2
        obtain ⟨out,dag,inj,first,into⟩ := facts
        refine ⟨fun x hx => h.2.2 x (_h0 _ hx), ?_, ⟨?_,?_,?_⟩, ⟨?_,?_,?_⟩,?_⟩
        · intro x hx
          obtain ⟨e,he,f,_⟩ := finish x (_h3 x hx)
          exact ⟨e,f.imp_left Eq.symm,he⟩
        · grind
        · grind
        · intro x d
          obtain ⟨y,e,hy⟩ := h.1 x d
          exact ⟨y,⟨_h7 _ _ e,e⟩,fun z h => hy z h.2⟩
        · grind
        · intro x d
          obtain ⟨y,e⟩ := into x d.1 d.2
          exact ⟨y,⟨_h6 _ _ e,e⟩,fun z h => inj _ _ _ h.2 e⟩
        · grind
        · rintro ⟨x,_,rfl,p⟩
          obtain ⟨_,e,_⟩ := head p
          exact dag _ (_h6 _ _ e) p

-- Graph connectivity
theorem r0454ab46e8ba8cf66822190871690e6c2fb1deb9863b9a87b6e06ce401d408ff {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x8, (p0 x8) → (∃ x9, (((x9 = x1) ∨ (x1 = x9 ∨ Walk (fun x2 x3 => (p1 x2 x3)) x1 x9)) ∨ (x9 = x1 ∨ Walk (fun x4 x5 => (p1 x4 x5)) x9 x1)) ∧ (x9 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x9 x8))))) ↔
    (∀ x10, (((p0 x10)) → (∀ x13, (p0 x13) ↔ (x10 = x13 ∨ Walk (fun x11 x12 => ((p1 x11 x12) ∨ (p1 x12 x11))) x10 x13)))) := by
      obtain ⟨lift,comp⟩ := undirected p1
      constructor
      · intro h x hx y
        constructor
        · intro hy
          obtain ⟨z,m,n⟩ := h x hx y hy
          have mid : x = z ∨ Walk (fun a b => p1 a b ∨ p1 b a) x z := by
            rcases m with (eq | eq | f) | eq | b
            · exact .inl eq.symm
            · exact .inl eq
            · exact .inr (lift _ _ f).1
            · exact .inl eq.symm
            · exact .inr (lift _ _ b).2
          rcases mid with rfl | pre
          · exact n
          rcases n with rfl | post
          · exact .inr pre
          exact .inr (.concat pre post)
        · grind [→ endpoints]
      · exact fun h x hx y hy => ⟨x, .inl (.inl rfl), (h x hx y).mp hy⟩

-- Graph connectivity
theorem r38cbc9a562da6196241854c702eddfd4688731dcbbb1c0e775c65332678345b8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∃ x1, (p0 x1) ∧ (∀ x2, (p0 x2) → x2 = x1)) ∨ (∀ x3, (((p0 x3)) → (∀ x6, (p0 x6) → (Walk (fun x4 x5 => ((p1 x4 x5) ∨ (p1 x5 x4))) x3 x6))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x10, (p0 x10) ↔ (x7 = x10 ∨ Walk (fun x8 x9 => ((p1 x8 x9) ∨ (p1 x9 x8))) x7 x10)))) := by exact (connected p0 (fun x y => p1 x y ∨ p1 y x) (by grind)).symm

-- Graph connectivity
theorem r3eacfcd1a7a900ed6da6f1de3c06329b4f97fa63930899eaaf8e67970bdb1502 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∃ x1, (p0 x1) ∧ (∀ x2, (p0 x2) → x2 = x1)) ∨ (∀ x3, (((p0 x3)) → (∀ x6, (p0 x6) → (Walk (fun x4 x5 => (p1 x4 x5)) x3 x6))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x10, (p0 x10) ↔ (x7 = x10 ∨ Walk (fun x8 x9 => (p1 x8 x9)) x7 x10)))) := by exact (connected p0 p1 (by grind)).symm

-- Graph connectivity
theorem r54c96643ec18bdbb7fb3189b0212cf69d8ae34c565500d8bd84f0c943590f30c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((∀ x4, (p0 x4) → (Walk (fun x2 x3 => (p1 x2 x3)) x1 x4)) ∨ (∃ x5, (p0 x5) ∧ (∀ x6, (p0 x6) → x6 = x5))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x10, (p0 x10) ↔ (x7 = x10 ∨ Walk (fun x8 x9 => (p1 x8 x9)) x7 x10)))) := by rw [connected p0 p1 (by grind)]; grind

-- Graph connectivity
theorem r6f1dac6a2bcb1539ceb48d29a605a20c1a7e1f215f8571beca2182c1544c62fd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p0 x4) → (Walk (fun x2 x3 => (((p1 x2 x3) ∨ (p1 x3 x2)) ∨ (x2 = x3))) x1 x4)))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x5 x8)))) := by simp only [withId (fun x y => p1 x y ∨ p1 y x)]; grind [→ endpoints]

-- Reachability and endpoints
theorem r04f6a77faee43944df87618ee692b7652f30b1d147dad8b9d20db08548e6f1dc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x4, (Walk (fun x2 x3 => (p2 x2 x3)) x1 x4) → (p1 x4))))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) → (∀ x6, (p2 x5 x6) → (p1 x6))))) := by
      have h := walks p2; constructor <;> intro h1
      · grind
      · have h2 := preserve p1 p2 (by grind)
        grind

-- Reachability and endpoints
theorem r2da5b6bf554129339adcabe53e8488259572b55e5ce7f3ee3faf1ada1b76e8c7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, ((Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) ∧ (p2 x4)))))) ↔
    (¬ (∃ x5, ((∃ x6, (p0 x6) ∧ (p1 x6 x5)) ∧ (p2 x5)))) := by have h := walks p1; grind [→ endpoints]

-- Reachability and endpoints
theorem r4d0dd6cd4314721859fc69cd07f114ef28a150d54926a45e2ba24101a89215ba {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x4, (p0 x4) ∧ (Walk (fun x2 x3 => (p1 x2 x3)) x4 x1))) → (p2 x1)))) ∧ (∀ x5, (((p2 x5)) → (¬ (∃ x8, (p0 x8) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x8 x5)))))) ↔
    (∀ x9, (((p0 x9)) → ((p2 x9) ↔ (¬ (∃ x10, (p1 x10 x9)))))) := by simp only [inEdge p0 p1 (by grind)] <;> grind

-- Reachability and endpoints
theorem r805b665157b9631236023b3eadc6f70b9fccb27edc7e7a3442bbc7a14b4327a7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∀ x5, (Walk (fun x3 x4 => (p2 x3 x4)) x1 x5) → (p1 x5))))))) ↔
    (∀ x6, (((∃ x7, (p2 x6 x7) ∧ (p1 x7))) → (∀ x8, (p2 x6 x8) → (p1 x8)))) := by
      have short : ∀ x y, Walk p2 x y ↔ p2 x y := by
        intro x y
        refine ⟨fun h => ?_, Walk.edge⟩
        obtain ⟨z,hz,rfl | q⟩ := head h
        · exact hz
        obtain ⟨w,hw,_⟩ := head q
        exact False.elim (_h3 _ (_h1 _ _ hw) (_h2 _ _ hz))
      simp only [short, forall_exists_index, and_imp]
      grind

-- Reachability and endpoints
theorem r83697317a24d5e7639358dd3706da27ba5cf271e107d3b421cb3e61ee4ee77e1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1) ↔ (¬ (∃ x5, (p0 x5) ∧ (Walk (fun x3 x4 => (p2 x3 x4)) x5 x1)))))) ↔
    (∀ x6, (((p0 x6)) → ((p1 x6) ↔ (¬ (∃ x7, (p2 x7 x6)))))) := by simp only [inEdge p0 p2 (by grind)] <;> grind

-- Reachability and endpoints
theorem r95d8bca60022b3def0c61921377f9069638259dcffea48ce59d95852a3c33c19 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x4, (p0 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1)))))) ∧ (∀ x5, (((p0 x5)) → ((¬ (∃ x8, (p0 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))) → (p1 x5))))) ↔
    (∀ x9, (((p0 x9)) → ((p1 x9) ↔ (¬ (∃ x10, (p2 x10 x9)))))) := by simp only [inEdge p0 p2 (by grind)] <;> grind

-- Reachability and endpoints
theorem rbb586135b0a41cbdfa27aa1886bb004a7e2a66f621374e9cc87d690ddd3f312e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((¬ (p1 x1)) ↔ (∃ x5, (Walk (fun x3 x4 => (p2 x3 x4)) x1 x5))))) ↔
    (∀ x6, (((p0 x6)) → ((p1 x6) ↔ (¬ (∃ x7, (p2 x6 x7)))))) := by have h := walks p2; grind [→ endpoints]

-- Reachability and endpoints
theorem rbca3cf042ab7931f5ce8c641d565ca477fcbdb8119924d220e156e3d672bff48 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) → (p0 x4)))) ↔
    (∀ x5, (((p2 x5)) → ((p0 x5) → (∀ x6, (p1 x5 x6) → (p0 x6))))) := by
      have h := walks p1; constructor <;> intro h1
      · grind
      · have h2 := preserve p0 p1 (by grind)
        grind

-- Reachability and endpoints
theorem rdcb88481ef77587ad96b9cba10faaab23214e6e17f19537edc4be76007d2ad71 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) :
    (∀ x3, (∃ x4, (p0 x4) ∧ (Walk (fun x1 x2 => (p1 x1 x2)) x4 x3)) → (p0 x3)) ↔
    (∀ x5, (((p2 x5)) → ((p0 x5) → (∀ x6, (p1 x5 x6) → (p0 x6))))) := by
      have h := walks p1; constructor <;> intro h1
      · grind
      · have h2 := preserve p0 p1 (by grind)
        grind

-- Reachability and endpoints
theorem redfeacdf6fde85cd3f1f2a71b7180612cea8027257544c73c07fa42170f43bba {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (Walk (fun x3 x4 => (p2 x3 x4)) x1 x2)))))) ∧ (∀ x5, (((p0 x5)) → ((¬ (∃ x8, (p0 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))) → (p1 x5))))) ↔
    (∀ x9, (((p0 x9)) → ((p1 x9) ↔ (¬ (∃ x10, (p2 x10 x9)))))) := by
      constructor
      · rintro ⟨f,g⟩ x ax
        constructor
        · rintro hx ⟨y,e⟩
          exact f y (_h1 _ _ e) x hx (.edge e)
        · exact fun empty => g x ax (fun ⟨_,_,p⟩ => empty ((endpoints _ p).2))
      · intro h
        exact ⟨fun _ _ x hx p => (h x (_h0 _ hx)).mp hx ((endpoints _ p).2),
          fun x ax n => (h x ax).mpr (fun ⟨y,e⟩ => n ⟨y,_h1 _ _ e,.edge e⟩)⟩

-- Reversed paths
theorem r16315e6c54a5b3e9fe53bd45dbf775b5014a01e9a5fe615f8557771c8c65bcc4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (Walk (fun x2 x3 => (p1 x3 x2)) x1 x1)))) ↔
    (¬ (∃ x4, (((p0 x4)) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) := by simp only [reverseWalk p1]

-- Reversed paths
theorem r7a0ba8867f946efb2cbed44edd15efe66f004e1e9f19322b2fc398bd07a2bed0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∃ x4, ((Walk (fun x2 x3 => (p1 x3 x2)) x1 x4) ∧ (p2 x4))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x8, ((p2 x8) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x8 x5))))) := by simp only [reverseWalk p1]; grind

-- Reversed paths
theorem r82d9894c7e18d6b4ac0899d002d014dddea6bbfa06d150f699390d07a54c1d16 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∃ x4, ((p1 x4) ∧ (Walk (fun x2 x3 => (p2 x3 x2)) x1 x4))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x8, ((p1 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))))) := by simp only [reverseWalk p2]

-- Reversed paths
theorem ra72cabb54e811f8c2537a6a37d4b6efaecaf8b66163f188c983c4cf796c96e02 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1, (((p0 x1)) ∧ (Walk (fun x2 x3 => (p1 x3 x2)) x1 x1)))) ↔
    (¬ (∃ x4, (((p0 x4)) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) := by simp only [reverseWalk p1]

-- Reversed paths
theorem rf6c7a8bb352397bb86ea0d827cc7d8d6399f5d1904c2800f35b7cdf46f9ffbae {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p4 x → (p0 x ∨ p6 x)) (_h8 : ∀ x, p6 x → (p4 x)) (_h9 : ∀ x, p0 x → ¬ p6 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x4, (∃ x5, ((p1 x1 x5) ∧ (p0 x5)) ∧ (p2 x5 x4)) → (∃ x6, (p2 x1 x6) ∧ (Walk (fun x2 x3 => (p3 x3 x2)) x6 x4))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x7 x8)) → (∀ x11, (p2 x8 x11) → (∃ x12, (Walk (fun x9 x10 => (p3 x9 x10)) x11 x12) ∧ (p2 x7 x12))))) := by simp only [reverseWalk p3, forall_exists_index, and_imp]; grind

-- Signed count threshold
theorem r380e694e4c7ed61e0c44ce0e8daa22c0b17d01958ba24cef58d613302312ac97 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (BelowTwo (fun x2 => (p1 x1 x2))))) ∧ (∀ x3 x4 x5, (((p0 x3) ∧ (p0 x4) ∧ (p0 x5)) → (((p1 x3 x4) ∧ (p1 x3 x5)) → (x4 = x5))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p0 x7)) ∧ (∀ x6, (p0 x6) → (∀ x8, ((p0 x8) ∧ (p1 x6 x8)) → (∀ x9, ((p0 x9) ∧ (p1 x6 x9)) → x9 = x8)))) := by
      constructor
      · intro h
        grind
      · intro h
        exact ⟨fun x hx => small (p1 x) (by grind),by grind⟩

-- Singleton and predecessor counts
theorem r31ef12d023a6620039ec61c269155676d98248308e877646a2ac9dc3ef1411a7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((((p0 x1) ∧ ¬ (p1 x1)) ∧ ¬ (p2 x1))) → (CountEq (fun x2 => (x2 = x1)) 0))) ↔
    (∀ x3, (p0 x3) ↔ ((p1 x3) ∨ (p2 x3))) := by simp only [atomNotZero]; grind

-- Singleton and predecessor counts
theorem r86b7ef3655fe32fb79aca29e1bed5447895663a59b674019af185b70e90f2e8b {U : Type} (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (∀ x4, (((p0 x4)) → (((p2 x4) ∧ (CountEq (fun x5 => (p1 x4 x5)) 1) ∧ (∀ x6, ((((p0 x6) ∧ ¬ (x6 = x4))) → (Walk (fun x7 x8 => (p1 x7 x8)) x4 x6)))) ∨ ((p3 x4) ∧ (∀ x9, (p1 x4 x9) ↔ False)) ∨ ((¬ (p2 x4)) ∧ (¬ (p3 x4)) ∧ (CountEq (fun x10 => (p1 x4 x10)) 1) ∧ (∃ x11, ((((p0 x11) ∧ ¬ (x11 = x4))) ∧ (∀ x14, (p1 x11 x14) ↔ (x14 = x4))) ∧ (∀ x12, ((((p0 x12) ∧ ¬ (x12 = x4))) ∧ (∀ x13, (p1 x12 x13) ↔ (x13 = x4))) → x12 = x11))))))) ↔
    ((∀ x15, ((((p0 x15) ∧ ¬ (p3 x15))) → (∃ x16, (p1 x15 x16) ∧ (∀ x17, (p1 x15 x17) → x17 = x16)))) ∧ (¬ (∃ x18, (∃ x19, (p3 x19) ∧ (p1 x19 x18)))) ∧ (∀ x22, (p0 x22) → (∃ x23, (p2 x23) ∧ (x23 = x22 ∨ Walk (fun x20 x21 => (p1 x20 x21)) x23 x22)))) := by
      constructor
      · rintro ⟨dag,h⟩
        have out : ∀ x, p0 x → ¬ p3 x → ∃ y, p1 x y := by
          intro x hx n
          rcases h x hx with ⟨_,cnt,_⟩ | ⟨e,_⟩ | ⟨_,_,cnt,_⟩
          · exact positive _ cnt
          · exact False.elim (n e)
          · exact positive _ cnt
        have term := OpenLine.stop p0 p3 p1 hf _h1 _h5 _h7 dag out
        have fn := forced p0 p2 p3 p1 hf _h0 _h1 _h4 _h5 _h7 dag out (by
          intro x hx ne ns
          rcases h x hx with ⟨s,_⟩ | ⟨e,_⟩ | ⟨_,_,_,y,⟨_,f⟩,_⟩
          · exact False.elim (ns s)
          · exact False.elim (ne e)
          exact ⟨y,f⟩)
        refine ⟨?_,term,?_⟩
        · intro x hx
          obtain ⟨y,e⟩ := out _ hx.1 hx.2
          exact ⟨y,e,fun z f => fn _ _ _ f e⟩
        intro x hx
        obtain ⟨s,hs⟩ := _h3
        refine ⟨s,hs,?_⟩
        by_cases eq : s = x
        · exact .inl eq
        rcases h s (_h2 s hs) with ⟨_,_,g⟩ | ⟨es,_⟩ | ⟨ns,_⟩
        · exact .inr (g _ ⟨hx,Ne.symm eq⟩)
        · have cv := coverage p0 p2 p1 hf _h0 dag (by
            intro z az nz
            rcases h z az with ⟨sz,_⟩ | ⟨ez,_⟩ | ⟨_,_,_,v,⟨_,f⟩,_⟩
            · exact False.elim (nz sz)
            · exact False.elim (nz ((_h7 _ _ es ez) ▸ hs))
            exact ⟨v,(f _).mpr rfl⟩)
          obtain ⟨t,ht,reach⟩ := cv x hx
          exact (_h4 t s ht hs) ▸ reach
        exact False.elim (ns hs)
      · intro h
        obtain ⟨out,dag,inj,_,into⟩ := travel p0 p2 p3 p1 hf _h1 _h0 _h2 _h4 _h5 _h6 _h7
          h.2.2 (by grind) h.2.1
        refine ⟨dag,?_⟩
        intro x ax
        by_cases e : p3 x
        · exact .inr (.inl ⟨e,by grind⟩)
        have cnt := one _ (out x ax e)
        by_cases s : p2 x
        · refine .inl ⟨s,cnt,?_⟩
          intro y d
          obtain ⟨z,hz,hzy⟩ := h.2.2 y d.1
          have eq := _h4 z x hz s
          subst z
          exact hzy.resolve_left (Ne.symm d.2)
        obtain ⟨y,f⟩ := into _ ax s
        refine .inr (.inr ⟨s,e,cnt,y,⟨⟨_h0 _ _ f,?_⟩,?_⟩,?_⟩)
        · rintro rfl
          exact dag _ ax (.edge f)
        · grind
        · intro z d
          exact inj _ _ _ ((d.2 x).mpr rfl) f

-- Temporal state changes
theorem r03b36c4f4b79807393d693da6b6b7a42e26d5766c59dbfd80d74b108a88088ac {U : Type} (p0 : Nat → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p0 t x y → p2 x) (_h1 : ∀ t : Nat, ∀ x y, p0 t x y → p1 y) (_h2 : ∀ t : Nat, ∀ x y z, p0 t x y → p0 t x z → y = z) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((∃ x3, (p0 x1 x2 x3) ∧ (p1 x3))) → (∃ x4 : Nat, x1 ≤ x4 ∧ (¬ (∀ x5, (p0 (x4 + 1) x2 x5) ↔ (p0 x4 x2 x5))))))) ↔
    (∀ x6 x7, (((p2 x6) ∧ (p1 x7)) → (¬ (∃ x8 : Nat, 0 ≤ x8 ∧ (∀ x9 : Nat, x8 ≤ x9 → (∀ x10, (p0 x9 x6 x10) ↔ (x10 = x7))))))) := by
      rw [← escape p0 p2 p1 _h0 _h1 _h2]
      constructor
      · rintro h t l x _ ⟨y,f⟩
        obtain ⟨u,b,n⟩ := h t l x ⟨y,f,_h1 _ _ _ f⟩
        exact ⟨u,b,fun g => n (fun z => (g z).symm)⟩
      · rintro h t l x ⟨y,f,_⟩
        obtain ⟨u,b,n⟩ := h t l x (_h0 _ _ _ f) ⟨y,f⟩
        exact ⟨u,b,fun g => n (fun z => (g z).symm)⟩

-- Temporal state changes
theorem r1fdda1546754bab1f4738f94a33e4a5030d5d4fc690233abdc30bc836de149d0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : Nat → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x y z, p1 x y → p1 x z → y = z) (_h3 : ∀ t : Nat, ∀ x, p2 t x → (p3 x)) (_h4 : ∀ x, p0 x → ¬ p3 x) (layout : ∀ y, p3 y → ∃ x, p1 x y) :
    (∀ x1, (((p0 x1)) → (∃ x2 : Nat, 0 ≤ x2 ∧ (∀ x3, (p1 x1 x3) → (p2 x2 x3))))) ↔
    (∀ x4, (((p3 x4)) → (∃ x5 : Nat, 0 ≤ x5 ∧ (p2 x5 x4)))) := by
      constructor
      · intro h y hy
        obtain ⟨x,e⟩ := layout y hy
        obtain ⟨t,ht,f⟩ := h x (_h0 _ _ e)
        exact ⟨t,ht,f y e⟩
      · intro h x _
        by_cases d : ∃ y, p1 x y
        · obtain ⟨y,e⟩ := d
          obtain ⟨t,ht,f⟩ := h y (_h1 _ _ e)
          exact ⟨t,ht,fun z hz => (_h2 _ _ _ e hz) ▸ f⟩
        exact ⟨0,Nat.le_refl _,fun y f => False.elim (d ⟨y,f⟩)⟩

-- Temporal state changes
theorem r2c15e4ea057c927f0c021a007fd77b96f2f2720790791f9e4d34725a7bf96aed {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (∀ x3 : Nat, x1 ≤ x3 → ((p1 x3 x2) → (∃ x4 : Nat, x4 ≤ x3 ∧ (¬ (p1 x4 x2)))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((p1 x5 x6)) → (∃ x7 : Nat, x7 ≤ x5 ∧ (¬ (p1 x7 x6)))))) := by
      simp only [Nat.zero_le,true_implies]
      exact ⟨fun h t x v => h t x (_h0 t x v) t (Nat.le_refl _) v,
        fun h _ x _ s _ hs => h s x hs⟩

-- Temporal state changes
theorem r6f4a6985c92c7ce00654f2ed40037185518e6398d6726fe12e543afd9539c978 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∃ x2 : Nat, x1 ≤ x2 ∧ (∀ x3, (((p0 x3)) → ((((¬ (∃ x4, (p1 x2 x3 x4))) → (∃ x5 : Nat, x2 ≤ x5 ∧ (∃ x6, (p1 x5 x3 x6)))) ∧ (∃ x7, (p1 x2 x3 x7))) → (∃ x8 : Nat, x2 ≤ x8 ∧ (¬ (∀ x9, (p1 x8 x3 x9) ↔ (p1 (x8 + 1) x3 x9))))))))) ↔
    (∀ x10 x11, (((p0 x10) ∧ (p2 x11)) → (¬ (∃ x12 : Nat, 0 ≤ x12 ∧ (∀ x13 : Nat, x12 ≤ x13 → (∀ x14, (p1 x13 x10 x14) ↔ (x14 = x11))))))) := by
      constructor
      · rintro h x y d ⟨t,l,f⟩
        obtain ⟨s,b,q⟩ := h t l
        have now : ∃ z, p1 s x z := ⟨y,(f s b y).mpr rfl⟩
        obtain ⟨u,k,n⟩ := q x d.1 ⟨fun _ => ⟨s,Nat.le_refl _,now⟩,now⟩
        have le := Nat.le_trans b k
        exact n (fun z => (f _ le z).trans (f _ (Nat.le.step le) z).symm)
      · intro h t l
        exact ⟨t,Nat.le_refl _,fun x hx d => (escape p1 p0 p2 _h0 _h1 _h2).mpr h t l x hx d.2⟩

-- Temporal state changes
theorem r99552f999753c6df7939c8255ad09ace7238add4d38f414b703c26aa075e047f {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → ((∃ x3, (p1 x1 x2 x3)) → (∃ x4 : Nat, x1 ≤ x4 ∧ (¬ (∀ x5, (p1 x4 x2 x5) ↔ (p1 (x4 + 1) x2 x5)))))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p2 x7)) → (¬ (∃ x8 : Nat, 0 ≤ x8 ∧ (∀ x9 : Nat, x8 ≤ x9 → (∀ x10, (p1 x9 x6 x10) ↔ (x10 = x7))))))) := by exact escape p1 p0 p2 _h0 _h1 _h2

-- Temporal state changes
theorem ra0e59eadcf53b5e5f8c1cc5c840eb5480521aabdbb57361e3f50002664577ce9 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (((∃ x3, (p1 x1 x2 x3) ∧ (∀ x4, (p1 x1 x2 x4) → x4 = x3)) ∧ (¬ (∃ x5, (p1 (x1 + 1) x2 x5)))) → (∀ x6 : Nat, x1 ≤ x6 → (¬ (∃ x7, (p1 (x6 + 1) x2 x7)))))))) ↔
    (∀ x8, (((p0 x8)) → (∀ x9 : Nat, 0 ≤ x9 → (((¬ (∃ x10, (p1 x9 x8 x10))) ∧ (∃ x11 : Nat, x11 ≤ x9 ∧ (∃ x12, (p1 x11 x8 x12)))) → (∀ x13 : Nat, x9 ≤ x13 → (¬ (∃ x14, (p1 x13 x8 x14)))))))) := by exact afterLoss p1 p0 _h2

-- Temporal state changes
theorem raed4411ab0673bd029568cea20fe3a752273d8bf55131f94625ddcaf71e9ac22 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (∀ x3 : Nat, x1 ≤ x3 → (∀ x4, (p1 (x3 + 1) x2 x4) ↔ (p1 x3 x2 x4)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6 x7, (p1 (x5 + 1) x6 x7) ↔ (p1 x5 x6 x7))) := by
      simp only [Nat.zero_le,true_implies]
      constructor
      · intro h t x y
        by_cases hx : p0 x
        · exact h t x hx t (Nat.le_refl _) y
        grind
      · exact fun h _ x _ t _ => h t x

-- Temporal state changes
theorem rc481b468170a4229d3c179c4dfc28e83b3e4e0e8d9b68ee57f3c9b7fa174aa97 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → U → Prop) (p3 : Nat → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p4 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x y, p2 x y → p4 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y z, p2 x y → p2 x z → y = z) (_h6 : ∀ t : Nat, ∀ x, p3 t x → (p5 x)) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (((∃ x3, (∃ x4, (p1 x1 x2 x4) ∧ (p2 x4 x3))) ∧ (¬ (∀ x5, (∃ x6, (p1 x1 x2 x6) ∧ (p2 x6 x5)) → (p3 x1 x5)))) → (∀ x7, (p1 (x1 + 1) x2 x7) ↔ (p1 x1 x2 x7)))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ (p4 x9)) → (∀ x10 : Nat, 0 ≤ x10 → (((∀ x11, (p1 x10 x8 x11) ↔ (x11 = x9)) ∧ (¬ (∀ x12, (p2 x9 x12) → (p3 x10 x12)))) → (∀ x13 : Nat, x10 ≤ x13 → (∀ x14, (p1 x13 x8 x14) ↔ (x14 = x9)) ∨ (∃ x15 : Nat, x10 ≤ x15 ∧ x15 < x13 ∧ (∀ x16, (p2 x9 x16) → (p3 x15 x16)))))))) := by
      simp only [Nat.zero_le,true_implies]
      constructor
      · intro h x y d
        apply (released (fun t => ∀ z, p1 t x z ↔ z = y) (fun t => ∀ z, p2 y z → p3 t z)).mpr
        rintro t ⟨here,n⟩
        have v := (here y).mpr rfl
        have ng : ∃ z, p2 y z ∧ ¬ p3 t z := by grind
        obtain ⟨s,sy,red⟩ := ng
        have keep := h t x d.1 ⟨⟨s,y,v,sy⟩,?_⟩
        · exact fun z => (keep z).trans (here z)
        · exact fun all => red (all s ⟨y,v,sy⟩)
      · rintro h t x hx ⟨⟨s,y,hy,sy⟩,bad⟩
        have here : ∀ z, p1 t x z ↔ z = y := by grind
        have red : ¬ ∀ z, p2 y z → p3 t z := by
          exact fun h => bad (by rintro z ⟨a,ha,za⟩; exact h z (by grind))
        have keep := (released (fun t => ∀ z, p1 t x z ↔ z = y) (fun t => ∀ z, p2 y z → p3 t z)).mp (h x y ⟨hx,_h1 _ _ _ hy⟩) t ⟨here,red⟩
        exact fun z => (keep z).trans (here z).symm

-- Temporal state changes
theorem rceec324c1afa737a2c30ad03d45f7a1e240a3c3d3eebc41fd9ea9bcbe0002fd6 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : Nat → U → Prop) (p5 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p5 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p3 y) (_h5 : ∀ x y z, p2 x y → p2 x z → y = z) (_h6 : ∀ t : Nat, ∀ x, p4 t x → (p3 x)) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (((∃ x3, (∃ x4, (p1 x1 x2 x4) ∧ (p2 x4 x3))) ∧ (∀ x5, (∃ x6, (p1 x1 x2 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∧ ¬ (p4 x1 x5)))) → (∀ x7, (p1 (x1 + 1) x2 x7) ↔ (p1 x1 x2 x7)))))) ↔
    (∀ x8 x9, (((p0 x8) ∧ (p5 x9)) → (∀ x10 : Nat, 0 ≤ x10 → (((∀ x11, (p1 x10 x8 x11) ↔ (x11 = x9)) ∧ (¬ (∀ x12, (p2 x9 x12) → (p4 x10 x12)))) → (∀ x13 : Nat, x10 ≤ x13 → (∀ x14, (p1 x13 x8 x14) ↔ (x14 = x9)) ∨ (∃ x15 : Nat, x10 ≤ x15 ∧ x15 < x13 ∧ (∀ x16, (p2 x9 x16) → (p4 x15 x16)))))))) := by
      simp only [Nat.zero_le,true_implies]
      constructor
      · intro h x y d
        apply (released (fun t => ∀ z, p1 t x z ↔ z = y) (fun t => ∀ z, p2 y z → p4 t z)).mpr
        rintro t ⟨here,n⟩
        have v := (here y).mpr rfl
        have ng : ∃ z, p2 y z ∧ ¬ p4 t z := by grind
        obtain ⟨s,sy,red⟩ := ng
        have keep := h t x d.1 ⟨⟨s,y,v,sy⟩,?_⟩
        · exact fun z => (keep z).trans (here z)
        · rintro z ⟨a,ha,za⟩
          have eq := (here a).mp ha
          subst a
          exact ⟨_h4 _ _ za,(_h5 y s z sy za) ▸ red⟩
      · rintro h t x hx ⟨⟨s,y,hy,sy⟩,bad⟩
        have here : ∀ z, p1 t x z ↔ z = y := by grind
        have red : ¬ ∀ z, p2 y z → p4 t z := by
          exact fun h => (bad s ⟨y,hy,sy⟩).2 (h s sy)
        have keep := (released (fun t => ∀ z, p1 t x z ↔ z = y) (fun t => ∀ z, p2 y z → p4 t z)).mp (h x y ⟨hx,_h1 _ _ _ hy⟩) t ⟨here,red⟩
        exact fun z => (keep z).trans (here z).symm

-- Temporal state changes
theorem rd5e5df4780717f48f199f1af44e58166ee389ac657673f8593c66e4e25e11525 {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    ((∀ x1 : Nat, 0 ≤ x1 → (∀ x2, ((((p0 x2) ∧ ¬ (p1 x1 x2))) → (∃ x3 : Nat, x1 ≤ x3 ∧ (p1 x3 x2))))) ∧ (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x4 ≤ x6 ∧ ((p0 x5) ∧ ¬ (p1 x6 x5))))))) ↔
    (∀ x7, (((p0 x7)) → ((∀ x8 : Nat, 0 ≤ x8 → (∃ x9 : Nat, x8 ≤ x9 ∧ (p1 x9 x7))) ∧ (∀ x10 : Nat, 0 ≤ x10 → (∃ x11 : Nat, x10 ≤ x11 ∧ (¬ (p1 x11 x7))))))) := by
      simp only [Nat.zero_le,true_implies]
      constructor
      · rintro ⟨rise,fall⟩ x hx
        constructor
        · intro t
          by_cases h : p1 t x
          · exact ⟨t,Nat.le_refl _,h⟩
          exact rise t x ⟨hx,h⟩
        · intro t
          by_cases h : p1 t x
          · obtain ⟨u,l,_,n⟩ := fall t x h
            exact ⟨u,l,n⟩
          exact ⟨t,Nat.le_refl _,h⟩
      · intro h
        refine ⟨fun t x hx => (h x hx.1).1 t, ?_⟩
        intro t x hx
        obtain ⟨u,l,n⟩ := (h x (_h0 _ _ hx)).2 t
        exact ⟨u,l,_h0 _ _ hx,n⟩

-- Transition systems
theorem r1ad8298089331cb01d1ee2a9f8d96135dee1c583e8f076b3b05c2f5af5135bcb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x5, (p1 x5) ∧ (Walk (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4, (p2 x2 x4 x3)))) x5 x1)) → (∃ x9, ((p1 x9) ∧ (Walk (fun x6 x7 => (((p0 x6) ∧ (p0 x7)) ∧ (∃ x8, (p2 x6 x8 x7)))) x1 x9)))))) ↔
    (∀ x10, (((∃ x14, (p1 x14) ∧ (Walk (fun x11 x12 => (((p0 x11) ∧ (p0 x12)) ∧ (∃ x13, (((p3 x13)) ∧ (p2 x11 x13 x12))))) x14 x10))) → (∃ x15, (((p1 x15)) ∧ (Walk (fun x16 x17 => (((p0 x16) ∧ (p0 x17)) ∧ (∃ x18, (((p3 x18)) ∧ (p2 x16 x18 x17))))) x10 x15))))) := by
      have h : (fun x y => ((p0 x ∧ p0 y) ∧ (∃ z, p2 x z y))) =
          (fun x y => ((p0 x ∧ p0 y) ∧ (∃ z, p3 z ∧ p2 x z y))) := by
        funext x y
        apply propext
        grind
      simp only [h]

      constructor
      · intro f x d
        obtain ⟨v,hv,hp⟩ := d
        obtain ⟨_,h1⟩ := (endpoints _ hp).2
        obtain ⟨y,p,g⟩ := f x h1.1.2 ⟨v,hv,hp⟩
        exact ⟨y,p,g⟩
      · intro f x _ d
        obtain ⟨y,p,g⟩ := f x d
        exact ⟨y,p,g⟩

-- Transition systems
theorem r5107fcd723f7d048c8f6891566de90d8b7e5dfe6b770747278ec37e4de043c8b {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((¬ (∃ x3, ((∃ x4, (p1 x1 x3 x4) ∧ (p0 x4)) ∧ ¬ (∃ x5, (p1 x2 x3 x5) ∧ (p0 x5))))) ∧ (¬ (∃ x6, ((∃ x7, (p1 x2 x6 x7) ∧ (p0 x7)) ∧ ¬ (∃ x8, (p1 x1 x6 x8) ∧ (p0 x8)))))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ (p0 x10)) → (∀ x11, (∃ x12, (p1 x9 x11 x12) ∧ (p0 x12)) ↔ (∃ x13, (p1 x10 x11 x13) ∧ (p0 x13))))) := by
      constructor
      · intro h x y hx z
        by_cases eq : x = y
        · subst y
          grind
        have g := h x y ⟨hx.1,hx.2,eq⟩
        constructor <;> intro hz
        · exact Classical.byContradiction fun n => g.1 ⟨z,hz,n⟩
        · exact Classical.byContradiction fun n => g.2 ⟨z,hz,n⟩
      · intro h x y hx
        specialize h x y ⟨hx.1,hx.2.1⟩
        constructor <;> rintro ⟨z,a,b⟩ <;> specialize h z <;> grind

-- Transition systems
theorem r9a6db7959045e2ac1209b2303a68eb060a19a234211324a5818a36849292fca9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y z, p2 x y z → p1 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p1 z) (_h4 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((∃ x5, (p0 x5) ∧ (Walk (fun x2 x3 => (((p1 x2) ∧ (p1 x3)) ∧ (∃ x4, (p2 x2 x4 x3)))) x5 x1))) → (∃ x9, ((Walk (fun x6 x7 => (((p1 x6) ∧ (p1 x7)) ∧ (∃ x8, (p2 x6 x8 x7)))) x1 x9) ∧ (p0 x9))))) ↔
    (∀ x10, (((∃ x14, (p0 x14) ∧ (Walk (fun x11 x12 => (((p1 x11) ∧ (p1 x12)) ∧ (∃ x13, (((p3 x13)) ∧ (p2 x11 x13 x12))))) x14 x10))) → (∃ x15, (((p0 x15)) ∧ (Walk (fun x16 x17 => (((p1 x16) ∧ (p1 x17)) ∧ (∃ x18, (((p3 x18)) ∧ (p2 x16 x18 x17))))) x10 x15))))) := by
      have h : (fun x y => ((p1 x ∧ p1 y) ∧ (∃ z, p2 x z y))) =
          (fun x y => ((p1 x ∧ p1 y) ∧ (∃ z, p3 z ∧ p2 x z y))) := by
        funext x y
        apply propext
        grind
      simp only [h]

      constructor
      · intro f x d
        obtain ⟨y,p,g⟩ := f x d
        exact ⟨y,g,p⟩
      · intro f x d
        obtain ⟨y,p,g⟩ := f x d
        exact ⟨y,g,p⟩

-- Transition systems
theorem rcc32202d948e4fab4b7d7b880e76b4649ff4ee0f4df053dda05061bc77d5116e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x4, (p0 x4) ↔ (∃ x5, (p1 x5) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (((p2 x3)) ∧ (p3 x2 x3 x1))))) x4 x5))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p2 x10)) ∧ (p3 x8 x10 x9))))) x7 x6))))) := by
      let r := fun x y => ((p0 x ∧ p0 y) ∧ (∃ z, p2 z ∧ p3 x z y))
      have h : (fun x y => ((p0 x ∧ p0 y) ∧ (∃ z, p2 z ∧ p3 y z x))) =
          (fun x y => r y x) := by
        funext x y
        apply propext
        unfold r
        grind
      simp only [h,reverseWalk r]
      unfold r
      grind [→ endpoints]

-- Transition systems
theorem re68fb77baf81fb41cb3b118c6760616eb65b82c3d43a3bb94c57c527dc1b2d28 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (∀ x3, (∃ x4, (p0 x4) ∧ (p1 x1 x3 x4)) ↔ (∃ x5, (p0 x5) ∧ (p1 x2 x3 x5))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (∀ x8, (∃ x9, (p1 x6 x8 x9) ∧ (p0 x9)) ↔ (∃ x10, (p1 x7 x8 x10) ∧ (p0 x10))))) := by
      constructor
      · intro h x y hx z
        by_cases eq : x = y
        · subst y
          grind
        have g := h x y ⟨hx.1,hx.2,eq⟩
        specialize g z
        grind
      · intro h x y hx
        specialize h x y ⟨hx.1,hx.2.1⟩
        intro z; specialize h z; grind

-- Transitivity and cycles
theorem r0a5a36ae273ec1ee654be9a992f36c0ab6390d191a52ed62d1c7d422f421a439 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x3 x4, (Walk (fun x1 x2 => (p0 x1 x2)) x3 x4) → (p0 x3 x4)) ↔
    (∀ x7 x8, (p0 x7 x8) ↔ (Walk (fun x5 x6 => (p0 x5 x6)) x7 x8)) := by have h := walks p0; grind

-- Transitivity and cycles
theorem r0d9fc6b896af0a3e595169231df12bba6ea3004c45a800ba9e817775a9229798 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) → (p1 x2 x1)))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ (Walk (fun x5 x6 => (p1 x5 x6)) x7 x8)) := by have h := walks p1; grind [→ endpoints]

-- Transitivity and cycles
theorem r1937bcc1477400c091f70f9267f03241624fdd5f265fb93458606b6cfc413c8d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, (p1 x1 x4) ∧ (x4 = x1 ∨ Walk (fun x2 x3 => (p1 x2 x3)) x4 x1))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by simp only [stepStar]

-- Transitivity and cycles
theorem r3b178d17b9361f291c4d9580fe4176cecc1886470358d149a7ac6feb22658556 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x3 x4, (∃ x5, (p0 x3 x5) ∧ (Walk (fun x1 x2 => (p0 x1 x2)) x5 x4)) → (p0 x3 x4)) ↔
    (∀ x8 x9, (p0 x8 x9) ↔ (Walk (fun x6 x7 => (p0 x6 x7)) x8 x9)) := by exact through _

-- Transitivity and cycles
theorem r732ad26af4dd2ede5cc07fb1092c354a31fb526ddbc1d96436e51f5e864dd38f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → ((¬ (p1 x2 x1)) ∧ (¬ (∃ x5, ((Walk (fun x3 x4 => (p1 x3 x4)) x1 x5) ∧ (x5 = x1)))))))) ↔
    (∀ x6, (((p0 x6)) → (¬ (Walk (fun x7 x8 => (p1 x7 x8)) x6 x6)))) := by have h := walks p1; grind [→ endpoints]

-- Transitivity and cycles
theorem r7e23824a1ea96ba9cd4e9713f8fd507fa2cf637cc360028c63f64c69dfbf82b7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, (p1 x1 x4) ∧ (x4 = x1 ∨ Walk (fun x2 x3 => (p1 x2 x3)) x4 x1))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by simp only [stepStar]

-- Transitivity and cycles
theorem r80559299bd36accac7e7811f9474f18c45a4e48e9e2f67258d72527607b9eceb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) → (¬ (x1 = x2))))) ∧ (∀ x5 x6, (((p0 x5) ∧ (p0 x6)) → ((p1 x5 x6) → (¬ (x5 = x6)))))) ↔
    (¬ (∃ x7, (((p0 x7)) ∧ (Walk (fun x8 x9 => (p1 x8 x9)) x7 x7)))) := by have h := walks p1; grind [→ endpoints]

-- Transitivity and cycles
theorem r9870dde6c71447db5faf8aa37130ab62f206ac775bf562f8ccea4f557cbcf724 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, (p1 x1 x4) ∧ (Walk (fun x2 x3 => (p1 x2 x3)) x4 x1))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by simp only [← cycle]

-- Transitivity and cycles
theorem r9986fd7e2ee348fe882e5cd6fcd445147e047194dcdee66b1cb01801ed487bc7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (((∃ x4, ((p1 x1 x4) ∧ (x4 = x2))) ∧ (∃ x5, ((p1 x2 x5) ∧ (x5 = x3)))) → (∃ x6, ((p1 x1 x6) ∧ (x6 = x3)))))) ↔
    (∀ x9 x10, (p1 x9 x10) ↔ (Walk (fun x7 x8 => (p1 x7 x8)) x9 x10)) := by simp only [exists_eq_right, transitive_iff]; grind

-- Transitivity and cycles
theorem ra997cfd56a767a4c9d7c475c8b523296d7242d1a4d1f8e774f6f92c6bd827d05 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (Walk (fun x3 x4 => (p1 x3 x4)) x1 x2))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by simp only [cycle p1]; grind

-- Transitivity and cycles
theorem rbac6fe4972a5bba55f684b46e8f17ca8d531e3c92c109f85a0c0ee603aba03bb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ (p1 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (¬ (Walk (fun x4 x5 => (p1 x4 x5)) x3 x3))))) ↔
    (∀ x6, (((p0 x6)) → (¬ (Walk (fun x7 x8 => (p1 x7 x8)) x6 x6)))) := by have h := walks p1; grind [→ endpoints]

-- Transitivity and cycles
theorem rf2e613513ff9f41b30f9ef8a00322f9fb701b2bc0cb3783a05ee76a1e329378a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x6, ((Walk (fun x2 x3 => (p1 x2 x3)) x1 x6) ∧ (Walk (fun x4 x5 => (p1 x4 x5)) x6 x1)))))) ↔
    (∀ x7, (((p0 x7)) → (¬ (Walk (fun x8 x9 => (p1 x8 x9)) x7 x7)))) := by simp only [onlyCycle]

-- Uniqueness and grade comparisons
theorem r2d740a1fd6df3668d135d1548b173bbbefe4174f9a39246354792d21bc8bd1c0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → ((∀ x4 x5, (((x4 = x1) ∧ (x5 = x2)) ∨ ((x4 = x1) ∧ (x5 = x3))) → (p2 x4 x5)) → (x2 = x3)))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, (p2 x6 x7) → (∀ x8, (p2 x6 x8) → x8 = x7)))) := by simp only [pairIn]; grind

-- Uniqueness and grade comparisons
theorem r8a2b7d1dd69ec90d6acf8c166578ed19d3a54179fc0772616d1cc51e24a84f59 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → U → U → Prop) (p7 : U → Prop) (p8 : U → U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p1 y) (_h2 : ∀ x y, p4 x y → p2 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x y z, p6 x y z → p0 x) (_h5 : ∀ x y z, p6 x y z → p2 y) (_h6 : ∀ x y z, p6 x y z → p5 z) (_h7 : ∃ x, p7 x) (_h8 : ∀ x y, p7 x → p7 y → x = y) (_h9 : ∀ x y z, p8 x y z → p7 x) (_h10 : ∀ x y z, p8 x y z → p5 y) (_h11 : ∀ x y z, p8 x y z → p5 z) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p2 x) (_h14 : ∀ x, p0 x → ¬ p5 x) (_h15 : ∀ x, p0 x → ¬ p7 x) (_h16 : ∀ x, p1 x → ¬ p2 x) (_h17 : ∀ x, p1 x → ¬ p5 x) (_h18 : ∀ x, p1 x → ¬ p7 x) (_h19 : ∀ x, p2 x → ¬ p5 x) (_h20 : ∀ x, p2 x → ¬ p7 x) (_h21 : ∀ x, p5 x → ¬ p7 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x1 x2) ∧ (p4 x3 x2) ∧ (p4 x4 x2) ∧ (∃ x5, (((p5 x5)) ∧ (p6 x1 x4 x5)))) → (∀ x6, (((p5 x6)) → (((p6 x1 x3 x6) → (∃ x7, (p6 x1 x4 x7) ∧ (((x7 = x6) ∨ (∃ x8, (p7 x8) ∧ (p8 x8 x7 x6))) ∨ (∃ x9, (p7 x9) ∧ (p8 x9 x6 x7))))) ∨ (x3 = x4))))))) ↔
    (∀ x10 x11 x12 x13, (((p0 x10) ∧ (p3 x10 x11) ∧ (p4 x12 x11) ∧ (p4 x13 x11) ∧ (x12 ≠ x13)) → (((∃ x14, (p6 x10 x12 x14)) ∧ (∃ x15, (p6 x10 x13 x15))) → (∀ x16, (p6 x10 x12 x16) → (∃ x17, (p6 x10 x13 x17) ∧ (((∃ x18, (p7 x18) ∧ (p8 x18 x16 x17)) ∨ (x17 = x16)) ∨ (∃ x19, (p7 x19) ∧ (p8 x19 x17 x16)))))))) := by
      constructor
      · intro h c p x y facts grades g hg
        obtain ⟨b,hb⟩ := grades.2
        have hx := h c p x y (by grind) ⟨facts.2.1,facts.2.2.1,facts.2.2.2.1,b,by grind,hb⟩ g (by grind)
        rcases hx with rule | eq
        · obtain ⟨z,hz,d⟩ := rule hg
          exact ⟨z,hz,by rcases d with (u|u)|u <;> first | exact .inl (.inl u) | exact .inl (.inr u) | exact .inr u⟩
        · exact False.elim (facts.2.2.2.2 eq)
      · intro h c p x y facts grades g _
        by_cases eq : x = y
        · exact .inr eq
        left
        intro hg
        have hx := h c p x y (by grind) ⟨⟨g,hg⟩,by obtain ⟨a,_,ha⟩ := grades.2.2.2; exact ⟨a,ha⟩⟩ g hg
        obtain ⟨z,hz,d⟩ := hx
        exact ⟨z,hz,by rcases d with (u|u)|u <;> first | exact .inl (.inl u) | exact .inl (.inr u) | exact .inr u⟩

-- Uniqueness and grade comparisons
theorem ra317fb632f328a05bb2c57b8c36422feb0e69f883849de4360cd61ae9c32004c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p4 x → (p1 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, (((p1 x2) ∧ (p1 x3)) ∧ ((∀ x4 x5, (((x4 = x1) ∧ (x5 = x2)) ∨ ((x4 = x1) ∧ (x5 = x3))) → (p2 x4 x5)) ∧ (p3 x2) ∧ (p4 x3) ∧ (¬ (x2 = x3)))))))) ↔
    (∀ x6, (((p0 x6)) → ((¬ (∃ x7, ((p2 x6 x7) ∧ (p3 x7)))) ∨ (¬ (∃ x8, ((p2 x6 x8) ∧ (p4 x8))))))) := by simp only [pairIn]; grind

-- Uniqueness and grade comparisons
theorem rc090aa897afb0070ef01efd615b748e7cbd060c8e63c0c747434355dddaaed5f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → U → U → Prop) (p7 : U → Prop) (p8 : U → U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p1 y) (_h2 : ∀ x y, p4 x y → p2 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x y z, p6 x y z → p0 x) (_h5 : ∀ x y z, p6 x y z → p2 y) (_h6 : ∀ x y z, p6 x y z → p5 z) (_h7 : ∃ x, p7 x) (_h8 : ∀ x y, p7 x → p7 y → x = y) (_h9 : ∀ x y z, p8 x y z → p7 x) (_h10 : ∀ x y z, p8 x y z → p5 y) (_h11 : ∀ x y z, p8 x y z → p5 z) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p2 x) (_h14 : ∀ x, p0 x → ¬ p5 x) (_h15 : ∀ x, p0 x → ¬ p7 x) (_h16 : ∀ x, p1 x → ¬ p2 x) (_h17 : ∀ x, p1 x → ¬ p5 x) (_h18 : ∀ x, p1 x → ¬ p7 x) (_h19 : ∀ x, p2 x → ¬ p5 x) (_h20 : ∀ x, p2 x → ¬ p7 x) (_h21 : ∀ x, p5 x → ¬ p7 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4) ∧ (x3 ≠ x4)) → (((p3 x1 x2) ∧ (p4 x3 x2) ∧ (p4 x4 x2) ∧ (∃ x5, (((p5 x5)) ∧ (p6 x1 x4 x5)))) → (∀ x6, (((p5 x6)) → ((p6 x1 x3 x6) → (∃ x7, (p6 x1 x4 x7) ∧ (((x7 = x6) ∨ (∃ x8, (p7 x8) ∧ (p8 x8 x7 x6))) ∨ (∃ x9, (p7 x9) ∧ (p8 x9 x6 x7)))))))))) ↔
    (∀ x10 x11 x12 x13, (((p0 x10) ∧ (p3 x10 x11) ∧ (p4 x12 x11) ∧ (p4 x13 x11) ∧ (x12 ≠ x13)) → (((∃ x14, (p6 x10 x12 x14)) ∧ (∃ x15, (p6 x10 x13 x15))) → (∀ x16, (p6 x10 x12 x16) → (∃ x17, (p6 x10 x13 x17) ∧ (((∃ x18, (p7 x18) ∧ (p8 x18 x16 x17)) ∨ (x17 = x16)) ∨ (∃ x19, (p7 x19) ∧ (p8 x19 x17 x16)))))))) := by
      constructor
      · intro h c p x y facts grades g hg
        obtain ⟨b,hb⟩ := grades.2
        have hx := h c p x y (by grind) ⟨facts.2.1,facts.2.2.1,facts.2.2.2.1,b,by grind,hb⟩ g (by grind) hg
        obtain ⟨z,hz,d⟩ := hx
        exact ⟨z,hz,by rcases d with (u|u)|u <;> first | exact .inl (.inl u) | exact .inl (.inr u) | exact .inr u⟩
      · intro h c p x y facts grades g
        intro _
        intro hg
        have hx := h c p x y (by grind) ⟨⟨g,hg⟩,by obtain ⟨a,_,ha⟩ := grades.2.2.2; exact ⟨a,ha⟩⟩ g hg
        obtain ⟨z,hz,d⟩ := hx
        exact ⟨z,hz,by rcases d with (u|u)|u <;> first | exact .inl (.inl u) | exact .inl (.inr u) | exact .inr u⟩

-- Uniqueness and grade comparisons
theorem rdcc8a0f6dadd9ee04209c0589bb6e38319bd105701ab89d233deec03525ba390 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → U → U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p7 y) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p7 y) (_h4 : ∀ x y z, p4 x y z → p0 x) (_h5 : ∀ x y z, p4 x y z → p2 y) (_h6 : ∀ x y z, p4 x y z → p8 z) (_h7 : ∃ x, p5 x) (_h8 : ∀ x y, p5 x → p5 y → x = y) (_h9 : ∀ x y z, p6 x y z → p5 x) (_h10 : ∀ x y z, p6 x y z → p8 y) (_h11 : ∀ x y z, p6 x y z → p8 z) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p5 x) (_h14 : ∀ x, p0 x → ¬ p7 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p2 x → ¬ p5 x) (_h17 : ∀ x, p2 x → ¬ p7 x) (_h18 : ∀ x, p2 x → ¬ p8 x) (_h19 : ∀ x, p5 x → ¬ p7 x) (_h20 : ∀ x, p5 x → ¬ p8 x) (_h21 : ∀ x, p7 x → ¬ p8 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x1 x2) ∧ ((p2 x3) ∧ (p3 x3 x2)) ∧ ((p2 x4) ∧ (p3 x4 x2)) ∧ (x3 ≠ x4)) → ((∃ x5, (p4 x1 x4 x5)) → (∀ x6, (p4 x1 x3 x6) → (∃ x7, (p4 x1 x4 x7) ∧ (((x7 = x6) ∨ (∃ x8, (p5 x8) ∧ (p6 x8 x7 x6))) ∨ (∃ x9, (p5 x9) ∧ (p6 x9 x6 x7)))))))) ↔
    (∀ x10 x11 x12 x13, (((p0 x10) ∧ (p1 x10 x11) ∧ (p3 x12 x11) ∧ (p3 x13 x11) ∧ (x12 ≠ x13)) → (((∃ x14, (p4 x10 x12 x14)) ∧ (∃ x15, (p4 x10 x13 x15))) → (∀ x16, (p4 x10 x12 x16) → (∃ x17, (p4 x10 x13 x17) ∧ (((∃ x18, (p5 x18) ∧ (p6 x18 x16 x17)) ∨ (x17 = x16)) ∨ (∃ x19, (p5 x19) ∧ (p6 x19 x17 x16)))))))) := by
      constructor
      · intro h c p x y facts grades g hg
        have hx := h c p x y (by grind) (by grind) g hg
        grind
      · intro h c p x y facts grades g
        intro hg
        have hx := h c p x y (by grind) ⟨⟨g,hg⟩,by grind⟩ g hg
        grind

-- Uniqueness and grade comparisons
theorem rdef5377b3cfc307faf9cb64eb1d3e1cec92ca6a6af10d5a28695428514c78138 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p7 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p5 y) (_h4 : ∀ x y, p3 x y → p5 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p5 x → ∃ y, p3 x y) (_h7 : ∀ x y z, p3 x y → p3 x z → y = z) (_h8 : ∀ x y, p4 x y → p5 x) (_h9 : ∀ x y, p4 x y → p6 y) (_h10 : ∀ x, p5 x → ∃ y, p4 x y) (_h11 : ∀ x, p7 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p5 x) (_h13 : ∀ x, p0 x → ¬ p6 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∀ x3 x4, (((p2 x2 x3) ∧ (p3 x3 x1)) ∧ (p4 x3 x4)) → (p5 x3) ∧ (p6 x4)) ∧ (∀ x4, (p6 x4) → (∀ x5, ((p5 x5) ∧ (((p2 x2 x5) ∧ (p3 x5 x1)) ∧ (p4 x5 x4))) → (∀ x6, ((p5 x6) ∧ (((p2 x2 x6) ∧ (p3 x6 x1)) ∧ (p4 x6 x4))) → x6 = x5)))))) ↔
    (∀ x7 x8 x9, (((p1 x7) ∧ (p2 x7 x8) ∧ (p2 x7 x9) ∧ (x8 ≠ x9)) → ((∀ x10, (p3 x8 x10) ↔ (p3 x9 x10)) → (¬ (∃ x11, ((p4 x8 x11) ∧ (p4 x9 x11))))))) := by
      constructor
      · intro h u x y d eq
        rintro ⟨a,hx,hy⟩
        obtain ⟨s,hs⟩ := _h6 x (_h8 _ _ hx)
        exact d.2.2.2 ((h s u ⟨_h5 _ _ hs,d.1⟩).2 a (_h9 _ _ hx) y
          ⟨_h8 _ _ hy,⟨d.2.2.1,(eq s).mp hs⟩,hy⟩ x ⟨_h8 _ _ hx,⟨d.2.1,hs⟩,hx⟩)
      · intro h s u hsu
        refine ⟨by grind, ?_⟩
        intro a ha y hy x hx
        apply Classical.byContradiction
        intro ne
        exact h u x y ⟨hsu.2,hx.2.1.1,hy.2.1.1,ne⟩ (by grind) ⟨a,hx.2.2,hy.2.2⟩

-- Uniqueness and grade comparisons
theorem rdfd041f8eb9a013df8692332b5f774a48ddf7747d81c7624ec70dd43d897c746 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → U → Prop) (p6 : U → Prop) (p7 : U → U → U → Prop) (p8 : U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p1 y) (_h2 : ∀ x y, p4 x y → p2 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x y z, p5 x y z → p0 x) (_h5 : ∀ x y z, p5 x y z → p2 y) (_h6 : ∀ x y z, p5 x y z → p8 z) (_h7 : ∃ x, p6 x) (_h8 : ∀ x y, p6 x → p6 y → x = y) (_h9 : ∀ x y z, p7 x y z → p6 x) (_h10 : ∀ x y z, p7 x y z → p8 y) (_h11 : ∀ x y z, p7 x y z → p8 z) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p2 x) (_h14 : ∀ x, p0 x → ¬ p6 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p1 x → ¬ p2 x) (_h17 : ∀ x, p1 x → ¬ p6 x) (_h18 : ∀ x, p1 x → ¬ p8 x) (_h19 : ∀ x, p2 x → ¬ p6 x) (_h20 : ∀ x, p2 x → ¬ p8 x) (_h21 : ∀ x, p6 x → ¬ p8 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4) ∧ (x3 ≠ x4)) → (((p3 x1 x2) ∧ (p4 x3 x2) ∧ (p4 x4 x2) ∧ (∃ x5, (p5 x1 x4 x5))) → (∀ x6, (p5 x1 x3 x6) → (∃ x7, (p5 x1 x4 x7) ∧ (((x7 = x6) ∨ (∃ x8, (p6 x8) ∧ (p7 x8 x7 x6))) ∨ (∃ x9, (p6 x9) ∧ (p7 x9 x6 x7)))))))) ↔
    (∀ x10 x11 x12 x13, (((p0 x10) ∧ (p3 x10 x11) ∧ (p4 x12 x11) ∧ (p4 x13 x11) ∧ (x12 ≠ x13)) → (((∃ x14, (p5 x10 x12 x14)) ∧ (∃ x15, (p5 x10 x13 x15))) → (∀ x16, (p5 x10 x12 x16) → (∃ x17, (p5 x10 x13 x17) ∧ (((∃ x18, (p6 x18) ∧ (p7 x18 x16 x17)) ∨ (x17 = x16)) ∨ (∃ x19, (p6 x19) ∧ (p7 x19 x17 x16)))))))) := by
      constructor
      · intro h c p x y facts grades g hg
        have hx := h c p x y (by grind) (by grind) g hg
        grind
      · intro h c p x y facts grades g
        intro hg
        have hx := h c p x y (by grind) ⟨⟨g,hg⟩,by grind⟩ g hg
        grind

-- Uniqueness and grade comparisons
theorem re9c3eaaa50779b302576d26c233743f321787465ee10f7e057900a8fcf1e37e9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3 x4, (((p2 x3) ∧ (p2 x4)) → ((∀ x5 x6, (((x5 = x1) ∧ (x6 = x3)) ∨ ((x5 = x1) ∧ (x6 = x4))) → (p3 x2 x5 x6)) → (x3 = x4)))))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x8)) → (∀ x9, (p3 x8 x7 x9) → (∀ x10, (p3 x8 x7 x10) → x10 = x9)))) := by simp only [pairIn]; grind

-- Universe and identity
theorem r97284a490b855c32f2bb730ac7ca70ace9d2126e72ccd2dd5e0b14a7a066cb35 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) (inh : Nonempty U) :
    (∀ _x1 : U, ((True) → ((∃ x2, (p0 x2)) ∧ (∃ x3, (p1 x3))))) ↔
    ((∃ x4, (p0 x4)) ∧ (∃ x5, (p1 x5))) := by obtain ⟨a⟩ := inh; exact ⟨fun h => h a trivial, fun h _ _ => h⟩

-- Universe and identity
theorem rcc2f9f19e0cd3bd5fd4c1128ca734d81920812040a2cd7c7124734bdb8b15b0c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) (foreignAtom : ∃ a, ¬ p3 a) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (¬ (∀ x3 x4, (x3 = x4) → (p1 x3 x4))) ∧ (¬ (∃ x5, (∃ x6, (p2 x6) ∧ (p1 x6 x5))))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8)))) ∧ (∀ x9, (((p2 x9)) → (¬ (∃ x10, (p1 x9 x10)))))) := by
      obtain ⟨a,na⟩ := foreignAtom
      have partialId : ¬ ∀ x y, x = y → p1 x y := fun f => na (_h1 a a (f a a rfl))
      grind

-- Visible works and shared identifiers
theorem r3e9fdd846fcc15f50d973aa085d1a720978388cf27b6d8787ecc90b8dcbf87fe {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x8 x9, ((p1 x1 x8) ∧ (∃ x10, (Walk (fun x2 x3 => (∃ x4, ((p2 x1 x2) ∧ (p3 x2 x4)) ∧ ((p2 x1 x3) ∧ (p3 x3 x4)))) x8 x10) ∧ ((p1 x1 x9) ∧ (Walk (fun x5 x6 => (∃ x7, ((p2 x1 x5) ∧ (p3 x5 x7)) ∧ ((p2 x1 x6) ∧ (p3 x6 x7)))) x9 x10)))) → (x8 = x9)))) ↔
    (∀ x11 x12 x13, (((p0 x11) ∧ (p1 x11 x12) ∧ (p1 x11 x13) ∧ (x12 ≠ x13)) → (¬ (Walk (fun x14 x15 => (∃ x16, ((p2 x11 x14) ∧ (p3 x14 x16)) ∧ ((p2 x11 x15) ∧ (p3 x15 x16)))) x13 x12)))) := by exact common p0 p1 p2 p3

-- Visible works and shared identifiers
theorem r6ae67fc66a7d175eea724fd36243ad6ba92a2280026dab93e1d838ab7eeab7f7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p6 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y, p3 x y → p0 x) (_h7 : ∀ x y, p3 x y → p5 y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (∀ x6, ((Walk (fun x3 x4 => ((∃ x5, (p2 x3 x5) ∧ (p2 x4 x5)) ∧ (p1 x1 x4))) x2 x6) ∧ (p3 x1 x6)) → (∀ x7, ((Walk (fun x3 x4 => ((∃ x5, (p2 x3 x5) ∧ (p2 x4 x5)) ∧ (p1 x1 x4))) x2 x7) ∧ (p3 x1 x7)) → x7 = x6)))))) ↔
    (∀ x8 x9 x10, (((p0 x8) ∧ (p3 x8 x9) ∧ (p3 x8 x10) ∧ (x9 ≠ x10)) → (¬ (Walk (fun x11 x12 => (∃ x13, ((p1 x8 x11) ∧ (p2 x11 x13)) ∧ ((p1 x8 x12) ∧ (p2 x12 x13)))) x10 x9)))) := by exact visible p0 p1 p2 p3

-- Zero link counts
theorem r6ed58168afc9c6c7a2d2332e7e51a84c7c0c1a66266f9e648b603cabaf761e1b : ∃ (p0 : (Fin 32) → Prop) (p1 : (Fin 32) → (Fin 32) → Prop),
    ((∀ x y, p1 x y → p0 x) ∧ (∀ x y, p1 x y → p0 y)) ∧
    (∀ x1, (((∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (CountEq (fun x3 => (p1 x1 x3)) 0))) ∧
    ¬ (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by
      refine ⟨files,link,⟨fun _ _ e => e.1, fun _ _ e => e.2⟩,?_,?_⟩
      · rintro x ⟨y,_,e⟩
        exact linksZero x e.2
      · exact fun h => h ⟨0,0,0,by unfold link files; omega⟩

-- Zero link counts
theorem rf358f8cb3ca58d94972ee5db92adf0db001cdef5b47f3892873ea02e43869ea5 : ∃ (p0 : (Fin 32) → Prop) (p1 : (Fin 32) → (Fin 32) → Prop),
    ((∀ x y, p1 x y → p0 x) ∧ (∀ x y, p1 x y → p0 y)) ∧
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (CountEq (fun x3 => (p1 x2 x3)) 0))))) ∧
    ¬ (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by
      refine ⟨files,link,⟨fun _ _ e => e.1, fun _ _ e => e.2⟩,?_,?_⟩
      · intro y _ x e
        exact linksZero x e.2
      · exact fun h => h ⟨0,0,0,by unfold link files; omega⟩

end OpenCertificates
