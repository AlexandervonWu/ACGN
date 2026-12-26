/-!
Call resolution under overloading and module instantiation.

A slot is a declaration in a fixed compiled owner. Its token comes from the
parser, before selection of a forest or replacement of a body. A hole is an
entire formal type, including all columns of a relation. Different instances
of an import can have the same module name and different actual parameters.
-/
namespace ReplaySafety.CallableResolution

structure Frame where
  moduleName : String
  actuals : List String
  deriving DecidableEq

structure Head where
  owner : List Frame
  name : String
  predicate : Bool
  arity : Nat
  deriving DecidableEq

structure Decl (Ty : Type) where
  owner : List Frame
  name : String
  predicate : Bool
  holes : List Ty
  slot : Nat
  deriving DecidableEq

variable {Ty : Type}

def head (d : Decl Ty) : Head := ⟨d.owner, d.name, d.predicate, d.holes.length⟩

/-- Retain legacy keys on singleton buckets. Refine a collision by the ordered
    types and a stable slot inside a group of indistinguishable signatures. -/
def key (refine : Head → Bool) (d : Decl Ty) : Head × Option (List Ty × Nat) :=
  (head d, if refine (head d) then some (d.holes, d.slot) else none)

def Covers (catalog : List (Decl Ty)) (refine : Head → Bool) : Prop :=
  ∀ a ∈ catalog, ∀ b ∈ catalog, head a = head b → a ≠ b → refine (head a) = true

theorem separate {a b : Decl Ty} {catalog : List (Decl Ty)} {refine : Head → Bool}
    (complete : Covers catalog refine) (ha : a ∈ catalog) (hb : b ∈ catalog)
    (same : key refine a = key refine b) : a = b := by
  have h : head a = head b := congrArg Prod.fst same
  by_cases eq : a = b
  · exact eq
  have flag := complete a ha b hb h eq
  have pair := congrArg Prod.snd same
  simp only [key, ← h, flag, ite_true, Option.some.injEq, Prod.mk.injEq] at pair
  cases a; cases b
  simp only [head, Head.mk.injEq] at h
  exact Decl.mk.injEq .. |>.mpr ⟨h.1, h.2.1, h.2.2.1, pair.1, pair.2⟩

theorem different_holes {a b : Decl Ty} {catalog : List (Decl Ty)} {refine : Head → Bool}
    (complete : Covers catalog refine) (ha : a ∈ catalog) (hb : b ∈ catalog)
    (diff : a.holes ≠ b.holes) : key refine a ≠ key refine b :=
  fun h => diff (congrArg Decl.holes (separate complete ha hb h))

theorem legacy (d : Decl Ty) (refine : Head → Bool) (h : refine (head d) = false) :
    key refine d = (head d, none) := by simp [key, h]

/-- Accept exactly one entry. The supplied test can be the unqualified
    legacy query, the sealed declaration token or the refined semantic key. -/
def only {α : Type} (accept : α → Bool) (xs : List α) : Option α :=
  match xs.filter accept with
  | [x] => some x
  | _ => none

theorem only_iff {α : Type} {p : α → Bool} {xs : List α} {a : α} :
    only p xs = some a ↔ xs.filter p = [a] := by
  unfold only
  cases xs.filter p with
  | nil => simp
  | cons x tail => cases tail <;> simp

theorem collision_refused {α : Type} {p : α → Bool} {xs : List α} {a b : α}
    (ha : a ∈ xs) (hb : b ∈ xs) (pa : p a) (pb : p b) (ne : a ≠ b) :
    only p xs = none := by
  cases h : only p xs with
  | none => rfl
  | some c =>
    have x := List.mem_filter.mpr ⟨ha,pa⟩
    have y := List.mem_filter.mpr ⟨hb,pb⟩
    rw [only_iff.mp h, List.mem_singleton] at x y
    exact (ne (x.trans y.symm)).elim

