import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r9e2556a296a7f43319b742cb360e8ecff8a3b7ec4136faa313c56511c840c2bb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x6, ((p2 x1 x6) ∧ (x6 = x2)) ∧ (∀ x7, ((p2 x1 x7) ∧ (x7 = x2)) → x7 = x6))) ∧ (∀ x3, (((p1 x3)) ∧ (∃ x4, ((p2 x1 x4) ∧ (x4 = x3)) ∧ (∀ x5, ((p2 x1 x5) ∧ (x5 = x3)) → x5 = x4))) → x3 = x2)))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (p2 x8 x9) ∧ (∀ x10, (p2 x8 x10) → x10 = x9)))) := by grind

theorem r9e596db093af43bce6958a703bf80f2d117ee20c17c9566b499ff70b34b6afff {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p1 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p0 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → ((∀ x3, (p3 x2 x3) → (x3 = x1)) ∨ (∀ x4, (p3 x2 x4) → (p4 x4)))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p2 x5 x7) ∧ (p3 x7 x6)) → ((p4 x6) ∨ (x6 = x5))))) := by grind

theorem r9e69a1ca20427d77fe95747a898c3794854d820cd8257beb20e1566eb65a716e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1, (p0 x1) → ((p0 x1) ∧ ¬ (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ↔
    (¬ (∃ x3, ((∃ x4, (p1 x4) ∧ (p2 x4 x3)) ∧ (p0 x3)))) := by grind

theorem r9ebc7faaf79367e23b35540c312ecbd1c5bcf1c67dbfb032933d6e9ef652cfdd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (¬ (¬ (∃ x2, (p1 x1 x2)))))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)) ∧ (∀ x5, (((p0 x5)) ∧ (p1 x5 x3)) → x5 = x4))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p2 x7)) ∧ (∀ x7, (p2 x7) → (∃ x8, ((p0 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p2 x10) ∧ (p1 x6 x10))))) := by grind

theorem r9ed3f153652b39476f4673bcc57a8b3d8229fae05d031a265258759c826321af {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((∃ x3, ((p2 x1 x3) ∧ (x3 = x2)) ∧ (∀ x4, ((p2 x1 x4) ∧ (x4 = x2)) → x4 = x3)) ∧ (¬ (∃ x5, ((p2 x1 x5) ∧ ((p1 x5) ∧ ¬ (x5 = x2)))))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x6 x7) ∧ (∀ x8, (p2 x6 x8) → x8 = x7)))) := by grind

theorem r9ef5b5c01e668120e8b48b8622c29c47f0ba75513a580cef95329a866b6a88db {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1 x2) ∧ (p1 x1)) → (p1 x2)))) ↔
    (∀ x3, (((p2 x3)) → ((p1 x3) → (∀ x4, (p0 x3 x4) → (p1 x4))))) := by grind

theorem r9f6be89ba04e4accf0c59171b79ca78268d0ab0cdfad4c838b5ffa83d99c9257 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((p1 x1 x2) ∧ (p2 x2))) → (∀ x3, ((p1 x1 x3) ∧ (p2 x3)) ↔ (p1 x1 x3))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r9f984f0a5e685cd81167eee57d1d665a6f82a81487264371301eea5f047ba127 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1, (p0 x1) ↔ ((p1 x1) ∧ ¬ (((p1 x1)) ∧ (∃ x2, (p2 x2 x1))))) ↔
    (∀ x3, (((p1 x3)) → ((p0 x3) ↔ (¬ (∃ x4, (p2 x4 x3)))))) := by grind

