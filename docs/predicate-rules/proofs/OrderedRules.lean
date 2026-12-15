import FiniteWalks

namespace OrderedRules
open RankedRules FiniteWalks

variable {U : Type}

/-- The relevant fragment of a finite total order on A with successor R. -/
def Line (A : U → Prop) (R : U → U → Prop) : Prop :=
  (∃ xs : List U, ∀ x, x ∈ xs) ∧
  (∀ x y z, R x y → R x z → y = z) ∧
  (∀ x, A x → ¬ Walk R x x) ∧
  ∃ s, A s ∧ ∀ x, A x → s = x ∨ Walk R s x

theorem comparisons (A : U → Prop) (R : U → U → Prop) (line : Line A R) :
    (∀ x y, A x → A y → x = y ∨ Walk R x y ∨ Walk R y x) ∧
    (∀ x, A x → ¬ Walk R x x) ∧
    (∀ x y, A x → A y → Walk R x y → ¬ Walk R y x) := by
  obtain ⟨_,fn,dag,s,_,cv⟩ := line
  refine ⟨?_,dag,fun x _ ax _ p q => dag x ax (.concat p q)⟩
  intro x y ax ay
  rcases cv x ax with rfl | p
  · exact (cv y ay).imp_right (fun h => .inl h)
  rcases cv y ay with rfl | q
  · exact .inr (.inr p)
  exact comparable fn p q

theorem last (A : U → Prop) (R : U → U → Prop) (line : Line A R)
    (ran : ∀ x y, R x y → A y) :
    ∃ e, A e ∧ (¬ ∃ y, R e y ∧ A y) ∧
      (∀ x, A x → (¬ ∃ y, R x y ∧ A y) → x = e) ∧
      (∀ x, (A x ∧ ¬ ∃ y, A y ∧ Walk R x y) ↔ (A x ∧ ¬ ∃ y, R x y ∧ A y)) := by
  have cmp := (comparisons A R line).1
  obtain ⟨⟨xs,all⟩,_,dag,s,hs,_⟩ := line
  obtain ⟨e,_,ae,h⟩ := maximumOnList A R dag xs ⟨s,all s,hs⟩
  have edge : ∀ x y, Walk R x y → ∃ z, R x z ∧ A z := by
    intro x y path
    obtain ⟨z,f,_⟩ := head path
    exact ⟨z,f,ran _ _ f⟩
  refine ⟨e,ae,?_,?_,?_⟩
  · rintro ⟨y,ey,ay⟩
    exact h y (all y) ay (.edge ey)
  · intro x ax n
    rcases cmp _ _ ax ae with eq | p | q
    · exact eq
    · exact False.elim (n (edge _ _ p))
    · exact False.elim (h x (all x) ax q)
  · intro x
    constructor
    · rintro ⟨ax,n⟩
      exact ⟨ax,fun ⟨y,r,ay⟩ => n ⟨y,ay,.edge r⟩⟩
    · rintro ⟨ax,n⟩
      exact ⟨ax,fun ⟨y,_,p⟩ => n (edge _ _ p)⟩

theorem monotone (A : U → Prop) (F P R : U → U → Prop)
    (dom : ∀ x y, F x y → A x) (total : ∀ x, A x → ∃ y, P x y)
    (step : ∀ x y a b, F x y → P x a → P y b → a = b ∨ Walk R b a) :
    ∀ x y a b, Walk F x y → P x a → P y b → a = b ∨ Walk R b a := by
  intro x y a b path
  induction path generalizing a b with
  | edge f => exact step _ _ _ _ f
  | @concat x y z _ q ih1 ih2 =>
    intro xa zb
    obtain ⟨_,f,_⟩ := head q
    obtain ⟨c,yc⟩ := total y (dom _ _ f)
    rcases ih1 _ _ xa yc with rfl | first
    · exact ih2 _ _ yc zb
    rcases ih2 _ _ yc zb with rfl | second
    · exact .inr first
    exact .inr (.concat second first)

end OrderedRules