theorem unique_lookup {α : Type} {p : α → Bool} {xs : List α} {a : α}
    (distinct : xs.Nodup) (ha : a ∈ xs) (pa : p a)
    (unique : ∀ b ∈ xs, p b → b = a) : only p xs = some a := by
  apply only_iff.mpr
  have nd := distinct.filter p
  have mem := List.mem_filter.mpr ⟨ha,pa⟩
  have all : ∀ b ∈ xs.filter p, b = a :=
    fun b h => unique b (List.mem_filter.mp h).1 (List.mem_filter.mp h).2
  generalize xs.filter p = ys at nd mem all ⊢
  cases ys with
  | nil => contradiction
  | cons x tail =>
    have eq := all x (by simp)
    cases tail with
    | nil => rw [eq]
    | cons y rest =>
      have hy := all y (by simp)
      exact ((List.nodup_cons.mp nd).1 (by simp [eq,hy])).elim

variable [DecidableEq Ty]

def resolve (catalog : List (Decl Ty)) (refine : Head → Bool)
    (sealed : Decl Ty) (observed : Head) : Option (Decl Ty) :=
  only (fun d => decide (head d = observed ∧ key refine d = key refine sealed)) catalog

theorem resolve_exact {catalog : List (Decl Ty)} {refine : Head → Bool}
    {d : Decl Ty} (nd : catalog.Nodup) (complete : Covers catalog refine)
    (present : d ∈ catalog) :
    resolve catalog refine d (head d) = some d := by
  apply unique_lookup nd present (by simp)
  intro b hb test
  exact separate complete hb present (of_decide_eq_true test).2

theorem reject_changed_head {catalog : List (Decl Ty)} {refine : Head → Bool}
    {d : Decl Ty} {observed : Head} (changed : observed ≠ head d) :
    resolve catalog refine d observed = none := by
  unfold resolve only
  have empty : catalog.filter (fun b => decide (head b = observed ∧
      key refine b = key refine d)) = [] := by
    apply List.filter_eq_nil_iff.mpr
    intro b _
    rw [decide_eq_true_eq]
    intro h
    exact changed (h.1.symm.trans (congrArg Prod.fst h.2))
  rw [empty]

/-- Reordering, extending or projecting the catalog cannot silently
    retarget a retained occurrence. Each side can use its own collision flags. -/
theorem stable {a b : List (Decl Ty)} {f g : Head → Bool} {d : Decl Ty}
    (na : a.Nodup) (nb : b.Nodup) (ca : Covers a f) (cb : Covers b g)
    (ha : d ∈ a) (hb : d ∈ b) :
    resolve a f d (head d) = resolve b g d (head d) := by
  rw [resolve_exact na ca ha, resolve_exact nb cb hb]

/-- Interpret the actuals as a dependent assignment, with one value of
    the formal carrier at each position. The result can be a relation or a
    proposition. A containing term may use the result in any context. -/
def Args (Val : Ty → Type) (d : Decl Ty) :=
  (i : Fin d.holes.length) → Val (d.holes.get i)

def applyAt {Val : Ty → Type} {R : Type} (interp : (d : Decl Ty) → Args Val d → R)
    (source : Decl Ty) (actuals : Args Val source) (target : Option (Decl Ty)) : Option R :=
  target.bind fun d => if h : source.holes = d.holes then
    some (interp d (fun i => h ▸ (show (j : Fin source.holes.length) →
      Val (source.holes.get j) from actuals) <| i))
  else none

theorem contextual_replay {Val : Ty → Type} {R Out : Type}
    (interp : (d : Decl Ty) → Args Val d → R) (context : R → Out)
    {catalog : List (Decl Ty)} {refine : Head → Bool} {d : Decl Ty}
    (nd : catalog.Nodup) (complete : Covers catalog refine)
    (present : d ∈ catalog) (args : Args Val d) :
    (applyAt interp d args (resolve catalog refine d (head d))).map context =
      some (context (interp d args)) := by
  rw [resolve_exact nd complete present]
  simp [applyAt]

/- A qualified name is followed one actual open at a time. Its accepted
    owner path is witnessed by the module graph, including actual arguments. -/
