/- Local denotations for three parser / printer repairs. No constraint on domain size. -/
namespace ReplaySafety.Atoms

inductive Literal where
  | yes | no

def decode : Literal → Bool
  | .yes => true
  | .no => false

def blankFallback (_ : Literal) := false

theorem blank_loses_true : blankFallback .yes ≠ decode .yes := by decide

theorem restore_literal (b : Bool) (context : Bool → Prop) :
    context (decode (if b then .yes else .no)) ↔ context b := by
  cases b <;> exact Iff.rfl

inductive Mult where
  | any | some | lone | one

def meets {α : Type} (p : α → Prop) : Mult → Prop
  | .any => True
  | .some => ∃ x, p x
  | .lone => ∀ x y, p x → p y → x = y
  | .one => (∃ x, p x) ∧ ∀ x y, p x → p y → x = y

-- α and β are the tuple types inhabiting the two factors of the product.
def product {α β : Type} (r : α → β → Prop) (left right : Mult) : Prop :=
  (∀ y, meets (fun x => r x y) left) ∧ (∀ x, meets (r x) right)

inductive Token where
  | omitted | some | lone | one

def spell : Mult → Token
  | .any => .omitted
  | .some => .some
  | .lone => .lone
  | .one => .one

def readToken : Token → Mult
  | .omitted => .any
  | .some => .some
  | .lone => .lone
  | .one => .one

theorem product_roundtrip {α β : Type} (r : α → β → Prop) (l h : Mult) :
    product r (readToken (spell l)) (readToken (spell h)) ↔ product r l h := by
  cases l <;> cases h <;> exact Iff.rfl

theorem erasing_lone_unsound :
    product (fun (_ : Unit) (_ : Bool) => True) .any .any ∧
    ¬ product (fun (_ : Unit) (_ : Bool) => True) .any .lone := by
  refine ⟨⟨fun _ => trivial, fun _ => trivial⟩, fun h => ?_⟩
  exact Bool.false_ne_true (h.2 () false true trivial trivial)

theorem erasing_left_one_unsound :
    product (fun (_ _ : Unit) => False) .any .any ∧
    ¬ product (fun (_ _ : Unit) => False) .one .any := by
  refine ⟨⟨fun _ => trivial, fun _ => trivial⟩, fun h => ?_⟩
  obtain ⟨_, h'⟩ := (h.1 ()).1
  exact h'

-- β may itself be a tuple. The restriction is at the same state as the field.
theorem restrict_owner {α β : Type} (owner : α → Prop) (field : α → β → Prop)
    (bound : ∀ x y, field x y → owner x) :
    (fun x y => owner x ∧ field x y) = field := by
  funext x y
  exact propext ⟨And.right, fun h => ⟨bound x y h, h⟩⟩

theorem wrong_owner_changes_field :
    (fun x : Bool => x = true) ≠ (fun x => x = false) := by
  intro h
  have impossible : true = false := (congrFun h true).mp rfl
  exact Bool.false_ne_true impossible.symm

end ReplaySafety.Atoms
