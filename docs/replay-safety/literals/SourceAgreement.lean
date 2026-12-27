/-!
A compiler census and its consumers check the same exact pair of observed
source shape and resolved bindings for each owner in their respective scopes.
This model concerns agreement of records, with arbitrary observations. It does
not assume injectivity of a digest or infer method semantics from a digest.
-/
namespace ReplaySafety.SourceAgreement

variable {Owner Record : Type}

/-- An owner outside the consumer's vocabulary imposes no obligation. -/
def agrees (expected : Owner → Option Record) (actual : Owner → Option Record) : Prop :=
  ∀ o r, expected o = some r → actual o = some r

/-- Retain each consumer's own set of owners, taking a shared record for
    every owner that this consumer enrolls. -/
def restrictTo (scope : Owner → Option Record) (reviewed : Owner → Record) :
    Owner → Option Record := fun o => (scope o).map fun _ => reviewed o

/-- Combining two strict readers requires agreement on *every* common owner,
    and this condition also suffices to produce a compatible observation. -/
theorem joint_iff (a b : Owner → Option Record) :
    (∃ view, agrees a view ∧ agrees b view) ↔
    (∀ o x y, a o = some x → b o = some y → x = y) := by
  constructor
  · rintro ⟨view, ha, hb⟩ o x y h₁ h₂
    exact Option.some.inj ((ha o x h₁).symm.trans (hb o y h₂))
  · intro same
    refine ⟨fun o => (a o).or (b o), ?_, ?_⟩
    · intro o x h
      simp [h, Option.or]
    · intro o y h
      cases ha : a o with
      | none => simp [ha, h, Option.or]
      | some x => simp [ha, same o x y ha h, Option.or]

/-- An arbitrary family of readers checks exactly the union of its scopes.
    The same statement covers missing observations and changed components. -/
theorem scopes_iff {I : Type} (scopes : I → Owner → Option Record)
    (reviewed : Owner → Record) (seen : Owner → Option Record) :
    (∀ i, agrees (restrictTo (scopes i) reviewed) seen) ↔
    ∀ o, (∃ i x, scopes i o = some x) → seen o = some (reviewed o) := by
  constructor
  · rintro h o ⟨i, x, hx⟩
    exact h i o (reviewed o) (by simp [restrictTo, hx])
  · intro h i o x hx
    cases he : scopes i o with
    | none => simp [restrictTo, he] at hx
    | some v =>
      have eq : reviewed o = x := by simpa [restrictTo, he] using hx
      exact eq ▸ h o ⟨i, v, he⟩

theorem preserve_untouched (scope : Owner → Option Record) (reviewed : Owner → Record)
    (o : Owner) (unchanged : ∀ x, scope o = some x → reviewed o = x) :
    restrictTo scope reviewed o = scope o := by
  cases h : scope o with
  | none => simp [restrictTo, h]
  | some x => simp [restrictTo, h, unchanged x h]

#print axioms joint_iff
#print axioms scopes_iff
#print axioms preserve_untouched
end ReplaySafety.SourceAgreement
