import OpenTime

namespace OpenSets
open RankedRules OpenGraph FiniteWalks

variable {U : Type}

def shared (P : U → Prop) (I : U → U → Prop) (x y : U) :=
  ∃ i, (P x ∧ I x i) ∧ (P y ∧ I y i)

def nextIn (P : U → Prop) (I : U → U → Prop) (x y : U) :=
  (∃ i, I x i ∧ I y i) ∧ P y

variable {P : U → Prop} {I : U → U → Prop} {x y z : U}

theorem backwards (h : Walk (shared P I) x y) : Walk (shared P I) y x := by
  induction h with
  | edge e =>
    obtain ⟨i,hx,hy⟩ := e
    exact .edge ⟨i,hy,hx⟩
  | concat _ _ f g => exact .concat g f

theorem restrict (px : P x) (h : Walk (nextIn P I) x y) : Walk (shared P I) x y := by
  induction h with
  | edge e =>
    obtain ⟨⟨i,hx,hy⟩,py⟩ := e
    exact .edge ⟨i,⟨px,hx⟩,py,hy⟩
  | concat f _ a b =>
    obtain ⟨_,e⟩ := (endpoints _ f).2
    exact .concat (a px) (b e.2)

theorem forget (h : Walk (shared P I) x y) : Walk (nextIn P I) x y :=
  includeWalk (fun _ _ ⟨i,hx,hy⟩ => ⟨⟨i,hx.2,hy.2⟩,hy.1⟩) h

theorem visible (A : U → Prop) (P I V : U → U → Prop) :
    (∀ u, A u → ∀ w, P u w → ∀ x, Walk (nextIn (P u) I) w x ∧ V u x →
      ∀ y, Walk (nextIn (P u) I) w y ∧ V u y → y = x) ↔
    (∀ u x y, (A u ∧ V u x ∧ V u y ∧ x ≠ y) → ¬ Walk (shared (P u) I) y x) := by
  constructor
  · rintro h u x y ⟨au,vx,vy,n⟩ p
    obtain ⟨_,⟨_,hx,_⟩,_⟩ := head p
    exact n (h u au y hx.1 y ⟨forget (.concat p (backwards p)),vy⟩ x ⟨forget p,vx⟩)
  · rintro h u au w pw x ⟨p,vx⟩ y ⟨q,vy⟩
    apply Classical.byContradiction
    exact fun n => h u y x ⟨au,vy,vx,n⟩ (.concat (backwards (restrict pw p)) (restrict pw q))

theorem common (A : U → Prop) (V P I : U → U → Prop) :
    (∀ u, A u → ∀ x y, (V u x ∧ ∃ z, Walk (shared (P u) I) x z ∧
      (V u y ∧ Walk (shared (P u) I) y z)) → x = y) ↔
    (∀ u x y, (A u ∧ V u x ∧ V u y ∧ x ≠ y) → ¬ Walk (shared (P u) I) y x) := by
  constructor
  · rintro h u x y ⟨au,vx,vy,n⟩ p
    exact n (h u au x y ⟨vx,x,.concat (backwards p) p,vy,p⟩)
  · rintro h u au x y ⟨vx,z,p,vy,q⟩
    exact Classical.byContradiction (fun n => h u x y ⟨au,vx,vy,n⟩ (.concat q (backwards p)))

end OpenSets
