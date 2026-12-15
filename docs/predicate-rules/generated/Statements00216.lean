import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r2d9b553156bdebda6d6089723ff002ea245c9502fe09b1802910db236b58fa90 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (x2 = x1 ∨ Walk (fun x3 x4 => (p1 x3 x4)) x2 x1))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => (p1 x6 x7)) x5 x8)))) := by grind [→ endpoints]

theorem r2dc2aad3387387f8e788805af54fe53c721b6400caab61167fe527e929579308 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    ((∀ x3, (∃ x4, (p0 x4) ∧ (Walk (fun x1 x2 => (p1 x1 x2)) x4 x3)) → (p2 x3)) ∧ (∀ x7, (∃ x8, (p0 x8) ∧ (Walk (fun x5 x6 => (p1 x6 x5)) x8 x7)) → (p3 x7))) ↔
    (∀ x9 x10, (p1 x9 x10) → ((p3 x9) ∧ (p2 x10))) := by grind [→ endpoints, ← Walk.edge]

theorem r2dd37be4dd576ebb553cd4e8bc23c31d0e557736cf5df6b458bee2b00b37cfe9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, (((p1 x2) ∧ (p1 x3)) ∧ (p2 x3 x1 x2))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p2 x6 x4 x5)) ∧ (p1 x5)) ↔ (p0 x4)) := by grind

theorem r2f3e5440fd54058ce54246cfb090df14d6181a7a0ba5adff085c3e80af55e71e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (∀ x3, (p1 x2 x3) ↔ (((∃ x4, (p2 x2 x4) ∧ (p2 x4 x3)) ∧ ¬ (p2 x2 x3)) ∧ ¬ (x3 = x2)))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem r2fdbc85980c132972d82952bb150f63012e0a27298b548b02b1e295843a02487 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x1 x2) ↔ (p1 x2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r2fdf1b29dc30f93f48fe55cd125c7f39e61823f21b9173960212f3788dbb6ad0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (p0 x1) → (∃ x2, (p1 x2) ∧ (p2 x2 x1))) ∧ (¬ (∃ x3, (∃ x4, ((p1 x4) ∧ ¬ (p3 x4)) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem r2ff0b750ec02ad09fba6c7e8cf34223c6b7edfd4aa0afcc0e79bc94343c84f1f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) ↔ ((¬ (x2 = x1)) ∧ (¬ (p2 x2 x1)) ∧ (∃ x3, (((p0 x3)) ∧ ((p2 x2 x3) ∧ (p2 x3 x1)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r3013b380fcdf2a113ff420649acb873841372659ec7ce82982a2dd49ee02c270 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3 x2)) → ((x3 = x1) → (∀ x4, (p2 x1 x4) → (p1 x4))))) ↔
    (∀ x5, (((∃ x6, (p2 x5 x6) ∧ (p1 x6))) → (∀ x7, (p2 x5 x7) → (p1 x7)))) := by grind

theorem r30567bdb051ad8bc69d048afeda52c11b4477bd3e76ee7a25ab344bcfa9176fa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, (((x3 = x2) ∧ (p0 x4)) ∧ (p2 x1 x3 x4)) → (∀ x5 x6, (((x5 = x2) ∧ (p0 x6)) ∧ (p2 x1 x5 x6)) → ((x3 = x5) ∧ (x4 = x6)))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x8)) → (∀ x9, (p2 x7 x8 x9) → (∀ x10, (p2 x7 x8 x10) → x10 = x9)))) := by grind

theorem r305d5a0f3df3092eeec01e5e48afaebe68fddfe79eb47dc041e87e3344d26069 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (¬ (∃ x6 x7, ((Walk (fun x4 x5 => (p1 x4 x5)) x6 x7) ∧ (x6 = x7))))) ↔
    (∀ x8, (((p0 x8)) → (¬ (Walk (fun x9 x10 => (p1 x9 x10)) x8 x8)))) := by grind [→ endpoints]

