import Std

/-! Two-pass domain construction, with arbitrary slot identities and values.
    A key contains the source child index and a relative site. [] denotes
    the domain request and longer paths can name any of its guarded JOINs.
    A body child has no domain sites or slots. The payload records lookup
    results for every resolved slot read by that domain. -/
namespace LocalDomainSchedule

abbrev Site := List Nat
abbrev Key := Nat × Site
abbrev Event (α : Type) := Key × List α

structure Child (Slot : Type) where
  sites : List Site
  reads : List Slot
  binds : List Slot
  licensed : Bool

variable {Slot α : Type} [DecidableEq Slot]

/-- Only the dependencies matter here. The adapter can impose extra syntactic
    and typing restrictions through licensed. -/
def early (d : Child Slot) (prior : List Slot) : Bool :=
  d.licensed && !d.reads.isEmpty && d.reads.all (fun x => decide (x ∉ prior))

/-- The context may change arbitrarily on the newly introduced slots.
    The caller supplies the semantic fact about lookup outside that set. -/
structure Scope (Slot α : Type) where
  outer : Slot → α
  atPrefix : List Slot → Slot → α
  stable : ∀ prior x, x ∉ prior → atPrefix prior x = outer x

def build (i : Nat) (d : Child Slot) (env : Slot → α) : List (Event α) :=
  d.sites.map (fun path => ((i, path), d.reads.map env))

