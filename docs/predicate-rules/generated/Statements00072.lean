import ResidualLemmas
open RankedRules ResidualLemmas
namespace Certified

theorem r0c3c8b5c93ee659d277386dc40c4afaa089a92ce006093708c65b7045a3657aa {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2 x3, ((p1 x2 x3) ∧ ((p2 x2) ∧ (x3 = x1)))))) ∧ (∀ x4, (((p3 x4)) → ((∃ x5, (p1 x4 x5)) → (p2 x4))))) ↔
    ((∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6)))) ∧ (∀ x8, (((p0 x8)) → (∀ x9, (p1 x9 x8) → (p2 x9))))) := by grind

theorem r0c4161d7284ea597ad1b284dd59f47f45ed94c911bf83bc2e7739a0623b3e914 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x2) ∧ (p2 x2 x1)))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4) ∧ (x3 ≠ x4)) → (∀ x5, (((p0 x5)) → ((p2 x3 x5) → (¬ (p2 x4 x5)))))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r0c8f5207a04a2a8210d0e7d96d3b425ef61a1b2dbe56cdc0e63775eebb9124c5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) :
    ((∀ x1 x2, ((p0 x1) ∧ (p1 x1 x2)) ↔ (p1 x1 x2)) ∧ (∀ x3 x4, ((p1 x3 x4) ∧ (p2 x4)) ↔ (p1 x3 x4))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p0 x5) ∧ (p2 x6))) := by grind

theorem r0d0724d3d5e0f1a39591bcdacc376a7187bc968d3b0414bc5db3e10f620043bf {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p0 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → ((¬ (p3 x2)) ∧ (∃ x3, (p4 x1 x3) ∧ (p5 x3 x2)))) ∨ (p3 x2)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p2 x4 x5) ∧ ¬ (p3 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r0d46f86d5dcdb7dda76f61bc241801dfaab135aaf817b14ccd8b80a9911e0632 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∃ x2 x3, (((p1 x2) ∧ (p1 x3)) ∧ ((p2 x2 x1) ∧ (p2 x3 x1) ∧ (¬ (x2 = x3)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x5) ∧ (p2 x5 x4)) → (∀ x6, ((p1 x6) ∧ (p2 x6 x4)) → x6 = x5)))) := by grind

theorem r0d965fc1f4b56230f4dbab40ef39ac674e176ce40045a0dc60dcd35f901a665d {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2 x3, (((p0 x1) ∧ (p0 x2) ∧ (p0 x3)) → (((p1 x2 x1) ∧ (p1 x3 x2)) → (p1 x3 x1)))) ↔
    (∀ x6 x7, (p1 x6 x7) ↔ (Walk (fun x4 x5 => (p1 x4 x5)) x6 x7)) := by rw [transitive_iff]; grind

theorem r0e18eb950335018b9ae48d134b426d270b3621970b56fb442463a8e5996a70b3 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((∃ x3, (((p1 x3)) ∧ ((p2 x1 x3) ∧ (p2 x2 x3)))) → (x1 = x2)))) ∧ (∀ x4, (((p1 x4)) → (∃ x5, (((p0 x5)) ∧ (p2 x5 x4)))))) ↔
    (∀ x6, (((p1 x6)) → (∃ x7, (p2 x7 x6) ∧ (∀ x8, (p2 x8 x6) → x8 = x7)))) := by grind

theorem r0e63baedc45d7a6f17950290596b86912db7df1f30f1f04caf23ea87b0c8373c {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    ((∀ x1 : Nat, x1 ≤ 0 → (¬ (∃ x2, (p0 x1 x2)))) ∧ (¬ (∃ x3, (p1 0 x3)))) ↔
    (¬ (∃ x4, ((p0 0 x4) ∨ (p1 0 x4)))) := by grind

theorem r0e64b18eda46b076c5a6edf16b25a0ac3d20ed64a6a7563ebaa2f6fe47f6911b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p1 z) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3 x4, ((x3 = x1) ∧ (p2 x2 x3 x4)) → (∀ x5 x6, ((x5 = x1) ∧ (p2 x2 x5 x6)) → ((x3 = x5) ∧ (x4 = x6)))))) ↔
    (∀ x7 x8, (((p1 x7) ∧ (p0 x8)) → (∀ x9, (p2 x7 x8 x9) → (∀ x10, (p2 x7 x8 x10) → x10 = x9)))) := by grind

theorem r0e88d3ac71d4afbf0ad1d52e32511d742e80561882a3341a5c5448af83bb282b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) :
    ((∀ x1, (∃ x2, (p0 x2) ∧ (p1 x2 x1)) → (p2 x1)) ∧ (∀ x3, (∃ x4, (p1 x3 x4) ∧ (p3 x4)) → (p0 x3))) ↔
    (∀ x5 x6, (p1 x5 x6) → ((p0 x5) ∧ (p2 x6))) := by grind

