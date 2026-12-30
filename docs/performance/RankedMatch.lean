import Std

/-!
# Reusing ordered substitution lists in a rule matcher

The family laws in `docs/predicate-rules/proofs/RankedRules.lean` assume a
consistent substitution and any required premises. This refinement concerns
the earlier enumeration of possible substitutions. It preserves duplicates,
including alternatives distinguished only by their position in the list.
-/
namespace RankedMatch

variable {S E A C X Y : Type}

/-- A step can read and write state, including a trace of its calls.
    Preserve the resulting state even on an exception. -/
abbrev Run (S E X : Type) := S → S × Except E X

def ok (x : X) : Run S E X := fun s => (s, .ok x)

def thenDo (first : Run S E X) (next : X → Run S E Y) : Run S E Y :=
  fun s => match first s with
    | (q, .ok x) => next x q
    | (q, .error e) => (q, .error e)

theorem then_ok (action : Run S E X) : thenDo action ok = action := by
  funext s
  unfold thenDo
  cases h : action s with
  | mk q out => cases out <;> rfl

/-- The reference loop invokes every branch in order and appends its
    entire output. An empty output is an ordinary mismatch. -/
def gather (f : X → Run S E (List Y)) : List X → Run S E (List Y)
  | [] => ok []
  | x :: xs => thenDo (f x) fun ys =>
      thenDo (gather f xs) fun zs => ok (ys ++ zs)

/-- A single input can yield any number of results. Forwarding the list
    cannot turn a mismatch into an exception or discard other answers. -/
theorem singleton (f : X → Run S E (List Y)) (x : X) :
    gather f [x] = f x := by
  funext s
  simp only [gather, thenDo, ok]
  cases h : f x s with
  | mk q out => cases out <;> simp

abbrev Child (S E A C : Type) := C → A → Run S E (List A)

/-- At each sibling expand the entire previous list before visiting
    the next sibling. Stop as soon as no substitution survives. -/
def reference (step : Child S E A C) : List C → List A → Run S E (List A)
  | [], envs => ok envs
  | _ :: _, [] => ok []
  | c :: cs, a :: envs => thenDo (gather (step c) (a :: envs)) (reference step cs)

/-- On a singleton use the returned list directly. If branching resumes,
    gather the alternatives exactly as in the reference traversal. -/
def forward (step : Child S E A C) : List C → List A → Run S E (List A)
  | [], envs => ok envs
  | _ :: _, [] => ok []
  | c :: cs, [a] => thenDo (step c a) (forward step cs)
  | c :: cs, a :: b :: rest =>
      thenDo (gather (step c) (a :: b :: rest)) (forward step cs)

theorem forward_eq (step : Child S E A C) (cs : List C) :
    forward step cs = reference step cs := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    funext envs
    cases envs with
    | nil => rfl
    | cons a rest =>
      cases rest <;> simp only [forward, reference, singleton, ih]

/-- Two orientations can share the surviving list when the other
    orientation found no matches. Both must still be evaluated. -/
def merge (left right : List A) : List A :=
  if left.isEmpty then right else if right.isEmpty then left else left ++ right

theorem merge_eq (left right : List A) : merge left right = left ++ right := by
  cases left <;> cases right <;> simp [merge]

def orientations (step : Child S E A C) (bound : A) (direct : List C)
    (alternate : Option (List C)) : Run S E (List A) :=
  thenDo (forward step direct [bound]) fun xs =>
    match alternate with
    | none => ok xs
    | some reverse => thenDo (forward step reverse [bound]) fun ys => ok (merge xs ys)

/-- Compositional replacement at one node. The induction hypothesis is
    that its child calls agree for every binding and starting state. Any
    two sibling orders are allowed, including two identical orders. -/
theorem orientations_eq (before after : Child S E A C)
    (children : ∀ c a, after c a = before c a)
    (bound : A) (direct : List C) (alternate : Option (List C)) :
    orientations after bound direct alternate =
      gather (fun order => reference before order [bound]) (direct :: alternate.toList) := by
  have same : after = before := funext fun c => funext (children c)
  subst after
  cases alternate with
  | none => simp only [orientations, Option.toList, forward_eq, singleton, then_ok]
  | some reverse =>
    simp only [orientations, Option.toList, forward_eq, merge_eq]
    rw [gather, singleton]

end RankedMatch
