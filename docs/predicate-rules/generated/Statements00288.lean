import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r3e4547a579b453ba6774b7fc47567eac751f7a5feea351f326ecdf015a72356e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x y, p4 x y → p0 x) (_h8 : ∀ x y, p4 x y → p6 y) (_h9 : ∀ x, p0 x → ∃ y, p4 x y) (_h10 : ∀ x, p5 x → (p1 x ∨ p7 x)) (_h11 : ∀ x, p7 x → (p5 x)) (_h12 : ∀ x, p0 x → ¬ p5 x) (_h13 : ∀ x, p0 x → ¬ p6 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((¬ (x1 = x2)) ∧ (∀ x4, ((x4 = x1) ∨ (x4 = x2)) → (p2 x3 x4)) ∧ (∀ x5, (p3 x1 x5) ↔ (p3 x2 x5))) → (¬ (∃ x6, ((p4 x1 x6) ∧ (p4 x2 x6))))))))) ↔
    (∀ x7 x8 x9, (((p1 x7) ∧ (p2 x7 x8) ∧ (p2 x7 x9) ∧ (x8 ≠ x9)) → ((∀ x10, (p3 x8 x10) ↔ (p3 x9 x10)) → (¬ (∃ x11, ((p4 x8 x11) ∧ (p4 x9 x11))))))) := by simp <;> grind

theorem r3f0469ac1a909d45528014072960555cc7646720b2bd172687941f886680d814 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (∀ x3, (p1 x1 x2 x3) ↔ (p1 (x1 + 1) x2 x3))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5 x6, (p1 (x4 + 1) x5 x6) ↔ (p1 x4 x5 x6))) := by grind

theorem r3f072ade124c28460b35aa3a6f8945fd4daacf4fc30526b199f03322b3b9f428 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∧ (¬ (p2 x1))) ∨ ((p2 x1) ∧ (¬ (p1 x1))) ∨ (¬ ((p1 x1) ∨ (p2 x1)))))) ↔
    (¬ (∃ x2, ((p1 x2) ∧ (p2 x2)))) := by grind

theorem r3f142658a29c50989eea490fd8989b829b92047b16959dff45a7623b6c7f3e95 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((∃ x3, (p1 x3 x1) ∧ (p1 x3 x2))) → (p0 x2))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p0 x5))) → (∀ x6, (p1 x4 x6) → (p0 x6)))) := by grind

theorem r3f19fa8f6ffbd6da3dde0e8a44ec3e7d17993214f92aab759bb2ec47daab4dfb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1, (((p0 x1)) ∧ (¬ (∀ x2, (p0 x2) → (p1 x1 x2)))))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4))) := by grind

theorem r3f4f0324180c7160ffff943925e96c765fa602241dcaebee828e4a75222b8c80 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p1 x1 x2) ↔ ((p1 x1 x2) ∧ ¬ (p2 x2))) ∨ (¬ (∃ x3, ((p1 x1 x3) ∧ ¬ (p2 x3))))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r3f9d0caa6b373cb3ede4a6937d57612eb9cfd21c1d3b43fa76a588be2519455a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2 x1) ∧ (p1 x3 x1)) → ((¬ (x2 = x3)) → (∀ x4, (((p0 x4)) → ((p1 x2 x4) → (¬ (p2 x3 x4)))))))) ↔
    (∀ x5, (((p3 x5)) → (¬ (∃ x6, (((∃ x7, (p1 x5 x7) ∧ (p1 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p1 x5 x8) ∧ (p2 x6 x8))))))) := by grind

theorem r3fda20da12a16edb3d432a6daa7b36fea2c1c811ac457fee6c7e19e8c5e365df {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) ↔ (p0 x2)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p0 x4) ∧ (x3 ≠ x4)) → (p1 x3 x4))) ∧ (∀ x5 x6, (((p0 x5) ∧ (p0 x6)) → (p1 x5 x6)))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ ((p0 x7) ∧ (p0 x8))) := by grind