theorem r30b285bf2ae578192d73454514c642e601c5b6d716a1a444f6a4ee33b231733a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ (x1 = x2)) ∧ (∃ x3, (((p0 x3)) ∧ ((p2 x3 x2) ∧ (p2 x1 x3) ∧ (¬ (p2 x1 x2))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r3134dcbbfb18dc4c6110bee7bff8bede601fe6487331fa6261149c16f136b3fb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∃ x3, (((p0 x3)) ∧ (((p1 x1 x3) ∧ (p1 x3 x2) ∧ (¬ (p1 x1 x2)) ∧ (¬ (x1 = x3)) ∧ (¬ (x3 = x2))) ↔ ((p2 x1 x2) ∧ (¬ (x1 = x2)))))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((p2 x4 x5) ↔ (∃ x6, (((p0 x6)) ∧ ((p1 x4 x6) ∧ (p1 x6 x5) ∧ (¬ (p1 x4 x5)) ∧ (¬ (x4 = x5))))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p2 x7 x8) ↔ (((∃ x9, (p1 x7 x9) ∧ (p1 x9 x8)) ∧ ¬ (p1 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem r31549be17984933bec4d9c67abcd2bd2ea3cf1e683dedd5e8daca754b617ed3b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (¬ (∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) ↔ False)) ↔
    (∃ x3, (∃ x4, (p0 x4) ∧ (p1 x4 x3))) := by grind

theorem r3168ad7966992e4a5d19f9e3bbe621465b58ebd6989348a7204885d804dc19d7 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, (p0 x1 x2) ↔ ((p0 x1 x2) ∨ (p0 x2 x1))) ↔
    (∀ x3 x4, (p0 x3 x4) ↔ (p0 x4 x3)) := by grind

theorem r31be48c95533a7f2a1407298ef98381cd7d58e563d4b251a1f277dbbee8299a6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) ↔ ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ ¬ ((p2 x1 x2) ∨ (x2 = x1)))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((∃ x6, (((p0 x6)) ∧ ((p2 x4 x6) ∧ (p2 x6 x5) ∧ (¬ (p2 x4 x5)) ∧ (¬ (x4 = x5))))) ↔ (p1 x4 x5))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p1 x7 x8) ↔ (((∃ x9, (p2 x7 x9) ∧ (p2 x9 x8)) ∧ ¬ (p2 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem r31c20670149ab1f915349c13e39190c89d674878cc9364079b374422c20ee4e1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) ↔ (¬ (x1 = x2))))))) ↔
    (∀ x3, (((p0 x3)) → (∀ x4, (p2 x4 x3) ↔ ((p1 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem r31dd4bf9027a2a6fe0e3e1dcdaec07349419711bf2a136a8f39adfff45284039 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p4 x → (p0 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2) ∧ (p2 x2)) → (∃ x3, (p3 x1 x3) ∧ (p4 x3))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p4 x5)))) → (¬ (∃ x6, ((p1 x4 x6) ∧ (p2 x6))))))) := by simp <;> grind

theorem r32154d5016f67924b1ffee22dbb934d90aa9abf4aa7f5b965a242965e24f71cd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem r3235716d0bf0a170b486c31b07ee875e5fb0e02f49560abfefb9223efcf9c6fe {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p3 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → ((∃ x3, (p1 x1 x2 x3)) → (∃ x4 : Nat, x4 ≤ x1 ∧ ((∃ x5, (p1 x4 x2 x5)) ∧ (∀ x6, (p1 x4 x2 x6) → (p2 x6)))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8 : Nat, 0 ≤ x8 → ((∃ x9, (p1 x8 x7 x9)) → (∃ x10 : Nat, x10 ≤ x8 ∧ (∃ x11, ((p1 x10 x7 x11) ∧ (p2 x11)))))))) := by simp <;> grind