theorem r0ecdb7fa6a1a9d5e3d18a3432b21883982d8439f6810bf575bec130df9f7fc33 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, (((p0 x1 x2)) → (¬ (∃ x3, ((x3 = x2) ∧ (p1 x1 x3))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (¬ (∃ x5, ((p0 x4 x5) ∧ (p1 x4 x5))))) := by grind

theorem r0f13a0cded6d28abdbf1fdc3a019c13767a77c8ccb9915ae7b170d8615b1a88e {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x y, p0 x y → p5 x) (_h1 : ∀ x y, p0 x y → p6 y) (_h2 : ∀ x, p1 x → (p6 x)) (_h3 : ∀ x, p2 x → (p7 x)) (_h4 : ∀ x y, p3 x y → p4 x) (_h5 : ∀ x y, p3 x y → p5 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p7 x → (p4 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p7 x)) (_h9 : ∀ x, p4 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (¬ (∃ x1, ((∃ x2, (p0 x1 x2) ∧ (p1 x2)) ∧ (∃ x3, (p2 x3) ∧ (p3 x3 x1))))) ↔
    (∀ x4, ((((p4 x4) ∧ (p2 x4))) → (¬ (∃ x5, ((∃ x6, (p3 x4 x6) ∧ (p0 x6 x5)) ∧ (p1 x5)))))) := by grind

theorem r0f7cd593ccdfafc571a830f73316b83d7b65161b9668447c072ad194999d4eec {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → ((p1 x1) ∨ (p2 x1)))) ∧ (∀ x2, (((p0 x2)) → ((p1 x2) → (¬ (p2 x2))))) ∧ (∀ x3, (((p0 x3)) → ((p2 x3) → (¬ (p1 x3)))))) ↔
    (∀ x4, (p0 x4) ↔ ((p1 x4) ∨ (p2 x4))) := by grind

theorem r1046f45d61c0a622af9ce9217074c984a45074041036003fca6a26833913d429 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p4 y) (_h4 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (∃ x3, ((p2 x1 x3) ∧ (x3 = x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, ((p2 x4 x5) ∧ (p1 x5))))) := by grind

theorem r106734b53121de1b574f7380a76a63be7650bb2588f84f65be682491e01289d7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p1 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p1 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p1 x) (_h6 : ∀ x y, p5 x y → p0 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3, (((p1 x3)) ∧ (((¬ (p2 x1)) ∧ (p3 x2 x1)) → ((p4 x2 x3) ∧ (p5 x3 x1))))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, ((p3 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p4 x4 x6) ∧ (p5 x6 x5))))) := by grind

theorem r109ee7f669bc087e6668d50edfb29a66e4b492c86309c742d5a1149fe20286b2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2 x3, (((p1 x2) ∧ (x3 = x1)) ∧ (p2 x2 x3)) → (∀ x4 x5, (((p1 x4) ∧ (x5 = x1)) ∧ (p2 x4 x5)) → ((x2 = x4) ∧ (x3 = x5)))))) ↔
    (∀ x6, (((p0 x6)) → (∀ x7, ((p1 x7) ∧ (p2 x7 x6)) → (∀ x8, ((p1 x8) ∧ (p2 x8 x6)) → x8 = x7)))) := by grind

theorem r10aca50e52ae4234ddf80f090b358e238b0640617b573d36a9ea1688b65f0c78 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → ((Walk (fun x3 x4 => (p2 x3 x4)) x2 x1) → (¬ (x1 = x2))))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem r10fec9e419623d08ca3e87224fea66ecbf8cae8fc6b8d408febe6144ee765200 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p2 x y → p0 x) (_h1 : ∀ x y, p2 x y → p1 y) (_h2 : ∀ x, p3 x → (p1 x)) (_h3 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) ∧ (p3 x2)) → (∀ x3, (((p2 x1 x3)) → (p3 x3)))))) ↔
    (∀ x4, (((∃ x5, (p2 x4 x5) ∧ (p3 x5))) → (∀ x6, (p2 x4 x6) → (p3 x6)))) := by grind

theorem r1142e224b74101cc61a46846518a69db80554adc22b7ae8f3ea73919c2efb7bc {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p1 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p1 x → ¬ p3 x) :
    ((∀ x1, (∃ x2, (p0 x1 x2) ∧ (p1 x2)) → (p2 x1)) ∧ (∀ x3, (((p3 x3)) → ((∃ x4, (p0 x3 x4) ∧ (p1 x4)) → (p2 x3))))) ↔
    (∀ x5 x6, (p0 x5 x6) → ((p2 x5) ∧ (p1 x6))) := by grind

theorem r118d063406377d966025096fcce96b3e5671250dbfcdfbee891dd0fdb035d8b1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    ((∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((p1 x2 x1) → (¬ (∃ x3, ((x3 = x1) ∧ (p2 x3))))))) ∧ (∀ x4, (((p0 x4)) → ((¬ (∃ x5, ((x5 = x4) ∧ (p2 x5)))) → (∃ x6, (((p0 x6)) ∧ (Walk (fun x7 x8 => (p1 x7 x8)) x6 x4))))))) ↔
    (∀ x9, (((p0 x9)) → ((p2 x9) ↔ (¬ (∃ x10, (p1 x10 x9)))))) := by grind [→ endpoints, ← Walk.edge]

theorem r118ee31b8f311345301ce7ce7d3779fa0efafc83f0838fb3b6206e1a31315f38 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) :
    ((∀ x1, (p0 x1) → ((p1 x1) ∧ ¬ (p2 x1))) ∧ (∀ x2, (p2 x2) → ((p1 x2) ∧ ¬ (p0 x2)))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p2 x3)))) := by grind

theorem r1199cb6e7d2d31a831dcb6fda2cc3b15ac2e9d4cb23b641ebfa1629e6942a1c7 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (∀ x3, ((p1 x1 x3) ∧ (p1 x2 x3)) → (∀ x4, ((p1 x1 x4) ∧ (p1 x2 x4)) → x4 = x3)))) ↔
    (∀ x5 x6 x7, (((p0 x5) ∧ (p1 x5 x6) ∧ (p1 x5 x7) ∧ (x6 ≠ x7)) → (¬ (∃ x8, (((p1 x8 x6) ∧ (p1 x8 x7)) ∧ ¬ (x8 = x5)))))) := by grind

