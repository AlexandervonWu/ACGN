import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r6dfd897c1ca649fa43f294ffe2350964632abc7874317aab5071d699fedc2488 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((p1 0 x1) → (∃ x2 : Nat, x2 ≤ 0 ∧ ((p0 x2 x1) ∧ ¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem r6e246020476b7add491e9549f94442dc80bf90262bb13bf88be42cac566c070b {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (∃ x3 : Nat, x3 ≤ x1 ∧ (¬ (∃ x4, ((x4 = x2) ∧ (p1 x3 x4)))) ∧ (∀ x5 : Nat, x3 < x5 ∧ x5 ≤ x1 → (p0 x5 x2)))))) ↔
    (∀ x6 : Nat, 0 ≤ x6 → (∀ x7, (((p0 x6 x7)) → (¬ (∀ x8 : Nat, x8 ≤ x6 → (p1 x8 x7) ∨ (∃ x9 : Nat, x8 < x9 ∧ x9 ≤ x6 ∧ (¬ (p0 x9 x7)))))))) := by simp <;> grind

theorem r6ec13ae611317be2339c3353f7aae360bcc5e76a3808dd8b7b35cdd132f3815a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2 x1)) → (¬ (p2 x2 x1)))) ↔
    (∀ x3, (((p3 x3)) → (¬ (∃ x4, ((p1 x3 x4) ∧ (p2 x3 x4)))))) := by grind

theorem r6ee3757b877b7305101d3ab7d210ea46cbb0b931881781810e96c9f57e7a5b93 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (p1 x2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r6ef877b054c24c694e5d398658d236c698d209bcf98ad58a92716b693ea40a4f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p3 y) (_h4 : ∀ x y, p5 x y → p3 x) (_h5 : ∀ x y, p5 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p3 x3)) ∧ ((p4 x2 x3) ∧ (p5 x3 x1))))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r6f8c2c7a5c645a613361d630cbdf458c4b5ce1f886654fb54876c3b95fbf3db8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p4 x y → p3 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x y, p5 x y → p0 x) (_h5 : ∀ x y, p5 x y → p3 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p3 x3)) ∧ ((p4 x3 x2) ∧ (p5 x1 x3))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r6fbe29eb9b8e5a577b2175f62777261944f49b78dafb5b59e6cbc5a31c540185 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p4 x → (p0 x ∨ p6 x)) (_h8 : ∀ x, p6 x → (p4 x)) (_h9 : ∀ x, p0 x → ¬ p6 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x4, (∃ x5, (p1 x1 x5) ∧ (p2 x5 x4)) → (∃ x6, (Walk (fun x2 x3 => (p3 x2 x3)) x4 x6) ∧ (p2 x1 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x7 x8)) → (∀ x11, (p2 x8 x11) → (∃ x12, (Walk (fun x9 x10 => (p3 x9 x10)) x11 x12) ∧ (p2 x7 x12))))) := by simp <;> grind [→ endpoints]

theorem r6fe99a85075a9296e840341c9b80e5a8e30f47eba672a2bebf410084a91d0e8d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, (((p3 x4)) → ((p2 x4 x3) → (p1 x4))))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r6ff57d7aac607e422ed41b3065de1f08d2d6f4bc914f292272a941d3240a5b0d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((p2 x3 x1) ∧ (p2 x4 x1)) → (x3 = x4))))))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5) ∧ (∀ x7, (p2 x7 x5) → x7 = x6)))) := by grind

theorem r704ba5226a12e5abbe62465183af83aa7ac42c7a7259b8f38dc7b5a00cf6562b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x1 x2)) → (((p2 x2) ∧ (p2 x1)) ∨ (¬ (p2 x1))))))) ↔
    (∀ x3, (((p0 x3)) → ((p2 x3) → (∀ x4, (p1 x3 x4) → (p2 x4))))) := by grind

theorem r707bbb3ef1066fb672d40c7dfefbf8939b196487958f977c3a86f20d557e15ce {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p6 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p7 y) (_h6 : ∀ x, p5 x → (p7 x)) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p6 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1) ∧ (p3 x1 x2)) → (¬ (∃ x3, ((p4 x2 x3) ∧ (p5 x3))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p4 x6 x5)) ∧ (p5 x5)))))) := by grind

