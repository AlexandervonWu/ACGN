import Std

/-! Lifting bounded replay to pointwise comparisons over assignments.
    An assignment may be an arbitrary telescope of atoms and relations.
    The admissibility predicate records every dependent domain constraint. -/
namespace ReplaySafety.RelationReplay

variable {α β : Type}

theorem skolem (P : α → β → Prop) :
    (∀ a, ∃ b, P a b) ↔ ∃ f : α → β, ∀ a, P a (f a) := by
  constructor
  · intro h
    exact ⟨fun a => Classical.choose (h a), fun a => Classical.choose_spec (h a)⟩
  · rintro ⟨f, hf⟩ a
    exact ⟨f a, hf a⟩

theorem dependentSkolem (D : α → Prop) (P : α → β → Prop) :
    (∀ a, D a → ∃ b, P a b) ↔
      ∃ f : Subtype D → β, ∀ a : Subtype D, P a.val (f a) := by
  rw [← skolem (fun a : Subtype D => fun b => P a.val b)]
  exact ⟨fun h a => h a.val a.property, fun h a ha => h ⟨a,ha⟩⟩

theorem pointwise (Q : (α → Prop) → Prop) (p q : α → Prop)
    (absent : ¬ ∃ a, ¬ (p a ↔ q a)) : Q p ↔ Q q := by
  classical
  have h : p = q := funext fun a => propext (Classical.byContradiction fun hn => absent ⟨a,hn⟩)
  rw [h]

/-- No overlap or nonemptiness hypothesis is needed. -/
theorem liftSome (A B p q : α → Prop) (left right : Prop)
    (absent : ¬ ∃ a, ¬ ((A a ∧ left ∧ p a) ↔ (B a ∧ right ∧ q a))) :
    (left ∧ ∃ a, A a ∧ p a) ↔ (right ∧ ∃ a, B a ∧ q a) := by
  have h := pointwise (fun r => ∃ x, r x) _ _ absent
  constructor
  · rintro ⟨l,a,ha,hp⟩
    obtain ⟨v,hv,r,hq⟩ := h.mp ⟨a,ha,l,hp⟩
    exact ⟨r,v,hv,hq⟩
  · rintro ⟨r,a,ha,hq⟩
    obtain ⟨v,hv,l,hp⟩ := h.mpr ⟨a,ha,r,hq⟩
    exact ⟨l,v,hv,hp⟩

theorem liftAll (A B p q : α → Prop)
    (absent : ¬ ∃ a, ¬ ((A a → p a) ↔ (B a → q a))) :
    (∀ a, A a → p a) ↔ (∀ a, B a → q a) :=
  pointwise (fun r => ∀ x, r x) _ _ absent

theorem noConverse :
    ((∃ b : Bool, b = true) ↔ (∃ b : Bool, b = false)) ∧
    (∃ b : Bool, ¬ (b = true ↔ b = false)) := by
  exact ⟨⟨fun _ => ⟨false,rfl⟩,fun _ => ⟨true,rfl⟩⟩,true,by simp⟩

theorem unused (allowed : α → Prop) (p : Prop) (h : ∃ a, allowed a) :
    ((∀ a, allowed a → p) ↔ p) ∧ ((∃ a, allowed a ∧ p) ↔ p) := by
  obtain ⟨a,ha⟩ := h
  exact ⟨⟨fun f => f a ha,fun hp _ _ => hp⟩,
    ⟨fun ⟨_,_,hp⟩ => hp,fun hp => ⟨a,ha,hp⟩⟩⟩

abbrev Rel (α : Type) := α → Prop
def sub (a b : Rel α) : Prop := ∀ x, a x → b x

theorem subsetBounds (a b : Rel α) :
    ((∀ s, sub s a → sub s b) ↔ sub a b) ∧
    ¬ (∀ s, sub s a → ¬ sub s b) ∧
    (∀ s, sub s a → sub s s) := by
  have empty (t : Rel α) : sub (fun _ => False) t := fun _ h => h.elim
  exact ⟨⟨fun h => h a (fun _ h => h),fun h _ ha x hx => h x (ha x hx)⟩,
    fun h => h _ (empty a) (empty b),fun _ _ _ h => h⟩

/-- Enumerating values through a covering family preserves both quantifiers.
    Different indices may encode the same value. Counting is deliberately excluded. -/
theorem cover (A P : α → Prop) (decode : β → α)
    (covers : ∀ x, A x → ∃ i, decode i = x) :
    ((∀ x, A x → P x) ↔ (∀ i, A (decode i) → P (decode i))) ∧
    ((∃ x, A x ∧ P x) ↔ (∃ i, A (decode i) ∧ P (decode i))) := by
  constructor
  · constructor
    · exact fun h i => h (decode i)
    · intro h x hx
      obtain ⟨i,rfl⟩ := covers x hx
      exact h i hx
  · constructor
    · rintro ⟨x,hx,hp⟩
      obtain ⟨i,rfl⟩ := covers x hx
      exact ⟨i,hx,hp⟩
    · exact fun ⟨i,hx,hp⟩ => ⟨decode i,hx,hp⟩

end ReplaySafety.RelationReplay

namespace ReplaySafety.RelationReplay

variable {α β γ : Type}

def join (r : α → β → Prop) (s : β → γ → Prop) (x : α) (z : γ) : Prop :=
  ∃ y, r x y ∧ s y z

def empty (r : Rel α) := ∀ a, ¬ r a

theorem join_empty (r : α → β → Prop) (s : β → γ → Prop)
    (h : (∀ x y, ¬ r x y) ∨ (∀ y z, ¬ s y z)) : ∀ x z, ¬ join r s x z := by
  rintro x z ⟨y,hxy,hyz⟩
  exact h.elim (fun a => a x y hxy) (fun b => b y z hyz)

theorem intersection_empty (r s : Rel α) (h : empty r ∨ empty s) :
    empty (fun x => r x ∧ s x) := by
  rintro x ⟨hr,hs⟩
  exact h.elim (fun a => a x hr) (fun b => b x hs)

theorem emptyWitness (domain : Rel α) (P : Rel α → Prop)
    (witness : P (fun _ => False)) :
    ∃ r, sub r domain ∧ P r :=
  ⟨fun _ => False, fun _ h => h.elim, witness⟩

theorem noSubset (domain bound : Rel α) :
    ¬ (¬ ∃ r, sub r domain ∧ sub r bound) :=
  fun h => h (emptyWitness domain (fun r => sub r bound) (fun _ e => e.elim))

theorem productAll [Nonempty α] [Nonempty β] (P : α → Prop) (Q : β → Prop) :
    ((∀ a, P a) ∧ (∀ b, Q b)) ↔ ∀ a b, P a ∧ Q b := by
  obtain ⟨a⟩ := ‹Nonempty α›
  obtain ⟨b⟩ := ‹Nonempty β›
  exact ⟨fun ⟨f,g⟩ x y => ⟨f x, g y⟩, fun h => ⟨fun x => (h x b).1, fun y => (h a y).2⟩⟩

theorem inContext {δ : Type} (P Q : α → Prop) (C : (α → Prop) → δ)
    (h : ∀ a, P a ↔ Q a) : C P = C Q :=
  congrArg C (funext fun a => propext (h a))

end ReplaySafety.RelationReplay
