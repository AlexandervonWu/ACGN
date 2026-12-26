import Std

/-! A sufficient test for conjunctions of independently scoped witnesses.
    A world includes the original formal assignment. A slot may be a product
    of relations. Complete guards retain arrow multiplicities, dependent
    restrictions and any explicit call conditions in their original world. -/
namespace ReplaySafety.ComponentReplay

variable {W I J K : Type} {X : K → Type}

/-- The choices are independent. They are never identified across conjuncts. -/
theorem independent (P : (k : K) → X k → Prop) :
    (∀ k, ∃ x, P k x) ↔ ∃ f : (k : K) → X k, ∀ k, P k (f k) := by
  constructor
  · intro h
    exact ⟨fun k => Classical.choose (h k), fun k => Classical.choose_spec (h k)⟩
  · rintro ⟨f,h⟩ k
    exact ⟨f k, h k⟩

/-- The alignment may reorder a family. All source and candidate occurrences
    must be covered. A checked edge has its own carrier and two independent
    eligibility tests. There is no assumption of equal or inhabited guards. -/
theorem no_difference
    (valid ordinary candidate : W → Prop)
    (left : W → I → Prop) (right : W → J → Prop)
    (src : K → I) (dst : K → J)
    (allSrc : ∀ i, ∃ k, src k = i) (allDst : ∀ j, ∃ k, dst k = j)
    (A P B Q : W → (k : K) → X k → Prop)
    (encodeLeft : ∀ w k, valid w → (left w (src k) ↔ ∃ x, A w k x ∧ P w k x))
    (encodeRight : ∀ w k, valid w → (right w (dst k) ↔ ∃ x, B w k x ∧ Q w k x))
    (ordinaryChecked : ¬ ∃ w, valid w ∧ ¬ (ordinary w ↔ candidate w))
    (edgeChecked : ∀ k, ¬ ∃ w x, valid w ∧ ¬ ((A w k x ∧ P w k x) ↔ (B w k x ∧ Q w k x))) :
    ¬ ∃ w, valid w ∧ ¬ ((ordinary w ∧ ∀ i, left w i) ↔ (candidate w ∧ ∀ j, right w j)) := by
  rintro ⟨w,hw,hne⟩
  apply hne
  have hOrd : ordinary w ↔ candidate w :=
    Classical.byContradiction fun h => ordinaryChecked ⟨w,hw,h⟩
  have hp (k : K) : left w (src k) ↔ right w (dst k) := by
    rw [encodeLeft w k hw, encodeRight w k hw]
    apply exists_congr
    exact fun x => Classical.byContradiction fun h => edgeChecked k ⟨w,x,hw,h⟩
  apply and_congr hOrd
  constructor
  · intro h j
    obtain ⟨k,rfl⟩ := allDst j
    exact (hp k).mp (h (src k))
  · intro h i
    obtain ⟨k,rfl⟩ := allSrc i
    exact (hp k).mpr (h (dst k))

/-- A pointwise difference alone gives no inequality of existential claims. -/
theorem inconclusive {Y : Type} (x y : Y) (h : x ≠ y) :
    ((∃ z, z = x) ↔ (∃ z, z = y)) ∧ ∃ z, ¬ (z = x ↔ z = y) := by
  exact ⟨⟨fun _ => ⟨y,rfl⟩,fun _ => ⟨x,rfl⟩⟩,x,fun he => h (he.mp rfl)⟩

#print axioms independent
#print axioms no_difference
#print axioms inconclusive
end ReplaySafety.ComponentReplay

namespace ReplaySafety.ComponentReplay
variable {W I U : Type} {Y : I → Type}

/-- Independent sibling witnesses may be grouped before comparing them with
    a packed prefix whose matrix may refer to every witness. All original
    admissibility conditions stay in the two predicates. The common carrier
    may encode the witness vector in a different order on each side. -/
theorem packed_difference
    (valid ordinary : W → Prop) (L : W → (i : I) → Y i → Prop)
    (R : W → U → Prop) (decode : U → (i : I) → Y i)
    (covers : ∀ f, ∃ u, decode u = f)
    (checked : ¬ ∃ w u, valid w ∧ ¬ ((ordinary w ∧ ∀ i, L w i (decode u i)) ↔ R w u)) :
    ¬ ∃ w, valid w ∧ ¬ ((ordinary w ∧ ∀ i, ∃ x, L w i x) ↔ ∃ u, R w u) := by
  rintro ⟨w,hw,hn⟩
  apply hn
  have hi (u : U) : (ordinary w ∧ ∀ i, L w i (decode u i)) ↔ R w u :=
    Classical.byContradiction fun h => checked ⟨w,u,hw,h⟩
  constructor
  · rintro ⟨hord,hs⟩
    obtain ⟨f,hf⟩ := (independent (L w)).mp hs
    obtain ⟨u,rfl⟩ := covers f
    exact ⟨u,(hi u).mp ⟨hord,hf⟩⟩
  · rintro ⟨u,hu⟩
    obtain ⟨hord,h⟩ := (hi u).mpr hu
    exact ⟨hord,fun i => ⟨decode u i,h i⟩⟩

#print axioms packed_difference
end ReplaySafety.ComponentReplay
