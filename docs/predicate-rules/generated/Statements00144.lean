import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r1c29bbb501f49cab9940fe4a4c13bd6f5619cb36a0af521cc31e21521efedcd1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, ((p0 x1) ∧ (∃ x2, (p1 x1 x2) ∧ (p2 x2))) → (p3 x1)) ∧ (∀ x3, (((p2 x3)) → (∃ x4, ((p3 x4) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p1 x8 x7) → (p3 x8))))) := by grind

theorem r1c65e62bcddb9f62fc54681fd9a9180c28699fb85d0e31a7bb8f14bad9e0014e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p0 x2)) ∧ ((p1 x1 x2) ∧ (p1 x2 x1))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)))) := by grind

theorem r1c8802783613e975f2ca0703d49d620c13eed31c701f0c7358711f86030e596b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) ↔ False) ↔
    (¬ (∃ x3, ((∃ x4, (p2 x4) ∧ (p0 x4 x3)) ∧ (p1 x3)))) := by grind

theorem r1cb202ec5dcb02b7e4d4cb2b58a50ce970c75d7c037fcb9b359c54eade8161d9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p5 z) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((∃ x4, (p2 x3 x1 x4)) ∧ (∃ x5, ((x5 = x2) ∧ (p3 x5 x3)))) → (∃ x6, ((x6 = x2) ∧ (p4 x6 x1)))))) ↔
    (∀ x7 x8, (((p1 x7) ∧ (p0 x8)) → ((∃ x9, (p2 x7 x8 x9) ∧ (p5 x9)) → (∀ x10 x11, ((p3 x10 x7) ∧ (x11 = x8)) → (p4 x10 x11))))) := by simp <;> grind

theorem r1cf54d5ed1d3e6a5f21d8fbdbc4d74a8c65ee55ca4a67dd7d7b31ab948a59977 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p2 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x1 x3) ∧ (p4 x3 x2))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r1d305d798fb49947b1aa6ea13c5a6e99468b9f3d6ee8b3c643eb9b500ab1ed39 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ ((¬ (p1 x1)) ∧ (¬ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) → ((p1 x2) ∨ (p2 x2))) := by grind

theorem r1e72dd41f1b69a055601ffba84710990210130e8cc42dc248fe569d3018196e0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (((∀ x1 x2, ((p0 x1) ∧ (p1 x1 x2)) → (p0 x1) ∧ (p2 x2)) ∧ (∀ x1, (p0 x1) → (∃ x3, ((p2 x3) ∧ ((p0 x1) ∧ (p1 x1 x3)))))) ∧ (¬ (∃ x4 x5, ((p3 x4) ∧ (p1 x4 x5))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p1 x6 x7)))) ∧ (∀ x8, (((p3 x8)) → (¬ (∃ x9, (p1 x8 x9)))))) := by grind

theorem r1e7f3978cd048c4f970d15dacb7ab6bb9559ac9dd66a4e5be6faf56106915a59 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1, (((p0 0 x1)) → (∃ x2 : Nat, x2 ≤ 0 ∧ ((p1 x2 x1) ∧ ¬ (p0 x2 x1))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p0 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p0 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem r1ef5317c87e57af69985b050a12fdae433a7d860ee63d017cddd2effba219f87 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1, (p0 x1) ↔ ((p1 x1) ∧ ¬ (∃ x2, (p2 x2 x1) ∧ (p1 x2)))) ↔
    (∀ x3, (((p1 x3)) → ((p0 x3) ↔ (¬ (∃ x4, (p2 x4 x3)))))) := by grind

theorem r1f2c817ade67d7c4c5cd1a5d51952b4f3a88204281e4d54ac220ddfaa700764f {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((True ∧ True) → (¬ (p0 x1 x2)))) ↔
    (¬ (∃ x3 x4, (p0 x3 x4))) := by grind

theorem r1f6f98596f7a5b855e1d0d3944102c77d23a286d6a999fb1e7e8fb27d244da90 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (∃ x2, (((p2 x2)) ∧ (p3 x1 x2)))))) ↔
    (∀ x3, (((p1 x3)) → (∃ x4, (p3 x3 x4)))) := by grind

