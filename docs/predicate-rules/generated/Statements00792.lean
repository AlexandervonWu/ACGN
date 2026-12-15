import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rad65cb226377a376eff8847e7d9f6338c3ff53f2292b6593e52c114f4fc1bb6f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (∀ x3, (p2 x1 x3) → (p3 x3))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem rad6735349fc759d6497b2e013f4d6b856f0cf81a14052a532ca43387238a83ae {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, (x3 = x2))))))) ∧ (¬ (∃ x4, (∃ x5, (p0 x5) ∧ (p1 x5 x4))))) ↔
    (¬ (∃ x6 x7, (p1 x6 x7))) := by grind

theorem rad758030de625d6872217d39ded64e9f4f3e7a13638f132cf7cce13a4e90490e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p1 x → (p7 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p7 y) (_h4 : ∀ x y, p4 x y → p5 x) (_h5 : ∀ x y, p4 x y → p2 y) (_h6 : ∀ x, p5 x → (p6 x)) (_h7 : ∀ x, p6 x → (p5 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p2 x → ¬ p6 x) (_h10 : ∀ x, p2 x → ¬ p7 x) (_h11 : ∀ x, p5 x → ¬ p8 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x3 x2) ∧ (p4 x1 x4)) → (¬ (x3 = x4))))) ↔
    (∀ x5, ((((p5 x5) ∧ (p0 x5))) → (¬ (∃ x6, ((∃ x7, (p4 x5 x7) ∧ (p3 x7 x6)) ∧ (p1 x6)))))) := by grind

theorem rade97a262c32761767228813fd6a2c3214ea42f2623f751765af95442484f1a7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → (∃ x3, (((p0 x3)) ∧ ((p3 x1 x2) → ((p4 x3 x2) ∧ (p5 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rae3790c482e3fbc50a9d4720a2efe9d8e147f030283d5f335c1a8e51ac42c604 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x1 x3)) ∧ (∀ x4, (p3 x3 x4) ↔ (x4 = x2)))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem rae4b2ea9b1fa4973c603dc0b668e0c0deabeee75fa07784e82d9c71b181903fa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((¬ (¬ (∃ x2, ((p1 x2) ∧ (p2 x1 x2))))) → (¬ (¬ (∃ x3, ((p3 x1 x3) ∧ (p4 x3)))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p2 x5 x4)) → (∃ x6, ((p3 x5 x6) ∧ (p4 x6))))) := by simp <;> grind

theorem raee28026f9a308616fde565e9efb005804f12e02ef0d71099087c948d0acb87b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (¬ (∃ x2, (p2 x1 x2))))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (p0 x4) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem raf0efd0aa86599ab99c50c053c20d38bd1bcf65de4c4b13b14573e721fc64099 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p4 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p4 x) (_h3 : ∀ x y, p2 x y → p5 y) (_h4 : ∀ x y, p3 x y → p5 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x2 x1) → (∃ x3, (p2 x2 x3) ∧ (p3 x3 x1))))) ↔
    (∀ x4, (((p4 x4)) → (∀ x5, (p1 x4 x5) → (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem raf279cebb2b987fd1f92a218945885b39ce8fee5c0ba473bf651ebeaf08988f7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p6 y) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p6 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((p2 x2) → ((∃ x3, ((p3 x1 x3) ∨ (p4 x1 x3)) ∧ (p5 x3 x2)) ∧ (p2 x2))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p1 x4 x5) ∧ (p2 x5))) → (∃ x6, ((p3 x4 x6) ∨ (p4 x4 x6)) ∧ (p5 x6 x5)))) := by grind

theorem rafd345ea18439046ed4e5077d3900519e1b16bcf90ad3c08766853c6f1b73ea8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((p1 x1 x2) → (¬ (p1 x3 x1))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem rafd93f0bf13eb89bd577e4738fbdb23a8d75cb0789221ea20be77e2c55687cfd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, ((True ∧ True ∧ True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4) ∧ (p3 x2 x1 x3) ∧ (p3 x2 x1 x4)) → (x3 = x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, (p3 x6 x5 x7) → (∀ x8, (p3 x6 x5 x8) → x8 = x7)))) := by grind

