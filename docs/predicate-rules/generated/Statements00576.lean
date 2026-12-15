import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r80dba4a958f7ff604d4341a847a458a9e5624b4fae2ef4cc759ad3785c5e9b0f {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((¬ (p1 x1 x2)) → (p1 (x1 + 1) x2))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, ((p0 x3 x4) ∧ ¬ (p1 x3 x4)) → (p1 (x3 + 1) x4))) := by grind

theorem r80e8f480d5ce7609690324ce46e57746a16b1cfb50bd0e8b5a09bba5495b270c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) ↔ ((¬ (p2 x1 x2)) ∧ (¬ (x1 = x2)) ∧ (∃ x3, (((p0 x3)) ∧ ((p2 x1 x3) ∧ (p2 x3 x2)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) ↔ (((∃ x6, (p2 x4 x6) ∧ (p2 x6 x5)) ∧ ¬ (p2 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r8165c3b5ad000180f835661270313009f23710a05fa595a10a37ebdae32f49ea {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y z, p4 x y z → p3 x) (_h2 : ∀ x y z, p4 x y z → p1 y) (_h3 : ∀ x y z, p4 x y z → p2 z) (_h4 : ∀ x y, p5 x y → p1 x) (_h5 : ∀ x y, p5 x y → p3 y) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p3 x) (_h8 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3 x4, (((p1 x2) ∧ (p2 x3) ∧ (p3 x4)) ∧ ((p4 x4 x2 x3) ∧ (p5 x1 x4)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p5 x5 x8) ∧ (p4 x8 x6 x7))))) := by grind

theorem r81692787f9970ff9097f4fe47b108e179404078f5de9088556f4d3413f7a1e37 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p1 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → ((∃ x2, (p0 x1 x2)) → (∀ x3 : Nat, x1 ≤ x3 → (∀ x4, (p0 x3 x4) → (p0 (x3 + 1) x4))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, (p0 x5 x6) → (p0 (x5 + 1) x6))) := by simp only [Nat.zero_le, true_implies]; exact guardedTail _

theorem r816bdb30e86eeb3e54eb5504c1087da76dfd5bde676deb47d1203116335d9845 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) ∨ (p2 x1)))) ∧ (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2)))) ↔
    (∀ x3, (p0 x3) → ((p1 x3) ∨ (p2 x3))) := by grind

theorem r818ff5084074bb7d2db6416086d9755bdcf6e57e2c30e5a5540b9fd0460884e3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2 x1)) → (¬ (∃ x3, ((p1 x2 x3) ∧ (∃ x4, ((p1 x4 x1) ∧ ¬ (x4 = x2)) ∧ (p2 x4 x3))))))))) ↔
    (∀ x5, (((p3 x5)) → (¬ (∃ x6, (((∃ x7, (p1 x5 x7) ∧ (p1 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p1 x5 x8) ∧ (p2 x6 x8))))))) := by grind

theorem r8198e5acc85eb39b772fab8eb8b92207be6b025dfa8e10052db4e19cbeec9bba {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p2 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p2 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) (_h8 : ∀ x, p0 x → ¬ p2 x) (_h9 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) → ((p3 x3 x1 x2) → (∀ x4, (((p0 x4)) → ((p4 x4 x3) → (p5 x4 x1))))))) ↔
    (∀ x5 x6, (((p2 x5) ∧ (p0 x6)) → ((∃ x7, (p3 x5 x6 x7) ∧ (p1 x7)) → (∀ x8 x9, ((p4 x8 x5) ∧ (x9 = x6)) → (p5 x8 x9))))) := by grind

