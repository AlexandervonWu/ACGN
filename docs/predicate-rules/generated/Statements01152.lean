import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rfebe62b1d7beb36ac48933aaadb23a4cbdef0e1559176b3a4208dba0c457443c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ ((p1 x3) ∧ (p2 x3 x1)) ∧ ((p1 x4) ∧ (p2 x4 x1))) → (((¬ (x3 = x4)) ∧ (¬ (x1 = x2))) → (¬ ((p2 x3 x2) ∧ (p2 x4 x2)))))) ↔
    (∀ x5 x6 x7, (((p1 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by simp <;> grind

theorem rfec610b5b8b622cd0dc6abcb0f7a74ab74cc0fa33fd388119ddf64a3bc6d2bcf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∃ x1 x2, ((p0 x1) ∧ (p1 x2))) ↔
    (∃ x3, (p1 x3)) := by grind

theorem rfef50227034b5777e7acf7ec685debe06af9ed67c845c550a8a064e3dccbf381 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y z, p2 x y z → p5 x) (_h4 : ∀ x y z, p2 x y z → p4 y) (_h5 : ∀ x y z, p2 x y z → p3 z) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (p0 x1) → (∃ x2, (p1 x1 x2) ∧ (∃ x3, (∃ x4, (p2 x2 x3 x4) ∧ (p3 x4)) ∧ (p4 x3)))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p1 x5 x8) ∧ (p2 x8 x6 x7))))) := by grind

theorem rff3121ae0616f2ec372c700eac08f31ea25aa932c4711fd45a266740dff9af67 {U : Type} (p0 : Nat → U → Prop) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∃ x3 : Nat, x1 ≤ x3 ∧ (¬ (p0 x3 x2)))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p0 x4 x5)) ∧ (¬ (p0 (x4 + 1) x5))))) := by simp only [Nat.zero_le, true_and]; exact futureLoss _

theorem rff5972fc2c021c6932b4bc6152e90140112d228f88103388e2aeccd4678e336f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x1 x2)) ∧ (p2 x2))) → (∀ x3, (((p1 x1 x3)) → (p2 x3)))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem rffd35033dc80609312cffaaaa4c147ec1ef752937bf6be2420081eb61e855828 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x, p3 x → (p0 x)) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3) ∧ (p1 x4)) → (((p2 x1) ∧ (p3 x2) ∧ (p4 x3 x1) ∧ (p4 x4 x2)) → (¬ (x3 = x4))))) ↔
    (∀ x5, (((p1 x5)) → ((¬ (∃ x6, ((p4 x5 x6) ∧ (p3 x6)))) ∨ (¬ (∃ x7, ((p4 x5 x7) ∧ (p2 x7))))))) := by grind

end Certified
