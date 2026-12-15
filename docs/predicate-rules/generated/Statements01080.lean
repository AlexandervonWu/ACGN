import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem rede4bdb0aef97b3938713ea02cf766211c0fcb9afc17ee19f7e7c4391b5142ea {U : Type} (p0 : U → U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p5 y) (_h2 : ∀ x y z, p1 x y z → p5 x) (_h3 : ∀ x y z, p1 x y z → p3 y) (_h4 : ∀ x y z, p1 x y z → p2 z) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p2 x → ¬ p3 x) (_h7 : ∀ x, p2 x → ¬ p5 x) (_h8 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1, ((∃ x2, (p0 x1 x2) ∧ (∃ x3, (∃ x4, (p1 x2 x3 x4) ∧ (p2 x4)) ∧ (p3 x3))) ∧ (p4 x1)) ↔ (p4 x1)) ↔
    (∀ x5, (((p4 x5)) → (∃ x6 x7, (∃ x8, (p0 x5 x8) ∧ (p1 x8 x6 x7))))) := by grind

theorem ree2e4553190b4b1f69338f65bbb9901c2301027113c13b70b73241956270c032 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, x1 ≤ 0 ∧ (∀ x2, (((p0 x1 x2)) → ((p1 x1 x2) → (¬ (p1 x1 x2)))))) ↔
    (∀ x3 : Nat, 0 ≤ x3 → (∀ x4, (((p1 x3 x4)) → (∃ x5 : Nat, x5 ≤ x3 ∧ (¬ (p1 x5 x4)))))) := by simp only [Nat.zero_le, true_implies, onceOutside] <;> grind

theorem ree68ce1d11a7d69727d23c942cf2a9a139a8d644b48999e0e415c730169fb2db {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((p1 x2) ∧ ¬ (p2 x2)) ∧ (p3 x2 x1))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem ree729ad3681f1e3fb2965e7c9536fa13a7176aef07123b9bd78c6b4f944a7c33 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (((p1 x1 x2) ∧ (p1 x2 x3)) → (¬ (x3 = x1))))) ↔
    (¬ (∃ x4 x5, ((p1 x4 x5) ∧ (p1 x5 x4)))) := by grind

theorem ree846d354180216bf39f45a86d7b33fb6a83a46ebec1a4dae56f8713010f3917 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x, p2 x → (p4 x)) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p4 y) (_h4 : ∀ x, p0 x → ¬ p4 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, (((p1 x2) ∧ (p2 x3)) ∧ ((p3 x1 x2) ∧ (p3 x1 x3))))))) ↔
    (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((p3 x4 x5) ∧ (p1 x5)))) ∨ (¬ (∃ x6, ((p3 x4 x6) ∧ (p2 x6))))))) := by grind

theorem reea690bac5f0435db62206ba66e4b1ebdbd8609983d4a45773c7412767115316 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (¬ (∃ x5, ((p1 x5) ∧ ¬ (x5 = x2)) ∧ (p2 x5 x1))))) ∧ (∀ x3, (((p1 x3)) ∧ ((p2 x3 x1) ∧ (¬ (∃ x4, ((p1 x4) ∧ ¬ (x4 = x3)) ∧ (p2 x4 x1))))) → x3 = x2)))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem reeb1eb26846db5f21651197e2da5d6c4baa69ab61eb93f41bbfe90ebb4ac009c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2 x3 x4, ((x2 = x1) ∧ (p1 x3 x4)))))) ↔
    (¬ (∃ x5 x6, (p1 x5 x6))) := by grind

theorem reee45aebfd413a529d14514387357201cc25b4ef320ce5c218f3e6d8af81e082 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((∃ x3, (p1 x3) ∧ (p2 x3 x2)) ∧ (x2 = x1))))) ∧ (∀ x4, (((p1 x4)) → ((∃ x5, (p2 x4 x5)) → (p3 x4))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p2 x9 x8) → (p3 x9))))) := by grind

