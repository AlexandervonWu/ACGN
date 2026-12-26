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

namespace ReplaySafety.Branches.CallGraph

/- A node is an occurrence, not a predicate name. The front end supplies
   the complete operand list (including arguments and binder domains).
   A call has a target only if resolution authenticates that exact body
   in this module. Arithmetic hazards and unsupported syntax are unknown.
   These are correspondence obligations for the producer. -/
inductive Kind (Node : Type) where
  | ordinary
  | unknown
  | call (body : Option Node)

structure Graph (Node : Type) where
  kind : Node → Kind Node
  args : Node → List Node

variable {N E : Type} (g : Graph N)

def dependencies (n : N) : Option (List N) :=
  match g.kind n with
  | .ordinary => some (g.args n)
  | .call (some body) => some (body :: g.args n)
  | .unknown | .call none => none

/-- A finite successful scan witnesses a derivation of safety. The depth
    bound is arbitrary. Running out of depth never certifies a node. -/
def scan : Nat → N → Bool
  | 0, _ => false
  | k+1, n =>
    match dependencies g n with
    | none => false
    | some ds => ds.all (scan k)

inductive Path : N → N → Prop where
  | edge {x y ds} (reads : dependencies g x = some ds) (member : y ∈ ds) : Path x y
  | trans {x y z} (first : Path x y) (last : Path y z) : Path x z

/-- Every nonempty dependency path, including those entering nested calls,
    strictly decreases the remaining witness depth. -/
theorem descend {x y : N} (path : Path g x y) {k : Nat} (ok : scan g k x = true) :
    ∃ j < k, scan g j y = true := by
  induction path generalizing k with
  | edge reads member =>
    cases k with
    | zero => simp [scan] at ok
    | succ k =>
      simp only [scan, reads, List.all_eq_true] at ok
      exact ⟨k, Nat.lt_succ_self k, ok _ member⟩
  | trans _ _ ih₁ ih₂ =>
    obtain ⟨i, hi, a⟩ := ih₁ ok
    obtain ⟨j, hj, b⟩ := ih₂ a
    exact ⟨j, Nat.lt_trans hj hi, b⟩

theorem reject_cycle {x : N} (cycle : Path g x x) (k : Nat) : scan g k x = false := by
  induction k using Nat.strongRecOn with
  | ind k ih =>
    apply Bool.eq_false_iff.mpr
    intro ok
    obtain ⟨j, lt, yes⟩ := descend g cycle ok
    exact Bool.false_ne_true ((ih j lt).symm.trans yes)

theorem reject_missing {x : N} (h : g.kind x = .unknown ∨ g.kind x = .call none)
    (k : Nat) : scan g k x = false := by
  cases k <;> rcases h with h | h <;> simp [scan, dependencies, h]

/-- The environment includes valuations, the observation state, and (for
    a relational term) the tested tuple. A primitive may consult a child
    in *any* environment, as in a quantifier or temporal modality. -/
abbrev Inputs (n : N) (Env : Type) := {a // a ∈ g.args n} → Env → Test

def inputs (read : N → E → Test) (n : N) : Inputs g n E :=
  fun a => read a.val

/-- Reconstruct an observation from the opposite polarity. -/
def dual (t : Test) : Test := ⟨!t.neg, !t.pos⟩

def opposite {n : N} (xs : Inputs g n E) : Inputs g n E :=
  fun a e => dual (xs a e)

/-- Local semantic contract. Ordinary operations use the same truth
    function on dual inputs in negative position, with the output negated.
    This permits arbitrary relational tests, binders and temporal operators
    with that duality law. Calls evaluate their resolved body in the
    environment supplied by their arguments, separately for each polarity.
    No complement law is assumed for calls or untrusted nodes. -/
structure Meaning (Env : Type) where
  read : N → Env → Test
  op : (n : N) → Env → Inputs g n Env → Bool
  bind : (n : N) → Env → Inputs g n Env → Env
  ordinary : ∀ n e, g.kind n = .ordinary →
    read n e =
      ⟨op n e (inputs g read n), !(op n e (opposite g (inputs g read n)))⟩
  application : ∀ n body e, g.kind n = .call (some body) →
    read n e =
      ⟨(read body (bind n e (inputs g read n))).pos,
       (read body (bind n e (opposite g (inputs g read n)))).neg⟩

variable (m : Meaning g E)

theorem same_inputs {n : N}
    (ok : ∀ a ∈ g.args n, ∀ e, Total (m.read a e)) :
    opposite g (inputs g m.read n) = inputs g m.read n := by
  funext a e
  have h := ok a.val a.property e
  unfold Total at h
  simp [opposite, inputs, dual, h]
  rw [← h]

/-- Certification implies complementarity in every environment. In the
    call case this needs both induction hypotheses: the two bindings must
    coincide, then the body must be total at that common binding. -/
theorem scan_total {k : Nat} {n : N} (ok : scan g k n = true) :
    ∀ e, Total (m.read n e) := by
  induction k generalizing n with
  | zero => simp [scan] at ok
  | succ k ih =>
    intro e
    cases h : g.kind n with
    | unknown => simp [scan, dependencies, h] at ok
    | ordinary =>
      simp only [scan, dependencies, h, List.all_eq_true] at ok
      rw [m.ordinary n e h, same_inputs g m (fun a ha => ih (ok a ha))]
      rfl
    | call body =>
      cases body with
      | none => simp [scan, dependencies, h] at ok
      | some body =>
        simp only [scan, dependencies, h, List.all_cons, Bool.and_eq_true,
          List.all_eq_true] at ok
        rw [m.application n body e h, same_inputs g m (fun a ha => ih (ok.2 a ha))]
        exact ih ok.1 _

/-- Any selected set of certified calls can be treated as classical atoms
    with their actual positive values. This preserves both polarities in
    every context, even one observing several calls at different states. -/
theorem abstract_calls {Result : Type} (selected : N → Bool)
    (safe : ∀ n, selected n = true → ∃ k, scan g k n = true)
    (context : (N → E → Test) → Result) :
    context (fun n e => if selected n then ⟨(m.read n e).pos, !(m.read n e).pos⟩
                         else m.read n e) = context m.read := by
  apply congrArg context
  funext n e
  split
  · rename_i h
    obtain ⟨k, ok⟩ := safe n h
    rw [← show (m.read n e).neg = !(m.read n e).pos from scan_total g m ok e]
  · rfl

theorem expand {k l : Nat} {x y : N} (hx : scan g k x = true) (hy : scan g l y = true)
    (e : E) (a b : Bool) :
    expandImp (m.read x e) (m.read y e) = implies (m.read x e) (m.read y e) ∧
    expandIff (m.read x e) (m.read y e) = iffValue (m.read x e) (m.read y e) ∧
    expandIte (m.read x e) a b = choose (m.read x e) a b :=
  ⟨implies_total _ _ (scan_total g m hx e),
   iff_total _ _ (scan_total g m hx e) (scan_total g m hy e),
   ite_total _ _ _ (scan_total g m hx e)⟩

end ReplaySafety.Branches.CallGraph
