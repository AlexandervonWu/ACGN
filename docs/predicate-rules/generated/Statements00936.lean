import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rccd545be8f678e3643c7d0219c815636cfc7834a160adbf718e04236082c2b48 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (∃ x2, (p0 x2) ∧ (p1 x1 x2)) → (p2 x1)) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem rccdd56b4678bd0de786df4d38e632f26e98ec985cd8ab1b54782e2c03af7fb48 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p4 y) (_h5 : ∀ x, p5 x → (p4 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, ((p1 x1 x2) ∧ (p2 x2)))) → (∀ x3, (p3 x1 x3) → ((p4 x3) ∧ ¬ (p5 x3)))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) → (¬ (∃ x6, ((p3 x4 x6) ∧ (p5 x6))))))) := by grind

theorem rcd5526a9bf2f0d52aa670c6377b6bbf83ca9a6b6ef3b1776d801c00e0c389016 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, ((True ∧ True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p3 x2 x1 x3)) → (p4 x1 x2)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p2 x6)) → (p4 x5 x4)))) := by grind

theorem rcd6d5d5bcb066d716d5fc685f20932f255e15e51ab6c020be46a083a31c34f59 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (((p1 x1 x2) ∧ (p1 x2 x3) ∧ (¬ (p1 x1 x3)) ∧ (¬ (x1 = x2)) ∧ (¬ (x1 = x3))) → (p2 x1 x3)))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((p2 x4 x5) → (∃ x6, (((p0 x6)) ∧ ((p1 x4 x6) ∧ (p1 x6 x5))))))) ∧ (∀ x7, (((p0 x7)) → (¬ (p2 x7 x7)))) ∧ (∀ x8 x9, (((p0 x8) ∧ (p0 x9)) → ((p1 x8 x9) → (¬ (p2 x8 x9)))))) ↔
    (∀ x10, (((p0 x10)) → (∀ x11, (p2 x10 x11) ↔ (((∃ x12, (p1 x10 x12) ∧ (p1 x12 x11)) ∧ ¬ (p1 x10 x11)) ∧ ¬ (x11 = x10))))) := by grind

theorem rce028031f4d944e8d42756ba0b1edc7a056cac686bf261c6c5b0ce3cc7bb272f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (p1 x2 x1))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4))) := by grind

theorem rce76d27458f759cece8f3126ce19201ed747772729095caf47ea73f3f4d820d1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (¬ (∃ x2, (p1 x1 x2)))) → (p2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p3 x4))) := by grind

theorem rcec803ffa01e499556aab85e517932440d1d98f722190bd6990cadc87c5fb2c0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x6, ((p2 x6 x1) ∧ (x6 = x2)) ∧ (∀ x7, ((p2 x7 x1) ∧ (x7 = x2)) → x7 = x6))) ∧ (∀ x3, (((p1 x3)) ∧ (∃ x4, ((p2 x4 x1) ∧ (x4 = x3)) ∧ (∀ x5, ((p2 x5 x1) ∧ (x5 = x3)) → x5 = x4))) → x3 = x2)))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (p2 x9 x8) ∧ (∀ x10, (p2 x10 x8) → x10 = x9)))) := by grind

theorem rcecb71c211c41110e77a1e19e4e8dfbbe7f16e45dba052ea841fa70fa160ec98 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (p0 x1) ↔ (∃ x2, (∃ x3, (p1 x1 x2 x3) ∧ (p0 x3)) ∧ (p2 x2))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5 x6, (p1 x4 x5 x6)))) := by grind

theorem rcf09fadac2abf41c0d9f196e3d4f037da9f180ed33b278524820bbdf686ef67f {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p3 x → (p2 x)) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (p2 x1)) → (p3 x1)) ∧ (∀ x3, (((p1 x3)) → (∃ x4, ((p0 x4 x3) ∧ (p2 x4)))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p0 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p0 x8 x7) → (p3 x8))))) := by simp <;> grind

