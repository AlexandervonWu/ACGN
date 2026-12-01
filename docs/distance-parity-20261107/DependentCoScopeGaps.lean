import DependentCoScopeSelection

namespace DependentCoScopeGaps
open DependentCoScopeSelection (steps payments paidLinks choose choose_unique best)
open PaidDeclarationAlignment (Atom Edit replay)

abbrev Row (m : Nat) := List (Option (Fin m))

/-- Each source either takes an unused target occurrence or, if there are excess
    source slots, is deleted. Unused targets keep their original insertion order. -/
inductive Legal : Nat → List (Fin m) → Row m → Prop where
  | empty : Legal 0 free []
  | pair : j ∈ free → Legal n (free.erase j) row → Legal (n+1) free (some j :: row)
  | drop : free.length < n+1 → Legal n free row → Legal (n+1) free (none :: row)

def rows : Nat → List (Fin m) → List (Row m)
  | 0, _ => [[]]
  | n+1, free =>
    (free.flatMap fun j => (rows n (free.erase j)).map (some j :: ·)) ++
    (if free.length < n+1 then (rows n free).map (none :: ·) else [])

theorem rows_complete (n : Nat) (free : List (Fin m)) (r : Row m) :
    r ∈ rows n free ↔ Legal n free r := by
  induction n generalizing free r with
  | zero =>
    constructor
    · intro h
      obtain rfl : r = [] := by simpa [rows] using h
      exact .empty
    · intro h; cases h; simp [rows]
  | succ n ih =>
    constructor
    · simp only [rows, List.mem_append, List.mem_flatMap, List.mem_map]
      rintro (⟨j,hj,tail,ht,rfl⟩ | hd)
      · exact .pair hj ((ih _ _).mp ht)
      · split at hd
        next excess =>
          obtain ⟨tail,ht,rfl⟩ := List.mem_map.mp hd
          exact .drop excess ((ih _ _).mp ht)
        next => contradiction
    · intro h
      cases h with
      | pair mem tail => exact List.mem_append_left _ (List.mem_flatMap.mpr
          ⟨_, mem, List.mem_map.mpr ⟨_, (ih _ _).mpr tail, rfl⟩⟩)
      | drop excess tail =>
        simp only [rows, List.mem_append, ite_eq_left excess, List.mem_map]
        exact Or.inr ⟨_, (ih _ _).mpr tail, rfl⟩

theorem legal_exists (n : Nat) (free : List (Fin m)) : ∃ r, Legal n free r := by
  induction n generalizing free with
  | zero => exact ⟨[], .empty⟩
  | succ n ih =>
    cases free with
    | nil =>
      have ⟨r,hr⟩ := ih []
      exact ⟨none :: r, .drop (Nat.zero_lt_succ _) hr⟩
    | cons j free =>
      have ⟨r,hr⟩ := ih ((j::free).erase j)
      exact ⟨some j :: r, .pair (by simp) hr⟩

def unused (free : List (Fin m)) : Row m → List (Fin m)
  | [] => free
  | none :: tail => unused free tail
  | some j :: tail => unused (free.erase j) tail

/-- Every target occurs once, either as a paid/uncharged diagonal or as an actual insertion. -/
theorem target_cover (h : Legal n free r) : free.Perm (r.filterMap id ++ unused free r) := by
  induction h with
  | empty => simp [unused]
  | pair mem _ ih => exact (List.perm_cons_erase mem).trans (ih.cons _)
  | drop _ _ ih => exact ih

theorem injective_links (h : Legal n (List.finRange m) r) : (r.filterMap id).Nodup :=
  (List.sublist_append_left _ _).nodup ((target_cover h).nodup (List.nodup_finRange m))

theorem required_gaps (h : Legal n free r) :
    r.length = n ∧ (r.filterMap id).length = min n free.length ∧
    r.length - (r.filterMap id).length = n - free.length ∧
    (unused free r).length = free.length - n := by
  induction h with
  | empty => simp [unused]
  | @pair free j n tail mem _ ih =>
    have len := List.length_erase_of_mem mem
    have pos : 0 < free.length := List.length_pos_of_mem mem
    simp only [List.length_cons, List.filterMap_cons_some (f := id) rfl, unused]
    omega
  | drop excess _ ih =>
    simp only [List.length_cons, List.filterMap_cons_none (f := id) rfl, unused]
    omega

/-- Partition the source in the same stable order as the executable presentation. -/
def paired (xs : List (α × Option β)) : List (α × β) :=
  xs.filterMap (fun (x,j) => j.map (x, ·))

def deleted (xs : List (α × Option β)) : List α :=
  xs.filterMap (fun (x,j) => if j.isNone then some x else none)

theorem source_cover (xs : List (α × Option β)) :
    (xs.map Prod.fst).Perm ((paired xs).map Prod.fst ++ deleted xs) := by
  induction xs with
  | nil => simp [paired, deleted]
  | cons head rest ih =>
    obtain ⟨x, _ | j⟩ := head
    · exact (ih.cons x).trans List.perm_middle.symm
    · exact ih.cons x

