import Std

/-!
A closed comparison language for quantified implications over opaque applications.
A name is a resolved declaration token within a single compiled module graph.
Slots use absolute lexical levels. All argument positions retain their order.
A domain denotes an arbitrary set of choices depending on all earlier values.
Its membership predicate includes the complete declaration multiplicity.
-/
namespace GuardedUniversal

inductive Term where
  | slot (index : Nat)
  | symbol (token : Nat)
  | join (a b : Term)
  | one (a : Term)
  | arrowOne (a b : Term)
  deriving DecidableEq, Repr

structure Atom where
  token : Nat
  arguments : List Term
  deriving DecidableEq, Repr

inductive Formula where
  | calls (applications : List Atom)
  | imp (a b : Formula)
  | all (domain : Term) (body : Formula)
  | member (domain : Term)
  deriving Repr

structure Interpretation (V : Type) where
  allowed : Term → List V → V → Prop
  holds : Atom → List V → Prop

variable {V : Type} (m : Interpretation V)

/-- A member reads the newest binder in its own original environment. -/
def denote : Formula → List V → Prop
  | .calls xs, env => ∀ a ∈ xs, m.holds a env
  | .imp p q, env => denote p env → denote q env
  | .all d p, env => ∀ v, m.allowed d env v → denote p (v :: env)
  | .member d, v :: env => m.allowed d env v
  | .member _, [] => False

def strip (d : Term) : Formula → Formula
  | .imp (.member e) q => if d = e then q else .imp (.member e) q
  | f => f

/-- Compare the unmodified source and candidate syntax. The only removable
    antecedent is a repetition of the immediate universal binder's domain. -/
def accept : Formula → Formula → Bool
  | .calls xs, .calls ys => xs.isPerm ys
  | .imp a b, .imp c d => accept a c && accept b d
  | .all d p, .all e q => decide (d = e) && accept p (strip e q)
  | .member d, .member e => decide (d = e)
  | _, _ => false
termination_by structural p _ => p

theorem strip_iff (d : Term) (f : Formula) (v : V) (env : List V)
    (ok : m.allowed d env v) :
    denote m (strip d f) (v :: env) ↔ denote m f (v :: env) := by
  cases f with
  | imp p q =>
    cases p with
    | member e =>
      by_cases h : d = e
      · subst e
        simp [strip, denote, ok]
      · simp [strip, h]
    | _ => rfl
  | _ => rfl

theorem sound (source target : Formula) (env : List V) (ok : accept source target = true) :
    denote m source env ↔ denote m target env := by
  induction source generalizing target env with
  | calls xs =>
    cases target <;> simp only [accept] at ok
    case calls ys =>
      have p := List.isPerm_iff.mp ok
      simp only [denote, p.mem_iff]
    all_goals contradiction
  | member d =>
    cases target <;> simp only [accept] at ok
    case member e =>
      have h := of_decide_eq_true ok
      subst e
      rfl
    all_goals contradiction
  | imp a b ia ib =>
    cases target <;> simp only [accept] at ok
    case imp c d =>
      simp only [Bool.and_eq_true] at ok
      have h := ok
      exact imp_congr (ia c env h.1) (ib d env h.2)
    all_goals contradiction
  | all d p ih =>
    cases target <;> simp only [accept] at ok
    case all e q =>
      simp only [Bool.and_eq_true] at ok
      have h := ok
      have eq := of_decide_eq_true h.1
      subst e
      apply forall_congr'
      intro v
      constructor
      · intro hp hv
        exact (strip_iff m d q v env hv).mp ((ih _ _ h.2).mp (hp hv))
      · intro hq hv
        exact (ih _ _ h.2).mpr ((strip_iff m d q v env hv).mpr (hq hv))
    all_goals contradiction

/-- The query is negated equivalence. This statement requires no inhabited
    domain and quantifies over arbitrary contexts and initial assignments. -/
theorem no_counterexample (source target : Formula) (ok : accept source target = true)
    (context : List V → Prop) :
    ¬ ∃ env, context env ∧ ¬ (denote m source env ↔ denote m target env) := by
  rintro ⟨env, _, diff⟩
  exact diff (sound m source target env ok)

#print axioms strip_iff
#print axioms sound
#print axioms no_counterexample
end GuardedUniversal
