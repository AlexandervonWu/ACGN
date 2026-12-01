import DependentCoScopeGaps

namespace DependentCoScopePruning

abbrev Counts (k : Nat) := Fin k → Nat

def sumOn (keys : List (Fin k)) (f : Counts k) : Nat := (keys.map f).sum
def width (l : Counts k) : Nat := sumOn (List.finRange k) l
def meet (l r : Counts k) : Nat := width (fun i => min (l i) (r i))
def remaining (l r : Counts k) := max (width l) (width r) - meet l r
def dec (l : Counts k) (x : Fin k) : Counts k := fun i => if i = x then l i - 1 else l i

private theorem sum_perm (f : Counts k) {xs ys : List (Fin k)} (h : xs.Perm ys) : sumOn xs f = sumOn ys f := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simpa [sumOn] using ih
  | swap => simp [sumOn, Nat.add_left_comm]
  | trans _ _ ih jh => exact ih.trans jh

private theorem split_key (f : Counts k) (x : Fin k) :
    width f = f x + sumOn ((List.finRange k).erase x) f := by
  simpa [width,sumOn] using sum_perm f (List.perm_cons_erase (List.mem_finRange x))

private theorem isolate (f g : Counts k) (x : Fin k) (outside : ∀ i, i ≠ x → f i = g i) :
    width f + g x = width g + f x := by
  have same : ((List.finRange k).erase x).map f = ((List.finRange k).erase x).map g := by
    apply List.map_congr_left
    intro i hi
    apply outside
    rintro rfl
    exact (List.nodup_finRange k).not_mem_erase hi
  rw [split_key f x, split_key g x]
  simp only [sumOn,same]
  omega

theorem dec_width (l : Counts k) (x : Fin k) (positive : 0 < l x) :
    width (dec l x) + 1 = width l := by
  have h := isolate l (dec l x) x (by intro i hi; simp [dec,hi])
  simp [dec] at h
  omega

private theorem sum_monotone (f g : Counts k) (keys : List (Fin k)) (h : ∀ i, f i ≤ g i) :
    sumOn keys f ≤ sumOn keys g := by
  induction keys with
  | nil => exact Nat.le_refl 0
  | cons x _ ih => exact Nat.add_le_add (h x) ih

private theorem meet_bound (l r : Counts k) : meet l r ≤ max (width l) (width r) :=
  Nat.le_trans (sum_monotone _ _ _ (fun i => Nat.min_le_left (l i) (r i))) (Nat.le_max_left ..)

private theorem left_loss (l r : Counts k) (x : Fin k) (positive : 0 < l x) :
    meet l r = meet (dec l x) r + (if l x ≤ r x then 1 else 0) := by
  have h := isolate (fun i => min (l i) (r i)) (fun i => min (dec l x i) (r i)) x
    (by intro i hi; simp [dec,hi])
  change meet l r + min (dec l x x) (r x) = meet (dec l x) r + min (l x) (r x) at h
  simp [dec] at h
  split <;> omega

private theorem right_loss (l r : Counts k) (y : Fin k) (positive : 0 < r y) :
    meet l r = meet l (dec r y) + (if r y ≤ l y then 1 else 0) := by
  simpa [meet,Nat.min_comm] using left_loss r l y positive

/-- An available diagonal costs one iff its two original payloads differ. The
    histogram potential is exact for this step precisely under Java's test. -/
theorem diagonal_bound (l r : Counts k) (x y : Fin k) (p : 0 < l x) (q : 0 < r y) :
    let fee := if x = y then 0 else 1
    let next := remaining (dec l x) (dec r y)
    remaining l r ≤ fee + next ∧
      (remaining l r = fee + next ↔ x = y ∨ (r x < l x ∧ l y < r y)) := by
  dsimp only
  have hl := dec_width l x p
  have hr := dec_width r y q
  have bounds := meet_bound l r
  have nextBound := meet_bound (dec l x) (dec r y)
  have a := left_loss l r x p
  have b := right_loss (dec l x) r y q
  by_cases eq : x = y
  · subst y
    simp [dec] at b
    simp [remaining]
    split at a <;> split at b <;> omega
  · simp [dec, Ne.symm eq] at b
    simp [remaining,eq]
    split at a <;> split at b <;> omega

