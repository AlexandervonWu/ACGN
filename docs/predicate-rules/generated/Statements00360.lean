import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r4d6e327ab64384db7382865a038cb94aed8d0d4ea85027920a2e902f7caf045f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x3, (((p2 x1 x3) ∧ (x3 = x2)) ∨ ((p2 x1 x3) ∧ ((p1 x3) ∧ ¬ (x3 = x2)))) ∧ (∀ x4, (((p2 x1 x4) ∧ (x4 = x2)) ∨ ((p2 x1 x4) ∧ ((p1 x4) ∧ ¬ (x4 = x2)))) → x4 = x3)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6) ∧ (∀ x7, (p2 x5 x7) → x7 = x6)))) := by grind

theorem r4d89002cd33c9c7ec095c4b1a8c82402648dbf618920beffd92faec30de52e6e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y z, p3 x y z → p1 x) (_h3 : ∀ x y z, p3 x y z → p0 y) (_h4 : ∀ x y z, p3 x y z → p4 z) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (p2 x1 x2)) → (¬ (∃ x3, (p3 x2 x1 x3)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p4 x6)) → (p2 x5 x4)))) := by grind

theorem r4d8dd2b0d00165d3c4ea14b628f434cbf415e07d523fe481983af6c08814db53 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    ((¬ (∃ x1 x2, (((x1 = x2) ∧ (p0 x1 x2)) ∧ (p0 x2 x1)))) ∧ (¬ (∃ x3 x4, ((x3 = x4) ∧ (p0 x3 x4))))) ↔
    (¬ (∃ x5 x6, ((p0 x5 x6) ∧ (x5 = x6)))) := by grind

theorem r4dc0d3e0bea4c8f3ee87c0d440dae0ab135255f803d50b76942f1b0576470d08 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((∃ x3, (p0 x3) ∧ (p1 x3 x1)) ∧ (p1 x1 x2)) → (¬ (∃ x4, (p0 x4) ∧ (p1 x4 x2))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r4e26deff69d8b01e5342272ee0d91551dff5548143581c61cc1721b4ac2bd0bc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x1 x2) ∧ ¬ (x2 = x1)) ↔ (p1 x1 x2)))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r4e3c2b21fbd0faa6c170bc073a55e5eb84f69c922bfad482fbc6bd05ff9c35f3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (Walk (fun x3 x4 => (p2 x4 x3)) x1 x2))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x8, ((p1 x8) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x8 x5))))) := by simp only [reverseWalk] <;> grind [→ endpoints]

theorem r4e82557320c87bf795174950b794de9a8399db34db7aadc90ff3c230947bf800 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∀ x2, (p0 x2) → (p1 x2))) ↔
    (∀ x3, (p0 x3) → (p1 x3)) := by grind

theorem r4e92f6bea13911290b7de2068b85ad1c1884b3773e21ce467217851d7ce0e452 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (Walk (fun x2 x3 => (p2 x2 x3)) x1 x1))))) ↔
    (¬ (∃ x4, (((p1 x4)) ∧ (Walk (fun x5 x6 => (p2 x5 x6)) x4 x4)))) := by grind [→ endpoints]

theorem r4ec567d7ba1ce9828be9601fbaa5aa033d52e6a954170dde611a2d94111a87a6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, ((p0 x1) ∧ ¬ ((p0 x1) ∧ (p1 x1))) → (p2 x1)) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r4f1f8d21585df5d730e24f826bb1fedeaeb2e8ec7c52f7e1506a019fe993be7d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p3 x y → p1 x) (_h1 : ∀ x y, p3 x y → p0 y) (_h2 : ∀ x y, p4 x y → p2 x) (_h3 : ∀ x y, p4 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (∀ x4, (((p2 x4)) → (((p3 x3 x1) ∧ (p3 x3 x2) ∧ (p4 x4 x1) ∧ (¬ (x1 = x2))) → (¬ (p4 x4 x2))))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p2 x6)) → (∀ x7, ((p3 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p3 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem r4f6efb01853cf768c3efc744a454fa3e2c6d13a6e6464bca6c327a77d73b8238 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∃ x1 : Nat, x1 ≤ 0 ∧ ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ↔
    (¬ (∃ x4, ((p0 0 x4) ∨ (p1 0 x4)))) := by grind

theorem r4fe531e5478f034ae1e148078748a98fd0f31feb32946d166b7de74e2981bc13 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, (((p1 x2) ∧ (x3 = x1)) ∧ (p2 x2 x3))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by grind

theorem r50757f36f4332fa6b25ca1d8ce9dc08ca9affd56b56ce6374c02b6b46d46a536 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p3 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (∃ x3, ((p0 x1) ∧ (p1 x1 x3)) ∧ (p2 x3 x2)) ↔ ((p0 x1) ∧ (p3 x2))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p3 x5)) → (∃ x6, ((p1 x4 x6) ∧ (p2 x6 x5))))) := by grind