theorem r81fbdae8bc9d386aefaba735f0305d0116fdd93f7d13794680c800bb4e579623 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((p2 x1 x3) ∧ (p2 x2 x3)) → (x1 = x2)))))) ∧ (∀ x4, (((p1 x4)) → (∃ x5, (p0 x5) ∧ (p2 x5 x4))))) ↔
    (∀ x6, (((p1 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r82b22a8d160cb64d04bf07c84e500335e023d4e5fe25adbf642eef42c933d806 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x y, p3 x y → p0 x) (_h5 : ∀ x y, p3 x y → p5 y) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → (((∃ x3, (p2 x1 x3) ∧ (p3 x3 x2)) ∧ ¬ (p4 x2)) ∨ (p4 x2))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p4 x5)) → (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem r834f9ba97659b39813ab3a04f22cbcec4a682e2b96beb2b05b1377d6fe29fa4e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p1 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (x1 = x2)) ↔ (p2 x2 x1)))) ↔
    (∀ x3, (((p0 x3)) → (∀ x4, (p2 x4 x3) ↔ ((p1 x4) ∧ ¬ (x4 = x3))))) := by grind

theorem r838fc951311baf247b890c289dc3d14dfba57cb035508d4f0000b2d27d82c432 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((¬ (∃ x1, ((p0 x1) ∧ ¬ (∃ x2, (p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (∀ x4, (p2 x4 x3) → (∀ x5, (p2 x5 x3) → x5 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r83a27d66bfee5e5dfd6110f8454150fd1a168d98da690153662d87bbc942d619 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p1 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p1 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x3, (p2 x1 x3) → (p3 x2 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p2 x4 x6)) ∧ (p1 x5))))) := by grind

theorem r83de381af0b1608fa84805e374d0929d7d9201b82e79b0fa4ce05c8aab78d3ae {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x2) ∧ (p3 x1 x2)) → (∀ x3, (((p1 x3)) → ((p3 x1 x3) → (p2 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem r841030b93d7c2bce6c7d748f566dcac941084f23eec013a50e4359d60932349a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (Walk (fun x3 x4 => (p1 x3 x4)) x2 x1))) ↔
    (∀ x5, (((p0 x5)) → (∀ x8, (p0 x8) ↔ (x5 = x8 ∨ Walk (fun x6 x7 => (p1 x6 x7)) x5 x8)))) := by grind [→ endpoints]

theorem r842a04efe561fac7238b170b9550474451b8b1bb597f208ebcee9098634296d0 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, ((((p0 0 x1) ∧ (p1 0 x1))) → (∃ x2 : Nat, x2 ≤ 0 ∧ (¬ (p1 x2 x1))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem r84318e9b96dc81071b33f816f10ee8c0f311daf5257c452d421c5df4baf39055 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p4 x → (p1 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, (((p1 x2) ∧ (p1 x3)) ∧ ((p2 x1 x2) ∧ (p2 x1 x3) ∧ (p3 x2) ∧ (p4 x3) ∧ (¬ (x2 = x3)))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p3 x5)))) ∨ (¬ (∃ x6, ((p2 x4 x6) ∧ (p4 x6))))))) := by grind

theorem r8492cb514feb5a3817b569b70b4ef43dbd78719c29e76c9476e7918601ffc276 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (∀ x1 x2, (p0 x1 x2) ↔ ((p0 x1 x2) ∧ ¬ (x1 = x2))) ↔
    (∀ x3, (((p1 x3)) → (¬ (p0 x3 x3)))) := by grind

theorem r8530dbe3d295680b02a196f27da9c6184b7cd1659b222bb5bf4e0fb2d5b7a51b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((¬ (p1 x1 x1)) ∧ (¬ (p1 x1 x1))))) ∧ (∀ x2, (((p2 x2)) → ((¬ (p1 x2 x2)) ∧ (¬ (p1 x2 x2)))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r854332804f28ec87f8489660e6dca39374fbf9d23ed1acae2aba8b5313b945c0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1) ∨ (¬ (p3 x1 x2))))) ∧ (∀ x3, (((p1 x3)) → (∃ x4, (((p2 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p3 x8 x7) → (p2 x8))))) := by grind

theorem r85d0e97674356c8914e4ff32ac0ccc191ea9f476d5c65d3767a8a979584a433f {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p4 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x y, p3 x y → p4 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((∃ x3, (p1 x1 x2 x3) ∧ (p2 x3))) → (p3 x2 x1))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x5 x6) ∧ (p2 x6)) → (p3 x5 x4)))) := by grind

