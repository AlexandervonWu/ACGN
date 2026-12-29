import Std

/-! Local refinements for immutable, structurally compared values.
    No assumption that hashes are injective or order-preserving. -/
namespace StructuralReuse

variable {α β H : Type}

/-- Caching a pure observation once per object preserves even an arbitrary
    ordered sequence of visits, with duplicates, and any consumer state. -/
theorem projection (f : α → β) (get : α → β) (stored : ∀ x, get x = f x)
    {S : Type} (step : S → α → β → S) (xs : List α) (s : S) :
    xs.foldl (fun q x => step q x (get x)) s =
    xs.foldl (fun q x => step q x (f x)) s := by
  simp only [stored]

theorem guardedEq (hash : α → H) (x y : α) :
    (hash x = hash y ∧ x = y) ↔ x = y := by
  constructor
  · exact And.right
  · intro h
    exact ⟨congrArg hash h, h⟩

theorem identical (cmp : α → α → Ordering) (refl : ∀ x, cmp x x = .eq)
    (x y : α) (same : x = y) : cmp x y = .eq := by
  rw [same, refl]

/-- Equality of two lists can be tested by length and the entries at each
    valid index. This does not rely on the storage layout of either list. -/
theorem indexed (xs ys : List α) :
    (xs.length = ys.length ∧ ∀ i : Nat, ∀ hi : i < xs.length, ∀ hj : i < ys.length,
      xs[i] = ys[i]) ↔ xs = ys := by
  constructor
  · rintro ⟨h, entries⟩
    exact List.ext_getElem h entries
  · rintro rfl
    exact ⟨rfl, fun _ _ _ => rfl⟩

/-- Optimizing an empty or single argument projection preserves the sequence
    of every child, including duplicate children, for any recursive encoder. -/
theorem smallMap (encode : α → β) (xs : List α) :
    (match xs with
    | [] => []
    | [x] => [encode x]
    | ys => ys.map encode) = xs.map encode := by
  cases xs with
  | nil => rfl
  | cons x xs => cases xs <;> rfl

end StructuralReuse

/-- A validated empty path already carries the identity at the assigned
    child. No law about composites of nonempty paths is required. -/
theorem StructuralReuse.rootCriterion {Vertex Arrow Step : Type}
    (identity : Vertex → Arrow) (child parent start : Vertex) (steps : List Step)
    (embedding composite : Arrow) (origin : child = start)
    (empty : steps = [] → composite = identity start) :
    (child = parent ∧ steps = [] ∧ embedding = composite) ↔
    (child = parent ∧ steps = [] ∧ embedding = identity child) := by
  cases steps with
  | nil => rw [empty rfl, origin]
  | cons => simp
