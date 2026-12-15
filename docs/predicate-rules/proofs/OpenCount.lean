import OpenSets

namespace OpenCount
open RankedRules FiniteWalks OpenGraph OpenLine

variable {U : Type}

/-- All uses of CountEq compare a four-bit residue to 0 or 1. -/
def CountEq (P : U → Prop) (k : Nat) : Prop :=
  ∃ xs : List U, xs.Nodup ∧ (∀ x, x ∈ xs ↔ P x) ∧ xs.length % 16 = k

/-- Signed four-bit residues 8 through 15 represent negative numbers. -/
def BelowTwo (P : U → Prop) : Prop :=
  ∃ xs : List U, xs.Nodup ∧ (∀ x, x ∈ xs ↔ P x) ∧
    (xs.length % 16 < 2 ∨ 8 ≤ xs.length % 16)

theorem atomNotZero (u : U) : ¬ CountEq (fun x => x = u) 0 := by
  rintro ⟨xs,nd,mem,len⟩
  cases xs with
  | nil => simpa using (mem u).mpr rfl
  | cons x xs =>
    have hx : x = u := (mem x).mp (by simp)
    cases xs with
    | nil => simp at len
    | cons y ys =>
      have hy : y = u := (mem y).mp (by simp)
      exact (List.nodup_cons.mp nd).1 (by simp [hx,hy])

theorem one (P : U → Prop) (h : ∃ x, P x ∧ ∀ y, P y → y = x) : CountEq P 1 := by
  obtain ⟨x,hx,unique⟩ := h
  exact ⟨[x],by simp,fun y => by simp; exact ⟨fun eq => eq.symm ▸ hx,unique y⟩,rfl⟩

theorem positive (P : U → Prop) (h : CountEq P 1) : ∃ x, P x := by
  obtain ⟨xs,_,mem,len⟩ := h
  cases xs with
  | nil => simp at len
  | cons x xs => exact ⟨x,(mem x).mp (by simp)⟩

theorem small (P : U → Prop) (fn : ∀ x y, P x → P y → x = y) : BelowTwo P := by
  by_cases any : ∃ x, P x
  · obtain ⟨x,hx⟩ := any
    obtain ⟨xs,nd,mem,len⟩ := one P ⟨x,hx,fun y h => fn y x h hx⟩
    exact ⟨xs,nd,mem,.inl (by omega)⟩
  exact ⟨[],by simp,fun x => by simpa using show ¬ P x from fun h => any ⟨x,h⟩,.inl (by simp)⟩

/-- If all internal vertices have a predecessor with a singleton row,
the singleton edges already cover every nonterminal vertex. -/
theorem forced (A S E : U → Prop) (R : U → U → Prop)
    (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (dom : ∀ x y, R x y → A x) (ran : ∀ x y, R x y → A y)
    (unS : ∀ x y, S x → S y → x = y)
    (endIn : ∀ x, E x → A x) (unE : ∀ x y, E x → E y → x = y)
    (dag : ∀ x, A x → ¬ Walk R x x)
    (out : ∀ x, A x → ¬ E x → ∃ y, R x y)
    (incoming : ∀ x, A x → ¬ E x → ¬ S x → ∃ y, ∀ z, R y z ↔ z = x) :
    ∀ x y z, R x y → R x z → y = z := by
  let D := fun x => A x ∧ ¬ E x
  let F := fun x y => (∀ z, R x z ↔ z = y) ∧ ¬ E y
  have terminal := stop A E R finite ran endIn unE dag out
  have sub : ∀ x y, F x y → R x y := fun _ _ h => (h.1 _).mpr rfl
  have single : ∀ x y z, F x y → F x z → y = z :=
    fun _ _ _ f g => (g.1 _).mp (sub _ _ f)
  have cv : ∀ x, D x → ∃ s, S s ∧ (s = x ∨ Walk F s x) := by
    apply coverage D S F finite
    · intro x y h
      have e := sub _ _ h
      exact ⟨dom _ _ e,fun ex => terminal ⟨_,_,ex,e⟩⟩
    · exact fun x d h => dag x d.1 (includeWalk sub h)
    · intro x d n
      obtain ⟨y,f⟩ := incoming _ d.1 d.2 n
      exact ⟨y,f,d.2⟩
  have toInternal : ∀ x y z, R x y → ¬ E y → R x z → z = y := by
    intro x y z xy ny xz
    obtain ⟨s,hs,a⟩ := cv x ⟨dom _ _ xy,fun ex => terminal ⟨_,_,ex,xy⟩⟩
    obtain ⟨t,ht,b⟩ := cv y ⟨ran _ _ xy,ny⟩
    have eq := unS _ _ ht hs
    subst t
    have cmp : x = y ∨ Walk F x y ∨ Walk F y x := by
      rcases a with rfl | p
      · exact b.imp_right Or.inl
      rcases b with rfl | q
      · exact .inr (.inr p)
      exact comparable single p q
    rcases cmp with rfl | p | q
    · exact False.elim (dag _ (dom _ _ xy) (.edge xy))
    · obtain ⟨v,f,_⟩ := head p
      exact ((f.1 _).mp xz).trans ((f.1 _).mp xy).symm
    exact False.elim (dag _ (dom _ _ xy) (.concat (.edge xy) (includeWalk sub q)))
  intro x y z xy xz
  by_cases ey : E y
  · by_cases ez : E z
    · exact unE _ _ ey ez
    exact toInternal x z y xz ez xy
  exact (toInternal _ _ _ xy ey xz).symm

end OpenCount
