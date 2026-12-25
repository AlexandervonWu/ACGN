import Std

/-!
A local parsing law for Alloy dot and bracket syntax. Names are already
resolved, possibly qualified. An atom stands for an independently safe
operand, such as a variable or another delimited expression. This fragment
models the receiver convention and the precedence of dot over brackets.
It assumes correct lexical boundaries and leaves overload resolution and
the semantics of other Alloy constructs to the caller.
-/
namespace ReplaySafety.JoinRendering

inductive Term (Name Atom : Type) where
  | atom (a : Atom)
  | call (f : Name) (args : List (Term Name Atom))
  | join (left right : Term Name Atom)

inductive Token (Name Atom : Type) where
  | atom (a : Atom)
  | name (f : Name)
  | dot | lpar | rpar | lbr | rbr | comma

variable {Name Atom : Type}
local notation "E" => Term Name Atom
local notation "T" => Token Name Atom

/-- Parentheses save a pending left operand. Brackets collect the
arguments of one application, including the receiver if present. -/
inductive Frame (Name Atom : Type) where
  | paren (left : Option (Term Name Atom))
  | args (f : Name) (done : List (Term Name Atom))

local notation "Stack" => List (Frame Name Atom)

inductive State (Name Atom : Type) where
  | need (left : Option (Term Name Atom)) (stack : List (Frame Name Atom))
  | haveTerm (value : Term Name Atom) (stack : List (Frame Name Atom))

def combine (left : Option E) (e : E) : E :=
  match left with
  | none => e
  | some l => .join l e

/-- A dot combines its operands before a subsequent bracket opens.
If that combination ends in a function name, brackets use the receiver
as the first actual argument. A group instead delays the combination. -/
def step : T → State Name Atom → Option (State Name Atom)
  | .atom a, .need l s => some (.haveTerm (combine l (.atom a)) s)
  | .name f, .need l s => some (.haveTerm (combine l (.call f [])) s)
  | .dot, .haveTerm e s => some (.need (some e) s)
  | .lpar, .need l s => some (.need none (.paren l :: s))
  | .rpar, .haveTerm e (.paren l :: s) => some (.haveTerm (combine l e) s)
  | .lbr, .haveTerm (.call f []) s => some (.need none (.args f [] :: s))
  | .lbr, .haveTerm (.join l (.call f [])) s => some (.need none (.args f [l] :: s))
  | .comma, .haveTerm e (.args f done :: s) => some (.need none (.args f (done ++ [e]) :: s))
  | .rbr, .haveTerm e (.args f done :: s) => some (.haveTerm (.call f (done ++ [e])) s)
  | _, _ => none

def run : List T → State Name Atom → Option (State Name Atom)
  | [], st => some st
  | t :: ts, st => (step t st).bind (run ts)

def parse (ts : List T) : Option E :=
  match run ts (.need none []) with
  | some (.haveTerm value []) => some value
  | _ => none

/- Only calls with arguments expose a bracket. The printer may also
choose to group them outside the right operand of a dot. -/
mutual
  def render (everyCall rhs : Bool) : E → List T
    | .atom a => [.atom a]
    | .call f [] => [.name f]
    | .call f (a :: args) =>
      let body := .name f :: .lbr :: (render everyCall false a ++ restArgs everyCall args)
      if everyCall || rhs then .lpar :: (body ++ [.rpar]) else body
    | .join l r =>
      .lpar :: (render everyCall false l ++ .dot :: (render everyCall true r ++ [.rpar]))

  def restArgs (everyCall : Bool) : List E → List T
    | [] => [.rbr]
    | a :: args => .comma :: (render everyCall false a ++ restArgs everyCall args)
end

/- The invariant applies in any pending join, on any stack and before
any suffix. The second part also allows any previously read arguments. -/
mutual
  theorem run_render (e : E) (allCalls : Bool) (l : Option E) (s : Stack) (tail : List T) :
      run (render allCalls l.isSome e ++ tail) (.need l s) =
        run tail (.haveTerm (combine l e) s) := by
    match e with
    | .atom _ => rfl
    | .call _ [] => rfl
    | .call f (a :: args) =>
      cases l <;> cases allCalls <;>
        simp [render, run, step, combine] <;>
        erw [run_render a _ none] <;>
        simp [combine, run_restArgs args, run, step]
    | .join x y =>
      simp [render, run, step]
      erw [run_render x _ none]
      simp [combine, run, step]
      erw [run_render y _ (some x)]
      rfl

  theorem run_restArgs (args : List E) (allCalls : Bool) (f : Name) (a : E)
      (done : List E) (s : Stack) (tail : List T) :
      run (restArgs allCalls args ++ tail) (.haveTerm a (.args f done :: s)) =
        run tail (.haveTerm (.call f (done ++ a :: args)) s) := by
    match args with
    | [] => rfl
    | b :: bs =>
      simp [restArgs, run, step]
      erw [run_render b _ none, run_restArgs bs]
      simp [combine]