theorem r50d9dbfd0cb7c8ad4863b72aa73b7fed18203dbb1843836e46779b271fbc998c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p4 x y → p3 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → (((p2 x1 x2) ∧ (p2 x1 x3) ∧ (∃ x4, (((p3 x4)) ∧ ((p4 x4 x2) ∧ (p4 x4 x3))))) → (x2 = x3)))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p3 x6)) → (∀ x7, ((p2 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p2 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem r51548b38fdf31f2dc8f17413cdf235a0561345fc9661468303e498405a4138f7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p0 x3) ∧ (p2 x4)) → (((p3 x2 x1 x4) ∧ (p4 x3 x2)) → (p5 x3 x1)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem r519f60a2b6fe2129670528bb3aa0692fc4a64b4aabb3c15f3c1a0aa20b37a925 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((x2 = x1) ∧ (∃ x5, (p1 x5) ∧ (p2 x5 x2))) ∧ (∀ x3, ((x3 = x1) ∧ (∃ x4, (p1 x4) ∧ (p2 x4 x3))) → x3 = x2)))) ↔
    ((∀ x6 x7, (p2 x6 x7) → (p1 x6) ∧ (p0 x7)) ∧ (∀ x7, (p0 x7) → (∃ x8, ((p1 x8) ∧ (p2 x8 x7))))) := by grind

theorem r521d8444f65ee540f7bca3367862ed9b5698577e771a8d95a0e11fefb26cc98a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (∀ x2, (p2 x1 x2) ↔ False)))) ∧ (¬ (∃ x3, (((p3 x3)) ∧ (∀ x4, (p2 x4 x3) ↔ False))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r52a0cc0cac08641ce802398c62c75a52e8d8830cf935bbcf022c429fc39e937e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → ((p2 x1 x3) → ((∃ x4, (p3 x1 x4) ∧ (p4 x4 x3)) ∨ (p5 x3))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, ((p2 x5 x6) ∧ ¬ (p5 x6)) → (∃ x7, (p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem r52ceaaeefc63b43a50a216d9c3daba6cf039eebe83ad1c9ea50a7b605ffbdbb4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x y, p3 x y → p0 x) (_h5 : ∀ x y, p3 x y → p5 y) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (((∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)) ∨ (p2 x1 x2)) ∨ (p4 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p4 x5)) → (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r52e4c186af03c19991dfe161413dbd1f9cc817de23b3a35ebbf12ea5db158c37 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (¬ (∃ x1, (((p0 x1)) ∧ ((¬ (p1 x1)) ∧ (¬ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) → ((p2 x2) ∨ (p1 x2))) := by grind

theorem r52ed8306f180c3ce4c261ea3112c93d049bc29f4ee330442517f2c6dec7f17b6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x y, p5 x y → p2 x) (_h5 : ∀ x y, p5 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x1 x3 x2) → (∃ x4, (((p4 x4)) ∧ (p5 x4 x1)))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p3 x5 x6 x7)) → (∃ x8, ((p4 x8) ∧ (p5 x8 x5)))))) := by grind

theorem r538d64b6592f8fd333ec224e4de0a4837bd20e776a8f412a2f56259dfc4afc2b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x2) ∧ ¬ (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))) ↔ False))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r53bb47f23b509e8d0db22295390a07e4e88497e24ca34c39f05968e096eab7a9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p2 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x3 x1 x2) → (p4 x1 x3)))))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p1 x6)) → (p4 x5 x4)))) := by grind

