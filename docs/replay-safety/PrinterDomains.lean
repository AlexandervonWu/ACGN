import Std

namespace ReplaySafety.PrinterDomains

/-! Tuple arity is positive. A parser type is a family of products.
The guard may enforce additional restrictions such as arrow multiplicity. -/
abbrev Tuple (A : Type) (n : Nat) := Fin (n + 1) → A
abbrev Columns (A : Type) (n : Nat) := Fin (n + 1) → A → Prop
variable {A : Type} {n : Nat}

def product (cols : Columns A n) (t : Tuple A n) : Prop := ∀ i, cols i (t i)

def carrier (choices : List (Columns A n)) (t : Tuple A n) : Prop :=
  ∃ cols ∈ choices, product cols t

/-- A union of products is a bound for every tuple admitted by an original
domain. Preserve all the original constraints when printing the binder.
An observer can quantify, count or select further dependent assignments. -/
theorem guarded_carrier {Result : Type} (choices : List (Columns A n))
    (admit : (Tuple A n → Prop) → Prop)
    (covers : ∀ r, admit r → ∀ t, r t → ∃ cols ∈ choices, ∀ i, cols i (t i))
    (observe : ((Tuple A n → Prop) → Prop) → Result) :
    observe (fun r => (∀ t, r t → carrier choices t) ∧ admit r) = observe admit := by
  apply congrArg observe
  funext r
  exact propext ⟨And.right, fun h => ⟨covers r h, h⟩⟩

/-- The product of empty factors denotes the empty relation at any
positive arity, including under nested relational operations. -/
theorem typed_none {Result : Type} (observe : (Tuple A n → Prop) → Result) :
    observe (product (fun _ _ => False)) = observe (fun _ => False) := by
  apply congrArg observe
  funext t
  exact propext ⟨fun h => h 0, fun h _ => h⟩

/-! Prefix application binds before a following bracket. A complete argument
list is one token whose contents are already resolved. Parentheses suspend
pending operators until the entire inner operand has been processed. -/
namespace Prefix

inductive Expr (Op Name Args : Type) where
  | name (f : Name)
  | call (f : Name) (a : Args)
  | unary (op : Op) (x : Expr Op Name Args)

inductive Token (Op Name Args : Type) where
  | name (f : Name)
  | brackets (a : Args)
  | op (o : Op)
  | left | right

variable {Op Name Args : Type}
local notation "E" => Expr Op Name Args
local notation "T" => Token Op Name Args

def applyOps (ops : List Op) (e : E) : E := ops.foldl (fun x op => .unary op x) e

inductive State (Op Name Args : Type) where
  | need (ops : List Op) (stack : List (List Op))
  | done (expr : Expr Op Name Args) (stack : List (List Op))

def step : T → State Op Name Args → Option (State Op Name Args)
  | .op o, .need ops s => some (.need (o :: ops) s)
  | .name f, .need ops s => some (.done (applyOps ops (.name f)) s)
  | .brackets a, .done (.name f) s => some (.done (.call f a) s)
  | .left, .need ops s => some (.need [] (ops :: s))
  | .right, .done e (ops :: s) => some (.done (applyOps ops e) s)
  | _, _ => none

def run : List T → State Op Name Args → Option (State Op Name Args)
  | [], s => some s
  | t :: ts, s => (step t s).bind (run ts)

def protect (ts : List T) : List T :=
  match ts.getLast? with
  | some (.brackets _) => .left :: (ts ++ [.right])
  | _ => ts

def render : E → List T
  | .name f => [.name f]
  | .call f a => [.name f, .brackets a]
  | .unary o e => .left :: .op o :: (protect (render e) ++ ([.right] : List T))

/-- For arbitrary nesting and pending operations, grouping only exposed
brackets restores the intended tree and leaves a following suffix untouched. -/
theorem run_protected (e : E) (ops : List Op) (s : List (List Op)) (tail : List T) :
    run (protect (render e) ++ tail) (.need ops s) =
    run tail (.done (applyOps ops e) s) := by
  induction e generalizing ops s tail with
  | name => rfl
  | call => rfl
  | unary o e ih =>
    have endToken : (render (.unary o e)).getLast? = some .right := by
      change (([.left, .op o] : List T) ++ (protect (render e) ++ ([.right] : List T))).getLast? = _
      rw [List.getLast?_append, List.getLast?_append]
      rfl
    rw [protect, endToken]
    change run (render (.unary o e) ++ tail) _ = _
    simp only [render, List.cons_append, List.append_assoc, run, step, Option.bind_some]
    erw [ih]
    rfl

theorem exposed_call_fails (o : Op) (f : Name) (a : Args) :
    run [.op o, .name f, .brackets a] (.need [] []) = none := rfl

end Prefix

/-! A local SUM enumerates its actual declaration domain. Membership
checks generated for these declarations hold at every enumerated tuple. -/
def guardedValues {V : Type} (rows : List A) (guards : List (A → Bool))
    (value : A → V) (zero : V) : List V :=
  rows.map fun x => if guards.all (fun g => g x) then value x else zero

/-- Keep identical summands in identical order. The evaluator may check
overflow, short-circuit, or record failures. No associativity is assumed. -/
theorem summands {V Result : Type} (rows : List A) (guards : List (A → Bool))
    (value : A → V) (zero : V) (evaluate : List V → Result)
    (valid : ∀ x ∈ rows, ∀ g ∈ guards, g x) :
    evaluate (guardedValues rows guards value zero) = evaluate (rows.map value) := by
  apply congrArg evaluate
  apply List.map_congr_left
  intro x hx
  exact ite_eq_left (List.all_eq_true.mpr (valid x hx))

theorem empty_sum {V : Type} (guards : List (A → Bool))
    (value : A → V) (zero : V) (add : V → V → V) :
    (guardedValues [] guards value zero).foldl add zero = zero := rfl

#print axioms guarded_carrier
#print axioms typed_none
#print axioms Prefix.run_protected
#print axioms Prefix.exposed_call_fails
#print axioms summands
#print axioms empty_sum
end ReplaySafety.PrinterDomains