theorem r1f7a3c4ec6c908b8a2000192238d9c8194e83d4654692e88ffe6b3f938e79c5a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (∀ x3, (((p1 x3)) → ((p2 x1 x3) → (p3 x3))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r1f9bbab81a4f5ef03c4cdd29d0b941e7ff4f57e07b3eca301b865bc1ef017692 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) ∧ (Walk (fun x5 x6 => (p1 x5 x6)) x1 x2)))) ↔
    (∀ x7, (((p0 x7)) → (∀ x10, (p0 x10) ↔ (x7 = x10 ∨ Walk (fun x8 x9 => (p1 x8 x9)) x7 x10)))) := by grind [→ endpoints]

theorem r1fa8e4b88808ddbb7e0296bac6c973cef06eac461e0a58ae80fd8b6fc42baf2e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∀ x2, (p2 x1 x2) ↔ False))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (p0 x4) ∧ (p2 x4 x3))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r1fdfe8e20f589aac88ebc12714ae87b9b1e04de8f152a2bd0dedb96c7455bd61 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (p0 x1) → (∃ x2, (p1 x2) ∧ (p2 x1 x2))) ∧ (∀ x3, (p0 x3) → (∃ x4, (p2 x3 x4) ∧ (p1 x4)))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) := by grind

theorem r200fb5a7d36ed227a19a18635d92fbabcf795bfff29b53baae161db856fee5b1 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((¬ (∃ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ ¬ (p2 x1)))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (p0 x4 x3))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p0 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p0 x8 x7) → (p2 x8))))) := by grind

theorem r203a54e2d7ccead0241f889afd91d40a849a954af44f44d5cd058cb023580159 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((p1 x1 x2) ∧ (p0 x2)))))) ↔
    (¬ (∃ x3 x4, (p1 x3 x4))) := by grind

theorem r207699c63b3e66e2537c760713b7a3abdc32ba2f0b4b38b19c2f42e171a31fef {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, ((p0 x1 x2) ∧ ¬ (x1 = x2)) ↔ (p0 x1 x2)) ↔
    (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3)))) := by grind

theorem r20b11f06f2dca8ba7d536487ef59725deb9b93a322e63c42a579de534c7f689a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, ((∃ x4, (p2 x2 x4) ∧ (p3 x4 x3)) ∧ (x3 = x1))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem r20d4b4afb1d16aae1ed850425f21d8a8bb1e8246e31c0164d270aa0c3d51d99c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ ((p1 x3) ∧ (p2 x3 x1)) ∧ ((p1 x4) ∧ (p2 x4 x1))) → ((((¬ (x3 = x4)) ∧ (¬ (x1 = x2))) → (¬ (p2 x3 x2))) ∨ (¬ (p2 x4 x2))))) ↔
    (∀ x5 x6 x7, (((p1 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by simp <;> grind

theorem r213f602691cecbc156fdb3415ffd85b372740a2be37121052a89385d78662387 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3)) → (((p2 x1 x3) ∧ (p2 x2 x3)) → (x1 = x2)))) ∧ (∀ x4, (p1 x4) → (∃ x5, (p0 x5) ∧ (p2 x5 x4)))) ↔
    (∀ x6, (((p1 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r2156fbbc4dbf89b57d152374d7e19745f03c432a4f8902b8958f0c6cd4d89730 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2)))) ∧ (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (x3 = x4))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (p1 x5 x5)))) := by grind

theorem r21a4b1f3da669961dc250993577c60cd798c5728e29281534fbba9c00a173c54 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2))))) ∧ (∀ x4 x5, (((p1 x4) ∧ (p1 x5)) → ((∃ x6, (((p2 x6)) ∧ ((p0 x4 x6) ∧ (p0 x5 x6)))) → (x4 = x5))))) ↔
    (∀ x7, (((p2 x7)) → (∃ x8, (p0 x8 x7) ∧ (∀ x9, (p0 x9 x7) → x9 = x8)))) := by grind