theorem rcf1e2c12e7d07d4bef7cb64b6b3a012c2c4d7e550ae15c2e3db1d9e6b0351284 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (¬ (∀ x4 x5, (∃ x6, ((x4 = x1) ∧ (x6 = x2)) ∧ ((x6 = x2) ∧ (x5 = x3))) → (∃ x7, (p1 x4 x7) ∧ (p1 x7 x5)))))) ↔
    (¬ (∃ x8 x9, (∃ x10, (p1 x8 x10) ∧ (p1 x10 x9)))) := by grind

theorem rcf5c48b240e3cd8bc95900beaca3d91513f12b0f15f81ab7e41b169543ebcbb9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → ((x2 = x3) ∨ (¬ ((p2 x1 x2) ∧ (p2 x1 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∀ x6, (p2 x4 x6) → x6 = x5)))) := by grind

theorem rcfb0e7f5e489ba2619d7b2dbbddeae726a6a0540e8ed7a5d6393e84a9328e21f {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    ((¬ (∃ x1 x2, ((x1 = x2) ∧ (p0 x1 x2)))) ∧ (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3))))) ↔
    (¬ (∃ x4 x5, ((p0 x4 x5) ∧ (x4 = x5)))) := by grind

theorem rcfca02b6504ea4c70cd56c2bd256685a8604efd17ae5ca495c621d08f750af80 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x, p2 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p4 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, (((p1 x2) ∧ (p2 x3)) ∧ ((p3 x1 x2) ∧ (p3 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p2 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p1 x6))))))) := by grind

theorem rcfcbf17e68eaaba91a762ad681cb831445f5bbbf23629e84a7a308654a33cef6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x1 x3) ∧ (p4 x3 x2))))) ∨ (p5 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rd01522ba39c105b7817dea40612fecf5787bd0ae29a67e1cd1fe22bd810ee9ae {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((True ∧ True) → ((p0 x1 x2) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3)))) := by grind

theorem rd050e7e2906b57cc7322b2e8d253ebd3e7924b926a088d194998dab9e8c957b6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (¬ (∃ x1, ((∃ x2, (∃ x3, ((p0 x3) ∧ (p1 x3)) ∧ (p2 x3 x2)) ∧ (p3 x2 x1)) ∧ (p4 x1)))) ↔
    (∀ x4, ((((p0 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem rd06b5814a3624b43999283e13dc8b82273b753d68439ba5bd925bfe382da416a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p0 x2)) → ((p1 x2 x1) ↔ (∃ x3, (((p0 x3)) ∧ ((¬ (x2 = x1)) ∧ (p2 x3 x1) ∧ (p2 x2 x3) ∧ (¬ (p2 x2 x1)))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rd06ca5c4cb489d4524a0762fa66729d9e5dcdc420a9d66102aecd232e8196f5a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (p2 x4) ∧ (p1 x4 x3))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem rd0b30d63c6877629cd1dbed5dd2286c44e15881b5d89cde70fc79e008e55125e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (p0 x1) ↔ (((p1 x1) ∧ ¬ (p2 x1)) ∨ ((p2 x1) ∧ ¬ (p1 x1)))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem rd0cec69e6fdd1a561de1c3f29eed46dd69d801f24138289adec8a5da7696a014 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (p0 x1) → (∃ x2, (p1 x1 x2) ∧ (p2 x2))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, ((p1 x3 x4) ∧ (p2 x4))))) := by grind

theorem rd0d1d3a007104e1792e9beb4f997691db9bd14f52fc1dd47770d771066ee04ce {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∃ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (p2 x1))) ↔
    (∃ x3, (∃ x4, (p2 x4) ∧ (p0 x4 x3))) := by grind

theorem rd0ef061a8b6c8fecd5d2652db37e2d2624e3c03fa2767def6a351b5126e114c3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((p3 x1 x3) ∧ (p3 x1 x2)) → (p2 x2)))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem rd10c1960853fb5f20ae67472855f63d03fcf7c674ec7da590128c252735e5c97 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p0 x4) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by simp <;> grind