theorem target_pairs (xs : List (α × Option β)) :
    (paired xs).map Prod.snd = (xs.map Prod.snd).filterMap id := by
  induction xs with
  | nil => rfl
  | cons head rest ih =>
    obtain ⟨x, _ | j⟩ := head <;> simpa [paired] using ih

/-- Fixed replay charges one per inserted/deleted occurrence, and one per changed
    diagonal. Only a changed diagonal emits a paid link. -/
theorem gapped_replay (pairs : List (Atom × Atom)) (ds ins : List Atom) :
    replay (pairs.map Prod.fst ++ ds)
      (steps pairs ++ ds.map Edit.delete ++ ins.map Edit.insert) =
    some (pairs.map Prod.snd ++ ins, (payments pairs).length + ds.length + ins.length, paidLinks pairs) := by
  induction pairs with
  | nil =>
    simp only [steps, payments, paidLinks, List.map_nil, List.nil_append, List.filter_nil, List.length_nil, Nat.zero_add]
    induction ds with
    | nil =>
      simp only [List.map_nil, List.nil_append, List.length_nil, Nat.zero_add]
      induction ins with
      | nil => rfl
      | cons b ins ih => simp [replay, ih]
    | cons a ds ih => simp [replay, ih, Nat.add_right_comm]
  | cons ab rest ih =>
    obtain ⟨a,b⟩ := ab
    by_cases eq : a.tuple = b.tuple <;>
      simp [steps, payments, paidLinks, replay, eq, Nat.add_right_comm] at ih ⊢ <;> simp_all +arith

/-- The tie code puts a missing target after every target occurrence, as in the
    original-ordinal depth-first search. -/
def code (j : Option (Fin m)) : Nat := j.elim m Fin.val

theorem code_inj : Function.Injective (@code m) := by
  intro a b h
  cases a <;> cases b <;> simp_all [code, Fin.ext_iff] <;> omega

def rank (qCost matrix : Row m → Nat) (r : Row m) : List Nat :=
  qCost r :: matrix r :: r.map code

theorem rank_inj (qCost matrix : Row m → Nat) : Function.Injective (rank qCost matrix) := by
  intro a b h
  exact (List.map_inj_right (fun _ _ h => @code_inj m _ _ h)).mp (List.cons.inj (List.cons.inj h).2).2

theorem minimum_unique (n m : Nat) (qCost matrix : Row m → Nat) :
    ∃ r, choose (rank qCost matrix) (rows n (List.finRange m)) = some r ∧
      Legal n (List.finRange m) r ∧ ∀ t, Legal n (List.finRange m) t → rank qCost matrix r ≤ rank qCost matrix t := by
  let free := List.finRange m
  have ⟨one,h⟩ := legal_exists n free
  have member := (rows_complete n free one).mpr h
  cases he : rows n free with
  | nil => simp [he] at member
  | cons head tail =>
    let r := best (rank qCost matrix) head tail
    have picked : choose (rank qCost matrix) (rows n free) = some r := by rw [he]; rfl
    obtain ⟨hr,least⟩ := (choose_unique _ (rank_inj ..) _ _).mp picked
    exact ⟨r, rfl, (rows_complete ..).mp hr, fun t ht => least t ((rows_complete ..).mpr ht)⟩

/-- This is the Java presentation order: all diagonals by original source slot,
    followed by deleted sources and by unused target slots respectively. -/
def sourceIds (n : Nat) (r : Row m) : List (Fin n × Option (Fin m)) := (List.finRange n).zip r
def sourceOrder (n : Nat) (r : Row m) : List (Fin n) :=
  (paired (sourceIds n r)).map Prod.fst ++ deleted (sourceIds n r)
def targetOrder (r : Row m) : List (Fin m) := r.filterMap id ++ unused (List.finRange m) r

theorem source_order_perm (h : Legal n (List.finRange m) r) : (List.finRange n).Perm (sourceOrder n r) := by
  have cover := source_cover (sourceIds n r)
  have eq : ((List.finRange n).zip r).map Prod.fst = List.finRange n := List.map_fst_zip (by
    simp [(required_gaps h).1])
  simpa [sourceIds, eq, sourceOrder] using cover

/-- Unequal widths do not identify the endpoints: each owns its own full
    assignment and guard transport, including slots that have no diagonal. -/
theorem endpoint_projections (h : Legal n (List.finRange m) r)
    (q : GuardedDomainProjection.Quantifier) (src : DependentCoScope.Scope V n)
    (tgt : DependentCoScope.Scope V m) (P : DependentCoScope.Assignment V n → Prop)
    (Q : DependentCoScope.Assignment V m → Prop) :
    (DependentCoScope.nested q src P ↔ DependentCoScope.project q
      (DependentCoScopeSelection.rowOrder (source_order_perm h)) src P) ∧
    (DependentCoScope.nested q tgt Q ↔ DependentCoScope.project q
      (DependentCoScopeSelection.rowOrder (target_cover h)) tgt Q) :=
  ⟨DependentCoScope.projected_telescope .., DependentCoScope.projected_telescope ..⟩

