import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r004da4658f1b750faa31dc39977080b6fb775e8af94b29f511d8c57ce245a090 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p5 y) (_h4 : ∀ x, p3 x → (p5 x)) (_h5 : ∀ x, p4 x → (p0 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p1 x1 x2))) → (¬ (∃ x3, ((p2 x1 x3) ∧ (p3 x3))))))) ∧ (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p4 x5)))) → (¬ (∃ x6, ((p2 x4 x6) ∧ (p3 x6)))))))) ↔
    (∀ x7, (((p0 x7)) → ((¬ (∃ x8, ((p1 x7 x8) ∧ (p4 x8)))) → (¬ (∃ x9, ((p2 x7 x9) ∧ (p3 x9))))))) := by grind

theorem r00682aa5e0af569a61864c1526e6bce1c4dcd9807fc4ab49f2d92a2da834da97 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, ((p0 x1) ∧ (∃ x2, (p1 x2) ∧ (p2 x2 x1))) ↔ (p0 x1)) ↔
    ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by grind

theorem r007f7f059fbc59d2537358ae86cc450111af2edf0031567772badc3925747fe5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ (((p2 x1 x3) ∧ ¬ (p2 x1 x2)) ∧ (p2 x3 x2) ∧ (¬ (x1 = x2)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r0093610020d3d5080c1086335a6c42da14074dcc368d0e41c628435e412f04ce {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∃ x1, (((p0 x1)) ∧ (∃ x2, (((p1 x2)) ∧ (x1 = x2)) ∧ (∀ x3, (((p1 x3)) ∧ (x1 = x3)) → x3 = x2)))) ↔
    (∃ x4, (p1 x4)) := by grind

theorem r011be66b58add036a66d751eb2d1533178185776fc3a48520a0264829719deba {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x, p3 x → (p1 x)) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, (∃ x3, (p1 x3) ∧ (p2 x1 x3 x2)))) ∨ (∃ x4, ((p3 x4) ∧ (p4 x4 x1)))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p2 x5 x6 x7)) → (∃ x8, ((p3 x8) ∧ (p4 x8 x5)))))) := by grind

theorem r0143ac1935669019b0525185da23840db0b3e32e5c92c57efd154b3d31d6aa7f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (p3 x1)))) ∧ (∀ x3, (∃ x4, (p2 x3 x4) ∧ (p1 x4)) → (p3 x3))) ↔
    (∀ x5 x6, (p2 x5 x6) → ((p3 x5) ∧ (p1 x6))) := by grind

theorem r015e1c084c29f0cd842ad4e79a363dd6d9bd09aa5f6bf20c9eac702b3412a918 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p1 x1 x2) → (p2 x2)) ∧ (∀ x3, (p1 x3 x1) → (p3 x3))))) ↔
    (∀ x4 x5, (p1 x4 x5) → ((p3 x4) ∧ (p2 x5))) := by grind

theorem r017936c4305f30ff6d8ac0c63cf48975deb51be0d054fc9bf94d069bd92d98ae {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p2 x → ∃ y, p3 x y) (_h4 : ∀ x y z, p3 x y → p3 x z → y = z) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p2 y) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((∀ x4, (p3 x3 x4) ↔ (x4 = x1)) ∧ (p4 x2 x3)))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p4 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem r0199b424c778b0882fcc4d042bf30743dd8d439616ab09763b7b98b214013ba0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (p3 x3) → (∃ x4, (p0 x4) ∧ (p1 x4 x3)))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem r019b6a03c119b6f686fcc0c83f97759891eef1e03ad77ef7c117dbbf4b6960c9 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p0 x3) ∧ (x2 ≠ x3)) → ((∃ x4, (p1 x1 x2 x4)) → (¬ (∀ x5, (p1 x1 x2 x5) ↔ (p1 x1 x3 x5))))))) ↔
    (∀ x6 : Nat, 0 ≤ x6 → (∀ x7, (((p2 x7)) → (∀ x8, (p1 x6 x8 x7) → (∀ x9, (p1 x6 x9 x7) → x9 = x8))))) := by simp <;> grind

