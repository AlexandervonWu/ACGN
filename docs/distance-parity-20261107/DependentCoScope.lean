import GuardedDomainProjection

namespace DependentCoScope
open GuardedDomainProjection (Quantifier quantify)

abbrev Assignment (V : Type) (n : Nat) := Fin n → V

def extend (a : Assignment V n) (x : V) : Assignment V (n + 1) :=
  Fin.lastCases x a

def initial (a : Assignment V (n + 1)) : Assignment V n := fun i => a i.castSucc

@[simp] theorem initial_extend (a : Assignment V n) (x : V) :
    initial (extend a x) = a := by
  funext i
  simp [initial, extend]

@[simp] theorem last_extend (a : Assignment V n) (x : V) :
    extend a x (Fin.last n) = x := Fin.lastCases_last

@[simp] theorem extend_initial (a : Assignment V (n + 1)) :
    extend (initial a) (a (Fin.last n)) = a := by
  funext i
  exact Fin.lastCases Fin.lastCases_last (fun j => Fin.lastCases_castSucc j) i

/-- A range may use any ordered list of previously introduced occurrences.
    A repeated occurrence is a separate read. The carrier includes multiplicity. -/
structure Domain (V : Type) (n : Nat) where
  reads : List (Fin n)
  carrier : V → Prop
  range : List V → V → Prop

inductive Scope (V : Type) : Nat → Type 1 where
  | empty : Scope V 0
  | snoc : Scope V n → Domain V n → Scope V (n + 1)

/-- A relation-valued declaration over an Alloy carrier and dependent range. -/
def relationDomain (reads : List (Fin n)) (card : Multiplicity) (carrier : Rel Atom)
    (range : List (Rel Atom) → Rel Atom) : Domain (Rel Atom) n :=
  ⟨reads, admits card carrier, fun vs candidate => subset candidate (range vs)⟩

theorem relation_domain_exact (card : Multiplicity) (nonexact : card ≠ .exactly)
    (carrier range value : Rel Atom) (within : subset range carrier) :
    admits card range value ↔ admits card carrier value ∧ subset value range := by
  have compose (h : subset value range) : subset value carrier := fun x hx => within x (h x hx)
  cases card <;> simp_all [admits] <;> grind

def nested (q : Quantifier) : {n : Nat} → Scope V n → (Assignment V n → Prop) → Prop
  | _, .empty, body => body Fin.elim0
  | _, .snoc prior d, body => nested q prior fun a =>
      quantify q (fun x => d.carrier x ∧ d.range (d.reads.map a) x) (fun x => body (extend a x))

/-- At the matrix boundary each guarded coordinate retains both its issuer and all reads. -/
structure Guard (V I : Type) where
  slot : I
  reads : List I
  carrier : V → Prop
  range : List V → V → Prop

def Guard.reindex (f : I → J) (g : Guard V I) : Guard V J :=
  ⟨f g.slot, g.reads.map f, g.carrier, g.range⟩

def Guard.holds (g : Guard V I) (a : I → V) : Prop :=
  g.carrier (a g.slot) ∧ g.range (g.reads.map a) (a g.slot)

theorem Guard.holds_reindex (g : Guard V I) (f : I → J) (a : J → V) :
    (g.reindex f).holds a ↔ g.holds (a ∘ f) := by
  simp [Guard.holds, Guard.reindex, List.map_map, Function.comp_def]

def guards : {n : Nat} → Scope V n → List (Guard V (Fin n))
  | _, .empty => []
  | n + 1, .snoc prior d => (guards prior).map (Guard.reindex Fin.castSucc) ++
      [⟨Fin.last n, d.reads.map Fin.castSucc, d.carrier, d.range⟩]

theorem all_original_slots (s : Scope V n) : (guards s).map Guard.slot = List.ofFn id := by
  induction s with
  | empty => simp [guards]
  | @snoc k prior d ih =>
    rw [List.ofFn_succ_last]
    simp only [guards, List.map_append, List.map_map, List.map_cons, List.map_nil, id_eq]
    congr 1
    change (guards prior).map (Fin.castSucc ∘ Guard.slot) = _
    rw [← List.map_map, ih, List.map_ofFn]
    rfl

