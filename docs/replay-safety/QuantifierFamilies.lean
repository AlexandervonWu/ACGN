import Std

namespace ReplaySafety.QuantifierFamilies

variable {α β : Type} {n : Nat}

def cons (x : α) (xs : Fin n → α) : Fin (n+1) → α := Fin.cases x xs

theorem reconstruct (v : Fin (n+1) → α) :
    cons (v 0) (fun i => v i.succ) = v := by
  funext i
  cases i using Fin.cases <;> simp [cons]

def admissible (D : α → Prop) (v : Fin n → α) : Prop := ∀ i, D (v i)

theorem groupDomain (D : α → Prop) (x : α) (xs : Fin n → α) :
    admissible D (cons x xs) ↔ D x ∧ admissible D xs := by
  constructor
  · intro h
    exact ⟨by simpa [cons] using h 0, fun i => by simpa [cons] using h i.succ⟩
  · rintro ⟨h,hs⟩ i
    cases i using Fin.cases with
    | zero => simpa [cons] using h
    | succ i => simpa [cons] using hs i

/-- P may depend on every slot, including in later dependent domains. -/
theorem peelAll (D : α → Prop) (P : (Fin (n+1) → α) → Prop) :
    (∀ v, admissible D v → P v) ↔
      ∀ x, D x → ∀ xs, admissible D xs → P (cons x xs) := by
  constructor
  · exact fun h x hx xs hs => h _ ((groupDomain D x xs).mpr ⟨hx,hs⟩)
  · intro h v hv
    simpa only [reconstruct] using h (v 0) (hv 0) (fun i => v i.succ) (fun i => hv i.succ)

theorem peelSome (D : α → Prop) (P : (Fin (n+1) → α) → Prop) :
    (∃ v, admissible D v ∧ P v) ↔
      ∃ x, D x ∧ ∃ xs, admissible D xs ∧ P (cons x xs) := by
  constructor
  · rintro ⟨v,hv,h⟩
    refine ⟨v 0,hv 0,(fun i => v i.succ),(fun i => hv i.succ),?_⟩
    rwa [reconstruct]
  · rintro ⟨x,hx,xs,hs,h⟩
    exact ⟨cons x xs,(groupDomain D x xs).mpr ⟨hx,hs⟩,h⟩

abbrev Rel (α : Type) := α → Prop
def sub (r s : Rel α) := ∀ x, r x → s x

def upward (d : Rel α) (P : Rel α → Prop) :=
  ∀ r s, sub r s → sub s d → P r → P s

theorem maximal (d : Rel α) (P : Rel α → Prop) (h : upward d P) :
    (∃ r, sub r d ∧ P r) ↔ P d :=
  ⟨fun ⟨r,hr,hp⟩ => h r d hr (fun _ a => a) hp, fun hp => ⟨d,fun _ a => a,hp⟩⟩

theorem membership (d : Rel α) : upward d (fun r => sub r d) :=
  fun _ _ _ h _ => h

theorem conjunction (d : Rel α) (P Q : Rel α → Prop)
    (hp : upward d P) (hq : upward d Q) : upward d (fun r => P r ∧ Q r) :=
  fun r s h hs p => ⟨hp r s h hs p.1,hq r s h hs p.2⟩

def monotoneRel (F : Rel α → Rel β) := ∀ r s, sub r s → sub (F r) (F s)

theorem identity : monotoneRel (fun r : Rel α => r) := fun _ _ h => h

/-- Both domain and range restriction are intersections with a fixed
    coordinate predicate on tuples. -/
theorem restrict (F : Rel α → Rel β) (fixed : β → Prop) (h : monotoneRel F) :
    monotoneRel (fun r t => fixed t ∧ F r t) :=
  fun r s hrs t ht => ⟨ht.1,h r s hrs t ht.2⟩

theorem nonempty (d : Rel α) (F : Rel α → Rel β) (h : monotoneRel F) :
    upward d (fun r => ∃ x, F r x) :=
  fun r s hrs _ ⟨x,hx⟩ => ⟨x,h r s hrs x hx⟩

