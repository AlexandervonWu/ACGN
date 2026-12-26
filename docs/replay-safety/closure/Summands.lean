import Std

namespace ReplaySafety.Closure.Summands

/- A declaration enumerates admissible extensions of the *current* environment.
   A group can bind a tuple, with disjointness and multiplicity already imposed.
   Later groups can depend on every earlier choice. No uniqueness, nonemptiness
   or arithmetic assumptions are needed. -/
variable {Env Choice Value Result : Type}

structure Group (Env Choice : Type) where
  choices : Env → List Choice
  extend : Env → Choice → Env

abbrev Guard (Env Choice : Type) := Env → Choice → Bool

def terms (guard : Group Env Choice → Guard Env Choice) (body : Env → Value) :
    List (Group Env Choice) → Env → List Value
  | [], e => [body e]
  | g :: gs, e => ((g.choices e).filter (guard g e)).flatMap fun x =>
      terms guard body gs (g.extend e x)

/-- Removing any collection of redundant restrictions preserves every summand,
including order and multiplicity, even with partial or overflowing arithmetic. -/
theorem erase (gs : List (Group Env Choice)) (e : Env) (body : Env → Value)
    (check : Group Env Choice → Guard Env Choice)
    (valid : ∀ g ∈ gs, ∀ p x, x ∈ g.choices p → check g p x = true) :
    terms check body gs e = terms (fun _ _ _ => true) body gs e := by
  induction gs generalizing e with
  | nil => rfl
  | cons g gs ih =>
    have eq : (g.choices e).filter (check g e) = g.choices e :=
      List.filter_eq_self.mpr (valid g (by simp) e)
    have rest := fun p => ih p (fun a h => valid a (by simp [h]))
    have allKept : (g.choices e).filter (fun _ => true) = g.choices e :=
      List.filter_eq_self.mpr (fun _ _ => rfl)
    simp only [terms, eq, rest, allKept]

/-- The declaration itself entails the membership check. The observer may
include an overflow policy or the complete surrounding expression. -/
theorem retained [DecidableEq Choice] (gs : List (Group Env Choice))
    (e : Env) (body : Env → Value) (observe : List Value → Result) :
    observe (terms (fun g p x => decide (x ∈ g.choices p)) body gs e) =
    observe (terms (fun _ _ _ => true) body gs e) := by
  apply congrArg observe
  apply erase
  intro g _ p x h
  exact decide_eq_true h

/-- A larger enumeration cannot in general drop its restriction. -/
theorem widened (xs : List Choice) (keep : Choice → Bool)
    (lost : ∃ x ∈ xs, keep x = false) : xs.filter keep ≠ xs := by
  rintro eq
  obtain ⟨x, hx, drop⟩ := lost
  have h := List.filter_eq_self.mp eq x hx
  simp [drop] at h

#print axioms erase
#print axioms retained
#print axioms widened
end ReplaySafety.Closure.Summands
