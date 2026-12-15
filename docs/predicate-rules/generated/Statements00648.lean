import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r912b38398419c333ccb03d9477abce407e404d2399072c99dccd715456aadaee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, ((((p0 x1) ∧ (p1 x1))) → (∀ x2, (((p2 x1 x2)) → (¬ (∃ x3, ((p3 x2 x3) ∧ (p4 x3)))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r913a0d0b52eb346b4662d00f03d5df73a067afa338b69d833970b54093f1270a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, (p2 x2 x1)))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p2 x4 x3)) ∧ (p1 x3)))) := by grind

theorem r915d25d5d816c99c5db26622f662a198b329091124196dfef3df1ed8e5e802d8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ (((p3 x1 x3) ∧ (p4 x3 x2)) ∨ (p5 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r91aa27ebd72c8f72d286f58e0ec2981f8b2cb20627d2a0fb0857b1102bc41fa7 {U : Type} (p0 : Nat → U → Prop) (p1 : U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 x)) :
    (∀ x1 : Nat, x1 ≤ 0 → (¬ (∃ x2, (p0 x1 x2)))) ↔
    (¬ (∃ x3, (p0 0 x3))) := by grind

theorem r91b3142a5331c3da3d8ab1cba08ab20cbc628d6ea33b4886b4527ff407c1d03b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x1)) ↔ ((p0 x1) ∧ ¬ (p1 x1))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r924536ccae7dce438fc25671f05447eaeac7cd2e3e6f66b01950d488921de4fa {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p4 y) (_h2 : ∀ x, p2 x → (p4 x)) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p4 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False) ∨ (∀ x3, ((p1 x1 x3) ∧ (p3 x3)) ↔ False)))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) ∨ (¬ (∃ x6, ((p1 x4 x6) ∧ (p3 x6))))))) := by grind

theorem r92687c54c5313d347e306f1c56f2ce4e4f0dff0d095e7c2926d8641494129149 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p1 x → (p7 x)) (_h2 : ∀ x, p3 x → (p6 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p2 y) (_h5 : ∀ x y, p5 x y → p2 x) (_h6 : ∀ x y, p5 x y → p7 y) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p2 x → ¬ p6 x) (_h11 : ∀ x, p2 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1) ∧ (p4 x1 x3)) → (¬ (p5 x3 x2))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p3 x4))) → (¬ (∃ x5, ((∃ x6, (p4 x4 x6) ∧ (p5 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r926be963d7e1337d344b9e1a9b0c838a214d5cb5f3c6694ecf3d079b96b222d6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, ((p1 x2) ∧ (p2 x2 x1)) → (p3 x2)) ∧ (∃ x3, (((p1 x3)) ∧ (p2 x3 x1)))))) ↔
    ((∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p2 x7 x6) → (p3 x7))))) := by simp <;> grind

theorem r9271f4ee64f31cd1c04797184f621ad6bc8a018e3931f532fcbeaa465d072144 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∃ x1, ((∃ x2, (p0 x2) ∧ (p1 x1 x2)) ∧ (p2 x1))) ↔
    (∃ x3, (∃ x4, (p2 x4) ∧ (p1 x4 x3))) := by grind

theorem r927e24a0f0d2da24c82c644f5860166a3dbda7b433dfeb18b0355220d7ca694a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p2 y) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p2 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x1 x3) ∧ (p4 x2 x3) ∧ (p3 x1 x4) ∧ (p4 x2 x4)) → (x3 = x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, ((p3 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p3 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem r92d8dffc6ae9ccca181d6d3163aae919fa9ffd83e59dc90157989474e7916f99 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y z, p3 x y z → p0 x) (_h4 : ∀ x y z, p3 x y z → p4 y) (_h5 : ∀ x y z, p3 x y z → p5 z) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (¬ (∃ x1 x2, (∃ x3, ((p0 x3) ∧ ¬ (∃ x4, (p1 x4) ∧ (p2 x4 x3))) ∧ (p3 x3 x1 x2)))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p3 x5 x6 x7)) → (∃ x8, ((p1 x8) ∧ (p2 x8 x5)))))) := by grind

theorem r930dd040f3b5a49f13b73f94fdde45a8c95f6e4dabb14cc4c375974a9728e86c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p4 x → (p0 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x2 x3) ∧ (p2 x3)) → (∃ x4, (p3 x2 x4) ∧ (p4 x4))))) ↔
    (∀ x5, (((p0 x5)) → ((¬ (∃ x6, ((p3 x5 x6) ∧ (p4 x6)))) → (¬ (∃ x7, ((p1 x5 x7) ∧ (p2 x7))))))) := by simp <;> grind