variable {Owner : Type}
def walk (edge : Owner → String → Option (Frame × Owner)) (m : Owner) :
    List String → Option (List Frame × Owner)
  | [] => some ([], m)
  | x :: xs => do
    let (f, n) ← edge m x
    let (fs, t) ← walk edge n xs
    pure (f :: fs, t)

inductive Reaches (edge : Owner → String → Option (Frame × Owner)) :
    Owner → List String → List Frame → Owner → Prop where
  | here (m) : Reaches edge m [] [] m
  | step {m x f n xs fs t} : edge m x = some (f,n) →
      Reaches edge n xs fs t → Reaches edge m (x :: xs) (f :: fs) t

theorem path_exact {edge : Owner → String → Option (Frame × Owner)}
    {m t : Owner} {xs : List String} {fs : List Frame} :
    walk edge m xs = some (fs, t) ↔ Reaches edge m xs fs t := by
  constructor
  · induction xs generalizing m fs with
    | nil =>
      simp only [walk, Option.some.injEq, Prod.mk.injEq]
      rintro ⟨rfl,rfl⟩
      exact .here _
    | cons x xs ih =>
      cases h : edge m x with
      | none => simp [walk,h]
      | some pair =>
        obtain ⟨f,n⟩ := pair
        cases k : walk edge n xs with
        | none => simp [walk, h, k]
        | some pair =>
          obtain ⟨rest, dest⟩ := pair
          simp [walk,h,k]
          rintro rfl rfl
          exact .step h (ih k)
  · intro h
    induction h with
    | here => rfl
    | step e _ ih => simp [walk,e,ih]

/-- Collision detection uses the entire catalog, before any root selection. -/
def collisions (cat : List (Decl Ty)) (h : Head) : Bool :=
  cat.any fun a => decide (head a = h) &&
    cat.any fun b => decide (head b = h ∧ b ≠ a)

theorem collisions_cover (cat : List (Decl Ty)) : Covers cat (collisions cat) := by
  intro a ha b hb h diff
  refine List.any_eq_true.mpr ⟨a, ha, ?_⟩
  simp only [decide_true, decide_eq_true_eq, List.any_eq_true, Bool.and_eq_true, true_and]
  exact ⟨b, hb, h.symm, Ne.symm diff⟩

/-- A sealed occurrence carries a session token and an ordered vector of
    argument tokens. Retargeting a position or moving across sessions fails. -/
def admit {Token : Type} [DecidableEq Token]
    (edge : Owner → String → Option (Frame × Owner))
    (root : Owner) (path : List String) (owns : Owner → Decl Ty → Bool)
    (d : Decl Ty) (observed : Head) (sealed current : Token × List Token) : Option (Decl Ty) :=
  (walk edge root path).bind fun (frames, dest) =>
    if frames = d.owner ∧ owns dest d ∧ observed = head d ∧ current = sealed then some d
    else none

omit [DecidableEq Ty] in
theorem admit_iff {Token : Type} [DecidableEq Token]
    {edge : Owner → String → Option (Frame × Owner)}
    {root : Owner} {path : List String} {owns : Owner → Decl Ty → Bool}
    {d result : Decl Ty} {observed : Head} {sealed current : Token × List Token} :
    admit edge root path owns d observed sealed current = some result ↔
    (∃ dest, Reaches edge root path d.owner dest ∧ owns dest d) ∧
    observed = head d ∧ current = sealed ∧ d = result := by
  unfold admit
  simp only [← path_exact]
  cases h : walk edge root path with
  | none => simp
  | some pair =>
    obtain ⟨fs,t⟩ := pair
    simp [Option.bind, and_assoc]
    <;> grind

/- A shorter spelling is safe when both paths reach the very same compiled
    module instance and the selector returns the same declaration there. -/
omit [DecidableEq Ty] in
theorem render_via_alias {Result : Type}
    {edge : Owner → String → Option (Frame × Owner)}
    {root dest : Owner} {xs ys : List String} {fs gs : List Frame}
    (first : Reaches edge root xs fs dest)
    (second : Reaches edge root ys gs dest)
    (lookup : Owner → Option (Decl Ty)) (interpret : Decl Ty → Result) :
    ((walk edge root xs).bind (fun p => lookup p.2)).map interpret =
    ((walk edge root ys).bind (fun p => lookup p.2)).map interpret := by
  rw [path_exact.mpr first, path_exact.mpr second]
  rfl