theorem r860600bafd3549668ba251d72c3371bfdd1455ae9e3f8444cced719f4d8f38aa {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    ((∀ x1 x2, (p0 x1 x2) → (p0 x2 x1)) ∧ (∀ x3 x4, (p0 x4 x3) → (p0 x3 x4))) ↔
    (∀ x5 x6, (p0 x5 x6) ↔ (p0 x6 x5)) := by grind

theorem r8610aa646bd9020b7714d2b2c9e0eeed28e8f50dffdcf2d2659f1fca9df14fa5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, ((p0 x1) ∧ (∃ x2, (p1 x1 x2) ∧ (p2 x2))) → (p3 x1)) ∧ (∀ x3, (((p2 x3)) → (∃ x4, ((p0 x4) ∧ (p1 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p1 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p1 x8 x7) → (p3 x8))))) := by simp <;> grind

theorem r861c361e5b68d57f2ed48999771c43ec431cdc358590afde8c87b4c0b084eaf6 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((¬ (∃ x1, ((((p0 x1) ∧ ¬ (p1 x1))) ∧ (∃ x2, (((p2 x2)) ∧ (p3 x1 x2)))))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p1 x4)) ∧ (p3 x4 x3)))))) ↔
    ((∀ x5, (((p2 x5)) → (∃ x6, (p3 x6 x5)))) ∧ (∀ x7, (((p2 x7)) → (∀ x8, (p3 x8 x7) → (p1 x8))))) := by grind

theorem r86632b93167280a88a2fe5fb4d3260966bdd493ba72d3a99448d2824f1d56f2b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (∀ x3, (p1 x2 x3) ↔ False)))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r86d3d237ea419a7935bcb871cb043a9e5fc8ba6f19d0f12013394d75719ff28e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1, (((p0 x1)) → ((¬ (∃ x2, (p0 x2) ∧ (p1 x2 x1))) → (p2 x1)))) ∧ (∀ x3, (((p2 x3)) → (¬ (∃ x4, (p0 x4) ∧ (p1 x4 x3)))))) ↔
    (∀ x5, (((p0 x5)) → ((p2 x5) ↔ (¬ (∃ x6, (p1 x6 x5)))))) := by grind

theorem r86d9364f933f4d5158e5119c0541f4850f3335fe8d220d80ceaa8f3c85c1dd67 {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p4 x) (_h1 : ∀ x y z, p1 x y z → p0 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p4 y) (_h5 : ∀ x, p0 x → ¬ p2 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p2 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (∃ x3, (p1 x2 x1 x3) ∧ (p2 x3)) → (p3 x1 x2)))) ↔
    (∀ x4, (((p4 x4)) → (∀ x5, (∃ x6, (p1 x4 x5 x6) ∧ (p2 x6)) → (p3 x5 x4)))) := by grind

theorem r874dddf1c459dcd88a1ef9dd43d69df9388212f8af8afc98a154f35fe335bbde {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((∃ x4, (p1 x1 x4) ∧ (p1 x4 x2)) → (p1 x1 x2)))) ↔
    (∀ x7 x8, (p1 x7 x8) ↔ (Walk (fun x5 x6 => (p1 x5 x6)) x7 x8)) := by rw [transitive_iff]; grind

theorem r876c1fa772967b57adf9e4bc4a3cf4705284cabc9878ccc59a42e73eed7e0844 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((∃ x2, ((x2 = x1) ∧ (p1 x2))) → (∀ x5, (p2 x5) → (x1 = x5 ∨ Walk (fun x3 x4 => (p3 x3 x4)) x1 x5))))) ↔
    (∀ x6 x7, (((p1 x6) ∧ (p2 x7)) → (x6 = x7 ∨ Walk (fun x8 x9 => (p3 x8 x9)) x6 x7))) := by grind [→ endpoints]