def atomPairs (src : Fin n → Atom) (tgt : Fin m → Atom) (r : Row m) :=
  (paired (sourceIds n r)).map (fun (i,j) => (src i,tgt j))
def deletions (src : Fin n → Atom) (r : Row m) := (deleted (sourceIds n r)).map src
def insertions (tgt : Fin m → Atom) (r : Row m) := (unused (List.finRange m) r).map tgt
def edits (src : Fin n → Atom) (tgt : Fin m → Atom) (r : Row m) :=
  steps (atomPairs src tgt r) ++ (deletions src r).map Edit.delete ++ (insertions tgt r).map Edit.insert
def tariff (src : Fin n → Atom) (tgt : Fin m → Atom) (r : Row m) :=
  (payments (atomPairs src tgt r)).length + (deletions src r).length + (insertions tgt r).length

theorem original_occurrences_replay (src : Fin n → Atom) (tgt : Fin m → Atom)
    (h : Legal n (List.finRange m) r) :
    replay ((sourceOrder n r).map src) (edits src tgt r) =
      some ((targetOrder r).map tgt, tariff src tgt r, paidLinks (atomPairs src tgt r)) := by
  have lengths : r.length ≤ (List.finRange n).length := by simp [(required_gaps h).1]
  have dest := target_pairs (sourceIds n r)
  rw [sourceIds, List.map_snd_zip lengths] at dest
  have exec := gapped_replay (atomPairs src tgt r) (deletions src r) (insertions tgt r)
  simpa [atomPairs, deletions, insertions, sourceOrder, targetOrder, edits, tariff,
    List.map_map, Function.comp_def, List.map_append, ←dest, sourceIds] using exec

/-- Both component costs and ordinal ties are compared on the same chosen injection
    whose paid declaration program consumes the original endpoint presentations. -/
theorem canonical_gapped_total (src : Fin n → Atom) (tgt : Fin m → Atom) (matrix : Row m → Nat) :
    ∃ r, choose (rank (tariff src tgt) matrix) (rows n (List.finRange m)) = some r ∧
      Legal n (List.finRange m) r ∧
      (∀ t, Legal n (List.finRange m) t → rank (tariff src tgt) matrix r ≤ rank (tariff src tgt) matrix t) ∧
      replay ((sourceOrder n r).map src) (edits src tgt r) =
        some ((targetOrder r).map tgt, tariff src tgt r, paidLinks (atomPairs src tgt r)) := by
  obtain ⟨r,selected,legal,least⟩ := minimum_unique n m (tariff src tgt) matrix
  exact ⟨r,selected,legal,least,original_occurrences_replay src tgt legal⟩

/-- Lookup of a registered external variable by its endpoint-local alpha name. -/
structure Names (n : Nat) where
  name : Fin n → String
  lookup : String → Option (Fin n)
  issued : ∀ i, lookup (name i) = some i

def readCharge [DecidableEq α] (link : Option α) (actual : α) : Nat :=
  if link = some actual then 0 else 1

/-- For any fixed partial map, names and projected binding indices give the
    same update charge for a registered external variable. A gap costs one
    even if source and target happen to use the same alpha spelling. -/
theorem registered_read_charge (link : Fin n → Option (Fin m)) (a : Names n) (b : Names m)
    (p : DependentCoScope.Order n) (q : DependentCoScope.Order m) (i : Fin n) (j : Fin m) :
    readCharge (((a.lookup (a.name i)).bind link).map b.name) (b.name j) =
    readCharge ((link (p.toSource (p.toCoord i))).map q.toCoord) (q.toCoord j) := by
  rw [a.issued, p.recover]
  have bn : Function.Injective b.name := fun x y h => Option.some.inj (by
    rw [←b.issued x, ←b.issued y, h])
  have qi : Function.Injective q.toCoord := q.recover.injective
  cases h : link i with
  | none => simp [readCharge, h]
  | some t => simp [readCharge, h, bn.eq_iff, qi.eq_iff]

/-- The ordered costs agree for every list of bound reads, including repeats,
    under arbitrary endpoint orders and unequal widths. -/
theorem registered_read_program (link : Fin n → Option (Fin m)) (a : Names n) (b : Names m)
    (p : DependentCoScope.Order n) (q : DependentCoScope.Order m) (reads : List (Fin n × Fin m)) :
    reads.map (fun (i,j) => readCharge (((a.lookup (a.name i)).bind link).map b.name) (b.name j)) =
    reads.map (fun (i,j) => readCharge ((link (p.toSource (p.toCoord i))).map q.toCoord) (q.toCoord j)) := by
  apply List.map_congr_left
  rintro ⟨i,j⟩ _
  exact registered_read_charge link a b p q i j

#print axioms registered_read_program
#print axioms rows_complete
#print axioms injective_links
#print axioms required_gaps
#print axioms endpoint_projections
#print axioms canonical_gapped_total
end DependentCoScopeGaps