theorem reef0b22a82e1bac6e54b39c7b142cf6173feb91418acf7fb075be948edf54fb2 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (¬ (∀ x2, (p1 x2 x1) → False)))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem ref020bb5ccdcc21881b3e922d417a5155274f8f1c1a04d00dd7e350e0a14c854 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x2 x3, (((p1 x2) ∧ (p1 x3) ∧ (x2 ≠ x3)) ∧ ((p2 x2 x1) ∧ (p2 x3 x1))))))) ∧ (∀ x4, (((p0 x4)) → (∃ x5, (((p1 x5)) ∧ (p2 x5 x4)))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem ref048666c280ee61faa71699e292c5cefd61274cbe9bc0b4476966b1507b2682 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (∀ x3 x4, (((p0 x3) ∧ (p1 x4)) → ((p2 x4 x3) → (p3 x4))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem ref4b02c2a392d2ad86b04ccf6e20508ce506892fd73d7930379b06f1e6f75e2e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (¬ (∃ x1, ((p0 x1) ∧ ¬ (∃ x2, (p1 x2) ∧ (p2 x2 x1))))) ↔
    ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4))))) := by grind

theorem ref929e3e2266c66860c195b6e0c8496f2ccfffea718849a0e3a003a39eb61a31 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) ∧ (p1 x1 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ ((p0 x3) ∧ (p0 x4))) := by grind

theorem rf049c5ec7170e26cb710a66a575893ce85dede20481cf2482ce30cceb37c60cb {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p2 x2) → (∀ x3, (((p1 x1 x3)) → (p2 x3)))))) ↔
    (∀ x4, (((∃ x5, (p1 x4 x5) ∧ (p2 x5))) → (∀ x6, (p1 x4 x6) → (p2 x6)))) := by grind

theorem rf1064ece32bdc31059b1525687ec2adae0578ac4bf4f69c439599aec7272ea9c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∃ x, p0 x) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3 x4 x5, (((p0 x3) ∧ (p0 x4) ∧ (p2 x5)) → (∃ x6, (p1 x6 x5) ∧ (∀ x7, (p1 x7 x5) → x7 = x6))))) ↔
    ((∀ x8 x9, (p1 x8 x9) → (p0 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p0 x10) ∧ (p1 x10 x9)) ∧ (∀ x11, ((p0 x11) ∧ (p1 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p0 x8) → (∃ x12, ((p2 x12) ∧ (p1 x8 x12))))) := by grind

theorem rf130f2a9abd651d55c967ff7b88435838dfe6002c87b74120b45df78ac39e3ee {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x1 x2) → ((∃ x3, (p2 x1 x3) ∧ (p2 x3 x2)) ∧ (¬ ((p2 x1 x2) ∨ (x2 = x1))))))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((p1 x4 x5) ↔ ((¬ (p2 x4 x5)) ∧ (¬ (x5 = x4)) ∧ (∃ x6, (p2 x4 x6) ∧ (p2 x6 x5))))))) ↔
    (∀ x7, (((p0 x7)) → (∀ x8, (p1 x7 x8) ↔ (((∃ x9, (p2 x7 x9) ∧ (p2 x9 x8)) ∧ ¬ (p2 x7 x8)) ∧ ¬ (x8 = x7))))) := by grind

theorem rf19cc02bf681de46b0e3d59994716cd9681963f5e1a545e41b2bfea43f5ea9a7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → ((∃ x3, (p2 x2 x3) ∧ (p3 x3)) ∨ (p2 x2 x1))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem rf1a3843329078230f0364e89459478cd4fb9ed0b203944553888bf5f72c4327e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p1 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p0 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p1 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p5 x) (_h10 : ∀ x, p1 x → ¬ p4 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x2 x1) → (∃ x3, (((p3 x1 x3) ∧ (x3 = x2)) ∨ ((p3 x1 x3) ∧ (p4 x3))) ∧ (∀ x4, (((p3 x1 x4) ∧ (x4 = x2)) ∨ ((p3 x1 x4) ∧ (p4 x4))) → x4 = x3))))) ↔
    (∀ x5, (((p1 x5)) → (∀ x6, (∃ x7, (p2 x5 x7) ∧ (p3 x7 x6)) → ((p4 x6) ∨ (x6 = x5))))) := by simp <;> grind

theorem rf1c2087d4245a7c022074f7036b5c719ac06e8b8143dd261a53111a6c19ba7b7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (∃ x3, ((p2 x1 x3) ∧ (p3 x1 x3)))))) ↔
    (∀ x4, (((p0 x4)) → (¬ (∃ x5, ((p2 x4 x5) ∧ (p3 x4 x5)))))) := by grind

theorem rf1efb6defbdc240c6207784e0204c746ccb90586a5d376c6a3cb1876fb3a342c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ (∀ x3, ((((p1 x3) ∧ ¬ (p3 x3))) → (¬ (∃ x4, (p2 x3 x4)))))))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem rf236fb63e6091508ec2537089f7465da4b6e6cf8d5ef74a47ebced2b1679c83c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → (((p3 x1 x3) ∧ (p3 x1 x2)) → (∀ x4, (p3 x1 x4) → (p2 x4))))))))) ↔
    (∀ x5, (((∃ x6, (p3 x5 x6) ∧ (p2 x6))) → (∀ x7, (p3 x5 x7) → (p2 x7)))) := by grind