end ReplaySafety.QuantifierFamilies

namespace ReplaySafety.QuantifierFamilies

variable {α β : Type} [Nonempty β]

theorem throughGuard (A B : Prop) (P : β → Prop) :
    (A → B → ∃ y, P y) ↔ ∃ y, A → B → P y := by
  classical
  obtain ⟨defaultValue⟩ := ‹Nonempty β›
  constructor
  · intro h
    by_cases a : A
    · by_cases b : B
      · obtain ⟨y,hy⟩ := h a b
        exact ⟨y,fun _ _ => hy⟩
      · exact ⟨defaultValue,fun _ hb => (b hb).elim⟩
    · exact ⟨defaultValue,fun ha => (a ha).elim⟩
  · rintro ⟨y,hy⟩ a b
    exact ⟨y,hy a b⟩

theorem alternating (A B C D : α → Prop) (E F P Q : α → β → Prop)
    (matched : ∀ x y, (A x → B x → E x y ∧ P x y) ↔ (C x → D x → F x y ∧ Q x y)) :
    (∀ x, A x → B x → ∃ y, E x y ∧ P x y) ↔ (∀ x, C x → D x → ∃ y, F x y ∧ Q x y) := by
  apply forall_congr'
  intro x
  rw [throughGuard, throughGuard]
  exact exists_congr (matched x)

end ReplaySafety.QuantifierFamilies

namespace ReplaySafety.QuantifierFamilies

variable {α : Type} {n : Nat}

def monotone (C : Prop → Prop) := ∀ p q, (p → q) → C p → C q

theorem andContext (b : Prop) : monotone (fun p => b ∧ p) :=
  fun _ _ h hp => ⟨hp.1, h hp.2⟩
theorem orContext (b : Prop) : monotone (fun p => b ∨ p) :=
  fun _ _ h hp => hp.imp id h
theorem guardContext (b : Prop) : monotone (fun p => b → p) :=
  fun _ _ h hp hb => h (hp hb)
theorem composeContext (C D : Prop → Prop) (hc : monotone C) (hd : monotone D) :
    monotone (fun p => C (D p)) :=
  fun p q h => hc _ _ (hd p q h)

theorem moveAll [Nonempty α] (P : α → Prop) (C : Prop → Prop) (h : monotone C) :
    C (∀ a, P a) ↔ ∀ a, C (P a) := by
  classical
  constructor
  · exact fun c a => h _ _ (fun f => f a) c
  · intro hs
    by_cases p : ∀ a, P a
    · obtain ⟨a⟩ := ‹Nonempty α›
      exact h _ _ (fun _ => p) (hs a)
    · obtain ⟨a,ha⟩ := Classical.not_forall.mp p
      exact h _ _ (fun pa => (ha pa).elim) (hs a)

theorem moveSome [Nonempty α] (P : α → Prop) (C : Prop → Prop) (h : monotone C) :
    C (∃ a, P a) ↔ ∃ a, C (P a) := by
  classical
  constructor
  · intro c
    by_cases p : ∃ a, P a
    · obtain ⟨a,ha⟩ := p
      exact ⟨a,h _ _ (fun _ => ha) c⟩
    · obtain ⟨a⟩ := ‹Nonempty α›
      exact ⟨a,h _ _ (fun pa => (p pa).elim) c⟩
  · rintro ⟨a,ca⟩
    exact h _ _ (fun pa => ⟨a,pa⟩) ca

/-- Joint restrictions can refer to all members, including distinctness
    or disjointness of their tuple sets. They are checked once per vector. -/
theorem jointGuard (D J P : α → Prop) :
    ((∀ v, D v → J v → P v) ↔ (∀ v, D v ∧ J v → P v)) ∧
    ((∃ v, D v ∧ J v ∧ P v) ↔ (∃ v, (D v ∧ J v) ∧ P v)) := by
  exact ⟨⟨fun f v a => f v a.1 a.2, fun f v d j => f v ⟨d,j⟩⟩,
         ⟨fun ⟨v,d,j,p⟩ => ⟨v,⟨d,j⟩,p⟩,fun ⟨v,⟨d,j⟩,p⟩ => ⟨v,d,j,p⟩⟩⟩