theorem r11e3f81e902a8b7bcc1e6310ae94edae1ce5f1ea4b70a4bf367451e360e834eb {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2))))) ∧ (∀ x3 x4, (((p1 x3) ∧ (p1 x4)) → ((p2 x3 x4) → (p0 x3))))) ↔
    ((∀ x5, (((p0 x5)) → (∃ x6, (p2 x5 x6)))) ∧ (∀ x7, (((p3 x7)) → (¬ (∃ x8, (p2 x7 x8)))))) := by grind

theorem r1218d5b1e7b911d4b464d83f456218b7e825d2fbdb272650f4766fb71cd242d2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (∀ x3, (((p1 x3)) → (((p2 x3 x1) ∧ (p2 x3 x2)) → (x1 = x2)))))) ↔
    (∀ x4, (((p1 x4)) → (∀ x5, (p2 x4 x5) → (∀ x6, (p2 x4 x6) → x6 = x5)))) := by grind

theorem r1220b535fa478188a6b9311b94e36c08f196c4d717de264e438c963e2e080175 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p1 x y → p3 x) (_h2 : ∀ x y, p1 x y → p3 y) (_h3 : ∀ x, p2 x → (p3 x)) (_h4 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h5 : ∀ x, p4 x → (p3 x)) (_h6 : ∀ x, p0 x → ¬ p4 x) :
    (∀ x1, (((p0 x1)) → ((¬ (∀ x2, ((p1 x1 x2) ∧ (p2 x2)) ↔ False)) → (p2 x1)))) ↔
    (∀ x3, (((p0 x3)) → ((∃ x4, ((p1 x3 x4) ∧ (p2 x4))) → (p2 x3)))) := by grind

theorem r12427634e19a305d52b61d1d61600ef2d720c8a2a95167ccc2519582fbfb129c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p1 x → (p0 x ∨ p3 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p1 y) (_h4 : ∀ x, p3 x → (p1 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (¬ (Walk (fun x3 x4 => (p2 x3 x4)) x1 x1)))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p2 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem r1268ff8c4188790ead078919a364402f1be009214ab79a251350e2a09a9f91ea {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p5 y) (_h2 : ∀ x, p2 x → (p5 x)) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x2, ((p1 x1 x2) ∧ ¬ ((p2 x2) ∨ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p1 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r134a672eb33575e6100ab78bbc3dfdb0152c2bed5c3fae2e3e866f1ae680c929 {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p0 x y → p3 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → (p3 x)) (_h3 : ∀ x, p2 x → ¬ p3 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2))))) ∧ (∀ x4 x5, (((p3 x4) ∧ (p2 x5)) → ((p0 x4 x5) → (p1 x4))))) ↔
    ((∀ x6, (((p2 x6)) → (∃ x7, (p0 x7 x6)))) ∧ (∀ x8, (((p2 x8)) → (∀ x9, (p0 x9 x8) → (p1 x9))))) := by grind

theorem r138c205cb7120592207d048887346b72d5132923fa36c4eff369a1a2af311a90 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((p1 x1) ∧ (p2 x2)) → ((¬ (p2 x1)) ∧ (¬ (p1 x2)))))) ↔
    (¬ (∃ x3, ((p1 x3) ∧ (p2 x3)))) := by grind

theorem r139f8e57e587c1d7bcf7b181823873385f9287c5facfdcc6497a34395c9165f9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p6 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → (∃ x3, ((((p3 x1 x3) ∨ (p4 x1 x3))) ∧ (p5 x3 x2)))))) ↔
    (∀ x4 x5, (((p0 x4) ∧ ((p2 x4 x5) ∧ (p1 x5))) → (∃ x6, ((p3 x4 x6) ∨ (p4 x4 x6)) ∧ (p5 x6 x5)))) := by grind

theorem r13c0781373fa05a9af855ce58b4fcd7904a8a1492386cd8045cf60a4fcc14594 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x y z, p2 x y z → p1 x) (_h1 : ∀ x y z, p2 x y z → p0 y) (_h2 : ∀ x y z, p2 x y z → p3 z) (_h3 : ∀ x, p4 x → (p0 x)) (_h4 : ∀ x, p0 x → ¬ p1 x) (_h5 : ∀ x, p0 x → ¬ p3 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((∃ x3, (p2 x2 x1 x3) ∧ (p3 x3)) → (p4 x1)))) ↔
    (∀ x4, (∃ x5, (∃ x6, (p1 x6) ∧ (p2 x6 x4 x5)) ∧ (p3 x5)) → (p4 x4)) := by grind

theorem r14615cb9a4717d1487b9ec5a7baf376eb487388b28ba3d42852f84a998770c81 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p6 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    ((∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (((p2 x1 x2) → (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2))) ∨ (∃ x4, (p5 x1 x4) ∧ (p4 x4 x2))))) ∧ (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → ((p2 x5 x6) → ((∃ x7, (p3 x5 x7) ∧ (p4 x7 x6)) ∨ (∃ x8, (p5 x5 x8) ∧ (p4 x8 x6))))))) ↔
    (∀ x9 x10, (((p0 x9) ∧ ((p2 x9 x10) ∧ (p1 x10))) → (∃ x11, ((p3 x9 x11) ∨ (p5 x9 x11)) ∧ (p4 x11 x10)))) := by grind