theorem r01b70ceab7aca5065765c1770133a4390a7f4fb67caa7bc3dff7871d1d7e33d6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((∀ x4 x5, (((x4 = x1) ∧ (x5 = x2)) ∨ ((x4 = x1) ∧ (x5 = x3))) → (p1 x4 x5)) → (x2 = x3)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p1 x6 x7) → (∀ x8, (p1 x6 x8) → x8 = x7))))) ↔
    ((∀ x9 x10, (p1 x9 x10) → (p0 x9) ∧ (p0 x10)) ∧ (∀ x9, (p0 x9) → (∀ x11, ((p0 x11) ∧ (p1 x9 x11)) → (∀ x12, ((p0 x12) ∧ (p1 x9 x12)) → x12 = x11)))) := by constructor <;> intro h <;> grind

theorem r01db8dcf0807bfe196c5f541a11ae11fae22cd57e6e7478e33e7912e16de53f1 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x2)) → (∀ x3, (p1 (x1 + 1) x2 x3) ↔ (p1 x1 x2 x3))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5 x6, (p1 (x4 + 1) x5 x6) ↔ (p1 x4 x5 x6))) := by grind

theorem r01e30bb168a0081281dc96b7257b97b12155399b4e78774553e4543bf081a7c5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x1 x3 x2) → (p4 x3)))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem r023d8f03c66db7706dcfbef7d243b985fa351c2fbdc2a0db290497d0d4accb93 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p5 y) (_h4 : ∀ x y, p4 x y → p5 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r024a2efa904eeca0bf214e50e6ff13197c8b90391559a90c316143a5387b7273 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p7 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p4 x → (p7 x)) (_h4 : ∀ x y, p5 x y → p1 x) (_h5 : ∀ x y, p5 x y → p2 y) (_h6 : ∀ x, p6 x → (p2 x)) (_h7 : ∀ x, p7 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p7 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p2 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p2 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1 x2) ∧ (p4 x1) ∧ (p5 x2 x3)) → (¬ (p6 x3))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p4 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p5 x6 x5)) ∧ (p6 x5)))))) := by grind

theorem r0283ad21042bae675508d9e658c81531d1ab0dfe6f887f424664dd2321bc84c0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2) ∧ (p2 x2)) → (∃ x3, ((p3 x1 x3) ∧ (p4 x3)))))) ↔
    (∀ x4 x5, (((p2 x4) ∧ (p1 x5 x4)) → (∃ x6, ((p3 x5 x6) ∧ (p4 x6))))) := by simp <;> grind

theorem r029a9e05497305b35eae7bca213e4848ed7e883415cdb51818d335c48b3031ad {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p2 x) (_h6 : ∀ x y, p5 x y → p2 y) (_h7 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∀ x2, (((p2 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x2 x1) → ((p4 x3 x1) ∧ (p5 x2 x3))))))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p1 x5)) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r02cb28f40c78ddafb91eabf98d2fbe43cd8b43291fed0a51548ecbab6f3791cf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p5 x)) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, (((p1 x2)) ∧ (p2 x1 x2)))) → (¬ (∃ x3, (((p3 x3)) ∧ (p4 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p1 x5)))) → (¬ (∃ x6, ((p4 x4 x6) ∧ (p3 x6))))))) := by grind

theorem r02e47ee59cf3b92740b5af9c4bf006cd5e2cda74c17607605264435adb377636 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (((p1 x2)) → ((¬ (p2 x2)) → (¬ (p3 x2 x1))))) ∧ (∃ x3, (((p1 x3)) ∧ (p3 x3 x1)))))) ↔
    ((∀ x4, (((p0 x4)) → (∃ x5, (p3 x5 x4)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p3 x7 x6) → (p2 x7))))) := by grind