theorem ambient_lookups (scope : Scope Slot α) (prior : List Slot) (d : Child Slot)
    (h : early d prior = true) :
    d.reads.map (scope.atPrefix prior) = d.reads.map scope.outer := by
  simp only [early, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  exact List.map_congr_left fun x hx => scope.stable prior x (h.2 x hx)

/-- Source order, constructing each domain in its lexical prefix. Grouped
    variables enter the prefix only after their common domain. -/
def lexical (scope : Scope Slot α) (i : Nat) (prior : List Slot) :
    List (Child Slot) → List (Event α)
  | [] => []
  | d :: ds => build i d (scope.atPrefix prior) ++
      lexical scope (i+1) (prior ++ d.binds) ds

/-- The first traversal returns both its events and one bit per child.
    An unlicensed or closed domain is left for the second traversal. -/
def firstPass (outer : Slot → α) (i : Nat) (prior : List Slot) :
    List (Child Slot) → List (Event α) × List Bool
  | [] => ([], [])
  | d :: ds =>
    let rest := firstPass outer (i+1) (prior ++ d.binds) ds
    let built := early d prior
    ((if built then build i d outer else []) ++ rest.1, built :: rest.2)

/-- An already built domain still contributes all of its bound slots. -/
def secondPass (scope : Scope Slot α) (i : Nat) (prior : List Slot) :
    List (Child Slot) → List Bool → List (Event α)
  | [], _ => []
  | d :: ds, mask =>
    (if mask.headD false then [] else build i d (scope.atPrefix prior)) ++
      secondPass scope (i+1) (prior ++ d.binds) ds mask.tail

def scheduled (scope : Scope Slot α) (i : Nat) (prior : List Slot) (ds : List (Child Slot)) :=
  let pass := firstPass scope.outer i prior ds
  pass.1 ++ secondPass scope i prior ds pass.2

/-- The split traversal preserves the entire multiset of requests, source
    sites and their resolved inputs, even if the inputs or terms coincide. -/
theorem schedule_perm (scope : Scope Slot α) (ds : List (Child Slot)) (i : Nat) (prior : List Slot) :
    (scheduled scope i prior ds).Perm (lexical scope i prior ds) := by
  induction ds generalizing i prior with
  | nil => simp [scheduled, firstPass, secondPass, lexical]
  | cons d ds ih =>
    have tail := ih (i+1) (prior ++ d.binds)
    unfold scheduled at *
    cases h : early d prior with
    | true =>
      have eq : build i d scope.outer = build i d (scope.atPrefix prior) := by
        simp only [build, ambient_lookups scope prior d h]
      simpa [firstPass, secondPass, lexical, h, List.append_assoc, ← eq] using
        tail.append_left (build i d scope.outer)
    | false =>
      let f := (firstPass scope.outer (i+1) (prior ++ d.binds) ds).1
      let b := build i d (scope.atPrefix prior)
      let r := secondPass scope (i+1) (prior ++ d.binds) ds
        (firstPass scope.outer (i+1) (prior ++ d.binds) ds).2
      have swap : (f ++ (b ++ r)).Perm (b ++ (f ++ r)) := by
        rw [← List.append_assoc, ← List.append_assoc]
        exact List.perm_append_comm.append_right r
      simpa [firstPass, secondPass, lexical, h, f, b, r] using
        swap.trans (tail.append_left b)

/-- Independent source inventory, without eligibility, context or memoization. -/
def inventory (i : Nat) : List (Child Slot) → List Key
  | [] => []
  | d :: ds => d.sites.map (fun p => (i,p)) ++ inventory (i+1) ds

omit [DecidableEq Slot] in
theorem lexical_keys (scope : Scope Slot α) (ds : List (Child Slot)) (i : Nat) (prior : List Slot) :
    (lexical scope i prior ds).map Prod.fst = inventory i ds := by
  induction ds generalizing i prior with
  | nil => rfl
  | cons d ds ih => simp [lexical, inventory, build, List.map_map, Function.comp_def, ih]

private theorem tag_sites {ι β : Type} (i : ι) (paths : List β) (h : paths.Nodup) :
    (paths.map (fun p => (i,p))).Nodup := by
  induction paths with
  | nil => simp
  | cons p ps ih =>
    rw [List.nodup_cons] at h
    simp [h.1, ih h.2]

omit [DecidableEq Slot] in
private theorem lower_bound (ds : List (Child Slot)) (i : Nat) (k : Key)
    (h : k ∈ inventory i ds) : i ≤ k.1 := by
  induction ds generalizing i with
  | nil => simp [inventory] at h
  | cons d ds ih =>
    rw [inventory, List.mem_append] at h
    rcases h with atHead | inTail
    · obtain ⟨p, _, rfl⟩ := List.mem_map.mp atHead
      exact Nat.le_refl i
    · exact Nat.le_trans (Nat.le_succ i) (ih (i+1) inTail)

omit [DecidableEq Slot] in
theorem inventory_nodup (i : Nat) (ds : List (Child Slot))
    (localPaths : ∀ d ∈ ds, d.sites.Nodup) : (inventory i ds).Nodup := by
  induction ds generalizing i with
  | nil => simp [inventory]
  | cons d ds ih =>
    rw [inventory, List.nodup_append]
    refine ⟨tag_sites i d.sites (localPaths d (by simp)),
      ih (i+1) (fun t ht => localPaths t (by simp [ht])), ?_⟩
    intro a ha b hb eq
    obtain ⟨p, _, rfl⟩ := List.mem_map.mp ha
    subst b
    exact Nat.not_succ_le_self i (lower_bound ds (i+1) (i,p) hb)

/-- Each expected site occurs once and foreign sites never occur. Uniqueness
    is required only inside an individual source subtree. Equal relative
    paths in different declarations are explicitly permitted. -/
theorem exact_coverage (scope : Scope Slot α) (ds : List (Child Slot)) (i : Nat)
    (prior : List Slot) (localPaths : ∀ d ∈ ds, d.sites.Nodup) (k : Key) :
    ((scheduled scope i prior ds).map Prod.fst).count k =
      if k ∈ inventory i ds then 1 else 0 := by
  rw [((schedule_perm scope ds i prior).map Prod.fst).count_eq,
      lexical_keys, (inventory_nodup i ds localPaths).count]

/-- A binder occurrence can be named by its phase and full path, including
    enclosing binders. Distinct occurrences may have identical domains,
    coordinates and relative JOIN paths. Each has its own frame. -/
structure Block (Owner Slot α : Type) where
  owner : Owner
  scope : Scope Slot α
  children : List (Child Slot)

variable {Owner : Type}

def scopedEvents (b : Block Owner Slot α) :=
  (scheduled b.scope 0 [] b.children).map (fun e => ((b.owner, e.1), e.2))

def scopedKeys (b : Block Owner Slot α) :=
  (inventory 0 b.children).map (fun key => (b.owner, key))

/-- Any deterministic interpretation of the source site and its resolved
    operands is preserved, without fixing the domain language or arity. -/
theorem interpreted_schedule {β : Type} (blocks : List (Block Owner Slot α))
    (interpret : Owner × Key → List α → β) :
    ((blocks.flatMap scopedEvents).map (fun e => interpret e.1 e.2)).Perm
      (blocks.flatMap (fun b => (lexical b.scope 0 [] b.children).map
        (fun e => interpret (b.owner, e.1) e.2))) := by
  induction blocks with
  | nil => simp
  | cons b bs ih =>
    simp only [List.flatMap_cons, List.map_append]
    refine List.Perm.append ?_ ih
    simpa only [scopedEvents, List.map_map, Function.comp_def] using
      (schedule_perm b.scope b.children 0 []).map (fun e => interpret (b.owner, e.1) e.2)

theorem scoped_keys_perm (blocks : List (Block Owner Slot α)) :
    ((blocks.flatMap scopedEvents).map Prod.fst).Perm (blocks.flatMap scopedKeys) := by
  induction blocks with
  | nil => simp
  | cons b bs ih =>
    simp only [List.flatMap_cons, List.map_append]
    refine List.Perm.append ?_ ih
    have h := (schedule_perm b.scope b.children 0 []).map Prod.fst
    rw [lexical_keys] at h
    simpa only [scopedKeys, scopedEvents, List.map_map, Function.comp_def] using
      h.map (fun k => (b.owner,k))

omit [DecidableEq Slot] in
theorem scoped_inventory_nodup (blocks : List (Block Owner Slot α))
    (owners : (blocks.map Block.owner).Nodup)
    (paths : ∀ b ∈ blocks, ∀ d ∈ b.children, d.sites.Nodup) :
    (blocks.flatMap scopedKeys).Nodup := by
  induction blocks with
  | nil => simp
  | cons b bs ih =>
    rw [List.map_cons, List.nodup_cons] at owners
    rw [List.flatMap_cons, List.nodup_append]
    refine ⟨tag_sites b.owner _ (inventory_nodup _ _ (paths b (by simp))),
      ih owners.2 (fun t ht => paths t (by simp [ht])), ?_⟩
    intro a ha c hc eq
    obtain ⟨_, _, rfl⟩ := List.mem_map.mp ha
    obtain ⟨t, ht, hmem⟩ := List.mem_flatMap.mp hc
    obtain ⟨_, _, rfl⟩ := List.mem_map.mp hmem
    exact owners.1 (List.mem_map.mpr ⟨t,ht,(congrArg Prod.fst eq).symm⟩)

/-- Composition over any number of scopes, including nested ones. The owner
    requirement concerns the original binder tree only. No condition is
    imposed on disjointness of term values, variables or shared ports. -/
theorem scoped_exact_coverage [DecidableEq Owner] (blocks : List (Block Owner Slot α))
    (owners : (blocks.map Block.owner).Nodup)
    (paths : ∀ b ∈ blocks, ∀ d ∈ b.children, d.sites.Nodup) (k : Owner × Key) :
    ((blocks.flatMap scopedEvents).map Prod.fst).count k =
      if k ∈ blocks.flatMap scopedKeys then 1 else 0 := by
  rw [(scoped_keys_perm blocks).count_eq, (scoped_inventory_nodup blocks owners paths).count]

#print axioms ambient_lookups
#print axioms schedule_perm
#print axioms inventory_nodup
#print axioms exact_coverage
#print axioms interpreted_schedule
#print axioms scoped_keys_perm
#print axioms scoped_inventory_nodup
#print axioms scoped_exact_coverage
end LocalDomainSchedule