theorem r40482185b19b3a220aa4597a862a0bb96661d9ce0a0bee60d01c2783a817e73a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x3) ∧ (p3 x3 x1 x2)) → (p4 x1)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem r4069fdf1954af86a4e30637a5995ca31910090aeb1858c1fa7519dfb285b8c7f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, ((True) ∧ (p1 x2 x1)))))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem r409dd69a4aaf18062058ec9155a6e391b0019f327437f79b62995356fd5306fa {U : Type} (p0 : U → U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x y, p1 x y → p2 x) (_h3 : ∀ x y, p1 x y → p3 y) (_h4 : ∀ x, p2 x → (p4 x)) (_h5 : ∀ x, p4 x → (p2 x ∨ p5 x)) (_h6 : ∀ x, p5 x → (p4 x)) (_h7 : ∀ x, p2 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (p0 x1 x2) ↔ ((p0 x1 x2) ∧ (p1 x1 x2))) ↔
    (∀ x3, (((p2 x3)) → (∀ x4, (p0 x3 x4) → (p1 x3 x4)))) := by grind

theorem r40eb686cac6c429de8f6a992574f2c47315d705fe09d334cd61e67803cb6ecf7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (∀ x3, (((p0 x3)) → (¬ (p1 x2 x3))))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r4166f7d3f985c36ceac13f2e54105c9d46788c70a8a2e093d9267227d6096db1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ (p2 x1 x2))) → (p3 x1)))) ↔
    (∀ x3 x4, (p2 x3 x4) → ((p3 x3) ∧ (p1 x4))) := by grind

theorem r42087913031fe92f84b800ab7dc863d5f008cb8573a73514b2351e9fdee89d09 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → ((¬ (p1 x1)) → (p2 x1))))) ↔
    (∀ x3, (p0 x3) ↔ ((p2 x3) ∨ (p1 x3))) := by simp <;> grind

theorem r42133264a535f273ab6464df26361e493617a6b4d44a78d2639d2193d549bd8c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ ((p2 x1 x2) ∧ (p3 x2)))) → (∀ x3, (((p1 x3)) → ((p2 x1 x3) → (p3 x3))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r421df38ebcfc7d6bdc6209b7b71dfe5e4a7316acc765405f2ddd3a3f53f87466 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∃ x, p0 x) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x1 x2) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p0 x4)) ∧ (p2 x4 x3)) ∧ (∀ x5, (((p0 x5)) ∧ (p2 x5 x3)) → x5 = x4))))))))) ↔
    ((∀ x6 x7, (p2 x6 x7) → (p0 x6) ∧ (p1 x7)) ∧ (∀ x7, (p1 x7) → (∃ x8, ((p0 x8) ∧ (p2 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p2 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p1 x10) ∧ (p2 x6 x10))))) := by grind

theorem r42216f53c0f93c677d7f9f026c7089a52ab8fc09478e14693edf245a7253175b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ ((p2 x2) ∧ ¬ (x2 = x1))))) ↔
    (∀ x3, (((p2 x3)) → (∀ x4, (p1 x4 x3) ↔ ((p0 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem r427241ba889257230f87bd0b922d222b665d0e6cd713c1ed8ea1930bef831d78 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2 x3, (((p0 x2) ∧ (p0 x3)) → ((p1 x2 x3) ↔ ((¬ (p2 x2 x3)) ∧ (∃ x4, (p2 x2 x4) ∧ (p2 x4 x3)) ∧ (¬ (x2 = x3))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem r4282b209d084c74d3bd27a5170b7915a2ab70f3a8e890d22d14aaa7a8e9036ed {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p5 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p1 y) (_h6 : ∀ x, p6 x → ∃ y, p3 x y) (_h7 : ∀ x y z, p3 x y → p3 x z → y = z) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p7 y) (_h10 : ∀ x, p6 x → ∃ y, p4 x y) (_h11 : ∀ x, p5 x → (p1 x)) (_h12 : ∀ x, p0 x → ¬ p5 x) (_h13 : ∀ x, p1 x → ¬ p6 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, ((((p2 x1 x3) ∧ (p3 x3 x2)) ∧ ((p2 x1 x4) ∧ (p3 x4 x2)) ∧ (x3 ≠ x4)) → (¬ (∃ x5, ((p4 x3 x5) ∧ (p4 x4 x5)))))))) ↔
    (∀ x6 x7 x8, (((p0 x6) ∧ (p2 x6 x7) ∧ (p2 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p3 x7 x9) ↔ (p3 x8 x9)) → (¬ (∃ x10, ((p4 x7 x10) ∧ (p4 x8 x10))))))) := by grind

theorem r43181ee52f5faa64576645240ebd9854acce5db2e5f24715108c106670d54487 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) ∧ (p1 x2 x1)))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)))) := by grind