theorem r9f9c541fddb128e03e052d4d6151ad5bffc819b7e7a7917dad7eab67f3f4a98b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p3 x) (_h9 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x2 x3) ∧ (p3 x3)) → (∀ x4, (p4 x4 x1) → (p5 x4 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → ((∃ x7, (p2 x5 x6 x7) ∧ (p3 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem ra045dcbdbd1c9f22af61882c88ee42be86113fee7ff24edd58b83208d9070a01 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (∃ x3, (p1 x1 x3) ∧ (p2 x3 x2)) ∧ (p3 x2))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem ra04c2dc18c42f41290139a103ae582ce80b160b0d57bf340b52cab0a38a15d0f {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) (_h1 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → (∀ x2 : Nat, x2 ≤ 0 → (¬ ((p1 x2 x1) ∨ (p2 x2 x1)))))) ↔
    (¬ (∃ x3, ((p1 0 x3) ∨ (p2 0 x3)))) := by grind

theorem ra05a428100333b8b36d9a3d679cc3a42809ff527c6938cd15c8be5952bfd237c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (x1 = x2)))) ↔
    (¬ (∃ x3, (p1 x3))) := by grind

theorem ra06f6eb55fc00f55c6fd4834818b9e5d72b0179425108ff1c287433e81e299d8 {U : Type} (p0 : U → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p0 x y z → p1 x) (_h1 : ∀ x y z, p0 x y z → p2 y) (_h2 : ∀ x y z, p0 x y z → p1 z) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (∃ x2, (∃ x3, (p0 x1 x2 x3) ∧ (p1 x3)) ∧ (p2 x2)) ↔ (p1 x1)) ↔
    (∀ x4, (((p1 x4)) → (∃ x5 x6, (p0 x4 x5 x6)))) := by grind

theorem ra076e448fb00a949f8d34ac7bdbad7095228eee5670915bd1eec20b3f394f0a4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (p1 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((p1 x3) → (∀ x4, (p2 x3 x4) → (p1 x4))))) := by grind

theorem ra07ead2abf729af44e4d175eeb802b1750696e78f1eee80d06484c5f5eebc824 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) ∧ ((p2 x1 x3) ∧ (p2 x2 x3) ∧ (¬ (x1 = x2)))) → (∀ x4, (((p1 x4)) ∧ ((p2 x1 x4) ∧ (p2 x2 x4) ∧ (¬ (x1 = x2)))) → x4 = x3)))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem ra0a3e5736ebefae40205d83e95d5c4f4081d7808f3d2060f2e90f88292dbc46b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p0 x3) ∧ (p2 x4)) → ((p3 x2 x1 x4) → ((p4 x3 x2) → (p5 x3 x1))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem ra0bcd6c879ae8282c395e031d09ef83676825b184a09d90d877ddd60e9582d34 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, ((x3 = x2) ∧ (p2 x1 x3 x4)) → (∀ x5 x6, ((x5 = x2) ∧ (p2 x1 x5 x6)) → ((x3 = x5) ∧ (x4 = x6)))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x8)) → (∀ x9, (p2 x7 x8 x9) → (∀ x10, (p2 x7 x8 x10) → x10 = x9)))) := by grind

theorem ra0e2dd98e17857f05a08a720a5af8be32f32675f47fbbc2cc068532501a5008b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (∃ x3, ((p0 x3) ∧ (p1 x3 x1)) ∧ ((p0 x3) ∧ (p1 x3 x2))) → (x1 = x2)) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) → (∀ x6, (p1 x4 x6) → x6 = x5)))) := by simp <;> grind

theorem ra19c3d68e7ee9556858946c85d409ad54283b77a6cc400dced0088732bc11355 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((∃ x3, (((p0 x3)) ∧ (p1 x1 x3))) ∧ (p1 x1 x2) ∧ (p2 x1)) → (p2 x2)))) ↔
    (∀ x4, (((p0 x4)) → ((p2 x4) → (∀ x5, (p1 x4 x5) → (p2 x5))))) := by grind

theorem ra1fcadc46265e384e5bb3a40feb244d64b283448c2e90fb896a6f3a417adfc76 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((∀ x3, (p2 x2 x3) ↔ (x3 = x1)) ∨ (∀ x4, (p2 x2 x4) → (p3 x4))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by grind

theorem ra27a8772c073310f8e2c000603414c60f3161c2d6ceb12861acb1388f65cf0b4 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((p0 x1 x2) ∧ ¬ (p0 x2 x1)) ↔ (p0 x1 x2)) ↔
    (¬ (∃ x3 x4, ((p0 x3 x4) ∧ (p0 x4 x3)))) := by grind

