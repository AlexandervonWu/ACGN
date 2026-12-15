import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rbdf401db8e53b87726cd8917b653095499899b3d3baaa1c79e79d688ce5ccad8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ ((p4 x1 x3) ∨ (p5 x1 x3)))))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → ((p2 x4 x5) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ ((p2 x7 x8) ∧ (p1 x8))) → (∃ x9, ((p4 x7 x9) ∨ (p5 x7 x9)) ∧ (p3 x9 x8)))) := by grind

theorem rbe06574e4171f12ec1faea3c9aa6360ae341c3301a24248828ece0875edb07f0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p5 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p4 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2)) → (∃ x3, ((True) ∧ ((p2 x3 x2) ∧ (p3 x1 x3))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p3 x4 x6) ∧ (p2 x6 x5))))) := by grind

theorem rbe06700ef991dc680564f14fb0f2373bc3bc86fb5d9f2821813555e5a1a39ae1 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (¬ (∃ x3, ((p1 (x1 + 1) x3) ∧ (x3 = x2))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (¬ (∃ x5, ((p0 x4 x5) ∧ (p1 (x4 + 1) x5))))) := by grind

theorem rbe3200ebf08160cacacb7e5201648deca26338293d937466b12842ce7f38b937 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False)) → (∀ x3, (p1 x1 x3) → (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem rbe4a8bfb3d347ab8698aaadf2484af274d82cf40c5a4366935aec1d6494f7c9a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x, p3 x → (p0 x)) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3) ∧ (p1 x4)) → (((p2 x1) ∧ (p3 x2) ∧ (p4 x3 x1) ∧ (p4 x4 x2)) → (¬ (x3 = x4))))) ↔
    (∀ x5, (((p1 x5)) → ((¬ (∃ x6, ((p4 x5 x6) ∧ (p2 x6)))) ∨ (¬ (∃ x7, ((p4 x5 x7) ∧ (p3 x7))))))) := by grind

theorem rbfbab4bd9bf95b0577c3431d523862b8a5d1012fc6324a20a0abaac540285ab8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → (((¬ (x2 = x3)) ∧ (p2 x2) ∧ (∀ x4, ((x4 = x2) ∨ (x4 = x3)) → (p3 x1 x4))) → (p2 x3)))))) ↔
    (∀ x5, (((∃ x6, (p3 x5 x6) ∧ (p2 x6))) → (∀ x7, (p3 x5 x7) → (p2 x7)))) := by simp <;> grind

theorem rc01bf391aee9c08e911f9d785bdefa24d724c53c3f2c2b26e01d6df6045ac9a7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((x3 = x1) ∧ (x4 = x2)) ∨ ((x3 = x2) ∧ (x4 = x1))) → (p1 x3 x4)))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ ((p0 x5) ∧ (p0 x6))) := by grind

theorem rc038f3a0e1bf2946e6771643b4b0242a67031069bcab7f7f55aa14057ecd0b53 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, x1 ≤ 0 → (∃ x2 : Nat, x2 ≤ x1 ∧ (¬ (∃ x3, ((p0 x2 x3) ∨ (p1 x2 x3)))))) ↔
    (¬ (∃ x4, ((p0 0 x4) ∨ (p1 0 x4)))) := by grind

theorem rc083958fe8bafb13172625d4b75c2642bdfdc571bc603e3d39af4ff1050ae10a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (((p2 x2)) ∧ (x1 = x2)) ∧ (∀ x3, (((p2 x3)) ∧ (x1 = x3)) → x3 = x2)))) ↔
    (∀ x4, (p0 x4) ↔ ((p2 x4) ∨ (p1 x4))) := by grind

theorem rc0915de7a57f4faf344c0b101ff510066452b07040f4e212c8450bdbfa582d8d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p3 x4)) → ((p1 x3 x4) → (p2 x3)))) ∧ (∀ x5 x6, (((p0 x5) ∧ (p3 x6)) → ((p1 x5 x6) → (p2 x5))))) ↔
    (∀ x7 x8, (p1 x7 x8) → ((p2 x7) ∧ (p3 x8))) := by grind

