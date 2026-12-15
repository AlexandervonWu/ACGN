import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r5ed9cf5f9f8b6d925bd470c69436ab1265f7a552790c9f73a3c8a77b22813c99 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (((p1 x1 x2)) → (p2 x2))) ∨ (∀ x3, (((p1 x1 x3)) → (¬ (p2 x3))))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r5f0acfcce622096a44233537f8c5b031c6a91ce0119d96e220b4f8b46a593538 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ (∀ x3, (p3 x3) → (∃ x4, (p0 x4) ∧ (p2 x4 x3)))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r5f64adc796b359778fc7aa5ab74e84d9ac3b3b3df09f959be2fd7932a83bed7a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (∃ x2, (∃ x3, (p0 x3) ∧ (p1 x3 x2)) ∧ (p1 x2 x1)) ↔ False) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r5fc1faf9fd98d9c08c8c6735482d79891ce4844fb623c53369798ba0d98b5487 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∃ x1 x2, (((p0 x1) ∧ (p1 x2)) ∧ ((p2 x1) ∧ (p3 x1 x2)))) ↔
    (∃ x3, (∃ x4, (p2 x4) ∧ (p3 x4 x3))) := by grind

theorem r5fcf0bbb3a0412481d2ac6663160afd3c7a8f5e8f61a395d69e5b1f2a45f4354 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∃ x, p0 x) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p2 x4)) → (∃ x5, (p1 x5 x4) ∧ (∀ x6, (p1 x6 x4) → x6 = x5))))) ↔
    ((∀ x7 x8, (p1 x7 x8) → (p0 x7) ∧ (p2 x8)) ∧ (∀ x8, (p2 x8) → (∃ x9, ((p0 x9) ∧ (p1 x9 x8)) ∧ (∀ x10, ((p0 x10) ∧ (p1 x10 x8)) → x10 = x9))) ∧ (∀ x7, (p0 x7) → (∃ x11, ((p2 x11) ∧ (p1 x7 x11))))) := by grind

theorem r5fdb0f7a834ad6c9c1caca5e11815bd6c4339c565416593915e72bdff7b39839 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → ((∃ x4, (((p2 x4)) ∧ ((p3 x3 x2 x4) ∧ (p4 x1 x3)))) → (p5 x1 x2)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem r6012aa132423c7e1bbbf7b3b16e3d3e99c61dd4a707725215d9a02a8782b534f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (p2 x1 x2)) ∨ (¬ (p3 x1 x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (∃ x4, ((p2 x3 x4) ∧ (p3 x3 x4)))))) := by grind

theorem r604c003f02d1b31dd2b83a9ad8913dc98ba761b0bd0a5ea8af3abf57f8b136c0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p6 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p7 y) (_h4 : ∀ x y, p4 x y → p7 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p6 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1) ∧ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))) → (¬ (p5 x2))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p5 x5)))))) := by grind

theorem r60875aad6057c1e7b9120b12d5cb3dfc974a7304d06ec8b7c993f12cf7fa3f04 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x2 x3)) → (∀ x4 x5, ((p3 x4 x1) ∧ (x5 = x2)) → (p4 x4 x5))))) ↔
    (∀ x6 x7, (((p0 x6) ∧ (p1 x7)) → ((∃ x8, (p2 x6 x7 x8) ∧ (p5 x8)) → (∀ x9 x10, ((p3 x9 x6) ∧ (x10 = x7)) → (p4 x9 x10))))) := by grind

theorem r60f828a464d16d4e44bc11c6999a4f450f0d3dca1ed8f9b495a9d4ed7a8f4cb2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p2 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x3 x1 x2) → (p4 x1 x3)))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p1 x6)) → (p4 x5 x4)))) := by grind

theorem r618eddce3132af544517f7fb8183b7b9922a7698c63a1fd21da4ab7b99d2d62d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (¬ (p3 x2 x1)))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem r61d816fb23461140965f8833de129ee2c6f7c1409f82f9db2191d8892e483507 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p0 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) → (∃ x3, (p3 x2 x3) ∧ (p4 x3 x1))) ∨ (p5 x1)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r625a1847e6fd63c6427f6cbbe260ea2e290d802dbc121a340ac6f874f133c207 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (p3 x1)))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (p2 x4 x3))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem r626a4b7af447ed43a17c1911884713ba7468816005c4b8caa875c743d3cd4d7b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x2 x1) → (∀ x3, (p1 x3 x1) → x3 = x2)))) ∧ (∀ x4, (p0 x4) → (∃ x5, (p2 x5) ∧ (p1 x5 x4)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6) ∧ (∀ x8, (p1 x8 x6) → x8 = x7)))) := by grind

