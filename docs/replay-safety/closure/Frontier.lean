/- Exact unary column evidence does not change the arity of an edit.
   A primitive frontier retains both actual children in source order. -/
namespace ReplaySafety.Frontier
inductive Tree (A : Type) where
  | leaf : A → Tree A
  | node : A → Tree A → Tree A → Tree A

variable {A B : Type}

def leaves : Tree A → List A
  | .leaf a => [a]
  | .node _ l r => leaves l ++ leaves r

def eval (atom : A → B) (combine : A → B → B → B) : Tree A → B
  | .leaf a => atom a
  | .node a l r => combine a (eval atom combine l) (eval atom combine r)

def barrier (stop : A → Bool) : Tree A → Bool
  | .leaf a => stop a
  | .node a l r => stop a || barrier stop l || barrier stop r

-- Independent choices below a binary boundary are permitted. Soundness
-- of each unblocked rewrite is a separate premise (e.g. guarded rotation).
def choose (stop : A → Bool) (proposal : Tree A → Tree A) : Tree A → Tree A
  | .leaf a => .leaf a
  | .node a l r =>
    if barrier stop (.node a l r) then
      .node a (choose stop proposal l) (choose stop proposal r)
    else proposal (.node a l r)

theorem unchanged_frontier (stop : A → Bool) (proposal : Tree A → Tree A)
    (a : A) (l r : Tree A) (h : barrier stop (.node a l r) = true) :
    choose stop proposal (.node a l r) =
      .node a (choose stop proposal l) (choose stop proposal r) := by
  simp [choose,h]

theorem preserve (stop : A → Bool) (proposal : Tree A → Tree A)
    (atom : A → B) (combine : A → B → B → B)
    (sound : ∀ t, barrier stop t = false →
       eval atom combine (proposal t) = eval atom combine t ∧ leaves (proposal t) = leaves t)
    (t : Tree A) :
    eval atom combine (choose stop proposal t) = eval atom combine t ∧
      leaves (choose stop proposal t) = leaves t := by
  induction t with
  | leaf a => simp [choose]
  | node a l r ihl ihr =>
    cases hb : barrier stop (.node a l r) with
    | false => simpa only [choose,hb,Bool.false_eq_true,ite_false] using sound (.node a l r) hb
    | true => simp [choose,hb,eval,leaves,ihl,ihr]

-- Association is observable to a distance algorithm even for operators
-- whose denotation is associative.
theorem distinct (a b c x y : A) :
    Tree.node x (.node y (.leaf a) (.leaf b)) (.leaf c) ≠
      Tree.node x (.leaf a) (.node y (.leaf b) (.leaf c)) := by simp
end ReplaySafety.Frontier