theorem raff2147dafd3e66c2ce916337b312db6e442c591c619d4488f109a38dc2ab339 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (¬ (∃ x1 x2, (((x1 = x2) ∧ (p0 x1 x2)) ∧ (p0 x2 x1)))) ↔
    (¬ (∃ x3 x4, ((p0 x3 x4) ∧ (x3 = x4)))) := by grind

theorem rb031da1ea4be9423c8f3cc665db44c74364a53a5b6068ff28752472bdb08b3ee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (∀ x3, (((p1 x3)) → (∀ x4, (p2 x1 x4) → (p3 x4))))))) ↔
    (∀ x5, (((∃ x6, (p2 x5 x6) ∧ (p3 x6))) → (∀ x7, (p2 x5 x7) → (p3 x7)))) := by grind

theorem rb0fb63b6b1936e7ae4fda9e755eac7c69197cffe93bdbd70b1a25d5dae3f96bf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p0 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p1 x3)) ∧ (((p3 x2 x3) ∧ (p4 x3 x1)) ∨ (p5 x1))))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rb1475cae4a57413d4ff1ea0a79207dcf5cc0c21097176f941a5b714713056bc1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p2 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, ((((p2 x3) ∧ ¬ (p1 x3))) → ((p3 x1 x2) → (¬ (p3 x1 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p1 x5))) → (∀ x6, (p3 x4 x6) → (p1 x6)))) := by grind

theorem rb148d41c18c6b0381f6b5985bc65a3ffe4706e4437518339b3b6a7667176358b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x1 x3) ∧ (p2 x2 x3)) → (x1 = x2)))) ∧ (∀ x4, (((p1 x4)) → (∃ x5, (p0 x5) ∧ (p2 x5 x4))))) ↔
    (∀ x6, (((p1 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem rb18baa657a3e9fe7ed4224fdd8b6ece047955774b0075d529d61e8387cd60916 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (p0 x4) ∧ (p1 x4 x3)))) ∧ (∀ x5 x6, (((p2 x5) ∧ (p2 x6)) → (∀ x7 x8, (((p0 x7) ∧ (p0 x8)) → (((¬ (x7 = x8)) ∧ (p1 x7 x5) ∧ (p1 x8 x6)) → (¬ (x5 = x6)))))))) ↔
    ((∀ x9 x10, (p1 x9 x10) → (p0 x9) ∧ (p2 x10)) ∧ (∀ x10, (p2 x10) → (∃ x11, ((p0 x11) ∧ (p1 x11 x10)) ∧ (∀ x12, ((p0 x12) ∧ (p1 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p0 x9) → (∃ x13, ((p2 x13) ∧ (p1 x9 x13))))) := by grind

theorem rb1a3594340fcaca4097c179df1f6b857c95842fb19ce83ca242085f97aaf0a28 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1, (∃ x2, (∃ x3, (p0 x3) ∧ (p1 x3 x2)) ∧ (p1 x2 x1)))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem rb1ed8c6344323f6cca1ed032ccde211184f8da94960f649425f83063352704b7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) ↔ (p1 x2 x1)))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ (Walk (fun x5 x6 => (p1 x5 x6)) x7 x8)) := by grind [→ endpoints]

theorem rb1f0e4b7f45eaa99780f27cc859251e21c7a19ac87140d77523daee11e37a4e9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((∀ x4 x5, (((x4 = x1) ∧ (x5 = x3)) ∨ ((x4 = x1) ∧ (x5 = x2))) → (p3 x4 x5)) → (∀ x6, (p3 x1 x6) → (p2 x6))))))))) ↔
    (∀ x7, (((∃ x8, (p3 x7 x8) ∧ (p2 x8))) → (∀ x9, (p3 x7 x9) → (p2 x9)))) := by grind

theorem rb1f33525e8a5cd411971de461139884391d85cc3130445e3b3675315ce9504da {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((¬ (p1 x1)) ∧ (¬ (p0 x2))))))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem rb240bcd3dd81fca290bdc7b105dec4fdee6641e5b01ea2543fd56c9cc6b6cca6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1 x2, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2)) → (¬ (p3 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p3 x8 x7) → (p1 x8))))) := by grind

