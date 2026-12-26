/-!
A closed necessary condition for a partial formula. Each world may contain
the instance, a trace and a time point. The valuation belongs to the body,
while the guard depends only on the world. Carry definedness independently.
-/
namespace GuardReplay
abbrev Value := Option Bool
variable {W A B : Type}

def Requires (p : W → A → Value) (g : W → Value) : Prop :=
  ∀ w a, p w a = some true → g w = some true

theorem leaf (g : W → Value) : Requires (fun w (_ : A) => g w) g :=
  fun _ _ h => h

def conjoin (children : List Value) : Value :=
  if children.contains (some false) then some false
  else if children.contains none then none else some true

theorem conjunct {children : W → A → List Value} {child : W → A → Value}
    {g : W → Value} (member : ∀ w a, child w a ∈ children w a)
    (next : Requires child g) : Requires (fun w a => conjoin (children w a)) g := by
  intro w a truth
  have inside := member w a
  unfold conjoin at truth
  apply next w a
  cases ev : child w a with
  | none =>
    rw [ev] at inside
    simp [inside] at truth
  | some b =>
    cases b with
    | true => rfl
    | false =>
      rw [ev] at inside
      simp [inside] at truth

noncomputable def existsValue (domain : B → Prop) (body : B → Value) : Value := by
  classical
  exact if ∃ b, domain b ∧ body b = some true then some true
    else if ∃ b, domain b ∧ body b = none then none else some false

/-- The quantified domain may depend on the surrounding variables.
    The two sides need not have the same domain or any witness. -/
theorem existential {body : W → A × B → Value}
    {g : W → Value} (domain : W → A → B → Prop) (next : Requires body g) :
    Requires (fun w a => existsValue (domain w a) (fun b => body w (a,b))) g := by
  intro w a truth
  simp only [existsValue] at truth
  split at truth
  · rename_i witness
    obtain ⟨b,_,h⟩ := witness
    exact next w (a,b) h
  · split at truth <;> contradiction

theorem nullary {call : W → A → Value} {body : W → Unit → Value}
    {g : W → Value} (resolved : ∀ w a, call w a = body w ())
    (next : Requires body g) : Requires call g :=
  fun w a h => next w () ((resolved w a).symm.trans h)

def signedFits (positiveBits value : Nat) := value < 2 ^ positiveBits

/-- Cardinalities and numeral operands are nonnegative. The sign bit is
    excluded from positiveBits. Out-of-range operands give no truth value. -/
def cardinalityEq (positiveBits count numeral : Nat) : Value :=
  if count < 2 ^ positiveBits ∧ numeral < 2 ^ positiveBits
  then some (decide (count = numeral)) else none

def negate (v : Value) : Value := v.map Bool.not

theorem guardDefined {bits count n : Nat}
    (literal : signedFits bits n) (bounded : signedFits bits count)
    (noModel : cardinalityEq bits count n ≠ some true) :
    cardinalityEq bits count n = some false ∧
    negate (cardinalityEq bits count n) = some true := by
  have ne : count ≠ n := by
    intro h
    exact noModel (by simp [cardinalityEq, show n < 2 ^ bits from literal, h])
  have hf : cardinalityEq bits count n = some false := by
    simp [cardinalityEq, show count < 2 ^ bits from bounded, show n < 2 ^ bits from literal, ne]
  exact ⟨hf,by rw [hf]; rfl⟩

/-- Positive guard failure alone cannot justify negating a partial formula. -/
theorem impossible {p : W → A → Value} {g : W → Value} {w : W} (a : A)
    (necessary : Requires p g) (defined : p w a ≠ none)
    (infeasible : g w = some false) : p w a = some false := by
  cases ev : p w a with
  | none => exact (defined ev).elim
  | some bit =>
    cases bit with
    | false => rfl
    | true =>
      have bad := (necessary w a ev).symm.trans infeasible
      contradiction

theorem noDifference {p q : W → A → Value} {g h : W → Value} {C : W → Prop}
    (left : Requires p g) (right : Requires q h)
    (defined : ∀ w, C w → ∀ a, p w a ≠ none ∧ q w a ≠ none)
    (unsat : ∀ w, C w → g w = some false ∧ h w = some false) :
    ¬ ∃ w a, C w ∧ p w a ≠ q w a := by
  rintro ⟨w,a,c,diff⟩
  obtain ⟨pdef,qdef⟩ := defined w c a
  obtain ⟨gfalse,hfalse⟩ := unsat w c
  exact diff ((impossible a left pdef gfalse).trans (impossible a right qdef hfalse).symm)

#print axioms leaf
#print axioms conjunct
#print axioms existential
#print axioms nullary
#print axioms guardDefined
#print axioms noDifference
end GuardReplay