theorem r628eb529dba8286b06f855d6736cc16cc1fb868f1874f38267d577c61ddf6bde {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2) ∧ ((∃ x4, (p1 x1 x4) ∧ (p1 x4 x3)) ∧ ¬ (x3 = x1))) → (((¬ (p1 x1 x2)) ∧ (x2 = x3)) → (p2 x1 x2)))) ∧ (∀ x5, (((p0 x5)) → (∀ x6, (p2 x5 x6) ↔ ((∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)) ∧ ¬ ((p1 x5 x6) ∨ (x6 = x5))))))) ↔
    (∀ x8, (((p0 x8)) → (∀ x9, (p2 x8 x9) ↔ (((∃ x10, (p1 x8 x10) ∧ (p1 x10 x9)) ∧ ¬ (p1 x8 x9)) ∧ ¬ (x9 = x8))))) := by grind

theorem r62c38d2e981081b14e7755a1d97e7a99d689e9ded52cc6982760bf13b0b3736a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, (x2 = x1)))))) ↔
    (¬ (∃ x3, (p1 x3))) := by grind

theorem r635430119c9e4a8aa914f4275c465e06d117a7dfd1176cf08d9930038204e3d3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, (((p0 x3)) ∧ (p1 x3 x1))) → (¬ (p1 x1 x2))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r6354d23075cf93460c78b54d30e568ea3108ed09918304c6a04dd3381790ff72 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p0 x4) → ((Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) ∨ (x4 = x1))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => (p1 x6 x7)) x5 x8)))) := by grind [→ endpoints]

theorem r636e444ce6d5ec8f22a6ac0d83fb5c58799184bbb106a3ee6234340878202a49 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((((p0 x1) ∧ ¬ (p1 x1)) ∧ ¬ (p2 x1))) → (¬ (p0 x1)))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem r63e6642a713eb7f28c9fdedc8b85752ed5b643cca003d5242c159fa9fe8486d3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (x2 = x1))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r642dc9a287035e729bc72fa3b65d6bcfdd080578bb8f087603e01380e1d06d3e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (∃ x2, (p0 x2) ∧ (p1 x1 x2)) ↔ (p2 x1)) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (((p2 x4)) ∧ (p1 x4 x3)) ∧ (∀ x5, (((p2 x5)) ∧ (p1 x5 x3)) → x5 = x4))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p2 x6) ∧ (p0 x7)) ∧ (∀ x7, (p0 x7) → (∃ x8, ((p2 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p2 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p2 x6) → (∃ x10, ((p0 x10) ∧ (p1 x6 x10))))) := by grind

theorem r64301dc55a93f1f37a850edf4c8ae1677cd502d4dfc3cd8d0cf249b409c1ad4a {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (∀ x3 : Nat, x1 ≤ x3 → (p0 x3 x2))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (p0 x4 x5) → (p0 (x4 + 1) x5))) := by simp only [Nat.zero_le, true_implies]; exact (stepAlways _).symm

theorem r6458722a7d18b2039c308a916957ab6df181dbc51e71a2302ff3214bfb10769a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (¬ (∃ x2, (p0 x2)))) ↔
    (¬ (∃ x3, (p0 x3))) := by simp <;> grind

theorem r647832f0060e4f20c151b3920047add703562381dddd5c542fe2a99d59015cd0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4 x5, (((p1 x4) ∧ (p1 x5)) → (((p2 x4 x3) ∧ (p2 x5 x3)) → (x4 = x5)))))) ∧ (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7))))) ↔
    (∀ x9, (((p0 x9)) → (∃ x10, (p2 x10 x9) ∧ (∀ x11, (p2 x11 x9) → x11 = x10)))) := by grind

theorem r64a5e8feba77457fa1df69e9d2ab3c3dba59d97d85e6780dd23fe490cf8d6ba9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∃ x2, (((p1 x2)) ∧ ((¬ (p2 x1)) ∧ (p3 x1 x2))))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p1 x4))) := by grind