theorem rd10e09ab7a69187c3f565e5beb630ff2fedaca5088ec5aae60af7aeb2693990e {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    ((∀ x1 : Nat, x1 ≤ 0 → ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ∧ (∃ x4 : Nat, x4 ≤ 0 ∧ ((¬ (∃ x5, (p0 x4 x5))) ∧ (¬ (∃ x6, (p1 x4 x6)))))) ↔
    (¬ (∃ x7, ((p0 0 x7) ∨ (p1 0 x7)))) := by grind

theorem rd15bbf88ac5e65b4c6cf037b4bb1179aa29a4e1ffb00672e8d94c50d0df1da6d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2) ∧ (p2 x2)) → (p2 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p1 x3 x4) ∧ (p2 x4))) → (p2 x3)))) := by grind

theorem rd16c21134c0c3ca9832602fce9f778738158b805d61d409e8d56e147a92740c8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x2 x3)) → (∀ x4, (p3 x4 x1) → (p4 x4 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → ((∃ x7, (p2 x5 x6 x7) ∧ (p5 x7)) → (∀ x8 x9, ((p3 x8 x5) ∧ (x9 = x6)) → (p4 x8 x9))))) := by grind

theorem rd223028ea0f8a198de51a5cab107ac4b7bf1bc641be5860ad5d696679d9c70d3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((∃ x3, (((p0 x3)) ∧ ((p2 x3 x2) ∧ (p2 x1 x3) ∧ (¬ (p2 x1 x2))))) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rd24462d1d6a5c5abc39921b536b157d337d068cb050867c8ad3eed8c1fa7927b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p0 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x2 x1) → (∃ x3, (p3 x2 x3) ∧ (p4 x3 x1))) ∨ (p5 x1)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rd2504a3712f891c546e872722561d8e79aaed9904df5522fed9e06ffb84c9805 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ (p2 x1 x2)) ∧ (∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rd312ab2921498026f8458e34fa61c4cb540ac4e7f461f7abd6542a1ca6f72684 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, (p1 x1 x3) ∧ (p1 x3 x2)) → (p1 x1 x2)))) ↔
    (∀ x6 x7, (p1 x6 x7) ↔ (Walk (fun x4 x5 => (p1 x4 x5)) x6 x7)) := by rw [transitive_iff]; grind

theorem rd31fd63715ff6e8e1e28f4a82b1d89855061d6d5672eaeca652706dfc9725303 {U : Type} (p0 : Nat → U → Prop) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (¬ (∃ x3, ((x3 = x2) ∧ (p0 (x1 + 1) x3))))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p0 x4 x5)) ∧ (¬ (p0 (x4 + 1) x5))))) := by grind

theorem rd339e293bb671f9ee63966a804acc78029157399358d5ebd832fcb665bcde5cc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p6 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p7 y) (_h4 : ∀ x y, p4 x y → p7 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p7 x → ∃ y, p4 x y) (_h7 : ∀ x y z, p4 x y → p4 x z → y = z) (_h8 : ∀ x y, p5 x y → p7 x) (_h9 : ∀ x y, p5 x y → p2 y) (_h10 : ∀ x, p7 x → ∃ y, p5 x y) (_h11 : ∀ x, p6 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p2 x) (_h13 : ∀ x, p0 x → ¬ p7 x) (_h14 : ∀ x, p1 x → ¬ p6 x) (_h15 : ∀ x, p2 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (∀ x4, (((p3 x2 x4) ∧ (p4 x4 x1)) ∧ (p5 x4 x3)) → (∀ x5, (((p3 x2 x5) ∧ (p4 x5 x1)) ∧ (p5 x5 x3)) → x5 = x4)))) ↔
    (∀ x6 x7 x8, (((p1 x6) ∧ (p3 x6 x7) ∧ (p3 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p4 x7 x9) ↔ (p4 x8 x9)) → (¬ (∃ x10, ((p5 x7 x10) ∧ (p5 x8 x10))))))) := by constructor <;> intro h <;> grind