theorem r878c2c01786d744fc51a59d7e0c65b1485e2d5c7c8acb6ae86cc12e23effd49c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (¬ (¬ (∃ x2, (p1 x1 x2)))))) ∧ (∀ x3, (((p2 x3)) → ((¬ (p3 x3)) → (∃ x4, (p1 x3 x4))))) ∧ (∀ x5, (((p3 x5)) → (¬ (∃ x6, (p1 x5 x6)))))) ↔
    ((∀ x7, (((p0 x7)) → (∃ x8, (p1 x7 x8)))) ∧ (∀ x9, (((p3 x9)) → (¬ (∃ x10, (p1 x9 x10)))))) := by grind

theorem r87a24dfd84f140b2d7b31d2cffac1f67f4347098a9e1f84837ab9e285acd0abd {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, (((p0 x2)) ∧ (p1 x1 x2)))))) ↔
    (¬ (∃ x3 x4, (p1 x3 x4))) := by grind

theorem r87a2713fe8e2785067b6b52dadd9fd334b280ca64cdf11508b009e51c1202399 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2)))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p0 x4)) → ((x3 = x4) → (¬ (∃ x5, (p2 x4 x5))))))) ↔
    (∀ x6, (((p0 x6)) → ((p1 x6) ↔ (¬ (∃ x7, (p2 x6 x7)))))) := by grind

theorem r88377f79ed199452de7e9808bbaa87460ad42517b779ccbd228f669ca584b32b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x, p2 x → (p5 x)) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p0 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p0 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x1) → (¬ (∃ x3, (((p3 x2 x3)) ∧ (p4 x3))))))) ∧ (∀ x4 x5, (((p2 x4) ∧ (p1 x4 x5)) → (¬ (∃ x6, (((p3 x5 x6)) ∧ (p4 x6)))))) ∧ (∀ x7 x8 x9, (((p2 x7) ∧ (p1 x7 x8) ∧ (p3 x8 x9)) → (¬ (p4 x9)))) ∧ (∀ x10, (((p2 x10)) → (¬ (∃ x11, ((∃ x12, (p1 x10 x12) ∧ (p3 x12 x11)) ∧ (p4 x11)))))) ∧ (¬ (∃ x13, ((∃ x14, (∃ x15, (p2 x15) ∧ (p1 x15 x14)) ∧ (p3 x14 x13)) ∧ (p4 x13))))) ↔
    (∀ x16, ((((p0 x16) ∧ (p2 x16))) → (¬ (∃ x17, ((∃ x18, (p1 x16 x18) ∧ (p3 x18 x17)) ∧ (p4 x17)))))) := by grind

theorem r885078ef58602896d84dd950769dea7e30b7182428d4de422c40e9e691caba95 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p4 y) (_h3 : ∀ x, p3 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p3 x) (_h5 : ∀ x, p1 x → ¬ p4 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (∀ x3, (((p3 x3)) → (¬ (p2 x2 x3))))))) ∧ (∀ x4 x5, (((p3 x4) ∧ (p1 x5)) → ((p2 x5 x4) → (∀ x6, (((p0 x6)) → (¬ (p2 x5 x6)))))))) ↔
    (∀ x7, (((p1 x7)) → ((¬ (∃ x8, ((p2 x7 x8) ∧ (p0 x8)))) ∨ (¬ (∃ x9, ((p2 x7 x9) ∧ (p3 x9))))))) := by grind

theorem r88daa46ec5fb33eda1f91d4231f60c08ff0f7a6595490eec52e996285bb88375 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x2 x1)))) ∧ (¬ (∃ x3, (∃ x4, (p2 x3 x4) ∧ (p1 x4))))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) ↔ (¬ (∃ x6, (p2 x6 x5)))))) := by grind