end

/-- After trimming the rendered operand, a closing bracket exposes a call.
The Java rule inspects this final delimiter, without matching names. -/
def protect (ts : List T) : List T :=
  match ts.getLast? with
  | some .rbr => .lpar :: (ts ++ [.rpar])
  | _ => ts

theorem args_end_in_bracket (args : List E) :
    (restArgs false args).getLast? = some .rbr := by
  induction args with
  | nil => rfl
  | cons a args ih =>
    rw [restArgs, ← List.singleton_append, List.getLast?_append, List.getLast?_append, ih]
    rfl

theorem protect_render (e : E) :
    protect (render false false e) = render false true e := by
  cases e with
  | atom _ => rfl
  | call f args =>
    cases args with
    | nil => rfl
    | cons a args =>
      have last : (render false false (.call f (a :: args))).getLast? = some .rbr := by
        change (([.name f, .lbr] : List T) ++ (render false false a ++ restArgs false args)).getLast? = _
        rw [List.getLast?_append, List.getLast?_append, args_end_in_bracket]
        rfl
      rw [protect, last]
      rfl
  | join l r =>
    have last : (render false false (.join l r)).getLast? = some .rpar := by
      rw [render, ← List.singleton_append, List.getLast?_append, List.getLast?_append,
          ← List.singleton_append, List.getLast?_append, List.getLast?_append]
      rfl
    rw [protect, last]
    rfl

/-- A standalone term returns exactly the original tree. In particular,
this preserves all argument expressions, their order, and their arity. -/
theorem roundtrip (e : E) (allCalls : Bool) :
    parse (render allCalls false e) = some e := by
  have h := run_render e allCalls none [] []
  rw [List.append_nil] at h
  unfold parse
  erw [h]
  rfl

/-- Without the parentheses around the right operand, the dot supplies
an additional argument for any function and any nonempty argument list. -/
theorem ungrouped_receiver (l : E) (f : Name) (a : E) (args : List E) :
    parse (.lpar :: (render false false l ++
      .dot :: (render false false (.call f (a :: args)) ++ [.rpar]))) =
      some (.call f (l :: a :: args)) := by
  simp [parse, render, run, step]
  erw [run_render l _ none]
  simp [run, step, combine]
  erw [run_render a _ none, run_restArgs]
  rfl

def joinText (lhs rhs : List T) : List T :=
  .lpar :: (lhs ++ .dot :: (rhs ++ [.rpar]))

/-- The only extra grouping required by the right fold is on its initial
operand. Each step already encloses the compound join in parentheses. -/
theorem render_fold (operands : List E) (last : E) :
    (operands.map (render false false)).foldr joinText (protect (render false false last)) =
      render false true (operands.foldr Term.join last) := by
  induction operands with
  | nil => exact protect_render last
  | cons e es ih =>
    rw [List.map_cons, List.foldr_cons, ih]
    rfl

/-- The renderer folds two or more operands from the right. No algebraic
associativity of relational join is required. -/
theorem join_roundtrip (first : E) (middle : List E) (last : E) :
    parse (((first :: middle).map (render false false)).foldr
      joinText (protect (render false false last))) =
      some ((first :: middle).foldr Term.join last) := by
  rw [render_fold, List.foldr_cons]
  exact roundtrip (.join first (middle.foldr Term.join last)) false

/-- The same result holds in any surrounding context, with any
interpretation of names, atoms, applications and joins. -/
theorem interpret_join {Value : Type} (observe : E → Value)
    (first : E) (middle : List E) (last : E) :
    (parse (((first :: middle).map (render false false)).foldr
      joinText (protect (render false false last)))).map observe =
      some (observe ((first :: middle).foldr Term.join last)) := by
  rw [join_roundtrip]
  rfl

#print axioms ungrouped_receiver
#print axioms roundtrip
#print axioms protect_render
#print axioms join_roundtrip
#print axioms interpret_join
end ReplaySafety.JoinRendering