theorem rd3aa1b9bf5a34c0528fdc6b254055322fc587fbc8998f232ef0f63d825c8cf65 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p1 x)) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p1 x → ¬ p5 x) :
    (¬ (∃ x1, ((p0 x1) ∧ (∃ x2, ((p1 x2) ∧ ¬ (∃ x3, (p2 x2 x3) ∧ (p3 x3))) ∧ (p4 x2 x1))))) ↔
    (∀ x4, (((p1 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p3 x5)))) → (¬ (∃ x6, ((p4 x4 x6) ∧ (p0 x6))))))) := by grind

theorem rd3aedff9e63a9e6aa4e9dd2bb8f6051a3076d402656c92c9ab1f47bb3756ee47 {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → (∀ x3, (p1 x2 x1 x3) ↔ (p1 (x2 + 1) x1 x3))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5 x6, (p1 (x4 + 1) x5 x6) ↔ (p1 x4 x5 x6))) := by grind

theorem rd3e944c5775da362570b894681c94279fbeda143f572c42c1ce0ed7e22a0d4d0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p5 x → (p1 x)) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (∃ x4, (((p1 x4)) ∧ ((p3 x1 x2 x3) → ((p4 x4 x1) ∧ (p5 x4))))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p3 x5 x6 x7)) → (∃ x8, ((p5 x8) ∧ (p4 x8 x5)))))) := by grind

theorem rd4b0e098642b8af11aad95574e2f2cc9bc6eb67fe5bf8b547711712db00a32da {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (∃ x3, ((p0 x1) ∧ (p1 x1 x3)) ∧ ((p0 x2) ∧ (p1 x2 x3))) → (x1 = x2)) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p0 x5) ∧ (p1 x5 x4)) → (∀ x6, ((p0 x6) ∧ (p1 x6 x4)) → x6 = x5)))) := by simp <;> grind

theorem rd4c58d2a87a1565f8c6610537b9d0b4431eae9d5b0abb210f48e740532114d82 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p1 x → (p7 x)) (_h2 : ∀ x, p3 x → (p6 x)) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p7 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p2 y) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p2 x → ¬ p6 x) (_h11 : ∀ x, p2 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((p3 x1) ∧ (p4 x3 x2)) → (¬ (p5 x1 x3))))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p3 x4))) → (¬ (∃ x5, ((∃ x6, (p5 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem rd4e6143cc2a661ec03f4c7fd91e82d2a485962e23fdbe4c3b327f0f64ec5e13c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → (∀ x4, (((p2 x4)) → (((p3 x1 x2 x4) ∧ (p4 x3 x1)) → (p5 x3 x2)))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem rd65548839fb728955b87f067e52ec46c7dee7f482f564b72c86ac96a58f82eee {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ ((p2 x1 x2) ∨ (x2 = x1)))))))) ∧ (∀ x4, (((p0 x4)) → (∀ x5, (((((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (x5 = x4)) ∧ ¬ (p2 x4 x5))) → (p1 x4 x5)))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p1 x7 x8) ↔ (((∃ x9, (p2 x7 x9) ∧ (p2 x9 x8)) ∧ ¬ (p2 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem rd6b51dbe0c9a3ad1b90c6f47d4d5354d4482c5dea3ee74173673ccee6f3f0324 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∀ x3, (((p2 x2 x3)) → (¬ (p3 x3)))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem rd726bd2ae1c7a12aa9c48d49828a1f7122c6651ff644c6b107fcce60b9bc0e60 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p4 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2 x3, ((p1 x2) ∧ ((p2 x2 x3) ∧ (p3 x1 x3))) → (p1 x2) ∧ (p4 x3)) ∧ (∀ x2, (p1 x2) → (∀ x4, ((p4 x4) ∧ ((p1 x2) ∧ ((p2 x2 x4) ∧ (p3 x1 x4)))) → (∀ x5, ((p4 x5) ∧ ((p1 x2) ∧ ((p2 x2 x5) ∧ (p3 x1 x5)))) → x5 = x4)))))) ↔
    (∀ x6 x7, (((p1 x6) ∧ (p0 x7)) → (∀ x8, ((p2 x6 x8) ∧ (p3 x7 x8)) → (∀ x9, ((p2 x6 x9) ∧ (p3 x7 x9)) → x9 = x8)))) := by grind

theorem rd74267a3bf33704635d5895817c54b234b768911e6d898b19064f8402f053aef {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (¬ (∃ x1, (((p0 x1)) ∧ ((¬ (p1 x1)) ∧ (¬ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem rd7c0954cbdf06a55901719ddb7963b850bb299119ba91857a3c283ebe8b78f4d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((p2 x2) → (∀ x3, (((p1 x1 x3)) → (p2 x3)))))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem rd809cfdbccd9f348b2eaf6e00a34df7e11473691bee0d0781fa555e4aff8a9f8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (p1 x1 x2))) ∧ (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4)))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ ((p0 x5) ∧ (p0 x6))) := by grind

theorem rd8bb2ef49478ee85f09a254a24da3fb811b55bc5f37e55e44b1e0635d32045a4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x3 x2) → (∃ x4, ((x4 = x1) ∧ (p4 x3 x4)) ∧ (∀ x5, ((x5 = x1) ∧ (p4 x3 x5)) → x5 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, (∃ x8, (p3 x6 x7 x8) ∧ (p1 x8)) → (p4 x7 x6)))) := by grind

