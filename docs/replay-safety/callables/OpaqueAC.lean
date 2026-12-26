import Std

/-! Opaque atom keys include exact parser-resolved declaration identity and
    ordered arguments. A world includes the entire interpretation, bindings
    and solver options. Positive and negative observations can be unrelated.
    Neither definedness, totality nor duality is assumed by the AC law. -/
namespace ReplaySafety.OpaqueAC

variable {A W B : Type}

/-- A conjunction reads all positive observations. Its negative observation
    reads a disjunction of the negative ones. Disjunction is dual. -/
def observe (all : Bool) (p : A → Prop) (xs : List A) : Prop :=
  if all then ∀ a ∈ xs, p a else ∃ a ∈ xs, p a

def readings (conj : Bool) (positive negative : W → A → Prop) (w : W) (xs : List A) :
    Prop × Prop :=
  (observe conj (positive w) xs, observe (!conj) (negative w) xs)

/-- Flattening same-head operands does not alter their interpretation. -/
theorem concatenate (conj : Bool) (p : A → Prop) (xs ys : List A) :
    observe conj p (xs ++ ys) ↔
      if conj then observe conj p xs ∧ observe conj p ys
      else observe conj p xs ∨ observe conj p ys := by
  cases conj <;> simp [observe, List.mem_append]
  · constructor
    · rintro ⟨a,h | h,ha⟩
      · exact .inl ⟨a,h,ha⟩
      · exact .inr ⟨a,h,ha⟩
    · rintro (⟨a,h,ha⟩ | ⟨a,h,ha⟩)
      · exact ⟨a,.inl h,ha⟩
      · exact ⟨a,.inr h,ha⟩
  · constructor
    · exact fun h => ⟨fun a ha => h a (.inl ha), fun a ha => h a (.inr ha)⟩
    · rintro ⟨l,r⟩ a (h|h)
      · exact l a h
      · exact r a h

theorem permutes {xs ys : List A} (h : xs.Perm ys) (p : A → Prop) (conj : Bool) :
    observe conj p xs ↔ observe conj p ys := by
  unfold observe
  simp only [h.mem_iff]

/-- Any continuation consuming both readings receives identical inputs,
    including under an enclosing negation. -/
theorem contextual {xs ys : List A} (h : xs.Perm ys) (conj : Bool)
    (p n : W → A → Prop) (w : W) (k : Prop × Prop → B) :
    k (readings conj p n w xs) = k (readings conj p n w ys) := by
  unfold readings
  rw [propext (permutes h (p w) conj), propext (permutes h (n w) (!conj))]

/-- Even a definedness flag observed separately is invariant. -/
theorem safe_iff {xs ys : List A} (h : xs.Perm ys) (noOverflow : W → A → Prop) (w : W) :
    (∀ a ∈ xs, noOverflow w a) ↔ ∀ a ∈ ys, noOverflow w a :=
  permutes h (noOverflow w) true

/-- This extra conclusion needs consistency, unlike contextual equality.
    It suffices that at a safe world the two readings never both hold. -/
theorem no_cross {xs ys : List A} (h : xs.Perm ys) (conj : Bool)
    (p n safe : W → A → Prop) (w : W)
    (noOverflow : ∀ a ∈ xs, safe w a)
    (consistent : ∀ a, safe w a → p w a → n w a → False) :
    ¬ ((observe conj (p w) xs ∧ observe (!conj) (n w) ys) ∨
       (observe conj (p w) ys ∧ observe (!conj) (n w) xs)) := by
  rw [← permutes h (p w) conj, ← permutes h (n w) (!conj), or_self]
  cases conj
  · rintro ⟨⟨a,ha,hp⟩,hn⟩
    exact consistent a (noOverflow a ha) hp (hn a ha)
  · rintro ⟨hp,⟨a,ha,hn⟩⟩
    exact consistent a (noOverflow a ha) (hp a ha) hn

#print axioms concatenate
#print axioms permutes
#print axioms contextual
#print axioms safe_iff
#print axioms no_cross
end ReplaySafety.OpaqueAC