theorem r431d9ade7f43e3656ffd1cc3de374520b0c5a28fb36ee912e9fb1f6164e59c9c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (p0 x1) ↔ ((p0 x1) ∧ (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ↔
    ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by grind

theorem r433f41688145652c320ffdd9270bcd928d062577a8dd201370da3119710d5ca0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, ((p0 x1) ∧ (∃ x2, (p1 x2) ∧ (p2 x2 x1))) ↔ (p0 x1)) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, ((p1 x4) ∧ (p2 x4 x3))))) := by grind

theorem r438120293edabceb9577e4df0c455179575e5a28ce7aee5a7d53b59026cae144 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    ((∀ x3, (∃ x4, (p0 x4) ∧ (Walk (fun x1 x2 => (p1 x2 x1)) x4 x3)) → (p2 x3)) ∧ (∀ x7, (∃ x8, (p0 x8) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x8 x7)) → (p3 x7))) ↔
    (∀ x9 x10, (p1 x9 x10) → ((p2 x9) ∧ (p3 x10))) := by grind [→ endpoints, ← Walk.edge]

theorem r4383a223716f7575d2f29f3ba2490895fc4b1a14508a8b82639880254a366aab {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p1 x2)) ∧ (¬ (∃ x3, (((p2 x3)) ∧ ((p3 x2 x3) ∧ (p4 x3 x1)))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p0 x5)) → (∃ x6, ((p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r43893c8f75de995c1eaf1e64d249c187b64560d18ad1d3227ad7c7dbd67218d8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x2, (p2 x1 x2) → (p1 x2))))) ∧ (∀ x3, (∃ x4, (p1 x4) ∧ (p2 x4 x3)) → (p1 x3))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) → (∀ x6, (p2 x5 x6) → (p1 x6))))) := by grind

theorem r441574192b812061e97addac6e56c9906fc8d10939a6532c3c6e4c8c64da5f89 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 t x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p0 t y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x1 x2) ∧ (p0 x1 x3)) → ((p1 x1 x2 x3) → (∃ x4 : Nat, x1 ≤ x4 ∧ (p2 x4 x2)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((∃ x7, (p1 x5 x6 x7) ∧ (p0 x5 x7))) → (∃ x8 : Nat, x5 ≤ x8 ∧ (p2 x8 x6))))) := by grind

theorem r442cde3f8d422f3fe1240ba952e48b630aade1a27caadbde82ff3b5b0f70961a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (¬ (∃ x3, ((p2 x2 x3) ∧ (p3 x3)))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem r443dfcadb266d3f6e9d6aa407e2ac6fbafde3c6cce94530c82bfd8a80f7e6267 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3 x4, (((p1 x3) ∧ (p2 x4)) ∧ ((p3 x3 x4 x1) ∧ (p3 x3 x4 x2)))) → (x1 = x2)))) ↔
    (∀ x5 x6, (((p2 x5) ∧ (p1 x6)) → (∀ x7, (p3 x6 x5 x7) → (∀ x8, (p3 x6 x5 x8) → x8 = x7)))) := by grind

theorem r4447e214eadbbfb063066b369e776e910c3162f2c9351cbda94be7a24d87fec4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → ((p3 x1) ∨ (∃ x3, (p4 x2 x3) ∧ (p5 x3 x1)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r445f8445c32ed6fbee1c61304cff05bdfd8296b8979e2d1cee4f28f19aa74e07 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((∃ x4, (p3 x2 x1 x4) ∧ (p2 x4)) → (p4 x1)))) ↔
    (∀ x5, (∃ x6, (∃ x7, (p1 x7) ∧ (p3 x7 x5 x6)) ∧ (p2 x6)) → (p4 x5)) := by grind

theorem r447226a74b71170fcf6071ffed38a7083d31aee97ed990321f004d494cddf6d1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p0 x2)) ∧ (p1 x2 x1))) → (¬ (p2 x1))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem r4501b08e0ebda1915a2906dc841b6f784858ab56f6b5882e518f8a330114c549 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (p3 x2)))))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p3 x4) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem r453d419a54a336ae3e3a0ac701eb4683b8fd9aac0b354dc54f4271e00e5a9829 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((∃ x3, ((p2 x2 x3) ∧ (x3 = x1))) ∨ (∃ x4, ((p2 x2 x4) ∧ (p3 x4)))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by grind

theorem r4542e44d1b36b660c919abdffa22fad181484b53c6b717bce96418f339745366 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, ((x2 = x1) ∧ (∃ x4, (p1 x1 x4) ∧ (p1 x4 x3))) → (p1 x2 x3)))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ (Walk (fun x5 x6 => (p1 x5 x6)) x7 x8)) := by rw [transitive_iff]; grind

