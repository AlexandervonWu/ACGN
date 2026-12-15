import OpenCount

/- Whole-predicate count laws with wraparound at the selected bitwidth.
   The element list enumerates the extension without duplicates. The number
   literal and the count use the same width, including in signed comparisons. -/
namespace GeneralCount
open RankedRules FiniteWalks OpenGraph OpenLine

variable {U : Type}

def CountEq (w : Nat) (P : U → Prop) (k : Nat) : Prop :=
  ∃ xs : List U, xs.Nodup ∧ (∀ x, x ∈ xs ↔ P x) ∧
    BitVec.ofNat w xs.length = BitVec.ofNat w k

def BelowTwo (w : Nat) (P : U → Prop) : Prop :=
  ∃ xs : List U, xs.Nodup ∧ (∀ x, x ∈ xs ↔ P x) ∧
    (BitVec.ofNat w xs.length).toInt < (BitVec.ofNat w 2).toInt

theorem distinctDigits {w : Nat} (hw : 0 < w) :
    BitVec.ofNat w 1 ≠ BitVec.ofNat w 0 := by
  intro eq
  have h := congrArg BitVec.toNat eq
  rw [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (Nat.one_lt_two_pow (by omega)),
      BitVec.toNat_ofNat, Nat.zero_mod] at h
  contradiction

theorem atomNotZero {w : Nat} (hw : 0 < w) (u : U) :
    ¬ CountEq w (fun x => x = u) 0 := by
  rintro ⟨xs,nd,mem,len⟩
  cases xs with
  | nil => simpa using (mem u).mpr rfl
  | cons x xs =>
    have hx : x = u := (mem x).mp (by simp)
    cases xs with
    | nil => exact distinctDigits hw len
    | cons y ys =>
      have hy : y = u := (mem y).mp (by simp)
      exact (List.nodup_cons.mp nd).1 (by simp [hx,hy])

theorem one (w : Nat) (P : U → Prop) (h : ∃ x, P x ∧ ∀ y, P y → y = x) :
    CountEq w P 1 := by
  obtain ⟨x,hx,unique⟩ := h
  exact ⟨[x],by simp,fun y => by simp; exact ⟨fun eq => eq.symm ▸ hx,unique y⟩,rfl⟩

/-- A residue of one implies nonemptiness, even if the cardinality wrapped. -/
theorem positive {w : Nat} (hw : 0 < w) (P : U → Prop) (h : CountEq w P 1) : ∃ x, P x := by
  obtain ⟨xs,_,mem,len⟩ := h
  cases xs with
  | nil => exact False.elim (distinctDigits hw len.symm)
  | cons x xs => exact ⟨x,(mem x).mp (by simp)⟩

theorem signedSmall {w n : Nat} (hw : 3 ≤ w) (hn : n ≤ 2) :
    (BitVec.ofNat w n).toInt = (n : Int) := by
  have size : 8 ≤ 2 ^ w := Nat.pow_le_pow_right (by decide : 0 < 2) hw
  have val : (BitVec.ofNat w n).toNat = n := by
    rw [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (by omega)]
  rw [BitVec.toInt_eq_toNat_of_lt (by rw [val]; omega), val]

theorem small {w : Nat} (hw : 3 ≤ w) (P : U → Prop)
    (fn : ∀ x y, P x → P y → x = y) : BelowTwo w P := by
  have cmp : ∀ n : Nat, n < 2 → (BitVec.ofNat w n).toInt < (BitVec.ofNat w 2).toInt := by
    intro n hn
    rw [signedSmall hw (by omega), signedSmall hw (by omega)]
    omega
  by_cases any : ∃ x, P x
  · obtain ⟨x,hx⟩ := any
    exact ⟨[x],by simp,fun y => by simp; exact ⟨fun eq => eq.symm ▸ hx,fun hy => fn y x hy hx⟩,
      cmp 1 (by decide)⟩
  exact ⟨[],by simp,fun x => by simpa using show ¬ P x from fun h => any ⟨x,h⟩,cmp 0 (by decide)⟩