/-- A deletion is available when the source is longer. Spending one unit leaves
    the minimum attainable precisely when its payload exceeds target demand. -/
theorem delete_bound (l r : Counts k) (x : Fin k) (p : 0 < l x) (excess : width r < width l) :
    remaining l r ≤ 1 + remaining (dec l x) r ∧
      (remaining l r = 1 + remaining (dec l x) r ↔ r x < l x) := by
  have hl := dec_width l x p
  have bounds := meet_bound l r
  have nextBound := meet_bound (dec l x) r
  have a := left_loss l r x p
  simp only [remaining]
  split at a <;> omega

/-- With no source occurrences left, every untouched target costs one insertion. -/
theorem terminal (l r : Counts k) (done : width l = 0) : remaining l r = width r := by
  have bounds := sum_monotone (fun i => min (l i) (r i)) l (List.finRange k)
    (fun i => Nat.min_le_left ..)
  change meet l r ≤ width l at bounds
  simp [remaining,done,show meet l r = 0 by omega]

/-- If an equal target is absent and the next source may not be deleted, some
    target has excess payload. This proves existence of a tight move for every
    chosen (positive) next source, including when either remaining width is one. -/
theorem tight_move (l r : Counts k) (x : Fin k) (p : 0 < l x) :
    (∃ y, 0 < r y ∧ remaining l r = (if x = y then 0 else 1) + remaining (dec l x) (dec r y)) ∨
    (width r < width l ∧ remaining l r = 1 + remaining (dec l x) r) := by
  by_cases same : 0 < r x
  · exact Or.inl ⟨x,same,(diagonal_bound l r x x p same).2.mpr (Or.inl rfl)⟩
  by_cases excess : width r < width l
  · exact Or.inr ⟨excess,(delete_bound l r x p excess).2.mpr (by omega)⟩
  have surplus : ∃ y, l y < r y := by
    apply Classical.byContradiction
    intro h
    have le (i : Fin k) : r i ≤ l i := Nat.le_of_not_gt (fun hi => h ⟨i,hi⟩)
    have tails := sum_monotone r l ((List.finRange k).erase x) le
    rw [split_key r x,split_key l x] at excess
    omega
  obtain ⟨y,hy⟩ := surplus
  have q : 0 < r y := by omega
  exact Or.inl ⟨y,q,(diagonal_bound l r x y p q).2.mpr (Or.inr ⟨by omega,hy⟩)⟩

inductive Move (k : Nat) where
  | pair (x y : Fin k)
  | drop (x : Fin k)

def Move.source : Move k → Fin k
  | .pair x _ | .drop x => x

/-- Runs identify the selected payload at each occurrence. Distinct occurrences
    of one payload remain separate choices in the original-slot row. -/
inductive Run : Counts k → Counts k → List (Move k) → Nat → Prop where
  | stop : width l = 0 → Run l r [] (width r)
  | pair : 0 < l x → 0 < r y → Run (dec l x) (dec r y) ms c →
      Run l r (.pair x y :: ms) ((if x = y then 0 else 1) + c)
  | drop : 0 < l x → width r < width l → Run (dec l x) r ms c →
      Run l r (.drop x :: ms) (1+c)

def survives (l r : Counts k) : List (Move k) → Prop
  | [] => True
  | .pair x y :: ms => (x = y ∨ (r x < l x ∧ l y < r y)) ∧ survives (dec l x) (dec r y) ms
  | .drop x :: ms => r x < l x ∧ survives (dec l x) r ms

