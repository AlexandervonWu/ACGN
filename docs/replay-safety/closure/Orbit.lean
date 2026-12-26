/- One level of a stabilizer chain. Factor a whole payload-preserving
   permutation by the image of one distinguished slot. -/
namespace BinderOrbit
variable {S P : Type} [DecidableEq S]

def exchange (p q i : S) : S := if i = p then q else if i = q then p else i

@[simp] theorem exchange_left (p q : S) : exchange p q p = q := by simp [exchange]
@[simp] theorem exchange_right (p q : S) : exchange p q q = p := by
  by_cases h : q = p <;> simp [exchange,h]

@[simp] theorem cancel (p q i : S) : exchange p q (exchange p q i) = i := by
  by_cases a : i = p
  · simp [a]
  by_cases b : i = q <;> simp [exchange,b,a]

def action (payload : S → P) (f : S → S) : Prop :=
  (∀ i j, f i = f j → i = j) ∧ (∀ i, ∃ j, f j = i) ∧ ∀ i, payload (f i) = payload i

def compose (p q : S) (f : S → S) : S → S := fun i => exchange p q (f i)

theorem transport {payload : S → P} {p q : S} {f : S → S}
    (same : payload q = payload p) (h : action payload f) :
    action payload (compose p q f) := by
  refine ⟨?_,?_,?_⟩
  · intro i j hij
    apply h.1
    simpa [compose] using congrArg (exchange p q) hij
  · intro i
    obtain ⟨j,hj⟩ := h.2.1 (exchange p q i)
    exact ⟨j, by simp [compose,hj]⟩
  · intro i
    rw [← h.2.2 i]
    unfold compose exchange
    split
    · simp_all
    · split <;> simp_all

-- A candidate passes the original dependency predicate exactly when its
-- unique decomposition passes the same predicate after reassembly.
theorem complete (payload : S → P) (p : S) (ok : (S → S) → Prop) (f : S → S) :
    (action payload f ∧ ok f) ↔
    ∃ q g, payload q = payload p ∧ action payload g ∧ g p = p ∧
      compose p q g = f ∧ ok (compose p q g) := by
  constructor
  · rintro ⟨ha,hf⟩
    have eq : compose p (f p) (compose p (f p) f) = f := by funext i; simp [compose]
    exact ⟨f p, compose p (f p) f, ha.2.2 p, transport (ha.2.2 p) ha,
      by simp [compose], eq, by rwa [eq]⟩
  · rintro ⟨q,g,same,hg,_,rfl,okg⟩
    exact ⟨transport same hg,okg⟩

theorem unique {p q r : S} {g h : S → S}
    (gp : g p = p) (hp : h p = p) (eq : compose p q g = compose p r h) :
    q = r ∧ g = h := by
  have qr : q = r := by simpa [compose,gp,hp] using congrFun eq p
  subst r
  refine ⟨rfl, ?_⟩
  funext i
  simpa [compose] using congrArg (exchange p q) (congrFun eq i)

theorem primary (p : S) : compose p p id = id := by
  funext i
  by_cases h : i = p <;> simp [compose,exchange,h]
end BinderOrbit