theorem r21ae609581ca18aebf9e11cbea93187f8908a9696509a4a8f9ef9ccf1cd9f7f7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p0 x)) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ (¬ (∃ x3, (∃ x4, (p2 x3 x4) ∧ ((p0 x4) ∧ ¬ (p3 x4)))))) ↔
    (∀ x5 x6, (p2 x5 x6) → ((p1 x5) ∧ (p3 x6))) := by grind

theorem r21f988f8f6d49c42e888e6e9d3fe085338b1ddfb1912f44b31cb8c83e8b11b3c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, ((∃ x2, (p0 x2) ∧ (p1 x1 x2)) ∧ ¬ (p2 x1)))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (((p2 x4)) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p1 x8 x7) → (p2 x8))))) := by grind

theorem r227fa4f3fe8ded369bf8370570bb225c948e5f1810cbda4dc24dbe764f2f0f33 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x1 x2) ∧ (p1 x1 x3) ∧ (x2 ≠ x3)) → (¬ (∃ x7 x8, (((x7 = x2) ∧ (x8 = x3)) ∧ (Walk (fun x4 x5 => (∃ x6, ((p2 x1 x4) ∧ (p3 x4 x6)) ∧ ((p2 x1 x5) ∧ (p3 x5 x6)))) x7 x8)))))) ↔
    (∀ x9 x10 x11, (((p0 x9) ∧ (p1 x9 x10) ∧ (p1 x9 x11) ∧ (x10 ≠ x11)) → (¬ (Walk (fun x12 x13 => (∃ x14, ((p2 x9 x12) ∧ (p3 x12 x14)) ∧ ((p2 x9 x13) ∧ (p3 x13 x14)))) x11 x10)))) := by grind [→ endpoints]

theorem r22c1e237859b359ff54e1e2cfed284120070eca52f0889dbf800e1c9d67061e0 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∀ x3 : Nat, x1 ≤ x3 → (∀ x4 : Nat, x3 ≤ x4 → (p1 x4 x2)) ∨ (∃ x5 : Nat, x1 ≤ x5 ∧ x5 < x3 ∧ (p1 x5 x2)))))) ↔
    (∃ x6 : Nat, 0 ≤ x6 ∧ (∃ x7, (((p0 x6 x7)) ∧ (∀ x8 : Nat, x6 ≤ x8 → (p1 x8 x7))))) := by grind

theorem r230476241ce1c41bfc96d7d9a8fc669d6e96772586e83afd0c344a8cb819f61f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p4 x → (p1 x)) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → ((∃ x3, (((p0 x3)) ∧ ((p3 x3 x2) ∧ (¬ (p4 x2)) ∧ (p5 x1 x3)))) ∨ (p4 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p4 x5)) → (∃ x6, (p5 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r237cc749c23db6d340de8cd3eabcf1b3b1706a0db0f529ef562da287c7ff6bce {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2)) ∧ (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3)))) ∧ (∀ x5, (((p2 x5)) → (∃ x6, (((p1 x6)) ∧ (p0 x6 x5)) ∧ (∀ x7, (((p1 x7)) ∧ (p0 x7 x5)) → x7 = x6))))) ↔
    (∀ x8, (((p2 x8)) → (∃ x9, (p0 x9 x8) ∧ (∀ x10, (p0 x10 x8) → x10 = x9)))) := by grind