theorem ra29b118ead70c260a4c3722c0d35367095f1a4757236b3aca2ca7c1096fcd395 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x y, p4 x y → p0 x) (_h8 : ∀ x y, p4 x y → p6 y) (_h9 : ∀ x, p0 x → ∃ y, p4 x y) (_h10 : ∀ x, p5 x → (p1 x ∨ p7 x)) (_h11 : ∀ x, p7 x → (p5 x)) (_h12 : ∀ x, p0 x → ¬ p5 x) (_h13 : ∀ x, p0 x → ¬ p6 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((¬ (x1 = x2)) ∧ (∀ x4, ((x4 = x1) ∨ (x4 = x2)) → (p2 x3 x4)) ∧ (∀ x5, (p3 x1 x5) ↔ (p3 x2 x5))) → (¬ (∃ x6, ((p4 x1 x6) ∧ (p4 x2 x6))))))) ↔
    (∀ x7 x8 x9, (((p1 x7) ∧ (p2 x7 x8) ∧ (p2 x7 x9) ∧ (x8 ≠ x9)) → ((∀ x10, (p3 x8 x10) ↔ (p3 x9 x10)) → (¬ (∃ x11, ((p4 x8 x11) ∧ (p4 x9 x11))))))) := by simp <;> grind

theorem ra2d3bf41db35cdd6ae22d1b4961fe32632342a3c1d35f3dd7f7ba7aaed44715d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, ((p1 x3 x2) ∧ (x3 = x1))) → ((p2 x1) ∧ (p3 x2))))) ↔
    (∀ x4 x5, (p1 x4 x5) → ((p2 x4) ∧ (p3 x5))) := by simp <;> grind

theorem ra332105bd62d740bbc0340cd91cbe329575e8e6e2699dd978d98736f8aa21162 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x2) ∨ ((¬ (p2 x2)) ∧ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem ra33ab9de46d5f4e2fd0e2eb85b72c9d40909c21a01a36235cd32642ecf3c7f0b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) ∧ (p3 x1)) → (∀ x3, (((p2 x2 x3)) → (p3 x3)))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem ra356a91f1bdfabc237b22b78ce13d0be033a6a50f19b7c65f4090bcafad21df9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((x2 = x1) ∧ (p1 x2)))))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem ra35d0202ac2b74402cbd2e2e9420ccc4d087b3642721471a1bf9a0818ce15390 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, ((((p0 x1) ∧ (p1 x1))) → (∀ x2, (((p2 x1 x2)) → (¬ (∃ x3, ((p3 x2 x3) ∧ (p4 x3)))))))) ↔
    (∀ x4, ((((p1 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem ra36f37a0b53ba751e969cdf8f57cf596eb26cc5aaeed8404c1e48cb0ab17f8c0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (¬ (∀ x2, (p1 x2 x1) ↔ False)))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem ra395064fd4cc4b62082a7bb7e90e272288c298dec9624acbdd2c7d8e799204c1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (¬ (∀ x3, (p2 x1 x2 x3) ↔ False)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5 x6, (p2 x4 x5 x6)))) := by grind

theorem ra3ac93fbfa7bbf438ee81801974683dad801d4b9fa8def2dfd5003eef88267bd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (p0 x4) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem ra3b30e41e707311d89a60d229d08970883a28aa7ed94634bba489111f68fcc1b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x, p1 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p0 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p0 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x3, (p2 x2 x3) ↔ (p3 x1 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p2 x5 x6) ∧ (p3 x4 x6)) ∧ (p1 x5))))) := by grind

theorem ra3b90dec47d9398c14edefc672767531b3e193c94e7d14b7a667514328f33497 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (∃ x3 x4, (p1 x2 x3 x4))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (p1 x5 x6 x7)))) := by simp <;> grind