theorem r32569ea08377ac59bd00af5e544ec5c5f1de12fbcfd64c693d65a215237c0f88 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p0 x)) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (∃ x3, ((x3 = x1) ∧ (∃ x4, (p2 x3 x4) ∧ (p3 x4))))) → (¬ (p4 x1 x2))))) ↔
    (∀ x5, (((p0 x5)) → ((¬ (∃ x6, ((p2 x5 x6) ∧ (p3 x6)))) → (¬ (∃ x7, ((p4 x5 x7) ∧ (p1 x7))))))) := by grind

theorem r3282f4422a64e76a67a1b410c8b9afee2ba8b28ae610962229a9691616bfe5f1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∧ (∃ x2, (p2 x1 x2))) ∨ ((p3 x1) ∧ (¬ (∃ x3, (p2 x1 x3))))))) ↔
    ((∀ x4, (((p1 x4)) → (∃ x5, (p2 x4 x5)))) ∧ (∀ x6, (((p3 x6)) → (¬ (∃ x7, (p2 x6 x7)))))) := by grind

theorem r3288a04ae1842bb6fe5f681e42b975fcc5a5ed03ac94dfc6f029c34bf22bfe20 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p5 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x y, p2 x y → p3 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p3 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2 x3, ((p1 x1 x2) ∧ (p2 x2 x3)) → (p3 x2) ∧ (p4 x3)) ∧ (∀ x3, (p4 x3) → (∃ x4, ((p3 x4) ∧ ((p1 x1 x4) ∧ (p2 x4 x3)))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p4 x6)) → (∃ x7, ((p1 x5 x7) ∧ (p2 x7 x6))))) := by grind

theorem r32a91a1489ee32197b80644887f12212dcce4796bf5fee5f4eeaeff07d46a2db {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((p1 x2) ∧ (x2 = x1)) ∧ (∀ x3, ((p1 x3) ∧ (x3 = x1)) → x3 = x2)) → (∃ x4, (((p2 x4)) ∧ (p3 x1 x4)))))) ↔
    (∀ x5, (((p1 x5)) → (∃ x6, ((p3 x5 x6) ∧ (p2 x6))))) := by simp <;> grind

theorem r32b19c059a353195d41369f7e0bf7b328d89d1b24273a74560d220d578fe7a7d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p1 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p5 x) (_h10 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) → (p3 x1 x2)) ∨ (∀ x3, (p3 x1 x3) → (p4 x3))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) → ((p4 x5) ∨ (x5 = x4))))) := by grind

theorem r32c725b8a3cec653b873e6ca663d4c2464719d2bcfe13f4e4145df6ee6208b24 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p4 x y → p3 x) (_h3 : ∀ x y, p4 x y → p0 y) (_h4 : ∀ x y, p5 x y → p1 x) (_h5 : ∀ x y, p5 x y → p3 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p3 x3)) ∧ ((p4 x3 x1) ∧ (p5 x2 x3))))))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r32c7c293834769952cad6d28606b2cbd09b66d7e2025916358189037f362b818 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x3)) → (p3 x1)))) ↔
    (∀ x4 x5, (p2 x4 x5) → ((p3 x4) ∧ (p1 x5))) := by grind

theorem r32ebc3ff3992d85d910b914d02e84b83bfbde81f6ee342c5c79b492341ba14b1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((p2 x3 x1) ∧ (p3 x1) ∧ (p2 x3 x2)) → (p3 x2)))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r337a8141667d0db1df67e403c241fd59089dd19efded8892f6043201a323c5aa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p2 x4 x3) ∧ (∀ x5, (p2 x5 x3) → x5 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r34364bbf6665768e599bea16df7e197fbbeb463881d9872297edc0dfac4352e1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((p2 x1 x3) ∧ (p2 x2 x3) ∧ (p2 x1 x4) ∧ (¬ (x1 = x2)) ∧ (¬ (x3 = x4))) → (¬ (p2 x2 x4))))))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem r34aaa5a479212e2b3f175f05ef79266249f4213f71facd718e6272579de7578c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∃ x5, (p1 x5) ∧ (Walk (fun x2 x3 => (((p0 x2) ∧ (p0 x3)) ∧ (∃ x4, (((p2 x4)) ∧ (p3 x2 x4 x3))))) x5 x1)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p2 x10)) ∧ (p3 x8 x10 x9))))) x7 x6))))) := by grind [→ endpoints]