theorem rb25637b5c076995ceaf4ac240ae2791170e4cc128a7516511e382c71d38b34d4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y z, p4 x y z → p3 x) (_h2 : ∀ x y z, p4 x y z → p2 y) (_h3 : ∀ x y z, p4 x y z → p1 z) (_h4 : ∀ x y, p5 x y → p2 x) (_h5 : ∀ x y, p5 x y → p3 y) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p3 x) (_h8 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, (((p1 x2) ∧ (p2 x3) ∧ (p3 x4)) ∧ ((p4 x4 x3 x2) ∧ (p5 x1 x4)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p5 x5 x8) ∧ (p4 x8 x6 x7))))) := by grind

theorem rb344e514f17a99ff06cde3bc51209ffb56dc9d7e70545f256c6466fa0280ffd3 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, ((True ∧ True) → ((p0 x1 x2) → (p1 x1)))) ↔
    (∀ x3 x4, (p0 x3 x4) → ((p1 x3) ∧ (p2 x4))) := by grind

theorem rb349a2147fa9338747109a42f954c2cde699140cf43c484339ea81cd168a116b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, (p2 x3 x4)))) := by grind

theorem rb39e5728972434cc5aa63d3d5f9850eab1751c076b4794cf9f55d533a7dcfabe {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, ((∃ x2, (∃ x3, (p0 x3) ∧ (p1 x3 x2)) ∧ (p2 x2 x1)) ∧ (p3 x1)) ↔ False) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem rb3a5f09f8eea8a779054b5cf33e01fee3ad680bd3249cd11355981d70a6fdc0a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (¬ (∃ x3, ((x3 = x1) ∧ (∃ x4, ((p1 x4) ∧ ¬ (x4 = x2)) ∧ (p2 x4 x3)))))))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5) ∧ (∀ x7, (p2 x7 x5) → x7 = x6)))) := by grind

theorem rb3c465666ffa33fdc2c6f62f241df377d3d4d93c4c21508d65198833cc5bb5db {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x6, ((x6 = x1) ∧ (p2 x2 x6)) ∧ (∀ x7, ((x7 = x1) ∧ (p2 x2 x7)) → x7 = x6))) ∧ (∀ x3, (((p1 x3)) ∧ (∃ x4, ((x4 = x1) ∧ (p2 x3 x4)) ∧ (∀ x5, ((x5 = x1) ∧ (p2 x3 x5)) → x5 = x4))) → x3 = x2)))) ∧ (∀ x8, (((p1 x8)) → (∃ x9, (p2 x8 x9))))) ↔
    ((∀ x10 x11, (p2 x10 x11) → (p1 x10) ∧ (p0 x11)) ∧ (∀ x11, (p0 x11) → (∃ x12, ((p1 x12) ∧ (p2 x12 x11)) ∧ (∀ x13, ((p1 x13) ∧ (p2 x13 x11)) → x13 = x12))) ∧ (∀ x10, (p1 x10) → (∃ x14, ((p0 x14) ∧ (p2 x10 x14))))) := by grind

theorem rb401228ae1f7361608eaa03459f241d288eced0baed35ba586a10ea55dbc655d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ ¬ (∃ x2, (p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → ((¬ (x3 = x4)) → (¬ (∃ x5, ((p2 x3 x5) ∧ (p2 x4 x5)))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem rb4039abf17bd9fcdb51b186ba231143d5f68b2963ce25d354a32284620e49865 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((x2 = x1) ∧ (p1 x2)) ∧ (∀ x3, ((x3 = x1) ∧ (p1 x3)) → x3 = x2)) ∨ (∃ x4, ((x4 = x1) ∧ (p2 x4)) ∧ (∀ x5, ((x5 = x1) ∧ (p2 x5)) → x5 = x4))))) ↔
    (∀ x6, (p0 x6) ↔ ((p1 x6) ∨ (p2 x6))) := by grind

theorem rb465df73c860cc3ac8927679200ced862a0fc3ebc3463fd25ad1a8e9a27c58d7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∀ x3, (((p3 x3)) → ((p2 x1 x3) → (p1 x3))))))) ∧ (∀ x4, (((p0 x4)) → ((∃ x5, ((p2 x4 x5) ∧ (p1 x5))) → (¬ (∃ x6, ((p2 x4 x6) ∧ ¬ (p1 x6)))))))) ↔
    (∀ x7, (((∃ x8, (p2 x7 x8) ∧ (p1 x8))) → (∀ x9, (p2 x7 x9) → (p1 x9)))) := by grind

