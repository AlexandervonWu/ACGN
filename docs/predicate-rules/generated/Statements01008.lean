import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rde6efa4de8827459a13cfc281912ac92a371c687c70199d6e37ff0f804223129 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, ((True) → ((p0 x1) → (∃ x2, ((True) ∧ (p1 x2 x1)))))) ∧ (∀ x3 x4 x5, ((True ∧ True ∧ True) → (((p1 x3 x4) ∧ (p1 x5 x4)) → (x3 = x5))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6) ∧ (∀ x8, (p1 x8 x6) → x8 = x7)))) := by grind

theorem rded4f0f6f5317e8ba4a9258752e918aa63cbffc1352c6812f40c7861d2d0ae20 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → ((∃ x5, (((p0 x5)) ∧ ((p2 x3 x5) ∧ (p2 x4 x5)))) → (x3 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem rdf15b1e55412f4c8b37d00dabd0c116455b25669cb281c72f4a76f7e936d8fef {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 t x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p0 t y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ t : Nat, ∀ x, p2 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∃ x3, (p1 x1 x2 x3)) → (∃ x4 : Nat, x1 ≤ x4 ∧ (p2 x4 x2)))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (((∃ x7, (p1 x5 x6 x7) ∧ (p0 x5 x7))) → (∃ x8 : Nat, x5 ≤ x8 ∧ (p2 x8 x6))))) := by simp <;> grind

theorem rdf59280a261abfa963b4db99295ca16d7549815f4587cbbd93ac50401bf6cb1e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p4 x → (p1 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (∃ x3, ((p2 x1 x3) ∧ (p3 x3)))) ∨ (¬ (∃ x4, ((p2 x1 x4) ∧ (p4 x4))))))) ↔
    (∀ x5, (((p0 x5)) → ((¬ (∃ x6, ((p2 x5 x6) ∧ (p3 x6)))) ∨ (¬ (∃ x7, ((p2 x5 x7) ∧ (p4 x7))))))) := by grind

theorem rdf8c3eff39b03e2c4eed1cc9cdb86ea3c758a5dddf8a532f5303cc08a60af440 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((∃ x3, (p1 x3) ∧ (p2 x2 x3)) ∧ ¬ (p3 x2)))))) ↔
    (∀ x4 x5, (p2 x4 x5) → ((p3 x4) ∧ (p1 x5))) := by grind

theorem rdfe69663fd2734ae8b116fd93868f315b7f40288a60307c7b7fa4113ea551a9c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ ((p4 x1 x3) ∨ (p5 x1 x3)))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p2 x4 x5) ∧ (p1 x5))) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))) := by grind

theorem re063a088d9989afb49676dddfaded5e225ad572bb966e4a938b99f283ee70787 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∀ x3 : Nat, x1 ≤ x3 → (p0 x3 x2))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p1 x4 x5)) ∧ (∀ x6 : Nat, x4 ≤ x6 → (p0 x6 x5))))) := by grind

theorem re0f8957c19e9cc73adeeef8c4b1546ea03975a90c4674e88a24bb3d1ea550e13 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∃ x1 x2, ((p0 x1) ∧ (p1 x1 x2))) ↔
    (∃ x3, (∃ x4, (p0 x4) ∧ (p1 x4 x3))) := by grind

theorem re11200102300bba34b5c75409717a2e4d357b6aad0b642a1527910e36d991ec2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ ((p2 x1 x2) ∨ (x2 = x1))) ∧ (∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem re173a615443a05a524b8a55ab8385bc72bbfec4376bcb20bac9519bd9613ba75 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (¬ (∃ x3, ((((p1 x3 x2) ∧ (p0 x3)) ∧ ((∃ x4, (p1 x3 x4) ∧ ((p1 x1 x4) ∧ ¬ (x4 = x2))) ∧ (p0 x3))) ∧ ¬ (x3 = x1)))))))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p1 x5 x6) ∧ (p1 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p1 x8 x6) ∧ (p1 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem re188ce0fbb050a8e1b3cd2a0e662a65c675d5e445ef0b55a6019b55ff0e0b9fb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3) ∧ (p1 x4)) → ((((p2 x1 x3) ∧ (p2 x2 x3) ∧ (p2 x1 x4) ∧ (p2 x2 x4)) → (x1 = x2)) ∨ (x3 = x4)))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem re1b52831a9195432ba9b6193fd1db52ac4351529dc591685ee204e3a4b65dac5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y, p3 x y → p0 x) (_h1 : ∀ x y, p3 x y → p2 y) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p2 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x1 x3) ∧ (p3 x1 x4) ∧ (p4 x2 x3) ∧ (p4 x2 x4)) → (x3 = x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, ((p3 x5 x7) ∧ (p4 x6 x7)) → (∀ x8, ((p3 x5 x8) ∧ (p4 x6 x8)) → x8 = x7)))) := by grind