theorem original_reads_earlier (s : Scope V n) (g : Guard V (Fin n)) (hg : g ∈ guards s) :
    ∀ i ∈ g.reads, i < g.slot := by
  induction s with
  | empty => simp [guards] at hg
  | @snoc k prior d ih =>
    simp only [guards, List.mem_append, List.mem_map, List.mem_singleton] at hg
    rcases hg with ⟨g', member, rfl⟩ | rfl
    · intro i hi
      obtain ⟨j, hj, rfl⟩ := List.mem_map.mp hi
      exact ih g' member j hj
    · intro i hi
      obtain ⟨j, _, rfl⟩ := List.mem_map.mp hi
      exact Fin.castSucc_lt_last j

def valid (s : Scope V n) (a : Assignment V n) : Prop := ∀ g ∈ guards s, g.holds a

theorem valid_snoc (prior : Scope V n) (d : Domain V n) (a : Assignment V (n + 1)) :
    valid (.snoc prior d) a ↔ valid prior (initial a) ∧
      d.carrier (a (Fin.last n)) ∧ d.range (d.reads.map (initial a)) (a (Fin.last n)) := by
  simp only [valid, guards, List.forall_mem_append, List.forall_mem_map,
    List.forall_mem_singleton, Guard.holds_reindex]
  simp only [Guard.holds, List.map_map]
  rfl

/-- Flatten the source telescope by induction on its width. No value or nonempty range is assumed. -/
theorem flatten (q : Quantifier) (s : Scope V n) (body : Assignment V n → Prop) :
    nested q s body ↔ quantify q (valid s) body := by
  induction s with
  | empty =>
    have uniq (a : Assignment V 0) : a = Fin.elim0 := by funext i; exact Fin.elim0 i
    cases q <;> simp [nested, quantify, valid, guards]
    · exact ⟨fun h a => uniq a ▸ h, fun h => h Fin.elim0⟩
    · exact ⟨fun h => ⟨Fin.elim0, h⟩, fun ⟨a,h⟩ => uniq a ▸ h⟩
  | @snoc k prior d ih =>
    rw [nested, ih]
    cases q
    · constructor
      · intro h a ha
        obtain ⟨hp,hx⟩ := (valid_snoc prior d a).mp ha
        simpa using h (initial a) hp (a (Fin.last k)) hx
      · intro h a ha x hx
        exact h (extend a x) ((valid_snoc _ _ _).mpr (by simpa using And.intro ha hx))
    · constructor
      · rintro ⟨a,ha,x,hx,hb⟩
        exact ⟨extend a x, (valid_snoc _ _ _).mpr (by simpa using And.intro ha hx), hb⟩
      · rintro ⟨a,ha,hb⟩
        obtain ⟨hp,hx⟩ := (valid_snoc prior d a).mp ha
        exact ⟨initial a, hp, a (Fin.last k), hx, by simpa using hb⟩

/-- A projected tuple order over exactly the N source slots. -/
structure Order (n : Nat) where
  toCoord : Fin n → Fin n
  toSource : Fin n → Fin n
  recover : Function.LeftInverse toSource toCoord
  cover : Function.RightInverse toSource toCoord

def project (q : Quantifier) (p : Order n) (s : Scope V n) (body : Assignment V n → Prop) : Prop :=
  let gs := (guards s).map (Guard.reindex p.toCoord)
  quantify q (fun a => ∀ g ∈ gs, g.carrier (a g.slot)) fun a =>
    let ranges := ∀ g ∈ gs, g.range (g.reads.map a) (a g.slot)
    match q with
    | .all => ranges → body (a ∘ p.toCoord)
    | .some => ranges ∧ body (a ∘ p.toCoord)

theorem projected_guards (p : Order n) (s : Scope V n) (a : Assignment V n) :
    ((∀ g ∈ (guards s).map (Guard.reindex p.toCoord), g.carrier (a g.slot)) ∧
     (∀ g ∈ (guards s).map (Guard.reindex p.toCoord), g.range (g.reads.map a) (a g.slot))) ↔
      valid s (a ∘ p.toCoord) := by
  simp [valid, Guard.holds, Guard.reindex, List.map_map, Function.comp_def]
  grind

/-- Moving a coordinate transports its guard, ordered owner reads and body environment.
    This equivalence changes neither source declaration order nor quantifier polarity. -/