/-- The width guard matters even for a row with no outgoing links. -/
theorem emptyRowAtTwoBits : ¬ BelowTwo 2 (fun _ : Unit => False) := by
  rintro ⟨xs,_,mem,lt⟩
  cases xs with
  | nil => exact (by decide : ¬ (BitVec.ofNat 2 0).toInt < (BitVec.ofNat 2 2).toInt) lt
  | cons x xs => exact (mem x).mp (by simp)

/-- The count in the domain complement always measures one bound atom. -/
theorem workerCover {U : Type} (w : Nat) (hw : 0 < w) (p0 : U → Prop) (p1 : U → Prop) (p2 : U → Prop) (_h0 : ∀ x, p1 x → (p0 x)) (_h1 : ∀ x, p2 x → (p0 x)) (_h2 : ∀ x, p1 x → ¬ p2 x) :
    (∀ x1, (((((p0 x1) ∧ ¬ (p1 x1)) ∧ ¬ (p2 x1))) → (CountEq w (fun x2 => (x2 = x1)) 0))) ↔
    (∀ x3, (p0 x3) ↔ ((p1 x3) ∨ (p2 x3))) := by simp only [atomNotZero hw]; grind

/-- Acyclicity and the singleton predecessors force functionality. A count
    of one supplies only existence in the forward direction. -/