theorem r14f0e8d4005936cf0c090086b1c2a170fa00ae934055c92728ee5eace63d09ca {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p3 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p3 x)) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (¬ (∃ x1, ((∃ x2, (p0 x2) ∧ (p1 x1 x2)) ∧ ¬ (p2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) → ((p2 x3) ∧ (p0 x4))) := by grind

theorem r14f47c040015e935311c004b376477b3d263fa3c340c52398f6e206e0b476860 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((p1 x1 x2) → (p1 x2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r1520626bdd53e64c7be1e2e72f31c7b4bfd12b964e6071af43f3546a6c224e0b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y z, p3 x y z → p0 x) (_h2 : ∀ x y z, p3 x y z → p2 y) (_h3 : ∀ x y z, p3 x y z → p0 z) (_h4 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x4, (p0 x4) ↔ (∃ x5, (p1 x5) ∧ (Walk (fun x1 x2 => (((p0 x1) ∧ (p0 x2)) ∧ (∃ x3, (((p2 x3)) ∧ (p3 x1 x3 x2))))) x5 x4))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (((p1 x7)) ∧ (Walk (fun x8 x9 => (((p0 x8) ∧ (p0 x9)) ∧ (∃ x10, (((p2 x10)) ∧ (p3 x8 x10 x9))))) x7 x6))))) := by grind [→ endpoints]

theorem r1547a6b9319e45371e8b52eb7f95f27882ed509c5df1503445b759e8492a0525 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x y, p1 x y → p2 x) (_h2 : ∀ x y, p1 x y → p2 y) (_h3 : ∀ x, p2 x → (p0 x ∨ p3 x)) (_h4 : ∀ x, p3 x → (p2 x)) (_h5 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (¬ (∃ x4, ((x4 = x1) ∧ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x4)))))) ↔
    (¬ (∃ x5, (((p0 x5)) ∧ (Walk (fun x6 x7 => (p1 x6 x7)) x5 x5)))) := by grind [→ endpoints]

theorem r157a2fcbbb88d4b05441278b3265fcdfd483efe765a923b0cc8f797187cb1653 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → (((¬ (x1 = x2)) ∧ (∃ x3, (p1 x2 x3) ∧ (p1 x3 x1)) ∧ (¬ (p1 x2 x1))) ↔ (p2 x2 x1)))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (p2 x4 x5) ↔ (((∃ x6, (p1 x4 x6) ∧ (p1 x6 x5)) ∧ ¬ (p1 x4 x5)) ∧ ¬ (x5 = x4))))) := by grind

theorem r15f2d40097001c37ec2755b71f01d67ad7153242891a3048a3523aa463a53191 {U : Type} (p0 : Nat → U → Prop) (p1 : Nat → U → Prop) (p2 : Nat → U → Prop) (_h0 : ∀ t : Nat, ∀ x, p0 t x → (p2 t x)) (_h1 : ∀ t : Nat, ∀ x, p1 t x → (p2 t x)) :
    (∀ x1 : Nat, 0 ≤ x1 → (∀ x2, ((((p0 x1 x2) ∧ (p1 x1 x2))) → (¬ (∃ x3, ((x3 = x2) ∧ (p1 (x1 + 1) x3))))))) ↔
    (∀ x4 : Nat, 0 ≤ x4 → (∀ x5, ((((p0 x4 x5) ∧ (p1 x4 x5))) → (¬ (p1 (x4 + 1) x5))))) := by grind

theorem r1605d1f735b3d43208086194cfd99b4b2789105924e033981f726faf0b8e8aca {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (_h0 : ∀ x, p2 x → (p1 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p0 y) (_h3 : ∀ x y, p4 x y → p0 x) (_h4 : ∀ x y, p4 x y → p1 y) (_h5 : ∀ x y, p5 x y → p0 x) (_h6 : ∀ x y, p5 x y → p1 y) (_h7 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (((¬ (p2 x2)) ∧ (¬ (∃ x3, (p3 x1 x3) ∧ (p4 x3 x2)))) → (¬ (p5 x1 x2))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, ((p5 x4 x5) ∧ ¬ (p2 x5)) → (∃ x6, (p3 x4 x6) ∧ (p4 x6 x5))))) := by grind

theorem r163c2f7a58d4a79187859eb0b22c174d8655aa0c3a71ccfb6b191c3655c4149b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p0 x) (_h4 : ∀ x y, p2 x y → p5 y) (_h5 : ∀ x y, p3 x y → p5 x) (_h6 : ∀ x y, p3 x y → p6 y) (_h7 : ∀ x, p5 x → ∃ y, p3 x y) (_h8 : ∀ x, p4 x → (p0 x ∨ p7 x)) (_h9 : ∀ x, p7 x → (p4 x)) (_h10 : ∀ x, p0 x → ¬ p7 x) (_h11 : ∀ x, p4 x → ¬ p5 x) (_h12 : ∀ x, p4 x → ¬ p6 x) (_h13 : ∀ x, p5 x → ¬ p6 x) :
    (∀ x1, (((p0 x1)) → (∀ x5 x6, (((p1 x1 x5) ∧ (p1 x1 x6)) ∧ (Walk (fun x2 x3 => (∃ x4, ((p2 x1 x2) ∧ (p3 x2 x4)) ∧ ((p2 x1 x3) ∧ (p3 x3 x4)))) x5 x6)) → (x5 = x6)))) ↔
    (∀ x7 x8 x9, (((p0 x7) ∧ (p1 x7 x8) ∧ (p1 x7 x9) ∧ (x8 ≠ x9)) → (¬ (Walk (fun x10 x11 => (∃ x12, ((p2 x7 x10) ∧ (p3 x10 x12)) ∧ ((p2 x7 x11) ∧ (p3 x11 x12)))) x9 x8)))) := by grind [→ endpoints]

theorem r16a011a4eec8f95a3c09883ae29c534368199c24b251732c4b44bddc55cf0cb5 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x, p1 x → (p4 x)) (_h2 : ∀ x y, p2 x y → p3 x) (_h3 : ∀ x y, p2 x y → p4 y) (_h4 : ∀ x, p3 x → ¬ p4 x) :
    (∀ x1, ((True) → ((p0 x1) → (∃ x2, (((p1 x2)) ∧ (p2 x1 x2)))))) ↔
    (∀ x3, (((p0 x3)) → (∃ x4, ((p2 x3 x4) ∧ (p1 x4))))) := by grind