theorem rc0edf63462b28aea46b8ebd8472e8b685e6162112610383a808452c99659b155 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ ((p1 x1 x2) ∧ (∀ x3 : Nat, (x1 + 1) ≤ x3 → (p1 x3 x2)))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p0 x4 x5)) ∧ (∀ x6 : Nat, x4 ≤ x6 → (p1 x6 x5))))) := by grind

theorem rc10982ef26b874176536e89574cd6ef16e1bfa4fff7f3744c5dfb2c6fb79101f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ (p2 x1 x2)) ∧ (∃ x3, ((p2 x1 x3) ∧ (p2 x3 x2))) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rc11524023f53ef5dd2dc7fd652dc09a6a33638aed6b37c1a87c334b09d208cb0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (x2 = x1))) → (Walk (fun x3 x4 => (p2 x3 x4)) x1 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p2 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem rc13f6a51f1ac29cca115598d4cf88dbb47334dfc56364d0605f7ec98bc4d480d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p0 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p4 x y → p3 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x, p3 x → ∃ y, p4 x y) (_h8 : ∀ x y z, p4 x y → p4 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p3 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, ((p2 x1 x3) ∧ (∃ x4, (p3 x4) ∧ (p4 x4 x3)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, ((∃ x7, (p4 x6 x7) ∧ (p2 x5 x7)) ∧ (p3 x6))))) := by grind

theorem rc14ed875f8a747d3c13394e9063d16e897094a8a162bf73196d224346e110ce5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x1 x3) ∧ (p4 x3 x2) ∧ (¬ (p5 x2)))))) ∨ (p5 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rc169e8bf3c9123fa69c3895cfb760c0ff51cd55ad00bdde03e1fa1ba1584eedb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (∀ x3, (p2 x2 x3) → ((x3 = x1) ∨ (p3 x3))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem rc1a01f653aac6854c651b6b0febe198ad33c9c3302dfaffe446ea320e291cbba {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((∃ x3, ((p2 x3 x2) ∧ (p2 x1 x3))) ∧ (¬ (∃ x4, ((x4 = x2) ∧ (p2 x1 x4)))) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem rc1a29238403e72a3f6a4076be1d3396e7617da2a0d1fd65b30ed35ec2d137730 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, ((x2 = x1) ∧ (∃ x3, (p0 x3) ∧ (p1 x3 x2))))) → (p2 x1)))) ∧ (¬ (∃ x4, ((p2 x4) ∧ (∃ x5, (p0 x5) ∧ (p1 x5 x4)))))) ↔
    (∀ x6, (((p0 x6)) → ((p2 x6) ↔ (¬ (∃ x7, (p1 x7 x6)))))) := by grind

theorem rc1ee85f12ed39d80ff58380e63c8f4a930b8e5f692050328cd2621f946a497fa {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (∃ x3, ((((p2 x3) ∧ ¬ (p0 x3))) ∧ ((p3 x2 x1) ∧ (p3 x2 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem rc25e414bafec699c3c7d309b753186d2a6fae6d2e78f24aa36d8f558906f5f6f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (p0 x1) → (∃ x2, (p1 x1 x2) ∧ (p2 x2))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)) ∧ (∀ x5, (((p0 x5)) ∧ (p1 x5 x3)) → x5 = x4))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p2 x7)) ∧ (∀ x7, (p2 x7) → (∃ x8, ((p0 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p2 x10) ∧ (p1 x6 x10))))) := by grind

theorem rc267c6bb02c9d3b48fe4d16f9a3b97f5a7ea4b09a0b7bca4b11e3089c067cc2f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x3 x1 x2) → (p4 x1)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p3 x6 x4 x5)) ∧ (p1 x5)) → (p4 x4)) := by grind

theorem rc297392f46c291d03c23f2934f7b71f0341148129e99e3564fd1e38c1a7ce5c1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (¬ (∃ x3, ((x3 = x2) ∧ (p3 x3 x1)))))))) ↔
    (∀ x4 x5, (p3 x4 x5) → ((p2 x4) ∧ (p0 x5))) := by grind