theorem ra3c08c26e4a6d1dfbd88bd343eaaa9285238b3da30f6954fc7bf4a2c42e3ff5e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, ((True) → ((p0 x1) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1))))) ↔
    (¬ (∃ x4, (((p0 x4)) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) := by grind [→ endpoints]

theorem ra3e24ffa62342e74d7efacd12d2bedf5f7ad61299cd8828f4e3b6a7d16dc90c5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x3) ∧ (p3 x3 x1) ∧ (p3 x3 x2)) → (x1 = x2)))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (p3 x4 x5) → (∀ x6, (p3 x4 x6) → x6 = x5)))) := by grind

theorem ra4429793070aa1d9a43badf53155fcf0a19a415de66ae3afd4af9081dedec0b7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, ((p1 x2) ∧ (p2 x2 x1)) ↔ False)) ∧ (∀ x3, ((p1 x3) ∧ (p2 x3 x1)) → (p3 x3))))) ↔
    ((∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p2 x7 x6) → (p3 x7))))) := by simp <;> grind

theorem ra4473c08584096605d2ad9d3f2c744440c12bdc7beaac1ca439118f97abed115 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p1 x1 x2) → ((p2 x1) ∧ (p3 x2))))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p3 x4))) := by grind

theorem ra448c6651a7484c1c1fee55c20a938579325280fb5fc05ae7c488a0ac9e19753 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x1 x2) ∧ (p1 x1 x3)) → (∀ x7 x8, (((x7 = x2) ∧ (x8 = x3)) ∧ (Walk (fun x4 x5 => (∃ x6, ((p2 x1 x4) ∧ (p3 x4 x6)) ∧ ((p2 x1 x5) ∧ (p3 x5 x6)))) x7 x8)) → (x7 = x8)))) ↔
    (∀ x9 x10 x11, (((p0 x9) ∧ (p1 x9 x10) ∧ (p1 x9 x11) ∧ (x10 ≠ x11)) → (¬ (Walk (fun x12 x13 => (∃ x14, ((p2 x9 x12) ∧ (p3 x12 x14)) ∧ ((p2 x9 x13) ∧ (p3 x13 x14)))) x11 x10)))) := by grind [→ endpoints]

theorem ra4acbe90b814ca80d5bf80264068ee844f07bc0bc20be0e4200b3954e6b0ab5d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p3 y) (_h5 : ∀ x, p5 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (((p0 x2)) → ((p1 x1 x2) → (¬ (p2 x2))))) → (∀ x3, (((p3 x3)) → ((p4 x1 x3) → (¬ (p5 x3)))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) → (¬ (∃ x6, ((p4 x4 x6) ∧ (p5 x6))))))) := by grind

theorem ra547c2e82d9a1858b21adf6b863f8c960f676c52aef1b7e6cbcbfb8d967e8fcc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x3) ∧ (p1 x3)) → (p3 x1)))) ↔
    (∀ x4 x5, (p2 x4 x5) → ((p3 x4) ∧ (p1 x5))) := by grind

theorem ra57307a062f8ee0839e75c56eea64b64b4572e1119d380109d9193cc2fc8f9a0 {U : Type} (p0 : U → U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p4 y) (_h2 : ∀ x y, p1 x y → p3 x) (_h3 : ∀ x y, p1 x y → p5 y) (_h4 : ∀ x y, p2 x y → p5 x) (_h5 : ∀ x y, p2 x y → p4 y) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (p0 x1 x2) → (∃ x3, (p1 x1 x3) ∧ (p2 x3 x2))) ↔
    (∀ x4, (((p3 x4)) → (∀ x5, (p0 x4 x5) → (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5))))) := by grind

theorem ra608fa8a198c79d6eb76f6300ef9749b094e9e01379db8e9901878bd4f902e32 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (((p2 x3)) ∧ (p3 x1 x2 x3))) → (∀ x4, (((p1 x4)) → ((p4 x4 x1) → (p5 x4 x2))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem ra645b88c663b252998e17dd65504ea42cc90fa35476ab12d03ece5cc7874ba63 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (¬ (∃ x3, (p3 x2 x3))))))) ∧ (∀ x4, (((p0 x4)) → (∃ x5, (((p1 x5)) ∧ (p3 x5 x4)))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p3 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p3 x9 x8) → (p2 x9))))) := by grind

