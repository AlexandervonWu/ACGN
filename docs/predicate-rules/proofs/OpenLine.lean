import OpenGraph

namespace OpenLine
open RankedRules FiniteWalks OpenGraph

variable {U : Type} (A S E : U → Prop) (R : U → U → Prop)

theorem singleton (S : U → Prop) (unique : ∀ x y, S x → S y → x = y) (x : U) :
    (∀ y, y = x ↔ S y) ↔ S x := by
  exact ⟨fun h => (h x).mp rfl, fun h y => ⟨fun e => e.symm ▸ h, fun a => unique y x a h⟩⟩

theorem sink (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (ran : ∀ x y, R x y → A y)
    (dag : ∀ x, A x → ¬ Walk R x x)
    (out : ∀ x, A x → ¬ E x → ∃ y, R x y) :
    ∀ x, A x → ∃ e, E e ∧ (e = x ∨ Walk R x e) ∧ ∀ y, ¬ R e y := by
  intro x ax
  obtain ⟨xs,all⟩ := finite
  let P := fun y => A y ∧ (y = x ∨ Walk R x y)
  obtain ⟨b,_,hb,last⟩ := maximumOnList P R (fun y h => dag y h.1) xs ⟨x,all x,ax,.inl rfl⟩
  have none : ∀ y, ¬ R b y := by
    intro y byEdge
    have path : Walk R x y := by
      rcases hb.2 with eq | p
      · exact eq ▸ Walk.edge byEdge
      exact .concat p (.edge byEdge)
    exact last y (all y) ⟨ran _ _ byEdge,.inr path⟩ (.edge byEdge)
  refine ⟨b,?_,hb.2,none⟩
  exact Classical.byContradiction fun n => (out b hb.1 n).elim fun y e => none y e

theorem stop (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (ran : ∀ x y, R x y → A y) (inE : ∀ x, E x → A x)
    (unique : ∀ x y, E x → E y → x = y)
    (dag : ∀ x, A x → ¬ Walk R x x)
    (out : ∀ x, A x → ¬ E x → ∃ y, R x y) :
    ¬ ∃ y x, E x ∧ R x y := by
  rintro ⟨y,x,ex,edge⟩
  obtain ⟨e,he,_,none⟩ := sink A E R finite ran dag out x (inE _ ex)
  exact none y ((unique x e ex he) ▸ edge)

theorem fromInjective (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (ran : ∀ x y, R x y → A y) (start : ∃ x, S x) (startIn : ∀ x, S x → A x)
    (unique : ∀ x y, E x → E y → x = y)
    (dag : ∀ x, A x → ¬ Walk R x x)
    (out : ∀ x, A x → ¬ E x → ∃ y, R x y)
    (inj : ∀ x y z, R x z → R y z → x = y) (first : ∀ x y, S y → ¬ R x y) :
    ∀ x, A x → ∃ s, S s ∧ (s = x ∨ Walk R s x) := by
  obtain ⟨s,hs⟩ := start
  have cv := sink A E R finite ran dag out
  obtain ⟨e,he,se,_⟩ := cv s (startIn _ hs)
  have starts : ∀ x, ¬ Walk R x s := fun _ p =>
    (endpoints _ p).2.elim fun y f => first _ _ hs f
  intro x ax
  refine ⟨s,hs,?_⟩
  obtain ⟨y,hy,xy,_⟩ := cv x ax
  have eq := unique _ _ hy he
  subst y
  rcases xy with rfl | xe
  · exact se.imp_left Eq.symm
  rcases se with rfl | p
  · exact False.elim (starts _ xe)
  have cmp := comparable (R := fun x y => R y x) (fun _ _ _ h k => inj _ _ _ h k)
    ((ResidualLemmas.reverseWalk R _ _).mpr p) ((ResidualLemmas.reverseWalk R _ _).mpr xe)
  rcases cmp with eq | q | q
  · exact .inl eq
  · exact False.elim (starts _ ((ResidualLemmas.reverseWalk R _ _).mp q))
  · exact .inr ((ResidualLemmas.reverseWalk R _ _).mp q)

theorem terminalWalk (R : U → U → Prop) (x : U) :
    (∃ y, Walk R x y) ↔ (∃ y, R x y) :=
  ⟨fun ⟨_,p⟩ => (endpoints _ p).1, fun ⟨y,h⟩ => ⟨y,.edge h⟩⟩

end OpenLine