theorem r9315f9e7ce857280f217b590c8c359d1ad3c37dfe371c188e3498bf13c3ec296 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x, p3 x → (p7 x)) (_h5 : ∀ x y, p4 x y → p6 x) (_h6 : ∀ x y, p4 x y → p7 y) (_h7 : ∀ x, p5 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, ((((p0 x1) ∧ (p1 x1))) → (∀ x2, (((p2 x1 x2)) → (¬ (∃ x3, ((p3 x3) ∧ (p4 x2 x3)))))))) ↔
    (∀ x4, ((((p1 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p4 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem r933cac4a625ed45126499ba0c429b2930c5d4b1030075fdc109e830c735ce32a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∨ (p2 x1)) ∧ ¬ ((p1 x1) ∧ (p2 x1))))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r93469d686bed342481e40a9b8c0b85d973c1fe4d09d1a2fd4d59a5eab6c65528 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x3 x1 x2) → (p4 x1)))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem r93632ffa8711c62bf505afaf386f264b99da498bb77767df217f00f931c8b2eb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ ((p2 x1 x2) ∨ (x2 = x1)))))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p0 x4)) → ((p1 x3 x4) → (∃ x5, (p2 x3 x5) ∧ (p2 x5 x4))))) ∧ (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → ((p1 x6 x7) ↔ ((¬ (p2 x6 x7)) ∧ (¬ (x7 = x6)) ∧ (∃ x8, (p2 x6 x8) ∧ (p2 x8 x7))))))) ↔
    (∀ x9, (((p0 x9)) → (∀ x10, (p1 x9 x10) ↔ (((∃ x11, (p2 x9 x11) ∧ (p2 x11 x10)) ∧ ¬ (p2 x9 x10)) ∧ ¬ (x10 = x9))))) := by grind

theorem r9399b728456983b649c0da10344d1d9bc94391c03b25ca68d04955b0f42f2651 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (∀ x3, (p1 x1 x3) ↔ False))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r93a94a631043f1a57a449e6c42a584adcaec224b61856b3b732cdd358ec38b2b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x1 x2) ∧ ¬ (p2 x2))) → (∃ x3, (((p3 x1 x3)) ∧ (p4 x3 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r93dbcd324eec3d94f7ee24fdb639212285f1493a5982cf763688a77fc0c0c1f4 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((∃ x2 : Nat, 0 ≤ x2 ∧ (p1 x2 x1)) → (∃ x3 : Nat, x3 ≤ 0 ∧ (¬ (p1 x3 x1)))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by simp <;> grind

theorem r94004b27cf4f9e2e45cec02c55a0c14946da1438b24344c01e9a0c64117e4235 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p4 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3 x4, ((x3 = x2) ∧ (p2 x1 x3 x4))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, (p2 x5 x6 x7)))) := by grind

theorem r940ceb415fac6e9c5372771593ca13cb84719b489d3ca2556e2759f8c12558e0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p2 x) (_h2 : ∀ x y z, p3 x y z → p0 y) (_h3 : ∀ x y z, p3 x y z → p4 z) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2)) → (¬ (∃ x3, (p3 x2 x1 x3) ∧ (p4 x3))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p3 x6 x4 x5)) ∧ (p4 x5)) → (p1 x4)) := by grind

theorem r942a1c17f70470b7510d4be8f5a1e5c4e23684c5458ffaaf14bfae2cfb81b08f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x2 x3) → (p4 x2 x1)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p2 x6)) → (p4 x5 x4)))) := by grind

theorem r94496e5642ae3edac9621da9d46b0acdad7db77df9708795c3442e6da0c462eb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3, (p1 x3) → (∃ x4, (p2 x1 x4) ∧ (p3 x4 x3))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem r94523b87f64e5af11bb09a332fba27f86852538970fdba8d4533f58a75c00e8b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x, p1 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p0 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p0 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((∃ x3, (p1 x3) ∧ (p2 x3 x2)) ∧ (p3 x1 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p2 x5 x6) ∧ (p3 x4 x6)) ∧ (p1 x5))))) := by grind