theorem lower_bound (run : Run l r ms c) : remaining l r ≤ c := by
  induction run with
  | stop done => exact Nat.le_of_eq (terminal _ _ done)
  | pair p q _ ih =>
    exact Nat.le_trans (diagonal_bound _ _ _ _ p q).1 (Nat.add_le_add_left ih _)
  | drop p excess _ ih =>
    exact Nat.le_trans (delete_bound _ _ _ p excess).1 (Nat.add_le_add_left ih _)

/-- The count-pruning predicate retains every minimizer, including all ties for
    the subsequent matrix comparison. It rejects every larger declaration tariff. -/
theorem pruning_exact (run : Run l r ms c) : c = remaining l r ↔ survives l r ms := by
  induction run with
  | stop done => simp [survives,terminal _ _ done]
  | pair p q tail ih =>
    have ⟨bound,tight⟩ := diagonal_bound _ _ _ _ p q
    have lower := lower_bound tail
    simp only [survives,←tight,←ih]
    omega
  | drop p excess tail ih =>
    have ⟨bound,tight⟩ := delete_bound _ _ _ p excess
    have lower := lower_bound tail
    simp only [survives,←tight,←ih]
    omega

def counts (xs : List (Fin k)) : Counts k := fun i => xs.count i

private theorem consume_head (x : Fin k) (xs : List (Fin k)) :
    dec (counts (x :: xs)) x = counts xs := by
  funext i
  by_cases eq : i = x <;> simp [counts,dec,eq,Ne.symm]

/-- Any original ordering of source occurrences extends to a saturated minimum
    program. Terminal insertions consume exactly the unused target histogram. -/
theorem attained_for_order (xs : List (Fin k)) (r : Counts k) :
    ∃ ms, ms.map Move.source = xs ∧ Run (counts xs) r ms (remaining (counts xs) r) := by
  induction xs generalizing r with
  | nil =>
    have zero : width (counts ([] : List (Fin k))) = 0 := by
      unfold width sumOn
      induction List.finRange k with
      | nil => rfl
      | cons _ _ ih => simpa [counts] using ih
    exact ⟨[],rfl,terminal _ _ zero ▸ Run.stop zero⟩
  | cons x xs ih =>
    have p : 0 < counts (x :: xs) x := by simp [counts]
    rcases tight_move _ r x p with ⟨y,q,h⟩ | ⟨excess,h⟩
    · have ⟨ms,src,tail⟩ := ih (dec r y)
      refine ⟨.pair x y :: ms,by simp [Move.source,src],?_⟩
      rw [h]
      apply Run.pair p q
      simpa [consume_head] using tail
    · have ⟨ms,src,tail⟩ := ih r
      refine ⟨.drop x :: ms,by simp [Move.source,src],?_⟩
      rw [h]
      apply Run.drop p excess
      simpa [consume_head] using tail

open DependentCoScopeGaps (Legal Row paired deleted unused sourceIds)
open DependentCoScopeSelection (payments)
open PaidDeclarationAlignment (Atom)

private theorem width_counts (xs : List (Fin k)) : width (counts xs) = xs.length := by
  induction xs with
  | nil =>
    unfold width sumOn
    induction List.finRange k with
    | nil => rfl
    | cons _ _ ih => simpa [counts] using ih
  | cons x xs ih =>
    have h := dec_width (counts (x :: xs)) x (by simp [counts])
    rw [consume_head,ih] at h
    exact h.symm

private theorem erase_counts (f : Fin m → Fin k) {free : List (Fin m)} {j : Fin m} (mem : j ∈ free) :
    dec (counts (free.map f)) (f j) = counts ((free.erase j).map f) := by
  have perm := (List.perm_cons_erase mem).map f
  have eq : counts (free.map f) = counts (f j :: (free.erase j).map f) := by
    funext i; exact perm.count_eq i
  rw [eq,consume_head]

def moves (sk : α → Fin k) (tk : Fin m → Fin k) (xs : List (α × Option (Fin m))) :=
  xs.map fun (i,j) => j.elim (Move.drop (sk i)) (fun y => Move.pair (sk i) (tk y))

