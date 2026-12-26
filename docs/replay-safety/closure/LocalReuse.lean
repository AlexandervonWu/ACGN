import Std

namespace ReplaySafety.Closure.LocalReuse

/- O denotes occurrence identity. E includes all ambient bindings, phase and
   lexical owners. A witness W includes the descriptor, coordinate association
   and typed invocation. The producer supplies the validity of a completed
   construction. A partial construction has no entry in the completed table. -/
variable {O E W : Type} [DecidableEq O] [DecidableEq E]
abbrev Table (O E W : Type) := O → Option (E × W)

def lookup (t : Table O E W) (o : O) (e : E) : Option W := do
  let (scope, w) ← t o
  if e = scope then some w else none

def publish (t : Table O E W) (o : O) (e : E) (w : W) : Table O E W :=
  fun x => if x = o then some (e, w) else t x

def Sound (valid : O → E → W → Prop) (t : Table O E W) : Prop :=
  ∀ o e w, t o = some (e, w) → valid o e w

omit [DecidableEq O] in
theorem hit (t : Table O E W) (o : O) (e : E) (w : W) :
    lookup t o e = some w ↔ t o = some (e, w) := by
  cases h : t o with
  | none => simp [lookup, h]
  | some p =>
    obtain ⟨a,b⟩ := p
    by_cases eq : e = a <;> simp [lookup, h, eq, Ne.symm]

omit [DecidableEq O] in
theorem unique (t : Table O E W) (o : O) (a b : E) (v w : W)
    (ha : lookup t o a = some v) (hb : lookup t o b = some w) :
    a = b ∧ v = w := by
  simpa using ((hit t o a v).mp ha).symm.trans ((hit t o b w).mp hb)

omit [DecidableEq O] in
theorem absent (t : Table O E W) (o : O) (e : E) (h : t o = none) :
    lookup t o e = none := by simp [lookup, h]

/-- Any sequence of valid fresh completions and read-only retries preserves
    every prior binding and the validity of all future hits. -/
inductive Steps (valid : O → E → W → Prop) : Table O E W → Table O E W → Prop where
  | refl (t) : Steps valid t t
  | complete {s t o e w} : Steps valid s t → t o = none → valid o e w →
      Steps valid s (publish t o e w)
  | retry {s t o e w} : Steps valid s t → lookup t o e = some w → Steps valid s t

variable {valid : O → E → W → Prop} {s t : Table O E W}

theorem stable (steps : Steps valid s t) (ok : Sound valid s) :
    Sound valid t ∧ ∀ o e w, lookup s o e = some w → lookup t o e = some w := by
  induction steps with
  | refl => exact ⟨ok, fun _ _ _ h => h⟩
  | retry _ _ ih => exact ih
  | @complete t o e w _ fresh checked ih =>
    obtain ⟨sound, preserved⟩ := ih
    constructor
    · intro x a b h
      by_cases hx : x = o
      · subst x
        simp [publish] at h
        obtain ⟨rfl, rfl⟩ := h
        exact checked
      · exact sound x a b (by simpa [publish, hx] using h)
    · intro x a b h
      have prior := (hit t x a b).mp (preserved x a b h)
      have hx : x ≠ o := by rintro rfl; simp [fresh] at prior
      apply (hit _ _ _ _).mpr
      simpa [publish, hx] using prior

theorem authorized (steps : Steps valid s t) (ok : Sound valid s)
    (o : O) (e : E) (w : W) (h : lookup t o e = some w) : valid o e w :=
  (stable steps ok).1 o e w ((hit t o e w).mp h)

#print axioms hit
#print axioms unique
#print axioms absent
#print axioms stable
#print axioms authorized
end ReplaySafety.Closure.LocalReuse