theorem rf299c762f12d6bb403a4282a41916d5089ef9cc1ddfc031d184758205a480a39 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ↔
    (∀ x4, (((p2 x4)) → (¬ (Walk (fun x5 x6 => (p1 x5 x6)) x4 x4)))) := by grind [→ endpoints]

theorem rf2d8ad29c5943c701281ed57bc390d2bf8762f0330c65f7d0a665d409122e111 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) → (∃ x2, (p2 x1 x2))) ∧ ((p3 x1) → (¬ (∃ x3, (p2 x1 x3))))))) ↔
    ((∀ x4, (((p1 x4)) → (∃ x5, (p2 x4 x5)))) ∧ (∀ x6, (((p3 x6)) → (¬ (∃ x7, (p2 x6 x7)))))) := by grind

theorem rf3178883f7b082f00db7ac3662135bfc51af6ebf02363c781b625903764985e7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x2 x1) ∧ ((∀ x3 x4, (p2 x3 x4) → (p1 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p1 x5) ∧ (p2 x5 x4)) ∧ (∀ x6, ((p1 x6) ∧ (p2 x6 x4)) → x6 = x5))))))))) ↔
    (∀ x7, (((p0 x7)) → (∃ x8, (p2 x8 x7) ∧ (∀ x9, (p2 x9 x7) → x9 = x8)))) := by grind

theorem rf397cf7c12acab38d123969b59dc792c4f6aed164aff2283fcc54a439421d208 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p2 x) (_h6 : ∀ x y, p5 x y → p2 y) (_h7 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, ((((p0 x1) ∧ ¬ (p1 x1)) ∧ (p2 x2)) → (∃ x3, (((p2 x3)) ∧ ((p3 x2 x1) → ((p4 x3 x1) ∧ (p5 x2 x3))))))) ↔
    (∀ x4, (((p2 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p1 x5)) → (∃ x6, (p5 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem rf3c0dacc304b6ed47dc27f0c9d530530439a817b2f26cbacde891143ceb0e210 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p1 t x → (p0 t x)) :
    (∃ x1 : Nat, 0 ≤ x1 ∧ (∃ x2, (((p0 x1 x2)) ∧ ((p1 x1 x2) ∧ (∀ x3 : Nat, x1 ≤ x3 → (p1 x3 x2)))))) ↔
    (∃ x4 : Nat, 0 ≤ x4 ∧ (∃ x5, (((p0 x4 x5)) ∧ (∀ x6 : Nat, x4 ≤ x6 → (p1 x6 x5))))) := by grind

theorem rf3f59f47143abd5870d0773bfa5955756328db9a059876fec5fd70a3df624bb8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p6 y) (_h3 : ∀ x y, p2 x y → p6 x) (_h4 : ∀ x y, p2 x y → p7 y) (_h5 : ∀ x, p3 x → (p7 x)) (_h6 : ∀ x, p4 x → (p5 x)) (_h7 : ∀ x, p5 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p1 x1 x2) ∧ (p2 x2 x3)) → (¬ (p3 x3)))) ↔
    (∀ x4, ((((p4 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) ∧ (p3 x5)))))) := by grind

theorem rf443a4adb913d9818d445c48846986881675fda2bdadd84b8e1955ae008d0c5b {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p0 x y → p4 x) (_h1 : ∀ x y, p0 x y → p5 y) (_h2 : ∀ x, p1 x → (p5 x)) (_h3 : ∀ x y, p2 x y → p4 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p3 x → (p4 x)) (_h6 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) → (∃ x3, (p2 x1 x3) ∧ (p3 x3))) ↔
    (∀ x4, (((p4 x4)) → ((¬ (∃ x5, ((p2 x4 x5) ∧ (p3 x5)))) → (¬ (∃ x6, ((p0 x4 x6) ∧ (p1 x6))))))) := by simp <;> grind

theorem rf4c91dd66b9fb7baadcbf06943d0dbd3cd8a2a185e5e7518d0c29aa8f50982de {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (∀ x3, ((p3 x1 x3) ∧ ¬ (p2 x3)) → (∃ x4, (p4 x1 x4) ∧ (p5 x4 x3))))))) ↔
    (∀ x5, (((p0 x5)) → (∀ x6, ((p3 x5 x6) ∧ ¬ (p2 x6)) → (∃ x7, (p4 x5 x7) ∧ (p5 x7 x6))))) := by grind

