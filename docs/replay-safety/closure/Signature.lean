/- Full unary carrier evidence is optional. A declaration typed as integer
   remains an occurrence of the very same subset at the very same time. -/
namespace SignatureAdmission

inductive Kind where
  | integer | relation (width : Nat) | other
  deriving DecidableEq

structure Occ (Module Name : Type) where
  owner : Module
  name : Name
  kind : Kind

variable {M N : Type} [DecidableEq M] [DecidableEq N]

def admit (decl leaf : Occ M N) : Option (Occ M N × Bool) :=
  if leaf.owner = decl.owner ∧ leaf.name = decl.name ∧ leaf.kind = decl.kind then
    match leaf.kind with
    | .integer => some (leaf, false)
    | .relation 1 => some (leaf, true)
    | _ => none
  else none

theorem sound {decl leaf result : Occ M N} {full : Bool}
    (h : admit decl leaf = some (result, full)) :
    result = leaf ∧ leaf = decl ∧
    ((full = true ∧ leaf.kind = .relation 1) ∨ (full = false ∧ leaf.kind = .integer)) := by
  unfold admit at h
  split at h
  · rename_i he
    have eq : leaf = decl := by
      cases leaf; cases decl; simp_all
    split at h <;> simp_all
  · contradiction

theorem integer_subset (m : M) (n : N) :
    let d : Occ M N := ⟨m,n,.integer⟩
    admit d d = some (d,false) := by simp [admit]

theorem unary_carrier (m : M) (n : N) :
    let d : Occ M N := ⟨m,n,.relation 1⟩
    admit d d = some (d,true) := by simp [admit]

-- State-dependent valuations are arbitrary, in particular different subsets
-- with the same primitive type need not have the same extension.
theorem preserves_in_context {Time Value Result : Type} {decl leaf result : Occ M N} {full : Bool}
    (h : admit decl leaf = some (result, full))
    (eval : M → N → Time → Value) (context : (Time → Value) → Result) :
    context (eval result.owner result.name) = context (eval decl.owner decl.name) := by
  obtain ⟨rfl, rfl, _⟩ := sound h
  rfl
end SignatureAdmission