theorem r0337884d9290075c469df4456d03608e17126bed1e31b0a73527352e76b4d70b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x1 x3 x2) → (p4 x3)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem r03518ad0911a4d44fc4c12de1a3a464eb2923ec9a2a565fdf3bc00a69fea3922 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((x3 = x1) ∧ (x4 = x2)) ∨ ((x3 = x2) ∧ (x4 = x1))) → (p1 x3 x4)))) ∧ (∀ x5, (((p0 x5)) → (∀ x6, (p0 x6) ↔ (p1 x5 x6))))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ ((p0 x7) ∧ (p0 x8))) := by grind

theorem r035a5969fa4f68858c91050cdad58db864b5679e20bcc6b35ce946d815a522d0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (x1 = x2)) ↔ (p2 x1 x2)))) ↔
    (∀ x3, (((p1 x3)) → (∀ x4, (p2 x4 x3) ↔ ((p0 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem r03913428a2bafed7d8a91a15f9e3a7305b34701af6e2db8974710f271539e731 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2) ∧ (p3 x1 x2)) → (∀ x3, (((p1 x3)) → ((p3 x1 x3) → (p2 x3))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r03b9959cbbc00c5437db5ace9204b2e79c2c9cf3edd9a06a9b91185ccd206ea2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → ∃ y, p1 x y) (_h3 : ∀ x y z, p1 x y → p1 x z → y = z) (_h4 : ∀ x, p2 x → (p5 x)) (_h5 : ∀ x y, p3 x y → p4 x) (_h6 : ∀ x y, p3 x y → p0 y) (_h7 : ∀ x, p4 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p0 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((p1 x2 x1) ∧ (p2 x2))) → (∃ x3, ((p3 x3 x1) ∧ (p4 x3)))))) ↔
    (∀ x4, (((p2 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p4 x5))))) := by simp <;> grind

theorem r03bab815bc20d03d318e5ac3a7c43dac7625aaa6237aec6555c228905adc8b01 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p2 y) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p2 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x1 x4) ∧ (p3 x1 x3) ∧ (p4 x2 x3) ∧ (p4 x2 x4)) → (x3 = x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, ((p3 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p3 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem r03bf533e188dc42fd8124d441ac4719c18602474cf1a141c51c8c7338a3ff698 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((∃ x3, (((p0 x3)) ∧ (p1 x1 x3))) ∧ (∃ x4, (((p0 x4)) ∧ (p1 x2 x4)))) → (¬ (p1 x1 x2))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r03c118fd5e1feec9ba16e528788fc92203a54925b2820fc164674a5fe46aba7e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ ((p2 x1 x3) ∧ (p2 x3 x2) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x2 = x3)) ∧ (¬ (x1 = x2)) ∧ (¬ (x1 = x3)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r03d103416533fd40c4fd4a41778dea7014c439ce1c7066af9c53b67d2dc707d1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → ((∀ x4 x5, (((x4 = x2) ∧ (x5 = x1)) ∨ ((x4 = x3) ∧ (x5 = x1))) → (p2 x4 x5)) → (x2 = x3)))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, ((p1 x7) ∧ (p2 x7 x6)) → (∀ x8, ((p1 x8) ∧ (p2 x8 x6)) → x8 = x7)))) := by constructor <;> intro h <;> grind

theorem r03ea6f637f79a7661e7ac0abeedd4b31acb4314a5bf436be80f793caabba3f97 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x2 x1) → (p1 x1 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r040f2b38f6af47d936bf369e4fe49616e6614ca2be3c2b7c0108637dd8bd3dc7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, (p0 x1) ↔ ((p0 x1) ∧ ¬ (p1 x1))) ↔
    (¬ (∃ x2, (p1 x2))) := by grind