theorem rf4d54a74f99ea8aedba430d25389855c97184dbcd6035948be60510ad9c20a30 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x2 x1) ↔ (p1 x1 x2)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem rf5433f3d552b1552ae68dfb0431d8b8ef5cf6db0142acbae548d80e7f9356974 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p4 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p4 x) (_h3 : ∀ x y, p2 x y → p5 y) (_h4 : ∀ x y, p3 x y → p5 x) (_h5 : ∀ x y, p3 x y → p0 y) (_h6 : ∀ x, p0 x → ¬ p4 x) (_h7 : ∀ x, p0 x → ¬ p5 x) (_h8 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (p1 x2 x3) → (∃ x4, (p2 x2 x4) ∧ (p3 x4 x3))))) ↔
    (∀ x5, (((p4 x5)) → (∀ x6, (p1 x5 x6) → (∃ x7, (p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem rf54a8320e3b39ce60cfd3c6de9bf8de9b0f956fb00a02bf311f89b41ccddbdb9 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → ((∃ x3, ((x3 = x2) ∧ (p1 x1 x3))) → (¬ (∃ x4, ((p0 (x1 + 1) x4) ∧ (x4 = x2)))))))) ↔
    (∀ x5 : Nat, 0 ≤ x5 → (∀ x6, ((((p1 x5 x6) ∧ (p0 x5 x6))) → (¬ (p0 (x5 + 1) x6))))) := by grind

theorem rf5a44d7d7e8fd4487c5451e9d1a2f8bdc7dbc670d91185da52f8496036928968 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) :
    ((∀ x1, (((p0 x1)) → (¬ (∃ x2, (p1 x1 x2))))) ∧ (∀ x3, (((p2 x3)) → ((p0 x3) ↔ (¬ (∃ x4, (p1 x3 x4))))))) ↔
    (∀ x5, (((p2 x5)) → ((p0 x5) ↔ (¬ (∃ x6, (p1 x5 x6)))))) := by grind

theorem rf61350c22b25ba8a009d96621acf972d4ad524f52d6f374ea5410f0a7b422a77 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (∃ x1 x2, ((p0 x1) ∧ (p1 x2))) ↔
    ((∃ x3, (p0 x3)) ∧ (∃ x4, (p1 x4))) := by grind

theorem rf616b1084b0a91a0f6231b55103b9f67fdb3ccacc9d3b2094d80030677ea6888 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∃ x, p1 x) (_h2 : ∀ x y, p1 x → p1 y → x = y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p0 y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x3, (p0 x3) ↔ (∃ x4, (p1 x4) ∧ (x4 = x3 ∨ Walk (fun x1 x2 => (p2 x1 x2)) x4 x3))) ∧ (¬ (∃ x5, (∃ x6, (p3 x6) ∧ (p2 x6 x5)))) ∧ (∀ x7, ((((p0 x7) ∧ ¬ (p3 x7))) → (∃ x8, (p2 x7 x8) ∧ (∀ x9, (p2 x7 x9) → x9 = x8))))) ↔
    ((∀ x10, ((((p0 x10) ∧ ¬ (p3 x10))) → (∃ x11, (p2 x10 x11) ∧ (∀ x12, (p2 x10 x12) → x12 = x11)))) ∧ (¬ (∃ x13, (∃ x14, (p3 x14) ∧ (p2 x14 x13)))) ∧ (∀ x17, (p0 x17) → (∃ x18, (p1 x18) ∧ (x18 = x17 ∨ Walk (fun x15 x16 => (p2 x15 x16)) x18 x17)))) := by grind [→ endpoints]