theorem r53ca3744b87561ae1d7077682c3a66d6214f216f75d2daf2c53dbf5ead105d63 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (∃ x4, (p1 x1 x4 x2) ∧ (p1 x1 x4 x3)) → (x2 = x3)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p2 x6)) → (∀ x7, (p1 x5 x6 x7) → (∀ x8, (p1 x5 x6 x8) → x8 = x7)))) := by simp <;> grind

theorem r53e9785a853c35621aa0fbdf5812b47663ffe3eeaae375b2368c0e05b10f8d73 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((p1 x1 x2) ∧ (x2 = x1)) ↔ False))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r5467eb316c52b63ef92e6044f3dcef6179dacd7014d3cc5861649e5490190023 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, ((p1 x3 x2) ∧ (x3 = x1))) → ((p2 x2) ∧ (p3 x1))))) ↔
    (∀ x4 x5, (p1 x4 x5) → ((p3 x4) ∧ (p2 x5))) := by simp <;> grind

theorem r54bbebac99f163c091005a547c0ca112dff714b14818408fb94fe8407be885c6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((¬ (p1 x1 x2)) ∨ (∀ x3, (((p0 x3)) → (((p1 x1 x2) ∧ (p1 x1 x3)) → (x2 = x3))))))) ↔
    ((∀ x4 x5, (p1 x4 x5) → (p0 x4) ∧ (p0 x5)) ∧ (∀ x4, (p0 x4) → (∀ x6, ((p0 x6) ∧ (p1 x4 x6)) → (∀ x7, ((p0 x7) ∧ (p1 x4 x7)) → x7 = x6)))) := by grind

theorem r5532b9eba3f353e5aa5e74865094f8e9dba361a7a9833c95a4a737515c31582a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∃ x3, (((p2 x3)) ∧ (p3 x3 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p2 x5))))) := by grind

theorem r5557aa0610ec797a11d508b8a0baede48a952769d30bfe9b185f3199992c16ee {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((∃ x3, (p1 x1 x2 x3) ∧ (p2 x3)) ∧ (p3 x2)) ↔ (p3 x2)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p3 x5)) → (∃ x6, (p1 x4 x5 x6)))) := by grind

theorem r556eec7b20b25effb4b93e54892995c0bdb31f1816399680622d942130823824 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (p2 x2)))))) ∧ (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3))))) ↔
    (¬ (∃ x5, ((∃ x6, (p0 x6) ∧ (p1 x6 x5)) ∧ (p2 x5)))) := by grind

theorem r55788f94a3fcb9dc3771180babf87eb636617bd0ed377237013cb312c238990d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, ((((p0 x1) ∧ (p1 x1)) ∧ (p2 x1 x2)) → (¬ (∃ x3, ((p3 x2 x3) ∧ (p4 x3)))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r559e0fa10d3893ad898e6375eb8e5d9c29f173452006203dccc38b6fe3de590b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ ¬ ((p1 x1) ∨ (p2 x1))))) ∧ (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) ∧ (¬ (∃ x3, ((p1 x3) ∧ (p2 x3))))) ↔
    (∀ x4, (p0 x4) ↔ ((p2 x4) ∨ (p1 x4))) := by grind

theorem r55b8faa55a1b77f90529c965d121262426287f28ed009788c6c98603780489c0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p5 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p6 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p6 x → ∃ y, p2 x y) (_h5 : ∀ x y z, p2 x y → p2 x z → y = z) (_h6 : ∀ x y, p3 x y → p1 x) (_h7 : ∀ x y, p3 x y → p6 y) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p7 y) (_h10 : ∀ x, p6 x → ∃ y, p4 x y) (_h11 : ∀ x, p5 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p6 x) (_h13 : ∀ x, p0 x → ¬ p7 x) (_h14 : ∀ x, p1 x → ¬ p5 x) (_h15 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, (∃ x5, (((p2 x3 x1) ∧ (p3 x2 x3)) ∧ (p4 x3 x5)) ∧ (((p2 x4 x1) ∧ (p3 x2 x4)) ∧ (p4 x4 x5))) → (x3 = x4)))) ↔
    (∀ x6 x7 x8, (((p1 x6) ∧ (p3 x6 x7) ∧ (p3 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p2 x7 x9) ↔ (p2 x8 x9)) → (¬ (∃ x10, ((p4 x7 x10) ∧ (p4 x8 x10))))))) := by simp <;> grind