/-- Quantifier prefixes need not be uniform. The environment can retain
    earlier assignments used in domains, guards and local definitions. -/
inductive Prefix : Type → Type 1
  | stop : Prefix Unit
  | allSlots (A : Type) {R : Type} : Prefix R → Prefix (A × R)
  | someSlots (A : Type) {R : Type} : Prefix R → Prefix (A × R)

def runPrefix : {R : Type} → Prefix R → (R → Prop) → Prop
  | _, .stop, p => p ()
  | _, .allSlots _ rest, p => ∀ a, runPrefix rest (fun r => p (a,r))
  | _, .someSlots _ rest, p => ∃ a, runPrefix rest (fun r => p (a,r))

theorem liftPrefix {R : Type} (prefixes : Prefix R) (P Q : R → Prop)
    (absent : ¬∃ v, ¬(P v ↔ Q v)) : runPrefix prefixes P ↔ runPrefix prefixes Q := by
  classical
  have h : P = Q := funext fun v => propext (Classical.byContradiction fun hn => absent ⟨v,hn⟩)
  rw [h]

end ReplaySafety.QuantifierFamilies

namespace ReplaySafety.QuantifierFamilies

variable {α β ι : Type}

theorem dropSlot (D : α → Prop) (F : α → β → Prop) (P : β → Prop)
    (inhabited : ∃ x, D x) (indep : ∀ x y, D x → (F x y ↔ P y)) :
    (∀ y, (∀ x, D x → F x y) ↔ P y) ∧
    (∀ y, (∃ x, D x ∧ F x y) ↔ P y) := by
  obtain ⟨x,hx⟩ := inhabited
  exact ⟨fun y => ⟨fun h => (indep x y hx).mp (h x hx),
                    fun p z hz => (indep z y hz).mpr p⟩,
         fun y => ⟨fun ⟨z,hz,f⟩ => (indep z y hz).mp f,
                    fun p => ⟨x,hx,(indep x y hx).mpr p⟩⟩⟩

def unique (P : α → Prop) := ∃ x, P x ∧ ∀ y, P y → y = x

theorem uniqueSubset (d : Rel α) (P : Rel α → Prop) (B : Prop)
    (const : ∀ r, sub r d → (P r ↔ B)) :
    unique (fun r => sub r d ∧ P r) ↔ B ∧ (∀ a, ¬ d a) := by
  let e : Rel α := fun _ => False
  have he : sub e d := fun _ h => h.elim
  have hd : sub d d := fun _ h => h
  constructor
  · rintro ⟨r,⟨hr,hp⟩,u⟩
    have b := (const r hr).mp hp
    have eq : d = e := (u d ⟨hd,(const d hd).mpr b⟩).trans
        (u e ⟨he,(const e he).mpr b⟩).symm
    exact ⟨b,fun a h => show e a from eq ▸ h⟩
  · rintro ⟨b,emp⟩
    refine ⟨e,⟨he,(const e he).mpr b⟩,?_⟩
    intro r hr
    exact funext fun a => propext ⟨fun h => emp a (hr.1 a h),fun h => False.elim h⟩

/-- Choices depend on the binding state. The matrix can observe any
    other position using the same choice. T can include a stack of temporal
    wrappers and an arbitrary suffix relation on the trace. -/
theorem allStates (P Q : ι → α → Prop) (quant : ι → (α → Prop) → Prop)
    (T : (ι → Prop) → ι → Prop) (noDifference : ¬∃ i a, ¬(P i a ↔ Q i a)) :
    ∀ j, T (fun i => quant i (P i)) j ↔ T (fun i => quant i (Q i)) j := by
  classical
  have eq : P = Q := funext fun i => funext fun a =>
    propext (Classical.byContradiction fun hn => noDifference ⟨i,a,hn⟩)
  rw [eq]
  exact fun _ => Iff.rfl

end ReplaySafety.QuantifierFamilies