theorem rc2a11691f802a94f34d3f60606a5d7105d47c68b6340eac6cf2cdbc4e78d71cf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, ((p0 x1) ∧ ¬ (p1 x1)) ↔ (p0 x1)) ↔
    (¬ (∃ x2, ((p0 x2) ∧ (p1 x2)))) := by grind

theorem rc2e9be9fa5fe139199a671b4965bd193ca9221649700b533210b1e5748459649 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p0 x2)) ∧ ((p1 x1 x2) ∧ (p2 x1) ∧ (¬ (p2 x2)))))) ↔
    (∀ x3, (((p0 x3)) → ((p2 x3) → (∀ x4, (p1 x3 x4) → (p2 x4))))) := by grind

theorem rc36d6cc48c24137567ecd0e49cd8757951df115ae84a2526b459337a0c07d440 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ ((p0 x2) ∧ ¬ (x2 = x1))) → (((p1 x1) ∧ (p2 x2)) → (Walk (fun x3 x4 => (p3 x3 x4)) x1 x2)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p2 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p3 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem rc37318eb7a9aa289ab7d3b28ac6ce3c67363efa7f050128b731778a57d1b9bf8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y z, p4 x y z → p2 x) (_h2 : ∀ x y z, p4 x y z → p3 y) (_h3 : ∀ x y z, p4 x y z → p1 z) (_h4 : ∀ x y, p5 x y → p3 x) (_h5 : ∀ x y, p5 x y → p2 y) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p3 x) (_h8 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, (((p1 x2) ∧ (p2 x3) ∧ (p3 x4)) ∧ ((p4 x3 x4 x2) ∧ (p5 x1 x3)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p5 x5 x8) ∧ (p4 x8 x6 x7))))) := by grind

theorem rc3e9fccbf68a15c5a603aa28ebcd86b92dccab289dce8ff836ccd27d5b543abc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (p0 x1) → (∃ x2, (∃ x3, (p0 x3) ∧ (p1 x3 x2)) ∧ (p1 x1 x2))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p1 x4 x5)))) := by grind

theorem rc43465bf672e47a5e28c9e696558cd8b3b6a52d5e5123c5686511360ae82b272 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p3 x → (p1 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (p0 x2)))))) ↔
    (∀ x3, (((p1 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p0 x4))) → (p0 x3)))) := by grind

theorem rc44fa3d6db451775e1f119e04d91ee74672be6952a203d925cfafd9370d2fefa {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p0 x2) → (p1 x1 x2)) ∧ (∀ x3, (p1 x1 x3) → (p0 x3))))) ↔
    (∀ x4 x5, (p1 x4 x5) ↔ ((p0 x4) ∧ (p0 x5))) := by grind

theorem rc496503fc4585bbbc406ea83ece75a2c31476aac838a046b27f79b6366281f6c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p0 x4) → ((x1 = x4 ∨ Walk (fun x2 x3 => ((p1 x2 x3) ∨ (p1 x3 x2))) x1 x4) ∨ (x4 = x1))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x5 x8)))) := by grind [→ endpoints]

theorem rc5036d088d76090d670ae83e74ea42a5c040cfaf5c04a747f2830d25035f0a33 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (p2 x2 x1 x3) → (∀ x4, (p2 x2 x1 x4) → x4 = x3)))))) ∧ (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, (p2 x6 x5 x7) → (∀ x8, (p2 x6 x5 x8) → x8 = x7))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ (p1 x10)) → (∀ x11, (p2 x10 x9 x11) → (∀ x12, (p2 x10 x9 x12) → x12 = x11)))) := by grind

theorem rc52864b24ba0d350902b8243cbfd5592884592fe7ba0df12697109fedec9baad {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2)) ∧ (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3)))) ∧ (∀ x5, (((p2 x5)) → (∃ x6, (((p1 x6)) ∧ (p0 x6 x5)))))) ↔
    (∀ x7, (((p2 x7)) → (∃ x8, (p0 x8 x7) ∧ (∀ x9, (p0 x9 x7) → x9 = x8)))) := by grind