theorem r9469a7e31cb50979e4ee7c257337f493194caeef166e688c55e62c70368c8bf6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p3 y) (_h5 : ∀ x, p5 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p0 x2)) ∧ ((p1 x1 x2) ∧ (p2 x2)))) → (∃ x3, (((p3 x3)) ∧ ((p4 x1 x3) ∧ (p5 x3))))))) ↔
    (∀ x4 x5, (((p2 x4) ∧ (p1 x5 x4)) → (∃ x6, ((p4 x5 x6) ∧ (p5 x6))))) := by simp <;> grind

theorem r94b4ebd640da1acd59ce8c39905f45e4196c23ad2b896c67ab54a7aff5f3f8eb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (¬ (∃ x1 x2 x3, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p0 x2)) ∧ (p2 x3)) ∧ ((p3 x3 x1) ∧ (p3 x3 x2))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem r94cb2585cee0a7282908e8d3c69e99a73dca91e98ecddec41f722629b1216754 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p2 x → (p7 x)) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, (((p2 x3)) ∧ (p3 x2 x3)))))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p3 x6 x5)) ∧ (p2 x5)))))) := by grind

theorem r94f5ea587dd4c3b205e0da6ca8219513136919df4d8141c7fa3935588d2e29e2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p2 x)) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p1 x1 x2) → ((p2 x2) ∧ ¬ (p3 x2))) ∨ (∀ x3, (p1 x1 x3) → ((p2 x3) ∧ ¬ (p4 x3)))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p3 x5)))) ∨ (¬ (∃ x6, ((p1 x4 x6) ∧ (p4 x6))))))) := by grind

theorem r9575e439ca69f6fa6856df920e2e9da26e84b7058393bccfc27edea6394234e1 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) (_h1 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((¬ (p1 0 x1)) ∧ (¬ (p2 0 x1))))) ↔
    (¬ (∃ x2, ((p1 0 x2) ∨ (p2 0 x2)))) := by grind

theorem r95938cf2ad0740c37153feb38bd129910003d996b882f5f848db1d61f69ac908 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1, (p0 x1) ↔ ((p1 x1) ∧ ¬ (∃ x2, (p1 x2) ∧ (p2 x1 x2)))) ↔
    (∀ x3, (((p1 x3)) → ((p0 x3) ↔ (¬ (∃ x4, (p2 x3 x4)))))) := by grind

theorem r9613a2e5499b01a0754dde27d3d29ae3d7ebc1d1f3e878d3722cec026b337dcc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1 x2, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2)) → (¬ (p3 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p1 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p3 x8 x7) → (p1 x8))))) := by grind

theorem r961e52e7fbedbc8b6366be5803c9cbcd509512cce060e65687655d030a33399f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x ∨ p3 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p0 y) (_h3 : ∀ x, p2 x → (p0 x)) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (((∀ x2, (p1 x1 x2) ↔ False) → (p2 x1)) ∧ (¬ (∀ x2, (p1 x1 x2) ↔ False) → (p3 x1))))) ↔
    ((∀ x3, (((p3 x3)) → (∃ x4, (p1 x3 x4)))) ∧ (∀ x5, (((p2 x5)) → (¬ (∃ x6, (p1 x5 x6)))))) := by grind

theorem r965e1f168fb0f222c13eb5589fdced87ef9169d39d76bda4b05803516033e33b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False)) → (∀ x3, ((p1 x1 x3) ∧ ¬ (p2 x3)) ↔ False)))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r971d20b232abe3a8ec3bac7df78049e2ec91300c2f7e58ed8eccd5aefd62f104 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, ((p0 x1) ∧ (p1 x1)) ↔ (p0 x1)) ↔
    (∀ x2, (p0 x2) → (p1 x2)) := by grind

theorem r97c295e3f3a7087af7aaf81552c30c068b0163bc962e973f5c2d2178bc196a82 {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 0 x2))))) ↔
    (¬ (∃ x3, (p1 0 x3))) := by grind

theorem r97c387e9d6c8916962a4927e1d7815351e0a4d84d38243deba17867be4db68ac {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x3 x1 x2) → (p4 x1)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem r97c7b2205adec378f29a09c292237041b6fe8c2a6043b624692220fce80d95f4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3) ∧ (p1 x4)) → (((p2 x1 x3) ∧ (p2 x2 x3) ∧ (¬ (x1 = x2)) ∧ (p2 x1 x4)) → (¬ (p3 x2 x4))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (∃ x6, (((∃ x7, (p2 x5 x7) ∧ (p2 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p2 x5 x8) ∧ (p3 x6 x8))))))) := by grind

