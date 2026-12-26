import Std

/-! Source evidence for dependent JOIN and ARROW. A module supplies one
    authoritative stack for every primitive carrier. An atom type or an
    arbitrary product of remaining columns can serve as a tuple component. -/
namespace ReplaySafety.Chains

variable {M C A B X : Type}

structure Column (M C : Type) where
  owner : M
  head : C
  stack : List C

def column (parents : M → C → List C) (m : M) (c : C) : Column M C :=
  ⟨m, c, c :: parents m c⟩

def product (parents : M → C → List C) (m : M) (cs : List C) :=
  cs.map (column parents m)

theorem exact_heads (parents : M → C → List C) (m : M) (cs : List C) :
    (product parents m cs).map Column.head = cs := by
  simp [product, List.map_map, Function.comp_def, column]

/-- Lifting the unary occurrence from the same table gives the identical
    witness at *any* position of every correlated product. -/
theorem unary_in_product (parents : M → C → List C) (m : M)
    (left right : List C) (c : C) :
    product parents m (left ++ c :: right) =
      product parents m left ++ product parents m [c] ++ product parents m right := by
  simp [product]

theorem stack_functional (parents : M → C → List C) (m : M)
    {xs ys : List C} {u v : Column M C}
    (hu : u ∈ product parents m xs) (hv : v ∈ product parents m ys)
    (same : u.head = v.head) : u = v := by
  obtain ⟨a,_,rfl⟩ := List.mem_map.mp hu
  obtain ⟨b,_,rfl⟩ := List.mem_map.mp hv
  exact congrArg (column parents m) (show a = b from same)

/-- Reconstructing a primitive view during guarded-tree matching binds
    the source module, carrier and complete stack independently of the port. -/
theorem recheck_unary (parents : M → C → List C) (m : M) (c : C)
    (tree : List (Column M C)) :
    tree = product parents m [c] ↔
    ∃ w, tree = [w] ∧ w.owner = m ∧ w.head = c ∧ w.stack = c :: parents m c := by
  constructor
  · rintro rfl
    exact ⟨column parents m c, rfl, rfl, rfl, rfl⟩
  · rintro ⟨⟨owner,head,stack⟩, rfl, ho, hh, hs⟩
    change owner = m at ho
    change head = c at hh
    change stack = c :: parents m c at hs
    subst owner head stack
    rfl

/-- Exact carrier evidence permits retention of the shared JOIN guard.
    The relations at that boundary can be arbitrary subsets, including
    empty and disjoint subsets. No assumption of an actual match is made. -/
theorem join_guard (denote : M → C → X → Prop)
    {m : M} {c : C} (parents : M → C → List C)
    (L : A → X → Prop) (R : X → B → Prop)
    (typed : (∀ a x, L a x → denote m c x) ∨ (∀ x b, R x b → denote m c x))
    (a : A) (b : B) :
    (∃ x, L a x ∧ R x b) ↔
      (∃ x, L a x ∧ R x b ∧
        ∀ w ∈ product parents m [c], denote w.owner w.head x) := by
  constructor
  · rintro ⟨x, hl, hr⟩
    refine ⟨x,hl,hr,?_⟩
    have hx := typed.elim (fun h => h a x hl) (fun h => h x b hr)
    simp [product, column, hx]
  · rintro ⟨x, hl, hr, _⟩
    exact ⟨x,hl,hr⟩

/-- A split may use only a nonempty family of exhaustive direct branches.
    The pointwise equation is the module's abstract-extends axiom.
    In particular partial lists of subset declarations give no such axiom. -/
inductive Covered (denote : C → A → Prop) (represented : C → Prop) : C → Prop
  | member {c} (h : represented c) : Covered denote represented c
  | split {c} (branches : List C) (nonempty : branches ≠ [])
      (exhaustive : ∀ x, denote c x ↔ ∃ d ∈ branches, denote d x)
      (all : ∀ d ∈ branches, Covered denote represented d) :
      Covered denote represented c

theorem Covered.branch {denote : C → A → Prop} {represented : C → Prop} {c : C}
    (h : Covered denote represented c) (x : A) :
    denote c x → ∃ d, represented d ∧ denote d x := by
  induction h with
  | member h => exact fun hx => ⟨_, h, hx⟩
  | split branches _ exhaustive _ ih =>
    intro hx
    obtain ⟨d,hd,member⟩ := (exhaustive x).mp hx
    exact ih d hd member

/-- Recursive test for a complete correlated expansion. When splitting
    the head, each branch must justify the rest of the target using only
    rows under that very head. At width zero an actual row is required. -/
def completeRows (denote : C → A → Prop) (rows : List C → Prop) : List C → Prop
  | [] => rows []
  | c :: cs => Covered denote (fun d => completeRows denote (fun ds => rows (d :: ds)) cs) c

def fits (denote : C → A → Prop) : List C → List A → Prop
  | [], [] => True
  | c :: cs, x :: xs => denote c x ∧ fits denote cs xs
  | _, _ => False

theorem complete_cover {denote : C → A → Prop} {rows : List C → Prop}
    {target : List C} (covered : completeRows denote rows target)
    {tuple : List A} (accepted : fits denote target tuple) :
    ∃ row, rows row ∧ fits denote row tuple := by
  induction target generalizing rows tuple with
  | nil => exact ⟨[], covered, accepted⟩
  | cons c cs ih =>
    cases tuple with
    | nil => contradiction
    | cons x xs =>
      simp only [completeRows] at covered
      simp only [fits] at accepted
      obtain ⟨d,rest,hd⟩ := covered.branch x accepted.1
      obtain ⟨ds,hr,hds⟩ := ih rest accepted.2
      exact ⟨d :: ds, hr, hd, hds⟩

theorem family_equivalent {denote : C → A → Prop} {prior current : List C → Prop}
    (allRows : ∀ row, current row → completeRows denote prior row)
    (below : ∀ old, prior old → ∃ new, current new ∧
       ∀ tuple, fits denote old tuple → fits denote new tuple) (tuple : List A) :
    (∃ row, prior row ∧ fits denote row tuple) ↔
      (∃ row, current row ∧ fits denote row tuple) := by
  constructor
  · rintro ⟨old,ho,hfit⟩
    obtain ⟨new,hn,h⟩ := below old ho
    exact ⟨new,hn,h tuple hfit⟩
  · rintro ⟨new,hn,hfit⟩
    exact complete_cover (allRows new hn) hfit

/-- Preserve whole correlated alternatives. A branch may contain arbitrary
    products on either side. We do not take independent column projections. -/
def arrow (left : A → Prop) (right : B → Prop) (t : A × B) : Prop :=
  left t.1 ∧ right t.2

theorem retype_product {left left' : A → Prop} {right right' : B → Prop}
    (hl : ∀ x, left' x → left x) (hr : ∀ y, right' y → right y) :
    ∀ t, arrow left' right' t → arrow left right t :=
  fun t h => ⟨hl t.1 h.1, hr t.2 h.2⟩

theorem retype_under_context {left left' : A → Prop} {right right' : B → Prop}
    (hl : left = left') (hr : right = right')
    (context : (A × B → Prop) → X) :
    context (arrow left right) = context (arrow left' right') := by
  rw [hl, hr]

end ReplaySafety.Chains