theorem r88de07bab144436a5a7774095493f481787c702b1bc07d84d2383b1de5df627c {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((¬ (p0 (x1 + 1) x2)) → (p1 x1 x2))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p0 x3 x4)) → (∀ x5 : Nat, x3 ≤ x5 → (p0 x5 x4) ∨ (∃ x6 : Nat, x3 ≤ x6 ∧ x6 < x5 ∧ (p1 x6 x4)))))) := by simp only [Nat.zero_le, true_implies, releaseStep]

theorem r89a16f38227da5713e8f51dd7afefec45b8482c9fb47ef2ab99b08fafe91bed3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x, p0 x → ∃ y, p2 x y) (_h4 : ∀ x y z, p2 x y → p2 x z → y = z) (_h5 : ∀ x y, p3 x y → p1 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p1 x → ∃ y, p3 x y) (_h8 : ∀ x y z, p3 x y → p3 x z → y = z) (_h9 : ∀ x, p1 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) (_h11 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∀ x3, (p2 x1 x3) ↔ (p3 x2 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((∃ x6, (p3 x5 x6) ∧ (p2 x4 x6)) ∧ (p1 x5))))) := by grind

theorem r89b5e1b38ad28cba8e3ada9a213ae3485a6882e7184e53ac3a9b24e4f3f5ae0c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (∀ x3 x4 x5, (((p1 x3) ∧ (p1 x4) ∧ (p0 x5)) → (((p2 x3 x5) ∧ (p2 x4 x5)) → (x3 = x4))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r89c87237ea2765f4649519d92c18b4d00498d8399d4b2ce2075d185961f574ba {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (p2 x1))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem r8a1a47c5fa21429c877574e64da12c18fb2a88ffa5fc5f2f4893f1e18537b1a7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p1 x3)) → (((p2 x1 x2) ∧ (¬ (x2 = x3))) → (¬ (p2 x1 x3))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) → (∀ x6, (p2 x4 x6) → x6 = x5)))) := by grind

theorem r8a8875c26bd879cf756513d8e1a4c7af029b346d0387172b421c4e2de8afd7c8 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∀ x3, ((((p3 x3) ∧ ¬ (x3 = x2))) → ((p2 x1 x3) → (p1 x3))))))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p1 x5))) → (∀ x6, (p2 x4 x6) → (p1 x6)))) := by grind

theorem r8a9530ab8a4e0ab3e75bffb178f20b7f146122e472c8cc12624a87b55ce2b333 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) ∨ ((p2 x1) ∧ ((¬ (p1 x1)) ∨ (¬ (p2 x1))))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem r8abc98871bb1e626b46373d5dcf0598bab3e9ee73ca3da6f97dcf98aef693437 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y z, p3 x y z → p1 x) (_h3 : ∀ x y z, p3 x y z → p0 y) (_h4 : ∀ x y z, p3 x y z → p4 z) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((¬ (p2 x1 x2)) → (¬ (∃ x3, (p3 x2 x1 x3) ∧ (p4 x3)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p4 x6)) → (p2 x5 x4)))) := by grind

theorem r8abfa8d222978d53d2a7515537fd8eb235ab2c464f56ffaf2bd05f98b8e22a1c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p3 x → (p0 x ∨ p5 x)) (_h6 : ∀ x, p5 x → (p3 x)) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2 x3, (((p0 x2) ∧ (p1 x2 x3)) → (p2 x2 x3)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p1 x4 x5) → (p2 x4 x5)))) := by simp <;> grind

theorem r8afc5271e62099c0cc5c62578f9a17a3e4c5a289dcde50048f57dc30104bd15a {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((p2 x1 x2) → ((¬ (p3 x2)) ∧ (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2)))) ∨ (p3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r8b0043e7e0574600bcaee1ff32261bf773bbdb0c89689aceec90dfc2158fb4b5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p5 x)) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, ((p1 x2) ∧ (p2 x1 x2)))) → (¬ (∃ x3, (((p3 x3)) ∧ (p4 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p1 x5)))) → (¬ (∃ x6, ((p4 x4 x6) ∧ (p3 x6))))))) := by grind