theorem re1f889932724294113067a91b934c59192468fe9b3021ccd933b863f19449885 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p1 x3)) → (((∀ x4, ((x4 = x2) ∨ (x4 = x3)) → (p2 x1 x4)) ∧ (p3 x2)) → (p3 x3)))))) ↔
    (∀ x5, (((∃ x6, (p2 x5 x6) ∧ (p3 x6))) → (∀ x7, (p2 x5 x7) → (p3 x7)))) := by simp <;> grind

theorem re2059c3d077e727d477513b958006c21e086409a2aa8170f13c3235e5f923ee0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (¬ (∃ x1, (((p0 x1) ∧ ¬ ((p1 x1) ∧ (p0 x1))) ∧ ¬ (p2 x1)))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem re21be6419a2724d90cfa54448c071423a4e3aa5863e2ead483ff1200db299cf9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∃ x2, (p0 x2) ∧ (∀ x3, (p0 x3) → x3 = x2))) ↔
    (∃ x4, (p0 x4) ∧ (∀ x5, (p0 x5) → x5 = x4)) := by simp <;> grind

theorem re2a0a5547599ce769255debf7dfd794baca8c7bee621619ee3555a94ff29a4ff {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x2 x1 x3) → (p4 x1)))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p3 x6 x4 x5)) ∧ (p2 x5)) → (p4 x4)) := by grind

theorem re2d6fa14954f6b1e9b0891b14591c6613af70525c0be8ddf36d013daef21270e {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, x1 ≤ 0 → ((¬ (∃ x2, (p0 x1 x2))) ∧ (¬ (∃ x3, (p1 x1 x3))))) ↔
    (¬ (∃ x4, ((p0 0 x4) ∨ (p1 0 x4)))) := by grind

theorem re2e1db6012c37cd789d2fd629df5a55f8ba17ac6a65d7e6fd95e2b5ab5d85b20 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (∃ x4, (p0 x4) ∧ (p1 x4 x3)) ↔ (p2 x3)) ∧ (∀ x5, (((p2 x5)) → (∀ x6 x7, (((p0 x6) ∧ (p0 x7) ∧ (x6 ≠ x7)) → (((p1 x6 x5) ∧ (p1 x7 x5)) → (x6 = x7))))))) ↔
    ((∀ x8 x9, (p1 x8 x9) → (p0 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p0 x10) ∧ (p1 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p1 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p2 x12) ∧ (p1 x8 x12))))) := by grind

theorem re305c20cba10f2ccee59facbd6088c1ff3e4664a09ff0fb57dd4732ec011b340 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2 x1)) → (p2 x2))))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem re326ee8383afb39dba2063b7a5163ff53f41e969b22b71e68da914de1d45a779 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p2 x → ∃ y, p3 x y) (_h4 : ∀ x y z, p3 x y → p3 x z → y = z) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p2 y) (_h7 : ∀ x, p1 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((∀ x4, (x4 = x2) ↔ (p3 x3 x4)) ∧ (p4 x1 x3)))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∃ x7, ((p4 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem re32bb749f3b1b4d52bfdda38d564be96aefe2520722ea60e6d1ae0702856af45 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p3 y) (_h3 : ∀ x y z, p2 x y z → p4 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    ((∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (p2 x1 x2 x3)))))) ∧ (∀ x4, (((p1 x4)) → (∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x4 x6))))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x8)) → (∃ x9, (p2 x7 x8 x9)))) := by grind

theorem re34ae07383d6100895636bfe8043e731156bdc3d455c468d854c09b4678094f9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, ((True) → ((p0 x1) → (¬ (p1 x1 x1))))) ↔
    (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2)))) := by grind

