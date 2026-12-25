/- Pointwise replay laws. A reference indexes one unary phase or a binary pair.
   A direct NOT(REF) is represented as a negative use. Other connectives are
   arbitrary truth functions. The dual child denotes the negated old value. -/
namespace ReplaySafety.Temporal

inductive Matrix where
  | atom (value : Bool)
  | ref (slot : Nat) (negative : Bool)
  | unary (op : Bool → Bool) (a : Matrix)
  | binary (op : Bool → Bool → Bool) (a b : Matrix)

def Matrix.eval (env : Nat → Bool) : Matrix → Bool
  | atom v => v
  | ref i neg => if neg then !(env i) else env i
  | unary f a => f (a.eval env)
  | binary f a b => f (a.eval env) (b.eval env)

def Matrix.bare (slot : Nat) : Matrix → Bool
  | atom _ => false
  | ref i neg => (slot == i) && !neg
  | unary _ a => a.bare slot
  | binary _ a b => a.bare slot || b.bare slot

def Matrix.rewrite (chosen : Nat → Bool) : Matrix → Matrix
  | atom v => atom v
  | ref i neg => ref i (neg && !(chosen i))
  | unary f a => unary f (a.rewrite chosen)
  | binary f a b => binary f (a.rewrite chosen) (b.rewrite chosen)

def dual (chosen env : Nat → Bool) (i : Nat) : Bool :=
  if chosen i then !(env i) else env i

theorem shared_dual (m : Matrix) (chosen env : Nat → Bool)
    (safe : ∀ i, chosen i = true → m.bare i = false) :
    (m.rewrite chosen).eval (dual chosen env) = m.eval env := by
  induction m with
  | atom v => rfl
  | ref i neg =>
    cases h : chosen i with
    | false => simp [Matrix.rewrite, Matrix.eval, dual, h]
    | true =>
      have hn := safe i h
      simp [Matrix.bare] at hn
      simp [Matrix.rewrite, Matrix.eval, dual, h, hn]
  | unary f a ih => exact congrArg f (ih safe)
  | binary f a b ia ib =>
    simp only [Matrix.bare, Bool.or_eq_false_iff] at safe
    simp only [Matrix.rewrite, Matrix.eval, ia (fun i h => (safe i h).1),
      ib (fun i h => (safe i h).2)]

theorem both_matrices (live cert : Matrix) (candidate env : Nat → Bool) :
    let chosen := fun i => candidate i && !(live.bare i || cert.bare i)
    (live.rewrite chosen).eval (dual chosen env) = live.eval env ∧
    (cert.rewrite chosen).eval (dual chosen env) = cert.eval env := by
  dsimp only
  constructor <;> apply shared_dual <;> intro i h <;>
    simp only [Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff] at h
  · exact h.2.1
  · exact h.2.2

/-- At a state where p and the temporal child both hold, p ↔ child is true. -/
theorem mixed_legacy_counterexample :
    let m := Matrix.binary (· && ·)
      (.binary (· || ·) (.atom false) (.ref 0 false))
      (.binary (· || ·) (.atom true) (.ref 0 true))
    (m.rewrite (fun _ => true)).eval (dual (fun _ => true) (fun _ => true))
      ≠ m.eval (fun _ => true) := by decide

def Matrix.uses (slot : Nat) : Matrix → Bool
  | atom _ => false
  | ref i _ => slot == i
  | unary _ a => a.uses slot
  | binary _ a b => a.uses slot || b.uses slot

theorem ignore_unused (m : Matrix) (env displayed : Nat → Bool)
    (live : ∀ i, m.uses i = true → displayed i = env i) :
    m.eval displayed = m.eval env := by
  induction m with
  | atom v => rfl
  | ref i neg => simp [Matrix.eval, live i (by simp [Matrix.uses])]
  | unary f a ih => exact congrArg f (ih live)
  | binary f a b ia ib =>
    simp only [Matrix.eval, ia (fun i h => live i (by simp [Matrix.uses, h])),
      ib (fun i h => live i (by simp [Matrix.uses, h]))]

theorem unused_legacy_counterexample : (true && false) ≠ true := by decide

theorem retain_true_disjunct (left right : List Bool) :
    (left ++ true :: right).any id = true := by
  induction left with
  | nil => rfl
  | cons a xs ih => simp [List.any_cons, ih]

theorem or_legacy_counterexample : (true || false) ≠ false := by decide

end ReplaySafety.Temporal