theorem r70a63668f6f220047131ed20f1cb7373de3bb75c2da95872d67f6e88b8c60fff {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (∃ x3, ((p2 x3 x1) ∧ (p2 x3 x2)))))))) ↔
    (∀ x4, (((p3 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p2 x4 x6) ∧ (p1 x6))))))) := by grind

theorem r710e0b4a677ced46fd9488e513d34b3a22b3fed9081bcbf9f8ffd237120ae2b1 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p1 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p0 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∀ x3, (p3 x2 x3) → ((p4 x3) ∨ (x3 = x1)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) → ((p4 x5) ∨ (x5 = x4))))) := by grind

theorem r71613f8e17b18be1facf22a8dc06e33382be4e13b248804bf97afb4d10f0888c {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p2 y) (_h2 : ∀ x y z, p1 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (p0 x1) → (∃ x2, (∃ x3, (p1 x1 x2 x3) ∧ (p0 x3)) ∧ (p2 x2))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5 x6, (p1 x4 x5 x6)))) := by grind

theorem r718a0729fb17629c82f0c5fd5feb583efd3a1f2ae1aca623d470323a989a1897 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ (x1 = x2)) ∧ (¬ (p2 x1 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r71ea94b059c93354fcd2486dc2bc216469752179565e36667ca39fd74c037e9a {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1 x2, (p0 x2 x1) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x1, (p1 x1) → (∃ x3, ((p2 x3) ∧ (p0 x3 x1)) ∧ (∀ x4, ((p2 x4) ∧ (p0 x4 x1)) → x4 = x3)))) ↔
    (∀ x5, (((p1 x5)) → (∃ x6, (p0 x6 x5) ∧ (∀ x7, (p0 x7 x5) → x7 = x6)))) := by grind

theorem r7230cbd238128465dc818c6f8cd1b81b45a781c781d43fcc1fc25b716495428d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (p0 x1) ↔ ((p1 x1) ∨ (p2 x1))) ∧ (∀ x2, (((p0 x2)) → ((p1 x2) ∨ (p2 x2))))) ↔
    (∀ x3, (p0 x3) → ((p1 x3) ∨ (p2 x3))) := by grind

theorem r7246b060a80eb51199cf5d3306e89debe9d4eb255aeb1fa5ade32e3212248802 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1) ∧ (p2 x2)) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x3, ((p2 x3) ∧ (p1 x3)))) := by grind

theorem r7247d4d9a23e1d670cf090bd34986c1d9861bbfdd0d21015e3cc04bf5b746198 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((∃ x3, (((p0 x3)) ∧ (p1 x3 x1))) ∧ (∃ x4, (((p0 x4)) ∧ (p1 x4 x2)))) → (¬ (p1 x1 x2))))) ↔
    (¬ (∃ x5 x6, (∃ x7, (p1 x5 x7) ∧ (p1 x7 x6)))) := by grind

theorem r72fc191ac37529a9cc272b0efe85d0c7db3a6e94a0a19757ab0fda6da522382c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p4 x y z → p2 x) (_h2 : ∀ x y z, p4 x y z → p0 y) (_h3 : ∀ x y z, p4 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2 x3, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2) ∧ (p3 x3)) → (¬ (p4 x2 x1 x3)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p2 x6) ∧ (p4 x6 x4 x5)) ∧ (p3 x5)) → (p1 x4)) := by grind

theorem r735f3c2c9a6ffc4cfe2bc33940ee8efd09d76248910e42879f0c202c65f5daa3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (¬ (∃ x6 x7, ((Walk (fun x4 x5 => (p1 x4 x5)) x6 x7) ∧ (x6 = x7)))) ∧ (∀ x10 x11, ((x10 = x11) ∧ ¬ (Walk (fun x8 x9 => (p1 x8 x9)) x10 x11)) ↔ (x10 = x11))) ↔
    (∀ x12, (((p0 x12)) → (¬ (Walk (fun x13 x14 => (p1 x13 x14)) x12 x12)))) := by grind [→ endpoints]

