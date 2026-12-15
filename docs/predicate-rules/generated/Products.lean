import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r5624730bc52bdc681cf3b348ecb1b7f0ee81abb89110a5c40de7c08a87607a98 {U : Type} (p0 : U → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y z, p0 x y z → p1 x) (_h1 : ∀ x y z, p0 x y z → p2 y) (_h2 : ∀ x y z, p0 x y z → p3 z) (_h3 : ∀ x, p1 x → ¬ p2 x) (_h4 : ∀ x, p1 x → ¬ p3 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    ((∀ x1 x2 x3, (p0 x1 x2 x3) → (p1 x1) ∧ (p2 x2) ∧ (p3 x3)) ∧ (∀ x1 x2, (p1 x1) → (p2 x2) → ∀ x3 x4, (p3 x3) → (p3 x4) → (p0 x1 x2 x3) → (p0 x1 x2 x4) → x3 = x4)) ↔
    (∀ x5 x6, (((p2 x5) ∧ (p1 x6)) → (∀ x7, (p0 x6 x5 x7) → (∀ x8, (p0 x6 x5 x8) → x8 = x7)))) := by grind

theorem r76a6d85263fd09d09889cfc7775b204e268d08829c234f329099ed2ea9b2360a {U : Type} (p0 : U → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p0 x y z → p1 x) (_h1 : ∀ x y z, p0 x y z → p2 y) (_h2 : ∀ x y z, p0 x y z → p1 z) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1 x2 x3, (p0 x1 x2 x3) → (p1 x1) ∧ (p2 x2) ∧ (p1 x3)) ∧ (∀ x1, (p1 x1) → ∃ x2 x3, (p2 x2) ∧ (p1 x3) ∧ (p0 x1 x2 x3))) ↔
    (∀ x5, (((p1 x5)) → (∃ x6 x7, (p0 x5 x6 x7)))) := by grind

end Certified
