import Std

/-!
Replay law for a suffix of unused universal relation declarations.
A tuple type may encode any arity. Each successive upper bound may depend
on prior relation choices. The matrix must be independent of those choices.
Identifying an eligible suffix in a resolved expression is a separate check.
-/
namespace ReplaySafety.UnusedRelation

/-- Dropping an unused universal needs at least one admissible assignment
    if it is to preserve every possible matrix. -/
theorem inhabited_iff {α : Type} (allowed : α → Prop) :
    (∃ x, allowed x) ↔ (∀ p : Prop, (∀ x, allowed x → p) ↔ p) := by
  constructor
  · rintro ⟨w, hw⟩ p
    exact ⟨fun h => h w hw, fun hp _ _ => hp⟩
  · intro h
    exact (h (∃ x, allowed x)).mp (fun x hx => ⟨x, hx⟩)

abbrev Relation (Tuple : Type) := Tuple → Prop

def within {Tuple : Type} (r upper : Relation Tuple) : Prop :=
  ∀ t, r t → upper t

/-- A SET domain contains the empty relation for every upper bound,
    including an empty one. -/
theorem set_inhabited {Tuple : Type} (upper : Relation Tuple) :
    ∃ r, within r upper :=
  ⟨fun _ => False, fun _ h => h.elim⟩

/-- A ONE domain requires a tuple. If its bound is empty, the universal
    holds even for a false matrix, so unconditional erasure is unsound. -/
theorem one_empty {Tuple : Type} (upper : Relation Tuple) (empty : ∀ t, ¬upper t) :
    ¬ ((∀ t, upper t → False) ↔ False) :=
  fun h => h.mp empty

inductive Suffix where
  | done
  | bind {Tuple : Type} (upper : Relation Tuple) (rest : Relation Tuple → Suffix)

def quantify : Suffix → Prop → Prop
  | .done, p => p
  | .bind upper rest, p => ∀ r, within r upper → quantify (rest r) p

/-- Any dependent suffix of unused SET binders can be removed. -/
theorem erase (s : Suffix) (p : Prop) : quantify s p ↔ p := by
  induction s with
  | done => exact Iff.rfl
  | bind upper rest ih =>
    exact (forall_congr' fun r => imp_congr_right fun _ => ih r).trans
      ((inhabited_iff _).mp (set_inhabited upper) p)

/-- The prefix environment can carry model, time, and bound values.
    The surrounding context may include guards and quantifiers of its own. -/
theorem in_context {Env β : Type} (context : (Env → Prop) → β)
    (suffix : Env → Suffix) (matrix : Env → Prop) :
    context (fun ρ => quantify (suffix ρ) (matrix ρ)) = context matrix :=
  congrArg context (funext fun ρ => propext (erase (suffix ρ) (matrix ρ)))

/-- Original and reduced comparisons have exactly the same countermodels,
    with arbitrary source facts and an arbitrary printed formula. -/
theorem replay_iff {Env : Type} (context : (Env → Prop) → Prop)
    (suffix : Env → Suffix) (matrix : Env → Prop) (facts printed : Prop) :
    (facts ∧ ¬(context (fun ρ => quantify (suffix ρ) (matrix ρ)) ↔ printed)) ↔
    (facts ∧ ¬(context matrix ↔ printed)) := by
  rw [in_context context suffix matrix]

#print axioms inhabited_iff
#print axioms set_inhabited
#print axioms one_empty
#print axioms erase
#print axioms in_context
#print axioms replay_iff
end ReplaySafety.UnusedRelation
