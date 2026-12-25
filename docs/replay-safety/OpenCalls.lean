/-!
Two open predicates may refer to the same recursive target, with matching
argument expressions as functions of their atom environments.  Instead of
choosing a recursion depth, quantify over an arbitrary truth table on those
environments.  This is sufficient to establish equality for every meaning of
the calls.  It does not give a meaning to an ill-formed source program.
-/
namespace ReplaySafety.OpenCalls

/-- A difference for any given interpretation lifts to a difference in the
    arbitrary-table test.  The converse need not hold for an overapproximation. -/
theorem lift_counterexample {World Env Args : Type}
    (allowed : World → Prop) (args : World → Env → Args)
    (pre post : World → (Env → Prop) → Prop)
    (meaning : World → Args → Prop)
    (h : ∃ w, allowed w ∧ ¬(pre w (meaning w ∘ args w) ↔ post w (meaning w ∘ args w))) :
    ∃ w oracle, allowed w ∧ ¬(pre w oracle ↔ post w oracle) := by
  obtain ⟨w, ok, diff⟩ := h
  exact ⟨w, meaning w ∘ args w, ok, diff⟩

/-- Operator equality for every recursive interpretation implies the same
    fixed points.  The family can include arbitrarily many mutually recursive
    predicates.  No fixed point is postulated or selected. -/
theorem same_fixed_points {α : Type} (pre post : α → α)
    (h : ∀ f, pre f = post f) (f : α) :
    (pre f = f) ↔ (post f = f) := by
  rw [h f]

/-- Iteration from any initial interpretation preserves operator equality. -/
def iterate {α : Type} (step : α → α) (init : α) : Nat → α
  | 0 => init
  | n+1 => step (iterate step init n)

theorem same_iterates {α : Type} (pre post : α → α)
    (h : ∀ f, pre f = post f) (init : α) (n : Nat) :
    iterate pre init n = iterate post init n := by
  induction n with
  | zero => rfl
  | succ n ih => exact (congrArg pre ih).trans (h _)

/-- A family of separately indexed tables may be quantified together.
    No two target symbols have to share their truth values. -/
theorem lift_family {World Index Env Args : Type}
    (allowed : World → Prop) (args : World → Index → Env → Args)
    (pre post : World → (Index → Env → Prop) → Prop)
    (meaning : World → Index → Args → Prop)
    (h : ∃ w, allowed w ∧
      ¬(pre w (fun i => meaning w i ∘ args w i) ↔
        post w (fun i => meaning w i ∘ args w i))) :
    ∃ w tables, allowed w ∧ ¬(pre w tables ↔ post w tables) := by
  obtain ⟨w, ok, diff⟩ := h
  exact ⟨w, fun i => meaning w i ∘ args w i, ok, diff⟩

/-- A nullary proposition can be represented by nonemptiness of an
    arbitrary subset of a nonempty type. -/
theorem nullary {α : Type} (witness : α) (p : Prop) :
    ∃ table : α → Prop, (∃ a, table a) ↔ p := by
  exact ⟨fun _ => p, fun ⟨_, hp⟩ => hp, fun hp => ⟨witness, hp⟩⟩

end ReplaySafety.OpenCalls