theorem rb47af07363c082279648356d07308030278f83ff9ca46763f353d198a7d728b5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (p2 x2 x1)))))) ∧ (∀ x3, (((p1 x3)) → ((∀ x4, (((p1 x4)) → (¬ (p2 x4 x3)))) → (p0 x3))))) ↔
    (∀ x5, (((p1 x5)) → ((p0 x5) ↔ (¬ (∃ x6, (p2 x6 x5)))))) := by grind

theorem rb47b5c7972b8622dddcc33b1d2bba5d89917faf382e2e207ea908a3057b3d9a4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x2)) → (∀ x3, (((p3 x3)) → ((p2 x1 x3) → (p1 x3))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem rb4ee2062a666bc3114407b72249a1a2f49a51065d3c63d277c74d121b3a8a8c3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, ((p0 x1) ∧ ((∃ x3, (p1 x1 x3) ∧ (p2 x3 x2)) ∧ (p0 x2))) → (x1 = x2)) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem rb4fea9fbe59af56b55c804104423dd85e4511cdf2dd2b5406ba7d8c1883b03fb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, ((p2 x2) ∧ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p2 x5)))))) := by grind

theorem rb5c1ba8ad497444efb6a62aefd91cb2e92cb39c684c01394ed5fd6720c2aeb56 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p0 x3)) ∧ ((p2 x1 x2) → (((p3 x3 x2) ∧ (p4 x1 x3)) ∨ (p5 x2))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p4 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem rb5d06f866e11bd746e86ce836fe6becb81a6358eb5958f6a4628b06c0c512542 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2)) ∧ (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∃ x5, ((p2 x5) ∧ (p0 x1 x5))))) ∧ (∀ x6 x7, (((p1 x6) ∧ (p1 x7)) → ((¬ (x6 = x7)) → (¬ (∃ x8, ((p0 x6 x8) ∧ (p0 x7 x8)))))))) ↔
    ((∀ x9 x10, (p0 x9 x10) → (p1 x9) ∧ (p2 x10)) ∧ (∀ x10, (p2 x10) → (∃ x11, ((p1 x11) ∧ (p0 x11 x10)) ∧ (∀ x12, ((p1 x12) ∧ (p0 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p1 x9) → (∃ x13, ((p2 x13) ∧ (p0 x9 x13))))) := by grind

theorem rb6a2eb86b40a1798a4acfd0337e0da930502f3ef5e78960cd2f1adf3ab2cf66e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x1 x2) ∧ (p1 x2 x1))))) ∧ (¬ (∃ x3 x4, ((x3 = x4) ∧ (∃ x5, (p1 x3 x5) ∧ (p1 x5 x4)))))) ↔
    (¬ (∃ x6 x7, ((p1 x6 x7) ∧ (p1 x7 x6)))) := by grind

theorem rb6a935f506d77b10b3114b0d2a4ecd2be1113809692a64e50c94691c3f4dd52b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y z, p3 x y z → p1 x) (_h3 : ∀ x y z, p3 x y z → p0 y) (_h4 : ∀ x y z, p3 x y z → p4 z) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (∃ x3, ((p1 x3) ∧ ¬ (p2 x1 x3)) ∧ (p3 x3 x1 x2)) ∧ (p4 x2))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p4 x6)) → (p2 x5 x4)))) := by grind

theorem rb6d6ccc859d50e6b232ab5e732cb5bc82e78255853e8edb73ad76f354cb875c5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) ↔ (p0 x2)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p0 x4) ∧ (x3 ≠ x4)) → (p1 x3 x4)))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ ((p0 x5) ∧ (p0 x6))) := by grind

theorem rb6dc812d805b71a08bb499fadc9d1c552c4c84e3ad9372906319a2c3b03e986d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) ↔ False) ↔
    (¬ (∃ x3 x4, (p1 x3 x4))) := by grind