theorem workstationLine {U : Type} (w : Nat) (hw : 0 < w) (hf : ∃ xs : List U, ∀ x, x ∈ xs) (p0 : U → Prop) (p1 : U → U → Prop) (p2 : U → Prop) (p3 : U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) (_h2 : ∀ x, p2 x → (p0 x)) (_h3 : ∃ x, p2 x) (_h4 : ∀ x y, p2 x → p2 y → x = y) (_h5 : ∀ x, p3 x → (p0 x)) (_h6 : ∃ x, p3 x) (_h7 : ∀ x y, p3 x → p3 y → x = y) :
    ((∀ x1, (((p0 x1)) → (¬ (Walk (fun x2 x3 => (p1 x2 x3)) x1 x1)))) ∧ (∀ x4, (((p0 x4)) → (((p2 x4) ∧ (CountEq w (fun x5 => (p1 x4 x5)) 1) ∧ (∀ x6, ((((p0 x6) ∧ ¬ (x6 = x4))) → (Walk (fun x7 x8 => (p1 x7 x8)) x4 x6)))) ∨ ((p3 x4) ∧ (∀ x9, (p1 x4 x9) ↔ False)) ∨ ((¬ (p2 x4)) ∧ (¬ (p3 x4)) ∧ (CountEq w (fun x10 => (p1 x4 x10)) 1) ∧ (∃ x11, ((((p0 x11) ∧ ¬ (x11 = x4))) ∧ (∀ x14, (p1 x11 x14) ↔ (x14 = x4))) ∧ (∀ x12, ((((p0 x12) ∧ ¬ (x12 = x4))) ∧ (∀ x13, (p1 x12 x13) ↔ (x13 = x4))) → x12 = x11))))))) ↔
    ((∀ x15, ((((p0 x15) ∧ ¬ (p3 x15))) → (∃ x16, (p1 x15 x16) ∧ (∀ x17, (p1 x15 x17) → x17 = x16)))) ∧ (¬ (∃ x18, (∃ x19, (p3 x19) ∧ (p1 x19 x18)))) ∧ (∀ x22, (p0 x22) → (∃ x23, (p2 x23) ∧ (x23 = x22 ∨ Walk (fun x20 x21 => (p1 x20 x21)) x23 x22)))) := by
      constructor
      · rintro ⟨dag,h⟩
        have out : ∀ x, p0 x → ¬ p3 x → ∃ y, p1 x y := by
          intro x hx n
          rcases h x hx with ⟨_,cnt,_⟩ | ⟨e,_⟩ | ⟨_,_,cnt,_⟩
          · exact positive hw _ cnt
          · exact False.elim (n e)
          · exact positive hw _ cnt
        have term := OpenLine.stop p0 p3 p1 hf _h1 _h5 _h7 dag out
        have fn := OpenCount.forced p0 p2 p3 p1 hf _h0 _h1 _h4 _h5 _h7 dag out (by
          intro x hx ne ns
          rcases h x hx with ⟨s,_⟩ | ⟨e,_⟩ | ⟨_,_,_,y,⟨_,f⟩,_⟩
          · exact False.elim (ns s)
          · exact False.elim (ne e)
          exact ⟨y,f⟩)
        refine ⟨?_,term,?_⟩
        · intro x hx
          obtain ⟨y,e⟩ := out _ hx.1 hx.2
          exact ⟨y,e,fun z f => fn _ _ _ f e⟩
        intro x hx
        obtain ⟨s,hs⟩ := _h3
        refine ⟨s,hs,?_⟩
        by_cases eq : s = x
        · exact .inl eq
        rcases h s (_h2 s hs) with ⟨_,_,g⟩ | ⟨es,_⟩ | ⟨ns,_⟩
        · exact .inr (g _ ⟨hx,Ne.symm eq⟩)
        · have cv := coverage p0 p2 p1 hf _h0 dag (by
            intro z az nz
            rcases h z az with ⟨sz,_⟩ | ⟨ez,_⟩ | ⟨_,_,_,v,⟨_,f⟩,_⟩
            · exact False.elim (nz sz)
            · exact False.elim (nz ((_h7 _ _ es ez) ▸ hs))
            exact ⟨v,(f _).mpr rfl⟩)
          obtain ⟨t,ht,reach⟩ := cv x hx
          exact (_h4 t s ht hs) ▸ reach
        exact False.elim (ns hs)
      · intro h
        obtain ⟨out,dag,inj,_,into⟩ := travel p0 p2 p3 p1 hf _h1 _h0 _h2 _h4 _h5 _h6 _h7
          h.2.2 (by grind) h.2.1
        refine ⟨dag,?_⟩
        intro x ax
        by_cases e : p3 x
        · exact .inr (.inl ⟨e,by grind⟩)
        have cnt := one w _ (out x ax e)
        by_cases s : p2 x
        · refine .inl ⟨s,cnt,?_⟩
          intro y d
          obtain ⟨z,hz,hzy⟩ := h.2.2 y d.1
          have eq := _h4 z x hz s
          subst z
          exact hzy.resolve_left (Ne.symm d.2)
        obtain ⟨y,f⟩ := into _ ax s
        refine .inr (.inr ⟨s,e,cnt,y,⟨⟨_h0 _ _ f,?_⟩,?_⟩,?_⟩)
        · rintro rfl
          exact dag _ ax (.edge f)
        · grind
        · intro z d
          exact inj _ _ _ ((d.2 x).mpr rfl) f

/-- The separate functional-dependency conjunct bounds every row by one. -/
theorem functionalLink {U : Type} (w : Nat) (hw : 3 ≤ w) (p0 : U → Prop) (p1 : U → U → Prop) (_h0 : ∀ x y, p1 x y → p0 x) (_h1 : ∀ x y, p1 x y → p0 y) :
    ((∀ x1, (((p0 x1)) → (BelowTwo w (fun x2 => (p1 x1 x2))))) ∧ (∀ x3 x4 x5, (((p0 x3) ∧ (p0 x4) ∧ (p0 x5)) → (((p1 x3 x4) ∧ (p1 x3 x5)) → (x4 = x5))))) ↔
    ((∀ x6 x7, (p1 x6 x7) → (p0 x6) ∧ (p0 x7)) ∧ (∀ x6, (p0 x6) → (∀ x8, ((p0 x8) ∧ (p1 x6 x8)) → (∀ x9, ((p0 x9) ∧ (p1 x6 x9)) → x9 = x8)))) := by
      constructor
      · intro h
        grind
      · intro h
        exact ⟨fun x hx => small hw (p1 x) (by grind),by grind⟩

end GeneralCount
