import Std

/-! Short-circuit lexicographic comparison of permutations of independent
    declarations. The carrier includes each candidate's complete provenance.
    Selection only observes the declaration order and the body comparator. -/
namespace PrefixOrder

variable {α Label Domain : Type}

def lex (cmp : α → α → Ordering) : List α → List α → Ordering
  | [], [] => .eq
  | [], _ :: _ => .lt
  | _ :: _, [] => .gt
  | a :: xs, b :: ys =>
    match cmp a b with
    | .eq => lex cmp xs ys
    | result => result

def field (name : Label → Label → Ordering) (domain : Domain → Domain → Ordering)
    (a b : Label × Domain) : Ordering :=
  match name a.1 b.1 with
  | .eq => domain a.2 b.2
  | result => result

/-- After sorting by distinct target labels, removing the same ordered
    labels from the two sequences preserves the entire comparison. -/
theorem same_labels (name : Label → Label → Ordering) (refl : ∀ x, name x x = .eq)
    (domain : Domain → Domain → Ordering) (labels : List Label)
    (xs ys : List Domain) (hx : xs.length = labels.length)
    (hy : ys.length = labels.length) :
    lex (field name domain) (labels.zip xs) (labels.zip ys) = lex domain xs ys := by
  induction labels generalizing xs ys with
  | nil => simp_all [lex]
  | cons label labels ih =>
    cases xs <;> cases ys <;> simp_all only [List.length_cons, List.length_nil,
      Nat.succ.injEq, Nat.zero_ne_add_one, List.zip_cons_cons]
    simp only [lex, field, refl]
    rw [ih _ _ hx hy]

/-- No suffix can reverse a strict decision on equal-length prefixes. -/
theorem decisive (cmp : α → α → Ordering) (xs ys a b : List α)
    (sameLength : xs.length = ys.length) (worse : lex cmp xs ys = .gt) :
    lex cmp (xs ++ a) (ys ++ b) = .gt := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all [lex]
  | cons x xs ih =>
    cases ys with
    | nil => simp at sameLength
    | cons y ys =>
      simp only [List.length_cons, Nat.succ.injEq] at sameLength
      cases h : cmp x y <;> simp_all [lex]

variable {Candidate : Type}

def choose (cmp : Candidate → Candidate → Ordering) (inc next : Candidate) :=
  if cmp next inc = .lt then next else inc

/-- The entire first winning object is preserved, even if the comparator is
    non-injective and records with identical values have distinct evidence.
    The list is arbitrary, so this also holds for any finite capped prefix. -/
theorem stable_winner (cmp : Candidate → Candidate → Ordering)
    (reject : Candidate → Candidate → Bool)
    (sound : ∀ next inc, reject next inc = true → cmp next inc = .gt)
    (first : Candidate) (candidates : List Candidate) :
    candidates.foldl (fun inc next =>
      if reject next inc then inc else choose cmp inc next) first =
    candidates.foldl (choose cmp) first := by
  induction candidates generalizing first with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.foldl_cons]
    cases h : reject x first with
    | false => exact ih _
    | true =>
      rw [ih]
      simp [choose, sound x first h]

end PrefixOrder

namespace PrefixOrder
variable {α : Type}

/-- If every remaining operand is strictly larger, no commutative ordering
    can improve the current best. -/
theorem allGreater (cmp : α → α → Ordering) (x y : α) (xs ys zs : List α)
    (all : ∀ a ∈ zs, cmp a y = .gt)
    (perm : zs.Perm (x :: xs)) :
    lex cmp (x :: xs) (y :: ys) = .gt := by
  have member : x ∈ zs := perm.mem_iff.mpr (by simp)
  simp [lex, all x member]

/-- Otherwise strip a single matching occurrence. Every possible ordering
    with a tied first operand has a permutation of exactly the same remainder.
    Smaller or unknown operands do not meet the premise. -/
theorem stripMatch (cmp : α → α → Ordering)
    (x y : α) (xs ys rest : List α)
    (ge : ∀ a ∈ y :: rest, a = y ∨ cmp a y = .gt)
    (perm : (y :: rest).Perm (x :: xs))
    (tail : ∀ zs, rest.Perm zs → lex cmp zs ys = .gt)
    (refl : ∀ a, cmp a a = .eq) :
    lex cmp (x :: xs) (y :: ys) = .gt := by
  rcases ge x (perm.mem_iff.mpr (by simp)) with rfl | gt
  · simp [lex, refl, tail xs (List.Perm.cons_inv perm)]
  · simp [lex, gt]

end PrefixOrder