theorem r455f7296993be444ed6f107fb65c622f3f091c236aff654022288fb01a9798e1 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1, ((True) → (¬ (p0 x1 x1)))) ↔
    (∀ x2, (((p1 x2)) → (¬ (p0 x2 x2)))) := by grind

theorem r458b4a1c9c7d85e3ef24bb5cfed98546f5e05a5b075f6d1754f0c74f461c5cc4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (((p1 x2)) ∧ (x1 = x2)))))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem r45a49231257ebf43710f2d6b5e9680ba817526c5ec885f89b79b7039fd83220a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1 x2, ((x1 = x2) ∧ (p0 x2)) → (∃ x3, (p1 x1 x3) ∧ (p1 x2 x3))) ∧ (¬ (∃ x4 x5, (((x4 = x5) ∧ (p2 x5)) ∧ (∃ x6, (p1 x4 x6) ∧ (p1 x5 x6)))))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8)))) ∧ (∀ x9, (((p2 x9)) → (¬ (∃ x10, (p1 x9 x10)))))) := by simp <;> grind

theorem r4614920d9cd2cae9a58abd6508441f79e12c67ad66e54305271438ad3072746b {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) (_h1 : ∀ t : Nat, ∀ x, p2 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (p0 x1 x2) → ((p1 x1 x2) ∧ ¬ (p2 x1 x2)))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (¬ (∃ x4, ((p0 x3 x4) ∧ (p2 x3 x4))))) := by grind

theorem r467e75c240a62458d130a730be396add48d22004116fa56b47d9e5838c67bc7e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((∀ x3, (p2 x2 x3) ↔ (x3 = x1)) ∨ (∃ x4, ((p2 x2 x4) ∧ (p3 x4)))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by grind

theorem r46a3eb7299ff8d2de928f5183828ce1a51de69ef350d8d1bada23432cd2b51c2 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p2 x) (_h1 : ∀ x y z, p1 x y z → p0 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (∃ x3, True ∧ (p1 x3 x1 x2))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p1 x6 x4 x5)) ∧ (p2 x5)) ↔ (p0 x4)) := by grind

theorem r46c1a5a237198c83d9f0a923af3f19437e84d1849bfc7fe2090c58904b95434a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) ↔ ((∃ x3, (((p0 x3)) ∧ ((p2 x2 x3) ∧ (p2 x3 x1)))) ∧ (¬ (p2 x2 x1)) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r46f374358aeb2d18c5484bccae815b7ca0e7784f34bd575339aab0d10bdca58f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ ¬ ((p1 x1) ∨ (p2 x1))))) ∧ (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) ∧ (∀ x3, (((p0 x3)) → ((p2 x3) ∨ (p1 x3))))) ↔
    (∀ x4, (p0 x4) ↔ ((p2 x4) ∨ (p1 x4))) := by grind

theorem r470ff90b7ff5fc3b01db7f92381783f6b54f3f9ec7d5dbf45032e5346f2784c9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∀ x2, (((p2 x2 x1)) → (∃ x3, (p3 x2 x3) ∧ (p4 x3 x1)))))) ↔
    (∀ x4, (((p5 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p1 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r471b5774bb3ae59ef0f27209e010238a7c5be2c59d598a21bddf21d185ab1c2c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, (x3 = x2))))))) ↔
    (¬ (∃ x4 x5, (p1 x4 x5))) := by grind

theorem r4725f0e7b6cb8a6745cffafebd9c671b96f7747a11a005a12b1235df8cdecebc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p5 y) (_h4 : ∀ x y, p4 x y → p5 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x2 x1) ∧ (p2 x2)) → (∃ x3, (p3 x2 x3) ∧ ((p4 x3 x1) ∧ (p5 x3)))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (p1 x4 x5) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by simp <;> grind

theorem r472d03f8142c139613da57429dde4f5755a98c578cae0a339b03a1d1356d4ca3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (∀ x3, ((((p1 x3) ∧ ¬ (x3 = x2))) → (¬ (p2 x3 x1))))))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4) ∧ (∀ x6, (p2 x6 x4) → x6 = x5)))) := by grind

