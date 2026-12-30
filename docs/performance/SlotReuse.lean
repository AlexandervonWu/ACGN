import Std

/-! Sequential consumption of assignments in a depth-first product of
permutation blocks. Bindings at distinct depths may even shadow each other.
A visitor observes the map during the call and may retain derived immutable
values but has no operation for observing future mutations. -/
namespace SlotReuse

variable {K V S : Type} [DecidableEq K]

abbrev Env (K V : Type) := K → Option V
abbrev Writes (K V : Type) := List (K × V)

def write (m : Env K V) (e : K × V) : Env K V :=
  fun k => if k = e.1 then some e.2 else m k

def applyAll (m : Env K V) (xs : Writes K V) := xs.foldl write m

theorem append (m : Env K V) (xs ys : Writes K V) :
    applyAll m (xs ++ ys) = applyAll (applyAll m xs) ys :=
  List.foldl_append

theorem untouched (m : Env K V) (xs : Writes K V) (k : K)
    (absent : k ∉ xs.map Prod.fst) : applyAll m xs k = m k := by
  induction xs generalizing m with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.mem_cons, not_or] at absent
    exact (ih (write m x) absent.2).trans (ite_eq_right absent.1)

/-- A rewritten key is independent of its value on entry. No injectivity
or disjointness assumption is needed, including for repeated writes. -/
theorem overwritten (m n : Env K V) (xs : Writes K V) (k : K)
    (hit : k ∈ xs.map Prod.fst) : applyAll m xs k = applyAll n xs k := by
  induction xs generalizing m n with
  | nil => simp at hit
  | cons x xs ih =>
    change applyAll (write m x) xs k = applyAll (write n x) xs k
    by_cases later : k ∈ xs.map Prod.fst
    · exact ih _ _ later
    · rw [untouched _ _ _ later, untouched (write n x) _ _ later]
      have same : k = x.1 := (List.mem_cons.mp hit).resolve_right later
      simp [write, same]

/-- Revisiting a suffix kills every value left there by the previous leaf.
The order of first insertion, block sizes and actual target strings are irrelevant. -/
theorem refresh (m : Env K V) (old fresh : Writes K V)
    (cover : ∀ k ∈ old.map Prod.fst, k ∈ fresh.map Prod.fst) :
    applyAll (applyAll m old) fresh = applyAll m fresh := by
  funext k
  by_cases hit : k ∈ fresh.map Prod.fst
  · exact overwritten _ _ _ _ hit
  · rw [untouched _ _ _ hit, untouched m fresh k hit]
    exact untouched _ _ _ (fun h => hit (cover k h))

/-- Each changed level emits all of its fixed source keys with the newly
assigned labels. A depth-first step keeps the common prefix of the path. -/
inductive Step : Writes K V → Writes K V → Writes K V → Prop where
  | descend (base old fresh : Writes K V)
      (cover : ∀ k ∈ old.map Prod.fst, k ∈ fresh.map Prod.fst) :
      Step (base ++ old) fresh (base ++ fresh)

theorem Step.agrees {before delta after : Writes K V} (step : Step before delta after)
    (m : Env K V) : applyAll (applyAll m before) delta = applyAll m after := by
  cases step with
  | descend =>
    simp only [append]
    apply refresh
    assumption

omit [DecidableEq K] in
/-- An arbitrary suffix of the changed block, followed by all inner
blocks, has fixed source columns. The target values can be unrelated.
This covers pivot updates, whole-block updates, and singleton levels. -/
theorem advance (base : Writes K V) (keys : List K) (old new : K → V)
    (left right : List (Writes K V))
    (same : left.map (List.map Prod.fst) = right.map (List.map Prod.fst)) :
    let x := keys.map (fun k => (k, old k)) ++ left.flatten
    let y := keys.map (fun k => (k, new k)) ++ right.flatten
    Step (base ++ x) y (base ++ y) := by
  dsimp only
  apply Step.descend
  intro k hk
  simpa only [List.map_append, List.map_flatten, List.map_map, Function.comp_def,
    same] using hk

/-- Streams of complete root-to-leaf bindings and the writes actually made.
An arbitrary finite stop models a visit cap, including stopping between
two permutations of an inner block. -/
inductive Schedule : Writes K V → List (Writes K V) → List (Writes K V) → Prop where
  | stop (prior) : Schedule prior [] []
  | visit {prior delta next rest leaves}
      (step : Step prior delta next) (more : Schedule next rest leaves) :
      Schedule prior (delta :: rest) (next :: leaves)

def borrow (observe : S → Env K V → S) : S → Env K V → List (Writes K V) → S
  | s, _, [] => s
  | s, m, row :: rest =>
    let next := applyAll m row
    borrow observe (observe s next) next rest

/-- The complete visitor state is preserved, including counts, tie provenance,
and any cached incumbent. The theorem holds for every stop budget. -/
theorem stream (observe : S → Env K V → S) (m : Env K V)
    {prior : Writes K V} {updates leaves : List (Writes K V)}
    (h : Schedule prior updates leaves) (s : S) (limit : Nat) :
    borrow observe s (applyAll m prior) (updates.take limit) =
      (leaves.take limit).foldl (fun acc row => observe acc (applyAll m row)) s := by
  induction h generalizing s limit with
  | stop => simp [borrow]
  | visit step _ ih =>
    cases limit with
    | zero => simp [borrow]
    | succ n => simp only [List.take_succ_cons, borrow, step.agrees m, List.foldl_cons]; exact ih _ n

omit [DecidableEq K] in
/-- The first descent writes the full assignment, including the empty map. -/
theorem initial {first rest leaves} (schedule : Schedule (K:=K) (V:=V) first rest leaves) :
    Schedule [] (first :: rest) (first :: leaves) :=
  .visit (.descend [] [] first (by simp)) schedule

end SlotReuse