theorem r16d3d87dd5726bceaeabdef0f5e47e210f5b59e6a519d37b4a308b9ad67212ce {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → (((p1 x1 x2) ∧ (p2 x1)) → (p2 x2)))) ↔
    (∀ x3, (((p0 x3)) → ((p2 x3) → (∀ x4, (p1 x3 x4) → (p2 x4))))) := by grind

theorem r16d98e449943be1855c981a60db3fdb829c65838f6b1e2713ba3884cb4c23541 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (∀ x1, (((p0 x1)) → (((∃ x2, (p1 x1 x2)) ∧ (p2 x1)) → (∀ x3, (p1 x1 x3) → (p2 x3))))) ↔
    (∀ x4, (((p0 x4)) → ((p2 x4) → (∀ x5, (p1 x4 x5) → (p2 x5))))) := by grind

theorem r16de6bc90c505423bdeea7870cb26831bb287db990e6ad11f7494267fc3af1be {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, ((∃ x2, (p0 x2) ∧ (p1 x2 x1)) ∧ (p2 x1)) ↔ (p2 x1)) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p0 x3) ∧ (p2 x4)) ∧ (∀ x4, (p2 x4) → (∃ x5, ((p0 x5) ∧ (p1 x5 x4))))) := by grind

theorem r16e108b3530bc6b3bfb8baf2ad5347ff610e8f2da25035d799a3ea2e81a7573d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (_h0 : ∀ x y, p2 x y → p1 x) (_h1 : ∀ x y, p2 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p1 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, ((x2 = x1) ∧ (∃ x3, (p1 x3) ∧ (p2 x3 x2)))))) ↔
    ((∀ x4 x5, (p2 x4 x5) → (p1 x4) ∧ (p0 x5)) ∧ (∀ x5, (p0 x5) → (∃ x6, ((p1 x6) ∧ (p2 x6 x5))))) := by grind

theorem r173cd7947fe63b7871d88119800d9d12e2e4904a69084d3751fa17211f4449bd {U : Type} (p0 : U → Prop) (p1 : U → U → U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p1 x y z → p0 x) (_h1 : ∀ x y z, p1 x y z → p5 y) (_h2 : ∀ x y z, p1 x y z → p2 z) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x y, p4 x y → p5 x) (_h6 : ∀ x y, p4 x y → p5 y) (_h7 : ∀ x, p0 x → ¬ p2 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (∃ x3, (p1 x1 x2 x3) ∧ (p2 x3))) → (∀ x4, (((p3 x4 x1)) → (p4 x4 x2))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p5 x6)) → ((∃ x7, (p1 x5 x6 x7) ∧ (p2 x7)) → (∀ x8 x9, ((p3 x8 x5) ∧ (x9 = x6)) → (p4 x8 x9))))) := by grind

theorem r17545f424f239b6ca3d98e681e92600f93ae0f28e9dfad9262278438e50394bb {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∃ x3, ((p1 x3) ∧ (p0 x3 x2)) ∧ (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3))) ∧ (∀ x1, (p1 x1) → (∃ x5, ((p2 x5) ∧ (p0 x1 x5))))) ∧ (∀ x6, (((p1 x6)) → (∃ x7, (p0 x6 x7))))) ↔
    ((∀ x8 x9, (p0 x8 x9) → (p1 x8) ∧ (p2 x9)) ∧ (∀ x9, (p2 x9) → (∃ x10, ((p1 x10) ∧ (p0 x10 x9)) ∧ (∀ x11, ((p1 x11) ∧ (p0 x11 x9)) → x11 = x10))) ∧ (∀ x8, (p1 x8) → (∃ x12, ((p2 x12) ∧ (p0 x8 x12))))) := by grind

theorem r176ad1d71b26f7d049d6fea36c0bdf301af2d08dc9bac7285ee735d8b882ea87 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p1 x)) (_h1 : ∀ x, p2 x → (p1 x)) :
    (∀ x1, (p0 x1) ↔ ((p1 x1) ∧ ¬ ((p2 x1) ∧ ¬ (p0 x1)))) ↔
    (∀ x2, (p1 x2) ↔ ((p0 x2) ∨ (p2 x2))) := by grind

theorem r1770739cf8392e80e75556a8d8f41b344fa95df0247fe9891a3df76c000e9ffe {U : Type} (p0 : U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p0 x y → p1 x) (_h1 : ∀ x y, p0 x y → p2 y) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (((∀ x1 x2, (p0 x1 x2) → (p1 x1) ∧ (p2 x2)) ∧ (∀ x2, (p2 x2) → (∀ x3, ((p1 x3) ∧ (p0 x3 x2)) → (∀ x4, ((p1 x4) ∧ (p0 x4 x2)) → x4 = x3)))) ∧ (∀ x5, (((p2 x5)) → (∃ x6, (((p1 x6)) ∧ (p0 x6 x5)))))) ↔
    (∀ x7, (((p2 x7)) → (∃ x8, (p0 x8 x7) ∧ (∀ x9, (p0 x9 x7) → x9 = x8)))) := by grind

