import ResidualLemmas

namespace FiniteWalks
open RankedRules

variable {U : Type} {R : U → U → Prop} {x y z : U}

theorem head (h : Walk R x y) : ∃ z, R x z ∧ (z = y ∨ Walk R z y) := by
  induction h with
  | edge e => exact ⟨_, e, Or.inl rfl⟩
  | concat _ b ih _ =>
    obtain ⟨z, e, rfl | p⟩ := ih
    · exact ⟨_, e, Or.inr b⟩
    · exact ⟨z, e, Or.inr (.concat p b)⟩

def Safe (R : U → U → Prop) (x : U) :=
  ∀ y, (x = y ∨ Walk R x y) → ¬ Walk R y y

theorem safeBack (functional : ∀ x y z, R x y → R x z → y = z)
    (path : Walk R x y) (safe : Safe R y) : Safe R x := by
  induction path with
  | concat _ _ ih1 ih2 => exact ih1 (ih2 safe)
  | @edge x y e =>
    have tail : ∀ z, Walk R x z → y = z ∨ Walk R y z := by
      intro z h
      obtain ⟨v, f, hv⟩ := head h
      exact (functional x v y f e) ▸ hv
    intro z hz loop
    rcases hz with rfl | path
    · rcases tail _ loop with h | back
      · exact safe _ (.inl h) loop
      · exact safe _ (.inl rfl) (.concat back (.edge e))
    · exact safe _ (tail _ path) loop

theorem maximumOnList (A : U → Prop) (R : U → U → Prop)
    (dag : ∀ x, A x → ¬ Walk R x x) (xs : List U)
    (nonempty : ∃ x, x ∈ xs ∧ A x) :
    ∃ x, x ∈ xs ∧ A x ∧ ∀ y, y ∈ xs → A y → ¬ Walk R x y := by
  induction xs with
  | nil => simp at nonempty
  | cons a xs ih =>
    by_cases any : ∃ x, x ∈ xs ∧ A x
    · obtain ⟨b,hb,ab,last⟩ := ih any
      by_cases step : A a ∧ Walk R b a
      · refine ⟨a, by simp, step.1, ?_⟩
        intro y hy ay p
        rcases List.mem_cons.mp hy with rfl | m
        · exact dag _ ay p
        · exact last _ m ay (.concat step.2 p)
      · refine ⟨b, List.mem_cons_of_mem _ hb, ab, ?_⟩
        intro y hy ay p
        rcases List.mem_cons.mp hy with rfl | m
        · exact step ⟨ay,p⟩
        · exact last _ m ay p
    · obtain ⟨x,hx,ax⟩ := nonempty
      rcases List.mem_cons.mp hx with rfl | m
      · refine ⟨_, by simp, ax, ?_⟩
        intro y hy ay p
        rcases List.mem_cons.mp hy with rfl | m
        · exact dag _ ay p
        · exact any ⟨_,m,ay⟩
      · exact False.elim (any ⟨_,m,ax⟩)