theorem r47ddaf1497027cc95db27c01614e32b770ea30d072472cdaae0f32614c49fa83 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) :
    (∀ x1, (((p0 x1)) → (∀ x4, ((x1 = x4 ∨ Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) ∧ (p2 x4)) ↔ (p2 x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p2 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p1 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem r47eb1264aabd15b2e62da002a9497821e2555e1c798836da0c9e5c376fdaa927 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x ∨ p3 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p0 y) (_h3 : ∀ x, p2 x → (p0 x)) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (((¬ (∃ x2, (p1 x1 x2))) → (p2 x1)) ∧ ((∃ x3, (p1 x1 x3)) → (p3 x1))))) ↔
    ((∀ x4, (((p3 x4)) → (∃ x5, (p1 x4 x5)))) ∧ (∀ x6, (((p2 x6)) → (¬ (∃ x7, (p1 x6 x7)))))) := by grind

theorem r48171f1ce3907e598bab535db17def9ace157469c87a9b6e3ac0b55b573ecf44 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (((p0 x1) ∧ ¬ (p1 x1)) ∧ (∃ x2, (p2 x1 x2) ∧ (p3 x2))))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p0 x4) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by simp <;> grind

theorem r483d1f921e7f8bbc3d2bc07ee2c812722a3a03213eaa9eb22e8dc09a522444f0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x2 x1) ∧ (p1 x1 x2)) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r492a8528f36251e4dfc9cf9a27605170f15b82a5142f6e3f81968dd69e6f8ca4 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (∀ x3 : Nat, x1 ≤ x3 → (p1 x3 x2)))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (p1 x4 x5) → (p1 (x4 + 1) x5))) := by simp only [Nat.zero_le, true_implies]; exact guardedStep _ _ _h0

theorem r494eef1145da1efe8c9ca0c00c8b9167db66aabed46c7148a6482353f0ddade9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p4 y) (_h3 : ∀ x y z, p2 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (p2 x1 x2 x3) ∧ (p3 x3)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, (p2 x4 x5 x6)))) := by grind

theorem r499d837d1640b80684a93978003da2a7d9f9502da40001b5fbf1018afed88f8e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) :
    ((∀ x1, (p0 x1) → ((p1 x1) ∧ ¬ (p2 x1))) ∧ (∀ x2, (p2 x2) → ((p1 x2) ∧ ¬ (p0 x2))) ∧ (∀ x3, (((p1 x3)) → ((p0 x3) → (¬ (p2 x3)))))) ↔
    (¬ (∃ x4, ((p0 x4) ∧ (p2 x4)))) := by grind

theorem r49e1659517eb32dda71d0100f25f5e337b298cbdaeb6f677f2bd864140c850ab {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p4 x y → p1 x) (_h2 : ∀ x y, p4 x y → p3 y) (_h3 : ∀ x y, p5 x y → p3 x) (_h4 : ∀ x y, p5 x y → p0 y) (_h5 : ∀ x, p3 x → ∃ y, p5 x y) (_h6 : ∀ x y z, p5 x y → p5 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p3 x) (_h9 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2) → (∃ x3, (((p3 x3)) ∧ ((p4 x2 x3) ∧ (p5 x3 x1))))))))) ↔
    (∀ x4 x5, (((p2 x4) ∧ (p0 x5)) → (∃ x6, ((p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r49f238223bf99891f44979c788ec404e6463165230150271baef52693511ede2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x3 x1) ∧ (p2 x3 x2)) → (x1 = x2)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p2 x4 x5) → (∀ x6, (p2 x4 x6) → x6 = x5)))) := by grind

theorem r49f527cce17d287afcba95436fb05a589d5a4ef3a0abe8472ea1863464b93b4b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((∀ x1, (p0 x1) ↔ ((p1 x1) ∧ ¬ (((p1 x1)) ∧ (∃ x2, (p2 x1 x2))))) ∧ (¬ (∃ x3, (∃ x4, (p0 x4) ∧ (p2 x4 x3))))) ↔
    (∀ x5, (((p1 x5)) → ((p0 x5) ↔ (¬ (∃ x6, (p2 x5 x6)))))) := by grind

theorem r49fb5c35948a58a41ca35a7ff3bcc8187fbb9baeb3a9d8de9cc8deb4b8deee62 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (((p0 x1) ∧ ¬ (p1 x1)) ∧ ((p0 x1) ∧ (∃ x2, (p2 x1 x2) ∧ (p3 x2)))))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p0 x4) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by simp <;> grind