theorem r64c8f33d6e3232a1726547952b9f8523fea22f0aa1ddbbf1f37c8df1db5ac7b5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p4 x y → p3 x) (_h2 : ∀ x y, p4 x y → p2 y) (_h3 : ∀ x y z, p5 x y z → p2 x) (_h4 : ∀ x y z, p5 x y z → p3 y) (_h5 : ∀ x y z, p5 x y z → p1 z) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p3 x) (_h8 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, (((p1 x2) ∧ (p2 x3) ∧ (p3 x4)) ∧ ((p4 x1 x3) ∧ (p5 x3 x4 x2)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p4 x5 x8) ∧ (p5 x8 x6 x7))))) := by grind

theorem r64c9176907940dc4ed4ea48e901006483c0cddcbb557a2a20143fd3b094bfc6d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p0 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → ((∃ x3, (((p1 x3)) ∧ ((p3 x3 x1) ∧ (p4 x2 x3)))) ∨ (p5 x1))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p4 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r64cc05d3944b6a9c123d968bf5b22003248916f40cdde5752f7d20b50d3e9432 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p6 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (¬ (∃ x1, ((p0 x1) ∧ (∃ x2, (∃ x3, ((p1 x3) ∧ (p2 x3)) ∧ (p3 x3 x2)) ∧ (p4 x2 x1))))) ↔
    (∀ x4, ((((p1 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p0 x5)))))) := by grind

theorem r64f04122e9eca59f463778c304fa340af6ebba013c91b126de3b6c99c867d71c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x1 x2)) ∧ (p2 x2))) → (∀ x3, (p1 x1 x3) → (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem r650454cfa68173738c3235524fa98d8715861cc992ca112b375362043f579f02 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p1 x → (p7 x)) (_h2 : ∀ x y, p3 x y → p5 x) (_h3 : ∀ x y, p3 x y → p2 y) (_h4 : ∀ x y, p4 x y → p2 x) (_h5 : ∀ x y, p4 x y → p7 y) (_h6 : ∀ x, p5 x → (p6 x)) (_h7 : ∀ x, p6 x → (p5 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p2 x → ¬ p6 x) (_h10 : ∀ x, p2 x → ¬ p7 x) (_h11 : ∀ x, p5 x → ¬ p8 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x3) → (¬ (p4 x3 x2))))) ↔
    (∀ x4, ((((p5 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r65233c664a2aa8fdbf32538674f51622b4bc0e55f0afc5cb3f39cfe4794d5436 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p3 x4)) ∧ (∀ x4, (p3 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4)))))) ↔
    ((∀ x6, (((p3 x6)) → (∃ x7, (p2 x7 x6)))) ∧ (∀ x8, (((p3 x8)) → (∀ x9, (p2 x9 x8) → (p1 x9))))) := by grind

theorem r657356fae88911bc02398d989508772098b53145354c887727bff5df007469ee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (¬ (p3 x2))) → (∃ x3, (((p0 x3)) ∧ (∃ x4, (p4 x1 x4) ∧ (p5 x4 x2))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, ((p2 x5 x6) ∧ ¬ (p3 x6)) → (∃ x7, (p4 x5 x7) ∧ (p5 x7 x6))))) := by grind

theorem r660e04c30e918703aa56fccfec0990e7d11fe23355db6baecb6f06a01979bb46 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x2) ∧ (p1 x2 x1)) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r663e7c1f865013405ca8b2f4d3a2f80dc03c276d6b44d0d2777b61a7cc7ea04b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x1 x2))))) ∧ (∀ x3, (p2 x3) → (∃ x4, (p1 x3 x4) ∧ (p3 x4)))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x5 x6)))) ∧ (∀ x7, (((p0 x7)) → (¬ (∃ x8, (p1 x7 x8)))))) := by grind

theorem r6650bdce78d516497af8e29b0693973e1963f2b7ee047120f7e0710b0195bcf4 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p4 z) (_h3 : ∀ x, p3 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, ((p1 x1 x2 x3) ∧ (((p2 x2) ∧ ¬ (p3 x2)) ∧ (p4 x3))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p1 x6 x4 x5)) ∧ (p4 x5)) → (p3 x4)) := by grind

