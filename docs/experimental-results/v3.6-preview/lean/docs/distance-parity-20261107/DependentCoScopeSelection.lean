import DependentCoScope

namespace DependentCoScopeSelection
open PaidDeclarationAlignment (Atom Edit replay)

/-- Enumerate source-to-target orders by inserting each original slot once. -/
def insertions (x : α) : List α → List (List α)
  | [] => [[x]]
  | y :: ys => (x :: y :: ys) :: (insertions x ys).map (y :: ·)

def orders : List α → List (List α)
  | [] => [[]]
  | x :: xs => (orders xs).flatMap (insertions x)

theorem insertion_perm (x : α) (xs ys : List α) (h : ys ∈ insertions x xs) :
    (x :: xs).Perm ys := by
  induction xs generalizing ys with
  | nil =>
    have e : ys = [x] := by simpa [insertions] using h
    rw [e]
  | cons y rest ih =>
    simp only [insertions, List.mem_cons, List.mem_map] at h
    rcases h with rfl | ⟨zs,hz,rfl⟩
    · exact .refl _
    · exact (List.Perm.swap y x _).trans ((ih _ hz).cons y)

theorem insert_erased [DecidableEq α] (x : α) (xs : List α) (hx : x ∈ xs) :
    xs ∈ insertions x (xs.erase x) := by
  induction xs with
  | nil => simp at hx
  | cons y ys ih =>
    by_cases eq : x = y
    · subst y
      cases ys <;> simp [insertions]
    · have tail : x ∈ ys := (List.mem_cons.mp hx).resolve_left eq
      simp [Ne.symm eq, insertions, ih tail]

/-- No width limit: a row occurs precisely when it is an occurrence-preserving permutation. -/
theorem complete_orders [DecidableEq α] (xs ys : List α) :
    ys ∈ orders xs ↔ xs.Perm ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp [orders]
  | cons x xs ih =>
    simp only [orders, List.mem_flatMap]
    constructor
    · rintro ⟨zs,hz,hin⟩
      exact ((ih zs |>.mp hz).cons x).trans (insertion_perm x _ _ hin)
    · intro h
      obtain ⟨hx, rest⟩ := List.cons_perm_iff_perm_erase.mp h
      exact ⟨ys.erase x, (ih _).mpr rest, insert_erased x ys hx⟩

abbrev Pair := Atom × Atom

def steps (pairs : List Pair) := pairs.map (fun (a,b) => Edit.pair a b)
def payments (pairs : List Pair) := pairs.filter (fun (a,b) => a.tuple != b.tuple)
def paidLinks (pairs : List Pair) := (payments pairs).map (fun (a,b) => (a.occurrence,b.occurrence))

theorem program_replays (pairs : List Pair) :
    replay (pairs.map Prod.fst) (steps pairs) =
      some (pairs.map Prod.snd, (payments pairs).length, paidLinks pairs) := by
  induction pairs with
  | nil => rfl
  | cons ab rest ih =>
    obtain ⟨a,b⟩ := ab
    by_cases h : a.tuple = b.tuple <;>
      simp [steps, payments, paidLinks, replay, h] at ih ⊢ <;> simp_all

/-- Indices are original slots. Each candidate consumes the declaration vectors
    in the same order used to compute its matrix charge. -/
def pairsFor (src tgt : Fin n → Atom) (row : List (Fin n)) : List Pair :=
  (List.ofFn src).zip (row.map tgt)

def rank (src tgt : Fin n → Atom) (matrix : List (Fin n) → Nat) (row : List (Fin n)) : List Nat :=
  (payments (pairsFor src tgt row)).length :: matrix row :: row.map Fin.val

theorem rank_injective (src tgt : Fin n → Atom) (matrix : List (Fin n) → Nat) :
    Function.Injective (rank src tgt matrix) := by
  intro a b h
  have coords := (List.cons.inj (List.cons.inj h).2).2
  exact (List.map_inj_right (fun _ _ => Fin.ext)).mp coords