theorem r04193b4917693a8498c6d48eb0d2285314c3326f1360b93eb779ba85b50f3876 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (¬ (∃ x3, (∃ x4, (p1 x1 x4) ∧ (p1 x4 x3))))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r0429bab2dd0335fe57201987d018ca593365374e78ce030d66ccd50388fb30a5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (p3 x2)) ∨ (∃ x3, (((p0 x3)) ∧ (∃ x4, (p4 x1 x4) ∧ (p5 x4 x2))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, ((p2 x5 x6) ∧ ¬ (p3 x6)) → (∃ x7, (p4 x5 x7) ∧ (p5 x7 x6))))) := by grind

theorem r04ee1109b9b82f98351f569c93c2f6a20d9cdf08213c1196e725893a26006b1a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x4, (p1 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1))))) ∧ (∀ x5, (((p1 x5)) → ((¬ (∃ x8, (p1 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))) → (p0 x5))))) ↔
    (∀ x9, (((p1 x9)) → ((p0 x9) ↔ (¬ (∃ x10, (p2 x10 x9)))))) := by grind [→ endpoints, ← Walk.edge]

theorem r05499ed9be2c2e3f6a51a8d24b35f13fd6521422d7b89a5d24206923dab03f36 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → (∃ x3, (((p0 x3)) ∧ (∀ x4, ((p3 x1 x4) ∧ ¬ (p2 x4)) → (∃ x5, (p4 x1 x5) ∧ (p5 x5 x4))))))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, ((p3 x6 x7) ∧ ¬ (p2 x7)) → (∃ x8, (p4 x6 x8) ∧ (p5 x8 x7))))) := by grind

theorem r056c95291db554460c1fb4687db64757587a92af5503979e8ba3dee48a58b806 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x, p1 x → (p2 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (∃ x3, ((p0 x3 x1) ∧ (p1 x3)) ∧ ((p1 x3) ∧ (p0 x3 x2))) → (x1 = x2)) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p0 x4 x5) → (∀ x6, (p0 x4 x6) → x6 = x5)))) := by simp <;> grind

theorem r05997f0c990b91be8df25ecf7d9f67d6921aa00246d862a11234edac7793eb60 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x2)) → (p1 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p1 x4))) → (p1 x3)))) := by grind

theorem r05fb32342d898d0c4e69271d946e5f67b9029c784b801d1d3040682434a5415e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, ((p0 x1) ∧ (p1 x1)) ↔ False) ↔
    (¬ (∃ x2, ((p0 x2) ∧ (p1 x2)))) := by grind

theorem r06367b845d05a9ab211f28bbf22f12a350d5c22cde3536fd63b009201e5cc755 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (x3 = x4))))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (p1 x5 x5)))) := by grind

theorem r06b0b2400ab88fc2b66199444716f1073832c994736d251184106dba88106baa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (¬ (¬ (∀ x3, (p2 x1 x3) → (p1 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem r06bf559b631596f3c9b1fc71942116479093244ebb467b5166eadfdb36c973a4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x3)) ∧ (∃ x4, (p3 x1 x4) ∧ (p4 x4 x2)))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem r06fef9dfbf88c37e8683beacf511f43077b489b69cf5ccfb7ece3aee02c08d00 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∃ x1, (((p0 x1)) ∧ True) ∧ (∀ x2, (((p0 x2)) ∧ True) → x2 = x1)) ↔
    (∃ x3, (p0 x3) ∧ (∀ x4, (p0 x4) → x4 = x3)) := by grind

