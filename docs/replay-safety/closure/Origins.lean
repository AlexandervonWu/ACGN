import Std

/-! A parameter's identity in a temporal snapshot is its position in the
    original signature. It does not become a phase-owned binder. -/
namespace ReplaySafety.Origins

variable {Tok Phase Value : Type}

inductive Address (Phase : Type)
  | parameter (ordinal : Nat)
  | matrix (phase : Phase) (coordinate : Nat)

/-- Tokens denote original declaration objects. The matrix lookup remains
    arbitrary, including the possibility of a missing or ambiguous owner. -/
def project (signature : Tok → Option Nat)
    (owner : Tok → Option (Phase × Nat)) (x : Tok) : Option (Address Phase) :=
  match signature x with
  | some n => some (.parameter n)
  | none => (owner x).map (fun (p,i) => .matrix p i)

theorem fixed_iff (signature : Tok → Option Nat) (owner : Tok → Option (Phase × Nat))
    (x : Tok) (n : Nat) :
    project signature owner x = some (.parameter n) ↔ signature x = some n := by
  unfold project
  cases signature x <;> simp

theorem matrix_iff (signature : Tok → Option Nat) (owner : Tok → Option (Phase × Nat))
    (x : Tok) (p : Phase) (i : Nat) :
    project signature owner x = some (.matrix p i) ↔
      signature x = none ∧ owner x = some (p,i) := by
  unfold project
  cases signature x <;> simp

/-- A coincident identifier or type on a different token is insufficient. -/
theorem fixed_identity (signature : Tok → Option Nat) (owner : Tok → Option (Phase × Nat))
    (unique : ∀ x y i, signature x = some i → signature y = some i → x = y)
    (x y : Tok) (i : Nat) (hx : signature x = some i)
    (hy : project signature owner y = some (.parameter i)) : x = y :=
  unique x y i hx ((fixed_iff signature owner y i).mp hy)

def read (param : Nat → Value) (matrix : Phase → Nat → Value) : Address Phase → Value
  | .parameter n => param n
  | .matrix p i => matrix p i

/-- A child can expose any sparse or reordered family of original parameters.
    Any context inspecting all of them sees the original tuple, independently
    of the allocation, order or contents of the phase-owned coordinates. -/
theorem stable_read {Use Result : Type}
    (signature : Tok → Option Nat) (owner : Tok → Option (Phase × Nat))
    (token : Use → Tok) (ordinal : Use → Nat)
    (issued : ∀ u, signature (token u) = some (ordinal u))
    (param : Nat → Value) (matrix : Phase → Nat → Value)
    (context : (Use → Option Value) → Result) :
    context (fun u => (project signature owner (token u)).map (read param matrix)) =
      context (fun u => some (param (ordinal u))) := by
  apply congrArg context
  funext u
  rw [(fixed_iff signature owner (token u) (ordinal u)).mpr (issued u)]
  rfl

#print axioms fixed_iff
#print axioms matrix_iff
#print axioms fixed_identity
#print axioms stable_read
end ReplaySafety.Origins