theorem projected_telescope (q : Quantifier) (p : Order n) (s : Scope V n)
    (body : Assignment V n → Prop) : nested q s body ↔ project q p s body := by
  have inverse (a : Assignment V n) : ((a ∘ p.toSource) ∘ p.toCoord) = a := by
    funext i; exact congrArg a (p.recover i)
  rw [flatten]
  cases q <;> simp only [project, quantify]
  · constructor
    · intro h a ca ranges
      exact h _ ((projected_guards p s a).mp ⟨ca,ranges⟩)
    · intro h a ha
      have guardsOK := (projected_guards p s (a ∘ p.toSource)).mpr (by rwa [inverse])
      simpa only [inverse] using h (a ∘ p.toSource) guardsOK.1 guardsOK.2
  · constructor
    · rintro ⟨a,ha,hb⟩
      have guardsOK := (projected_guards p s (a ∘ p.toSource)).mpr (by rwa [inverse])
      exact ⟨a ∘ p.toSource, guardsOK.1, guardsOK.2, by rwa [inverse]⟩
    · rintro ⟨a,hc,hr,hb⟩
      exact ⟨a ∘ p.toCoord, (projected_guards p s a).mp ⟨hc,hr⟩, hb⟩

/-- A second directly nested scope starts with the actual prefix assignment.
    Subsequent ranges may read both prefix slots and previous suffix slots. -/
inductive Segment (V : Type) (start : Nat) : Nat → Type 1 where
  | stop : Segment V start start
  | snoc : Segment V start k → Domain V k → Segment V start (k+1)

def attach (before : Scope V start) : Segment V start finish → Scope V finish
  | .stop => before
  | .snoc prior d => .snoc (attach before prior) d

def continueAt (q : Quantifier) : Segment V start finish →
    (Assignment V finish → Prop) → Assignment V start → Prop
  | .stop, body => body
  | .snoc prior d, body => continueAt q prior fun a =>
      quantify q (fun x => d.carrier x ∧ d.range (d.reads.map a) x) (fun x => body (extend a x))

theorem nested_attach (q : Quantifier) (before : Scope V start) (after : Segment V start finish)
    (body : Assignment V finish → Prop) :
    nested q (attach before after) body = nested q before (continueAt q after body) := by
  induction after with
  | stop => rfl
  | snoc prior d ih => exact ih _

theorem directly_nested_projection (q : Quantifier) (before : Scope V start)
    (after : Segment V start finish) (p : Order finish) (body : Assignment V finish → Prop) :
    nested q before (continueAt q after body) ↔ project q p (attach before after) body := by
  rw [← nested_attach]
  exact projected_telescope q p _ body

/-- A nondisjoint grouped declaration evaluates its common domain in the
    enclosing environment. Each member is a separate slot over that same domain. -/
def sharedRange (D : V → Prop) : (k : Nat) → Scope V k
  | 0 => .empty
  | k + 1 => .snoc (sharedRange D k) ⟨[], D, fun _ _ => True⟩

theorem valid_shared_range (D : V → Prop) (a : Assignment V k) :
    valid (sharedRange D k) a ↔ ∀ i, D (a i) := by
  induction k with
  | zero => simp [sharedRange,valid,guards]
  | succ k ih =>
    simp only [sharedRange, valid_snoc, ih, and_true]
    exact ⟨fun ⟨hs,h⟩ i => Fin.lastCases h hs i, fun hs => ⟨fun i => hs i.castSucc,hs (Fin.last k)⟩⟩

/-- At each assignment of the outer telescope, K grouped members are exactly
    the tuples satisfying all K copies of their common *dependent* range. -/
theorem grouped_body (q : Quantifier) (s : Scope V n) (p : Order n)
    (D : Assignment V n → V → Prop) (P : Assignment V n → Assignment V k → Prop) :
    nested q s (fun a => nested q (sharedRange (D a) k) (P a)) ↔
      project q p s (fun a => quantify q (fun t => ∀ i, D a (t i)) (P a)) := by
  have atGroup (a : Assignment V n) :
      nested q (sharedRange (D a) k) (P a) = quantify q (fun t => ∀ i, D a (t i)) (P a) := by
    rw [propext (flatten ..)]
    congr 1
    funext t; exact propext (valid_shared_range ..)
  simp only [atGroup]
  exact projected_telescope ..

/-- A retained local unique-existence binder may still read the transported
    outer assignment; the local witness and its equality test keep their scope. -/
theorem local_unique_body (q : Quantifier) (s : Scope V n) (p : Order n)
    (P : Assignment V n → H → Prop) :
    nested q s (fun a => ∃ x, P a x ∧ ∀ y, P a y → y = x) ↔
      project q p s (fun a => ∃ x, P a x ∧ ∀ y, P a y → y = x) :=
  projected_telescope ..

#print axioms grouped_body
#print axioms local_unique_body
#print axioms directly_nested_projection
#print axioms relation_domain_exact
#print axioms all_original_slots
#print axioms original_reads_earlier
#print axioms flatten
#print axioms projected_telescope

end DependentCoScope