theorem r23bd0d55270c10d4bbe1e338907159abee6ad863d465d00f4028e3795f6359ac {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ (∃ x3, (((p0 x3)) ∧ ((p2 x3 x2) ∧ (p2 x1 x3) ∧ (¬ (p2 x1 x2)) ∧ (¬ (x2 = x1)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r23c5e8b20a1d088e3f9d9006209611858841ca7ede9e87478c674286224afee2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∃ x3, (((p2 x3)) ∧ (∀ x4, (p3 x3 x4) ↔ (x4 = x2)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, ((∃ x7, (p3 x6 x7) ∧ (p1 x5 x7)) ∧ (p2 x6))))) := by grind

theorem r23d2e97b4ffb2d2e8f6073ecea76059c95551ea6f943cc654c637c8388af1457 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (p1 x1 x1)))) ∧ (∀ x2, (((p0 x2)) → (¬ (p1 x2 x2))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (x3 = x4)))) := by grind

theorem r23d31bd5c3e9a3be5d516f2ba1ba8e0671d5e76ef65641eae61d4de389810405 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((¬ (p1 x1)) → (p2 x1)) ∧ ((¬ (p2 x1)) → (p1 x1))))) ↔
    (∀ x2, (p0 x2) → ((p1 x2) ∨ (p2 x2))) := by grind

theorem r23fe3df36d477292dc822e117fcd5c9051d412c44fede275b91d5b881ddca972 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, x1 ≤ 0 → (∃ x2 : Nat, x2 ≤ x1 ∧ ((¬ (∃ x3, (p0 x2 x3))) ∧ (¬ (∃ x4, (p1 x2 x4)))))) ↔
    (¬ (∃ x5, ((p0 0 x5) ∨ (p1 0 x5)))) := by grind

theorem r2419602aacf1b612240ab4a7013ad93ab643f51a73d4ae02405b7ecca5abc6bf {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2) ∧ (p2 x2)) → (p3 x1)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p1 x8 x7) → (p3 x8))))) := by grind

theorem r24658fca4c38a41ef3aace9f373fc2b55176e5f29ac7add1b2cf770a3d40319e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, ((x2 = x1) ∧ (∃ x4, (p1 x4) ∧ (p2 x4 x2 x3)))))) ↔
    (∀ x5, (∃ x6, (∃ x7, (p1 x7) ∧ (p2 x7 x5 x6)) ∧ (p1 x6)) ↔ (p0 x5)) := by grind

theorem r24a1b59e1b974cd5e3ea68531e7e531853206f23cf68730ed51290b3e5328adc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∀ x2, (((p1 x2)) → (¬ (p2 x2 x1))))))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, ((p1 x4) ∧ (p2 x4 x3))))) := by grind

theorem r24d62fe741be282f124d8598f8f9950f1de477bda090955b5908ff721aa24fc0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (x1 = x2)))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem r25256a1ff3332cd72b54326ac45ede87899ce1ff2308f641f16c537f44e8b97a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x2))))) ↔
    (¬ (∃ x3, (p1 x3))) := by grind

theorem r2544e3d7ecc8797bf5787b92b34d278bdfee93365e17a63690e81d76d751c379 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3, (p0 x3) → (∃ x4, (p1 x4) ∧ (p2 x4 x3)))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, ((p1 x6) ∧ (p2 x6 x5))))) := by grind

theorem r25b6a99b020894b254e8559eb46d3d572c4c6d7e1ec4a9474ed3bc7124d21607 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, ((p0 x1 x2) ∧ ¬ (p1 x1 x2)) ↔ (p0 x1 x2))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (¬ (∃ x4, ((p1 x3 x4) ∧ (p0 x3 x4))))) := by grind

theorem r25bf945284e5c527c53fef5e6c0fe86f940c4488138f5120d8eb10f2d5c6a3f6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p7 x)) (_h1 : ∀ x, p3 x → (p7 x)) (_h2 : ∀ x y, p4 x y → p0 x) (_h3 : ∀ x y, p4 x y → p2 y) (_h4 : ∀ x y, p5 x y → p2 x) (_h5 : ∀ x y, p5 x y → p1 y) (_h6 : ∀ x, p6 x → (p1 x)) (_h7 : ∀ x, p7 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p7 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p2 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p2 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (((p3 x1) ∧ (p4 x1 x3) ∧ (p5 x3 x2)) → (¬ (p6 x2))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p3 x4))) → (¬ (∃ x5, ((∃ x6, (p4 x4 x6) ∧ (p5 x6 x5)) ∧ (p6 x5)))))) := by grind