theorem r34d20b11adeb8b1ab04f7d4c2d13d24a6ed8cc9dcbd6a14a25ce113494d62426 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1 x2) ∧ (p2 x2)) → (∃ x3, ((p3 x1 x3) ∧ (p4 x3)))))) ↔
    (∀ x4 x5, (((p2 x4) ∧ (p1 x5 x4)) → (∃ x6, ((p3 x5 x6) ∧ (p4 x6))))) := by grind

theorem r34ffbf3141fbfc1d797c9f745093f8473101430670164063966fe0a238cc4559 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (¬ (p3 x2))) → (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r3525de7e70dd1275a41be7163391bd60c8b5e856ee47d2345c5236391396cfe6 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p5 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, ((p0 x1 x2) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → ((∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)) ∧ ((p1 x2) ∧ ¬ (p2 x2)))) ↔
    (∀ x4, (((p5 x4)) → (∀ x5, ((p0 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r3552ff7a3de0339bd5c9c41e9e2d815e46b4e2fd8a4e941426a1d64e74c8e766 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x y, p5 x y → p2 x) (_h5 : ∀ x y, p5 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x1 x3 x2) → (∃ x4, (((p4 x4)) ∧ (p5 x4 x1)))))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p3 x5 x6 x7)) → (∃ x8, ((p4 x8) ∧ (p5 x8 x5)))))) := by grind

theorem r355488b791c55728f98118c00b666159102b2b21e4cf7e0e0c09cc9a406cf64b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p5 y) (_h3 : ∀ x y z, p4 x y z → p5 x) (_h4 : ∀ x y z, p4 x y z → p1 y) (_h5 : ∀ x y z, p4 x y z → p2 z) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p5 x) (_h8 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, (((p1 x2) ∧ (p2 x3)) ∧ (∃ x4 x5, (∃ x6, (p3 x1 x6) ∧ (p4 x6 x4 x5))))))) ↔
    (∀ x7, (((p0 x7)) → (∃ x8 x9, (∃ x10, (p3 x7 x10) ∧ (p4 x10 x8 x9))))) := by grind

theorem r35c2c73f1bd9cb8889d4d047168d721289036178fdcc139a858b674ba1f23ec0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ ((¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)) ∧ (p2 x3 x2) ∧ (p2 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r35db5ecfa1171f5ca35ab7f4c266236124bebba4d7bdf9233eef1604acc41e91 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, ((True) → (∀ x2, (((p0 x2)) → ((p1 x1 x2) → (p2 x1)))))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem r3602222d3c848ddb83173e8af51dc66c897ec20f56dd37967365c75ef7ca17da {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (x2 = x1 ∨ Walk (fun x3 x4 => ((p1 x3 x4) ∨ (p1 x4 x3))) x2 x1))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x5 x8)))) := by grind [→ endpoints]

theorem r369cf099d3bf37e584bcb6658142637a48af841b35c9259a4c0e454c7b1c42b2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → ((∃ x5, (((p0 x5)) ∧ ((p2 x5 x3) ∧ (p2 x5 x4)))) → (x3 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x6 x7) ∧ (∀ x8, (p2 x6 x8) → x8 = x7)))) := by grind

theorem r36a72b03f34ea381cb5e22352d32ee82582d9f12ac5b06c7967755d770afcd63 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (((p0 x1) ∧ ¬ (p1 x1)) ∧ (∃ x2, (p2 x1 x2) ∧ (p3 x2))))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (((p0 x4)) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r36d6fdffa5a4be2dbb3690bd7c65ebfe51a1c48c10f2a44c7d217de65cc67834 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p1 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p0 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → ((∀ x3, (p3 x2 x3) ↔ (x3 = x1)) ∨ (∀ x4, (p3 x2 x4) → (p4 x4)))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p2 x5 x7) ∧ (p3 x7 x6)) → ((p4 x6) ∨ (x6 = x5))))) := by grind

