/- Operator-level model of the Alloy integer replay repairs.
   Neither arithmetic reassociation nor a claim about the full parser is needed. -/
namespace NumericReplay

-- Relations in the counterexamples are predicates on integer atoms.
def singleton (x : Int) : Int → Prop := fun n => n = x

theorem erase_empty_changes_equality :
    singleton (([] : List Int).sum) = singleton 0 ∧
    (fun _ : Int => False) ≠ singleton 0 := by
  refine ⟨rfl, fun h => ?_⟩
  have hx : singleton 0 0 := rfl
  rw [← h] at hx
  exact hx

theorem union_is_not_addition :
    (fun n => singleton 1 n ∨ singleton 1 n) ≠ singleton (1 + 1) := by
  intro h
  have h1 : (fun n => singleton 1 n ∨ singleton 1 n) 1 := Or.inl rfl
  rw [h] at h1
  exact (by unfold singleton; decide : ¬ singleton (1 + 1) 1) h1

theorem difference_is_not_subtraction :
    (fun n => singleton 1 n ∧ ¬singleton 1 n) ≠ singleton (1 - 1) := by
  intro h
  have h0 : singleton (1 - 1) 0 := rfl
  rw [← h] at h0
  exact h0.2 h0.1

-- Explicit sum followed by a cast to an atom. The scalar type can include
-- an overflow flag. No assumption that the original relation is a singleton.
theorem restored_sum {R I : Type} (aggregate : R → I) (atom : I → R)
    {source replay : R} (child : replay = source) :
    atom (aggregate replay) = atom (aggregate source) :=
  congrArg (fun r => atom (aggregate r)) child

inductive Op where | plus | minus
inductive SyntaxOp where | funAdd | funSub

def emit : Op → SyntaxOp
  | .plus => .funAdd
  | .minus => .funSub

def readOp : SyntaxOp → Op
  | .funAdd => .plus
  | .funSub => .minus

-- Parameterized by the same scalar semantics on both sides. Children keep
-- their order, and no associativity or no-overflow hypothesis is required.
theorem restored_arithmetic {I : Type} (sem : Op → I → I → I) (op : Op)
    {a b a' b' : I} (left : a' = a) (right : b' = b) :
    sem (readOp (emit op)) a' b' = sem op a b := by
  rw [left, right]
  cases op <;> rfl

-- In scalar position the parser may be able to infer the aggregate from
-- the child type. In every other case the explicit scalar operator is kept.
theorem restored_scalar {R I : Type} (aggregate : R → I) (implicitRead : R → I)
    (canInfer : Bool) {source replay : R} (child : replay = source)
    (inferred : canInfer = true → implicitRead source = aggregate source) :
    (if canInfer then implicitRead replay else aggregate replay) = aggregate source := by
  rw [child]
  split
  · exact inferred ‹canInfer = true›
  · rfl

-- Once a lost edge has been restored, the typed operator model admits
-- a structural round trip for nested sums, casts and arithmetic. A leaf
-- stands for a separately checked subterm at the indicated sort.
inductive Kind where | relation | scalar
inductive Tree (O : Type) : Kind → Type where
  | leaf {k : Kind} (id : Nat) : Tree O k
  | sum (r : Tree O .relation) : Tree O .scalar
  | atom (i : Tree O .scalar) : Tree O .relation
  | binary (op : O) (a b : Tree O .scalar) : Tree O .scalar

def translate {A B : Type} (f : A → B) : {k : Kind} → Tree A k → Tree B k
  | _, .leaf n => .leaf n
  | _, .sum r => .sum (translate f r)
  | _, .atom i => .atom (translate f i)
  | _, .binary op a b => .binary (f op) (translate f a) (translate f b)

theorem typed_round_trip {k : Kind} (t : Tree Op k) :
    translate readOp (translate emit t) = t := by
  induction t with
  | leaf => rfl
  | sum _ ih => simp only [translate, ih]
  | atom _ ih => simp only [translate, ih]
  | binary op _ _ l r =>
    simp only [translate, l, r]
    cases op <;> rfl

end NumericReplay