theorem re35189c33f3c12f86be2c026297171e695f525e504c2a34fa2dbfbabd39e00a3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∀ x2, (p2 x2 x1) → (∃ x3, (p3 x2 x3) ∧ (p4 x3 x1))))) ↔
    (∀ x4, (((p5 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p1 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem re3fa53acda22ca2a7548d8e99ece395e30fd9aea0e6b29fc563909c1109abd6c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (¬ (∃ x3, (((p2 x2 x3)) ∧ (p3 x3)))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem re479190ebb77121eefee33599b97c155ff20600da9f883f0f163f0cfaabeb0f5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem re4a5f9211bfe6b20336255abed2695fc9683cf2b01239385af85494cdef119a8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p4 x y → p0 x) (_h2 : ∀ x y, p4 x y → p3 y) (_h3 : ∀ x y, p5 x y → p3 x) (_h4 : ∀ x y, p5 x y → p2 y) (_h5 : ∀ x, p3 x → ∃ y, p5 x y) (_h6 : ∀ x y z, p5 x y → p5 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p3 x) (_h9 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((x1 = x2) → (∃ x4, (((p3 x4)) ∧ ((p4 x1 x4) ∧ (p5 x4 x3))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p2 x6)) → (∃ x7, ((p4 x5 x7) ∧ (p5 x7 x6))))) := by grind

theorem re4bdc34420c71301ad55382afdac866e5ae1dd38e83e9048596455d4905c10e2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (p3 x2)))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, (p2 x4 x3) → (p3 x4))))) ↔
    (∀ x5 x6, (p2 x5 x6) → ((p3 x5) ∧ (p0 x6))) := by grind

theorem re4e4f0589482f33dd1be7bc85c74f07b03d2ac8c789d8e9ad164f43164d86a81 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∃ x3 : Nat, x1 ≤ x3 ∧ (∀ x4 : Nat, x3 ≤ x4 → (p1 x4 x2)))))) ↔
    (∃ x5 : Nat, 0 ≤ x5 ∧ (∃ x6, (((p0 x5 x6)) ∧ (∀ x7 : Nat, x5 ≤ x7 → (p1 x7 x6))))) := by simp only [Nat.zero_le, true_and]; exact eventualTail _ _ _h0

theorem re4fdf99c1a3abdbd998127f3c3185f5ff3e49469c688471ffc7f362590b910af {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p3 x → (p0 x ∨ p1 x)) (_h5 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2)))) ∧ (∀ x3, (((p1 x3)) → (¬ (∃ x4, (p2 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p1 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem re503375a70a9c746e4a24496e0cb70146a22462bf2d977a6126654e54ece3c9b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x ∨ p6 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p5 x) (_h3 : ∀ x y, p2 x y → p7 y) (_h4 : ∀ x y, p3 x y → p7 x) (_h5 : ∀ x y, p3 x y → p8 y) (_h6 : ∀ x, p4 x → (p8 x)) (_h7 : ∀ x, p5 x → (p0 x)) (_h8 : ∀ x, p6 x → (p0 x)) (_h9 : ∀ x, p0 x → ¬ p7 x) (_h10 : ∀ x, p0 x → ¬ p8 x) (_h11 : ∀ x, p5 x → ¬ p6 x) (_h12 : ∀ x, p7 x → ¬ p8 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, ((∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)) ∧ (p4 x2))))))) ↔
    (∀ x4, ((((p5 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem re50802725eaa6110215341fb1576684e23670cb27b20bba82542d97f0acb7c8a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1 x2) → ((¬ (x1 = x2)) ∧ (¬ (p2 x1 x2)) ∧ (∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)))) ∧ (((¬ (x1 = x2)) ∧ (¬ (p2 x1 x2)) ∧ (∃ x4, (p2 x1 x4) ∧ (p2 x4 x2))) → (p1 x1 x2))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) ↔ (((∃ x7, (p2 x5 x7) ∧ (p2 x7 x6)) ∧ ¬ (p2 x5 x6)) ∧ ¬ (x6 = x5))))) := by grind

theorem re544b1949233fa7515360400c24b85947c42e0e07872ad993f61a39959120775 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1 x2) ∧ (p1 x2 x1)) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem re57591048fe333f4b8263d9d55526bdb1fa6dd0bc44656c1a295d2f7d3baefb0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem re57e35c69590877f59d8fd05822038a2532f68efb861ce5cd6a4dc4c133f9fc1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p4 x y z → p2 x) (_h2 : ∀ x y z, p4 x y z → p0 y) (_h3 : ∀ x y z, p4 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (∀ x2 x3, (((p2 x2) ∧ (p3 x3)) → (¬ (p4 x2 x1 x3))))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p4 x6 x4 x5)) ∧ (p3 x5)) → (p1 x4)) := by grind