theorem r36fedb04aaf51cc6848b4ad063a9d505893543dce2fe4b925f07b4b16ec2223d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x1 x2) ∧ (p0 x2)) ↔ (p0 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4))) := by simp <;> grind

theorem r374fc4e7911818273c2409dbd6cba3c5fc88342e61e4e487e34142c528d33120 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((p1 x1 x2) → (¬ (∃ x4, (((p0 x4)) ∧ (p1 x2 x4))))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r3794c3aed5b6f3bd3e7138101b28e96e9362ce3a65157903cf6843526bac813c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p1 x2 x3)) → (∀ x4, (p2 x3 x4) → ((x4 = x2) ∨ (p3 x4)))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by simp <;> grind

theorem r37d7fb3f279723783c392f2dee0eabe0ba1c40e37c38daea8ae3c213b78465d8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p3 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((∃ x3, (p1 x1 x3) ∧ (p2 x3 x2)) ∧ (p3 x2)) ↔ (p3 x2)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p3 x5)) → (∃ x6, ((p1 x4 x6) ∧ (p2 x6 x5))))) := by grind

theorem r37fdb98a3c26146e3f448303a7ca6e902a16a654fc69bd9cc398f399746be1e0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∃ x1, (((p0 x1)) ∧ (∃ x2 x3, (((p1 x2) ∧ (p2 x3)) ∧ (p3 x2 x3))))) ↔
    (∃ x4, (∃ x5, (p1 x5) ∧ (p3 x5 x4))) := by grind

theorem r38259bb631798d765f87c5707cfb4efa66b6ab03d88556fc83efcecf12726d4b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((p0 x1) ∧ (p1 x1)) ↔ ((p1 x1) ∧ ¬ ((p2 x1) ∧ (p1 x1)))) ↔
    (∀ x2, (p1 x2) ↔ ((p0 x2) ∨ (p2 x2))) := by grind

theorem r384faa7bf2fec98be05fbd35c8c8e1ba12d9f7172e395d1c646556f790d6b912 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → ((∃ x2, ((p0 x1 x2) ∧ ¬ (p1 x1 x2))) → (∀ x3, ((p0 x1 x3) ∧ ¬ (p1 x1 x3)) → (p1 (x1 + 1) x3)))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, ((p0 x4 x5) ∧ ¬ (p1 x4 x5)) → (p1 (x4 + 1) x5))) := by grind

theorem r388cb8e920dc68ad7e02193bac259c33c7609ace417481d7b9ae01f58ea57da0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p1 x2 x1) ↔ False) ↔ (p2 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((p2 x3) ↔ (¬ (∃ x4, (p1 x4 x3)))))) := by grind

theorem r38b7ef0a74c9705359da730077683c3fa4b6f9d9278c777fe6d6d8589bd0e252 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((¬ (p1 x1 x1)) ∧ (¬ (p1 x1 x1))))) ↔
    (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2)))) := by grind

theorem r390f387bd18265a9ca92b399b1ed119b0ff07f5d68509c4a8b97e6909cbcba28 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((∃ x5, (p2 x5) ∧ (p1 x5 x4)) ∧ (x4 = x3)))))) ↔
    ((∀ x6, (((p3 x6)) → (∃ x7, (p1 x7 x6)))) ∧ (∀ x8, (((p3 x8)) → (∀ x9, (p1 x9 x8) → (p2 x9))))) := by grind

theorem r394ef2122b3126e4496255621b742dac3adca40ea1a8737cad68b9c390b3a5aa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3, (p2 x3 x1) → (p3 x3)))) ↔
    (∀ x4 x5, (p2 x4 x5) → ((p3 x4) ∧ (p0 x5))) := by grind

