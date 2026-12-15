import OpenCount

namespace Countermodels
open RankedRules OpenCount

-- The extra sixteen atoms can be used for the four-bit integer carrier.
def files (x : Fin 32) := x.val < 16
def link (x y : Fin 32) := files x ∧ files y

theorem linksZero (x : Fin 32) (f : files x) : CountEq (link x) 0 := by
  refine ⟨[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15], by decide, ?_, rfl⟩
  intro y
  unfold files at f
  simp only [link, files, List.mem_cons, List.not_mem_nil, or_false]
  omega

def works (x : Fin 35) := x.val < 19
def first (x : Fin 35) := x = 0
def lastNode (x : Fin 35) := x = 18
def middle (x : Fin 35) := 0 < x.val ∧ x.val < 18
def next (x y : Fin 35) := first x ∧ middle y ∨ middle x ∧ lastNode y

theorem branches : CountEq middle 1 := by
  refine ⟨[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17], by decide, ?_, rfl⟩
  intro y
  simp only [middle,List.mem_cons,List.not_mem_nil,or_false]
  omega

theorem upward {x y : Fin 35} (p : Walk next x y) : x.val < y.val := by
  induction p with
  | edge e =>
    unfold next first middle lastNode at e
    omega
  | concat _ _ i j => exact Nat.lt_trans i j

theorem fan (x : Fin 35) (hx : works x) :
    ((first x ∧ ¬ lastNode x ∧ (¬ ∃ y, next y x) ∧ CountEq (fun y => next y x) 0 ∧ CountEq (next x) 1) ∨
     (lastNode x ∧ ¬ first x ∧ (¬ ∃ y, next x y) ∧ CountEq (next x) 0 ∧ CountEq (fun y => next y x) 1) ∨
     (¬ lastNode x ∧ ¬ first x ∧ CountEq (next x) 1 ∧ CountEq (fun y => next y x) 1)) ∧
    ¬ Walk next x x := by
  refine ⟨?_,fun p => (Nat.lt_irrefl _ (upward p))⟩
  by_cases h : first x
  · have eq : next x = middle := by
      funext y
      apply propext
      unfold next first middle lastNode at *
      omega
    have ne : ¬ ∃ y, next y x := by
      rintro ⟨y,e⟩
      unfold next middle lastNode first at *
      omega
    exact .inl ⟨h,by unfold lastNode first at *; omega,ne,
      ⟨[],by simp,fun y => by simp; exact fun e => ne ⟨y,e⟩,rfl⟩,eq.symm ▸ branches⟩
  by_cases e : lastNode x
  · have eq : (fun y => next y x) = middle := by
      funext y
      apply propext
      unfold next first middle lastNode at *
      omega
    have ne : ¬ ∃ y, next x y := by
      rintro ⟨y,f⟩
      unfold next middle lastNode first at *
      omega
    exact .inr (.inl ⟨e,h,ne,
      ⟨[],by simp,fun y => by simp; exact fun f => ne ⟨y,f⟩,rfl⟩,eq.symm ▸ branches⟩)
  have m : middle x := by unfold middle first lastNode works at *; omega
  exact .inr (.inr ⟨e,h, one _ ⟨18,.inr ⟨m,rfl⟩,by unfold next lastNode; grind⟩,
    one _ ⟨0,.inl ⟨rfl,m⟩,by simp only [next,first]; grind⟩⟩)

theorem notOne :
    ¬ (∀ x, works x ∧ ¬ lastNode x → ∃ y, next x y ∧ ∀ z, next x z → z = y) := by
  intro h
  obtain ⟨y,_,u⟩ := h 0 (by unfold works lastNode; omega)
  have a := u 1 (by unfold next first middle lastNode; omega)
  have b := u 2 (by unfold next first middle lastNode; omega)
  omega

theorem dom : ∀ x y, next x y → works x := by
  unfold next first middle lastNode works
  intros
  omega

theorem ran : ∀ x y, next x y → works y := by
  unfold next first middle lastNode works
  intros
  omega

end Countermodels