theorem r736b199907184c1eae1c5f20cbaabf15c85a7a2f43c9b17232d566a4b194b124 {U : Type} (p0 : U → U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p4 y) (_h2 : ∀ x y, p1 x y → p4 x) (_h3 : ∀ x y, p1 x y → p5 y) (_h4 : ∀ x, p4 x → ∃ y, p1 x y) (_h5 : ∀ x y z, p1 x y → p1 x z → y = z) (_h6 : ∀ x, p2 x → (p5 x)) (_h7 : ∀ x, p3 x → (p5 x)) (_h8 : ∀ x, p5 x → (p2 x ∨ p3 x)) (_h9 : ∀ x, p2 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (∃ x3, (p0 x1 x3) ∧ (p1 x3 x2)) → ((x1 = x2) ∨ ((p2 x1) ∧ (p3 x2)))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, (∃ x6, (p0 x4 x6) ∧ (p1 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem r7387394f0c0e39fdc6d2826b6da1edda74e82bbcd7c0d7b890bd4c648a980615 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p6 y) (_h2 : ∀ x, p2 x → (p6 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p6 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x1 x2) ∧ (p2 x2))) → (∃ x3, ((((p3 x1 x3) ∨ (p4 x1 x3))) ∧ (p5 x3 x2))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p1 x4 x5) ∧ (p2 x5))) → (∃ x6, ((p3 x4 x6) ∨ (p4 x4 x6)) ∧ (p5 x6 x5)))) := by grind

theorem r73a551553c32919397cc9b8fa93576337984f93d3e29684fc1b8519d2295bf02 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p4 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x y, p3 x y → p4 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3, (p2 x1 x3 x2) → (p3 x3 x1)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p2 x4 x5 x6) ∧ (p1 x6)) → (p3 x5 x4)))) := by grind

theorem r73b4ebad5292cfc5132c8a477f098edc924bb68615a648ec55ad02ced0003909 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (p1 x1 x3) ∧ (p1 x2 x3))) → (x1 = x2)) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p0 x5) ∧ (p1 x5 x4)) → (∀ x6, ((p0 x6) ∧ (p1 x6 x4)) → x6 = x5)))) := by grind

theorem r73b7c3a60c55c3b8449d6f8913413b3e6a30dadb5afe869c8070c2b3d179a78c {U : Type} (p0 : U → Prop) (p1 : Nat → U → U → Prop) (p2 : U → Prop) (_h0 : ∀ t : Nat, ∀ x y, p1 t x y → p0 x) (_h1 : ∀ t : Nat, ∀ x y, p1 t x y → p2 y) (_h2 : ∀ t : Nat, ∀ x y z, p1 t x y → p1 t x z → y = z) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p0 x3) ∧ (x2 ≠ x3)) → ((∃ x4, ((p1 x1 x2 x4) ∨ (p1 x1 x3 x4))) → (¬ (∀ x5, (p1 x1 x2 x5) ↔ (p1 x1 x3 x5))))))) ↔
    (∀ x6 : Nat, 0 ≤ x6 → (∀ x7, (((p2 x7)) → (∀ x8, (p1 x6 x8 x7) → (∀ x9, (p1 x6 x9 x7) → x9 = x8))))) := by simp <;> grind

theorem r73cf045c4a12336f267cb3c060f48c378b3dd76af321ca8e20cb6779f41ad90d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∃ x1, ((p0 x1) ∧ (∃ x2, (p1 x1 x2) ∧ (p2 x2)))) ↔
    (∃ x3, (∃ x4, (p0 x4) ∧ (p1 x4 x3))) := by grind

theorem r73e38046500faf9d58b3c988e1d33895d6927c9ddafb8424c2587c9a4c50cc99 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) ∧ (p3 x1)) → (∀ x3, ((p2 x2 x3) ∧ ¬ (p3 x3)) ↔ False)))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r73e56570f31c959e177d2033f2d19e9062d99cc2007a218c2a5177175de51a48 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)) ∧ (¬ (Walk (fun x4 x5 => (p1 x4 x5)) x1 x1))))) ↔
    (¬ (∃ x6, (((p0 x6)) ∧ (Walk (fun x7 x8 => (p1 x7 x8)) x6 x6)))) := by grind [→ endpoints]