/-- The minimum is stable under traversal order because the original coordinates
    break component-score ties. The matrix cost is supplied by each native evaluator. -/
def best (key : α → List Nat) (first : α) : List α → α
  | [] => first
  | next :: rest => best key (if key first ≤ key next then first else next) rest

theorem best_spec (key : α → List Nat) (first : α) (rest : List α) :
    best key first rest ∈ first :: rest ∧
      ∀ a ∈ first :: rest, key (best key first rest) ≤ key a := by
  induction rest generalizing first with
  | nil => simp [best, Std.le_refl]
  | cons next rest ih =>
    simp only [best]
    split
    · next h =>
      have ⟨member,least⟩ := ih first
      constructor
      · grind
      · intro a ha
        rcases List.mem_cons.mp ha with rfl | ha
        · exact least _ (by simp)
        rcases List.mem_cons.mp ha with rfl | ha
        · exact Std.le_trans (least _ (by simp)) h
        · exact least _ (by simp [ha])
    · next h =>
      have ⟨member,least⟩ := ih next
      constructor
      · exact List.mem_cons_of_mem _ member
      · intro a ha
        rcases List.mem_cons.mp ha with rfl | ha
        · exact Std.le_trans (least _ (by simp)) (Std.le_of_not_ge h)
        · exact least a ha

def choose (key : α → List Nat) : List α → Option α
  | [] => none
  | first :: rest => some (best key first rest)

theorem choose_unique (key : α → List Nat) (inj : Function.Injective key)
    (rows : List α) (r : α) :
    choose key rows = some r ↔ r ∈ rows ∧ ∀ other ∈ rows, key r ≤ key other := by
  cases rows with
  | nil => simp [choose]
  | cons first rest =>
    constructor
    · intro winner
      obtain rfl := Option.some.inj winner
      exact best_spec _ _ _
    · rintro ⟨member,least⟩
      have ⟨hb,lb⟩ := best_spec key first rest
      exact congrArg some (inj (Std.le_antisymm (lb _ member) (least _ hb)))

/-- Independent enumerations can include duplicates. Agreement of their matrix
    cost at each original owner map suffices for identical selected coordinates. -/
theorem selection_independent (src tgt : Fin n → Atom) (matrix₁ matrix₂ : List (Fin n) → Nat)
    (rows₁ rows₂ : List (List (Fin n))) (same : ∀ r, r ∈ rows₁ ↔ r ∈ rows₂)
    (cost : ∀ r ∈ rows₁, matrix₁ r = matrix₂ r) :
    choose (rank src tgt matrix₁) rows₁ = choose (rank src tgt matrix₂) rows₂ := by
  have keys (r : List (Fin n)) (h : r ∈ rows₁) :
      rank src tgt matrix₁ r = rank src tgt matrix₂ r := by simp [rank, cost r h]
  cases h : choose (rank src tgt matrix₁) rows₁ with
  | none =>
    cases rows₁ with
    | nil =>
      cases rows₂ with
      | nil => rfl
      | cons first _ => exact False.elim (List.not_mem_nil ((same first).mpr (by simp)))
    | cons _ _ => contradiction
  | some r =>
    have ⟨hr,least⟩ := (choose_unique _ (rank_injective ..) rows₁ r).mp h
    symm
    apply (choose_unique _ (rank_injective ..) rows₂ r).mpr
    refine ⟨(same r).mp hr, fun other ho => ?_⟩
    have hc := (same other).mpr ho
    rw [← keys _ hr, ← keys _ hc]
    exact least other hc

/-- For every finite equal width, including zero, an optimal complete original-slot
    path exists and consumes both endpoints under the paid declaration interpreter. -/