theorem r8b51e11034a2805b5d701ae262000cb530ea33919e01783ea0a350806dbf5882 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p0 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p1 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → ((∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)) ∧ (¬ (p5 x2)))) ∨ (p5 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r8b53dbf860b7f868956a763909a521f96ef26fa549795c89bdba0a5d58ca4f30 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (¬ ((p0 x1) ∧ (∃ x2, (p2 x1 x2) ∧ (p3 x2))))))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, ((p0 x4) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by simp <;> grind

theorem r8b68c321c6379694a2b28b623bfc20b64ff3bdfaa5232bba141e605fde6cddee {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y z, p4 x y z → p1 x) (_h2 : ∀ x y z, p4 x y z → p2 y) (_h3 : ∀ x y z, p4 x y z → p3 z) (_h4 : ∀ x y, p5 x y → p2 x) (_h5 : ∀ x y, p5 x y → p1 y) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p3 x) (_h8 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((∃ x3, (((p2 x3)) ∧ (∃ x4, (((p3 x4)) ∧ (p4 x2 x3 x4))))) ∧ (p5 x1 x2)))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p5 x5 x8) ∧ (p4 x8 x6 x7))))) := by grind

theorem r8bd80d957f877d64a142306db3687b31b7477ab9a1364ab7183c4d7ffce8e5bf {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, ((x2 = x1) ∧ (p1 x2 x3)) → (∀ x4 x5, ((x4 = x1) ∧ (p1 x4 x5)) → ((x2 = x4) ∧ (x3 = x5)))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p0 x7)) ∧ (∀ x6, (p0 x6) → (∀ x8, ((p0 x8) ∧ (p1 x6 x8)) → (∀ x9, ((p0 x9) ∧ (p1 x6 x9)) → x9 = x8)))) := by grind

theorem r8c612372bc7953c7d02e79d55c877de23cd31251b0f426cde8c824b65e639a81 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (p1 x1 x2))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (p1 x4 x3)))) := by grind

theorem r8c6e6faacaf123f93b9f3842ee0a6a07117de5161325bf7865a50b1a31d9fff1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, ((p1 x1 x2) ∧ (p2 x2)))) ∨ (∃ x3, ((x3 = x1) ∧ (p2 x3)) ∧ (∀ x4, ((x4 = x1) ∧ (p2 x4)) → x4 = x3))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6, ((p1 x5 x6) ∧ (p2 x6))) → (p2 x5)))) := by grind

theorem r8cee45b9d6212c8706ceb6f421b312b6f7e680c03bcabb972130ab8e43695ae7 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p1 y) :
    (¬ (∃ x1 x2, ((x1 = x2) ∧ (∃ x3, (p0 x1 x3) ∧ (p0 x3 x2))))) ↔
    (¬ (∃ x4 x5, ((p0 x4 x5) ∧ (p0 x5 x4)))) := by grind

theorem r8d259f0b50a69c418ae5c17dd37e4402591859b9b1fbc1e257d3b25a518bac24 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x, p2 x → (p4 x)) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p3 x → ¬ p4 x) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x2, (∃ x3, (p1 x2 x3) ∧ (p2 x3)) ∧ (p1 x2 x1))))) ∧ (∀ x4, (((p2 x4)) → (¬ (∃ x5, (∃ x6, (p1 x5 x6) ∧ (p0 x6)) ∧ (p1 x5 x4)))))) ↔
    (∀ x7, (((p3 x7)) → ((¬ (∃ x8, ((p1 x7 x8) ∧ (p2 x8)))) ∨ (¬ (∃ x9, ((p1 x7 x9) ∧ (p0 x9))))))) := by grind

theorem r8d307c6a59f1599e7b08a221a4227f89b4cf8a40c6429a73793fee55b9b3a837 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p2 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p2 x)) :
    (∀ x1 x2, ((True ∧ True) → ((p0 x1 x2) → (¬ (p1 x2))))) ↔
    (¬ (∃ x3, ((∃ x4, (p2 x4) ∧ (p0 x4 x3)) ∧ (p1 x3)))) := by grind