theorem rc52d9153e183b67bd8ab1797efe9c1c81a9fe01fea4373d21b03f3c44ec9ff4a {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p0 x y → p5 x) (_h1 : ∀ x y, p0 x y → p6 y) (_h2 : ∀ x, p1 x → (p6 x)) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x y, p4 x y → p5 x) (_h8 : ∀ x y, p4 x y → p6 y) (_h9 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, ((p0 x1 x2) ∧ (True ∧ (p1 x2))) → (∃ x3, ((p2 x1 x3) ∨ (p3 x1 x3)) ∧ (p4 x3 x2))) ↔
    (∀ x4 x5, (((p5 x4) ∧ ((p0 x4 x5) ∧ (p1 x5))) → (∃ x6, ((p3 x4 x6) ∨ (p2 x4 x6)) ∧ (p4 x6 x5)))) := by grind

theorem rc55aedeb71d0c66850e4220afc6257366470100aa53b82ea1c73f14c04065a8b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x3) ∧ (p2 x3 x2))) → (¬ (∃ x4, ((x4 = x2) ∧ (p3 x4)))))) ↔
    (∀ x5, ((((p4 x5) ∧ (p0 x5))) → (¬ (∃ x6, ((∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) ∧ (p3 x6)))))) := by grind

theorem rc56de7c07aa24cdd3acb261d21aa6a359f994868478813bb3fa097892ac79483 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2)))) ∧ (∀ x3 x4, ((p1 x3 x4) ∧ ¬ (x3 = x4)) ↔ (p1 x3 x4))) ↔
    (∀ x5, (((p0 x5)) → (¬ (p1 x5 x5)))) := by grind

theorem rc5d664260d8e6af16468b05f11ec9ba38502de1f490016073684b9b5aed90484 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x y, p6 x y → p0 x) (_h8 : ∀ x y, p6 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((((p2 x1 x2) ∧ (p3 x2)) → (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2))) ∨ (∃ x4, (p6 x1 x4) ∧ (p5 x4 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p3 x6))) → (∃ x7, ((p4 x5 x7) ∨ (p6 x5 x7)) ∧ (p5 x7 x6)))) := by grind

theorem rc5da2fc250c8cfbbb8a0ff89e899acf12b7f93de18d2e77163c91430e305b7fc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p4 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p5 y) (_h4 : ∀ x y, p3 x y → p5 x) (_h5 : ∀ x y, p3 x y → p1 y) (_h6 : ∀ x, p5 x → ∃ y, p3 x y) (_h7 : ∀ x y z, p3 x y → p3 x z → y = z) (_h8 : ∀ x, p4 x → (p1 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x3)) → ((∀ x4, (p3 x3 x4) → (p4 x4)) ∨ (∀ x5, (p3 x3 x5) ↔ (x5 = x1))))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, (∃ x8, (p2 x6 x8) ∧ (p3 x8 x7)) → ((p4 x7) ∨ (x7 = x6))))) := by grind

theorem rc5f4b7f385ed82503bd02061c53ef2f313467cc747b1ba3e661b2da70a819696 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x2 x1 x3) → (p4 x1 x2)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p2 x6)) → (p4 x5 x4)))) := by grind

theorem rc5fde81eea0bfe86a9ffbc89209f6eb091148a780fce633af6b93854d7657617 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x4, (p0 x4) → (∃ x5, (p1 x5) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (((p2 x3)) ∧ (p3 x1 x3 x2))))) x5 x4))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p2 x10)) ∧ (p3 x8 x10 x9))))) x7 x6))))) := by grind [→ endpoints]

theorem rc63187682a18adf5b660f3ea2b1fbde81c8a8fe9848aec17d83351211d299b03 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x, p3 x → (p1 x)) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (∃ x3, (p1 x3) ∧ (p2 x1 x3 x2))) → (∃ x4, ((p3 x4) ∧ (p4 x4 x1)))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p2 x5 x6 x7)) → (∃ x8, ((p3 x8) ∧ (p4 x8 x5)))))) := by simp <;> grind

