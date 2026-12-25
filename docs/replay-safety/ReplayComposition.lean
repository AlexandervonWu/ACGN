/-! Sufficient conditions for combining independently checked predicate comparisons. -/

/- Paired universal blocks, arbitrary assignment domains and parameters. -/
namespace NestedReplay

variable {Ω X Y : Type}

structure Block (Ω X Y : Type) where
  outer : Ω → X → Prop
  residual : Ω → X → Prop
  inner : Ω → X → Y → Prop
  matrix : Ω → X → Y → Prop

def body (s : Block Ω X Y) (w : Ω) : Prop :=
  ∀ x, s.outer w x → s.residual w x ∧ ∀ y, s.inner w x y → s.matrix w x y

def ordinary (s : Block Ω X Y) (w : Ω) (x : X) : Prop :=
  s.outer w x → s.residual w x

def guarded (s : Block Ω X Y) (w : Ω) (x : X) (y : Y) : Prop :=
  s.outer w x ∧ s.inner w x y → s.matrix w x y

theorem split (s : Block Ω X Y) (w : Ω) :
    body s w ↔ (∀ x, ordinary s w x) ∧ (∀ x y, guarded s w x y) := by
  constructor
  · exact fun h => ⟨fun x hx => (h x hx).1, fun x y hxy => (h x hxy.1).2 y hxy.2⟩
  · exact fun h x hx => ⟨h.1 x hx, fun y hy => h.2 x y ⟨hx, hy⟩⟩