theorem rb71705e998729d9b7ed87e2da93abb9f6bd9a7f168e0d79c5e4e8da641424a84 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (∀ x3 : Nat, 0 ≤ x3 → (¬ (∃ x4, ((p1 x3 x1 x4) ∧ (p1 x3 x2 x4))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((p2 x6)) → (∀ x7, (p1 x5 x7 x6) → (∀ x8, (p1 x5 x8 x6) → x8 = x7))))) := by grind

theorem rb73d42bb5e2be4373c22363e22c5da8b8513bd429957994d9fac5ebd0da7534e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p2 x → (p5 x)) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((p2 x1) → (¬ (∃ x3, ((p3 x2 x3) ∧ (p4 x3))))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem rb7619c09fba6533a4538e790a0c018b4b0dcbd7b3117a0d1ebebff1c58e58e0d {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, (p0 x1 x2) → ((p0 x1 x2) ∧ ¬ (x1 = x2))) ↔
    (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3)))) := by grind

theorem rb7662731c9c99e00914c2ac13a32b9abc4b7109ab6572334a38ed445f8d770c6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (¬ (∃ x3, (∃ x4, ((p1 x4) ∧ ¬ (p3 x4)) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem rb785e7dfb65d29b9d13b4a981d34fc11f0f7c1aef7e3bc4658813b370234bdd3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p0 x2)) ∧ (p2 x3)) → ((p3 x3 x1) → (¬ (p3 x3 x2))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem rb79160974c8c9d5f9bdcec46df4399da39e206845d3a30da7fff62407be0b009 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∃ x2 x3, (((p1 x2) ∧ (p1 x3) ∧ (x2 ≠ x3)) ∧ ((p2 x2 x1) ∧ (p2 x3 x1))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x5) ∧ (p2 x5 x4)) → (∀ x6, ((p1 x6) ∧ (p2 x6 x4)) → x6 = x5)))) := by grind

theorem rb792022c9eab48c690b410889df6714b79750b605f7da077d046eebe59b158be {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) :
    (∀ x1, (p0 x1) → ((p1 x1) ∧ ¬ (p2 x1))) ↔
    (¬ (∃ x2, ((p0 x2) ∧ (p2 x2)))) := by grind

theorem rb7b8147bbeb89fd00545263a6f610b8a1bf7e82ec838de5ed417c5926b4b575d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p4 y) (_h3 : ∀ x y z, p3 x y z → p2 z) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3 x4, (((x3 = x2) ∧ (p2 x4)) ∧ (p3 x1 x3 x4))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, (p3 x5 x6 x7)))) := by grind

theorem rb7e2e4ccec081c97dc09a4f90b7353a64ee0ac336b904786b8758d20130006c9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p0 x4)) ∧ ((p2 x4 x3) ∧ (∀ x5, (((p0 x5)) → ((p2 x5 x3) → (x4 = x5)))))))))) ↔
    ((∀ x6 x7, (p2 x6 x7) → (p0 x6) ∧ (p1 x7)) ∧ (∀ x7, (p1 x7) → (∃ x8, ((p0 x8) ∧ (p2 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p2 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p1 x10) ∧ (p2 x6 x10))))) := by grind

theorem rb808d71d26c94a7fbe15a7183e52ee8bc482ca4ffae26b68adcd36f024c276e6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → ((p1 x1) → (¬ (p2 x1)))))) ↔
    (¬ (∃ x3, ((p1 x3) ∧ (p2 x3)))) := by simp <;> grind

theorem rb81d9bf3293df9578f6c62b8bad99137ef1ae0dc82e73dd0a9d024a152168abc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((p3 x3 x1) → (¬ (p3 x3 x2))) ∨ ((p3 x3 x2) → (¬ (p3 x3 x1)))))))))) ↔
    (∀ x4, (((p2 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p1 x6))))))) := by grind

theorem rb8330bd8cf12eefeed658815163fe4a2fa85db610bcf1acb6411c7e0aa170bf6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x1 x2) → (¬ (p1 x2 x1))))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p1 x3 x4)) → (¬ (p1 x4 x3))))) ↔
    (¬ (∃ x5 x6, ((p1 x5 x6) ∧ (p1 x6 x5)))) := by grind