theorem rf6317cfd20dd42673be97f121d22eaa8a6e8b6ed4a8f4510e92c089725d055e8 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((¬ (x1 = x2)) ∧ (∃ x3, (p1 x1 x3) ∧ (p1 x3 x2)) ∧ (¬ (p1 x1 x2))) ↔ (p2 x1 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) ↔ (((∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)) ∧ ¬ (p1 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem rf6977d44cdb1a799af400552e23bb141c453bc983555a0b1194687422b96997d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, (p0 x1) ↔ False) ↔
    (¬ (∃ x2, (p0 x2))) := by grind

theorem rf6cbfa694df07d2381d49d14b91c342ab2c2ef1a7ff304ace428bf77e2d9c44e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → U → U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y z, p5 x y z → p1 x) (_h4 : ∀ x y z, p5 x y z → p4 y) (_h5 : ∀ x y z, p5 x y z → p3 z) (_h6 : ∀ x, p1 x → ¬ p3 x) (_h7 : ∀ x, p1 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x1 x2) ∧ (∃ x3, (((p3 x3)) ∧ (∃ x4, (((p4 x4)) ∧ (p5 x2 x4 x3)))))))))) ↔
    (∀ x5, (((p0 x5)) → (∃ x6 x7, (∃ x8, (p2 x5 x8) ∧ (p5 x8 x6 x7))))) := by grind

theorem rf7635a3f90123db073e6574a0bc443cac0d3ba68aab9961d2edd4473629cc212 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p2 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p1 x → ¬ p2 x) :
    (¬ (∃ x1 x2 x3, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3)) ∧ ((¬ (p0 x2)) ∧ (p3 x3 x1) ∧ (p3 x3 x2))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p0 x5))) → (∀ x6, (p3 x4 x6) → (p0 x6)))) := by grind

theorem rf7b40983f721b1f9678f3a89574e3c68121e3d4a88dfeec07182b12ec89e341b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, ((Walk (fun x2 x3 => (p1 x2 x3)) x4 x1) ∧ (x4 = x1)))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem rf7b805070b7f6bbd7c7877044b2089d39f11866eea2f1c6332b60d0e3b8a7601 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x y z, p5 x y z → p0 x) (_h4 : ∀ x y z, p5 x y z → p3 y) (_h5 : ∀ x y z, p5 x y z → p4 z) (_h6 : ∀ x, p0 x → ¬ p3 x) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((∀ x2, (((p1 x2)) → (¬ (p2 x2 x1)))) → (∀ x3 x4, (((p3 x3) ∧ (p4 x4)) → (¬ (p5 x1 x3 x4))))))) ↔
    (∀ x5, (((p0 x5)) → ((∃ x6 x7, (p5 x5 x6 x7)) → (∃ x8, ((p1 x8) ∧ (p2 x8 x5)))))) := by grind

theorem rf7b91eb369ff26709556aa2b43025aa190beae720cd286a825edf0767ec1af93 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, ((True ∧ True) → (((p0 x1) ∧ (¬ (p1 x1)) ∧ (p2 x2)) → (¬ (p3 x1 x2))))) ↔
    (∀ x3 x4, (p3 x3 x4) → ((p1 x3) ∧ (p2 x4))) := by grind

theorem rf7c6baf44f3f22a2c86013be417578725f2e340b2a8acd8f3c2d7fcdf2bb0e64 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x y, p3 x y → p0 x) (_h3 : ∀ x y, p3 x y → p1 y) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p0 y) (_h6 : ∀ x, p5 x → (p1 x)) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((p2 x1 x2) → (∃ x3, (((p0 x3)) ∧ (((p3 x3 x2) ∧ (p4 x1 x3)) ∨ (p5 x2))))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p5 x5)) → (∃ x6, (p4 x4 x6) ∧ (p3 x6 x5))))) := by grind

theorem rf7ca4e72bf0b0e38e029ff20058f2ecac636e9c14a4686fb07a79119b92be12e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p3 x) (_h7 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∃ x3, (p2 x2 x1 x3) ∧ (p3 x3)) → (p4 x1 x2)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p2 x4 x5 x6) ∧ (p3 x6)) → (p4 x5 x4)))) := by grind

theorem rf7de9e82868de029cb3b08e0cb7e08e191bda6645f6473c9ed994070aa6df389 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p3 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p3 x → (p0 x)) (_h5 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, ((((p0 x1) ∧ ¬ (p1 x1))) → (∃ x2, (p2 x1 x2)))) ∧ (∀ x3, (((p1 x3)) → (¬ (∃ x4, (p2 x3 x4)))))) ↔
    ((∀ x5, (((p3 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p1 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem rf86b27ee196a2330e2ae5d96ba907e7df85a9da4b3c9261a0a5a36fdaee8a246 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (∀ x2, (p1 x1 x2) → ((p0 x2) ∧ ¬ (p2 x2))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem rf87d1b5170863d053f77f7d36d057d153b70216362361257afc4150e1ba3078b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∃ x, p0 x) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, (p1 x1 x2) ↔ False)) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)) ∧ (∀ x5, (((p0 x5)) ∧ (p1 x5 x3)) → x5 = x4))))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p2 x7)) ∧ (∀ x7, (p2 x7) → (∃ x8, ((p0 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p2 x10) ∧ (p1 x6 x10))))) := by grind

