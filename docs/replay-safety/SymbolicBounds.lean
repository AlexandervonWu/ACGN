/-!
An additional symbolic bound is redundant when every world admitted by the
ordinary declarations already satisfies it. Ordinary declarations remain
in force for both context and difference queries.
-/
namespace ReplaySafety.SymbolicBounds

/-- A field defined by a union of arbitrary terms stays within the declared
    bound if the bound holds separately for each contributing term. -/
theorem union_bound {World Term Tuple : Type}
    (ordinary : World → Prop)
    (field upper : World → Tuple → Prop)
    (contributes : World → Term → Tuple → Prop)
    (definition : ∀ w, ordinary w → ∀ t, field w t ↔ ∃ i, contributes w i t)
    (typed : ∀ w, ordinary w → ∀ i t, contributes w i t → upper w t) :
    ∀ w, ordinary w → ∀ t, field w t → upper w t := by
  intro w hw t ht
  obtain ⟨i, hi⟩ := (definition w hw t).mp ht
  exact typed w hw i t hi

/-- Omitting a redundant family of bounds preserves every solution,
    even if the bounds depend on other relations of the same world. -/
theorem world_iff {World Index : Type}
    (ordinary : World → Prop) (bound : World → Index → Prop)
    (implied : ∀ w, ordinary w → ∀ i, bound w i)
    (query : World → Prop) (w : World) :
    (ordinary w ∧ (∀ i, bound w i) ∧ query w) ↔ (ordinary w ∧ query w) := by
  constructor
  · exact fun h => ⟨h.1, h.2.2⟩
  · exact fun h => ⟨h.1, implied w h.1, h.2⟩

/-- Applies both to context feasibility and to a counterexample search. -/
theorem query_iff {World Index : Type}
    (ordinary : World → Prop) (bound : World → Index → Prop)
    (implied : ∀ w, ordinary w → ∀ i, bound w i)
    (query : World → Prop) :
    (∃ w, ordinary w ∧ (∀ i, bound w i) ∧ query w) ↔
    (∃ w, ordinary w ∧ query w) :=
  exists_congr (world_iff ordinary bound implied query)

end ReplaySafety.SymbolicBounds
