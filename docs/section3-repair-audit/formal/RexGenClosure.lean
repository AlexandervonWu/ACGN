import RelativeRelation

/- Wang et al., ABZ 2018, Table 1. The underlying predicates and path
   constructors are shared with ACGN's existing Alloy relation model. -/
namespace RexGenClosure

/- The paper lists JOIN alongside pointwise set operators in two converse
   schemas. The join witness runs in the opposite direction under converse. -/
theorem mixed_converse_join (a : BinaryRel α β) (b : BinaryRel γ β) :
    converseBinary (relationJoin a (converseBinary b)) =
      relationJoin b (converseBinary a) := by
  rw [converse_reverses_relation_join, converse_binary_involutive]

theorem printed_mixed_join_order_fails :
    ∃ a b : BinaryRel Bool Bool, converseBinary (relationJoin a (converseBinary b)) ≠
      relationJoin (converseBinary a) b := by
  refine ⟨converseOrderLeft, converseBinary converseOrderRight, ?_⟩
  rw [converse_binary_involutive]
  exact converse_join_same_order_is_not_general

variable {α : Type} (r : BinaryRel α α)

open RelativeRelation

def domainSupported (u : Rel α) (r : BinaryRel α α) : Prop := ∀ x y, r x y → u x
def rangeSupported (u : Rel α) (r : BinaryRel α α) : Prop := ∀ x y, r x y → u y

theorem step_star (u : Rel α) (h : rangeSupported u r) :
    relationJoin r (star u r) = transitiveClosure r := by
  funext x y
  apply propext
  constructor
  · rintro ⟨_, edge, ⟨rfl, _⟩ | path⟩
    · exact .single edge
    · exact positive_path_prepend edge path
  · intro path
    induction path with
    | single edge => exact ⟨_, edge, Or.inl ⟨rfl, h _ _ edge⟩⟩
    | tail _ edge ih =>
      rcases ih with ⟨_, first, ⟨rfl, _⟩ | rest⟩
      · exact ⟨_, first, Or.inr (.single edge)⟩
      · exact ⟨_, first, Or.inr (.tail rest edge)⟩

theorem star_step (u : Rel α) (h : domainSupported u r) :
    relationJoin (star u r) r = transitiveClosure r := by
  funext x y
  apply propext
  constructor
  · rintro ⟨_, ⟨rfl, _⟩ | path, edge⟩
    · exact .single edge
    · exact .tail path edge
  · intro path
    cases path with
    | single edge => exact ⟨_, Or.inl ⟨rfl, h _ _ edge⟩, edge⟩
    | tail before edge => exact ⟨_, Or.inr before, edge⟩

theorem star_star (u : Rel α) (h : domainSupported u r ∨ rangeSupported u r) :
    relationJoin (star u r) (star u r) = star u r := by
  funext x y
  apply propext
  constructor
  · rintro ⟨_, a, b⟩
    exact star_transitive a b
  · rintro (⟨rfl, hx⟩ | path)
    · exact ⟨x, Or.inl ⟨rfl, hx⟩, Or.inl ⟨rfl, hx⟩⟩
    · cases path with
      | tail p e => exact ⟨_, Or.inr p, Or.inr (.single e)⟩
      | single e =>
        rcases h with dom | ran
        · exact ⟨x, Or.inl ⟨rfl, dom _ _ e⟩, Or.inr (.single e)⟩
        · exact ⟨y, Or.inr (.single e), Or.inl ⟨rfl, ran _ _ e⟩⟩

theorem star_plus (u : Rel α) (h : domainSupported u r) :
    relationJoin (star u r) (transitiveClosure r) = transitiveClosure r := by
  rw [← star_step r u h, ← relation_join_associative, star_star r u (Or.inl h)]

theorem plus_star (u : Rel α) (h : rangeSupported u r) :
    relationJoin (transitiveClosure r) (star u r) = transitiveClosure r := by
  rw [← step_star r u h, relation_join_associative, star_star r u (Or.inr h)]

-- Pure positive-path equations need no membership in the current Alloy universe.
theorem plus_step : relationJoin (transitiveClosure r) r =
    relationJoin r (transitiveClosure r) := by
  let u : Rel α := fun _ => True
  calc
    _ = relationJoin (relationJoin r (star u r)) r := by rw [step_star r u (fun _ _ _ => trivial)]
    _ = _ := by rw [relation_join_associative, star_step r u (fun _ _ _ => trivial)]

theorem plus_plus : relationJoin (transitiveClosure r) (transitiveClosure r) =
    relationJoin r (transitiveClosure r) := by
  let u : Rel α := fun _ => True
  calc
    _ = relationJoin (relationJoin r (star u r)) (transitiveClosure r) := by
      rw [step_star r u (fun _ _ _ => trivial)]
    _ = _ := by rw [relation_join_associative, star_plus r u (fun _ _ _ => trivial)]

/- Relative star is transitive for arbitrary relations, even if some endpoints
   belong to another temporal state. The three nested closure identities survive. -/
theorem positive_of_star (u : Rel α) : transitiveClosure (star u r) = star u r := by
  funext x y
  apply propext
  constructor
  · intro p
    induction p with
    | single e => exact e
    | tail _ e ih => exact star_transitive ih e
  · intro p
    exact .single p