private def charge (src : α → Atom) (tgt : Fin m → Atom) (free : List (Fin m))
    (ids : List α) (r : Row m) :=
  (payments ((paired (ids.zip r)).map (fun (i,j) => (src i,tgt j)))).length +
    (deleted (ids.zip r)).length + (unused free r).length

/-- Histogram updates implement the actual chosen original occurrences, even
    when distinct targets have the same cardinality. The sole payload premise
    identifies exactly the zero-cost tuple diagonals in this rectangular scope. -/
private theorem row_run (src : α → Atom) (tgt : Fin m → Atom) (sk : α → Fin k) (tk : Fin m → Fin k)
    (same : ∀ i j, (src i).tuple = (tgt j).tuple ↔ sk i = tk j)
    (legal : Legal n free r) (ids : List α) (len : ids.length = n) :
    Run (counts (ids.map sk)) (counts (free.map tk)) (moves sk tk (ids.zip r)) (charge src tgt free ids r) := by
  induction legal generalizing ids with
  | @empty free =>
    obtain rfl : ids = [] := List.length_eq_zero_iff.mp len
    have h := Run.stop (r := counts (free.map tk)) (width_counts ([] : List (Fin k)))
    simpa [charge,moves,paired,deleted,unused,payments,width_counts] using h
  | @pair free j n tail mem _ ih =>
    obtain _ | ⟨i,ids⟩ := ids
    · contradiction
    have len' : ids.length = n := by simpa using len
    have p : 0 < counts ((i :: ids).map sk) (sk i) := by simp [counts]
    have q : 0 < counts (free.map tk) (tk j) := List.count_pos_iff.mpr (List.mem_map_of_mem mem)
    have tailRun := ih ids len'
    rw [←erase_counts tk mem,←consume_head (sk i)] at tailRun
    have h := Run.pair p q tailRun
    by_cases eq : sk i = tk j
    · simpa [charge,moves,paired,deleted,unused,payments,(same i j).mpr eq,eq] using h
    · simpa +arith [charge,moves,paired,deleted,unused,payments,mt (same i j).mp eq,eq] using h
  | @drop n free tail excess _ ih =>
    obtain _ | ⟨i,ids⟩ := ids
    · contradiction
    have len' : ids.length = n := by simpa using len
    have p : 0 < counts ((i :: ids).map sk) (sk i) := by simp [counts]
    have wider : width (counts (free.map tk)) < width (counts ((i :: ids).map sk)) := by
      simpa [width_counts,len'] using excess
    have tailRun := ih ids len'
    rw [←consume_head (sk i)] at tailRun
    simpa +arith [charge,moves,paired,deleted,unused,payments] using Run.drop p wider tailRun

def sourceCounts (sk : Fin n → Fin k) := counts ((List.finRange n).map sk)
def targetCounts (tk : Fin m → Fin k) := counts ((List.finRange m).map tk)

/-- The iff concerns the very same row and tariff whose native-style edit program
    consumes both endpoints in DependentCoScopeGaps.original_occurrences_replay. -/
theorem row_pruning_exact (src : Fin n → Atom) (tgt : Fin m → Atom)
    (sk : Fin n → Fin k) (tk : Fin m → Fin k) (same : ∀ i j, (src i).tuple = (tgt j).tuple ↔ sk i = tk j)
    (legal : Legal n (List.finRange m) r) :
    DependentCoScopeGaps.tariff src tgt r = remaining (sourceCounts sk) (targetCounts tk) ↔
      survives (sourceCounts sk) (targetCounts tk) (moves sk tk (sourceIds n r)) := by
  have run := row_run src tgt sk tk same legal (List.finRange n) List.length_finRange
  simpa [DependentCoScopeGaps.tariff,charge,DependentCoScopeGaps.atomPairs,DependentCoScopeGaps.deletions,
    DependentCoScopeGaps.insertions,sourceCounts,targetCounts,sourceIds] using pruning_exact run

/-- Every source order also admits an optimal original-slot row: a positive
    target count always has a particular unused target occurrence to consume. -/
theorem surviving_row (ids : List α) (free : List (Fin m)) (sk : α → Fin k) (tk : Fin m → Fin k) :
    ∃ row, Legal ids.length free row ∧
      survives (counts (ids.map sk)) (counts (free.map tk)) (moves sk tk (ids.zip row)) := by
  induction ids generalizing free with
  | nil => exact ⟨[],.empty,True.intro⟩
  | cons i ids ih =>
    let l := counts ((i :: ids).map sk)
    let r := counts (free.map tk)
    have p : 0 < l (sk i) := by simp [l,counts]
    rcases tight_move l r (sk i) p with ⟨y,q,step⟩ | ⟨excess,step⟩
    · have mem : y ∈ free.map tk := List.count_pos_iff.mp q
      obtain ⟨j,hj,rfl⟩ := List.mem_map.mp mem
      obtain ⟨tail,hlegal,hkeep⟩ := ih (free.erase j)
      refine ⟨some j :: tail,.pair hj hlegal,⟨(diagonal_bound l r _ _ p q).2.mp step,?_⟩⟩
      change survives (dec l (sk i)) (dec r (tk j)) (moves sk tk (ids.zip tail))
      simpa [l,r,erase_counts tk hj,consume_head] using hkeep
    · obtain ⟨tail,hlegal,hkeep⟩ := ih free
      have wider : free.length < ids.length + 1 := by simpa [l,r,width_counts] using excess
      refine ⟨none :: tail,.drop wider hlegal,⟨(delete_bound l r _ p excess).2.mp step,?_⟩⟩
      change survives (dec l (sk i)) r (moves sk tk (ids.zip tail))
      simpa [l,r,consume_head] using hkeep

/-- The actual charged original-slot rows retained by the histogram test are
    exactly the minimizers of the tariff in canonical_gapped_total. Hence
    restricting that selection to surviving rows leaves every matrix tie available. -/
theorem preserves_all_minimum_rows (src : Fin n → Atom) (tgt : Fin m → Atom)
    (sk : Fin n → Fin k) (tk : Fin m → Fin k) (same : ∀ i j, (src i).tuple = (tgt j).tuple ↔ sk i = tk j)
    (legal : Legal n (List.finRange m) r) :
    (∀ t, Legal n (List.finRange m) t →
        DependentCoScopeGaps.tariff src tgt r ≤ DependentCoScopeGaps.tariff src tgt t) ↔
      survives (sourceCounts sk) (targetCounts tk) (moves sk tk (sourceIds n r)) := by
  let fee := DependentCoScopeGaps.tariff src tgt
  let bound := remaining (sourceCounts sk) (targetCounts tk)
  have lb (t : Row m) (ht : Legal n (List.finRange m) t) : bound ≤ fee t := by
    have run := row_run src tgt sk tk same ht (List.finRange n) List.length_finRange
    simpa [fee,bound,sourceCounts,targetCounts,DependentCoScopeGaps.tariff,charge,DependentCoScopeGaps.atomPairs,
      DependentCoScopeGaps.deletions,DependentCoScopeGaps.insertions,sourceIds] using lower_bound run
  rw [←row_pruning_exact src tgt sk tk same legal]
  constructor
  · intro minimum
    obtain ⟨t, ht, survivesT⟩ := surviving_row (List.finRange n) (List.finRange m) sk tk
    rw [List.length_finRange] at ht
    have attained := (row_pruning_exact src tgt sk tk same ht).mpr survivesT
    exact Nat.le_antisymm (attained ▸ minimum t ht) (lb r legal)
  · intro attained t ht
    exact attained ▸ lb t ht

#print axioms preserves_all_minimum_rows
#print axioms row_pruning_exact
#print axioms diagonal_bound
#print axioms delete_bound
#print axioms pruning_exact
#print axioms attained_for_order
end DependentCoScopePruning