theorem r97d9019116f7b3a500866cc2af7178cf95ddbdb21dd0510fb72cd7d5e6c51c35 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x1 x3) ∧ (p4 x3 x2) ∧ (¬ (p5 x2)))))) ∨ (p5 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r9867ea004cef9ddfd1ff788bbae2d112dc52dfc62fb6d744c634c660750caea7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (p0 x1) → (∃ x2, (p1 x2) ∧ (p2 x2 x1))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p2 x4 x3) ∧ (∀ x5, (p2 x5 x3) → x5 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r986e9984d9c90b53c899088bcf697157da42687fe12725a3b18f63d932d50725 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2 x1)) → (∀ x3, (((p1 x2 x3)) → (p0 x3))))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p0 x5))) → (∀ x6, (p1 x4 x6) → (p0 x6)))) := by grind

theorem r98863e5d95545b68ac30899b1f278ef8a61d28c79768489a4973b34294c5707a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → (¬ (p3 x2 x1)))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (((p2 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p3 x8 x7) → (p2 x8))))) := by grind

theorem r98bb2d3374d620c388a794f1d3fb8c8f5694fc6bf1c741531071d45b9a01bf72 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ ((p2 x1 x3) ∧ (p2 x3 x2) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)) ∧ (¬ (p2 x1 x2)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r98d245abd196442664212da88d809e13f994525cbeee2174d1ecee958adbe029 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x3, (p2 x3 x1) ∧ (∀ x4, (p2 x4 x1) → x4 = x3)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5) ∧ (∀ x7, (p2 x7 x5) → x7 = x6)))) := by grind

theorem r990f8df8e2ebfa5db198ac7766b93e987e8c8fe3f1ab896ba1c3a32d994a812e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (p3 x2)))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (((p1 x4)) ∧ ((p2 x4 x3) ∧ (p3 x4))))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem r995b5b5fe977d493edfd047c79429329076f3c2b416d352597f6c342f008106b {U : Type} (p0 : U → U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p5 y) (_h2 : ∀ x y z, p1 x y z → p5 x) (_h3 : ∀ x y z, p1 x y z → p3 y) (_h4 : ∀ x y z, p1 x y z → p2 z) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p2 x → ¬ p3 x) (_h7 : ∀ x, p2 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1, ((∃ x2, (∃ x3, (∃ x4, (p0 x1 x4) ∧ (p1 x4 x2 x3)) ∧ (p2 x3)) ∧ (p3 x2)) ∧ (p4 x1)) ↔ (p4 x1)) ↔
    (∀ x5, (((p4 x5)) → (∃ x6 x7, (∃ x8, (p0 x5 x8) ∧ (p1 x8 x6 x7))))) := by grind

theorem r999849e1c9d4ae784f0f59f944662c339f4bbcdfcfe107def737628a10fb6a8e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p4 x y → p3 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → (((p2 x1 x2) ∧ (p2 x1 x3) ∧ (∃ x4, (((p3 x4)) ∧ ((p4 x4 x2) ∧ (p4 x4 x3))))) → (x2 = x3)))) ↔
    (∀ x5 x6, (((p3 x5) ∧ (p0 x6)) → (∀ x7, ((p4 x5 x7) ∧ (p2 x6 x7)) → (∀ x8, ((p4 x5 x8) ∧ (p2 x6 x8)) → x8 = x7)))) := by grind

theorem r9a0be370e73995d3e51e603c0a5fbc6b994b846d807f9703244dd321a2e1215e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((¬ (p1 x1)) → (p2 x1)) ∨ ((¬ (p2 x1)) → (p1 x1))))) ↔
    (∀ x2, (p0 x2) → ((p1 x2) ∨ (p2 x2))) := by grind

theorem r9a36865af267792daf48c762ebd07d905bb0b41568faf8ecaf35f24dc502c519 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x5 x6, (((p1 x1 x5) ∧ (p1 x1 x6)) ∧ (x5 = x6 ∨ Walk (fun x2 x3 => (∃ x4, ((p2 x1 x2) ∧ (p3 x2 x4)) ∧ ((p2 x1 x3) ∧ (p3 x3 x4)))) x5 x6)) → (x5 = x6)))) ↔
    (∀ x7 x8 x9, (((p0 x7) ∧ (p1 x7 x8) ∧ (p1 x7 x9) ∧ (x8 ≠ x9)) → (¬ (Walk (fun x10 x11 => (∃ x12, ((p2 x7 x10) ∧ (p3 x10 x12)) ∧ ((p2 x7 x11) ∧ (p3 x11 x12)))) x9 x8)))) := by grind [→ endpoints]

