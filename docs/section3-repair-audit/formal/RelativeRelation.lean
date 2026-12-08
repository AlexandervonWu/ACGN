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


/-- The value and the universe in both membership polarities must be
    interpreted at the instant of the test. -/
theorem current_membership_folds {value current : Rel α}
    (support : ∀ x, value x → current x) :
    (subset value current ↔ True) ∧ ((¬ subset value current) ↔ False) :=
  ⟨⟨fun _ => trivial, fun _ => support⟩, ⟨fun h => h support, False.elim⟩⟩

/-- A read from another instant is safe if its carrier still inhabits
    the universe at the observation instant. This includes values from a static carrier. -/
theorem transport_membership {value carrier current : Rel α}
    (atBinding : subset value carrier) (atObservation : subset carrier current) :
    subset value current :=
  fun x h => atObservation x (atBinding x h)

theorem union_supported {p q u : Rel α} (hp : subset p u) (hq : subset q u) :
    subset (union p q) u :=
  fun x h => h.elim (hp x) (hq x)

theorem intersection_supported {p q u : Rel α} (evidence : subset p u ∨ subset q u) :
    subset (intersection p q) u :=
  fun x h => evidence.elim (fun hp => hp x h.1) (fun hq => hq x h.2)

theorem difference_supported {p q u : Rel α} (hp : subset p u) :
    subset (difference p q) u := fun x h => hp x h.1

/-- A two-state trace can contain an entering atom and a disappearing
    captured atom. Either one defeats a membership fold across those states. -/
theorem changing_universe_counterexample :
    ∃ u : Bool → Rel Bool,
      (∀ t, subset (u t) (u t)) ∧ ¬ subset (u true) (u false) ∧
        ¬ subset (fun x => x = false) (u true) := by
  refine ⟨fun t x => x = t, fun _ _ h => h, ?_, ?_⟩
  · intro h
    exact Bool.noConfusion (h true rfl)
  · intro h
    exact Bool.noConfusion (h false rfl)


/-- A quantifier filters its candidates. A callable body evaluated on an
    actual argument requires a premise about that actual argument. -/
theorem actual_nonempty_none_folds {actual : Rel α} (h : relNonempty actual) :
    (subset actual noneRel ↔ False) ∧ ((¬ subset actual noneRel) ↔ True) :=
  ⟨⟨nonempty_in_none_is_false h, False.elim⟩,
   ⟨fun _ => trivial, fun _ => nonempty_in_none_is_false h⟩⟩

/-- Every nonempty input gives the proposed reduction, yet the callable
    predicates with and without that reduction differ at the empty actual. -/
theorem empty_actual_counterexample :
    (∀ r : Rel Bool, relNonempty r →
      ((subset r noneRel ↔ False) ∧ ((¬ subset r noneRel) ↔ True))) ∧
    ¬ (∀ r : Rel Bool, subset r noneRel ↔ False) ∧
    ¬ (∀ r : Rel Bool, (¬ subset r noneRel) ↔ True) := by
  exact ⟨fun _ h => actual_nonempty_none_folds h,
    fun h => (h noneRel).mp none_in_none,
    fun h => ((h noneRel).mpr trivial) none_in_none⟩

/-- An actual may overlap the formal signature and still contain an atom
    outside both that signature and the current universe. -/
theorem overlapping_actual_counterexample :
    ∃ declared current actual : Rel Bool,
      subset declared current ∧ relNonempty (intersection actual declared) ∧
        ¬ subset actual declared ∧ ¬ subset actual current := by
  refine ⟨fun x => x = false, fun x => x = false, fun _ => True,
    fun _ h => h, ⟨false, trivial, rfl⟩, ?_, ?_⟩
  · intro h
    exact Bool.noConfusion (h true trivial)
  · intro h
    exact Bool.noConfusion (h true trivial)

end RelativeRelation