theorem rc683042382d86d44ff7444aa4689ace3b1691d080af9a61e7567652c49433dcb {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    (∃ x1 : Nat, x1 ≤ 0 ∧ (∀ x2 : Nat, x2 ≤ x1 → (∀ x3, (((p0 x3)) → (¬ (p1 x2 x3))))) ∧ (∀ x4 : Nat, x1 < x4 ∧ x4 ≤ 0 → (∃ x5, (((p0 x5)) ∧ (p1 x4 x5))))) ↔
    (¬ (∃ x6, (p1 0 x6))) := by grind

theorem rc6ada4f722a17c5e408482e4932cf905189ec8024425551aa0df44278c38a330 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) → (¬ (∃ x3, ((p3 x1 x3) ∧ (p4 x3 x2))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem rc6d2a207d9821561a648390d620cdea449420221d7f782f3dbfb6bf3bbf2714c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (_h0 : ∀ x, p3 x → (p0 x)) (_h1 : ∀ x y z, p4 x y z → p1 x) (_h2 : ∀ x y z, p4 x y z → p0 y) (_h3 : ∀ x y z, p4 x y z → p2 z) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((¬ (p3 x1)) → (¬ (p4 x2 x1 x3))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p4 x6 x4 x5)) ∧ (p2 x5)) → (p3 x4)) := by grind

theorem rc70e1740ec14eca0a205c43b5e48ab006e56387aa4098c284006b89d7848ed61 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∃ x2, (p0 x2) ∧ (p1 x2 x1))))) ↔
    (¬ (∃ x3 x4, (p1 x3 x4))) := by grind

theorem rc7255ef34bff7f10ae0e91def1a49032a85b7eaad321f00a5b058a7d25d14493 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p0 x4)) → ((p3 x3) ∨ (¬ (p2 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem rc797e9cbf2843e07cf434413f630730dea73ab762604a8a4ee9a35d53f1b286b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x2) ∧ (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))) ↔ (p1 x2)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem rc83d19258d91e77a97063980408f9fa7ac14ec77f12406e3aa7dbfcdd7293946 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) ∧ (¬ (p3 x2))) → (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rc89913903a1757d09e440910c5f7f1dd32a28e478b4e88d3e5f4234f71f3d32d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x3 x1) ∧ (p3 x3 x2)) → (p0 x2)))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem rc89a90054cff1b964b318352d55161257c3a9d1ea9c293138553981063aea7e3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p3 x) (_h7 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x2 x1 x3) ∧ (p3 x3)) → (p4 x1 x2)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p2 x4 x5 x6) ∧ (p3 x6)) → (p4 x5 x4)))) := by grind

theorem rc9049b84b5d6034f58420b546d7b47355ead13c27a6256eb993ba4941cd0f1c4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y z, p2 x y z → p4 x) (_h4 : ∀ x y z, p2 x y z → p3 y) (_h5 : ∀ x y z, p2 x y z → p5 z) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, ((p1 x1 x2) ∧ (p2 x2 x3 x4))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p1 x5 x8) ∧ (p2 x8 x6 x7))))) := by grind

theorem rc917f52a6bd95fe84a6cafb6c5fbca4053e41b88203ab5bcf76ee64af78df9e5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) → (p2 x1)) ∧ (∀ x3, (p2 x3) → (∃ x4, (p0 x4) ∧ (p1 x4 x3)))) ↔
    ((∀ x5 x6, (p1 x5 x6) → (p0 x5) ∧ (p2 x6)) ∧ (∀ x6, (p2 x6) → (∃ x7, ((p0 x7) ∧ (p1 x7 x6))))) := by grind