theorem r55db96ff2c0cf0252182cc1c93ba30768028595456501d009ac65b0490026443 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, ((p0 x1) ∧ (p1 x1)) ↔ False) ∧ (∀ x2, (p2 x2) ↔ ((p0 x2) ∨ (p1 x2)))) ↔
    (∀ x3, (p2 x3) ↔ ((p0 x3) ∨ (p1 x3))) := by grind

theorem r55dde9f1a5413a80cfe80d03ddeaff6517daa65b86ff74efd2f0f29eb55b04a9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p5 x)) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (∀ x3, (((p2 x2 x3)) → ((p3 x1) → (¬ (p4 x3))))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p3 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r56349568e3011a7c598a589ad41080bf1c0cfecaab3aae2e81c51302b0d3d9f1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∃ x, p0 x) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (p1 x4 x3) ∧ (∀ x5, (p1 x5 x3) → x5 = x4))))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p2 x7)) ∧ (∀ x7, (p2 x7) → (∃ x8, ((p0 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p2 x10) ∧ (p1 x6 x10))))) := by grind

theorem r56c29d67ef967ade614bc496e7662938e062533e0c6e08b086efe15b5209263f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (p2 x1)) → (¬ (p3 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p2 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p3 x8 x7) → (p2 x8))))) := by grind

theorem r578a85d1811329e153781280438d79b79715427722c268142d3a25384c3f0edd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, (p1 x2 x3))))))) ∧ (¬ (∃ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p1 x6 x5)) ∧ (p1 x5 x4))))) ↔
    (¬ (∃ x7 x8, (∃ x9, (p1 x7 x9) ∧ (p1 x9 x8)))) := by grind

theorem r57b238e0b7c0cb4021b84d5754a4e25586578c03435f5278a5c9fc5ed7366231 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (p2 x1 x2)))) ∧ (∀ x3, (((p1 x3)) → ((∀ x4, (((p1 x4)) → (¬ (p2 x3 x4)))) → (p0 x3))))) ↔
    (∀ x5, (((p1 x5)) → ((p0 x5) ↔ (¬ (∃ x6, (p2 x5 x6)))))) := by grind

theorem r5802f023fa335986f0cc3c7fd0dd8b24d7e3427273e959eb333763ff1729d029 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p4 x → (p5 x)) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (¬ (∃ x1, ((∃ x2, ((p0 x2) ∧ ¬ (∃ x3, (p1 x2 x3) ∧ (p2 x3))) ∧ (p3 x2 x1)) ∧ (p4 x1)))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p1 x4 x5) ∧ (p2 x5)))) → (¬ (∃ x6, ((p3 x4 x6) ∧ (p4 x6))))))) := by grind

theorem r580344da2f107f925d1e4417a2129ce3a39429d69127c8757bcb0e3655b9fcb1 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) :
    ((¬ (∃ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)))) ∧ (∀ x3, (((p2 x3)) → ((¬ (∃ x4, ((x4 = x3) ∧ (∃ x5, (p2 x5) ∧ (p0 x5 x4))))) → (p1 x3))))) ↔
    (∀ x6, (((p2 x6)) → ((p1 x6) ↔ (¬ (∃ x7, (p0 x7 x6)))))) := by grind

theorem r58071bf9efbdfe98f82e35181ec9193d89098e32ca4f1b66f00c5637eac36851 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (p1 x1 x2) ↔ False) ↔ (p2 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((p2 x3) ↔ (¬ (∃ x4, (p1 x3 x4)))))) := by grind

theorem r58aa5535823e694c15581c67695433b4b30b0916351e192d810c8f79a4713a0d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (p1 x2 x1))) ∧ (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4)))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ ((p0 x5) ∧ (p0 x6))) := by grind

theorem r58b7290d416e563590b55973e8ef83496d863fb6d86d1c8aaf57954d09fd688a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2 x3, ((p1 x2 x3) ∧ ¬ (x2 = x3)) ↔ (p1 x2 x3))) ↔
    (∀ x4, (((p0 x4)) → (¬ (p1 x4 x4)))) := by grind