theorem r74433831bc88422757cf80c2b3db4142d28c54ed0c97c2b9fac6a48ed1401e3a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (((p0 x1) ∧ ¬ (p1 x1)) → (¬ (∃ x2, (p2 x1 x2)))))) ↔
    (∀ x3 x4, (p2 x3 x4) → ((p1 x3) ∧ (p3 x4))) := by grind

theorem r75005a8ee34c1091754269af5cc816c877f8b3123c32917d4eb2ba1cd988c72d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p1 x3)) → (((p2 x2) ∧ (p2 x3) ∧ (p3 x2 x1) ∧ (p3 x3 x1)) → (x2 = x3)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x5) ∧ (p3 x5 x4)) → (∀ x6, ((p2 x6) ∧ (p3 x6 x4)) → x6 = x5)))) := by grind

theorem r7501857b9c45e648218b75d8339767d9f821216712455fd64e752bbf9183397e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1) ∧ (p2 x2)) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x3, ((p1 x3) ∧ (p2 x3)))) := by grind

theorem r753fbbfebc0388b7e750306d5dd4c861b26e2a55e17d2ff6440efe961b99eeba {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (p2 x2 x3) ∧ (p3 x3 x1)))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p0 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r7562d7993046622cb41ba69dbf6c455fd22d129996707db4c41ed1fbdde83457 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, ((p1 x2 x3) ∧ (x2 = x3)))))) ↔
    (∀ x4, (((p0 x4)) → (¬ (p1 x4 x4)))) := by grind

theorem r759bff2d6284a6d4180c9a7cdb8b8f35d1d0cb964bd789ffe0f3fff15052ee42 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ (p2 x1 x2))) → (∀ x3, ((((p3 x3) ∧ ¬ (p1 x3))) → (¬ (p2 x1 x3))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem r759c089408eb260e9787608775333845c33abbdf37c3d6abe19b3246049b5b90 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p3 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x1) ∧ (p3 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p3 x4))) := by grind

theorem r7616ffce42fc87b63d09e08e83bbe12be0e3274e0e2258caef7cad596070d939 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → U → Prop) (p6 : U → U → Prop) (p7 : U → U → Prop) (p8 : U → Prop) (_h0 : ∃ x, p3 x) (_h1 : ∀ x y, p3 x → p3 y → x = y) (_h2 : ∀ x y z, p4 x y z → p3 x) (_h3 : ∀ x y z, p4 x y z → p2 y) (_h4 : ∀ x y z, p4 x y z → p2 z) (_h5 : ∀ x y z, p5 x y z → p0 x) (_h6 : ∀ x y z, p5 x y z → p1 y) (_h7 : ∀ x y z, p5 x y z → p2 z) (_h8 : ∀ x y, p6 x y → p0 x) (_h9 : ∀ x y, p6 x y → p8 y) (_h10 : ∀ x y, p7 x y → p1 x) (_h11 : ∀ x y, p7 x y → p8 y) (_h12 : ∀ x, p0 x → ¬ p1 x) (_h13 : ∀ x, p0 x → ¬ p2 x) (_h14 : ∀ x, p0 x → ¬ p3 x) (_h15 : ∀ x, p0 x → ¬ p8 x) (_h16 : ∀ x, p1 x → ¬ p2 x) (_h17 : ∀ x, p1 x → ¬ p3 x) (_h18 : ∀ x, p1 x → ¬ p8 x) (_h19 : ∀ x, p2 x → ¬ p3 x) (_h20 : ∀ x, p2 x → ¬ p8 x) (_h21 : ∀ x, p3 x → ¬ p8 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∀ x3 x4 x5, ((x3 = x1) ∧ ((x4 = x2) ∧ ((p2 x5) ∧ ¬ (∃ x6, (∃ x7, (p3 x7) ∧ (p4 x7 x5 x6)) ∧ (p2 x6))))) → (p5 x3 x4 x5)) → (∃ x8, (p6 x1 x8) ∧ (p7 x2 x8))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ (p1 x10)) → ((∀ x11, ((p2 x11) ∧ ¬ (∃ x12, (∃ x13, (p3 x13) ∧ (p4 x13 x11 x12)) ∧ (p2 x12))) → (p5 x9 x10 x11)) → (∃ x14, ((p7 x10 x14) ∧ (p6 x9 x14)))))) := by grind

