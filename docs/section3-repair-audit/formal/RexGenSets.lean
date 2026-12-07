import RelativeRelation

/-! Wang, Sullivan, Koukoutos, Marinov and Khurshid (ABZ 2018), Tables 1–2.
The set carrier can be any fixed-width tuple type. Binary closures use the
same positive-path semantics as the production rule catalog. -/
namespace RexGenSets

/-- An enclosing union already restores every removed tuple. The retained
    union may have other operands containing some of the removed tuples. -/
theorem restore_removed_union (a b rest : Rel α) (h : subset b rest) :
    union (difference a b) rest = union a rest := by
  funext t
  apply propext
  by_cases h₁ : a t <;> by_cases h₂ : b t <;> by_cases h₃ : rest t <;>
    simp_all [difference, union, subset]

/-- Remove a covered summand of the minuend, also in a larger union. -/
theorem subtract_union_member (a b c : Rel α) (h : subset b c) :
    difference (union a b) c = difference a c := by
  funext t
  apply propext
  by_cases h₁ : a t <;> by_cases h₂ : b t <;> by_cases h₃ : c t <;>
    simp_all [difference, union, subset]

/-- When the left side already lies in a factor of the right side, that factor
    can be dropped. This includes the common-intersection subtraction row. -/
theorem drop_known_intersection (a b c : Rel α) (h : subset a b) :
    difference a (intersection b c) = difference a c := by
  funext t
  apply propext
  by_cases h₁ : a t <;> by_cases h₂ : b t <;> by_cases h₃ : c t <;>
    simp_all [difference, intersection, subset]

theorem subtract_disjoint_difference (a b : Rel α) :
    difference a (difference b a) = a := by
  funext t
  apply propext
  by_cases ha : a t <;> simp [difference, ha]

/-- Table 2.6. -/
theorem positive_subset_reflexive (current : Rel α) (r : BinaryRel α α) :
    ∀ x y, transitiveClosure r x y → RelativeRelation.star current r x y :=
  fun _ _ h => Or.inr h

/-- The leaf and binary induction cases for Table 2.7, with arbitrary join
    bracketing and at least one occurrence of the same binary relation. -/
theorem edge_subset_positive (r : BinaryRel α α) :
    ∀ x y, r x y → transitiveClosure r x y :=
  fun _ _ h => .single h

theorem join_subset_positive (r a b : BinaryRel α α)
    (ha : ∀ x y, a x y → transitiveClosure r x y)
    (hb : ∀ x y, b x y → transitiveClosure r x y) :
    ∀ x y, relationJoin a b x y → transitiveClosure r x y := by
  rintro x y ⟨middle, h₁, h₂⟩
  exact positive_path_transitive (ha _ _ h₁) (hb _ _ h₂)

/-- Table 2.8 uses a singleton. The upper cardinality bound suffices even when
    the unary relation is empty. -/
theorem diagonal_subset_reflexive (current c : Rel α) (r : BinaryRel α α)
    (hc : atMostOne c) (present : subset c current) :
    ∀ x y, relationProduct c c (x, y) → RelativeRelation.star current r x y :=
  fun x y ⟨hx, hy⟩ => Or.inl ⟨hc x y hx hy, present x hx⟩

/-- A singleton in a different state can contain an atom absent from the
    current identity, even with no edges at all. -/
theorem stale_diagonal_counterexample :
    ¬ RelativeRelation.star (fun _ : Unit => False) (fun _ _ : Unit => False) () () := by
  rintro (⟨_, h⟩ | path)
  · exact h
  · cases path with
    | single h => exact h
    | tail _ h => exact h

end RexGenSets