theorem r25cc9adfa262a01ceb399ce3a6d471aa2a9ba528fba84f819d1c2ed5e65a9141 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (¬ (∃ x1, (((p0 x1)) ∧ ((¬ (p1 x1)) ∧ (¬ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) → ((p1 x2) ∨ (p2 x2))) := by grind

theorem r262c1f36995882054246ac02512a8f1c20d066c70a35e1297ba76c089b5da93b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y z, p2 x y z → p0 x) (_h2 : ∀ x y z, p2 x y z → p4 y) (_h3 : ∀ x y z, p2 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x2) → (∃ x3, (p2 x1 x2 x3) ∧ (p3 x3))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, (p2 x4 x5 x6)))) := by grind

theorem r26ca37897ba115313d917f084c0d3ea8e7aa59139ecf70dd8f1e4e95063bd723 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2) ∧ (p3 x1 x2)) → (∀ x3, (p3 x1 x3) → (p2 x3))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r26e2b72cd667b51abb1d5a9d961fa68616d4105f6af235ad50dbd0e076d7ee86 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, ((p1 x1 x3) ∧ (x3 = x2))) → (∃ x4, ((p1 x2 x4) ∧ (x4 = x1)))))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ (p1 x6 x5)) := by simp <;> grind

theorem r27798b79607515f26da1d11585691843b348a7c0c161ee9a06e9d6236e186542 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((p2 x1 x3) ∧ (p2 x2 x3)) → (x1 = x2)))))) ∧ (∀ x4, (((p0 x4)) → (∃ x5, (p2 x4 x5)))) ∧ (∀ x6, (((p1 x6)) → (∃ x7, (p0 x7) ∧ (p2 x7 x6))))) ↔
    ((∀ x8 x9, (p2 x8 x9) → (p0 x8) ∧ (p1 x9)) ∧ (∀ x9, (p1 x9) → (∃ x10, ((p0 x10) ∧ (p2 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p2 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p1 x12) ∧ (p2 x8 x12))))) := by grind

theorem r27a9339672a5d1f36d342a232e7a53551c9a01b3914325f37ebc416cd062e718 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p0 x4) → ((Walk (fun x2 x3 => ((p1 x2 x3) ∨ (p1 x3 x2))) x1 x4) ∨ (x4 = x1))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => ((p1 x6 x7) ∨ (p1 x7 x6))) x5 x8)))) := by grind [→ endpoints]

theorem r27deb162c4fc677037587e2be9fe9896749751ffb005dfdfedaf757ceced1490 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((∃ x4, (p3 x3 x1 x4)) → (p4 x1)))) ↔
    (∀ x5, (∃ x6, (∃ x7, (p2 x7) ∧ (p3 x7 x5 x6)) ∧ (p1 x6)) → (p4 x5)) := by grind

theorem r27ec0cee3ab5de8c423fc5837d0bc26b7a31d14095dafc0a780f97bce0961030 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (∀ x3, (((p1 x3)) → ((p2 x3 x1) → (x2 = x3))))))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4) ∧ (∀ x6, (p2 x6 x4) → x6 = x5)))) := by grind

theorem r27fade3af2901881156c3629f5ead3ef15809f0dc9daff325f0b9da8fec30b53 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((∃ x3, (p1 x3) ∧ (p2 x3 x2)) ∧ (x2 = x1))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by simp <;> grind

theorem r28b2d9eb5d03b947c759c36b685baade08c07ec94ee39a6abbe538acce0cd315 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (¬ (∃ x3, ((p1 x1 x3) ∧ (p1 x3 x2)))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r291d47337ee320b44941d86f5740f73ed42f3ff8c4381583ea3f99b8ab590851 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p5 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p5 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p4 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (p2 x3 x1) ∧ (p3 x2 x3)))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p0 x5)) → (∃ x6, ((p3 x4 x6) ∧ (p2 x6 x5))))) := by grind