theorem r9a61dce4ed8fba0dd2dc8a988eeacb65206a6e10cf8eb1abbf866d6e54c7fcf2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (∀ x4 x5, ((p1 x4) ∧ (x5 = x1)) → (x4 = x5 ∨ Walk (fun x2 x3 => (p2 x2 x3)) x4 x5)))) ∧ (∀ x6, (((p0 x6)) → (∃ x7, (((p0 x7)) ∧ ((p2 x6 x7) ∨ (p3 x6)))))) ∧ (∀ x8 x9, (((p0 x8) ∧ (p0 x9)) → ((∃ x10, (((p0 x10)) ∧ ((p2 x10 x8) ∧ (p2 x10 x9)))) → (x8 = x9)))) ∧ (∀ x11, (((p0 x11)) → (¬ (∀ x12 x13, ((p3 x12) ∧ (x13 = x11)) → (p2 x12 x13)))))) ↔
    ((∀ x14, ((((p0 x14) ∧ ¬ (p3 x14))) → (∃ x15, (p2 x14 x15) ∧ (∀ x16, (p2 x14 x16) → x16 = x15)))) ∧ (¬ (∃ x17, (∃ x18, (p3 x18) ∧ (p2 x18 x17)))) ∧ (∀ x21, (p0 x21) → (∃ x22, (p1 x22) ∧ (x22 = x21 ∨ Walk (fun x19 x20 => (p2 x19 x20)) x22 x21)))) := by grind [→ endpoints]

theorem r9a85fa40e28bd88d239b9b5f7464fc48eacf6e2c6a818e686e62d31790726414 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p4 y) (_h3 : ∀ x y z, p2 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, ((p0 x1) ∧ (p1 x2)) → (∃ x3, (p2 x1 x2 x3) ∧ (p3 x3))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, (p2 x4 x5 x6)))) := by grind

theorem r9aa1d6c1d91a6f2113c85001955bd162415b87cce4737c26e357fd7e19c786a4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ ¬ (p2 x1 x2)) ∧ ¬ (x2 = x1))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r9afa18d8d65cbf401ad8996e1768d40dda4acd463cc5b491dcf1631e3d814a92 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (¬ (∃ x3, (x3 = x1))))) ↔
    (¬ (∃ x4 x5, (p1 x4 x5))) := by grind

theorem r9b14047c5184af6befe09a590755a331be76c3f9cdb3064a3cce65ccc3eb459f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1) ∧ (p3 x2 x1)) → (∀ x3, (p3 x2 x3) → (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r9b64cf67fa6d4502f7846eee64aac8dcc9da1e04086e1293002ccfcdf1abf56f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∀ x3, (p2 x1 x3) → (p1 x3)) ∨ (∀ x4, (p2 x1 x4) → ((p3 x4) ∧ ¬ (p1 x4)))))))) ↔
    (∀ x5, (((∃ x6, (p2 x5 x6) ∧ (p1 x6))) → (∀ x7, (p2 x5 x7) → (p1 x7)))) := by grind

theorem r9b6b9fbcea4ca09da74cd553ff0ed3a0c9cfbef73ba04c3523a6775023567062 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) → (p2 x1)) ∧ ((∀ x3 x4, (p0 x3 x4) → (p3 x3) ∧ (p1 x4)) ∧ (∀ x4, (p1 x4) → (∃ x5, ((p3 x5) ∧ (p0 x5 x4)))))) ↔
    ((∀ x6, (((p1 x6)) → (∃ x7, (p0 x7 x6)))) ∧ (∀ x8, (((p1 x8)) → (∀ x9, (p0 x9 x8) → (p2 x9))))) := by grind

theorem r9b7cb35ff53cb1e71585aa7db7716530c041c8deca2277e3fc9e6be2d616023b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) :
    (¬ (∃ x1 x2, ((p0 x1 x2) ∧ (p1 x2)))) ↔
    (¬ (∃ x3, ((∃ x4, (p2 x4) ∧ (p0 x4 x3)) ∧ (p1 x3)))) := by grind

theorem r9b8a45c073f9f36417e9f460e074682c34f8386c057977f26f4c0f95b609d2a8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (∀ x3, (((p3 x3)) → ((p2 x3 x1) → (p1 x3))))))))) ↔
    ((∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p2 x7 x6) → (p1 x7))))) := by grind