theorem r76704cbdd22030ac7d9bed58016a588eaaa3ea47466adfe35c451ed97c8ed0b5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y z, p2 x y z → p5 x) (_h4 : ∀ x y z, p2 x y z → p4 y) (_h5 : ∀ x y z, p2 x y z → p3 z) (_h6 : ∀ x, p3 x → ¬ p4 x) (_h7 : ∀ x, p3 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (p0 x1) → (∃ x2, (∃ x3, (∃ x4, (p1 x1 x4) ∧ (p2 x4 x2 x3)) ∧ (p3 x3)) ∧ (p4 x2))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p1 x5 x8) ∧ (p2 x8 x6 x7))))) := by grind

theorem r77032e59cfc723c224c5de085aa670ddf6fb241b228025988c126208074556e5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((p2 x1 x3) ∧ (p2 x2 x3) ∧ (p2 x1 x4) ∧ (¬ (x3 = x4)) ∧ (¬ (x1 = x2))) → (¬ (p2 x2 x4))))))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p2 x5 x6) ∧ (p2 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p2 x8 x6) ∧ (p2 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem r7752dc655725f3214b82dda05f6bddd10a3552f1e005472fdaf3e5bd95958e0c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p2 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → (¬ ((p3 x3 x1) ∧ (p3 x3 x2))))) ↔
    (∀ x4, (((p2 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p0 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p1 x6))))))) := by grind

theorem r77653e29929e5b811a7570120aea9bbbb0c2d81faa6bb0b22951489b34a06f8f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p0 x3)) ∧ ((p2 x1 x2) → ((p3 x3 x2) ∧ ((p4 x1 x3) ∨ (p5 x1 x3)))))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p2 x4 x5) ∧ (p1 x5))) → (∃ x6, ((p4 x4 x6) ∨ (p5 x4 x6)) ∧ (p3 x6 x5)))) := by grind

theorem r778b8e44a1b8eca1a3cab54c2d5bdfe612dfc16bde41e35399f16dfe5c269133 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x, p3 x → (p0 x)) (_h2 : ∀ x y, p4 x y → p1 x) (_h3 : ∀ x y, p4 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((p2 x1) ∧ (p3 x2) ∧ (p4 x3 x1) ∧ (p4 x4 x2)) → (¬ (x3 = x4))))))) ↔
    (∀ x5, (((p1 x5)) → ((¬ (∃ x6, ((p4 x5 x6) ∧ (p3 x6)))) ∨ (¬ (∃ x7, ((p4 x5 x7) ∧ (p2 x7))))))) := by grind

theorem r7803c10c01b9cf993a354729b2091380099acf473786ccb6b00cb2c3c1c3c4fb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, ((∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)) ∧ (p4 x2))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p1 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r78ec28d4bc7e1de63bf149167de585c1e1881d49100f0e055d8a1e875bb4388f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, ((p0 x1) ∧ (p1 x1 x2)) ↔ (p1 x1 x2)) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p0 x3) ∧ (p2 x4))) := by grind

theorem r78fcfc06747b0fde1709dd7ade4c202eb9f31799b1e904f25d5cb57a28a052ff {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p3 x y → p5 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p2 x → ∃ y, p4 x y) (_h6 : ∀ x y z, p4 x y → p4 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x2 x3) ∧ (∀ x4, (p4 x3 x4) → (x4 = x1))))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p3 x5 x7) ∧ (p4 x7 x6))))) := by grind

theorem r78fe85b0bf2912509705f80b1f08b764954fdf1a54dadbf161841fbd6b83367b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2)))) ∧ (¬ (∃ x3, (∃ x4, (p1 x4) ∧ (p2 x4 x3))))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) ↔ (¬ (∃ x6, (p2 x5 x6)))))) := by grind

