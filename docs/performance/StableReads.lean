import Std

/-! Refinements for reuse within a fixed validation or evaluation.
The state may include all observations, early failures and side effects.
The hypotheses are local to a single traversal. -/
namespace StableReads

variable {Input Value State : Type}

/-- A fresh read can depend on the evolving state. Require agreement only at
    the queries of this traversal. A failing step may set an absorbing state. -/
def scan (read : State → Input → Value) (step : State → Input → Value → State)
    (s : State) : List Input → State
  | [] => s
  | x :: xs => scan read step (step s x (read s x)) xs

theorem snapshot (read : State → Input → Value) (table : Input → Value)
    (step : State → Input → Value → State) (xs : List Input) (s : State)
    (stable : ∀ q x, x ∈ xs → read q x = table x) :
    scan read step s xs = scan (fun _ => table) step s xs := by
  induction xs generalizing s with
  | nil => rfl
  | cons x xs ih =>
    rw [scan, scan, stable s x (by simp)]
    exact ih _ (fun q y hy => stable q y (by simp [hy]))

/-- Lazy reuse across an arbitrary ordered sequence of positive and negative
    solutions. A parse error still goes to the handler of the first solution.
    The success step may observe the solution, counts and previous effects. -/
def resolveEach {Error : Type} (parse : Except Error Value)
    (step : State → Input → Value → State) (fail : State → Input → Error → State)
    (s : State) : List Input → State
  | [] => s
  | x :: xs => match parse with
    | .error e => fail s x e
    | .ok v => resolveEach parse step fail (step s x v) xs

theorem resolveOnce {Error : Type} (parse : Except Error Value)
    (step : State → Input → Value → State) (fail : State → Input → Error → State)
    (s : State) (xs : List Input) :
    resolveEach parse step fail s xs =
      match xs with
      | [] => s
      | x :: _ => match parse with
        | .error e => fail s x e
        | .ok v => xs.foldl (fun q y => step q y v) s := by
  cases parse with
  | error e => cases xs <;> rfl
  | ok v =>
    induction xs generalizing s with
    | nil => rfl
    | cons x xs ih =>
      simp only [resolveEach, List.foldl_cons]
      specialize ih (step s x v)
      cases xs <;> exact ih

/-- A compression walk reads a parent entry. An empty path denotes a root.
    The original visit returns its identity witness and leaves the state alone.
    For nonroots the entire existing recursive walk can update any assignment. -/
def walk {Edge Proof : Type} (path : State → Input → List Edge)
    (identityProof : State → Input → Proof)
    (compress : State → Input → Edge → List Edge → State × Proof)
    (s : State) (x : Input) : State × Proof :=
  match path s x with
  | [] => (s, identityProof s x)
  | e :: rest => compress s x e rest

theorem skipRoots {Edge Proof : Type} (path : State → Input → List Edge)
    (identityProof : State → Input → Proof)
    (compress : State → Input → Edge → List Edge → State × Proof)
    (s : State) (xs : List Input) :
    xs.foldl (fun q x => (walk path identityProof compress q x).1) s =
    xs.foldl (fun q x => if (path q x).isEmpty then q
      else (walk path identityProof compress q x).1) s := by
  induction xs generalizing s with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.foldl_cons]
    rw [ih]
    cases h : path s x <;> simp [walk, h]

/-- Reuse labels for arbitrary finite ordinals. Equality holds for every
    visit sequence including truncated prefixes and repeated inner blocks. -/
theorem labelTable {n : Nat} (label : Fin n → Value)
    (visits : List (Fin n)) :
    visits.map (fun i => (List.ofFn label).get ⟨i.val, by simp⟩) =
      visits.map label := by
  apply List.map_congr_left
  intro i _
  simp

end StableReads