theorem r39c6265c97dd12e0e117949e9d9fcac6226a58dc681ce9c65a05587e323a4d70 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (p2 x1)) → (¬ (p3 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p0 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p3 x8 x7) → (p2 x8))))) := by grind

theorem r3a0e95894a2116b248c8c863d8785a7af940dcd5d1d29f0da14c3280d22adc62 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p4 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p4 x → (p1 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (p3 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p3 x4))) → (p3 x3)))) := by grind

theorem r3a3f77ee201234c851b4c7692287b53d476235f9cc2a089f30d19981ebe662e1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p3 y) (_h5 : ∀ x, p4 x → (p0 x ∨ p5 x)) (_h6 : ∀ x, p5 x → (p4 x)) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (p2 x1 x2)))) ∧ (∀ x3, (((p3 x3)) → (∀ x4, (p1 x4 x3) → (p2 x4 x3))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) → (p2 x5 x6)))) := by grind

theorem r3a4ffb755537fcd88f742a9c968d646f6afa20796a1be9e40725edb8b6bbfda4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2 x1) ∧ (∀ x3, (p1 x3 x1) → x3 = x2)))) ∧ ((∀ x4 x5, (p1 x4 x5) → (p2 x4) ∧ (p0 x5)) ∧ (∀ x5, (p0 x5) → (∃ x6, ((p2 x6) ∧ (p1 x6 x5)) ∧ (∀ x7, ((p2 x7) ∧ (p1 x7 x5)) → x7 = x6))))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (p1 x9 x8) ∧ (∀ x10, (p1 x10 x8) → x10 = x9)))) := by grind

theorem r3a612e7bb165fbc8958a5878c68b260aff2d435a8227282fc3672e62d1d98119 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (∃ x3, ((x3 = x2) ∧ (p2 x3)))) → (¬ (p3 x2 x1))))) ↔
    (∀ x4 x5, (p3 x4 x5) → ((p2 x4) ∧ (p0 x5))) := by grind

theorem r3a9dc0b0dc13d83f07fd1acb6a6182095e75c0a7d878bb2f8cbf7530e4a8e48f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → (((p2 x2) ∧ (p2 x3) ∧ (p3 x2 x1) ∧ (p3 x3 x1)) → (x2 = x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x5) ∧ (p3 x5 x4)) → (∀ x6, ((p2 x6) ∧ (p3 x6 x4)) → x6 = x5)))) := by grind

theorem r3b812aac5a0513064006527e172bfed0dec98d757f753dafe78f7d3afd62d5dc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p7 y) (_h3 : ∀ x y, p3 x y → p7 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p4 x → (p1 x)) (_h6 : ∀ x, p5 x → (p6 x)) (_h7 : ∀ x, p6 x → (p5 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p1 x → ¬ p6 x) (_h10 : ∀ x, p1 x → ¬ p7 x) (_h11 : ∀ x, p5 x → ¬ p8 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)) → (¬ (p4 x2))))))) ↔
    (∀ x4, ((((p5 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r3b9f29a02d25c8091c35c89ea09e2922b28b7f54a3ec1dc0f8285a973dc12d61 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((¬ (x1 = x2)) ∧ (p2 x1 x3) ∧ (p2 x2 x3)) → (((p3 x1 x4) → (¬ (p2 x2 x4))) ∧ ((p3 x2 x4) → (¬ (p2 x1 x4))))))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (∃ x6, (((∃ x7, (p2 x5 x7) ∧ (p2 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p2 x5 x8) ∧ (p3 x6 x8))))))) := by grind

theorem r3bd4b58921e99fcf7f1590b58111c4d571daa8aff5eebe2ce76797904b34957a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem r3c06cbbfd410395b53a06bf32eb26320df84ebb0394aaec937e7a862b05b0d8d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) → (∃ x3, (p2 x3) ∧ (p3 x3 x1))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p2 x5))))) := by simp <;> grind

