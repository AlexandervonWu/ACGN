import Std

/-! Domain guard production. The arity is part of the type of every read.
    A row may represent an arbitrary product, including heterogeneous
    columns, by putting the admissible rows in the carrier predicate. -/
namespace NativeDomainGuards

variable {Atom Env Owner Column : Type} {n : Nat}

abbrev Rel (Atom : Type) (n : Nat) := (Fin n → Atom) → Prop

structure TypeEvidence (Owner Column : Type) (n : Nat) where
  parserOwner : Owner
  alternatives : List (Fin n → Column)

structure Binding (Owner Column : Type) (n : Nat) where
  alpha : Nat
  aliases : List Nat
  exact : TypeEvidence Owner Column n

structure Occurrence (Owner Column : Type) (n : Nat) where
  lineage : Nat
  alpha : Nat
  original : Nat
  identity : Nat
  exact : TypeEvidence Owner Column n

def licensed (b : Binding Owner Column n) (x : Occurrence Owner Column n) : Prop :=
  0 < n ∧ b.alpha = x.alpha ∧ x.original ∈ b.aliases ∧ x.identity ∈ b.aliases ∧
    b.exact = x.exact

def generated (b : Binding Owner Column n) (x : Occurrence Owner Column n)
    (fresh : Nat) : Occurrence Owner Column n :=
  ⟨fresh, b.alpha, x.original, x.identity, b.exact⟩

/-- A fresh read is a new occurrence with the original resolution. The
    environment may depend on the slot, the source identity and all type
    evidence, but cannot select a different value from a fresh lineage. -/
theorem fresh_read (b : Binding Owner Column n) (x : Occurrence Owner Column n)
    (ok : licensed b x) (fresh : Nat) (distinct : fresh ≠ x.lineage)
    (env : Nat → Nat → TypeEvidence Owner Column n → Rel Atom n) :
    let y := generated b x fresh
    licensed b y ∧ y.lineage ≠ x.lineage ∧
      env y.alpha y.identity y.exact = env x.alpha x.identity x.exact := by
  obtain ⟨pos, slot, name, identity, ty⟩ := ok
  refine ⟨⟨pos, rfl, name, identity, rfl⟩, distinct, ?_⟩
  simp only [generated, slot, ty]

def subset (r d : Rel Atom n) : Prop := ∀ t, r t → d t

/-- Arbitrary multiplicity and carrier restrictions can remain on the
    declaration. The generated guard uses the whole n-column value.
    These equivalences hold even if no row or no binding is admissible. -/
theorem quantified_domain (admissible body : Rel Atom n → Prop) (d : Rel Atom n) :
    ((∀ r, (admissible r ∧ subset r d) → body r) ↔
      (∀ r, admissible r → (¬subset r d ∨ body r))) ∧
    ((∃ r, (admissible r ∧ subset r d) ∧ body r) ↔
      (∃ r, admissible r ∧ (subset r d ∧ body r))) := by
  classical
  constructor
  · constructor
    · intro h r ha
      by_cases hd : subset r d
      · exact Or.inr (h r ⟨ha, hd⟩)
      · exact Or.inl hd
    · intro h r hr
      exact (h r hr.1).resolve_left (fun hn => hn hr.2)
  · simp only [and_assoc]

/-- Projecting away the other columns need not preserve membership.
    Any projection which identifies two different rows admits this error. -/
theorem lossy_projection {Row Label : Type} (project : Row → Label)
    (a b : Row) (different : a ≠ b) (collision : project a = project b) :
    (∀ t, t = a → ∃ u, u = b ∧ project t = project u) ∧
    ¬(∀ t, t = a → t = b) :=
  ⟨fun _ h => ⟨b, rfl, h ▸ collision⟩, fun h => different (h a rfl)⟩

inductive SetOp | union | intersection

variable {Child Shape : Type}

def denote (op : SetOp) (eval : Env → Child → Rel Atom n)
    (xs : List Child) (e : Env) : Rel Atom n :=
  match op with
  | .union => fun t => ∃ x ∈ xs, eval e x t
  | .intersection => fun t => ∀ x ∈ xs, eval e x t

/-- The entries can carry ordered subtrees, slots, phases and occurrence
    identities. A sibling permutation preserves the full relation at each
    environment, so it is valid underneath either sign of a local guard. -/
theorem local_reorder (op : SetOp) (eval : Env → Child → Rel Atom n)
    (xs ys : List Child) (p : ys.Perm xs)
    (read : Env → Rel Atom n) (context : (Env → Prop) → Prop) :
    context (fun e => subset (read e) (denote op eval ys e)) ↔
      context (fun e => subset (read e) (denote op eval xs e)) := by
  have equal : denote op eval ys = denote op eval xs := by
    funext e t
    apply propext
    cases op <;> simp only [denote, p.mem_iff]
  rw [equal]

/-- Stable ordering neither drops duplicate occurrences nor changes a
    child's relative position on the next pass with the same keys. -/
theorem stable_ports (xs : List Child) (le : Child → Child → Bool)
    (trans : ∀ a b c, le a b → le b c → le a c)
    (total : ∀ a b, le a b || le b a) :
    let ordered := xs.mergeSort le
    ordered.Perm xs ∧ ∀ i : Nat, (ordered.mergeSort le)[i]? = ordered[i]? := by
  refine ⟨List.mergeSort_perm xs le, ?_⟩
  intro i
  rw [List.mergeSort_of_pairwise (List.pairwise_mergeSort trans total xs)]

/-- Distinct guard copies can have different occurrence ids. When their
    shapes agree and sorting depends only on shape, every relative port
    still selects the same shape. No such permutation is applied inside a
    child, in particular to the two ports of a JOIN. -/
theorem duplicate_ports (xs ys : List Child) (shape : Child → Shape)
    (eq : xs.map shape = ys.map shape) (le : Shape → Shape → Bool) (i : Nat) :
    let ordered := fun zs : List Child => zs.mergeSort (fun x y => le (shape x) (shape y))
    ((ordered xs).map shape)[i]? = ((ordered ys).map shape)[i]? := by
  have order (zs : List Child) :
      (zs.mergeSort (fun x y => le (shape x) (shape y))).map shape =
        (zs.map shape).mergeSort le :=
    List.map_mergeSort (fun _ _ _ _ => rfl)
  dsimp only
  rw [order, order, eq]

end NativeDomainGuards