theorem ra65a7e87b5821ae9990f728a3aaf05066a382293899dc60c1ca1f890c8f11a64 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y z, p2 x y z → p4 x) (_h4 : ∀ x y z, p2 x y z → p3 y) (_h5 : ∀ x y z, p2 x y z → p5 z) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, ((x2 = x1) ∧ (∃ x5, (p1 x2 x5) ∧ (p2 x5 x3 x4)))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7 x8, (∃ x9, (p1 x6 x9) ∧ (p2 x9 x7 x8))))) := by grind

theorem ra6614e3463e697cbc1fe3ab12f26001161405ad52ed1ffccb71016c9f43eaaff {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p7 x)) (_h2 : ∀ x, p3 x → (p6 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p7 y) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p6 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1) ∧ (p4 x1 x2)) → (¬ (p5 x2 x3))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p3 x4))) → (¬ (∃ x5, ((∃ x6, (p4 x4 x6) ∧ (p5 x6 x5)) ∧ (p2 x5)))))) := by grind

theorem ra689685bae2e92734dea0d2bff381b47eed15cb81a849dbd6086c95cece65307 {U : Type} (p0 : Nat → U → Prop) :
    ((∀ x1 : Nat, x1 ≤ 0 → (¬ (∃ x2, (p0 x1 x2)))) ∧ (∃ x3, (p0 (0 + 1) x3))) ↔
    ((¬ (∃ x4, (p0 0 x4))) ∧ (∃ x5, (p0 (0 + 1) x5))) := by grind

theorem ra6ea9eacde861b7ec832026fe9d04a2804da6b14c5db23592066fb76216658cd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p6 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3, ((p2 x1 x3) ∧ (p1 x3)) → (∃ x4, ((p3 x1 x4) ∨ (p4 x1 x4)) ∧ (p5 x4 x3))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p3 x5 x7) ∨ (p4 x5 x7)) ∧ (p5 x7 x6)))) := by grind

theorem ra7276175f09740f936dadcb46f5ccd65e75a1cb6e0b253811d93600835ac026e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    ((∃ x1, (p0 x1)) ∧ (∃ x2, (p1 x2))) ↔
    (∃ x3, (p1 x3)) := by grind

theorem ra75ce2d795f6fb02faa4c812687635e2efef9b0fcd6f111b7c847c2c023ba81d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (p3 x2)))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p1 x4) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem ra7749ed240dfd553a416036f6fbb70cb1862e69c21cb3ad34a044d9a5d79eb5e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ ((p2 x1 x2) ∨ (x2 = x1))))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ (¬ ((p2 x4 x5) ∨ (x5 = x4)))) → (p1 x4 x5))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p1 x7 x8) ↔ (((∃ x9, (p2 x7 x9) ∧ (p2 x9 x8)) ∧ ¬ (p2 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem ra77f21df82c340cdb7599dcb89eaac9eb9346d8e63430e29c86d9d3311db3cda {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (Walk (fun x3 x4 => (p1 x3 x4)) x1 x2))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => (p1 x6 x7)) x5 x8)))) := by grind [→ endpoints]

theorem ra7d1192570fc7b8c94d90a20af9f5b120c5a484d97d99e2356e91c83a3b4ceec {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p7 x)) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p7 y) (_h6 : ∀ x, p5 x → (p6 x)) (_h7 : ∀ x, p6 x → (p5 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p6 x) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p5 x → ¬ p8 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (¬ (∃ x3, (((p3 x3)) ∧ (p4 x1 x3))))))) ↔
    (∀ x4, ((((p5 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p4 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem ra7d1eb8894daebeb7910b9d311b30bce82fb299462776bc411c70a089712f489 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((p1 x1) → (¬ (p2 x1))) ∨ ((p2 x1) ∧ (¬ (p1 x1)))))) ↔
    (¬ (∃ x2, ((p2 x2) ∧ (p1 x2)))) := by grind

theorem ra82231a24c0c7627a6eba5bf317000544e5be654f703b8dfe91adb9d11fe263c {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, ((((p0 x1 x2) ∧ ¬ (p1 x1 x2))) → (∃ x3 : Nat, x1 ≤ x3 ∧ (p1 x3 x2))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p0 x4 x5)) → (∃ x6 : Nat, x4 ≤ x6 ∧ (p1 x6 x5))))) := by grind

