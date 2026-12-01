import DependentCoScopeSelection
import PaidImportedBinding

namespace DependentCoScopeImports
open TemporalPhaseLocalBinding (BinderOrigin PhaseImport TemporalPhaseRole)
open DependentCoScope (Order)

/-- A descendant read records the original slot, lexical issuer and phase path. -/
structure Read (n : Nat) where
  slot : Fin n
  observed : PhaseImport
  pathEdits : List (TemporalPhaseRole × TemporalPhaseRole)

/-- The map selected at the issuer is the only map used by the descendant.
    Source slots are in execution order. The target original at that position is
    recovered by toSource. Charges belong to their respective paid components. -/
def resolve (order : Order n) (source target : Fin n → BinderOrigin) (r : Read n) :
    Option PhaseImport := do
  if r.observed.origin ≠ source r.slot then none
  else
    let (path, _) ← PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits
    pure ⟨target (order.toSource r.slot), path⟩

def issued (order : Order n) (src tgt : Fin n → BinderOrigin)
    (r : Read n) (o : PhaseImport) : Prop :=
  r.observed.origin = src r.slot ∧ o.origin = tgt (order.toSource r.slot) ∧
  ∃ cost, PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits =
    some (o.targetPath, cost)

def corresponding (rel : α → β → Prop) : List α → List β → Prop
  | [], [] => True
  | x :: xs, y :: ys => rel x y ∧ corresponding rel xs ys
  | _, _ => False

theorem resolve_one (order : Order n) (src tgt : Fin n → BinderOrigin)
    (r : Read n) (o : PhaseImport) :
    resolve order src tgt r = some o ↔ issued order src tgt r o := by
  cases o with
  | mk origin targetPath =>
    by_cases ok : r.observed.origin = src r.slot
    · cases h : PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits with
      | none => simp [resolve, issued, ok, h]
      | some pair => cases pair; simp [resolve, issued, ok, h, eq_comm]
    · simp [resolve, issued, ok]

/-- Characterizes successful replay for the entire ordered sequence, including
    repeated reads from the same owner at different temporal paths. -/
theorem resolve_iff (order : Order n) (src tgt : Fin n → BinderOrigin)
    (reads : List (Read n)) (outputs : List PhaseImport) :
    reads.mapM (resolve order src tgt) = some outputs ↔
    corresponding (issued order src tgt) reads outputs := by
  induction reads generalizing outputs with
  | nil => cases outputs <;> simp [corresponding]
  | cons r rest ih =>
    rw [List.mapM_cons]
    cases h : resolve order src tgt r with
    | none =>
      have bad (o) : ¬issued order src tgt r o := fun valid => by
        simpa [h] using (resolve_one order src tgt r o).mpr valid
      cases outputs <;> simp [corresponding, bad]
    | some o =>
      have exactOutput (x) : issued order src tgt r x ↔ o = x := by
        rw [←resolve_one, h, Option.some.injEq]
      cases ht : rest.mapM (resolve order src tgt) with
      | none =>
        have bad (os) : ¬corresponding (issued order src tgt) rest os := fun valid => by
          simpa [ht] using (ih os).mpr valid
        cases outputs <;> simp [corresponding, bad]
      | some tail =>
        have exactTail (os) : corresponding (issued order src tgt) rest os ↔ tail = os := by
          rw [←ih, ht, Option.some.injEq]
        cases outputs <;> simp [corresponding, exactOutput, exactTail]

/-- Replacing even one issuer fails the whole sequence, independently of its
    position, temporal branch or whether the slot also occurs elsewhere. -/
theorem foreign_origin_fails (order : Order n) (src tgt : Fin n → BinderOrigin)
    (reads : List (Read n)) (r : Read n) (member : r ∈ reads)
    (foreign : r.observed.origin ≠ src r.slot) :
    reads.mapM (resolve order src tgt) = none := by
  induction reads with
  | nil => simp at member
  | cons x xs ih =>
    rw [List.mapM_cons]
    rcases List.mem_cons.mp member with h | h
    · subst x
      simp [resolve, foreign]
    · rw [ih h]
      cases resolve order src tgt x <;> rfl

/-- The same selected permutation supports both the dependent guard projection
    at the issuing phase and the exact ordered imports of its descendants. -/
