/-!
Retained local declarations and evidence for generated variable reads.

The space of admissible valuations can depend on the instance, time and
earlier declarations. A slot can hold any relation. The hypotheses concern
the actual local domain, not a primitive overapproximation of that domain.
The semantics of a quantifier are an arbitrary observation of its body on
admissible valuations. This covers partial values and counting by witnesses.
-/
namespace ReplaySafety.Closure.Bindings

variable {Val Atom Slot Result : Type}

/-- The assignment satisfies each selected local declaration. The entire
    relation at a slot must lie in its own possibly dependent domain. -/
def Respects (admit : Val → Prop) (selected : Slot → Prop)
    (value domain : Val → Slot → Atom → Prop) : Prop :=
  ∀ v, admit v → ∀ s, selected s → ∀ t, value v s t → domain v s t

def guard (selected : Slot → Prop) (value domain : Val → Slot → Atom → Prop)
    (v : Val) : Prop :=
  ∀ s, selected s → ∀ t, value v s t → domain v s t

/-- Extra conditions may be conjoined with the body or used as an
    antecedent. They see exactly the local domain and the same valuation.
    An implication or conjunction with true preserves partiality too. -/
theorem retained {admit : Val → Prop} {selected : Slot → Prop}
    {value domain : Val → Slot → Atom → Prop}
    (valid : Respects admit selected value domain)
    {Body : Type} (body : Val → Body) (combine : Prop → Body → Body)
    (neutral : ∀ b, combine True b = b)
    (observe : ({v // admit v} → Body) → Result) :
    observe (fun v => combine (guard selected value domain v.val) (body v.val)) =
      observe (fun v => body v.val) := by
  apply congrArg observe
  funext v
  have h : guard selected value domain v.val := valid _ v.property
  rw [show guard selected value domain v.val = True from propext (iff_true_intro h)]
  exact neutral _

/-- The condition is not redundant when a declaration is replaced by
    a larger carrier. A valuation outside the domain distinguishes them. -/
theorem weakened {selected : Slot → Prop} {value domain : Val → Slot → Atom → Prop}
    {v : Val} {s : Slot} {t : Atom}
    (chosen : selected s) (held : value v s t) (outside : ¬domain v s t) :
    ¬ guard selected value domain v := fun h => outside (h s chosen t held)

/-- Later lifting must explicitly reintroduce the local restriction,
    even if the guarded body was already simplified at an earlier pass. -/
theorem lifted {admit carrier : Val → Prop} {selected : Slot → Prop}
    {value domain : Val → Slot → Atom → Prop}
    (exactDomain : ∀ v, admit v ↔ carrier v ∧ guard selected value domain v)
    (body : Val → Prop) :
    (∀ v, admit v → body v) ↔
      (∀ v, carrier v → guard selected value domain v → body v) := by
  simp only [exactDomain, and_imp]

/-- Deleting an unused binder still requires a witness to its domain.
    This also covers a dependent domain at a fixed outer valuation. -/
theorem project (admit : Val → Prop) (body : Prop) :
    (∃ v, admit v ∧ body) ↔ (∃ v, admit v) ∧ body :=
  ⟨fun ⟨v, h, b⟩ => ⟨⟨v, h⟩, b⟩, fun ⟨⟨v, h⟩, b⟩ => ⟨v, h, b⟩⟩

/-- A clone can freshen slots allocated by a binder in the domain.
    Excluding calls beneath those binders ensures every call observes
    only unchanged ambient support. The payload may be arbitrary. -/
theorem cloneSupport {Call Payload : Type}
    (nested : Call → Prop) (reads : Call → Slot → Prop)
    (localSlot : Slot → Prop)
    (scope : ∀ c s, reads c s → localSlot s → nested c)
    (safe : ∀ c, ¬nested c)
    (before after : Slot → Payload)
    (ambient : ∀ s, ¬localSlot s → before s = after s)
    (observe : Call → (Slot → Payload) → Result)
    (depends : ∀ c a b, (∀ s, reads c s → a s = b s) → observe c a = observe c b) :
    ∀ c, observe c before = observe c after := by
  intro c
  apply depends
  intro s h
  exact ambient s (fun hs => safe c (scope c s h hs))

/-- Redundant guards cannot add formula quantifiers to the residual,
    regardless of the size of the group. -/
structure Domain where
  slots : Nat
  residual : Nat
  nestedCall : Bool

def guardCost (d : Domain) : Nat :=
  if d.residual = 0 ∧ d.nestedCall = false then d.slots * d.residual else 0

theorem noExtraResidual (d : Domain) : guardCost d = 0 := by
  unfold guardCost
  split
  · rename_i h
    simp [h.1]
  · rfl

theorem residual (decls : List Domain) (body : Nat) :
    decls.foldr (fun d acc => d.residual + guardCost d + acc) body =
    decls.foldr (fun d acc => d.residual + acc) body := by
  simp [noExtraResidual]

/-- No new pass is granted to accommodate a clone. A genuine reduction
    in the declaration or body still consumes the original strict budget. -/
theorem strictResidual (decls : List Domain) (body prior : Nat)
    (progress : decls.foldr (fun d acc => d.residual + acc) body < prior) :
    decls.foldr (fun d acc => d.residual + guardCost d + acc) body < prior := by
  rw [residual]
  exact progress

/-- Evidence is an opaque exact payload, including parser session and
    ancestry. Display types cannot mint evidence. The new read has its own
    occurrence identity and inherits the authorized slot and payload. -/
structure Read (Occurrence Key Evidence : Type) where
  occurrence : Occurrence
  key : Key
  evidence : Evidence

variable {Occurrence Key Evidence : Type}

def emit (fresh : Occurrence) (authorized : Key → Evidence → Prop)
    [∀ k e, Decidable (authorized k e)] (decl : Read Occurrence Key Evidence)
    (fallback : Evidence) : Read Occurrence Key Evidence :=
  ⟨fresh, decl.key, if authorized decl.key decl.evidence then decl.evidence else fallback⟩

theorem inheritExact {fresh : Occurrence} {decl : Read Occurrence Key Evidence}
    (different : fresh ≠ decl.occurrence)
    (authorized : Key → Evidence → Prop) [∀ k e, Decidable (authorized k e)]
    (allowed : authorized decl.key decl.evidence) (fallback : Evidence)
    (interpret : Key → Evidence → Result) :
    let read := emit fresh authorized decl fallback
    read.occurrence ≠ decl.occurrence ∧ read.key = decl.key ∧
    read.evidence = decl.evidence ∧
    interpret read.key read.evidence = interpret decl.key decl.evidence := by
  simp [emit, allowed, different]

theorem noTransfer {fresh : Occurrence} {decl : Read Occurrence Key Evidence}
    (authorized : Key → Evidence → Prop) [∀ k e, Decidable (authorized k e)]
    (refused : ¬ authorized decl.key decl.evidence) (fallback : Evidence) :
    (emit fresh authorized decl fallback).evidence = fallback := by
  simp [emit, refused]

#print axioms retained
#print axioms weakened
#print axioms lifted
#print axioms project
#print axioms cloneSupport
#print axioms noExtraResidual
#print axioms residual
#print axioms strictResidual
#print axioms inheritExact
#print axioms noTransfer
end ReplaySafety.Closure.Bindings