theorem ra8317fb56ffe7255cf71abbf2bdf9de9d67c399d381824aa814dba5e26632a15 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) (_h3 : ∀ x, p2 x → (p1 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x1, (p1 x1) → (∃ x3, ((p2 x3) ∧ (p0 x1 x3))))) ∧ (¬ (∃ x4, (∃ x5, (p3 x5) ∧ (p0 x5 x4))))) ↔
    ((∀ x6, (((p1 x6)) → (∃ x7, (p0 x6 x7)))) ∧ (∀ x8, (((p3 x8)) → (¬ (∃ x9, (p0 x8 x9)))))) := by grind

theorem ra838357a35c449c1ea1fbd1515ad999dfb55df2b3c6248da4fb2d3ab7c5194c9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∨ (p2 x1)) ∧ ¬ ((p1 x1) ∧ (p2 x1))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem ra8bfe142aefa74022e0c10e6993f0bef70b05f30315dd60b05ea8d3bfc013d9e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (x3 = x1)) ∧ (∃ x4, (x4 = x2))))) ∧ (∃ x5, (p0 x5)) ∧ (∃ x6, (p1 x6))) ↔
    ((∃ x7, (p0 x7)) ∧ (∃ x8, (p1 x8))) := by grind

theorem ra8d9d497224bfa813808ac296718938db163c884e972d861deaff369eccdcd5e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ ((p2 x1 x2) ∨ (x2 = x1))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem ra8fda435602c14904b6fde12fb94590ae1df05d47ea497bb6020500917a83c00 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (∃ x2, ((p0 x2) ∧ (p1 x2)) ∧ (p2 x2 x1)) → (p1 x1)) ↔
    (∀ x3, (((p0 x3)) → ((p1 x3) → (∀ x4, (p2 x3 x4) → (p1 x4))))) := by grind

theorem ra95eac142d4977bd491cd179810dbc9d0ca8642858b7aa3c4b756190f28b1b18 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (¬ (∃ x1, ((∃ x2, (p0 x1 x2) ∧ ((p1 x2) ∧ ¬ (p2 x2))) ∧ (∃ x3, ((p0 x1 x3) ∧ (p2 x3)) ∧ (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p0 x4 x5) ∧ (p2 x5))) → (∀ x6, (p0 x4 x6) → (p2 x6)))) := by constructor <;> intro h <;> grind

theorem ra9e3e203e5e929ee4afda06c11ae8f76b2eec7e2cb5f70791c4883e4840920af {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (¬ ((p1 x1) ∨ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem raa005bee30a74631563ccce1fe22e3395927ba06379be7dd58aa79f34173d622 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (∃ x3, (p1 x3) ∧ (p2 x1 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5 x6, (p2 x4 x5 x6)))) := by grind

theorem raa1fc731766762a4d409edff81a168f61f7b6e47a733a0876b84ff465f80deaf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p5 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p6 x → ∃ y, p3 x y) (_h7 : ∀ x y z, p3 x y → p3 x z → y = z) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p7 y) (_h10 : ∀ x, p6 x → ∃ y, p4 x y) (_h11 : ∀ x, p5 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p6 x) (_h13 : ∀ x, p0 x → ¬ p7 x) (_h14 : ∀ x, p1 x → ¬ p5 x) (_h15 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ ((p2 x2 x3) ∧ (p3 x3 x1)) ∧ ((p2 x2 x4) ∧ (p3 x4 x1)) ∧ (x3 ≠ x4)) → (¬ (∃ x5, ((p4 x3 x5) ∧ (p4 x4 x5)))))) ↔
    (∀ x6 x7 x8, (((p1 x6) ∧ (p2 x6 x7) ∧ (p2 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p3 x7 x9) ↔ (p3 x8 x9)) → (¬ (∃ x10, ((p4 x7 x10) ∧ (p4 x8 x10))))))) := by simp <;> grind

