import RelativeRelation

/- General relational identities. Domains and ranges may have different atom types.
   On an Alloy trace, u denotes the universe at the state of the star operator. -/
namespace RelationalAlgebra

def included (a b : BinaryRel α β) := ∀ x y, a x y → b x y

def transitive (r : BinaryRel α α) := ∀ {x y z}, r x y → r y z → r x z

theorem intersect_star (u : Rel α) (r observed : BinaryRel α α)
    (diagonal : ∀ x, observed x x → u x → transitiveClosure r x x) :
    (fun x y => observed x y ∧ RelativeRelation.star u r x y) =
    (fun x y => observed x y ∧ transitiveClosure r x y) := by
  funext x y
  apply propext
  constructor
  · rintro ⟨h, ⟨rfl, hu⟩ | p⟩
    · exact ⟨h, diagonal _ h hu⟩
    · exact ⟨h, p⟩
  · rintro ⟨h, p⟩
    exact ⟨h, Or.inr p⟩

theorem converse_subrelation_diagonal (r s : BinaryRel α α) (h : included s r) :
    ∀ x, converseBinary s x x → transitiveClosure r x x :=
  fun x edge => .single (h x x edge)

private theorem lift_path (u : Rel α) {a b : BinaryRel α α}
    (h : ∀ x y, a x y → RelativeRelation.star u b x y) :
    ∀ x y, RelativeRelation.star u a x y → RelativeRelation.star u b x y := by
  intro x y reachable
  rcases reachable with diag | path
  · exact Or.inl diag
  · induction path with
    | single edge => exact h _ _ edge
    | tail _ edge ih => exact RelativeRelation.star_transitive ih (h _ _ edge)

/-- Relations which differ only on the available identity have the same star. -/
theorem star_agree_off_diagonal (u : Rel α) (a b : BinaryRel α α)
    (agree : ∀ x y, ¬(x = y ∧ u x) → (a x y ↔ b x y)) :
    RelativeRelation.star u a = RelativeRelation.star u b := by
  funext x y
  apply propext
  constructor
  · apply lift_path
    intro i j edge
    by_cases diag : i = j ∧ u i
    · exact Or.inl diag
    · exact Or.inr (.single ((agree i j diag).mp edge))
  · apply lift_path
    intro i j edge
    by_cases diag : i = j ∧ u i
    · exact Or.inl diag
    · exact Or.inr (.single ((agree i j diag).mpr edge))

theorem star_union_subidentity (u : Rel α) (r d : BinaryRel α α)
    (hd : included d (fun x y => x = y ∧ u x)) :
    RelativeRelation.star u (fun x y => r x y ∨ d x y) = RelativeRelation.star u r := by
  apply star_agree_off_diagonal
  intro x y off
  exact ⟨fun h => h.elim id (fun edge => (off (hd x y edge)).elim), Or.inl⟩

theorem star_remove_subidentity (u : Rel α) (r d : BinaryRel α α)
    (hd : included d (fun x y => x = y ∧ u x)) :
    RelativeRelation.star u (fun x y => r x y ∧ ¬d x y) = RelativeRelation.star u r := by
  apply star_agree_off_diagonal
  intro x y off
  exact ⟨And.left, fun edge => ⟨edge, fun loop => off (hd x y loop)⟩⟩

theorem star_subidentity (u : Rel α) (d : BinaryRel α α)
    (hd : included d (fun x y => x = y ∧ u x)) :
    RelativeRelation.star u d = (fun x y => x = y ∧ u x) := by
  funext x y
  apply propext
  constructor
  · rintro (diag | path)
    · exact diag
    · induction path with
      | single edge => exact hd _ _ edge
      | tail _ edge ih => exact ⟨ih.1.trans (hd _ _ edge).1, ih.2⟩
  · exact Or.inl

theorem star_add_diagonal (u : Rel α) (a b : BinaryRel α α) (hab : included a b)
    (hba : ∀ x y, b x y → a x y ∨ (x = y ∧ u x)) :
    RelativeRelation.star u b = RelativeRelation.star u a := by
  funext x y
  apply propext
  constructor
  · apply lift_path
    intro p q h
    exact (hba p q h).elim (fun edge => Or.inr (.single edge)) Or.inl
  · apply lift_path
    exact fun p q edge => Or.inr (.single (hab p q edge))

theorem star_difference (u : Rel α) (r removed : BinaryRel α α) :
    RelativeRelation.star u (fun x y => RelativeRelation.star u r x y ∧ ¬removed x y) =
    RelativeRelation.star u (fun x y => transitiveClosure r x y ∧ ¬removed x y) := by
  apply star_add_diagonal
  · exact fun _ _ e => ⟨Or.inr e.1, e.2⟩
  · rintro x y ⟨h | h, miss⟩
    · exact Or.inr h
    · exact Or.inl ⟨h, miss⟩

theorem star_union_identity (u : Rel α) (r : BinaryRel α α) :
    RelativeRelation.star u (fun x y => r x y ∨ (x = y ∧ u x)) = RelativeRelation.star u r :=
  star_union_subidentity u r _ (fun _ _ h => h)

theorem star_remove_identity (u : Rel α) (r : BinaryRel α α) :
    RelativeRelation.star u (fun x y => r x y ∧ ¬(x = y ∧ u x)) = RelativeRelation.star u r :=
  star_remove_subidentity u r _ (fun _ _ h => h)

theorem closure_of_transitive (r : BinaryRel α α) (ht : transitive r) :
    transitiveClosure r = r := by
  funext x y
  apply propext
  constructor
  · intro path
    induction path with
    | single edge => exact edge
    | tail _ edge ih => exact ht ih edge
  · exact PositivePath.single

theorem intersection_transitive (r s : BinaryRel α α) (hr : transitive r) (hs : transitive s) :
    transitive (fun x y => r x y ∧ s x y) :=
  fun p q => ⟨hr p.1 q.1, hs p.2 q.2⟩

theorem long_paths_transitive (r : BinaryRel α α) : transitive (relationJoin r (transitiveClosure r)) := by
  rintro _ _ _ ⟨_, first, rest⟩ ⟨_, next, last⟩
  exact ⟨_, first, positive_path_transitive (.tail rest next) last⟩

/-- A semijoin on an image of a superrelation retains every incident row.
    The relation can be heterogeneous and the two bounds are independent. -/
theorem domain_of_image (a : Rel α) (b : Rel β) (r s : BinaryRel α β)
    (bound : ∀ x y, r x y → a x ∧ b y) (h : included r s) :
    (fun x => ∃ y, r x y ∧ ∃ z, a z ∧ s z y) = (fun x => ∃ y, r x y ∧ b y) := by
  funext x
  apply propext
  exact ⟨fun ⟨y, xy, _⟩ => ⟨y, xy, (bound x y xy).2⟩,
    fun ⟨y, xy, _⟩ => ⟨y, xy, x, (bound x y xy).1, h x y xy⟩⟩

theorem range_of_preimage (a : Rel α) (b : Rel β) (r s : BinaryRel α β)
    (bound : ∀ x y, r x y → a x ∧ b y) (h : included r s) :
    (fun y => ∃ x, (∃ z, s x z ∧ b z) ∧ r x y) = (fun y => ∃ x, a x ∧ r x y) := by
  funext y
  apply propext
  exact ⟨fun ⟨x, _, xy⟩ => ⟨x, (bound x y xy).1, xy⟩,
    fun ⟨x, _, xy⟩ => ⟨x, ⟨y, h x y xy, (bound x y xy).2⟩, xy⟩⟩

end RelationalAlgebra