theorem rf88391af6e64f6efb2570e8933adb71c557ca7f4d570d58473a8abf332c8362e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x ∨ p5 x)) (_h1 : ∀ x, p1 x → (p0 x)) (_h2 : ∀ x y, p2 x y → p6 x) (_h3 : ∀ x y, p2 x y → p0 y) (_h4 : ∀ x, p6 x → ∃ y, p2 x y) (_h5 : ∀ x y z, p2 x y → p2 x z → y = z) (_h6 : ∀ x y, p3 x y → p1 x) (_h7 : ∀ x y, p3 x y → p6 y) (_h8 : ∀ x y, p4 x y → p6 x) (_h9 : ∀ x y, p4 x y → p7 y) (_h10 : ∀ x, p6 x → ∃ y, p4 x y) (_h11 : ∀ x, p5 x → (p0 x)) (_h12 : ∀ x, p0 x → ¬ p6 x) (_h13 : ∀ x, p0 x → ¬ p7 x) (_h14 : ∀ x, p1 x → ¬ p5 x) (_h15 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, ((((p2 x3 x1) ∧ (p3 x2 x3)) ∧ ((p2 x4 x1) ∧ (p3 x2 x4)) ∧ (x3 ≠ x4)) → (¬ (∃ x5, ((p4 x3 x5) ∧ (p4 x4 x5)))))))) ↔
    (∀ x6 x7 x8, (((p1 x6) ∧ (p3 x6 x7) ∧ (p3 x6 x8) ∧ (x7 ≠ x8)) → ((∀ x9, (p2 x7 x9) ↔ (p2 x8 x9)) → (¬ (∃ x10, ((p4 x7 x10) ∧ (p4 x8 x10))))))) := by grind

theorem rf8a87dcc66d102e49b33e8895b044fc47cf6da16d2cac37439e33d581fbfb486 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → ((∃ x2, (p1 x1 x2)) → (p2 x1)))) ∧ (∀ x3, (((p3 x3)) → (∃ x4, (p0 x4) ∧ (p1 x4 x3)))) ∧ (∀ x5, (((p3 x5)) → (∃ x6, (p2 x6) ∧ (p1 x6 x5))))) ↔
    ((∀ x7, (((p3 x7)) → (∃ x8, (p1 x8 x7)))) ∧ (∀ x9, (((p3 x9)) → (∀ x10, (p1 x10 x9) → (p2 x10))))) := by grind

theorem rf8b0716a29627c144546d0c0c61ecde014348902871d919861af30b26f88e1a7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p3 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p3 y) :
    (∀ x1, (((p0 x1)) → (∀ x4, (p1 x4) ↔ ((x1 = x4 ∨ Walk (fun x2 x3 => (p2 x2 x3)) x1 x4) ∧ (p1 x4))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (x5 = x6 ∨ Walk (fun x7 x8 => (p2 x7 x8)) x5 x6))) := by grind [→ endpoints]

theorem rf92729e192eaa5de010f5dfb9935d18dfcd18101930f99427d27a9178feada14 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (((p1 x1 x2) ∧ (p1 x2 x3)) → (p1 x1 x3)))) ∧ (∀ x4 x5, (((p0 x4) ∧ (p0 x5)) → ((∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)) → (p1 x4 x5)))) ∧ (∀ x7 x8, (((p0 x7) ∧ (p0 x8) ∧ (x7 ≠ x8)) → ((∃ x9, (p1 x7 x9) ∧ (p1 x9 x8)) → (p1 x7 x8))))) ↔
    (∀ x12 x13, (p1 x12 x13) ↔ (Walk (fun x10 x11 => (p1 x10 x11)) x12 x13)) := by rw [transitive_iff]; grind

theorem rf93d5831cf0eaaff02cb76ab2a671a822f6080342c0ae761a85e92007f914891 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((∃ x3, (∃ x4, (p1 x4) ∧ (p2 x4 x2 x3)) ∧ (p1 x3)) ∧ (x2 = x1))))) ↔
    (∀ x5, (∃ x6, (∃ x7, (p1 x7) ∧ (p2 x7 x5 x6)) ∧ (p1 x6)) ↔ (p0 x5)) := by grind