theorem raab1285940e97fd5efb956ccdae43ad8b212b663715278409ca5428f188cedb3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p6 y) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x1 x2) ∧ (p2 x2))) → ((∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)) ∨ ((∃ x4, (p5 x1 x4) ∧ (p4 x4 x2)) ∧ (p2 x2))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p1 x5 x6) ∧ (p2 x6))) → (∃ x7, ((p3 x5 x7) ∨ (p5 x5 x7)) ∧ (p4 x7 x6)))) := by grind

theorem raac7f45ddcccf1402b393223302f6767a4301a5f108d20b0674d33527cb00684 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p3 x) :
    ((∀ x1 x2, ((x1 = x2) ∧ (p0 x2)) → (∃ x3, (p1 x1 x3) ∧ (p1 x2 x3))) ∧ (∀ x4 x5, (∃ x6, (p1 x6 x4) ∧ (p1 x6 x5)) → (x4 = x5))) ↔
    (∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8) ∧ (∀ x9, (p1 x7 x9) → x9 = x8)))) := by simp <;> grind

theorem raadd4c67db71d11cf9e2fdf0f710820cd8075d5dd0d5889ceeff4b9725792548 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, ((p0 x1) ∧ ¬ (p1 x1)) ↔ (p0 x1)) ↔
    (¬ (∃ x2, (p1 x2))) := by grind

theorem rab00ae6a9a802f3fe4783f3f63b11c59327d2b812f715948d085ef0a2adb09b6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p0 x2))) → (∀ x3, (((p2 x3)) → ((p3 x3 x1) → (¬ (p3 x3 x2))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem rab619316f494e3290c942511f20da55e4c0e787ea15fdc15076dab0a3f20dd49 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ (p1 x2 x1))))) ∧ (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3))))) ↔
    (¬ (∃ x5 x6, ((p1 x5 x6) ∧ (p1 x6 x5)))) := by grind

theorem rac2f922751721cdeb1be86c10eae23728a439610e5a8e4846288a1312e49f933 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p1 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p0 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → ((p3 x2 x1) ∨ (∀ x3, (p3 x2 x3) → (p4 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) → ((p4 x5) ∨ (x5 = x4))))) := by grind

theorem rac37ef753e781584bfa0f7ca36f45354f054d0714bb835b19af657c0ae04e6d3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (∀ x5, (((p0 x5)) → (((p2 x3 x5) ∧ (p2 x4 x5)) → (x3 = x4))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem rac84950d1d99b84a0298412ce98fd54a48d4d1a54496a906b0e4b9ca6f0ea48b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (∃ x3, ((p2 x3 x1) ∧ (p2 x3 x2)))))) ↔
    (∀ x4, (((p3 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p2 x4 x6) ∧ (p1 x6))))))) := by grind

theorem rac8935f4c068befeb27fdaf3e3a1284f0b5a865c4a3f81f984649df1e2fea18d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p1 x → (p7 x)) (_h1 : ∀ x y, p2 x y → p6 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p3 y) (_h5 : ∀ x, p5 x → (p3 x)) (_h6 : ∀ x, p6 x → (p7 x)) (_h7 : ∀ x, p7 x → (p6 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p7 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p3 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p8 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x2) ∧ (p1 x1) ∧ (p2 x1 x2)) → (∀ x3, (((p3 x3)) → ((p4 x2 x3) → (¬ (p5 x3)))))))) ↔
    (∀ x4, ((((p6 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p4 x6 x5)) ∧ (p5 x5)))))) := by grind

theorem rad40554417443744e9aef384fa1454caaec44246f2d228afd3f066b0639ad134 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p6 y) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x1 x2) ∧ (p2 x2))) → (∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ ((p4 x1 x3) ∨ (p5 x1 x3))))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p1 x4 x5) ∧ (p2 x5))) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))) := by grind

end Certified