theorem r8d5e76ad362f5ae68fdb028d32962250d1432f8f068a9e589a508201a377a108 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((¬ (∃ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (((p0 x4)) ∧ (p2 x4 x3)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r8d825065e3fafa2932747bc089e1522fa74c6d56fb5f4913e3ad1bb812b1b903 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → ((¬ (∃ x2, ((x2 = x1) ∧ (∃ x3, (p0 x3) ∧ (p1 x3 x2))))) ↔ (p2 x1)))) ↔
    (∀ x4, (((p0 x4)) → ((p2 x4) ↔ (¬ (∃ x5, (p1 x5 x4)))))) := by grind

theorem r8da4b1255f4df4312f6f1c64187eb0d59d15bf1cd80d2029bfdef4ab273fa1f7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2 x1)) → (∀ x3, (p1 x2 x3) → (p0 x3)))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p0 x5))) → (∀ x6, (p1 x4 x6) → (p0 x6)))) := by grind

theorem r8da65758c3d63706d7077ef7069fc15aa977b9630b9027ac9f89498b7cff60dc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (¬ (x1 = x2)))))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem r8dc1aa70e2a4df4869e745ccd30cc597f7c5c4afedbf7461d7f450567ce14cb0 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3) ∧ (x1 ≠ x2) ∧ (x1 ≠ x3) ∧ (x2 ≠ x3)) → (((p1 x1 x2) ∧ (p1 x2 x3) ∧ (¬ (p1 x1 x3))) → (p2 x1 x3)))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((p2 x4 x5) → ((¬ (x4 = x5)) ∧ (¬ (p1 x4 x5)) ∧ (∃ x6, (((p0 x6)) ∧ ((p1 x4 x6) ∧ (p1 x6 x5))))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p2 x7 x8) ↔ (((∃ x9, (p1 x7 x9) ∧ (p1 x9 x8)) ∧ ¬ (p1 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem r8dc234d5478091812cc6f4efdf63aefd4261c027ad5a46478c8f8743124edc8b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x y, p0 x y → p5 x) (_h1 : ∀ x y, p0 x y → p6 y) (_h2 : ∀ x, p1 x → (p6 x)) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x y, p4 x y → p5 x) (_h8 : ∀ x y, p4 x y → p6 y) (_h9 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1 x2, ((p0 x1 x2) ∧ (p1 x2)) → ((∃ x3, ((p2 x1 x3) ∨ (p3 x1 x3)) ∧ (p4 x3 x2)) ∧ (p1 x2))) ↔
    (∀ x4 x5, (((p5 x4) ∧ ((p0 x4 x5) ∧ (p1 x5))) → (∃ x6, ((p2 x4 x6) ∨ (p3 x4 x6)) ∧ (p4 x6 x5)))) := by grind

theorem r8e5125fadcc971ca133316966299c8ec4c030b4d884bc8fda538116f1068a160 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, (((p1 x3)) ∧ ((p2 x1 x3) ∧ (p2 x2 x3)))) → (x1 = x2)))) ∧ (∀ x4, (((p1 x4)) → (∃ x5, (((p0 x5)) ∧ (p2 x5 x4))))) ∧ (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (p2 x6 x7)))))) ↔
    ((∀ x8 x9, (p2 x8 x9) → (p0 x8) ∧ (p1 x9)) ∧ (∀ x9, (p1 x9) → (∃ x10, ((p0 x10) ∧ (p2 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p2 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p1 x12) ∧ (p2 x8 x12))))) := by grind

