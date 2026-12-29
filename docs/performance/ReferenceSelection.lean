import Std

/-! Completion order may differ from input order, including successful retries.
Fix any group and endpoint bucket (oracle, or student with a given raw AST).
The input is the indices of successful, nonexcluded members of that bucket.
The file count is a sentinel strictly larger than any valid index. -/
namespace ReferenceSelection

def retain (limit : Nat) (completed : List Nat) : Nat :=
  completed.foldl min limit

theorem lower_bound (x limit : Nat) (completed : List Nat) :
    x ≤ retain limit completed ↔ x ≤ limit ∧ ∀ y ∈ completed, x ≤ y := by
  unfold retain
  induction completed generalizing limit with
  | nil => simp
  | cons y ys ih =>
    rw [List.foldl_cons, ih]
    simp [Nat.le_min, and_assoc]

/-- Dropping the larger index is safe even when that record arrives first
    and is later displaced. No suffix of completions can make it eligible. -/
theorem displaced (limit old earlier : Nat) (later : List Nat)
    (h : earlier < old) :
    retain limit (old :: earlier :: later) = retain limit (earlier :: later) ∧
    retain limit (old :: earlier :: later) < old := by
  constructor
  · unfold retain
    rw [List.foldl_cons, List.foldl_cons, List.foldl_cons, Nat.min_assoc, Nat.min_eq_right (Nat.le_of_lt h)]
  · have le := (lower_bound _ _ _).mp (Nat.le_refl (retain limit (old :: earlier :: later)))
    exact Nat.lt_of_le_of_lt (le.2 earlier (by simp)) h

/-- The survivor is the first source in input order, regardless of the order
    of successful completions. This also covers repeated keys across retries. -/
theorem first_source (limit first : Nat) (rest completed : List Nat)
    (valid : first < limit) (sorted : ∀ y ∈ rest, first ≤ y)
    (order : completed.Perm (first :: rest)) :
    retain limit completed = first := by
  apply Nat.le_antisymm
  · have le := (lower_bound _ _ _).mp (Nat.le_refl (retain limit completed))
    exact le.2 first (order.mem_iff.mpr (by simp))
  · apply (lower_bound _ _ _).mpr
    refine ⟨Nat.le_of_lt valid, fun y hy => ?_⟩
    rcases List.mem_cons.mp (order.mem_iff.mp hy) with rfl | h
    · exact Nat.le_refl _
    · exact sorted y h

end ReferenceSelection