theorem rf953f315478d693d5f9c73f19b0a4386b664ab5beb2c264d8fc484f52dfa5d0d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p5 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y z, p2 x y z → p0 x) (_h3 : ∀ x y z, p2 x y z → p5 y) (_h4 : ∀ x y z, p2 x y z → p3 z) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p3 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p3 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, ((p1 x2 x1) ∧ (∃ x4, (p2 x1 x3 x4) ∧ (p3 x4))) → (p4 x2 x3)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p5 x6)) → ((∃ x7, (p2 x5 x6 x7) ∧ (p3 x7)) → (∀ x8 x9, ((p1 x8 x5) ∧ (x9 = x6)) → (p4 x8 x9))))) := by grind

theorem rf9a6e7b4ce46a38b01a0d580bb3d436fb548776956180b7068c6305cfd06f22f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x1 x2)))) ∧ (¬ (∃ x3, ((p3 x3) ∧ (∃ x4, (p1 x4) ∧ (p2 x3 x4)))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p3 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem rf9c0ba1efb7fa60540a1e16a3659ad31c1e03461d79c67880e5c77cec90e03fc {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p2 x2 x3)) ∧ (∀ x4, (p3 x3 x4) → (x4 = x1)))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem rfa2b6f49bb3d40e871dc0e6c38a3e20a8fd8f64bfd3f14a6a509c465cbb8c26c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) :
    (∃ x1 x2, (((p0 x1) ∧ (p1 x2)) ∧ (x1 = x2))) ↔
    (∃ x3, (p1 x3)) := by grind

theorem rfaf9ba67f78a6c35ef690af99a5912891de73410bdadea03a4bfbe8ec3f9f52f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p1 x3)) → ((∃ x4, (p2 x3 x4)) → (p3 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by grind

theorem rfb1649ad12df4576161e1717ed4bb5c289535156113ad66dea7d181c0bf6029a {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p4 x) (_h2 : ∀ x y, p1 x y → p4 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p5 y) (_h7 : ∀ x, p4 x → (p0 x ∨ p6 x)) (_h8 : ∀ x, p6 x → (p4 x)) (_h9 : ∀ x, p0 x → ¬ p6 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x4, (∃ x5, ((p0 x5) ∧ (p1 x1 x5)) ∧ (p2 x5 x4)) → (∃ x6, (Walk (fun x2 x3 => (p3 x2 x3)) x4 x6) ∧ (p2 x1 x6))))) ↔
    (∀ x7 x8, (((p0 x7) ∧ (p1 x7 x8)) → (∀ x11, (p2 x8 x11) → (∃ x12, (Walk (fun x9 x10 => (p3 x9 x10)) x11 x12) ∧ (p2 x7 x12))))) := by simp <;> grind [→ endpoints]

theorem rfb3ea5b04aa9d762c6919e7882f62ffd2a5431280e47804cf65923419022e37b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → (((¬ (x3 = x4)) ∧ (p2 x3 x1) ∧ (p2 x4 x2)) → (¬ (x1 = x2))))))) ∧ (∀ x5, (((p1 x5)) → (∃ x6, (((p0 x6)) ∧ (p2 x5 x6))))) ∧ (∀ x7, (((p0 x7)) → (∃ x8, (p1 x8) ∧ (p2 x8 x7))))) ↔
    ((∀ x9 x10, (p2 x9 x10) → (p1 x9) ∧ (p0 x10)) ∧ (∀ x10, (p0 x10) → (∃ x11, ((p1 x11) ∧ (p2 x11 x10)) ∧ (∀ x12, ((p1 x12) ∧ (p2 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p1 x9) → (∃ x13, ((p0 x13) ∧ (p2 x9 x13))))) := by grind

theorem rfb618ad536a999aba55eae6ee1864658ab482c8658b2ac17bfbb5eacc41ae291 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, ((p1 x2) ∧ (p2 x2 x1))))) ∧ (∀ x3, ((p1 x3) ∧ (∃ x4, (p2 x3 x4) ∧ (p0 x4))) → (p3 x3))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5)))) ∧ (∀ x7, (((p0 x7)) → (∀ x8, (p2 x8 x7) → (p3 x8))))) := by simp <;> grind

theorem rfb6b41516837188b80ad18672c16887877f66fdc5ef5265ac91add1d554bc105 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (x1 = x2))))) ↔
    (¬ (∃ x3 x4, ((p1 x3 x4) ∧ (x3 = x4)))) := by grind