theorem r292e9a00e37e48c67d7f5636d240b75f8bbfcda7d7361ff86a06fba12b4a53c0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p2 x y → p3 x) (_h6 : ∀ x y, p2 x y → p5 y) (_h7 : ∀ x, p3 x → ∃ y, p2 x y) (_h8 : ∀ x y z, p2 x y → p2 x z → y = z) (_h9 : ∀ x, p3 x → ¬ p4 x) (_h10 : ∀ x, p3 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∃ x3, (p2 x3 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p2 x5 x6) ∧ (p1 x4 x6)) ∧ (p3 x5))))) := by grind

theorem r29667df60068b15c9877e7d7bd5de2be837b48abd51cbe0ee522c21a6707f21c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p4 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p4 x → (p1 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (p3 x1)))))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p3 x4))) → (p3 x3)))) := by grind

theorem r29a774b44ab6cd7f0e26e6810658b474b68f03840aea14c46d97a05c898355f9 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2) ∧ (p2 x2)) → (p3 x1)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (p1 x4 x3))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p1 x8 x7) → (p3 x8))))) := by grind

theorem r29b78b2353162336ca89f6f9210f31a21df83f5f9b518d8f8dc46db0ec83cff1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p1 x) (_h6 : ∀ x y, p4 x y → p1 y) (_h7 : ∀ x y, p5 x y → p1 x) (_h8 : ∀ x y, p5 x y → p1 y) (_h9 : ∀ x, p1 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p1 x3)) ∧ ((p3 x3 x1) ∧ ((p4 x2 x3) ∨ (p5 x2 x3)))))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ ((p2 x4 x5) ∧ (p0 x5))) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))) := by grind

theorem r2a0ef9a01909d52b475df0a0568f8f4dd90abda3e16b14178c8750079a9aed3f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p0 x2)) ∧ ((∃ x3, (p0 x3) ∧ (p1 x3 x1)) ∧ (p1 x1 x2))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r2a401af75a4073a7a188a1865d6089565705f3d56000119347a627c5339794b0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p5 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p3 x → (p5 x)) (_h4 : ∀ x y, p4 x y → p5 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x1 x3 x2)) → (∃ x4, (((p3 x4)) ∧ (p4 x4 x1)))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p2 x5 x6 x7)) → (∃ x8, ((p3 x8) ∧ (p4 x8 x5)))))) := by simp <;> grind

theorem r2a434448a2f2ae72138d0d8e0532f67f7c4d7235498eb6d7077a1696167b8515 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (∀ x3, (((p2 x3)) → ((p3 x1 x3) → (¬ (∃ x4, ((x4 = x2) ∧ (p3 x1 x4))))))))))) ↔
    (∀ x5, (((∃ x6, (p3 x5 x6) ∧ (p2 x6))) → (∀ x7, (p3 x5 x7) → (p2 x7)))) := by grind

theorem r2a4ca716d1fe35966ac96802222b0f3fcb91460a8d5571d5ed344cc1bf6400a3 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p4 y) (_h2 : ∀ x, p1 x → (p4 x)) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x, p1 x → ¬ p2 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (∃ x3, (p0 x1 x3) ∧ (p2 x3))) ↔ False) ↔
    (∀ x4, (((p3 x4)) → ((¬ (∃ x5, ((p0 x4 x5) ∧ (p1 x5)))) ∨ (¬ (∃ x6, ((p0 x4 x6) ∧ (p2 x6))))))) := by grind

theorem r2a54c0b2772cd77f4056ffa2435fea42ab2a503b50ef9197577fb2e237caeaa6 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∃ x1 : Nat, x1 ≤ 0 ∧ (¬ (∃ x2, ((p0 x1 x2) ∨ (p1 x1 x2))))) ↔
    (¬ (∃ x3, ((p0 0 x3) ∨ (p1 0 x3)))) := by grind

