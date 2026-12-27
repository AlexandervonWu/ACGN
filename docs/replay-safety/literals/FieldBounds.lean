/-!
An indexed field keeps the declaration that supplied it. A lookup key can
forget information, in particular the bound expression and its multiplicity.
We model the first entry retained for a key and check its declaration token
separately. A token belongs to a single parser session.
-/
namespace ReplaySafety.FieldBounds

variable {Decl Key : Type} [DecidableEq Key] [DecidableEq Decl]

/-- Index construction keeps the first reachable declaration at a key. -/
def entry (key : Decl → Key) (ds : List Decl) (query : Key) : Option Decl :=
  ds.find? fun d => decide (key d = query)

/-- The expected declaration has already been resolved by owner and name. -/
def register (key : Decl → Key) (ds : List Decl) (d : Decl) : Option Decl :=
  match entry key ds (key d) with
  | none => none
  | some found => if found = d then some found else none

theorem registered_iff {key : Decl → Key} {ds : List Decl} {d x : Decl} :
    register key ds d = some x ↔ entry key ds (key d) = some d ∧ x = d := by
  unfold register
  cases h : entry key ds (key d) with
  | none => simp
  | some y =>
    by_cases e : y = d
    · subst y
      simp [eq_comm]
    · simp [e]

theorem wrong_declaration {key : Decl → Key} {ds : List Decl} {d x : Decl}
    (first : entry key ds (key d) = some x) (different : x ≠ d) :
    register key ds d = none := by
  simp [register, first, different]

theorem complete {key : Decl → Key} {ds : List Decl} {d : Decl}
    (present : d ∈ ds) (unique : ∀ x ∈ ds, key x = key d → x = d) :
    register key ds d = some d := by
  apply registered_iff.mpr
  refine ⟨?_, rfl⟩
  unfold entry
  induction ds with
  | nil => contradiction
  | cons x tail ih =>
    by_cases e : key x = key d
    · have eq := unique x (by simp) e
      subst x
      simp
    · have ne : d ≠ x := fun h => e (by rw [h])
      have rest := ih (by simpa [ne] using present)
        (fun y hy => unique y (List.mem_cons_of_mem _ hy))
      simpa [List.find?, e] using rest

/-- The whole list is traversed in order. Selection of predicates does
    not affect the set of signature declarations visited or create an
    unregistered substitute for a missing entry. -/
theorem register_all {key : Decl → Key} {ds selected : List Decl}
    (present : ∀ d ∈ selected, d ∈ ds)
    (unique : ∀ d ∈ selected, ∀ x ∈ ds, key x = key d → x = d) :
    selected.mapM (register key ds) = some selected := by
  induction selected with
  | nil => rfl
  | cons d tail ih =>
    have head := complete (present d (by simp)) (unique d (by simp))
    have rest := ih (fun x h => present x (List.mem_cons_of_mem _ h))
      (fun x h => unique x (List.mem_cons_of_mem _ h))
    simp [List.mapM_cons, head, rest]

section Semantics

variable {World Tuple : Type}

/-- A world contains all state, arguments, and any other fields needed to
    evaluate a bound. Rows may be arbitrary tuples. Multiplicity and facts
    can depend on the entire relation, including the empty relation. -/
structure Meaning (World Tuple : Type) where
  bound : World → Tuple → Prop
  constraint : World → (Tuple → Prop) → Prop

def admits (field : Meaning World Tuple) (w : World) (rows : Tuple → Prop) : Prop :=
  (∀ t, rows t → field.bound w t) ∧ field.constraint w rows

/-- Exact types can safely decorate the relation when the type checker
    establishes containment. No tuple or witness is required in the bound. -/
theorem with_carrier (field : Meaning World Tuple) (carrier : Tuple → Prop)
    (typed : ∀ w t, field.bound w t → carrier t) (w : World) (rows : Tuple → Prop) :
    ((∀ t, rows t → carrier t) ∧ admits field w rows) ↔ admits field w rows :=
  ⟨And.right, fun h => ⟨fun t ht => typed w t (h.1 t ht), h⟩⟩

/-- Replacing a proper bound with its type can admit a forbidden relation. -/
theorem carrier_too_wide (field : Meaning World Tuple) (carrier : Tuple → Prop)
    (w : World) (rows : Tuple → Prop) (wellTyped : ∀ t, rows t → carrier t)
    (other : field.constraint w rows) {t : Tuple} (chosen : rows t)
    (excluded : ¬ field.bound w t) :
    admits ⟨fun _ => carrier, field.constraint⟩ w rows ∧ ¬ admits field w rows :=
  ⟨⟨wellTyped,other⟩, fun h => excluded (h.1 t chosen)⟩

/-- The registration result preserves both the actual field restrictions
    and an arbitrary downstream observation on the same declaration. -/
theorem preserved {key : Decl → Key} {ds : List Decl} {d found : Decl}
    (checked : register key ds d = some found)
    (meaning : Decl → Meaning World Tuple) (w : World) (rows : Tuple → Prop)
    {Result : Type} (observe : Decl → Result) :
    (admits (meaning found) w rows ↔ admits (meaning d) w rows) ∧
      observe found = observe d := by
  rw [(registered_iff.mp checked).2]
  exact ⟨Iff.rfl, rfl⟩

end Semantics
end ReplaySafety.FieldBounds

namespace ReplaySafety.FieldBounds

section Lookup

variable {Decl Key Hint Result : Type} [DecidableEq Key]

/-- Presence alone forces a hit in the index, even if different declarations
    have the same key. The identity check in register is a separate condition. -/
theorem indexed {ds : List Decl} (key : Decl → Key) {d : Decl} (present : d ∈ ds) :
    ∃ x, entry key ds (key d) = some x := by
  unfold entry
  induction ds with
  | nil => contradiction
  | cons x tail ih =>
    by_cases h : key x = key d
    · exact ⟨x, by simp [List.find?, h]⟩
    · have ne : d ≠ x := fun e => h (by rw [e])
      obtain ⟨y,hy⟩ := ih (by simpa [ne] using present)
      exact ⟨y, by simpa [List.find?, h] using hy⟩

/-- A hint is a partial computation. A failed hint on the unused branch
    must not prevent a successful lookup. -/
def lookupOr (hit : Option Decl) (use : Decl → Option Result)
    (hint : Unit → Option Hint) (build : Hint → Option Result) : Option Result :=
  match hit with
  | some x => use x
  | none => (hint ()).bind build

theorem hint_independent {ds : List Decl} (key : Decl → Key) {d : Decl}
    (present : d ∈ ds) (use : Decl → Option Result)
    (hint : Unit → Option Hint) (build : Hint → Option Result) :
    lookupOr (entry key ds (key d)) use hint build =
      (entry key ds (key d)).bind use := by
  obtain ⟨x,h⟩ := indexed key present
  rw [h]
  rfl

/-- Eagerly demanding a hint used to reject some hits. On a hit for
    which it succeeded the authoritative observation is unchanged. -/
theorem eager_agrees {ds : List Decl} (key : Decl → Key) {d : Decl}
    (present : d ∈ ds) (use : Decl → Option Result)
    (hint : Unit → Option Hint) (build : Hint → Option Result)
    {v : Hint} (ok : hint () = some v) :
    ((hint ()).bind (fun h =>
      lookupOr (entry key ds (key d)) use (fun _ => some h) build)) =
      (entry key ds (key d)).bind use := by
  rw [ok]
  exact hint_independent key present use (fun _ => some v) build

end Lookup
end ReplaySafety.FieldBounds