theorem r0764d3d4fac5013be68718c5f629b597314596b491a0a475c2a995425f7c98b8 {U : Type} (p0 : U → U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p4 y) (_h2 : ∀ x y, p1 x y → p4 x) (_h3 : ∀ x y, p1 x y → p5 y) (_h4 : ∀ x, p4 x → ∃ y, p1 x y) (_h5 : ∀ x y z, p1 x y → p1 x z → y = z) (_h6 : ∀ x, p2 x → (p5 x)) (_h7 : ∀ x, p3 x → (p5 x)) (_h8 : ∀ x, p5 x → (p2 x ∨ p3 x)) (_h9 : ∀ x, p2 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, ((∃ x3, (p0 x1 x3) ∧ (p1 x3 x2)) ∧ (p2 x2)) → (x1 = x2)) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (∃ x6, (p0 x4 x6) ∧ (p1 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by simp <;> grind

theorem r07b56ac4707cad263e2048eeee879900a6298ef4628c371b4a73cccc64cdfe5e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ (p4 x1 x3))))) ∨ (p5 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p4 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r07e34721616419282dc6e95c689ccd60465909818ec39a30cc2956117d698cef {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (∀ x3, (p0 (x1 + 1) x3) ↔ ((p0 (x1 + 1) x3) ∧ ¬ (x3 = x2))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (¬ (∃ x5, ((p1 x4 x5) ∧ (p0 (x4 + 1) x5))))) := by grind

theorem r07e356aec647c50fc0365f92e01fdf52f9c0cbe9e85e010f01a09c9b04dbadc0 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1 x2) ∧ (p1 x2)) → (∀ x3, ((True) → ((p0 x1 x3) → (p1 x3))))))) ↔
    (∀ x4, (((∃ x5, (p0 x4 x5) ∧ (p1 x5))) → (∀ x6, (p0 x4 x6) → (p1 x6)))) := by grind

theorem r07fd935e93be1a5701afd48d9c02973490bfa80ec5ad79aef2ebf9dc539a8301 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False) ∨ (∀ x3, ((p1 x1 x3) ∧ (p2 x3)) ↔ (p1 x1 x3))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r08122b4ca1bdb2d0302ed09697c15870e5b572413a9d3fd92a889237ed9c352f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p2 x → (p5 x)) (_h4 : ∀ x, p3 x → (p7 x)) (_h5 : ∀ x y, p4 x y → p6 x) (_h6 : ∀ x y, p4 x y → p7 y) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x1) → (¬ (∃ x3, ((p3 x3) ∧ (p4 x2 x3))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p4 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem r0818164bed1f634fa7ee10c4db682aeedf1fdc1fea5273a9f560e1822c562e48 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x2 x1) → (p1 x1 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r081d5487e89ee18492dc5fcd06e0eb770e4f24f053359ee5f720609b8923cc40 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x2, (((p0 x2)) → (¬ (p2 x1 x2))))))) ∧ (∀ x3, (((p0 x3)) → ((∀ x4, (((p0 x4)) → (¬ (p2 x3 x4)))) → (p1 x3))))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) ↔ (¬ (∃ x6, (p2 x5 x6)))))) := by grind

theorem r082cca4c7544a9d810c9b25bf57c47a058238b5154c54e365e9892b439ef846b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (¬ (∃ x2, (p1 x2 x1)))))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem r0858843f16465c8843b000c2c93a17665a0c3a11654a3f9cb9e4872b3d384fa3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ ((p1 x2) ∧ ¬ (p2 x2))) → (¬ (p3 x2 x1)))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem r08ce40075b8b4fa0672eaa2f9c5d2e885927909f90a51d18253e74a740e648db {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p4 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3 x4, ((x3 = x2) ∧ (p2 x1 x3 x4))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, (p2 x5 x6 x7)))) := by grind

theorem r0908072e0d936a9b48b451c06efe5f839b036d2d38d149fe94e8f9ed6cab4dbf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((x2 = x1) ∧ (p1 x2)))))) ↔
    (¬ (∃ x3, (p1 x3))) := by grind

theorem r090cf2c0aa19c31b9df1bc0be7910cb6efbd7e31d7a1273b6e241211e6f8b360 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p3 z) (_h3 : ∀ x, p0 x → ¬ p2 x) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2 x3, (p1 x1 x2 x3) → (p2 x2) ∧ (p3 x3)) ∧ (∀ x2, (p2 x2) → (∀ x4, ((p3 x4) ∧ (p1 x1 x2 x4)) → (∀ x5, ((p3 x5) ∧ (p1 x1 x2 x5)) → x5 = x4)))))) ↔
    (∀ x6 x7, (((p2 x6) ∧ (p0 x7)) → (∀ x8, (p1 x7 x6 x8) → (∀ x9, (p1 x7 x6 x9) → x9 = x8)))) := by grind