theorem re626a8e717b9dd3170bf0cdc3e2fe79488ed4633db2b8087ea7103566684ee23 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → ((¬ (p3 x2)) → (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2)))) ∨ (p3 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem re6929d38e0ce96efd8ca21abe2e704f9eb70be53d13f17fac408626fa7c1b96a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → ((p2 x1) ∧ (p3 x2))))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p3 x3) ∧ (p2 x4))) := by grind

theorem re6be7265e684c86680cd2506a0abdb13348fe0e50bc2229cc8b89113748d52ae {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((p1 0 x1) → (∀ x2 : Nat, x2 ≤ 0 → (¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by grind

theorem re6c68ae99c0b3c6dbaeb4502025a5c87c1874c8248c5eff5869ebba579358c39 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    ((∀ x1 x2, ((p0 x1) ∧ (p1 x1 x2)) → (p0 x1) ∧ (p2 x2)) ∧ (∀ x1, (p0 x1) → (∀ x3, ((p2 x3) ∧ ((p0 x1) ∧ (p1 x1 x3))) → (∀ x4, ((p2 x4) ∧ ((p0 x1) ∧ (p1 x1 x4))) → x4 = x3)))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, (p1 x5 x6) → (∀ x7, (p1 x5 x7) → x7 = x6)))) := by grind

theorem re6ca60b54a8f5ff46a6902357bba78474625271eab10878377c9caa4e227d653 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (∀ x2, (p2 x2 x1) ↔ ((p0 x2) ∧ ¬ (x2 = x1)))))) ↔
    (∀ x3, (((p1 x3)) → (∀ x4, (p2 x4 x3) ↔ ((p0 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem re6fa83bf6e4e41f18f3c4ad7f1ab30522c9bfc67d814e4ad362ee25a354f9780 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x ∨ p3 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p0 y) (_h3 : ∀ x, p2 x → (p0 x)) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, (p1 x1 x2) ↔ False)) ↔ (p2 x1)))) ↔
    ((∀ x3, (((p2 x3)) → (∃ x4, (p1 x3 x4)))) ∧ (∀ x5, (((p3 x5)) → (¬ (∃ x6, (p1 x5 x6)))))) := by grind

theorem re75c12bc7a13dfab5829ad620944b7492e12df2d4915f28d6f3f5af536f9130b {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → (∀ x2 : Nat, 0 ≤ x2 → ((p1 x2 x1) → (∃ x3 : Nat, x3 ≤ x2 ∧ (¬ (p1 x3 x1))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, (((p1 x4 x5)) → (∃ x6 : Nat, x6 ≤ x4 ∧ (¬ (p1 x6 x5)))))) := by grind

theorem re790f5df9e0131ebd46181fb82f3266fddbdac7ff37be7c97c928cd0b1c55661 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((∃ x2, (p0 x1 x2) ∧ (p1 x2))) → (p2 x1))) ↔
    (∀ x3 x4, (p0 x3 x4) → ((p2 x3) ∧ (p1 x4))) := by grind

theorem re79a9beccf155c62759505f1924d33b907805e726c867a95d92d71051b7d8743 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (x2 = x1))))) ↔
    (¬ (∃ x3, (p0 x3))) := by grind

theorem re7ab03725787204c02a523d2204a4591e3d7a22f0238c8af2cdc2a576fe17512 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p6 x)) (_h2 : ∀ x y, p2 x y → p4 x) (_h3 : ∀ x y, p2 x y → p7 y) (_h4 : ∀ x y, p3 x y → p7 x) (_h5 : ∀ x y, p3 x y → p6 y) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem re7d7cc8ac7e18f635d30a7413c0fd96b5f286d5bb7c0eef51ece5b9b7b5e4598 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p2 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x3 x1 x2) → (p4 x1 x3)))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p1 x6)) → (p4 x5 x4)))) := by grind

