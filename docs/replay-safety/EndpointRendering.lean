import Std

/-!
A normalized endpoint denotes a direction, a carrier and a binary field.
A call tests the *whole* unary argument against one common witness. This is
product inclusion, even when the argument is empty or has many members.
The original name of the helper is immaterial. The carrier and field must
resolve to the same declarations at the use site.
-/
namespace ReplaySafety.EndpointRendering

inductive Direction where
  | outgoing | incoming

variable {Atom Name : Type}

abbrev Unary (α : Type) := α → Prop
abbrev Binary (α : Type) := α → α → Prop

structure Field (α : Type) where
  carrier : Unary α
  edge : Binary α
  owned : ∀ x y, edge x y → carrier x

/-- The orientation in the normalized identity, which need not be the
    orientation in the original spelling before normalization. -/
def oriented (r : Binary Atom) : Direction → Binary Atom
  | .outgoing => r
  | .incoming => fun x y => r y x

def endpoint (f : Field Atom) (d : Direction) (arg : Unary Atom) : Prop :=
  ∃ y, f.carrier y ∧ ∀ x, arg x → oriented f.edge d x y

def product (a b : Unary Atom) : Binary Atom := fun x y => a x ∧ b y

def included (s r : Binary Atom) : Prop := ∀ x y, s x y → r x y

def restricted (f : Field Atom) : Binary Atom := fun x y => f.carrier x ∧ f.edge x y

/-- Denotation of the printed arrow with the witness bound to one atom. -/
def tupleTest (f : Field Atom) (d : Direction) (arg : Unary Atom) (w : Atom) : Prop :=
  let one : Unary Atom := fun z => z = w
  match d with
  | .outgoing => included (product arg one) (restricted f)
  | .incoming => included (product one arg) (restricted f)

theorem tupleTest_iff (f : Field Atom) (d : Direction) (arg : Unary Atom) (w : Atom) :
    tupleTest f d arg w ↔ ∀ x, arg x → oriented f.edge d x w := by
  cases d with
  | outgoing =>
    constructor
    · intro h x hx
      exact (h x w ⟨hx, rfl⟩).2
    · intro h x y hxy
      obtain ⟨hx, rfl⟩ := hxy
      exact ⟨f.owned _ _ (h x hx), h x hx⟩
  | incoming =>
    constructor
    · intro h x hx
      exact (h w x ⟨rfl, hx⟩).2
    · intro h x y hxy
      obtain ⟨rfl, hy⟩ := hxy
      exact ⟨f.owned _ _ (h y hy), h y hy⟩

abbrev Env (ν α : Type) := ν → Unary α

/-- Free names are an upper bound on the environment inspected by the
    expression. This allows arbitrary argument syntax and nested scopes. -/
def Supported (free : List Name) (arg : Env Name Atom → Unary Atom) : Prop :=
  ∀ ρ σ, (∀ n ∈ free, ρ n = σ n) → arg ρ = arg σ

variable [DecidableEq Name]

def bind (ρ : Env Name Atom) (name : Name) (w : Atom) : Env Name Atom :=
  fun n => if n = name then fun x => x = w else ρ n

def render (f : Field Atom) (d : Direction) (name : Name)
    (arg : Env Name Atom → Unary Atom) (ρ : Env Name Atom) : Prop :=
  ∃ w, f.carrier w ∧ tupleTest f d (arg (bind ρ name w)) w

theorem fresh_binding (arg : Env Name Atom → Unary Atom) (ρ : Env Name Atom)
    (free : List Name) (support : Supported free arg) (name : Name) (fresh : name ∉ free)
    (w : Atom) : arg (bind ρ name w) = arg ρ := by
  apply support
  intro n hn
  have ne : n ≠ name := by
    intro eq
    exact fresh (eq ▸ hn)
  simp [bind, ne]

/-- The qualified existential and the normalized call are interchangeable
    even under arbitrary surrounding formulas and across all environments. -/
theorem render_eq (f : Field Atom) (d : Direction) (arg : Env Name Atom → Unary Atom)
    (free : List Name) (support : Supported free arg) (name : Name) (fresh : name ∉ free) :
    render f d name arg = (fun ρ => endpoint f d (arg ρ)) := by
  funext ρ
  apply propext
  unfold render endpoint
  exact exists_congr fun w => and_congr_right fun _ => by
    rw [fresh_binding arg ρ free support name fresh w, tupleTest_iff]

theorem in_context {β : Type} (context : (Env Name Atom → Prop) → β)
    (f : Field Atom) (d : Direction) (arg : Env Name Atom → Unary Atom)
    (free : List Name) (support : Supported free arg) (name : Name) (fresh : name ∉ free) :
    context (render f d name arg) = context (fun ρ => endpoint f d (arg ρ)) :=
  congrArg context (render_eq f d arg free support name fresh)

/-- For a single atom the expansion tests one directed edge. -/
theorem singleton_endpoint (f : Field Atom) (d : Direction) (x : Atom) :
    endpoint f d (fun a => a = x) ↔ ∃ y, f.carrier y ∧ oriented f.edge d x y := by
  simp [endpoint]

/-- The universal exclusion of all endpoints of either orientation
    characterizes an empty field whenever both ends are in the carrier. -/
theorem exclude_all (f : Field Atom) (d : Direction)
    (range : ∀ x y, f.edge x y → f.carrier y) :
    (∀ x, f.carrier x → ¬endpoint f d (fun a => a = x)) ↔
    (∀ x y, ¬f.edge x y) := by
  simp only [singleton_endpoint]
  constructor
  · intro h x y edge
    cases d with
    | outgoing => exact h x (f.owned x y edge) ⟨y, range x y edge, edge⟩
    | incoming => exact h y (range x y edge) ⟨x, f.owned x y edge, edge⟩
  · rintro h x _ ⟨y, _, edge⟩
    cases d with
    | outgoing => exact h x y edge
    | incoming => exact h y x edge

#print axioms singleton_endpoint
#print axioms exclude_all
#print axioms tupleTest_iff
#print axioms fresh_binding
#print axioms render_eq
#print axioms in_context
end ReplaySafety.EndpointRendering