theorem chain (A S E : U → Prop) (R : U → U → Prop)
    (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (ran : ∀ x y, R x y → A y)
    (dom : ∀ x y, R x y → A x)
    (uniqueS : ∀ x y, S x → S y → x = y)
    (endIn : ∀ x, E x → A x) (endExists : ∃ x, E x)
    (uniqueE : ∀ x y, E x → E y → x = y)
    (covers : ∀ x, A x → ∃ s, S s ∧ (s = x ∨ Walk R s x))
    (rows : ∀ x, A x → ¬ E x → ∃ y, R x y ∧ ∀ z, R x z → z = y) :
    (∀ x, A x → ¬ Walk R x x) ↔ (¬ ∃ y x, E x ∧ R x y) := by
  obtain ⟨e, he⟩ := endExists
  constructor
  · intro dag
    obtain ⟨xs, all⟩ := finite
    obtain ⟨b, _, ab, last⟩ := maximumOnList A R dag xs ⟨e, all e, endIn e he⟩
    have eb : E b := by
      apply Classical.byContradiction
      intro n
      obtain ⟨y, h, _⟩ := rows b ab n
      exact last y (all y) (ran b y h) (.edge h)
    rintro ⟨y,x,ex,h⟩
    have eq := uniqueE x b ex eb
    subst x
    exact last y (all y) (ran b y h) (.edge h)
  · intro terminal
    have func : ∀ x y z, R x y → R x z → y = z := by
      intro x y z f g
      obtain ⟨_,_,u⟩ := rows x (dom _ _ f) (fun ex => terminal ⟨_,_,ex,f⟩)
      exact (u _ f).trans (u _ g).symm
    have se : Safe R e := by
      intro y path loop
      have p : Walk R e y := path.elim (fun eq => eq.symm ▸ loop) id
      obtain ⟨z,h,_⟩ := head p
      exact terminal ⟨z,e,he,h⟩
    obtain ⟨s,hs,reach⟩ := covers e (endIn e he)
    have ss : Safe R s := reach.elim (fun eq => eq.symm ▸ se) (fun p => safeBack func p se)
    intro x ax
    obtain ⟨t,ht,h⟩ := covers x ax
    exact ss x ((uniqueS _ _ ht hs) ▸ h)

theorem comparable (fn : ∀ x y z, R x y → R x z → y = z)
    (p : Walk R x y) (q : Walk R x z) : y = z ∨ Walk R y z ∨ Walk R z y := by
  induction p generalizing z with
  | @edge x y e =>
    obtain ⟨v, f, h⟩ := head q
    have : y = v := fn _ _ _ e f
    subst v
    exact h.imp_right (fun a => .inl a)
  | @concat a b c left right ia ib =>
    rcases ia q with rfl | forward | back
    · exact .inr (.inr right)
    · exact ib forward
    · exact .inr (.inr (.concat back right))

theorem travel (A S E : U → Prop) (R : U → U → Prop)
    (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (ran : ∀ x y, R x y → A y) (dom : ∀ x y, R x y → A x)
    (startIn : ∀ x, S x → A x) (uniqueS : ∀ x y, S x → S y → x = y)
    (endIn : ∀ x, E x → A x) (endExists : ∃ x, E x)
    (uniqueE : ∀ x y, E x → E y → x = y)
    (covers : ∀ x, A x → ∃ s, S s ∧ (s = x ∨ Walk R s x))
    (fn : ∀ x y z, R x y → R x z → y = z)
    (terminal : ¬ ∃ y x, E x ∧ R x y) :
    (∀ x, A x → ¬ E x → ∃ y, R x y ∧ ∀ z, R x z → z = y) ∧
    (∀ x, A x → ¬ Walk R x x) ∧
    (∀ x y z, R x z → R y z → x = y) ∧
    (∀ x y, S y → ¬ R x y) ∧
    (∀ y, A y → ¬ S y → ∃ x, R x y) := by
  obtain ⟨e, he⟩ := endExists
  obtain ⟨s, hs, se⟩ := covers e (endIn e he)
  have cv : ∀ x, A x → s = x ∨ Walk R s x := by
    intro x ax
    obtain ⟨v, hv, h⟩ := covers x ax
    exact (uniqueS v s hv hs) ▸ h
  have cmp : ∀ x y, A x → A y → x = y ∨ Walk R x y ∨ Walk R y x := by
    intro x y ax ay
    rcases cv x ax with rfl | p
    · exact (cv y ay).imp_right (fun a => .inl a)
    rcases cv y ay with rfl | q
    · exact .inr (.inr p)
    exact comparable fn p q
  have rows : ∀ x, A x → ¬ E x → ∃ y, R x y ∧ ∀ z, R x z → z = y := by
    intro x ax n
    rcases cmp x e ax (endIn e he) with eq | p | q
    · exact False.elim (n (eq.symm ▸ he))
    · obtain ⟨y,h,_⟩ := head p
      exact ⟨y,h, fun z hz => fn _ _ _ hz h⟩
    · obtain ⟨y,h,_⟩ := head q
      exact False.elim (terminal ⟨y,e,he,h⟩)
  have dag := (chain A S E R finite ran dom uniqueS endIn ⟨e,he⟩ uniqueE covers rows).mpr terminal
  have noFork : ∀ x y z, R x z → R y z → Walk R x y → False := by
    intro x y z f g p
    obtain ⟨v,h,tail⟩ := head p
    have : v = z := fn _ _ _ h f
    subst v
    apply dag y (dom _ _ g)
    rcases tail with rfl | q
    · exact .edge g
    · exact .concat (.edge g) q
  refine ⟨rows,dag,?_,?_,?_⟩
  · intro x y z f g
    rcases cmp x y (dom _ _ f) (dom _ _ g) with eq | p | q
    · exact eq
    · exact False.elim (noFork _ _ _ f g p)
    · exact False.elim (noFork _ _ _ g f q)
  · intro x y sy f
    have : y = s := uniqueS _ _ sy hs
    subst y
    apply dag s (startIn s hs)
    rcases cv x (dom _ _ f) with rfl | p
    · exact .edge f
    · exact .concat p (.edge f)
  · intro y ay n
    rcases cv y ay with eq | p
    · exact False.elim (n (eq ▸ hs))
    exact (endpoints _ p).2

theorem coverage (A S : U → Prop) (R : U → U → Prop)
    (finite : ∃ xs : List U, ∀ x, x ∈ xs)
    (dom : ∀ x y, R x y → A x)
    (dag : ∀ x, A x → ¬ Walk R x x)
    (incoming : ∀ x, A x → ¬ S x → ∃ y, R y x) :
    ∀ x, A x → ∃ s, S s ∧ (s = x ∨ Walk R s x) := by
  intro x ax
  obtain ⟨xs,all⟩ := finite
  let pred := fun z => A z ∧ (z = x ∨ Walk R z x)
  have h : ∀ z, pred z → ¬ Walk (fun u v => R v u) z z := by
    intro z hz p
    apply dag z hz.1
    exact (ResidualLemmas.reverseWalk R z z).mp p
  obtain ⟨z,_,hz,last⟩ := maximumOnList pred _ h xs ⟨x,all x,ax,.inl rfl⟩
  refine ⟨z,?_,hz.2⟩
  apply Classical.byContradiction
  intro n
  obtain ⟨y,hy⟩ := incoming z hz.1 n
  have path : Walk R y x := by
    rcases hz.2 with eq | p
    · exact eq ▸ (Walk.edge hy)
    · exact .concat (.edge hy) p
  exact last y (all y) ⟨dom _ _ hy, .inr path⟩ (.edge hy)

end FiniteWalks