theorem re8373797a893762119bd9949215c7056487014ddb29d264a0127077ca962f791 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem re8840065748a07ead538bd0057c45e25d25a2d538e73cc3cb0b4991399ee00f1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) :
    (∀ x1, (((p0 x1)) → (∀ x4, (((Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) ∨ (x4 = x1)) ∧ (p2 x4)) ↔ (p2 x4)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p2 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p1 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem re8cc0d92ed78919185044cbdf067c6d13235359a810e134e208ea29a66a929b8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x2 x3)) ∧ (∀ x4, (p3 x3 x4) ↔ (x4 = x1)))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem re8f3e19faf5a2e2ddf5debe496ee42d0a618b64952e689161e7f306091574948 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, (((p0 x2)) ∧ (p2 x2 x1))))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p2 x4 x3)) ∧ (p1 x3)))) := by grind

theorem re936c8e35effbd3595c9d0441ce5e6e2c681278b33d84f6ecc32b9415cedc81e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p0 x3)) → ((∃ x4, (p1 x4 x3)) → (p3 x3))))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p2 x5) ∧ (p3 x6))) := by grind

theorem re93dba70e76641828607932bb7f06cd90c9e452bd3301ad3d08585e02c3d01c8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x1) ∧ (∀ x3, (p1 x1 x3) → (p3 x3))))) ↔
    (∀ x4 x5, (p1 x4 x5) → ((p2 x4) ∧ (p3 x5))) := by grind

theorem re983c51970e4f7c6a9f2ee76ae2884e8cb35e02fb996db4cef2132db1dcfa5da {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p0 x2)) → ((p1 x2 x1) ↔ ((¬ (x2 = x1)) ∧ (¬ (p2 x2 x1)) ∧ (∃ x3, (((p0 x3)) ∧ ((p2 x2 x3) ∧ (p2 x3 x1)))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem re996391b5204d5ddb98275d1805a7789128860679e5c5845890517f33c28eae4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2) ∧ (p2 x1 x2)) → (p3 x1)))) ↔
    (∀ x3 x4, (p2 x3 x4) → ((p3 x3) ∧ (p1 x4))) := by grind

theorem re9cff4963422137def93122661e771458474e80e01a64dcff772e29d377eaa30 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x1 x2) ∧ (p1 x2 x1))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)))) := by grind

theorem rea5d2a7152b9ecf262bd219fd7b7a5735609b789eacd58aaa9e41cc95cfa3430 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (p2 x1))))) ∧ (∀ x2, (((p0 x2)) → ((¬ (p1 x2)) → (p2 x2))))) ↔
    (∀ x3, (p0 x3) ↔ ((p1 x3) ∨ (p2 x3))) := by grind

theorem read2dd33f3564bccc693a325d00ea6d7c3baa1897be524eb4f3a02c0c7005b9d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((¬ (x3 = x4)) ∧ (p2 x3 x1) ∧ (p2 x4 x2)) → (¬ (x1 = x2))))))) ∧ (∀ x5, (((p1 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p0 x7)) → (∃ x8, (p1 x8) ∧ (p2 x8 x7))))) ↔
    ((∀ x9 x10, (p2 x9 x10) → (p1 x9) ∧ (p0 x10)) ∧ (∀ x10, (p0 x10) → (∃ x11, ((p1 x11) ∧ (p2 x11 x10)) ∧ (∀ x12, ((p1 x12) ∧ (p2 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p1 x9) → (∃ x13, ((p0 x13) ∧ (p2 x9 x13))))) := by grind

theorem reaf718595d9faa20bc97cc28e03af43c5274d3e5bb4eddbc535e82dc8187530b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x3 x1) → (¬ (p3 x3 x2))) ∨ ((p3 x3 x2) → (¬ (p3 x3 x1)))))) ↔
    (∀ x4, (((p2 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p1 x6))))))) := by grind

theorem reb659be06d8060c5b88910812a2c0354323d61c14c48d10d4133b51227adfe2a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1 x3) ∧ (p3 x1 x2)) → (p2 x2)))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem reb86c3ae6d6fdc72806df59a9c1830d3b4ec6a39e112a9ef6ff65f52b6f4e919 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p7 x)) (_h2 : ∀ x y, p3 x y → p5 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p7 y) (_h6 : ∀ x, p5 x → (p6 x)) (_h7 : ∀ x, p6 x → (p5 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p1 x → ¬ p6 x) (_h10 : ∀ x, p1 x → ¬ p7 x) (_h11 : ∀ x, p5 x → ¬ p8 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x1 x2) → (¬ (p4 x2 x3))))))))) ↔
    (∀ x4, ((((p5 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p2 x5)))))) := by grind