/-- A join with an interior relation of width at least two has separate
    boundary columns. Arbitrary payloads carry the remaining columns on
    each side, including any interior tuple. -/
theorem reassociate {A B C L R : Type} (a : A → L → Prop)
    (b : L → B → R → Prop) (c : R → C → Prop) (x : A) (y : B) (z : C) :
    (∃ l, a x l ∧ ∃ r, b l y r ∧ c r z) ↔
    (∃ r, (∃ l, a x l ∧ b l y r) ∧ c r z) := by
  constructor
  · rintro ⟨l, ha, r, hb, hc⟩
    exact ⟨r, ⟨l, ha, hb⟩, hc⟩
  · rintro ⟨r, ⟨l, ha, hb⟩, hc⟩
    exact ⟨l, ha, r, hb, hc⟩

/-- A partial arity observation can disable an optimization without
    preventing construction of the original expression. -/
def guarded {Tree : Type} (width : Option Nat) (tree : Tree)
    (rotate : Tree → Tree) : Tree :=
  match width with
  | some (_n + 2) => rotate tree
  | _ => tree

theorem guarded_sound {Tree Value : Type} (width : Option Nat) (t : Tree)
    (rotate : Tree → Tree) (obs : Tree → Value)
    (safe : ∀ n, width = some (n + 2) → obs (rotate t) = obs t) :
    obs (guarded width t rotate) = obs t := by
  match width with
  | none | some 0 | some 1 => rfl
  | some (n + 2) => exact safe n rfl

#print axioms render_via_alias
#print axioms reassociate
#print axioms guarded_sound
#print axioms collisions_cover
#print axioms separate
#print axioms different_holes
#print axioms collision_refused
#print axioms resolve_exact
#print axioms reject_changed_head
#print axioms stable
#print axioms contextual_replay
#print axioms path_exact
#print axioms admit_iff

/- Qualified and unqualified references may pass through different scopes.
    Compare the declaration returned by the compiler in each scope. -/
omit [DecidableEq Ty] in
theorem respell {Scope Spelling R : Type}
    (select : Scope → Spelling → Option (Decl Ty))
    (evaluate : Decl Ty → R) {s t : Scope} {x y : Spelling} {d : Decl Ty}
    (original : select s x = some d) (printed : select t y = some d) :
    (select s x).map evaluate = (select t y).map evaluate := by
  rw [original, printed]

#print axioms respell

/- The declaration table belongs to its source tree. Evidence to rewrite a
   declaration is issued separately, only in its own compilation context. -/
def inspect {Session Evidence : Type} [DecidableEq Session]
    (source consumer : Session) (binding : Option (Decl Ty))
    (authorize : Decl Ty → Option Evidence) : Option (Decl Ty) × Option Evidence :=
  (binding, if source = consumer then binding.bind authorize else none)

omit [DecidableEq Ty] in
theorem inspect_foreign {Session Evidence : Type} [DecidableEq Session]
    {source consumer : Session} (binding : Option (Decl Ty))
    (authorize : Decl Ty → Option Evidence) (distinct : source ≠ consumer) :
    inspect source consumer binding authorize = (binding, none) := by
  simp [inspect, distinct]

theorem inspect_local {Session Evidence : Type} [DecidableEq Session]
    (s : Session) (authorize : Decl Ty → Option Evidence)
    {catalog : List (Decl Ty)} {refine : Head → Bool} {d : Decl Ty}
    (nd : catalog.Nodup) (complete : Covers catalog refine) (present : d ∈ catalog) :
    inspect s s (resolve catalog refine d (head d)) authorize = (some d, authorize d) := by
  simp [inspect, resolve_exact nd complete present]

#print axioms inspect_foreign
#print axioms inspect_local
end ReplaySafety.CallableResolution