theorem rd8ca8ac65af12ce7195de2fa7e3b231ed17127d4fa9ac104e1a9cfc798b573ee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((((p1 x2) ∧ ¬ (p2 x2))) ∧ (p3 x2 x1)))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem rd938d25ce8651026cc5344278d7e89a0afcb03ca2f530a2cebd07c7ebb7d5bfb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x5, ((x5 = x1) ∧ (p2 x2 x5)))) ∧ (∀ x3, (((p1 x3)) ∧ (∃ x4, ((x4 = x1) ∧ (p2 x3 x4)))) → x3 = x2)))) ∧ (∀ x6, (((p1 x6)) → (∃ x7, (p2 x6 x7))))) ↔
    ((∀ x8 x9, (p2 x8 x9) → (p1 x8) ∧ (p0 x9)) ∧ (∀ x9, (p0 x9) → (∃ x10, ((p1 x10) ∧ (p2 x10 x9)) ∧ (∀ x11, ((p1 x11) ∧ (p2 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p1 x8) → (∃ x12, ((p0 x12) ∧ (p2 x8 x12))))) := by grind

theorem rd93b14a91c8013c07d2c845ff4e6e41329f8212ec2feb3828fff7d24357c402e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p1 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x2 x3) → (p4 x2)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p3 x6 x4 x5)) ∧ (p2 x5)) → (p4 x4)) := by grind

theorem rd9946b73af6b41afddc6f658020046e131285c60c04482e5ff169bf872f43dbd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x1 x2) → (¬ (x2 = x1))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem rd9a2c3f8277c2573e3e4728fd10494214c05c88cbf507ae7e2e3521bfb2f2f52 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x y, p3 x y → p4 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x2 x3) ∧ (p2 x3))) → (p3 x2 x1))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x5 x6) ∧ (p2 x6)) → (p3 x5 x4)))) := by grind

theorem rda128bc4f9d88e6a0b922be2f4c289ff5441818dd7c3cee1b593b80bcf491714 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((¬ (∀ x3, (p1 x1 x3) ↔ False)) ∧ (¬ (∀ x4, (p1 x2 x4) ↔ False))))) ∧ (∀ x5, (((p2 x5)) → (∃ x6, (((p0 x6)) ∧ (p1 x6 x5)) ∧ (∀ x7, (((p0 x7)) ∧ (p1 x7 x5)) → x7 = x6))))) ↔
    ((∀ x8 x9, (p1 x8 x9) → (p0 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p0 x10) ∧ (p1 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p1 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p2 x12) ∧ (p1 x8 x12))))) := by grind

theorem rda41555b64b28cc4aac879b85126bc9d5d0f2f5f35d19e0a234c774a53e435c2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((¬ (p2 x1)) ∧ (p3 x2 x1)) → (∃ x3, (p4 x2 x3) ∧ (p5 x3 x1))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rda52d35d5d894f9f1ef596f547620ba47b74c59597205c2fb4a9c492c90309cf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p4 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((∃ x3, (p1 x3) ∧ (p2 x1 x2 x3)) ∧ ¬ (p3 x2)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p2 x6 x4 x5)) ∧ (p1 x5)) → (p3 x4)) := by grind