theorem rec0493773a13dedc77f62e0bfa083cce5da62671c9203b65ae605ed5cfb2f550 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p1 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p5 x) (_h10 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → ((p3 x1 x2) ∨ (∀ x3, (p3 x1 x3) → (p4 x3)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) → ((p4 x5) ∨ (x5 = x4))))) := by grind

theorem rec1186c8877e4ae29ce48f0de693f3f1765066cca144d89968637133f75f1bec {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((x1 = x2) ∧ ¬ (p0 x1 x2)) ↔ (x1 = x2)) ↔
    (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3)))) := by grind

theorem rec1c95ffcb62a38d42c8b4e91ae8c6bf4feff9924783fcb5c2ebe6492fd44836 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (p3 x2)) ∨ (∃ x3, (((p0 x3)) ∧ ((p4 x1 x3) ∧ (p5 x3 x2))))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → ((p2 x4 x5) → ((p3 x5) ∨ (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, ((p2 x7 x8) ∧ ¬ (p3 x8)) → (∃ x9, (p4 x7 x9) ∧ (p5 x9 x8))))) := by grind

theorem rec409d1d165899e86624f1fb5b50c08c6d332eca9d03d03fa5ebc45b52005034 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x3 x1) ∧ (p3 x1)) → ((p2 x3 x2) → (p3 x2))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem rec4d82bba09c5accd3168ee979c294d8c606ed2e5b41a28eb02fec4383199171 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (∀ x3, (((p1 x3)) → ((p2 x1 x3) → (p3 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem rec5c9c479f16e9f9a455109c092ff8f3ce8fe5eafddffc24e31ec9c044cad50e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p1 x4 x3) ∧ (p0 x4)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem rec7aa8ce3b221827ea75431595d30fb78bbb48be66fcdf90e98379563ede68ce {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, (p0 x1 x2) → ((p0 x1 x2) ∧ (p0 x2 x1))) ↔
    (∀ x3 x4, (p0 x3 x4) ↔ (p0 x4 x3)) := by grind

theorem rec8b25302b7ec7683909671a403f74f1437ec8c82f5e42cec68b4e60c6b55476 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) ↔ (((∃ x3, (p2 x2 x3) ∧ (p2 x3 x1)) ∧ ¬ (p2 x2 x1)) ∧ (¬ (x1 = x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rec8bab099cef944b4518df56fb741cdadcd3ac1838b7ac40d741b0572d2e08b3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → ((p3 x2) ∨ ((¬ (p3 x2)) ∧ (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem recbb56fc2be368da81057e5f4f86dd02e662940faa5af485220aa1c18067ccc4 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ ((p2 x1 x3) ∧ (p2 x3 x2) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)) ∧ (¬ (x2 = x3)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem red1aaf36ff571a1441a09f9a20524be570cb3bfddb44a9f3e0f8bad548b5b75c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))) ∨ (∃ x4, (p5 x1 x4) ∧ (p4 x4 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p3 x5 x7) ∨ (p5 x5 x7)) ∧ (p4 x7 x6)))) := by grind

theorem rede25a3b55bbb859319904e468962db7662d9a670bb0e4ae351f58ffbc41f552 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p1 x)) :
    (¬ (∃ x1, ((∃ x2, (p0 x1 x2) ∧ ((p1 x2) ∧ ¬ (p2 x2))) ∧ (p2 x1)))) ↔
    (∀ x3, (((p1 x3)) → ((p2 x3) → (∀ x4, (p0 x3 x4) → (p2 x4))))) := by grind

theorem rede29148b7a8d1dde1470bae2de0e9328f32cc1363b8056bc3ee3b1f8002b8e1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ (∃ x3, ((x3 = x1) ∧ (p2 x3))))))) ∧ (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((x5 = x4) ∧ (p2 x5)))) → (∃ x6, (((p0 x6)) ∧ (p1 x4 x6))))))) ↔
    (∀ x7, (((p0 x7)) → ((p2 x7) ↔ (¬ (∃ x8, (p1 x7 x8)))))) := by grind

end Certified
