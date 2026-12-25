namespace ReplaySafety.Branches

/-- A branch test and the result of materializing a negative occurrence. -/
structure Test where
  pos : Bool
  neg : Bool

def Total (p : Test) : Prop := p.neg = !p.pos

def implies (p q : Test) := !p.pos || q.pos
def iffValue (p q : Test) := p.pos == q.pos
def choose (p : Test) (a b : Bool) := if p.pos then a else b

def expandImp (p q : Test) := p.neg || q.pos
def expandIff (p q : Test) := expandImp p q && expandImp q p
def expandIte (p : Test) (a b : Bool) := (p.pos && a) || (p.neg && b)

theorem implies_total (p q : Test) (h : Total p) : expandImp p q = implies p q := by
  unfold Total at h
  simp [expandImp, implies, h]

theorem iff_total (p q : Test) (hp : Total p) (hq : Total q) :
    expandIff p q = iffValue p q := by
  rw [expandIff, implies_total p q hp, implies_total q p hq]
  unfold implies iffValue
  cases p.pos <;> cases q.pos <;> rfl

theorem ite_total (p : Test) (a b : Bool) (h : Total p) : expandIte p a b = choose p a b := by
  unfold Total at h
  unfold expandIte choose
  rw [h]
  cases p.pos <;> simp

def gap : Test := ⟨false, false⟩
def off : Test := ⟨false, true⟩

theorem missing_complement :
    implies gap off ≠ expandImp gap off ∧
    iffValue gap off ≠ expandIff gap off ∧
    choose gap false true ≠ expandIte gap false true := by decide

theorem complement_necessary (p : Test)
    (h : ∀ q, expandImp p q = implies p q) : Total p := by
  simpa [Total, expandImp, off, implies] using h off

theorem retain {α β : Type} (op : α → β) (before after : α) (h : before = after) :
    op before = op after := congrArg op h

end ReplaySafety.Branches

namespace ReplaySafety.Branches
theorem drop_and_true (p : Bool) : (p && true) = p := by cases p <;> rfl
theorem keep_true_consequent : implies off ⟨true,false⟩ ≠ off.pos := by decide
end ReplaySafety.Branches