theorem r49ff2bf889931289f95475ffe6b75c974652a6bbde749556129ec53634f4977f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((p1 x1) ∨ ((p2 x1) ∧ (¬ (p1 x1)))))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r4a950bae2431c8d983805db1884ce9897ffb3d12fb28794efdc159d1f6d2f122 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3) ∧ (x2 ≠ x3)) → (¬ ((p2 x2 x1) ∧ (p2 x3 x1))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x5) ∧ (p2 x5 x4)) → (∀ x6, ((p1 x6) ∧ (p2 x6 x4)) → x6 = x5)))) := by grind

theorem r4ac7ebedbde14f013136d34698b642c53158afd267a2089bbe7344faf2a41ea2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, ((p1 x1 x3) ∧ (x3 = x2))) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x4 x5, ((p1 x4 x5) ∧ (x4 = x5)))) := by simp <;> grind

theorem r4af213047b42d3464b5bbf27bf52292c5844555920c2aa5d7e25249be56c74d5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (p0 x1) → (∃ x2, (p1 x2 x1) ∧ (p2 x2))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, ((p2 x4) ∧ (p1 x4 x3))))) := by grind

theorem r4b52e48125f3cb771527d8820a691536edd596caf102c3041b8fd366af9fd584 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p3 x → (p2 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2 x3, ((p1 x2 x3) ∧ ((p2 x2) ∧ (x3 = x1)))))) ∧ (∀ x4, (((p2 x4)) → ((∃ x5, (p1 x4 x5)) → (p3 x4))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p1 x9 x8) → (p3 x9))))) := by grind

theorem r4b653ea18fa96a95b9c3a3e75abf276e14432c170c06be90be5200200b10e0c0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (∀ x3, (((p1 x1 x3)) → (¬ (p1 x3 x1)))))) ↔
    (¬ (∃ x4 x5, ((p1 x4 x5) ∧ (p1 x5 x4)))) := by grind

theorem r4b7e1c6c2a5b07fa334002c901013e23695e28273a7ea49213b0f29e4173d296 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4 x5, (((p1 x4) ∧ (p1 x5)) → (((p2 x3 x4) ∧ (p2 x3 x5)) → (x4 = x5))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x6 x7) ∧ (∀ x8, (p2 x6 x8) → x8 = x7)))) := by grind

theorem r4b89d2e816a4924a3b4d0d61f0ae48e0f647d788e3fdc039eeec642270f1e440 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, (p2 x1 x2)))))) ∧ (∀ x3, (((p0 x3)) → ((p3 x3) → (∃ x4, (p2 x3 x4)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p1 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r4b931d9280f7c14e4b385df409de7dc0ebb9510a5bd91f5a21f13fb37a535d93 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) ↔ (((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2))) ∧ ((¬ (p2 x1 x2)) ∧ (¬ (x2 = x1))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r4bcd288b2f9b2e65649ad3e3707953b3ad8e09f0b9d01202b24cd7965b2796b3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (((¬ (p2 x2)) ∧ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))) ∨ (p2 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r4c007a89da38ce5631cfe8858780e0445c9fde08627b51c47a10cee8ef0676ee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ (p1 x1)))) ∧ (∀ x2, (p2 x2) ↔ ((p0 x2) ∨ (p1 x2)))) ↔
    (∀ x3, (p2 x3) ↔ ((p0 x3) ∨ (p1 x3))) := by grind

theorem r4c14f532ce73aaf524ae47929306833cfcbfef66d4c5c2c4c07c439c84058159 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) → (¬ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r4c17f7d3848fdf0063e40116a474f0d0af4ca2006f3475f120aa903d0e265e4e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, ((p0 x1) ∧ (∃ x2, (p1 x1 x2) ∧ (p2 x2))) → (p3 x1)) ∧ (∀ x3, (p2 x3) → (∃ x4, (p0 x4) ∧ (p1 x4 x3)))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p1 x8 x7) → (p3 x8))))) := by simp <;> grind

theorem r4c52a0e692e1e674920b52936eb65d8f67210efee0ac914e6645a3e6a01234df {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (((∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)) ∧ (¬ (p5 x2))) ∨ (p5 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r4cd7649d7899b836111e7ccffbaf1a8dfb1e95167d2e044c3fa5499837e2a9b6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (x1 = x2)))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

end Certified
