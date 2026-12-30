import Std

/-!
# Reusing a partial projection during repeated graph checks

`StructuralReuse.projection` handles a total read of an immutable object.
Here a read can fail, a slot can be overwritten by an unrelated object,
and verification still consumes the *current* evidence. No equality of
graph revisions, certificates or traversal schedules is required.
-/
namespace ConstructionReuse

variable {K B V E S R : Type}

abbrev Table (B K V : Type) := B → Option (K × V)

def Sound (derive : K → Except E V) (m : Table B K V) : Prop :=
  ∀ b k v, m b = some (k, v) → derive k = .ok v

theorem empty (derive : K → Except E V) :
    Sound derive (fun _ : B => none) := by
  intro _ _ _ h
  contradiction

/-- Forget the former value in the selected bucket. The key used for
    indexing may omit any number of the fields used by the guard. -/
def put [DecidableEq B] (m : Table B K V) (b : B) (k : K) (v : V) :
    Table B K V := fun i => if i = b then some (k, v) else m i

theorem store [DecidableEq B] {derive : K → Except E V} {m : Table B K V}
    (valid : Sound derive m) (b : B) {k : K} {v : V} (ok : derive k = .ok v) :
    Sound derive (put m b k v) := by
  intro i a x h
  unfold put at h
  split at h
  · cases h
    exact ok
  · exact valid i a x h

def read (derive : K → Except E V) (bucket : K → B) (hit : K → K → Bool)
    (m : Table B K V) (k : K) : Except E V :=
  match m (bucket k) with
  | some (old, v) => if hit k old then .ok v else derive k
  | none => derive k

/-- Identity checks may miss on equal values. They must never accept
    inputs that would give different expected endpoints or failures. -/
theorem read_eq {derive : K → Except E V} {m : Table B K V}
    (valid : Sound derive m) (bucket : K → B) (hit : K → K → Bool)
    (exactHit : ∀ x y, hit x y → derive x = derive y) :
    read derive bucket hit m = derive := by
  funext k
  unfold read
  cases h : m (bucket k) with
  | none => rfl
  | some p =>
    rcases p with ⟨old,v⟩
    simp only
    split
    · next accepted => exact ((exactHit k old accepted).trans (valid _ _ _ h)).symm
    · rfl

/-- The input to each step includes its live proof. Prechecks run before
    deriving the immutable projection. Postchecks see the actual occurrence,
    the current state and the derived value, and can reject a previously
    visited key. Both the error and the entire successful state are observed. -/
def scan (derive : K → Except E V) (before : S → R → Except E K)
    (check : S → R → V → Except E S) (s : S) : List R → Except E S
  | [] => .ok s
  | r :: rs => do
      let k ← before s r
      let v ← derive k
      let s' ← check s r v
      scan derive before check s' rs

theorem scan_eq {derive : K → Except E V} {m : Table B K V}
    (valid : Sound derive m) (bucket : K → B) (hit : K → K → Bool)
    (exactHit : ∀ x y, hit x y → derive x = derive y)
    (before : S → R → Except E K) (check : S → R → V → Except E S)
    (s : S) (rs : List R) :
    scan (read derive bucket hit m) before check s rs = scan derive before check s rs := by
  rw [read_eq valid bucket hit exactHit]

/-- Any list of accepted entries can form the next table. Repeated
    buckets overwrite, and entries absent from this pass disappear. -/
theorem rebuild [DecidableEq B] {derive : K → Except E V}
    (bucket : K → B) (entries : List (K × V))
    (accepted : ∀ p ∈ entries, derive p.1 = .ok p.2) :
    Sound derive (entries.foldl (fun m p => put m (bucket p.1) p.1 p.2)
      (fun _ => none)) := by
  suffices ∀ m : Table B K V, Sound derive m →
      Sound derive (entries.foldl (fun t p => put t (bucket p.1) p.1 p.2) m) from
    this _ (empty derive)
  induction entries with
  | nil => exact fun _ h => h
  | cons p ps ih =>
    intro m valid
    apply ih (fun q h => accepted q (List.mem_cons_of_mem _ h))
    exact store valid _ (accepted p (by simp))

/-- A projection indexed by witness alone must guard the owner interface
    and the stored shape as well. No injectivity of a hash is assumed. -/
theorem three_inputs {W O A : Type} (derive : W × O × A → Except E V)
    (guard : W × O × A → W × O × A → Bool)
    (checked : ∀ p q, guard p q → p.1 = q.1 ∧ p.2.1 = q.2.1 ∧ p.2.2 = q.2.2)
    (x y : W × O × A) (h : guard x y) : derive x = derive y := by
  obtain ⟨hw,ho,ha⟩ := checked x y h
  exact congrArg derive (Prod.ext hw (Prod.ext ho ha))