theorem r090e5eff785524ae71b9484b37b7ab477d8dd7f97f7e6c72721bd485181ebe6d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p1 x) (_h8 : ∀ x y, p5 x y → p1 y) (_h9 : ∀ x, p1 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → ((p2 x2 x1) → ((∃ x4, (p3 x2 x4) ∧ (p4 x4 x1)) ∨ (∃ x5, (p5 x2 x5) ∧ (p4 x5 x1)))))))) ↔
    (∀ x6 x7, (((p1 x6) ∧ ((p2 x6 x7) ∧ (p0 x7))) → (∃ x8, ((p3 x6 x8) ∨ (p5 x6 x8)) ∧ (p4 x8 x7)))) := by grind

theorem r096d0852c5564674a8b5771ec8da2e4c06e97abd17adc49aacd72e2aa3a7b7fd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x3 x1) → (¬ (p3 x3 x2))))) ↔
    (∀ x4, (((p2 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p1 x6))))))) := by grind

theorem r099524d7dd6279ff3fb5b4e25b05fd3282eb21b85335f6dd8d0a1982994a459a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((¬ (x1 = x2)) ∧ (¬ (p1 x2 x1)) ∧ (∃ x3, (p1 x2 x3) ∧ (p1 x3 x1))) ↔ (p2 x2 x1)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) ↔ (((∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)) ∧ ¬ (p1 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r09dddce77afaa05716cdcdf5c02963f3ff8fae6b260ea8426fd56289f855c6bc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p6 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p7 y) (_h4 : ∀ x y, p4 x y → p7 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p7 x → ∃ y, p4 x y) (_h7 : ∀ x y z, p4 x y → p4 x z → y = z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p2 y) (_h10 : ∀ x, p7 x → ∃ y, p5 x y) (_h11 : ∀ x, p6 x → (p1 x)) (_h12 : ∀ x, p0 x → ¬ p6 x) (_h13 : ∀ x, p1 x → ¬ p2 x) (_h14 : ∀ x, p1 x → ¬ p7 x) (_h15 : ∀ x, p2 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (∀ x4, (((p3 x1 x4) ∧ (p4 x4 x2)) ∧ (p5 x4 x3)) → (∀ x5, (((p3 x1 x5) ∧ (p4 x5 x2)) ∧ (p5 x5 x3)) → x5 = x4)))) ↔
    (∀ x6 x7 x8, (((p0 x6) ∧ (p3 x6 x7) ∧ (p3 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p4 x7 x9) ↔ (p4 x8 x9)) → (¬ (∃ x10, ((p5 x7 x10) ∧ (p5 x8 x10))))))) := by constructor <;> intro h <;> grind

theorem r0a09c4e5cc4961138db53cabdaa248aef91f93f9b9521b0fec48c79b451fd678 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3 x4, ((True ∧ True) → (((p3 x3) ∧ (p1 x4)) → (¬ (p2 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p3 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r0a0e73a8ec4e6a94e0039c5595bf6ab770e84e7a8eff93ec3c10a2f42e3b2f1c {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → (∀ x3, (p1 (x2 + 1) x1 x3) ↔ (p1 x2 x1 x3))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5 x6, (p1 (x4 + 1) x5 x6) ↔ (p1 x4 x5 x6))) := by grind

theorem r0a28559c23a3963043139e38103318f9d48d0d3f870f521708318c31b5309b77 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) :
    (∀ x1 x2, ((p0 x1) ∧ ((p1 x1 x2) ∧ (p2 x2))) ↔ (p1 x1 x2)) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p0 x3) ∧ (p2 x4))) := by grind