theorem r178e937cadcfe2d8f46ba637ba4ae7ea447bec1bbd598df62dc42352b42de9e2 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → U → Prop) (p5 : U → U → Prop) (p6 : U → Prop) (_h0 : ∀ x, p1 x → (p6 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p6 y) (_h3 : ∀ x y, p3 x y → p0 x) (_h4 : ∀ x y, p3 x y → p6 y) (_h5 : ∀ x y, p4 x y → p0 x) (_h6 : ∀ x y, p4 x y → p0 y) (_h7 : ∀ x y, p5 x y → p0 x) (_h8 : ∀ x y, p5 x y → p0 y) (_h9 : ∀ x, p0 x → ¬ p6 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∃ x3 x4, (((p0 x3) ∧ (p0 x4)) ∧ (((p2 x1 x2) → ((p3 x3 x2) ∧ (p4 x1 x3))) ∨ ((p3 x4 x2) ∧ (p5 x1 x4))))))) ↔
    (∀ x5 x6, (((p0 x5) ∧ ((p2 x5 x6) ∧ (p1 x6))) → (∃ x7, ((p4 x5 x7) ∨ (p5 x5 x7)) ∧ (p3 x7 x6)))) := by grind

theorem r17a098dcf025bee53d4d7ff6a12defb473e9cd5c8330c6aa08e266aee86f3431 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (((p1 x1) ∨ (p2 x1)) ∧ (¬ ((p1 x1) ∧ (p2 x1)))))) ↔
    (∀ x2, (p0 x2) ↔ ((p2 x2) ∨ (p1 x2))) := by grind

theorem r180e124da4f8be0833c9e5af7286d9e9630c2e656f5136655676dcc1098cf615 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2)) → ((x1 = x2) → (¬ (p1 x1 x1))))) ↔
    (∀ x3, (((p0 x3)) → (¬ (p1 x3 x3)))) := by grind

theorem r180f15f9824c4b2325145ab20f7bbf5ac0ff7c29a0c0d9e117ab56b126a6ae82 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x y, p3 x y → p1 x) (_h4 : ∀ x y, p3 x y → p5 y) (_h5 : ∀ x, p1 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p4 x → (p5 x)) (_h8 : ∀ x, p5 x → (p0 x ∨ p4 x)) (_h9 : ∀ x, p0 x → ¬ p4 x) (_h10 : ∀ x, p1 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → ((p2 x1 x2) → ((p3 x2 x1) ∨ (∃ x3, (((p4 x3)) ∧ (p3 x2 x3))))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) → ((p4 x5) ∨ (x5 = x4))))) := by grind

theorem r1839055c83a2b37dcfb46f2e5a441513e9611c62b293b938aff2b154f81c5c3e {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (∃ x2, (p1 x1 x2)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (∃ x5, (((x5 = x3) ∧ (p1 x4 x5)) ∧ ¬ ((x5 = x3) ∧ (∃ x8, ((p0 x8) ∧ ¬ (x8 = x4)) ∧ (p1 x8 x5)))) ∧ (∀ x6, (((x6 = x3) ∧ (p1 x4 x6)) ∧ ¬ ((x6 = x3) ∧ (∃ x7, ((p0 x7) ∧ ¬ (x7 = x4)) ∧ (p1 x7 x6)))) → x6 = x5))))))) ↔
    ((∀ x9 x10, (p1 x9 x10) → (p0 x9) ∧ (p2 x10)) ∧ (∀ x10, (p2 x10) → (∃ x11, ((p0 x11) ∧ (p1 x11 x10)) ∧ (∀ x12, ((p0 x12) ∧ (p1 x12 x10)) → x12 = x11))) ∧ (∀ x9, (p0 x9) → (∃ x13, ((p2 x13) ∧ (p1 x9 x13))))) := by grind

theorem r1881b86c5ca5e4d454febd74fc4a780b1887683594d15b7b286f968d0076b605 {U : Type} (p0 : U → U → U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x y z, p0 x y z → p5 x) (_h1 : ∀ x y z, p0 x y z → p2 y) (_h2 : ∀ x y z, p0 x y z → p1 z) (_h3 : ∀ x, p3 x → (p2 x)) (_h4 : ∀ x y, p4 x y → p2 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p1 x → ¬ p2 x) (_h7 : ∀ x, p1 x → ¬ p5 x) (_h8 : ∀ x, p2 x → ¬ p5 x) :
    (∀ x1, (∃ x2, (∃ x3, (p0 x1 x2 x3) ∧ (p1 x3)) ∧ (p2 x2)) → (∃ x4, (p3 x4) ∧ (p4 x4 x1))) ↔
    (∀ x5, (((p5 x5)) → ((∃ x6 x7, (p0 x5 x6 x7)) → (∃ x8, ((p3 x8) ∧ (p4 x8 x5)))))) := by simp <;> grind

theorem r18bb562880caf90bcddb7c5a73b4e617e5fb51de0823b9ca1b15628a615c1559 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p3 x y → p0 x) (_h2 : ∀ x y, p3 x y → p2 y) (_h3 : ∀ x, p0 x → ¬ p2 x) :
    (∃ x1, (((p0 x1)) ∧ ((p1 x1) ∧ (∃ x2, (((p2 x2)) ∧ (p3 x1 x2)))))) ↔
    (∃ x3, (∃ x4, (p1 x4) ∧ (p3 x4 x3))) := by grind

theorem r18e76d21d7d6acdaccd90de18d21ee41a594b41c877819a7bcd13df8e2b59a0c {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x, p1 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p3 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p0 x → ¬ p3 x) :
    (∃ x1, (((p0 x1)) ∧ (∃ x2, (((p1 x2)) ∧ (p2 x2 x1))))) ↔
    (∃ x3, (∃ x4, (p1 x4) ∧ (p2 x4 x3))) := by grind

theorem r1904684ab1b7ebc35ce07e4378a5c43d138bdcd1b4f525d91b59a22a987846c5 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (¬ (∃ x1, (((p0 x1)) ∧ (∀ x2, (p1 x2 x1) ↔ False)))) ↔
    ((∀ x3 x4, (p1 x3 x4) → (p2 x3) ∧ (p0 x4)) ∧ (∀ x4, (p0 x4) → (∃ x5, ((p2 x5) ∧ (p1 x5 x4))))) := by grind