theorem rc9c21fdc30431f82bf63d3199e9046010076ffb26abdba6a86b9d96b496a45bd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (((p0 x2) ∧ ¬ (p1 x2)) ∧ (∃ x3, (p2 x2 x3) ∧ (p3 x3))))))) ↔
    (∀ x4 x5, (p2 x4 x5) → ((p1 x4) ∧ (p3 x5))) := by grind

theorem rc9c9a7d65323c4ba7ac2f0ba0cfa79ca3e8700056835fbd37778cb3b263fd85f {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p5 z) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x y, p3 x y → p4 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2 x3 x4, ((x2 = x1) ∧ (p1 x2 x3 x4))) → (∃ x5, ((p2 x5) ∧ (p3 x5 x1)))))) ↔
    (∀ x6, (((p0 x6)) → ((∃ x7 x8, (p1 x6 x7 x8)) → (∃ x9, ((p2 x9) ∧ (p3 x9 x6)))))) := by simp <;> grind

theorem rc9d23a5d34e8a45fab7bbe2a7fd5f5f71d11fcf22efb0e81b686242a77af110e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, ((p0 x1) ∧ (p1 x1)) ↔ False) ↔
    (¬ (∃ x2, (p1 x2))) := by grind

theorem rc9f2cf7d93621fab0fbf8aab1c0acddbb35512034c2f65e45eae68c8eecb0174 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((¬ (x1 = x2)) ∧ (p1 x1) ∧ (p2 x2)) → (Walk (fun x3 x4 => (p3 x3 x4)) x1 x2)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p2 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p3 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem rc9f7bf1ba7e1a13e0022dac40f693fe659869e336f919ecbc69fd15fbc12ea91 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p5 y) (_h3 : ∀ x y, p4 x y → p5 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))))) ↔
    (∀ x4 x5, (((p2 x4) ∧ (p1 x5)) → (∃ x6, ((p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rca4a41bc46c8314bbef9906a5c223d490204a3cde7450e517ecd24e51ee5e207 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p0 x4)) ∧ (p2 x4 x3))))) ∧ (∀ x5, (((p1 x5)) → (∀ x6 x7, (((p0 x6) ∧ (p0 x7)) → (((p2 x6 x5) ∧ (p2 x7 x5)) → (x6 = x7))))))) ↔
    ((∀ x8 x9, (p2 x8 x9) → (p0 x8) ∧ (p1 x9)) ∧ (∀ x9, (p1 x9) → (∃ x10, ((p0 x10) ∧ (p2 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p2 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p1 x12) ∧ (p2 x8 x12))))) := by grind

theorem rca8153189431be80fe561d4154f0d3d27ee2b131612da72a11a9df6f65e35365 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((∃ x3, ((x3 = x2) ∧ (p2 x3))) → (p2 x1)))) ↔
    (∀ x4, (((p0 x4)) → ((∃ x5, ((p1 x4 x5) ∧ (p2 x5))) → (p2 x4)))) := by grind

theorem rcabb8f06075a6cbdd36c71cfbe587cf22e23eff06e9994745af99bbb60f21983 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ (p4 x1 x3))))) ∨ (p5 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p4 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem rcb15de9fc561e02f5dc3ea952115b95d3c22dc45079349e939f5d923d6e5b6df {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (¬ (∀ x2, (p1 x1 x2) ↔ False)))) ∧ (∀ x3, (((p2 x3)) → (¬ (∃ x4, (p1 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p1 x5 x6)))) ∧ (∀ x7, (((p2 x7)) → (¬ (∃ x8, (p1 x7 x8)))))) := by grind

theorem rcb3144d5685bf82fe137cefae89d43d3c8c43b6ef8b5a153847999f07c5fb4b6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1, ((p0 x1) ∧ ¬ (p1 x1)) ↔ (p2 x1)) ∧ (∀ x2, ((p0 x2) ∧ ¬ (p2 x2)) ↔ (p1 x2))) ↔
    (∀ x3, (p0 x3) ↔ ((p1 x3) ∨ (p2 x3))) := by grind

theorem rcb4c875b592a7a6a77da1b6dab8044811c615a137aa104be15ea1fdd425d90a9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x2 x1 x3) → (p4 x1)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p3 x6 x4 x5)) ∧ (p2 x5)) → (p4 x4)) := by grind