theorem r6693ceb98a65733d78e40a4748368efd4857c0fbe35237b1f5d68ae52b9386b3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p1 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p0 x4))) → (p3 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by simp <;> grind

theorem r66c22a76d34c677dedfbbddf4715768c08da9b8a1bfc1657db7a7291309252e6 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) :
    (∀ x1, (((∃ x2, (p0 x1 x2) ∧ (p1 x2))) → ((p2 x1) → (∀ x3, (p0 x1 x3) → (p2 x3))))) ↔
    (∀ x4, (((p1 x4)) → ((p2 x4) → (∀ x5, (p0 x4 x5) → (p2 x5))))) := by grind

theorem r66e831dc3278fc1c5b2500cd153e2459bc0319ae412ff1cf0fb568153ad76d78 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)))))) ∧ (∀ x3 x4, ((True ∧ True) → (((p3 x3) ∧ (p0 x4) ∧ (p2 x3 x4)) → (p1 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r66e8573d256213bc3277b7208f1da02e50750015e7b7adc5b3be92917504da5c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x2 x1 x3)) → (∀ x4, (p3 x4 x2) → (p4 x4 x1))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p2 x5 x6 x7) ∧ (p5 x7)) → (∀ x8 x9, ((p3 x8 x5) ∧ (x9 = x6)) → (p4 x8 x9))))) := by grind

theorem r6798107a2b2d17d1502df95efda2eb9af6cfd646f56e9d94c3883abe0f66572d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, (((p1 x2) ∧ (p1 x3)) ∧ (p2 x2 x1 x3))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p2 x6 x4 x5)) ∧ (p1 x5)) ↔ (p0 x4)) := by grind

theorem r67e46c5715eee180481bba93d501172aeaa793e56afae9e6be13e1d87a5904c7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (p1 x1 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r685eb9603cc7a55976e344382fbd44bb19a6316410f79700c1537ab30f11ac0f {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (∀ x3 : Nat, x3 ≤ x1 → (∃ x4, ((x4 = x2) ∧ (p1 x3 x4)))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((p1 x5 x6)) → (∀ x7 : Nat, x7 ≤ x5 → (p1 x7 x6))))) := by constructor <;> intro h <;> grind

theorem r691818a513cfa0629b663d81f0ab44418d9e09aea44aa3363bfaeca27a4b595b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2 x1) → (p3 x2)))))) ∧ (∀ x3, ((True) → ((p0 x3) → (∃ x4, (((p3 x4)) ∧ (p2 x4 x3))))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem r6947efadf0792abffa37c5c87dc81a1c56c48d951c14b863c68097b9165e45b5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x3, (p1 x3) ∧ (p2 x3 x1 x2)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p2 x6 x4 x5)) ∧ (p1 x5)) ↔ (p0 x4)) := by grind

theorem r69619fab547bdf19aaa807d3d6b1925e1b22412bab4b0d651b594e24fc06f0b7 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∃ x, p1 x) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    ((∃ x1 x2, (p0 x1 x2)) ∧ ((∀ x3 x4, (p0 x3 x4) → (p1 x3) ∧ (p2 x4)) ∧ (∀ x4, (p2 x4) → (∃ x5, ((p1 x5) ∧ (p0 x5 x4)) ∧ (∀ x6, ((p1 x6) ∧ (p0 x6 x4)) → x6 = x5))) ∧ (∀ x3, (p1 x3) → (∃ x7, ((p2 x7) ∧ (p0 x3 x7)))))) ↔
    ((∀ x8 x9, (p0 x8 x9) → (p1 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p1 x10) ∧ (p0 x10 x9)) ∧ (∀ x11, ((p1 x11) ∧ (p0 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p1 x8) → (∃ x12, ((p2 x12) ∧ (p0 x8 x12))))) := by grind

theorem r697d35e62eb2905d3a10aace7292e2c02db805fb6b8dac913787cf2693dd722b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x2 x1) ∧ (p2 x2 x1))))) ↔
    (∀ x3, (((p3 x3)) → (¬ (∃ x4, ((p1 x3 x4) ∧ (p2 x3 x4)))))) := by grind

theorem r69afb20e78f4332de97ed524cfafe20b79532435cf05a4b87a89ac9856ca4aa4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∃ x2, (p1 x1 x2) ∧ (p2 x1 x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (∃ x4, ((p1 x3 x4) ∧ (p2 x3 x4)))))) := by grind