theorem r9bb38f00eb21287579d6c3a8b6f843e4bb004bb9bf2b4056446eb91df9c30ec3 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, ((∃ x3, (p0 x1 x3) ∧ (p0 x2 x3)) ∧ ((p1 x1) ∧ (p1 x2))) → (x1 = x2)) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p1 x5) ∧ (p0 x5 x4)) → (∀ x6, ((p1 x6) ∧ (p0 x6 x4)) → x6 = x5)))) := by grind

theorem r9bc9f5526bfd8836c07a87c738a018e2e42dbeb3795657b80598fd22912fda69 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x4, (p0 x4) → (∃ x5, (p1 x5) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (p2 x3) ∧ (p3 x1 x3 x2)))) x5 x4))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p2 x10)) ∧ (p3 x8 x10 x9))))) x7 x6))))) := by grind [→ endpoints]

theorem r9bfae005b9b738f64c0ee76219cabc20d451023435fe67b37008c5df833ffe25 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((∀ x3, (p2 x2 x3) → (x3 = x1)) ∨ (∀ x4, (p2 x2 x4) → (p3 x4))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by grind

theorem r9c1a2abc2c0fa2c2b93b7f471d9aeed70f1d49741402f4ee2b0d8ed232192c84 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (x2 = x1) ↔ False))) ↔
    (¬ (∃ x3, (p0 x3))) := by grind

theorem r9c27a3b15631256583be97e0d03142bb717c3c70906e72574c69dce62bead976 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (True ∧ ¬ (p1 x1 x2))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)))) := by grind

theorem r9c8699034963654102fa5e2dafc673995bd3fce00945668dbcfa9f5b80678f46 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((p2 x3) ∧ (p3 x3 x1) ∧ (p3 x3 x2)) → (x1 = x2)))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (p3 x4 x5) → (∀ x6, (p3 x4 x6) → x6 = x5)))) := by grind

theorem r9c86a7d67f9f94ceb73ab137094e18368a69e4c2dc981a53bbd9382a6a0c68a3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p4 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p4 x → (p0 x)) (_h6 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∧ (∃ x2, ((p2 x1 x2) ∧ (p3 x2)))) → (p3 x1)))) ↔
    (∀ x3, (((p1 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p3 x4))) → (p3 x3)))) := by grind

theorem r9ca958022eae8ed402f8bd788f96756a8da23f1163220dc0786117d79122bd1d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∧ ¬ (p2 x1)) ∨ ((p2 x1) ∧ ¬ (p1 x1))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem r9cbbc21828f187006942e8f38687b4a501c1bc7cc9b799a352dde11f244d327f {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x, p1 x → (p2 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (∃ x3, ((p0 x3 x1) ∧ (p1 x3)) ∧ ((p0 x3 x2) ∧ (p1 x3))) → (x1 = x2)) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p0 x4 x5) → (∀ x6, (p0 x4 x6) → x6 = x5)))) := by simp <;> grind

theorem r9d128790f86cffece69658430b612ff40c9d67052a52ceb2947d07ed1585827f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2)) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem r9d73e47ff36670b3920d8698eaf5a6d437fd6cf0203ae14104126a42101a72a9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ (p1 x2 x1))))) ∧ (∀ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)) → (x3 = x4))) ↔
    (¬ (∃ x5 x6, ((p1 x5 x6) ∧ (p1 x6 x5)))) := by grind

theorem r9d7501a38e95c10ceaacd6b40af0ec64a24bf0cbb0cfe45012223ffa0e3f720a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, ((∃ x4, (p2 x2 x4) ∧ (p3 x4 x3)) ∧ (x3 = x1))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem r9da9654e2e5920b6f84f74dc13cc9c8cc1b8b3c05437dc62e8127ae047fdc8e5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, (p0 x2) ∧ (p1 x1 x2)) → (p2 x1)) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p1 x4 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem r9dd6e63e98ed6ae1a8b3271116a5fbb057a76ef72010803b9083ea4115afca5b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p5 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x y, p3 x y → p2 x) (_h4 : ∀ x y, p3 x y → p4 y) (_h5 : ∀ x, p2 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p2 x → ¬ p4 x) (_h8 : ∀ x, p2 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((∃ x3, ((p1 x1 x3) ∧ (p2 x3)) ∧ (p3 x3 x2)) ∧ (p4 x2)) ↔ (p4 x2)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p4 x5)) → (∃ x6, ((p1 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r9de149be7ca6069a355d26b111a3a91ac3d2d49f07d9669eebbde83778fcc116 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (p2 x1)) ↔ (p2 x1)) ↔
    (∀ x3, (((p2 x3)) → (∃ x4, (p0 x3 x4)))) := by grind

end Certified