theorem r7932329710e1964495f5a920622aafdcf07244b743439512d6e7814eeed86558 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ (p2 x1 x2))) → (∀ x3, ((p2 x1 x3) ∧ ¬ (p1 x3)) ↔ False)))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem r7961feed82044f2d300d8a590057d981a69287233a77c6b271fafeb90cca8ffa {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, ((∃ x2, (p0 x2) ∧ (p1 x2 x1)) ∧ (p2 x1)) ↔ False) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem r796c4f49c5ab826e701530cab28b14448bffaa19646a82d17f565ba06dee7688 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (p1 x1)))))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p2 x3 x4) ∧ (p1 x4))) → (p1 x3)))) := by grind

theorem r7a55807574a8657d30a7cd6beccf67874116f6bc5e9245f72f140adff0b37577 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p0 x4) → ((Walk (fun x2 x3 => (p1 x2 x3)) x1 x4) ∨ (x1 = x4))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => (p1 x6 x7)) x5 x8)))) := by grind [→ endpoints]

theorem r7b03bdc75ce38eff0bbc58a5026d01dfdc36df90bd137b915b9851ce0d0c22fb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p0 x1) → (¬ (∃ x3, (((p2 x2 x3)) ∧ (p3 x3))))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem r7b2d54a6f58ff199bed4e39d2a414f2f65d4af8133b08e3852e9a5d357138475 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) → (p2 x1)) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p3 x4)) ∧ (p0 x4 x3)))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p0 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p0 x8 x7) → (p2 x8))))) := by grind

theorem r7b8b29c7a3e30b2a50f24caa8b5175d46da9da2259a5862dc3f13b32a80847b0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p3 x → (p2 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((p1 x2 x1) ∧ (p2 x2))))) ∧ (∀ x3, (((p0 x3)) → ((∃ x4, ((p1 x4 x3) ∧ (p2 x4))) → (∀ x5, ((p1 x5 x3) ∧ (p2 x5)) → (p3 x5)))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p1 x9 x8) → (p3 x9))))) := by grind

theorem r7baa076c9782352ad3b202b0f4613b60eece8e1557c2688c31d96fc278692b81 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p0 x4) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by simp <;> grind

theorem r7bd14b12f5dc0ba0c893e561e2ba5ca46ff651d5979887b96756a29f8a2300c8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((p1 x1 x2) → ((¬ (x1 = x2)) ∧ (¬ (p1 x2 x3)))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r7c778c7f343642d1a45123d21fefb9f5acc4d502850809eeca642db8038b75ad {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ ((p2 x1 x2) ∨ (x2 = x1))) ∧ (¬ (x2 = x1)) ∧ (∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r7d01c7f63147430eeabbda7d7191e74a84b040f266a3e2caf4a50f1c7f0ceb27 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p1 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p1 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)))) ↔
    (∀ x4 x5, (((p0 x4) ∧ (p1 x5)) → (∃ x6, ((p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r7d9385bbd401c5cf019417aab33b3161355f63088c7a4ce9709eb4b83933ba6b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p4 x y → p3 x) (_h3 : ∀ x y, p4 x y → p1 y) (_h4 : ∀ x y, p5 x y → p0 x) (_h5 : ∀ x y, p5 x y → p3 y) (_h6 : ∀ x, p0 x → ¬ p1 x) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p3 x3)) ∧ ((p4 x3 x2) ∧ (p5 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r7da7cb43cf2d8b5fb81c9c0e70a10066e937a3512d681fa96607d750249dfb5e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, ((p1 x1 x3) ∧ (x3 = x2))) → (¬ (∃ x4, ((p1 x2 x4) ∧ (x4 = x1))))))) ↔
    (¬ (∃ x5 x6, ((p1 x5 x6) ∧ (p1 x6 x5)))) := by simp <;> grind