theorem r6a6f33a0334e5bdf3a0552e96810a9b429f3c870b83fd9631aa2728ddfacbedd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x2) ∧ (p3 x1 x2)) → (∀ x3, (p3 x1 x3) → (p2 x3))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r6a9165c4e78a04687cdf00386a605513d82017b8831b6c58fde06097fc3c96dc {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p5 z) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x y, p3 x y → p4 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2 x3, (p1 x1 x2 x3)) → (∃ x4, (p2 x4) ∧ (p3 x4 x1))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p1 x5 x6 x7)) → (∃ x8, ((p2 x8) ∧ (p3 x8 x5)))))) := by grind

theorem r6a9fe0089564febe76b6ef7e11f221cfb60f41285ffc4add6ee3ba54c6847c6a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p3 x → (p2 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2 x1)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p2 x4)) → (((∃ x5, (p1 x5 x3)) ∧ (p1 x4 x3)) → (p3 x4))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p1 x9 x8) → (p3 x9))))) := by grind

theorem r6ada95da749e42ba9b07205c208fdff43e5fde89761eca10bcf775d562c03c0c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, ((p3 x4) ∧ (p2 x4 x3)) → (p1 x4)))) ∧ (∀ x5, (((p0 x5)) → (∃ x6, ((p3 x6) ∧ (p2 x6 x5)))))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p2 x8 x7)))) ∧ (∀ x9, (((p0 x9)) → (∀ x10, (p2 x10 x9) → (p1 x10))))) := by simp <;> grind

theorem r6afdc46bc39b7f6887bad5bb86ef7631978dff37a56259182aeab8def8485bf0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, ((x3 = x1) ∧ (p1 x1 x2)) → (p1 x2 x3)))) ↔
    (∀ x4 x5, (p1 x4 x5) ↔ (p1 x5 x4)) := by grind

theorem r6b105d4b56d59cd53ae19b3691210f611a19e3e81b1c710521dbe3038d29ef6b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2)) → (∃ x3, ((True) ∧ ((p2 x1 x3) ∧ (p3 x3 x2))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r6bb02e0ac8729876fb81311551a597e11dc2fc8b6a69639377bf27e431cfa210 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x2 x1) → (((∃ x3, (p2 x2 x3) ∧ (p2 x3 x1)) ∧ ¬ (p2 x2 x1)) ∧ (¬ (x1 = x2)))) ∧ ((((∃ x4, (p2 x2 x4) ∧ (p2 x4 x1)) ∧ ¬ (p2 x2 x1)) ∧ (¬ (x1 = x2))) → (p1 x2 x1))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem r6bbc5fdb4e7e0ec6d485b960ac4eaec05f1c1c4905e754b7376a28bd185973d9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → ((p2 x2 x1) ∨ (∃ x3, (p2 x2 x3) ∧ (p3 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem r6bca23819fafd4107a8159d958a6b5214b032d9ff943f5275ccb4d5f20b47cd0 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) (_h1 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (((p1 x1 x2) ∧ (p2 x1 x2)) → ((p1 x1 x2) ∧ (¬ (p2 (x1 + 1) x2))))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, ((((p1 x3 x4) ∧ (p2 x3 x4))) → (¬ (p2 (x3 + 1) x4))))) := by grind

theorem r6be3567a2e29c479ef2f00ca7a8bffa1e5f614efb3d2920abb22d8084c094946 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1) → (¬ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r6be43be40ab50151b2d8e817455de1dc6b59bb44ee5c3aa351aaa10e297ade65 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p3 z) (_h3 : ∀ x y, p2 x y → p4 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (p1 x1 x2 x3) → ((p2 x2 x1) ∧ (p3 x3))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x5 x6) ∧ (p3 x6)) → (p2 x5 x4)))) := by grind

theorem r6bed89de68fc7467ec00366c245a00afc893c9333382fca8b170348ac8cf80bc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → ((¬ (p2 x2)) → (∃ x3, (((p3 x1 x3)) ∧ (p4 x3 x2)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r6c0d0baf6c7d4be68486d549489c138a2f03c1c1a78c32947d5342204dd1f936 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (((p0 x2)) ∧ (p1 x2 x1)))))) ↔
    (¬ (∃ x3 x4, (p1 x3 x4))) := by grind

theorem r6c1707ffce32a52e404b1ee9353fbef99a35cd2711548a272695747c12049cbe {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p1 x1 x2) ∧ (p2 x2))) → (¬ (∃ x3, (p3 x1 x3) ∧ (p4 x3)))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) → (¬ (∃ x6, ((p3 x4 x6) ∧ (p4 x6))))))) := by grind