theorem canonical_total (src tgt : Fin n → Atom) (matrix : List (Fin n) → Nat) :
    let ids := List.ofFn (id : Fin n → Fin n)
    let key := rank src tgt matrix
    ∃ row, choose key (orders ids) = some row ∧ ids.Perm row ∧
      (∀ other, ids.Perm other → key row ≤ key other) ∧
      replay (List.ofFn src) (steps (pairsFor src tgt row)) =
        some (row.map tgt, (payments (pairsFor src tgt row)).length, paidLinks (pairsFor src tgt row)) := by
  dsimp only
  let ids := List.ofFn (id : Fin n → Fin n)
  let key := rank src tgt matrix
  have identityRow : ids ∈ orders ids := (complete_orders ids ids).mpr (.refl _)
  cases h : orders ids with
  | nil => simp [h] at identityRow
  | cons first rest =>
    let row := best key first rest
    have chosen : choose key (orders ids) = some row := by rw [h]; rfl
    have ⟨mem,minimum⟩ := (choose_unique key (rank_injective ..) _ _).mp chosen
    have perm := (complete_orders ids row).mp mem
    have lengths : (List.ofFn src).length = (row.map tgt).length := by
      simpa [ids] using perm.length_eq
    have exec := program_replays (pairsFor src tgt row)
    rw [show (pairsFor src tgt row).map Prod.fst = List.ofFn src from List.map_fst_zip (Nat.le_of_eq lengths),
        show (pairsFor src tgt row).map Prod.snd = row.map tgt from List.map_snd_zip (Nat.le_of_eq lengths.symm)] at exec
    exact ⟨row, rfl, perm, fun other hp => minimum other ((complete_orders _ _).mpr hp), exec⟩

/-- The presentation vector lists source slots in execution order. Locate a
    source guard by inverse lookup and recover the source slot by indexing. -/
def rowOrder {row : List (Fin n)} (perm : (List.finRange n).Perm row) : DependentCoScope.Order n :=
  let len : n = row.length := by simpa using perm.length_eq
  let position (i : Fin n) : row.idxOf i < row.length :=
    List.idxOf_lt_length_of_mem (perm.mem_iff.mp (List.mem_finRange i))
  { toCoord := fun i => ⟨row.idxOf i, Nat.lt_of_lt_of_eq (position i) len.symm⟩
    toSource := fun j => row[j.val]'(Nat.lt_of_lt_of_eq j.isLt len)
    recover := fun i => List.getElem_idxOf (position i)
    cover := fun j => Fin.ext ((perm.nodup (List.nodup_finRange n)).idxOf_getElem _ _) }

/-- The payload at each execution position is exactly the payload emitted in
    the selected vector. This distinguishes a permutation from its inverse. -/
theorem execution_slot {row : List (Fin n)} (perm : (List.finRange n).Perm row)
    (payload : Fin n → α) (j : Fin n) :
    payload ((rowOrder perm).toSource j) =
      (row.map payload)[j.val]'(by simp [← perm.length_eq]) := by
  simp [rowOrder]

/-- Every actually selected row is an admissible endpoint presentation at any
    width. The same theorem applies to a concatenated directly nested scope. -/
theorem selected_projection (src tgt : Fin n → Atom) (matrix : List (Fin n) → Nat)
    (row : List (Fin n)) (selected : choose (rank src tgt matrix) (orders (List.finRange n)) = some row)
    (q : GuardedDomainProjection.Quantifier) (scope : DependentCoScope.Scope V n)
    (body : DependentCoScope.Assignment V n → Prop) :
    ∃ perm : (List.finRange n).Perm row, DependentCoScope.nested q scope body ↔
      DependentCoScope.project q (rowOrder perm) scope body := by
  have member := ((choose_unique _ (rank_injective ..) _ _).mp selected).1
  exact ⟨(complete_orders _ _).mp member, DependentCoScope.projected_telescope q _ scope body⟩

#print axioms execution_slot
#print axioms selected_projection
#print axioms canonical_total
#print axioms complete_orders
#print axioms program_replays
#print axioms rank_injective
#print axioms selection_independent
end DependentCoScopeSelection