theorem rfc0ad1637ad94e4f29cf5c7db45b921b18e02e6dc0e1e2a96350f42b58b43dac {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((∃ x3, (p2 x2 x1 x3) ∧ (p3 x3)) → (p4 x1)))))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p2 x6 x4 x5)) ∧ (p3 x5)) → (p4 x4)) := by grind

theorem rfc70872d0ea5131c45074836db30fe7db50f43936c9d3f296ab40be94c7920b3 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → ((p1 x1 x3) → (¬ (p1 x3 x2))))) ↔
    (¬ (∃ x4 x5, (∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)))) := by grind

theorem rfc88d66af48827e7c095ef546b53e80f96961b38b0ece108b08db8d0fed92295 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → ((¬ (p3 x2)) → ((∃ x3, (p4 x1 x3) ∧ (p5 x3 x2)) ∨ (p3 x2)))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rfcf120de995f501c843bfe420ce6b9bc0c16d51d4bafbbdb2b2fa74583294d1e {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p3 x → (p0 x)) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x2 x1) → (p3 x1)) ∨ (∃ x3, (p4 x2 x3) ∧ (p5 x3 x1))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem rfddf2509c17333403d574ff5aea61cef17b448ff7f2e07765bb3840c68bd888f {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (p4 : U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p2 y) (_h2 : ∀ x y z, p3 x y z → p0 z) (_h3 : ∀ x y, p4 x y → p2 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x, p0 x → ¬ p1 x) (_h6 : ∀ x, p0 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∀ x3, (((p2 x3)) → ((p3 x2 x3 x1) → (p4 x3 x2)))))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (∃ x6, (p3 x4 x5 x6) ∧ (p0 x6)) → (p4 x5 x4)))) := by grind

theorem rfde456684b413b851e3dd5b1c9df0a3bad6f5984ebe4f9785dcf95692347af77 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) → (p2 x1)) ∧ (∀ x3, (∃ x4, (p3 x4) ∧ (p0 x4 x3)) ↔ (p1 x3))) ↔
    ((∀ x5, (((p1 x5)) → (∃ x6, (p0 x6 x5)))) ∧ (∀ x7, (((p1 x7)) → (∀ x8, (p0 x8 x7) → (p2 x8))))) := by grind

theorem rfdf54c99d28a5edfe029c61ef76d7b5f3a3684b1b3d7f0b9f15773d5c238e75c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) :
    (∀ x1, ((True) → ((p0 x1) → (¬ (∃ x2, (x2 = x1)))))) ↔
    (¬ (∃ x3, (p0 x3))) := by grind

theorem rfe178440d6a320f04293d18d977109fe28eec1166e1f941079ce5b6e4d0e9345 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) :
    (∀ x1, (((p0 x1)) → ((p1 x1) ↔ (¬ (∃ x2, (((p0 x2)) ∧ (p2 x2 x1))))))) ↔
    (∀ x3, (((p0 x3)) → ((p1 x3) ↔ (¬ (∃ x4, (p2 x4 x3)))))) := by grind

theorem rfe5cbd2f8667357ad5bbcb260ba8b79d2150201cfce44eb08470cd435474f589 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p0 x) (_h1 : ∀ x y z, p2 x y z → p1 y) (_h2 : ∀ x y z, p2 x y z → p0 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3) ∧ (p1 x4)) → (((p2 x1 x4 x2) ∧ (p2 x1 x4 x3)) → (x2 = x3)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, (p2 x5 x6 x7) → (∀ x8, (p2 x5 x6 x8) → x8 = x7)))) := by grind

theorem rfe6632ee61094cbab40e4566de50e3869388781aa644cdb25d077e52db5cc9e5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p1 y) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, ((((p1 x2) ∧ ¬ (p2 x2))) → (∀ x3, (((p2 x3)) → ((p3 x1 x3) → (¬ (p3 x1 x2))))))))) ↔
    (∀ x4, (((∃ x5, (p3 x4 x5) ∧ (p2 x5))) → (∀ x6, (p3 x4 x6) → (p2 x6)))) := by grind

theorem rfea8b900a2666883763a66859a1153dbca6ae6a6d665a28f61b8b1bd9389ace9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ∧ (∀ x3, (((p0 x3)) → (∃ x4, (p2 x4 x3)))) ∧ (∀ x5, (((p0 x5)) → (∃ x6, (p2 x6 x5) ∧ (∀ x7, (p2 x7 x5) → x7 = x6))))) ↔
    (∀ x8, (((p0 x8)) → (∃ x9, (p2 x9 x8) ∧ (∀ x10, (p2 x10 x8) → x10 = x9)))) := by grind

end Certified