theorem r6c31352ce13b427bf5f0937dcbfe42c432690182274033724e77d51c915b7a3d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p3 x4)) → ((p1 x3 x4) → (p2 x3))))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p2 x5) ∧ (p3 x6))) := by grind

theorem r6c4182b5b1d15ac0b60f477b6da4df9a3800685bdbd071581e7cc78e073cbcf2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x2 x1 x3) → (p4 x1 x2)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p2 x6)) → (p4 x5 x4)))) := by grind

theorem r6c4f3e0568639d6d008e747c2cb013e47741cffeaec414b9a0c24c5998de8ea7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ ¬ ((p1 x1) ∨ (p2 x1))))) ∧ (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2)))) ↔
    (∀ x3, (p0 x3) ↔ ((p2 x3) ∨ (p1 x3))) := by grind

theorem r6c5f28073c74797dbf1732611ce45bfec8f5e6deacb91708ec80771dd2a43b36 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, ((True) ∧ ((p1 x2) ∧ (p2 x2 x1))))))) ↔
    ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by grind

theorem r6c680a8b50894e54bcbd5510e57c84dccfa8e52718ab6e6417e01c4666c8357a {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (¬ (∃ x1, ((∃ x2, ((p0 x1 x2) ∧ (p1 x2)) ∧ (p1 x2)) ∧ (∃ x3, (p0 x1 x3) ∧ ((p2 x3) ∧ ¬ (p1 x3)))))) ↔
    (∀ x4, (((∃ x5, (p0 x4 x5) ∧ (p1 x5))) → (∀ x6, (p0 x4 x6) → (p1 x6)))) := by grind

theorem r6c7f90475442b51099f6daa347601b22014d0bc5c03c87bb2288185d3f6df3bc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p5 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p6 x → ∃ y, p3 x y) (_h7 : ∀ x y z, p3 x y → p3 x z → y = z) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p7 y) (_h10 : ∀ x, p6 x → ∃ y, p4 x y) (_h11 : ∀ x, p5 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p6 x) (_h13 : ∀ x, p0 x → ¬ p7 x) (_h14 : ∀ x, p1 x → ¬ p5 x) (_h15 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, ((((p2 x2 x3) ∧ (p3 x3 x1)) ∧ ((p2 x2 x4) ∧ (p3 x4 x1)) ∧ (x3 ≠ x4)) → (¬ (∃ x5, ((p4 x3 x5) ∧ (p4 x4 x5)))))))) ↔
    (∀ x6 x7 x8, (((p1 x6) ∧ (p2 x6 x7) ∧ (p2 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p3 x7 x9) ↔ (p3 x8 x9)) → (¬ (∃ x10, ((p4 x7 x10) ∧ (p4 x8 x10))))))) := by grind

theorem r6c81ef70390678fc93fd5e20b5fe4cab938b6193e14b38662f212c1541b584cf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, ((True) ∧ ((p1 x2) ∧ (p2 x2 x1) ∧ (∀ x3, ((True) → (((p1 x3) ∧ (p2 x3 x1)) → (x2 = x3)))))))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4) ∧ (∀ x6, (p2 x6 x4) → x6 = x5)))) := by grind

theorem r6c9be857619f003acd0f358f3ff8d3775f6f5b53445838ef8899f37b8f937c9b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((True ∧ True) → ((p0 x1 x2) → (¬ (∃ x3, (p0 x2 x3)))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p0 x4 x6) ∧ (p0 x6 x5)))) := by grind

theorem r6d3a98f6947cda3734ec0cf3678d2b5571b92458780e2d38f7955be29f158bb4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (∃ x3, (((p2 x3)) ∧ (p3 x3 x1))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p2 x5))))) := by simp <;> grind

theorem r6d8894eecb90546190f80073717a09d2a22add59077c022004006d907517b280 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x y, p2 x y → p4 x) (_h3 : ∀ x y, p2 x y → p7 y) (_h4 : ∀ x y, p3 x y → p7 x) (_h5 : ∀ x y, p3 x y → p6 y) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r6dded1766c6e5e42c70021d2723bd8636428afa02564a0d007eba940ca2bd7bd {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p4 y) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p4 x) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∀ x3, ((p3 x3) ∧ (p2 x1 x3)) ↔ False)))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p1 x5)))) ∨ (¬ (∃ x6, ((p2 x4 x6) ∧ (p3 x6))))))) := by grind

end Certified