theorem r3c271625f704c3fc277a236ef93bd757f8a02688556a711004656d6228957995 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)) ∧ (∀ x3, (((p1 x3)) ∧ (p2 x3 x1)) → x3 = x2)))) ∧ (∀ x4 x5 x6, (((p1 x4) ∧ (p1 x5) ∧ (p0 x6)) → (((p2 x4 x6) ∧ (p2 x5 x6)) → (x4 = x5))))) ↔
    (∀ x7, (((p0 x7)) → (∃ x8, (p2 x8 x7) ∧ (∀ x9, (p2 x9 x7) → x9 = x8)))) := by grind

theorem r3c293e0fe05eab56dc32767fd3b776b1d0d3d291b3c2d6aa40879a01bb2d3433 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ ((p2 x1 x2) ∧ (p3 x2)))) → (∀ x3, (p2 x1 x3) → (p3 x3))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r3c48ba59d7bb4799254d35358e7fdce73e41ea1491d41b29bbcc1189a8fa5523 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p7 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p4 x → (p6 x)) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p7 y) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p6 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((p3 x1 x2) ∧ (p4 x1)) → (¬ (p5 x2 x3))))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p4 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p5 x6 x5)) ∧ (p2 x5)))))) := by grind

theorem r3c4c8cae293c0e98c23daefa1cd05c2f18ae03fc0bb4a60f0d078f5222c043b5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4 x5, (((p1 x4) ∧ (p1 x5)) → (((p2 x4 x3) ∧ (p2 x5 x3)) → (x4 = x5))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r3c952bb042c495fa52ebca66ebc64acc0cd8f86a36bc1c9f3cd80ec25f3f8886 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x2 x1) ↔ ((∃ x3, (p2 x2 x3) ∧ (p2 x3 x1)) ∧ ¬ (p2 x2 x1))))) ∧ (¬ (∃ x4 x5, ((p1 x4 x5) ∧ (x4 = x5))))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, (p1 x6 x7) ↔ (((∃ x8, (p2 x6 x8) ∧ (p2 x8 x7)) ∧ ¬ (p2 x6 x7)) ∧ ¬ (x7 = x6))))) := by grind

theorem r3d4242ae15b3c38579b44096759cc0b608132e45290c898d88b4eea42e4a7180 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p6 y) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((p2 x2) → ((∃ x3, (((p3 x1 x3)) ∧ (p4 x3 x2))) ∨ (∃ x4, (((p5 x1 x4)) ∧ (p4 x4 x2))))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p1 x5 x6) ∧ (p2 x6))) → (∃ x7, ((p3 x5 x7) ∨ (p5 x5 x7)) ∧ (p4 x7 x6)))) := by grind

theorem r3d4de780d49f2b43ee97099d118d7059ffed44afa667b56bdbbc867d02dbadda {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (¬ ((p1 x1 x2) ∧ (p1 x2 x3))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r3d6af58ce6e3ca9241048ed7247dbf6b6034cb2162ae3bfb3bced006de02db9d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (p2 x2 x1)))))) ∧ (∀ x3, ((((p1 x3) ∧ ¬ (p0 x3))) → (∃ x4, (p1 x4) ∧ (p2 x4 x3))))) ↔
    (∀ x5, (((p1 x5)) → ((p0 x5) ↔ (¬ (∃ x6, (p2 x6 x5)))))) := by grind

theorem r3e0c2a164319fbeacf2ea5115c743f32a2c739c3d6a7abf8f05dbecf7915275b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (∃ x3, (p2 x3) ∧ (p3 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p2 x5))))) := by grind

theorem r3e3909816004aed3af811508b6524e2d2bf85708bd495caa2e4f40332187edc0 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((0 < x1 ∧ (p1 (x1 - 1) x2)) → (∀ x3, (p0 x1 x3) ↔ ((p0 x1 x3) ∧ ¬ (x3 = x2))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (¬ (∃ x5, ((p1 x4 x5) ∧ (p0 (x4 + 1) x5))))) := by grind

end Certified