theorem rcb60bf7d66c673338123eecc6e17a58b4ba8c0cb34c1dcc9c753373b6d7d75e7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p5 y) (_h4 : ∀ x y, p4 x y → p5 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rcb614abbba00ef908095027302d730531fbb93ab87425b376706294967140349 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x y, p5 x y → p1 x) (_h8 : ∀ x y, p5 x y → p6 y) (_h9 : ∀ x, p1 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p1 x3)) ∧ (((p3 x2 x3) ∨ (p4 x2 x3)) ∧ (p5 x3 x1))))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ ((p2 x4 x5) ∧ (p0 x5))) → (∃ x6, ((p3 x4 x6) ∨ (p4 x4 x6)) ∧ (p5 x6 x5)))) := by grind

theorem rcb982650de2acc48c6b31b63654458d8c8db3ee55a924bb2ec8144230c95bc30 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (∃ x3, ((p0 x1) ∧ (p1 x1 x3)) ∧ ((p1 x2 x3) ∧ (p0 x2))) → (x1 = x2)) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p0 x5) ∧ (p1 x5 x4)) → (∀ x6, ((p0 x6) ∧ (p1 x6 x4)) → x6 = x5)))) := by simp <;> grind

theorem rcbaab5777889a686225ec6f6b1e8450b6c83cf1a7b4e4d62c3f66a025bfd8273 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p4 x y → p0 x) (_h2 : ∀ x y, p4 x y → p3 y) (_h3 : ∀ x y, p5 x y → p3 x) (_h4 : ∀ x y, p5 x y → p2 y) (_h5 : ∀ x, p3 x → ∃ y, p5 x y) (_h6 : ∀ x y z, p5 x y → p5 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p3 x) (_h9 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x2, (((p2 x2)) → (∃ x3, (((p3 x3)) ∧ ((p4 x1 x3) ∧ (p5 x3 x2))))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p2 x5)) → (∃ x6, ((p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rcbebe3fba485af1c299c4968b4f4fde1486e69661de99768d2124162eb3dc9bd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → ((p3 x1 x2) → (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rcbfd61af2bb84ef27dbadc555a0285e80f8d63307a404fbfd6af809915630f8a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (∃ x3, (((p2 x3)) ∧ (∀ x4, (p3 x3 x4) → (x4 = x2)))))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, ((∃ x7, (p3 x6 x7) ∧ (p1 x5 x7)) ∧ (p2 x6))))) := by grind

theorem rcc4697be65a4c76f59310584460718046e8d9d0bf45ca71fbf1ea6a1f33e4b8c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, ((True) ∧ (p1 x2 x1)) ∧ (∀ x3, ((True) ∧ (p1 x3 x1)) → x3 = x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p1 x5 x4) ∧ (∀ x6, (p1 x6 x4) → x6 = x5)))) := by grind

theorem rcc74c939078e0f8651f5363b352bb408246151e805522ebf8ba5389b14ae1397 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((¬ (∃ x1, (((p0 x1) ∧ (p1 x1)) ∧ ((p2 x1) ∧ (p1 x1))))) ∧ (∀ x2, ((p0 x2) ∨ (p2 x2)) ↔ (p1 x2))) ↔
    (∀ x3, (p1 x3) ↔ ((p0 x3) ∨ (p2 x3))) := by constructor <;> intro h <;> grind

theorem rcca8428f8ed621010518f87ae0e3e43856b4c0e60cd9d5c07a0879aab0a1fecb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, ((True ∧ True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p3 x2 x1 x3)) → (p4 x1)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p3 x6 x4 x5)) ∧ (p2 x5)) → (p4 x4)) := by grind

theorem rcccd2a1e917603d163d3da32b1a37534177c0d80899e01a210cd431972742dc8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p0 x4)) → (((p3 x2 x1 x3) ∧ (p4 x4 x2)) → (p5 x4 x1)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

end Certified