theorem r7ddc0efbe325da1ea959b602afc7111f1480cc6511bd052077a00452d83815e5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (¬ (¬ (∃ x2, (p1 x2 x1)))))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem r7e7c215537e1b21232cf4cf2f0bf3e12286b769f3f00d62600fb9379b3b7e26f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p2 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ ((p2 x3) ∧ ¬ (p1 x3))) → ((p3 x1 x2) → (¬ (p3 x1 x3))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p1 x5))) → (∀ x6, (p3 x4 x6) → (p1 x6)))) := by grind

theorem r7e90c1d5deb76204261a7c84bef5c500f3f5d2b80118a3765022403237331018 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p2 x)) (_h5 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (¬ (∃ x4, (p1 x3 x4))))) ∧ (¬ (∃ x5, (∃ x6, (p2 x6) ∧ (p1 x6 x5))))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8)))) ∧ (∀ x9, (((p2 x9)) → (¬ (∃ x10, (p1 x9 x10)))))) := by grind

theorem r7e9713b6e9a2ffb28228cfe69cc45c065859bc25e61d5ee450e08b6d2fca548e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x1 x2)))) ∧ (∀ x3, (((p3 x3)) → (¬ (∃ x4, (p1 x4) ∧ (p2 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p3 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r7e9ca9aacbe5410e37a85f379a24ce4cf522d03d521e47b59908a9d427d9ef96 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x, p1 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p0 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p0 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x3, (p2 x2 x3) → (p3 x1 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p2 x5 x6) ∧ (p3 x4 x6)) ∧ (p1 x5))))) := by grind

theorem r7f54a5e5adb148573f6052888d350a2d3b913650a81d7af316083e8bb965a24a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (p1 x2 x1)))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, (p1 x3 x4) → (p1 x4 x3))))) ↔
    (∀ x5 x6, (p1 x5 x6) ↔ (p1 x6 x5)) := by grind

theorem r7f8c7347c127cdc5f004ec47bbf751fd22c8af82ffd7313d0e1b6466026f35d0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (∃ x2, (p2 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (¬ (∃ x4, (p2 x3 x4)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p1 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r7f8e0ce04f8b2709db742c8416cce2858acd37274e9787cc6d5cfd129371b577 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1)) ∧ (∀ x3, (((p1 x3)) ∧ (p2 x3 x1)) → x3 = x2))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x5 x4) ∧ (∀ x6, (p2 x6 x4) → x6 = x5)))) := by grind

theorem r7fe4eebef45af33bd1e2d6e4e1ee5c52e43e6e1405e9f6cbe250b1922ccc9609 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1 x2, ((x1 = x2) ∧ ((p0 x1) ∧ (p1 x2))) → (∃ x3, (p2 x1 x3) ∧ (p2 x2 x3))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x4 x5)))) := by grind

theorem r8013c8e55ef84080a0bf37e639b22ccd5207897d48d96a5951ab60164ad3b505 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ (∃ x3 : Nat, x1 ≤ x3 ∧ (p1 x3 x2))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (p1 x4 x5))) := by grind

theorem r801d9c0b1c29f75951eb682936212b1dffe6ab618797bfdb570a865c70ff2c42 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((Walk (fun x3 x4 => (p1 x3 x4)) x2 x1) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem r802243829d216ee3fc2a89f8e7012b116ba766cb59b5dad8c7faa66bc5fb333e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p6 x)) (_h1 : ∀ x, p2 x → (p6 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p4 x → (p7 x)) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p7 y) (_h7 : ∀ x, p6 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p6 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p1 x → ¬ p6 x) (_h11 : ∀ x, p1 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1) ∧ (p3 x1 x2)) → (¬ (∃ x3, (((p4 x3)) ∧ (p5 x2 x3))))))) ↔
    (∀ x4, ((((p0 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p5 x6 x5)) ∧ (p4 x5)))))) := by grind

theorem r807575eba19e20e6164f35e1818a3abe1fcd2961277ab5302d39679d7d9f45e0 {U : Type} (p0 : U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 x)) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 0 x1))) → (∃ x2 : Nat, 0 ≤ x2 ∧ (p1 x2 x1)))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4 : Nat, 0 ≤ x4 ∧ (p1 x4 x3)))) := by grind

end Certified