theorem selected_scope_and_imports (a b : Fin n → PaidDeclarationAlignment.Atom)
    (matrix : List (Fin n) → Nat) (row : List (Fin n))
    (selected : DependentCoScopeSelection.choose (DependentCoScopeSelection.rank a b matrix)
      (DependentCoScopeSelection.orders (List.finRange n)) = some row)
    (q : GuardedDomainProjection.Quantifier) (scope : DependentCoScope.Scope V n)
    (body : DependentCoScope.Assignment V n → Prop) (src tgt : Fin n → BinderOrigin) :
    ∃ perm : (List.finRange n).Perm row,
      let o := DependentCoScopeSelection.rowOrder perm
      (DependentCoScope.nested q scope body ↔ DependentCoScope.project q o scope body) ∧
      ∀ reads outputs, reads.mapM (resolve o src tgt) = some outputs ↔
        corresponding (issued o src tgt) reads outputs := by
  obtain ⟨perm, projection⟩ := DependentCoScopeSelection.selected_projection a b matrix row selected q scope body
  exact ⟨perm, projection, fun reads outputs => resolve_iff _ _ _ reads outputs⟩

/-- A rectangular declaration path can contain gaps on both sides. The matrix
    may choose a residual bijection between compatible keeps while every paid
    link and both sets of gaps stay fixed at the issuer. -/
structure ExtendsPath (links : Fin n → Option (Fin m))
    (paid : List (Fin n × Fin m)) (deleted : List (Fin n)) (inserted : List (Fin m)) : Prop where
  update : ∀ p ∈ paid, links p.1 = some p.2
  delete : ∀ i ∈ deleted, links i = none
  insert : ∀ j ∈ inserted, ∀ i, links i ≠ some j

def resolvePartial (links : Fin n → Option (Fin m)) (src : Fin n → BinderOrigin)
    (tgt : Fin m → BinderOrigin) (r : Read n) : Option (Fin m × PhaseImport) := do
  let j ← links r.slot
  if r.observed.origin ≠ src r.slot then none
  else
    let (path, _) ← PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits
    pure (j, ⟨tgt j, path⟩)

theorem partial_issued (links : Fin n → Option (Fin m)) (src : Fin n → BinderOrigin)
    (tgt : Fin m → BinderOrigin) (r : Read n) (j : Fin m) (o : PhaseImport) :
    resolvePartial links src tgt r = some (j, o) ↔
    links r.slot = some j ∧ r.observed.origin = src r.slot ∧ o.origin = tgt j ∧
      ∃ cost, PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits =
        some (o.targetPath, cost) := by
  cases hj : links r.slot with
  | none => simp [resolvePartial, hj]
  | some k =>
    cases o
    by_cases ok : r.observed.origin = src r.slot
    · cases h : PaidImportedBinding.replayRoles r.observed.targetPath r.pathEdits with
      | none => simp [resolvePartial, hj, ok, h]
      | some pair => cases pair; simp [resolvePartial, hj, ok, h]; grind
    · simp [resolvePartial, hj, ok]

/-- For any source and target widths and any descendant phase path, the
    selected matrix transport preserves paid links and cannot reuse either gap. -/
theorem partial_path_obligations {links : Fin n → Option (Fin m)}
    (valid : ExtendsPath links paid deleted inserted) (src : Fin n → BinderOrigin)
    (tgt : Fin m → BinderOrigin) (r : Read n) :
    (∀ k, (r.slot,k) ∈ paid → ∀ j o, resolvePartial links src tgt r = some (j,o) → j = k) ∧
    (r.slot ∈ deleted → resolvePartial links src tgt r = none) ∧
    (∀ j ∈ inserted, ∀ o, resolvePartial links src tgt r ≠ some (j,o)) := by
  constructor
  · intro k hk j o h
    have hj := ((partial_issued links src tgt r j o).mp h).1
    exact Option.some.inj (hj.symm.trans (valid.update (r.slot,k) hk))
  constructor
  · intro h
    simp [resolvePartial, valid.delete r.slot h]
  · intro j hj o h
    exact valid.insert j hj r.slot ((partial_issued links src tgt r j o).mp h).1

#print axioms partial_issued
#print axioms partial_path_obligations
#print axioms selected_scope_and_imports
#print axioms resolve_iff
#print axioms foreign_origin_fails
end DependentCoScopeImports