theorem r0aa0c6ea78366e09c97fa6c108b94d5eaa2e60b95e4ea4527ad681862d608539 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((p1 x2 x1) ∧ (p2 x2))))) ∧ (∀ x3, (p0 x3) → (∃ x4, (p2 x4) ∧ (p1 x4 x3)))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, ((p2 x6) ∧ (p1 x6 x5))))) := by grind

theorem r0abb5ef8940677bc5ec51ad3870b2819c282f4d2b54fd617522b213fd96fe45d {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (∃ x2, (p0 x2) ∧ (x2 = x1)) → (∃ x3, (∃ x4, (p1 x1 x3 x4) ∧ (p0 x4)) ∧ (p2 x3))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (p1 x5 x6 x7)))) := by simp <;> grind

theorem r0ac5ece025924f00c85de1b20233800e7c0177cc9e779c2783bb5613b0e4661a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((∃ x3, (((p0 x3)) ∧ (p1 x1 x3))) ∧ (p1 x1 x2)) → (¬ (∃ x4, (((p0 x4)) ∧ (p1 x2 x4))))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r0ac83b21814236a402a239da2eb961edd27a9678c5da7e46c145be7cba82c169 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p0 x3) ∧ (x2 ≠ x3)) → (¬ (∃ x4, ((p1 x1 x2 x4) ∧ (p1 x1 x3 x4))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((p2 x6)) → (∀ x7, (p1 x5 x7 x6) → (∀ x8, (p1 x5 x8 x6) → x8 = x7))))) := by grind

theorem r0acbe16f873569fe2eaaa54f1f8620bd464a765bea18b2c31241899b5ae85e0f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x2) ∧ (p2 x2 x1)) ∧ (¬ (∃ x3, ((p3 x3) ∧ ¬ (p1 x3)) ∧ (p2 x3 x1)))))) ↔
    ((∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4)))) ∧ (∀ x6, (((p0 x6)) → (∀ x7, (p2 x7 x6) → (p1 x7))))) := by grind

theorem r0af421dec2e1d4ab95eec2106c38f56ba1644992b57b9bea87e2f13e0e334e2a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((p1 x1 x2) ↔ (∃ x4, (((p0 x4)) ∧ ((p2 x1 x4) ∧ (p2 x4 x2) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem r0b06115e7f2c7e500b87027c718afe3a5098562448a2be729750644e44dfeca5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∀ x3, (p1 x1 x3) → (p2 x3)) ∧ (∀ x4, (p1 x4 x2) → (p3 x4))))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p3 x5) ∧ (p2 x6))) := by grind

theorem r0b348d7ce894c9d0d8d72bf113dd0f6590de70188709e3f3a29d0ecf166b5395 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p4 x)) (_h5 : ∀ x, p4 x → (p3 x ∨ p5 x)) (_h6 : ∀ x, p5 x → (p4 x)) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x2 x1) → (p2 x2 x1)))) ↔
    (∀ x3, (((p3 x3)) → (∀ x4, (p1 x3 x4) → (p2 x3 x4)))) := by grind

theorem r0b8b77be731f5bc82d2cc6740d746716cf0f2e520e05887c16a3460badb96ed7 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1, (((p0 0 x1)) → (∃ x2 : Nat, x2 ≤ 0 ∧ (¬ (p0 x2 x1))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p0 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p0 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem r0bb000a061d2dbd7b44f5f9ddaec12adf1e3967cf8e172c72620a506f9efa3e6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ↔
    (¬ (∃ x4, (((p0 x4)) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) := by grind [→ endpoints]

theorem r0bd29b71efb8cf345f2d7fc45517d04c19dd7559cf8254f200cdc260d4863275 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → (∃ x2 : Nat, x2 ≤ 0 ∧ (¬ (p1 x2 x1)) ∧ (∀ x3 : Nat, x2 < x3 ∧ x3 ≤ 0 → (p1 x3 x1))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by simp <;> grind

end Certified