theorem rb882adfcdaa70d716235317d178e92b90b8867e461693a2adbb93484d9b8bc46 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((x2 = x1) → (¬ (p1 x2 x1))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem rb905df97291d8b82c4880a67c02b9906fe7e0d0464d4ec20765fcd0c2aaf6c32 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x1 x2) ∧ (p1 x1 x3)) → ((∀ x4, (x4 = x1) ↔ (((p0 x4) ∧ (p1 x4 x2)) ∧ ((p0 x4) ∧ (p1 x4 x3)))) ∨ (x2 = x3)))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p1 x5 x6) ∧ (p1 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p1 x8 x6) ∧ (p1 x8 x7)) ∧ ¬ (x8 = x5)))))) := by simp <;> grind

theorem rb962cc7a9a90916d258e5375a1d62bddc7030a4926a139b8b3f58e359e20e098 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((∃ x2, (p1 x1 x2)) → (p2 x1)) ∧ ((∃ x3, (p1 x3 x1)) → (p3 x1))))) ↔
    (∀ x4 x5, (p1 x4 x5) → ((p2 x4) ∧ (p3 x5))) := by grind

theorem rb9d8c71406e86309453d5cf2db86b230d021dbc7045fd087ab2444e989274fcc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ ((∃ x5, ((x5 = x3) ∧ (p1 x4 x5)) ∧ (∀ x6, ((x6 = x3) ∧ (p1 x4 x6)) → x6 = x5)) ∧ (¬ (∃ x7, ((x7 = x3) ∧ (∃ x8, ((p0 x8) ∧ ¬ (x8 = x4)) ∧ (p1 x8 x7))))))))))) ↔
    ((∀ x9 x10, (p1 x9 x10) → (p0 x9) ∧ (p2 x10)) ∧ (∀ x10, (p2 x10) → (∃ x11, ((p0 x11) ∧ (p1 x11 x10)) ∧ (∀ x12, ((p0 x12) ∧ (p1 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p0 x9) → (∃ x13, ((p2 x13) ∧ (p1 x9 x13))))) := by grind

theorem rb9ea9015cd8f746002d410bf27949bd1ec4b153ba7c86c88949844903cecf70b {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    ((∃ x1 : Nat, x1 ≤ 0 ∧ (¬ (∃ x2, (p0 x1 x2)))) ∧ (∃ x3 : Nat, x3 ≤ 0 ∧ (¬ (∃ x4, (p1 x3 x4))))) ↔
    (¬ (∃ x5, ((p0 0 x5) ∨ (p1 0 x5)))) := by grind

theorem rba4677c48970e0328c49a10fdffa9c0b609c6a5a3d9008c61fbbd7498f2c1e3e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∨ (p2 x1)) ∧ ((¬ (p1 x1)) ∨ (¬ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem rba4e21add14a4791eeb98d68a1c8cd974bd4af162584d0d3ebd90f014e2d4798 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))) ∨ (∃ x4, (p5 x1 x4) ∧ (p4 x4 x2))))))) ∧ (∀ x5, (((p0 x5)) → (∀ x6, (((p1 x6)) → (((p2 x5 x6) → (∃ x7, (p5 x5 x7) ∧ (p4 x7 x6))) ∨ (∃ x8, (p3 x5 x8) ∧ (p4 x8 x6)))))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p2 x9 x10) ∧ (p1 x10))) → (∃ x11, ((p3 x9 x11) ∨ (p5 x9 x11)) ∧ (p4 x11 x10)))) := by grind

theorem rba694565ea9a98746bd16c43590c6ea97cd5b587ec22a9ce231547679659748d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((p1 x2) ∧ ¬ (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem rba9be863931e01ee22ede5f4b699944ab1c6db5d807f3c8726c840b724ea518e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p7 y) (_h4 : ∀ x y, p4 x y → p7 x) (_h5 : ∀ x y, p4 x y → p3 y) (_h6 : ∀ x, p5 x → (p3 x)) (_h7 : ∀ x, p6 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p3 x → ¬ p6 x) (_h11 : ∀ x, p3 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3, ((((p0 x1) ∧ (p1 x1)) ∧ (p2 x1 x2) ∧ (p3 x3)) → ((p4 x2 x3) → (¬ (p5 x3))))) ↔
    (∀ x4, ((((p1 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p4 x6 x5)) ∧ (p5 x5)))))) := by grind