theorem r58b8c260e1b9c06488af1684d0e7103113cf328dd32a8163fd6ecf787ba006c5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r58b9e77d8c709b58206396e41d947d7028777ccd3be89871bcdc839c328b8de9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x1 x2)) → (p2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p3 x4))) := by grind

theorem r58ca5fdd6e05ad809cfa0993106a5c2a3d32db0ae54e0b58f23f97008780f761 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1 x2) ∧ (¬ (p2 x2))) → (¬ (p3 x1 x3))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r58ccc093bf8e0def8428668d01e0fd8eca693168a07a89f9a2040258309381d3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x1 x3) ∧ (∀ x4, (p4 x3 x4) ↔ (x4 = x2))))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem r58d5847f84893603bb14d3a3e9230c29f2590ae04b79265675e91a4bc100e9ef {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x3 x1) ∧ (p3 x4 x2)) → (¬ (x3 = x4))))) ↔
    (∀ x5, (((p2 x5)) → ((¬ (∃ x6, ((p3 x5 x6) ∧ (p0 x6)))) ∨ (¬ (∃ x7, ((p3 x5 x7) ∧ (p1 x7))))))) := by grind

theorem r592bbfdc559a8ff1b2151e05eb577ca51839bcd63a232ec585f9f655ce91f38c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p4 x → (p3 x)) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p1 x → ¬ p4 x) :
    ((∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x2)) → (∀ x3, (((p3 x3)) → ((p2 x1 x3) → (¬ (p4 x3)))))))) ∧ (∀ x4 x5, ((True ∧ True) → (((p0 x4) ∧ (p4 x5) ∧ (p2 x4 x5)) → (∀ x6, (((p3 x6)) → ((p2 x4 x6) → (¬ (p1 x6))))))))) ↔
    (∀ x7, (((p0 x7)) → ((¬ (∃ x8, ((p2 x7 x8) ∧ (p4 x8)))) ∨ (¬ (∃ x9, ((p2 x7 x9) ∧ (p1 x9))))))) := by grind

theorem r597fb7a8f1ca96a601b10fb001d8f2ee9e02f98278ecda9d8cea188aa0d1869e {U : Type} (p0 : U → U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x y, p1 x y → p2 x) (_h3 : ∀ x y, p1 x y → p3 y) (_h4 : ∀ x, p2 x → (p4 x)) (_h5 : ∀ x, p4 x → (p2 x ∨ p5 x)) (_h6 : ∀ x, p5 x → (p4 x)) (_h7 : ∀ x, p2 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (p0 x1 x2) → (p1 x1 x2)) ↔
    (∀ x3, (((p2 x3)) → (∀ x4, (p0 x3 x4) → (p1 x3 x4)))) := by grind

theorem r59a9c4cd26ec0bd3a7f9851228d5de2bcbe77061aa2c246d519ef8c8fa6b7dcf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x1 x3) ∧ (∀ x4, (p4 x3 x4) → (x4 = x2))))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem r59cb1c9afea22841aecd5913c7ccaf7683a2f27a83fe66588d3651aa68cc0bd8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y z, p2 x y z → p4 x) (_h4 : ∀ x y z, p2 x y z → p3 y) (_h5 : ∀ x y z, p2 x y z → p5 z) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, (∃ x5, ((x2 = x1) ∧ (p1 x2 x5)) ∧ (p2 x5 x3 x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7 x8, (∃ x9, (p1 x6 x9) ∧ (p2 x9 x7 x8))))) := by grind

theorem r59de3b7c7919e126f8de8f93a94f7c39c4183ab63155ff7efd840426173f12d1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (p1 x2) → (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))))) ∧ (∀ x4, (((p1 x4)) → (∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6) ∧ (p3 x6 x4))))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x8)) → (∃ x9, ((p2 x7 x9) ∧ (p3 x9 x8))))) := by grind