theorem r19630e3d564f21bbec55d6d7da72fe972208046fdd47ab92c2afc4154910acef {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p2 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → (∃ x2 x3, ((p1 x2 x3) ∧ ((p2 x2) ∧ (x3 = x1))) ∧ (∀ x4 x5, ((p1 x4 x5) ∧ ((p2 x4) ∧ (x5 = x1))) → ((x2 = x4) ∧ (x3 = x5)))))) ↔
    (∀ x6, (((p0 x6)) → (∃ x7, (p1 x7 x6) ∧ (∀ x8, (p1 x8 x6) → x8 = x7)))) := by grind

theorem r197bea7b063b35fc7142297a43d440fb9ec457d2a6e61795e5438fa81320159c {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p0 x2)) ∧ ((p1 x1 x2) ∧ (p2 x2))))) ↔
    (¬ (∃ x3, ((∃ x4, (p0 x4) ∧ (p1 x4 x3)) ∧ (p2 x3)))) := by grind

theorem r197c0a3431f3d065c8617b502daac5c7be09d69ee4e8af2e9c7d787e605a8001 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p1 x) (_h1 : ∀ x y z, p3 x y z → p0 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x2)) → (∀ x3, (((p2 x3)) ∧ (p3 x2 x1 x3)) → (∀ x4, (((p2 x4)) ∧ (p3 x2 x1 x4)) → x4 = x3)))) ↔
    (∀ x5 x6, (((p0 x5) ∧ (p1 x6)) → (∀ x7, (p3 x6 x5 x7) → (∀ x8, (p3 x6 x5 x8) → x8 = x7)))) := by grind

theorem r199e4d2c91f451903ef512e85ffb4f084045e635c7ff1aaffd305207d371039d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p0 y) (_h3 : ∀ x, p3 x → (p5 x)) (_h4 : ∀ x y, p4 x y → p0 x) (_h5 : ∀ x y, p4 x y → p5 y) (_h6 : ∀ x, p0 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → ((∃ x2, (((p1 x2)) ∧ (p2 x1 x2))) → (∃ x3, (((p3 x3)) ∧ (p4 x1 x3)))))) ↔
    (∀ x4 x5, (((p1 x4) ∧ (p2 x5 x4)) → (∃ x6, ((p4 x5 x6) ∧ (p3 x6))))) := by simp <;> grind

theorem r19db393ad4d50e6d7630288c711a08417b9cf17be1945154ae8cb0fa8b08153b {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → ((p1 x1 x2) → (p1 x2 x1)))) ↔
    (∀ x3 x4, (p1 x3 x4) ↔ (p1 x4 x3)) := by grind

theorem r1a477a9c53332b4fb5edccf16bcf1c1184d7401b7c98fec3d474da73f5824d0f {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p2 y) (_h2 : ∀ x, p0 x → ¬ p2 x) :
    ((∀ x1, (((p0 x1)) → (¬ (∀ x2, (p1 x1 x2) ↔ False)))) ∧ (∀ x3, (((p2 x3)) → (∃ x4, (((p0 x4)) ∧ (p1 x4 x3)) ∧ (∀ x5, (((p0 x5)) ∧ (p1 x5 x3)) → x5 = x4))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p2 x7)) ∧ (∀ x7, (p2 x7) → (∃ x8, ((p0 x8) ∧ (p1 x8 x7)) ∧ (∀ x9, ((p0 x9) ∧ (p1 x9 x7)) → x9 = x8))) ∧ (∀ x6, (p0 x6) → (∃ x10, ((p2 x10) ∧ (p1 x6 x10))))) := by grind

theorem r1a5d9d50a658c3d1be04e4dfc7cd5a207fc8338c23b81b9315c728931a288c07 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (p3 : U → U → U → Prop) (_h0 : ∀ x y z, p3 x y z → p0 x) (_h1 : ∀ x y z, p3 x y z → p1 y) (_h2 : ∀ x y z, p3 x y z → p2 z) (_h3 : ∀ x, p0 x → ¬ p1 x) (_h4 : ∀ x, p0 x → ¬ p2 x) (_h5 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1 x2 x3 x4, (((p0 x1) ∧ (p1 x2) ∧ (p2 x3) ∧ (p2 x4)) → (((p3 x1 x2 x3) ∧ (p3 x1 x2 x4)) → (x3 = x4)))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∀ x7, (p3 x6 x5 x7) → (∀ x8, (p3 x6 x5 x8) → x8 = x7)))) := by grind

theorem r1a5e861bbaeb094cdf04192c7ff108f0fcbc5728d940b021adb5c043e5aeb9c9 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((p0 x1)) → ((p1 x1) ↔ (¬ (p2 x1))))) ↔
    (∀ x2, (p0 x2) ↔ ((p1 x2) ∨ (p2 x2))) := by grind

theorem r1aab2b0c04f7193c963f6c807a217521679bbdb50afd8ee3e84c5df4e45c9fa1 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p3 y) (_h2 : ∀ x y, p2 x y → p0 x) (_h3 : ∀ x y, p2 x y → p3 y) (_h4 : ∀ x, p0 x → ¬ p3 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p0 x2) ∧ (x1 ≠ x2)) → ((∃ x3, ((p1 x1 x3) ∧ (p1 x2 x3))) → (¬ (∃ x4, ((p1 x1 x4) ∧ (p2 x2 x4))))))) ↔
    (∀ x5, (((p0 x5)) → (¬ (∃ x6, (((∃ x7, (p1 x5 x7) ∧ (p1 x6 x7)) ∧ ¬ (x6 = x5)) ∧ (∃ x8, (p1 x5 x8) ∧ (p2 x6 x8))))))) := by grind