theorem rbc08b4c9356efdfcedf473a800a9e5633905539713bd67d8010b7aa14728f73a {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, x1 ≤ 0 → (¬ (∃ x2, ((p0 x1 x2) ∨ (p1 x1 x2))))) ↔
    (¬ (∃ x3, ((p0 0 x3) ∨ (p1 0 x3)))) := by grind

theorem rbc12a86f9480e06cbf35da384d69ba69578b81c932c26b9fd7339b8b5d342113 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (((p0 x1) ∧ ¬ (∃ x2, (p1 x1 x2) ∧ (p2 x2))) → (¬ (∃ x3, ((p3 x1 x3) ∧ (p4 x3))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) → (¬ (∃ x6, ((p3 x4 x6) ∧ (p4 x6))))))) := by grind

theorem rbc45d94fdbbea5c35f82d680459072bd50db64f585bbaf9da9c1f24abe7abd34 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)))))) ∧ (∀ x3 x4 x5, ((True ∧ True ∧ True) → (((p1 x3) ∧ (p1 x5) ∧ (p0 x4) ∧ (p2 x3 x4) ∧ (p2 x5 x4)) → (x3 = x5))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem rbc54b46ab50641679e77823deeba2877f97124d13456f8a2436fe12ba77f7976 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → (¬ (p3 x2 x1)))) ∧ (¬ (∃ x3, (((p1 x3) ∧ ¬ (p2 x3)) ∧ (∃ x4, (p3 x3 x4) ∧ (p0 x4)))))) ↔
    (∀ x5 x6, (p3 x5 x6) → ((p2 x5) ∧ (p0 x6))) := by grind

theorem rbc833e2ee4404f9e5420b93c0843dce4ebd760b45cc592ea43bd0cec3ea137e8 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((∃ x3, (p1 x1 x2 x3) ∧ (p2 x3)) ∧ ¬ (p3 x2)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p1 x6 x4 x5)) ∧ (p2 x5)) → (p3 x4)) := by grind

theorem rbc8a801b5310d389cd3fb66dc21640416e4704b8ac7573e72b40ae3fce34263a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x2 x3) ∧ (∀ x4, (p4 x3 x4) ↔ (x4 = x1))))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem rbcbb3136cca845aceea201bef639952ca6718376ce96bfcf2bfcf36479edb15c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (((p1 x2)) ∧ (x2 = x1)))))) ↔
    (¬ (∃ x3, (p0 x3))) := by grind

theorem rbcbf7439792d9a077191ab5c5454dacbfa00d6b663c496ec22d30c1581e19e95 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x5 x6, ((p1 x1 x5) ∧ ((Walk (fun x2 x3 => (∃ x4, ((p2 x1 x2) ∧ (p3 x2 x4)) ∧ ((p2 x1 x3) ∧ (p3 x3 x4)))) x5 x6) ∧ (p1 x1 x6))) → (x5 = x6)))) ↔
    (∀ x7 x8 x9, (((p0 x7) ∧ (p1 x7 x8) ∧ (p1 x7 x9) ∧ (x8 ≠ x9)) → (¬ (Walk (fun x10 x11 => (∃ x12, ((p2 x7 x10) ∧ (p3 x10 x12)) ∧ ((p2 x7 x11) ∧ (p3 x11 x12)))) x9 x8)))) := by grind [→ endpoints]

theorem rbdc1c6c6714d1a5d8027c39d04159d965ee657f5d2861ecbdff1ab0e2767b867 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ (x1 = x2)) ∧ (∃ x3, (((p0 x3)) ∧ ((p2 x1 x3) ∧ (p2 x3 x2) ∧ (¬ (p2 x1 x2))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rbde1d1eb0911ae27a23ee232bf845bd2945c6df84ea814d4573ff8fb448ea2e8 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2 x3, ((True ∧ True ∧ True) → (((p0 x1 x2) ∧ (p0 x1 x3)) → (x2 = x3)))) ↔
    ((∀ x4 x5, (p0 x4 x5) → (p1 x4) ∧ (p1 x5)) ∧ (∀ x4, (p1 x4) → (∀ x6, ((p1 x6) ∧ (p0 x4 x6)) → (∀ x7, ((p1 x7) ∧ (p0 x4 x7)) → x7 = x6)))) := by grind

end Certified