theorem r5aacde755e4f0f17525b9039a327a25f6ee955d9b4af397b5874ef034786c2d3 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3)))) ∧ ((∀ x5 x6, (p0 x5 x6) → (p1 x5) ∧ (p2 x6)) ∧ (∀ x6, (p2 x6) → (∃ x7, ((p1 x7) ∧ (p0 x7 x6))))) ∧ ((∀ x8 x9, (p0 x8 x9) → (p1 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p1 x10) ∧ (p0 x10 x9)) ∧ (∀ x11, ((p1 x11) ∧ (p0 x11 x9)) → x11 = x10))))) ↔
    (∀ x12, (((p2 x12)) → (∃ x13, (p0 x13 x12) ∧ (∀ x14, (p0 x14 x12) → x14 = x13)))) := by constructor <;> intro h <;> grind

theorem r5ab234c9d1ffa8d943b1375ce1e0fc8588914856320122fd7d8aba1fa0d8ea90 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (p1 x1 x2))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, (p1 x3 x4) ↔ (p0 x4))))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ ((p0 x5) ∧ (p0 x6))) := by grind

theorem r5b03ca7d94fc7dc0f1c6cdc22a90b8c3fc226a0f23b802568cc77de28a56fc4b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p4 y) (_h2 : ∀ x, p2 x → (p4 x)) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p4 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p1 x1 x2))) ∨ (¬ (∃ x3, ((p1 x1 x3) ∧ (p2 x3)))) ∨ (¬ (∃ x4, ((p1 x1 x4) ∧ (p3 x4))))))) ↔
    (∀ x5, (((p0 x5)) → ((¬ (∃ x6, ((p1 x5 x6) ∧ (p3 x6)))) ∨ (¬ (∃ x7, ((p1 x5 x7) ∧ (p2 x7))))))) := by grind

theorem r5b1792f2dea11293bce65ead11ac521427b1cba9865d93e99b1d68a111136388 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((True) → (((p0 x1) ∧ (¬ (p1 x1))) → (∀ x2, ((True) → ((p2 x2) → (¬ (p3 x1 x2)))))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p1 x3) ∧ (p2 x4))) := by grind

theorem r5b3b36552bdb5d0c4e760dc6bff116d05950d900dcfa5e02bbae3134c7d48f9a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, (((p0 x1)) → ((p0 x1) → (¬ (∃ x2, (x2 = x1)))))) ↔
    (¬ (∃ x3, (p0 x3))) := by grind

theorem r5b56e26df8fafd9ec14b392b087c1d28075ae18c17485ae2f0876c1d18bbadde {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) ↔ (¬ (∃ x2, (p2 x1 x2)))))) ∧ (∀ x3, (((p0 x3)) → ((p3 x3) ↔ (∃ x4, (p2 x3 x4)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p1 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r5b7c11d2d61a2daef12237989501947aed9fb0e982a5cd138cc4aa397b134f2c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, ((True) → (((p0 x1) ∧ (¬ (p1 x1))) → (p2 x1)))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r5b808638abf8c4bd6a180e9d49f36c1d8d389065e962a5eb7d4e6bcabe8320fc {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (¬ (∃ x4, (p1 x3 x4))))) ∧ (∀ x5, (∃ x6, (p1 x5 x6) ∧ (p3 x6)) ↔ (p0 x5))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8)))) ∧ (∀ x9, (((p2 x9)) → (¬ (∃ x10, (p1 x9 x10)))))) := by grind

theorem r5b87c39ef68ddd26510d3c4f55993a3fe3e861d35d6bf7298dc2a54aefb6bc18 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((∃ x4, (p2 x3 x2 x4)) ∧ (p3 x1 x3)) → (p4 x1 x2)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → ((∃ x7, (p2 x5 x6 x7) ∧ (p5 x7)) → (∀ x8 x9, ((p3 x8 x5) ∧ (x9 = x6)) → (p4 x8 x9))))) := by grind