theorem star_of_positive (u : Rel α) : star u (transitiveClosure r) = star u r := by
  unfold star
  rw [transitive_closure_idempotent]

theorem star_of_star (u : Rel α) : star u (star u r) = star u r := by
  funext x y
  apply propext
  change (_ ∨ transitiveClosure (star u r) x y) ↔ star u r x y
  rw [positive_of_star]
  exact ⟨fun p => p.elim Or.inl id, Or.inr⟩

theorem converse_star (u : Rel α) : converseBinary (star u r) = star u (converseBinary r) := by
  funext x y
  apply propext
  have paths := congrFun (congrFun (converse_transitive_closure r) x) y
  change transitiveClosure r y x = transitiveClosure (converseBinary r) x y at paths
  change (y = x ∧ u y ∨ transitiveClosure r y x) ↔ (x = y ∧ u x ∨ _)
  rw [paths]
  constructor <;> rintro (⟨rfl, h⟩ | p)
  · exact Or.inl ⟨rfl, h⟩
  · exact Or.inr p
  · exact Or.inl ⟨rfl, h⟩
  · exact Or.inr p

/-- The first coordinate is a boundary atom, and the other may encode the tuple's tail. -/
def identity (u : Rel α) : BinaryRel α α := fun x y => x = y ∧ u x

theorem identity_left (u : Rel α) (e : BinaryRel α β) (h : ∀ x y, e x y → u x) :
    relationJoin (identity u) e = e := by
  funext x y
  apply propext
  exact ⟨fun ⟨_, ⟨rfl, _⟩, p⟩ => p, fun p => ⟨x, ⟨rfl, h x y p⟩, p⟩⟩

theorem identity_right (u : Rel α) (e : BinaryRel β α) (h : ∀ x y, e x y → u y) :
    relationJoin e (identity u) = e := by
  funext x y
  apply propext
  exact ⟨fun ⟨_, p, ⟨rfl, _⟩⟩ => p, fun p => ⟨y, p, rfl, h x y p⟩⟩

theorem converse_identity (u : Rel α) : converseBinary (identity u) = identity u := by
  funext x y
  apply propext
  constructor <;> rintro ⟨rfl, h⟩ <;> exact ⟨rfl, h⟩

theorem positive_identity (u : Rel α) : transitiveClosure (identity u) = identity u := by
  funext x y
  apply propext
  constructor
  · intro p
    induction p with
    | single e => exact e
    | tail _ e ih => exact ⟨ih.1.trans e.1, ih.2⟩
  · intro e
    exact .single e

theorem star_identity (u : Rel α) : star u (identity u) = identity u := by
  unfold star
  rw [positive_identity]
  funext x y
  exact propext or_self_iff

theorem star_empty (u : Rel α) : star u (noneBinaryRel : BinaryRel α α) = identity u := by
  unfold star
  rw [transitive_closure_empty_relation]
  funext x y
  exact propext ⟨fun p => p.elim id False.elim, Or.inl⟩

theorem product_positive (s t : Rel α) :
    transitiveClosure (fun x y => relationProduct s t (x, y)) =
      fun x y => relationProduct s t (x, y) := by
  funext x y
  apply propext
  constructor
  · intro path
    induction path with
    | single edge => exact edge
    | tail _ edge ih => exact ⟨ih.1, edge.2⟩
  · intro edge
    exact .single edge

/- Positive closure has paths of length at least one. Composing it with
   itself requires at least two edges; dropping the leading edge is unsound. -/
theorem plus_plus_is_not_always_plus :
    ∃ edge : BinaryRel Bool Bool,
      relationJoin (transitiveClosure edge) (transitiveClosure edge) ≠ transitiveClosure edge := by
  let edge : BinaryRel Bool Bool := fun x y => x = true ∧ y = false
  have shape {x y} (p : PositivePath edge x y) : x = true ∧ y = false := by
    induction p with
    | single e => exact e
    | tail _ e ih => exact ⟨ih.1, e.2⟩
  refine ⟨edge, fun h => ?_⟩
  have single : transitiveClosure edge true false := .single ⟨rfl, rfl⟩
  rw [← h] at single
  obtain ⟨_, p, q⟩ := single
  exact Bool.noConfusion ((shape p).2.symm.trans (shape q).1)

/-- With no current diagonal atoms, all five mixed products can lose a single
    edge. The witnesses exist independently of a temporal solver bound. -/
theorem missing_current_identity :
    ∃ e : BinaryRel Bool Bool, let s := star (fun _ => False) e
      relationJoin e s ≠ transitiveClosure e ∧ relationJoin s e ≠ transitiveClosure e ∧
      relationJoin (transitiveClosure e) s ≠ transitiveClosure e ∧
      relationJoin s (transitiveClosure e) ≠ transitiveClosure e ∧ relationJoin s s ≠ s := by
  obtain ⟨r, h⟩ := plus_plus_is_not_always_plus
  let e := transitiveClosure r
  have hp : transitiveClosure e = e := transitive_closure_idempotent r
  have hs : star (fun _ => False) e = e := by
    unfold star
    rw [hp]
    funext x y
    simp
  refine ⟨e, ?_⟩
  dsimp only
  rw [hs, hp]
  exact ⟨h, h, h, h, h⟩

end RexGenClosure
