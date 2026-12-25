import Std

/-!
Assignment semantics for a SET binder with arbitrary upper bound and matrix.
The observation may include further dependent binders and counting. The
arity flag and subset guard are supplied by the lowering and printing steps.
-/
namespace ReplaySafety.UnarySet

abbrev Relation (T : Type) := T → Prop
variable {T : Type}

def within (r upper : Relation T) : Prop := ∀ x, r x → upper x

def singleton (r : Relation T) : Prop := ∃ a, ∀ b, r b ↔ b = a

/-- An undecorated unary declaration includes an implicit ONE.
    Other domain restrictions are carried by the surrounding matrix. -/
def readsAs (unary explicitSet : Bool) (upper r : Relation T) : Prop :=
  within r upper ∧ (unary = true → explicitSet = false → singleton r)

/-- Exact criterion for a spelling to admit every source assignment.
    Even the empty upper bound reveals an implicit singleton test. -/
theorem exact_iff (unary explicitSet : Bool) (upper : Relation T) :
    (∀ r, readsAs unary explicitSet upper r ↔ within r upper) ↔
    (unary = true → explicitSet = true) := by
  constructor
  · intro all h
    cases he : explicitSet with
    | true => rfl
    | false =>
      have empty := (all (fun _ => False)).mpr (fun _ bad => bad.elim)
      obtain ⟨a, ha⟩ := empty.2 h he
      exact ((ha a).mpr rfl).elim
  · intro h r
    exact ⟨And.left, fun w => ⟨w, fun u e => Bool.noConfusion ((h u).symm.trans e)⟩⟩

/-- Print SET explicitly at arity one. A widened domain can carry a guard
    for the original bound, which may depend on the enclosing environment.
    The whole assignment predicate is preserved before any observation. -/
theorem guarded_roundtrip {Env Result : Type}
    (unary : Bool) (bound carrier : Env → Relation T)
    (covers : ∀ ρ, within (bound ρ) (carrier ρ))
    (observe : (Env → Relation T → Prop) → Result) :
    observe (fun ρ r => within r (bound ρ)) =
    observe (fun ρ r => readsAs unary unary (carrier ρ) r ∧ within r (bound ρ)) := by
  apply congrArg observe
  funext ρ r
  apply propext
  rw [(exact_iff unary unary (carrier ρ)).mpr id r]
  exact ⟨fun h => ⟨fun x hx => covers ρ x (h x hx), h⟩, And.right⟩

/-- The direct, unguarded case also works for every formula context. -/
theorem roundtrip {Result : Type} (unary : Bool) (bound : Relation T)
    (observe : (Relation T → Prop) → Result) :
    observe (readsAs unary unary bound) = observe (fun r => within r bound) :=
  congrArg observe (funext fun r => propext ((exact_iff unary unary bound).mpr id r))

/-- Erasure can change an existential on every carrier, even an empty one. -/
theorem empty_witness (upper : Relation T) :
    (∃ r, within r upper ∧ ∀ x, ¬ r x) ∧
    ¬ (∃ r, readsAs true false upper r ∧ ∀ x, ¬ r x) := by
  refine ⟨⟨fun _ => False, fun _ h => h.elim, fun _ h => h⟩, ?_⟩
  rintro ⟨r, hr, h⟩
  obtain ⟨a, ha⟩ := hr.2 rfl rfl
  exact h a ((ha a).mpr rfl)

/-- Requiring two different members exhibits a second independent loss. -/
theorem multiple_witness (upper : Relation T) (a b : T)
    (ha : upper a) (hb : upper b) (ne : a ≠ b) :
    (∃ r, within r upper ∧ r a ∧ r b) ∧
    ¬ (∃ r, readsAs true false upper r ∧ r a ∧ r b) := by
  refine ⟨⟨upper, fun _ h => h, ha, hb⟩, ?_⟩
  rintro ⟨r, hr, ra, rb⟩
  obtain ⟨c, hc⟩ := hr.2 rfl rfl
  exact ne (((hc a).mp ra).trans ((hc b).mp rb).symm)

#print axioms exact_iff
#print axioms guarded_roundtrip
#print axioms roundtrip
#print axioms empty_witness
#print axioms multiple_witness
end ReplaySafety.UnarySet
