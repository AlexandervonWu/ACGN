/-! Full-model witnesses and transferring UNSAT from a larger class of models. -/

namespace ReplayContext
variable {World : Type u}

/-- A solver witness is usable only if it is admissible and validates every original fact. -/
theorem validatedWitness (admissible full search : World → Prop)
    (w : World) (hw : admissible w ∧ search w) (heval : full w) :
    ∃ v, admissible v ∧ full v :=
  ⟨w, hw.1, heval⟩

/-- Stronger counterexample absence over an overapproximation implies absence on the original domain. -/
theorem noCounterexample (admissible full retained difference : World → Prop)
    (h : ∀ w, admissible w → full w → retained w)
    (hu : ¬ ∃ w, admissible w ∧ retained w ∧ difference w) :
    ¬ ∃ w, admissible w ∧ full w ∧ difference w := by
  rintro ⟨w, hw, hf, hd⟩
  exact hu ⟨w, hw, h w hw hf, hd⟩

/-- Projection of an unconstrained definitional relation preserves all queries independent of it.
The guard can leave diagonal tuples unspecified. This does not require functionality or acyclicity. -/
theorem projectDefinitionalRelation {A : Type v}
    (facts query : World → Prop) (active meaning : World → A → A → Prop) :
    (∃ w, ∃ c : A → A → Prop, facts w ∧
      (∀ x y, active w x y → (c x y ↔ meaning w x y)) ∧ query w) ↔
    (∃ w, facts w ∧ query w) := by
  constructor
  · rintro ⟨w, _, hf, _, hq⟩
    exact ⟨w, hf, hq⟩
  · rintro ⟨w, hf, hq⟩
    exact ⟨w, meaning w, hf, fun _ _ _ => Iff.rfl, hq⟩

variable {A : Type v}
inductive Path (r : A → A → Prop) : A → A → Prop
  | edge {x y} : r x y → Path r x y
  | cons {x y z} : r x y → Path r y z → Path r x z

theorem crossClosure (r : A → A → Prop) (source : A → Prop)
    (h : ∀ x y, r x y → source x ∧ ¬ source y) (x y : A) :
    Path r x y ↔ r x y := by
  constructor
  · intro p
    induction p with
    | edge e => exact e
    | cons e _ ih => exact False.elim ((h _ _ e).2 (h _ _ ih).1)
  · exact Path.edge

/-- Fill arbitrary partially specified rows with empty rows. If all prescribed edges
cross a cut in one direction, the empty cycle relation validates the full cycle fact. -/
theorem completeRows (rows : A → Option (A → Prop)) (source : A → Prop)
    (h : ∀ x p, rows x = some p → ∀ y, p y → source x ∧ ¬ source y) :
    ∃ r : A → A → Prop, (∀ x p, rows x = some p → r x = p) ∧
      (∀ x, rows x = none → ∀ y, ¬r x y) ∧
      (∀ x y, False ↔ r x y ∧ Path r y x) := by
  let r (x : A) := (rows x).getD (fun _ => False)
  have hr : ∀ x y, r x y → source x ∧ ¬ source y := by
    intro x y e
    cases he : rows x with
    | none => simp [r, he] at e
    | some p => exact h x p he y (by simpa [r, he] using e)
  refine ⟨r, ?_, ?_, ?_⟩
  · intro x p he
    simp [r, he]
  · intro x he y
    simp [r, he]
  · intro x y
    constructor
    · exact False.elim
    · rintro ⟨e, back⟩
      exact (hr x y e).2 (hr y x ((crossClosure r source hr y x).mp back)).1

end ReplayContext

namespace ReplayContext
variable {World Key Slot : Type}

/-- Every truth assignment is representable by nonemptiness on a nonempty carrier. -/
theorem encodeTruth (s : Slot) (p : Key → Prop) :
    ∃ t : Key → Slot → Prop, (fun k => ∃ i, t k i) = p := by
  refine ⟨fun k _ => p k, ?_⟩
  funext k
  apply propext
  exact ⟨fun ⟨_, h⟩ => h, fun h => ⟨s, h⟩⟩

/-- A world contains a complete model and one assignment of *all* formal variables.
Identical invocations in that world receive identical truth values. The enclosing
formulas may use their truth values in any order and under any connectives. -/
theorem fixedCallFamily (s : Slot) (full retained : World → Prop)
    (h : ∀ w, full w → retained w)
    (meaning : World → Key → Prop)
    (left right : World → (Key → Prop) → Prop) :
    (∃ w, full w ∧ ¬ (left w (meaning w) ↔ right w (meaning w))) →
    (∃ w, ∃ t : Key → Slot → Prop,
      retained w ∧ ¬ (left w (fun k => ∃ i, t k i) ↔ right w (fun k => ∃ i, t k i))) := by
  rintro ⟨w, hw, diff⟩
  obtain ⟨t, same⟩ := encodeTruth s (meaning w)
  exact ⟨w, t, h w hw, by rw [same]; exact diff⟩

theorem fixedCallUnsat (s : Slot) (full retained : World → Prop)
    (h : ∀ w, full w → retained w)
    (meaning : World → Key → Prop)
    (left right : World → (Key → Prop) → Prop)
    (hu : ¬ ∃ w, ∃ t : Key → Slot → Prop,
      retained w ∧ ¬ (left w (fun k => ∃ i, t k i) ↔ right w (fun k => ∃ i, t k i))) :
    ¬ ∃ w, full w ∧ ¬ (left w (meaning w) ↔ right w (meaning w)) :=
  fun bad => hu (fixedCallFamily s full retained h meaning left right bad)

end ReplayContext

#print axioms ReplayContext.validatedWitness
#print axioms ReplayContext.noCounterexample
#print axioms ReplayContext.fixedCallUnsat