theorem paired (a b : Block Ω X Y) (w : Ω)
    (res : ∀ x, ordinary a w x ↔ ordinary b w x)
    (mat : ∀ x y, guarded a w x y ↔ guarded b w x y) :
    body a w ↔ body b w := by
  rw [split, split]
  exact and_congr (forall_congr' res) (forall_congr' (fun x => forall_congr' (mat x)))

/-- Ω may encode a model together with its original formal assignment.
    X and Y may be arbitrary products of elements. Neither needs to be inhabited. -/
theorem no_difference (valid : Ω → Prop) (a b : Block Ω X Y)
    (res : ¬ ∃ w x, valid w ∧ ¬ (ordinary a w x ↔ ordinary b w x))
    (mat : ¬ ∃ w x y, valid w ∧ ¬ (guarded a w x y ↔ guarded b w x y)) :
    ¬ ∃ w, valid w ∧ ¬ (body a w ↔ body b w) := by
  rintro ⟨w, hw, hn⟩
  apply hn
  apply paired
  · exact fun x => Classical.byContradiction fun h => res ⟨w, x, hw, h⟩
  · exact fun x y => Classical.byContradiction fun h => mat ⟨w, x, y, hw, h⟩

/-- Moving any selected conjunct between left and right residual lists. -/
theorem isolate (l r : List Prop) (q : Prop) :
    (∀ p ∈ l ++ q :: r, p) ↔ (∀ p ∈ l ++ r, p) ∧ q := by
  simp only [List.mem_append, List.mem_cons]
  constructor
  · intro h
    exact ⟨fun p hp => h p (Or.imp_right Or.inr hp), h q (.inr (.inl rfl))⟩
  · rintro ⟨h, hq⟩ p (hp | rfl | hp)
    · exact h p (.inl hp)
    · exact hq
    · exact h p (.inr hp)

#print axioms no_difference
#print axioms isolate
end NestedReplay

namespace UniversalConjunction

variable {W I J U : Type} {X : I → Type} {Y : J → Type}

/-- Different clauses may quantify unrelated spaces of admissible assignments.
    An ordinary conjunct uses Unit and the always-true guard. -/
def whole (D P : (i : I) → X i → Prop) : Prop :=
  ∀ i x, D i x → P i x

def lifted (read : (i : I) → U → X i) (D P : (i : I) → X i → Prop) (u : U) : Prop :=
  ∀ i, D i (read i u) → P i (read i u)

def covers (read : (i : I) → U → X i) (D : (i : I) → X i → Prop) : Prop :=
  ∀ i x, D i x → ∃ u, read i u = x

theorem distribute (read : (i : I) → U → X i) (D P : (i : I) → X i → Prop)
    (h : covers read D) :
    whole D P ↔ ∀ u, lifted read D P u := by
  constructor
  · exact fun f u i => f i (read i u)
  · intro f i x hx
    obtain ⟨u,rfl⟩ := h i x hx
    exact f u i hx

theorem no_difference (valid : W → Prop)
    (a : (i : I) → U → X i) (b : (j : J) → U → Y j)
    (D P : W → (i : I) → X i → Prop) (E Q : W → (j : J) → Y j → Prop)
    (left : ∀ w, valid w → covers a (D w)) (right : ∀ w, valid w → covers b (E w))
    (checked : ¬ ∃ w u, valid w ∧ ¬ (lifted a (D w) (P w) u ↔ lifted b (E w) (Q w) u)) :
    ¬ ∃ w, valid w ∧ ¬ (whole (D w) (P w) ↔ whole (E w) (Q w)) := by
  rintro ⟨w,hw,hn⟩
  apply hn
  rw [distribute a _ _ (left w hw), distribute b _ _ (right w hw)]
  apply forall_congr'
  exact fun u => Classical.byContradiction fun h => checked ⟨w,u,hw,h⟩

/-- For every arity, including zero, a prefix can be extended to an ambient
    tuple of any greater length. The padding value need not be admissible
    inside any individual guard. -/
def readPrefix {A : Type} {m n : Nat} (h : m ≤ n) (u : Fin n → A) : Fin m → A :=
  fun i => u (Fin.castLE h i)

theorem prefix_surjective {A : Type} {m n : Nat} (padding : A) (h : m ≤ n)
    (x : Fin m → A) : ∃ u : Fin n → A, readPrefix h u = x := by
  refine ⟨fun j => if hj : j.val < m then x ⟨j.val,hj⟩ else padding, ?_⟩
  funext i
  simp [readPrefix, i.isLt]

theorem prefix_coverage {A : Type} {n : Nat} (padding : A) (arity : I → Nat)
    (h : ∀ i, arity i ≤ n) (D : (i : I) → (Fin (arity i) → A) → Prop) :
    covers (fun i => readPrefix (A := A) (h i)) D :=
  fun i x _ => prefix_surjective padding (h i) x

#print axioms no_difference
#print axioms prefix_coverage
end UniversalConjunction

namespace ReplayDisjunction
variable {W I L R : Type}

/-- A reindexing may reorder branches, repeat them or share their implementation. -/
theorem reindex (f : L → I) (cover : ∀ i, ∃ l, f l = i)
    (p : L → Prop) (q : I → Prop) (agree : ∀ l, p l ↔ q (f l)) :
    (∃ l, p l) ↔ ∃ i, q i := by
  constructor
  · rintro ⟨l, h⟩
    exact ⟨f l, (agree l).mp h⟩
  · rintro ⟨i, h⟩
    obtain ⟨l,rfl⟩ := cover i
    exact ⟨l, (agree l).mpr h⟩

/-- World predicates can encode facts and optional parameter constraints.
    No shape, cardinality or disjointness assumption on alternatives is needed. -/
theorem no_difference (valid : W → Prop) (A : W → L → Prop) (B : W → R → Prop)
    (source candidate : W → I → Prop)
    (a : L → I) (b : R → I)
    (left : ∀ i, ∃ l, a l = i) (right : ∀ i, ∃ r, b r = i)
    (src : ∀ w l, A w l ↔ source w (a l))
    (dst : ∀ w r, B w r ↔ candidate w (b r))
    (checked : ∀ i, ¬ ∃ w, valid w ∧ ¬ (source w i ↔ candidate w i)) :
    ¬ ∃ w, valid w ∧ ¬ ((∃ l, A w l) ↔ (∃ r, B w r)) := by
  rintro ⟨w, hw, hn⟩
  apply hn
  rw [reindex a left _ _ (src w), reindex b right _ _ (dst w)]
  apply exists_congr
  intro i
  exact Classical.byContradiction fun h => checked i ⟨w, hw, h⟩

#print axioms no_difference
end ReplayDisjunction