/-- If a finite injection into a declared context misses a slot, adjoining
    that slot to the image strictly increases its size. The hypotheses are
    the postconditions of embedding construction, not a test of raw maps. -/
theorem onto_iff_size {A B : Type} (f : A → B) (src : List A) (dst : List B)
    (distinct : dst.Nodup) (injective : (src.map f).Nodup) (inside : src.map f ⊆ dst) :
    dst ⊆ src.map f ↔ src.length = dst.length := by
  constructor
  · intro covers
    have upper := injective.length_le_of_subset inside
    have lower := distinct.length_le_of_subset covers
    simp only [List.length_map] at upper lower
    omega
  · intro size x hx
    apply Classical.byContradiction
    intro missing
    have longer := (List.nodup_cons.mpr ⟨missing, injective⟩).length_le_of_subset
      (List.cons_subset.mpr ⟨hx, inside⟩)
    simp only [List.length_cons, List.length_map] at longer
    omega

/-- Normalization may fail or require an arbitrary historical derivation.
    Equal interfaces give the original term and its reflexivity witness. -/
def normalize {I T P : Type} [DecidableEq I] [DecidableEq T]
    (out : I → T) (refl : R → P) (history : R → Except E P)
    (mismatch : E) (loaded : I) (stored : R → I) (r : R) : Except E P :=
  if out loaded ≠ out (stored r) then .error mismatch
  else if loaded = stored r then .ok (refl r) else history r

def discard (result : Except E V) : Except E Unit :=
  match result with
  | .error e => .error e
  | .ok _ => .ok ()

/-- The shortcut only applies where the consumer discards the proof.
    Earlier guards may reject even a current invocation. In particular
    nothing here permits a clean parent to use a nonleader. -/
theorem validate_only {I T P : Type} [DecidableEq I] [DecidableEq T]
    (out : I → T) (refl : R → P) (history : R → Except E P)
    (mismatch : E) (guard : R → Except E I) (stored : R → I) (r : R) :
    (do let loaded ← guard r
        discard (normalize out refl history mismatch loaded stored r)) =
    (do let loaded ← guard r
        if loaded = stored r then pure ()
        else discard (normalize out refl history mismatch loaded stored r)) := by
  cases h : guard r with
  | error => rfl
  | ok loaded =>
    by_cases eq : loaded = stored r
    · simp [Bind.bind, Except.bind, eq, normalize, discard, pure, Except.pure]
    · simp [Bind.bind, Except.bind, eq]

/-- A bounded table of immutable values produced by a signed factory.
    The table covers an arbitrary initial segment. Out-of-range arguments
    still invoke the original factory, including its error behavior. -/
def bounded (build : Int → V) (n : Nat) (i : Int) : V :=
  if 0 ≤ i ∧ i.toNat < n then
    (((List.range n).map (fun j : Nat => build j))[i.toNat]?).getD (build i)
  else build i

theorem bounded_eq (build : Int → V) (n : Nat) : bounded build n = build := by
  funext i
  unfold bounded
  split
  · next h =>
    rw [List.getElem?_map, List.getElem?_range h.2]
    simp [Int.toNat_of_nonneg h.1]
  · rfl

/-- Any ordered use of factory results, even with dependent state
    updates, observes the same values. V may itself be an Except type. -/
theorem bounded_fold (build : Int → V) (n : Nat)
    (step : S → Int → V → S) (s : S) (counts : List Int) :
    counts.foldl (fun state i => step state i (bounded build n i)) s =
    counts.foldl (fun state i => step state i (build i)) s := by
  rw [bounded_eq]

/-- The only observations used to orient a checked equation are its two
    endpoints. The choice of direction is observable, even when both
    endpoint comparisons are true. -/
def orient {A : Type} [DecidableEq A] (expected actual : A × A) : Option Bool :=
  if actual = expected then some false
  else if actual.swap = expected then some true
  else none

/-- The endpoints retained from a successful orientation can stand for
    the independently computed expectation when checking any future
    proof. This includes rejection and reversing the *new* proof. -/
theorem previous_orientation {A : Type} [DecidableEq A]
    (expected previous : A × A) (reverse : Bool)
    (ok : orient expected previous = some reverse) :
    (if reverse then previous.swap else previous) = expected ∧
    ∀ next, orient (if reverse then previous.swap else previous) next =
      orient expected next := by
  have endpoints : (if reverse then previous.swap else previous) = expected := by
    unfold orient at ok
    split at ok
    · next h => cases ok; exact h
    · split at ok
      · next h => cases ok; exact h
      · contradiction
  exact ⟨endpoints, fun _ => by rw [endpoints]⟩

end ConstructionReuse