theorem r2a67a1f51f71388c5b42532ee9b4a91c213bb84dc9eae8474c618cdf07950d8b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p3 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∀ x, p2 x → (p3 x)) :
    (∀ x1 x2, (p0 x1 x2) → ((p1 x1) ∧ ((p0 x1 x2) ∧ (p2 x2)))) ↔
    (∀ x3 x4, (p0 x3 x4) → ((p1 x3) ∧ (p2 x4))) := by grind

theorem r2a9b7142c860fe5763c1bee0f155c3802c176f243034da5c1a0fcfd599327dfa {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p1 x3 x1) ∧ (p1 x4 x1)) → ((¬ (x3 = x4)) → ((p1 x3 x2) → (¬ (p2 x4 x2)))))) ↔
    (∀ x5, (((p3 x5)) → (¬ (∃ x6, (((∃ x7, (p1 x5 x7) ∧ (p1 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p1 x5 x8) ∧ (p2 x6 x8))))))) := by grind

theorem r2ad0a58226de89e4b9372195c1572c97761dd8f1c32c90bd1620d4ec390e7340 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((∀ x4 x5, (((x4 = x1) ∧ (x5 = x2)) ∨ ((x4 = x1) ∧ (x5 = x3))) → (p1 x4 x5)) → (x2 = x3)))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p0 x7)) ∧ (∀ x6, (p0 x6) → (∀ x8, ((p0 x8) ∧ (p1 x6 x8)) → (∀ x9, ((p0 x9) ∧ (p1 x6 x9)) → x9 = x8)))) := by constructor <;> intro h <;> grind

theorem r2ad65ed44212df1814b2c27fed307a11b08c910e68c7eb1ebf96c279de46b17e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (p0 x2) ∧ (p1 x1 x2)) → (¬ (x1 = x2))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r2ae75f86eff47fb76ca1a423b39c87b297d3e15d20058791b9f0acf8f13d0f1d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (¬ (∃ x1, ((∃ x2, (∃ x3, ((p0 x3) ∧ (p1 x3)) ∧ (p2 x3 x2)) ∧ (p3 x2 x1)) ∧ (p4 x1)))) ↔
    (∀ x4, ((((p1 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r2b180b1aa28d4d3abc3d9692068b74d607ac5a9690a6980d10073d15d5263e53 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (∃ x2, (p2 x1 x2))))) ∧ (∀ x3, (((p0 x3)) → ((p3 x3) → (¬ (∃ x4, (p2 x3 x4))))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p3 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r2b1f3697396b0a2272f1390a4b214ead8cc64a1065b1596a54ce4037927d6ce8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (¬ (p2 x1))) ∨ (¬ (p3 x1 x2))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p1 x4))) := by grind

theorem r2ba081c49587f6e596161741344dac3614311c3adbf6bac96272d057e2d21c14 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∀ x3, ((p1 x1 x3) ∧ (p1 x2 x3)) → (∀ x4, ((p1 x1 x4) ∧ (p1 x2 x4)) → x4 = x3)) ∨ (x1 = x2)))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p1 x5 x6) ∧ (p1 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p1 x8 x6) ∧ (p1 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem r2c2beafd1dc1c0fcd1c54fcc780f9f8043ff3d2f1dc0daffb0eb245c6626d03d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    ((∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) → (p2 x1)) ∧ (∀ x3, (∃ x4, (p0 x4) ∧ (p1 x3 x4)) → (p3 x3))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p3 x5) ∧ (p2 x6))) := by grind

theorem r2c50834b8ec894eb079289cecc3db7d95d84931ff88f3d3486726da3090b39cb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p1 x y) (_h4 : ∀ x y z, p1 x y → p1 x z → y = z) (_h5 : ∀ x y, p3 x y → p2 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p2 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p2 x → ¬ p4 x) (_h10 : ∀ x, p2 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((p1 x1 x2) ∧ (∃ x3, (p2 x3) ∧ (p3 x3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p1 x4 x6)) ∧ (p2 x5))))) := by grind

end Certified
