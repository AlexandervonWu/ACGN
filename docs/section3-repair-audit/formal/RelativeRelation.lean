import Phase5SourceRules

/- In Alloy, reflexive closure adds identity only on the universe of the
   state in which the operator is evaluated. Edges may refer to other states. -/
namespace RelativeRelation

def star (u : Rel α) (r : BinaryRel α α) (x y : α) : Prop :=
  (x = y ∧ u x) ∨ transitiveClosure r x y

theorem star_transitive {u : Rel α} {r : BinaryRel α α} {x y z : α}
    (p : star u r x y) (q : star u r y z) : star u r x z := by
  rcases p with ⟨rfl, _⟩ | path
  · exact q
  rcases q with ⟨rfl, _⟩ | suffix
  · exact Or.inr path
  · exact Or.inr (positive_path_transitive path suffix)

end RelativeRelation