theorem rda7d72034d52c123ea488434fb06de25be2ce6bc148115eeff2320d99feb7da2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((p1 x1 x2) ∧ (p2 x2))) → (∀ x3, (p1 x1 x3) ↔ ((p1 x1 x3) ∧ (p2 x3)))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem rda967cf7316a5466895b9a9ca98dce0ba9f2b1b4000cccbfbaa718a7bad1a86b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∃ x4, (p1 x4) ∧ (Walk (fun x2 x3 => (p2 x2 x3)) x4 x1)))) ↔
    (∀ x5, (((p0 x5)) → (∃ x8, ((p1 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))))) := by grind [→ endpoints]

theorem rdaa077ac5a0834d74e0ad58d754d9b34f4a8e0f5e797f9aad26cd327c4a4e6e2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x1) ∧ (p3 x3 x1) ∧ (p3 x3 x2)) → (p2 x2)))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem rdaa0aca5708b4052365c07d4c780484a7f5b6d4b0882522befbd2daee687e462 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((¬ (∃ x1, ((p0 x1) ∧ (∃ x2, (p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p1 x3)) → ((¬ (∃ x4, ((x4 = x3) ∧ (∃ x5, (p1 x5) ∧ (p2 x5 x4))))) → (p0 x3))))) ↔
    (∀ x6, (((p1 x6)) → ((p0 x6) ↔ (¬ (∃ x7, (p2 x7 x6)))))) := by grind

theorem rdabf12abf3a2e2b62abb3bf80dcbe484e3a2555e7b96650e00172a7a6702335a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (∃ x2, (((p2 x2)) ∧ ((p3 x1 x2) ∧ (p4 x2))))))) ↔
    (∀ x3, (((p1 x3)) → (∃ x4, ((p3 x3 x4) ∧ (p4 x4))))) := by grind

theorem rdacb8aefadda5f03a67ec4fa653f74d2d356e8138ba3c3db64bdc64f211f7b15 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (¬ (∃ x1, ((∃ x2, ((p0 x1 x2) ∧ (p1 x2)) ∧ (p1 x2)) ∧ (∃ x3, ((p0 x1 x3) ∧ ((p2 x3) ∧ ¬ (p1 x3))) ∧ (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p0 x4 x5) ∧ (p1 x5))) → (∀ x6, (p0 x4 x6) → (p1 x6)))) := by grind

theorem rdb02581658cc709365d83743ef6db7d721e00d6a9815ba620a96c57412096d06 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (∃ x3, ((x3 = x2) ∧ (p2 x3)))) → (¬ (p3 x2 x1))))) ∧ (∀ x4, (((p0 x4)) → (∃ x5, (((p2 x5)) ∧ (p3 x5 x4)))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p3 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p3 x9 x8) → (p2 x9))))) := by grind

theorem rdb33ca46d95ccb8b6393491d50db45542a27b119e3fe21efb777a9a4d31484ee {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((x2 = x1) ∧ (∃ x3, (p1 x2 x3) ∧ (p2 x3)))) → (∃ x4, ((p3 x1 x4) ∧ (p4 x4)))))) ↔
    (∀ x5 x6, (((p2 x5) ∧ (p1 x6 x5)) → (∃ x7, ((p3 x6 x7) ∧ (p4 x7))))) := by simp <;> grind

theorem rdb4e3536885f12e0ccf750057f03409297f34ee474fe3351d15cc6dab185a053 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) ∨ (¬ (p3 x1 x2))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p1 x4))) := by grind

theorem rdb5e788509339047c22bf0567b7c4f735424a1e425d2b4796e6c6dea6791a699 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x y, p5 x y → p1 x) (_h8 : ∀ x y, p5 x y → p1 y) (_h9 : ∀ x, p1 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p1 x3)) ∧ ((p3 x3 x1) ∧ ((p4 x2 x3) ∨ (p5 x2 x3)))))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ ((p2 x4 x5) ∧ (p0 x5))) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))) := by grind