theorem r8e74295d61285de924ef0a952fe244d9772c987669e5be20d5b0fb51cd84fb9d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (¬ (∃ x1, ((∃ x2, (p0 x2) ∧ (p1 x2 x1)) ∧ (∃ x3, (p2 x1 x3) ∧ (p3 x3))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem r8e83c01734ae4982c245e343eeb26a49c2396960d8616e4870286e0a8362a915 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∀ x2, (((p2 x2)) → (∀ x3, (((p1 x3)) → ((p3 x2 x3) → (¬ (p3 x2 x1))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p1 x5))) → (∀ x6, (p3 x4 x6) → (p1 x6)))) := by grind

theorem r8ecaed9ae5420183914a1e859ecdfe570e176301e0145b7cb1748432fcf29426 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((¬ (p1 x1)) → (¬ (∃ x2, (p2 x2) ∧ (p3 x1 x2)))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p1 x3) ∧ (p2 x4))) := by grind

theorem r8f711d04b3d02490e28c56823162b19c271e0e02b00f3e363abe2b70b90cddae {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p1 z) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (p2 x3)) → ((p3 x1 x3 x2) → (p4 x3 x1)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p1 x6)) → (p4 x5 x4)))) := by grind

theorem r9053c18271dac08ccd4d0f356bd041901abf692951e4ca0ffc10f9b4d6fe70d0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) → (¬ (∃ x2, (p0 x2) ∧ (p2 x2 x1)))))) ∧ (∀ x3, (((p0 x3)) → ((¬ (∃ x4, (p0 x4) ∧ (p2 x4 x3))) → (p1 x3))))) ↔
    (∀ x5, (((p0 x5)) → ((p1 x5) ↔ (¬ (∃ x6, (p2 x6 x5)))))) := by grind

theorem r90602231ef52540382d4ee12372edc2acdafd7d4b2ff1a35ace53ed5498ead3b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x y, p3 x y → p1 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p1 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p0 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) → (∃ x3, (((p1 x3)) ∧ ((p3 x2 x3) ∧ (p4 x3 x1))))) ∨ (p5 x1)))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r907f1dee810a6ef8154e88a73d1c85becba48428e9a35084ea392f53e601bec4 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p3 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, ((p0 x2) ∧ ¬ (p1 x2)) ∧ (p2 x2 x1)) ↔ False) ∧ (∀ x3, (p3 x3) → (∃ x4, (p1 x4) ∧ (p2 x4 x3)))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p3 x7)) → (∀ x8, (p2 x8 x7) → (p1 x8))))) := by grind

theorem r90903ddee7b6819f67a2ae649b45c5ed97a02435d89139b95d61cf2c589a7878 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (∃ x5, ((x5 = x1) ∧ (Walk (fun x3 x4 => (p2 x3 x4)) x1 x5)))))) ↔
    (¬ (∃ x6, (((p0 x6)) ∧ (Walk (fun x7 x8 => (p2 x7 x8)) x6 x6)))) := by grind [→ endpoints]

theorem r90af00ea660250fd7a6475be66fc3eb93c0a75e78276c4eae76ee52c723e6088 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p4 x y z → p2 x) (_h2 : ∀ x y z, p4 x y z → p0 y) (_h3 : ∀ x y z, p4 x y z → p3 z) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p2 x → ¬ p3 x) :
    (∀ x1 x2, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2)) → (¬ (∃ x3 x4, (((x3 = x1) ∧ (p3 x4)) ∧ (p4 x2 x3 x4)))))) ↔
    (∀ x5, (∃ x6, (∃ x7, (p2 x7) ∧ (p4 x7 x5 x6)) ∧ (p3 x6)) → (p1 x5)) := by grind

theorem r90d0d9aa210383b541588ce209976511778466136f1ee62c9e4df883804c5183 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → (¬ (∃ x3, (((p0 x3)) ∧ (p1 x2 x3))))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem r9110129336e567ff41fb40914f832a8ddf9470490fb69bed0aef8a8a20db4bf5 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∀ x1, (((p0 0 x1)) → ((p1 0 x1) → (∃ x2 : Nat, x2 ≤ 0 ∧ (¬ (p1 x2 x1)))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

end Certified