theorem r1b37d88656aa44b9dab6cc99b52a11829c615e0676fb5c094c41e62b4dd8ff67 {U : Type} (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p0 x → (p4 x)) (_h1 : ∀ x y, p1 x y → p0 x) (_h2 : ∀ x y, p1 x y → p5 y) (_h3 : ∀ x y, p2 x y → p5 x) (_h4 : ∀ x y, p2 x y → p4 y) (_h5 : ∀ x, p5 x → ∃ y, p2 x y) (_h6 : ∀ x y z, p2 x y → p2 x z → y = z) (_h7 : ∀ x, p3 x → (p4 x)) (_h8 : ∀ x, p4 x → (p0 x ∨ p3 x)) (_h9 : ∀ x, p0 x → ¬ p3 x) (_h10 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1 x2, (((p0 x1) ∧ (p1 x1 x2)) → (∀ x3, (p2 x2 x3) → ((x3 = x1) ∨ (p3 x3))))) ↔
    (∀ x4, (((p0 x4)) → (∀ x5, (∃ x6, (p1 x4 x6) ∧ (p2 x6 x5)) → ((p3 x5) ∨ (x5 = x4))))) := by grind

theorem r1b495634b009d0767d186bcaa04f7c9aa4e57ae57bc8fa32a5226b526c54ace7 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p0 x → (p2 x)) (_h1 : ∀ x, p1 x → (p2 x)) :
    (¬ (∃ x1 x2, (((p0 x1) ∧ (p1 x2)) ∧ (x1 = x2)))) ↔
    (¬ (∃ x3, ((p0 x3) ∧ (p1 x3)))) := by grind

theorem r1b4df3efdf33ab2a8160544b47e7261920c1d7ccea85761cc8047a1064ccb82d {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (_h0 : ∀ x, p1 x → (p4 x)) (_h1 : ∀ x y, p2 x y → p4 x) (_h2 : ∀ x y, p2 x y → p5 y) (_h3 : ∀ x y, p3 x y → p5 x) (_h4 : ∀ x y, p3 x y → p0 y) (_h5 : ∀ x, p5 x → ∃ y, p3 x y) (_h6 : ∀ x y z, p3 x y → p3 x z → y = z) (_h7 : ∀ x, p0 x → ¬ p4 x) (_h8 : ∀ x, p0 x → ¬ p5 x) (_h9 : ∀ x, p4 x → ¬ p5 x) :
    (∀ x1, (((p0 x1)) → (∀ x2, (((p1 x2)) → (∃ x3, (((p2 x2 x3)) ∧ (∀ x4, (p3 x3 x4) ↔ (x4 = x1)))))))) ↔
    (∀ x5 x6, (((p1 x5) ∧ (p0 x6)) → (∃ x7, ((p2 x5 x7) ∧ (p3 x7 x6))))) := by grind

theorem r1b9a90eda4b9ebdc402a54c3c81115df2109b7d91a09ce45c6a23ecde89f5ce0 {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → Prop) (p4 : U → Prop) (_h0 : ∀ x, p0 x → (p3 x)) (_h1 : ∀ x y, p2 x y → p0 x) (_h2 : ∀ x y, p2 x y → p1 y) (_h3 : ∀ x, p3 x → (p0 x ∨ p4 x)) (_h4 : ∀ x, p4 x → (p3 x)) (_h5 : ∀ x, p0 x → ¬ p4 x) (_h6 : ∀ x, p1 x → ¬ p3 x) :
    (∀ x1, (((p0 x1)) → (∃ x2, (((p1 x2)) ∧ ((p2 x1 x2) ∧ (∀ x3, (((p1 x3)) → ((p2 x1 x3) → (x2 = x3))))))))) ↔
    (∀ x4, (((p0 x4)) → (∃ x5, (p2 x4 x5) ∧ (∀ x6, (p2 x4 x6) → x6 = x5)))) := by grind

theorem r1bcacbfd055b830b087d782782e2ea4449da08dd541ad3f2d8626daa672e8c2b {U : Type} (p0 : U → Prop) (p1 : U → Prop) (p2 : U → U → Prop) (p3 : U → U → Prop) (p4 : U → Prop) (p5 : U → Prop) (p6 : U → Prop) (p7 : U → Prop) (p8 : U → Prop) (_h0 : ∀ x, p0 x → (p5 x)) (_h1 : ∀ x, p1 x → (p5 x)) (_h2 : ∀ x y, p2 x y → p1 x) (_h3 : ∀ x y, p2 x y → p6 y) (_h4 : ∀ x y, p3 x y → p6 x) (_h5 : ∀ x y, p3 x y → p7 y) (_h6 : ∀ x, p4 x → (p7 x)) (_h7 : ∀ x, p5 x → (p1 x ∨ p8 x)) (_h8 : ∀ x, p8 x → (p5 x)) (_h9 : ∀ x, p1 x → ¬ p8 x) (_h10 : ∀ x, p5 x → ¬ p6 x) (_h11 : ∀ x, p5 x → ¬ p7 x) (_h12 : ∀ x, p6 x → ¬ p7 x) :
    (∀ x1 x2, ((((p0 x1) ∧ (p1 x1)) ∧ (p2 x1 x2)) → (¬ (∃ x3, ((p3 x2 x3) ∧ (p4 x3)))))) ↔
    (∀ x4, ((((p1 x4) ∧ (p0 x4))) → (¬ (∃ x5, ((∃ x6, (p2 x4 x6) ∧ (p3 x6 x5)) ∧ (p4 x5)))))) := by grind

end Certified