theorem rdba95cdcde140a4ca91f2d3a661b747160b9bf34398ed8c3e1e4e710784acac7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((Walk (fun x3 x4 => (p2 x3 x4)) x2 x1) ∨ (x1 = x2)))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p2 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem rdbd91b9aed2955f004d81e559735d7c0a909accc47542433aee68fc40f83ad97 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (∃ x3, (((p2 x1 x3)) ∧ ((¬ (p2 x1 x2)) ∧ (p2 x3 x2) ∧ (¬ (x2 = x1))))))))) ∧ (∀ x4, (((p0 x4)) → (∀ x5, (((p2 x4 x5)) → (∀ x6, (((((p2 x5 x6) ∧ ¬ (p2 x4 x6)) ∧ ¬ (x6 = x4))) → (p1 x4 x6)))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p1 x7 x8) ↔ (((∃ x9, (p2 x7 x9) ∧ (p2 x9 x8)) ∧ ¬ (p2 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem rdc367f9e8fd5d8b8f3af9af7c8f86e2e73adde05a0443fe04dd054c269a9feab {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p0 x1) → (p2 x1 x2)))))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, (p2 x3 x4)))) := by grind

theorem rdc56a6e0145fbda5269af1cbaebaedebbb0327ada770fcb49c68c6622857b00b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p1 x)) (_h4 : ∀ x y, p5 x y → p1 x) (_h5 : ∀ x y, p5 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x2 x3) → (∃ x4, (((p4 x4)) ∧ (p5 x4 x1)))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p3 x5 x6 x7)) → (∃ x8, ((p4 x8) ∧ (p5 x8 x5)))))) := by grind

theorem rdd0fb5c4244249a202a4d874c696bd6a8754880b90fb4634e2a0cf1fc9bfea9f {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((p1 0 x1) → (∀ x2 : Nat, x2 ≤ 0 → (∃ x3 : Nat, x3 ≤ x2 ∧ (¬ (p1 x3 x1))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem rdd2015eb1253af22fdefd9eb611b5e04f61ee1fecf1af113f490120095d396e3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p1 y) (_h2 : ∀ x y, p4 x y → p2 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → (∀ x4, (((p2 x4)) → (((p3 x1 x2) ∧ (p3 x1 x3) ∧ (p4 x4 x2) ∧ (p4 x4 x3)) → (x2 = x3)))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p2 x6)) → (∀ x7, ((p3 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p3 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem rdd61aedda9641f20eda66682e7df453efdf76e860cf71961ef7c67807e7f1343 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) ↔ ((∃ x3, (((p0 x3)) ∧ ((p2 x3 x1) ∧ (p2 x2 x3)))) ∧ (¬ (x1 = x2)) ∧ (¬ (p2 x2 x1)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rddef1ef77f34ac88f1e0e2f59da84aac086c4295deaeb17584452378701982bf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((¬ (x1 = x2)) ↔ (p2 x1 x2)))))) ↔
    (∀ x3, (((p1 x3)) → (∀ x4, (p2 x4 x3) ↔ ((p0 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem rde4be44abb7721a65223722bdd7dd290517a20bb10784b5894f7d12e3aff48a3 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p0 x y → p5 x) (_h1 : ∀ x y, p0 x y → p6 y) (_h2 : ∀ x, p1 x → (p6 x)) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x y, p4 x y → p5 x) (_h8 : ∀ x y, p4 x y → p6 y) (_h9 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, (∃ x3, (p0 x1 x3) ∧ (((p1 x3) ∧ (p1 x2)) ∧ (x3 = x2))) → (∃ x4, ((p2 x1 x4) ∨ (p3 x1 x4)) ∧ (p4 x4 x2))) ↔
    (∀ x5 x6, (((p5 x5) ∧ ((p0 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p3 x5 x7) ∨ (p2 x5 x7)) ∧ (p4 x7 x6)))) := by simp <;> grind

end Certified
