/-!
Membership of a product with a singleton prefix amounts to membership in
successive unary joins.  The suffix can have any arity and multiplicity.
The proof uses no nonemptiness hypothesis about the relation or suffix, and
no type restriction on atoms outside the singleton prefix.  Pure relations
are interpreted extensionally.  Unary joins fix one coordinate at a time.
-/

namespace ReplaySafety.SingletonPrefix

variable {α : Type}

abbrev Rel (α : Type) := List α → Prop
abbrev Column (α : Type) := α → Prop

def unary (x : Column α) : Rel α := fun t => ∃ a, x a ∧ t = [a]
def product (p q : Rel α) : Rel α :=
  fun t => ∃ l r, p l ∧ q r ∧ t = l ++ r

def subset (p q : Rel α) : Prop := ∀ t, p t → q t
def singleton (x : Column α) : Prop := ∃ a, x a ∧ ∀ b, x b → b = a

def join (x : Column α) (r : Rel α) : Rel α :=
  fun t => ∃ a, x a ∧ r (a :: t)

def prepend : List (Column α) → Rel α → Rel α
  | [], q => q
  | x :: xs, q => product (unary x) (prepend xs q)

def project : List (Column α) → Rel α → Rel α
  | [], r => r
  | x :: xs, r => project xs (join x r)

/-- Reassociation changes no tuples.  A nested product of arbitrary shape
can be reassociated until its first column is exposed. -/
theorem product_assoc (p q r : Rel α) :
    product (product p q) r = product p (product q r) := by
  funext t
  apply propext
  constructor
  · rintro ⟨_, c, ⟨a, b, ha, hb, rfl⟩, hc, rfl⟩
    exact ⟨a, b ++ c, ha, ⟨b, c, hb, hc, rfl⟩, List.append_assoc a b c⟩
  · rintro ⟨a, _, ha, ⟨b, c, hb, hc, rfl⟩, rfl⟩
    exact ⟨a ++ b, c, ⟨a, b, ha, hb, rfl⟩, hc, (List.append_assoc a b c).symm⟩

theorem split_column (x : Column α) (q r : Rel α) (h : singleton x) :
    subset (product (unary x) q) r ↔ subset q (join x r) := by
  rcases h with ⟨a, ha, unique⟩
  constructor
  · intro incl t ht
    exact ⟨a, ha, incl (a :: t) ⟨[a], t, ⟨a, ha, rfl⟩, ht, rfl⟩⟩
  · rintro incl _ ⟨_, t, ⟨b, hb, rfl⟩, ht, rfl⟩
    obtain ⟨c, hc, hr⟩ := incl t ht
    have e : b = c := (unique b hb).trans (unique c hc).symm
    subst b
    exact hr

theorem membership (xs : List (Column α)) (q r : Rel α)
    (h : ∀ x ∈ xs, singleton x) :
    subset (prepend xs q) r ↔ subset q (project xs r) := by
  induction xs generalizing r with
  | nil => rfl
  | cons x xs ih =>
    exact (split_column x (prepend xs q) r (h x (by simp))).trans
      (ih (join x r) (fun y hy => h y (by simp [hy])))

theorem nonmembership (xs : List (Column α)) (q r : Rel α)
    (h : ∀ x ∈ xs, singleton x) :
    ¬subset (prepend xs q) r ↔ ¬subset q (project xs r) :=
  not_congr (membership xs q r h)

/-- An index may include a source/candidate tag, a membership occurrence,
and the values of all bound variables at this occurrence. Thus the context
may combine many sites and quantify over nested assignments. It need not
be monotone. The same model facts, parameter domains, disjointness guards
and Boolean difference can be used on either side. -/
theorem replay_iff {World : Type} {Site : World → Type}
    (valid : World → Prop) (context : (w : World) → (Site w → Prop) → Prop)
    (xs : (w : World) → Site w → List (Column α))
    (q r : (w : World) → Site w → Rel α)
    (h : ∀ w, valid w → ∀ i, ∀ x ∈ xs w i, singleton x) :
    (∃ w, valid w ∧ context w
      (fun i => subset (prepend (xs w i) (q w i)) (r w i))) ↔
    (∃ w, valid w ∧ context w
      (fun i => subset (q w i) (project (xs w i) (r w i)))) := by
  apply exists_congr
  intro w
  have same (hw : valid w) :
      (fun i => subset (prepend (xs w i) (q w i)) (r w i)) =
      (fun i => subset (q w i) (project (xs w i) (r w i))) :=
    funext (fun i => propext (membership _ _ _ (h w hw i)))
  constructor
  · rintro ⟨hw, hc⟩
    exact ⟨hw, (congrArg (context w) (same hw)).mp hc⟩
  · rintro ⟨hw, hc⟩
    exact ⟨hw, (congrArg (context w) (same hw)).mpr hc⟩

#print axioms product_assoc
#print axioms split_column
#print axioms membership
#print axioms nonmembership
#print axioms replay_iff

end ReplaySafety.SingletonPrefix
