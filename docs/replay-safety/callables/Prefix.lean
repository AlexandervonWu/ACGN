/- Independent universal conjuncts may cross an existential conjunction
   if each existential environment supplies inhabitants of all ranges.
   Types can be empty. An environment may be a tuple of any arity. -/
namespace ReplaySafety.WitnessedPrefix
variable {E U V : Type}

theorem transport (u : E → U) (v : E → V)
    (m : E → Prop) (p : U → Prop) (q : V → Prop) :
    ((∃ e, m e) ∧ (∀ a, p a) ∧ (∀ b, q b)) ↔
    (∃ e, ∀ a b, m e ∧ p a ∧ q b) := by
  constructor
  · rintro ⟨⟨e,h⟩,hp,hq⟩
    exact ⟨e, fun a b => ⟨h,hp a,hq b⟩⟩
  · rintro ⟨e,h⟩
    exact ⟨⟨e,(h (u e) (v e)).1⟩,fun a => (h a (v e)).2.1,fun b => (h (u e) b).2.2⟩

/- Allow arbitrary different positive and negative evaluations of opaque
   atoms, for example when a nested operation can overflow. -/
theorem transportDual (u : E → U) (v : E → V)
    (m : E → Prop) (p : U → Prop) (q : V → Prop) :
    ((∀ e, m e) ∨ (∃ a, p a) ∨ (∃ b, q b)) ↔
    (∀ e, ∃ a b, m e ∨ p a ∨ q b) := by
  classical
  constructor
  · rintro (h | ⟨a,h⟩ | ⟨b,h⟩) e
    · exact ⟨u e, v e, Or.inl (h e)⟩
    · exact ⟨a, v e, Or.inr (Or.inl h)⟩
    · exact ⟨u e, b, Or.inr (Or.inr h)⟩
  · intro h
    by_cases ha : ∃ a, p a
    · exact Or.inr (Or.inl ha)
    by_cases hb : ∃ b, q b
    · exact Or.inr (Or.inr hb)
    left
    intro e
    obtain ⟨a,b,z | z | z⟩ := h e
    · exact z
    · exact (ha ⟨a,z⟩).elim
    · exact (hb ⟨b,z⟩).elim

theorem reindex {W : Type} (f : E → W) (g : W → E)
    (inv : ∀ w, f (g w) = w) (p : W → Prop) :
    ((∃ x, p (f x)) ↔ ∃ w, p w) ∧ ((∀ x, p (f x)) ↔ ∀ w, p w) := by
  constructor
  · constructor
    · rintro ⟨x,h⟩; exact ⟨f x,h⟩
    · rintro ⟨w,h⟩; exact ⟨g w, by rw [inv]; exact h⟩
  · exact ⟨fun h w => inv w ▸ h (g w), fun h x => h (f x)⟩

theorem reorder {Atom : Type} (s t : List Atom) (eval : Atom → Prop)
    (same : ∀ a, a ∈ s ↔ a ∈ t) :
    ((∀ a ∈ s, eval a) ↔ ∀ a ∈ t, eval a) ∧
    ((∃ a ∈ s, eval a) ↔ ∃ a ∈ t, eval a) := by
  simp only [same, iff_self, and_self]

theorem substitute {A R : Type} (value : E → A) (body : E → A → R) :
    (fun e => let x := value e; body e x) = (fun e => body e (value e)) := rfl

#print axioms transport
#print axioms transportDual
#print axioms reindex
#print axioms reorder
#print axioms substitute
end ReplaySafety.WitnessedPrefix