theorem r5b96fdadcf2e2d99d940229fdcf45b0b1431e96f702f045d01508d91f1c3837d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x2) ∨ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)) ∨ (¬ (p5 x1 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p5 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r5bb189449920a604d0999403aa2f35ff667ea9cd663caedeaf353ace97f711e2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p2 x y → p0 x) (_h6 : ∀ x y, p2 x y → p5 y) (_h7 : ∃ x, p3 x) (_h8 : ∀ x y, p3 x → p3 y → x = y) (_h9 : ∀ x y z, p4 x y z → p3 x) (_h10 : ∀ x y z, p4 x y z → p6 y) (_h11 : ∀ x y z, p4 x y z → p6 z) (_h12 : ∀ x, p3 x → ¬ p5 x) (_h13 : ∀ x, p3 x → ¬ p6 x) (_h14 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∀ x3, (((p2 x1 x3)) → ((∀ x4, (p1 x3 x4) ↔ (x4 = x2)) ∨ (∀ x8, (p1 x3 x8) → (Walk (fun x5 x6 => (∃ x7, (p3 x7) ∧ (p4 x7 x6 x5))) x2 x8))))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p2 x9 x10) ∧ (p0 x10))) → ((∀ x11, (p1 x10 x11) ↔ (p1 x9 x11)) ∨ (∀ x15, (p1 x10 x15) → (∃ x16, (p1 x9 x16) ∧ (Walk (fun x12 x13 => (∃ x14, (p3 x14) ∧ (p4 x14 x13 x12))) x16 x15)))))) := by grind [→ endpoints]

theorem r5be73ef840f01dfe8413a129b8e9d85def40001795733fd43851f8c3872246af {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p0 z) (_h3 : ∀ x, p4 x → (p2 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x2 x3 x1) → (p4 x3)))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p3 x6 x4 x5)) ∧ (p0 x5)) → (p4 x4)) := by grind

theorem r5c8b81d30d07f1073d26a0869bd2b4ab2100ce15657838858fd177aa77e537f6 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((∀ x3, (p2 x2 x3) ↔ (x3 = x1)) ∨ (∀ x4, (p2 x2 x4) → (p3 x4))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (∃ x7, (p1 x5 x7) ∧ (p2 x7 x6)) → ((p3 x6) ∨ (x6 = x5))))) := by grind

theorem r5d68b1b1e0d0fbe4ae3107589f5c54c0be54998735084cbc2ae5f82f0024e985 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p2 x) (_h4 : ∀ x y, p3 x y → p7 y) (_h5 : ∀ x y, p4 x y → p7 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x, p5 x → (p2 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p2 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) → (¬ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))) ↔
    (∀ x4, ((((p2 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r5e6a0ff2b00e4b614a82524d5ef4a1ff5554f75569d62777579708ab8219be25 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((∃ x3, (p1 x1 x2 x3) ∧ (p2 x3))) → (p3 x2))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p0 x6) ∧ (p1 x6 x4 x5)) ∧ (p2 x5)) → (p3 x4)) := by grind

theorem r5e8cb9a05b258a70e810a3d430dede699e718d4b26b7c7cc9da914b6223f1fc2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x1 x3)) → ((p2 x1 x2) → (p1 x3)))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem r5e9533155665bebedfb376b94e49ee40c72fb4d9c7f02430610f21536a6cb4fb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (p2 x1)))) ∧ (∀ x2, ((p0 x2) ∧ ¬ (p1 x2)) → (p2 x2))) ↔
    (∀ x3, (p0 x3) ↔ ((p2 x3) ∨ (p1 x3))) := by grind

theorem r5ea4b536b1455ece152b2c51a009f56e6ca690b5dcd9dfbacfc4942f30d54a42 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (p1 x4 x3) ∧ (∀ x5, (p1 x5 x3) → x5 = x4)))) ∧ (∀ x6 x7, (((p0 x6) ∧ (p2 x7)) → ((∃ x8, (p1 x6 x8)) ∧ (∃ x9, (p1 x9 x7) ∧ (∀ x10, (p1 x10 x7) → x10 = x9)))))) ↔
    ((∀ x11 x12, (p1 x11 x12) → (p0 x11) ∧ (p2 x12)) ∧ (∀ x12, (p2 x12) → (∃ x13, ((p0 x13) ∧ (p1 x13 x12)) ∧ (∀ x14, ((p0 x14) ∧ (p1 x14 x12)) → x14 = x13))) ∧ (∀ x11, (p0 x11) → (∃ x15, ((p2 x15) ∧ (p1 x11 x15))))) := by grind

end Certified
