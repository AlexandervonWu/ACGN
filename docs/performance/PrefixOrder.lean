import Std

/-! Short-circuit lexicographic comparison of permutations of independent
    declarations. The carrier includes each candidate's complete provenance.
    Selection only observes the declaration order and the body comparator. -/
namespace PrefixOrder

variable {α Label Domain : Type}

def lex (cmp : α → α → Ordering) : List α → List α → Ordering
  | [], [] => .eq
  | [], _ :: _ => .lt
  | _ :: _, [] => .gt
  | a :: xs, b :: ys =>
    match cmp a b with
    | .eq => lex cmp xs ys
    | result => result

def field (name : Label → Label → Ordering) (domain : Domain → Domain → Ordering)
    (a b : Label × Domain) : Ordering :=
  match name a.1 b.1 with
  | .eq => domain a.2 b.2
  | result => result

/-- After sorting by distinct target labels, removing the same ordered
    labels from the two sequences preserves the entire comparison. -/
theorem same_labels (name : Label → Label → Ordering) (refl : ∀ x, name x x = .eq)
    (domain : Domain → Domain → Ordering) (labels : List Label)
    (xs ys : List Domain) (hx : xs.length = labels.length)
    (hy : ys.length = labels.length) :
    lex (field name domain) (labels.zip xs) (labels.zip ys) = lex domain xs ys := by
  induction labels generalizing xs ys with
  | nil => simp_all [lex]
  | cons label labels ih =>
    cases xs <;> cases ys <;> simp_all only [List.length_cons, List.length_nil,
      Nat.succ.injEq, Nat.zero_ne_add_one, List.zip_cons_cons]
    simp only [lex, field, refl]
    rw [ih _ _ hx hy]

/-- No suffix can reverse a strict decision on equal-length prefixes. -/
theorem decisive (cmp : α → α → Ordering) (xs ys a b : List α)
    (sameLength : xs.length = ys.length) (worse : lex cmp xs ys = .gt) :
    lex cmp (xs ++ a) (ys ++ b) = .gt := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all [lex]
  | cons x xs ih =>
    cases ys with
    | nil => simp at sameLength
    | cons y ys =>
      simp only [List.length_cons, Nat.succ.injEq] at sameLength
      cases h : cmp x y <;> simp_all [lex]

variable {Candidate : Type}

def choose (cmp : Candidate → Candidate → Ordering) (inc next : Candidate) :=
  if cmp next inc = .lt then next else inc

/-- The entire first winning object is preserved, even if the comparator is
    non-injective and records with identical values have distinct evidence.
    The list is arbitrary, so this also holds for any finite capped prefix. -/
theorem stable_winner (cmp : Candidate → Candidate → Ordering)
    (reject : Candidate → Candidate → Bool)
    (sound : ∀ next inc, reject next inc = true → cmp next inc = .gt)
    (first : Candidate) (candidates : List Candidate) :
    candidates.foldl (fun inc next =>
      if reject next inc then inc else choose cmp inc next) first =
    candidates.foldl (choose cmp) first := by
  induction candidates generalizing first with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.foldl_cons]
    cases h : reject x first with
    | false => exact ih _
    | true =>
      rw [ih]
      simp [choose, sound x first h]

end PrefixOrder

namespace PrefixOrder
variable {α : Type}

/-- If every remaining operand is strictly larger, no commutative ordering
    can improve the current best. -/
theorem allGreater (cmp : α → α → Ordering) (x y : α) (xs ys zs : List α)
    (all : ∀ a ∈ zs, cmp a y = .gt)
    (perm : zs.Perm (x :: xs)) :
    lex cmp (x :: xs) (y :: ys) = .gt := by
  have member : x ∈ zs := perm.mem_iff.mpr (by simp)
  simp [lex, all x member]

/-- Otherwise strip a single matching occurrence. Every possible ordering
    with a tied first operand has a permutation of exactly the same remainder.
    Smaller or unknown operands do not meet the premise. -/
theorem stripMatch (cmp : α → α → Ordering)
    (x y : α) (xs ys rest : List α)
    (ge : ∀ a ∈ y :: rest, a = y ∨ cmp a y = .gt)
    (perm : (y :: rest).Perm (x :: xs))
    (tail : ∀ zs, rest.Perm zs → lex cmp zs ys = .gt)
    (refl : ∀ a, cmp a a = .eq) :
    lex cmp (x :: xs) (y :: ys) = .gt := by
  rcases ge x (perm.mem_iff.mpr (by simp)) with rfl | gt
  · simp [lex, refl, tail xs (List.Perm.cons_inv perm)]
  · simp [lex, gt]

end PrefixOrder

namespace PrefixOrder

variable {Label Tag Domain Block Ordinal Operand : Type}

/-- A block owns its exact type. Permuting ordinals inside blocks cannot
    change the type of a target, even for a singleton or an empty type tag. -/
theorem target_type (owner : Block → Tag)
    (a b : Block × Ordinal) (s t : Tag)
    (ha : s = owner a.1) (hb : t = owner b.1) (same : a = b) : s = t := by
  rw [ha, hb, same]

/-- A renamed variable leaf keeps its type. Its key uses the target name
    first, even when the source types would order in the other direction. -/
theorem projected_leaf (name : Label → Label → Ordering) (tag : Tag → Tag → Ordering)
    (a b : Label) (s t : Tag) :
    field name tag (a, s) (b, t) =
      if name a b = .eq then tag s t else name a b := by
  cases h : name a b <;> simp [field, h]

abbrev Decl (Label Tag Domain : Type) := (Label × Tag) × Domain

/-- A complete assignment of distinct labels to the incumbent positions,
    checked for the same type at each target. No constraint on the payload
    domains, which may differ even within a single type partition. -/
structure Aligned (before : Label → Label → Prop)
    (xs ys : List (Decl Label Tag Domain)) : Prop where
  orderedX : (xs.map (fun d => d.1.1)).Pairwise before
  orderedY : (ys.map (fun d => d.1.1)).Pairwise before
  targets : (xs.map (fun d => d.1.1)).Perm (ys.map (fun d => d.1.1))
  types : ∀ x ∈ xs, ∀ y ∈ ys, x.1.1 = y.1.1 → x.1.2 = y.1.2

/-- Each traversal uses the same label inventory. Even if declarations
    move, the tag at a given target is fixed by its owning block. Sorting
    and the label inventory do not require a common tag for all slots. -/
theorem Aligned.of_partitions {before : Label → Label → Prop}
    (encode : Block × Ordinal → Label) (unique : ∀ i j, encode i = encode j → i = j)
    (owner : Block → Tag) (targets : List (Block × Ordinal))
    {xs ys : List (Decl Label Tag Domain)}
    (sx : (xs.map (fun d => d.1.1)).Pairwise before)
    (sy : (ys.map (fun d => d.1.1)).Pairwise before)
    (px : (xs.map Prod.fst).Perm (targets.map (fun t => (encode t, owner t.1))))
    (py : (ys.map Prod.fst).Perm (targets.map (fun t => (encode t, owner t.1)))) :
    Aligned before xs ys := by
  refine ⟨sx, sy, ?_, ?_⟩
  · simpa [Function.comp_def] using (px.trans py.symm).map Prod.fst
  · intro x hx y hy same
    obtain ⟨a, _, ha⟩ := List.mem_map.mp (px.mem_iff.mp (List.mem_map.mpr ⟨x, hx, rfl⟩))
    obtain ⟨b, _, hb⟩ := List.mem_map.mp (py.mem_iff.mp (List.mem_map.mpr ⟨y, hy, rfl⟩))
    exact target_type owner a b _ _ (congrArg Prod.snd ha.symm) (congrArg Prod.snd hb.symm)
      (unique a b ((congrArg Prod.fst ha).trans (same.trans (congrArg Prod.fst hb.symm))))

theorem Aligned.keys {before : Label → Label → Prop}
    (strict : ∀ a b, before a b → before b a → False)
    {xs ys : List (Decl Label Tag Domain)} (ok : Aligned before xs ys) :
    xs.map Prod.fst = ys.map Prod.fst := by
  have names := ok.targets.eq_of_pairwise
    (fun a b _ _ ab ba => (strict a b ab ba).elim) ok.orderedX ok.orderedY
  have tags := ok.types
  clear ok
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all
  | cons x xs ih =>
    cases ys with
    | nil => simp at names
    | cons y ys =>
      obtain ⟨first, rest⟩ := List.cons.inj names
      simp only [List.map_cons, List.cons.injEq]
      exact And.intro (Prod.ext first (tags x (by simp) y (by simp) first))
        (ih rest (fun a ha b hb => tags a (by simp [ha]) b (by simp [hb])))

/-- This is equality of the full declaration comparison, including ties.
    Sorting uses the actual order of labels, independent of how ordinals
    are encoded or how many type partitions there are. -/
theorem mixed_domains {before : Label → Label → Prop}
    (strict : ∀ a b, before a b → before b a → False)
    (name : Label → Label → Ordering) (nr : ∀ a, name a a = .eq)
    (tag : Tag → Tag → Ordering) (tr : ∀ a, tag a a = .eq)
    (domain : Domain → Domain → Ordering)
    {xs ys : List (Decl Label Tag Domain)} (ok : Aligned before xs ys) :
    lex (field (field name tag) domain) xs ys =
      lex domain (xs.map Prod.snd) (ys.map Prod.snd) := by
  have keys := ok.keys strict
  have len := congrArg List.length keys
  have h := same_labels (field name tag) (by intro k; simp [field, nr, tr])
    domain (xs.map Prod.fst) (xs.map Prod.snd) (ys.map Prod.snd)
    (by simp) (by simpa using len.symm)
  rw [← List.zip_of_prod (xs := xs) rfl rfl,
      ← List.zip_of_prod (xs := ys) keys.symm rfl] at h
  exact h

/-- Evidence produced by the unordered operand scan. A smaller or
    undecidable projection cannot be used to construct either case. -/
inductive OperandLoss (cmp : Operand → Operand → Ordering) :
    List Operand → List Operand → Prop where
  | worse {zs y ys} (nonempty : zs ≠ [])
      (all : ∀ a ∈ zs, cmp a y = .gt) : OperandLoss cmp zs (y :: ys)
  | matchOne {zs y ys rest} (remove : zs.Perm (y :: rest))
      (ge : ∀ a ∈ zs, a = y ∨ cmp a y = .gt)
      (tail : OperandLoss cmp rest ys) : OperandLoss cmp zs (y :: ys)

theorem OperandLoss.sound {cmp : Operand → Operand → Ordering}
    (refl : ∀ a, cmp a a = .eq) {zs ys : List Operand}
    (loss : OperandLoss cmp zs ys) :
    ∀ xs, zs.Perm xs → lex cmp xs ys = .gt := by
  induction loss with
  | worse ne all =>
    intro xs p
    cases xs with
    | nil => exact (ne (List.Perm.eq_nil p)).elim
    | cons x xs => exact allGreater cmp _ _ _ _ _ all p
  | matchOne remove ge _ ih =>
    intro xs p
    have q := remove.symm.trans p
    cases xs with
    | nil => simp at q
    | cons x xs =>
      exact stripMatch cmp _ _ _ _ _ (fun a ha => ge a (remove.mem_iff.mpr ha))
        q ih refl

/-- Composition with stable_winner. The model admits arbitrary metadata on
    each candidate. The sorted body can be ANY permutation of its operands.
    Uniform blocks are included as the constant-tag case. -/
theorem mixed_winner {C : Type}
    {before : Label → Label → Prop} (strict : ∀ a b, before a b → before b a → False)
    (name : Label → Label → Ordering) (nr : ∀ a, name a a = .eq)
    (tag : Tag → Tag → Ordering) (tr : ∀ a, tag a a = .eq)
    (domain : Domain → Domain → Ordering)
    (op : Operand → Operand → Ordering) (opr : ∀ a, op a a = .eq)
    (decls : C → List (Decl Label Tag Domain)) (raw body : C → List Operand)
    (sorted : ∀ x, (raw x).Perm (body x))
    (cmp : C → C → Ordering) (reject : C → C → Bool)
    (order : ∀ x y, Aligned before (decls x) (decls y) →
      cmp x y = match lex (field (field name tag) domain) (decls x) (decls y) with
        | .eq => lex op (body x) (body y)
        | c => c)
    (evidence : ∀ x y, reject x y = true →
      Aligned before (decls x) (decls y) ∧
      (let d := lex domain ((decls x).map Prod.snd) ((decls y).map Prod.snd)
       d = .gt ∨ (d = .eq ∧ OperandLoss op (raw x) (body y))))
    (first : C) (candidates : List C) :
    candidates.foldl (fun inc next =>
      if reject next inc then inc else choose cmp inc next) first =
    candidates.foldl (choose cmp) first := by
  apply stable_winner
  intro x y rejectXY
  obtain ⟨ok, why⟩ := evidence x y rejectXY
  rw [order x y ok, mixed_domains strict name nr tag tr domain ok]
  rcases why with gt | ⟨eq, loss⟩
  · rw [gt]
  · rw [eq]
    exact loss.sound opr _ (sorted x)

end PrefixOrder

namespace PrefixOrder

/-- The first visit has no incumbent. A singleton stream needs no pruning
    state. Otherwise initialize the bound from the exact first object before
    inspecting the next visit, even if later values can tie the first. -/
def delayed {C State : Type} (start : C → State) (step : State → C → State)
    (winner : State → C) : List C → Option C
  | [] => none
  | [a] => some a
  | a :: b :: rest => some (winner ((b :: rest).foldl step (start a)))

/-- The state is arbitrary. Its invariant need only hold for states reachable
    by an initialized scan. This includes a permanently disabled bound. -/
theorem delayed_refines {C State : Type}
    (cmp : C → C → Ordering) (start : C → State)
    (step : State → C → State) (winner : State → C)
    (valid : State → Prop)
    (init : ∀ a, valid (start a) ∧ winner (start a) = a)
    (preserve : ∀ s x, valid s →
      valid (step s x) ∧ winner (step s x) = choose cmp (winner s) x)
    (visits : List C) :
    delayed start step winner visits =
      match visits with
      | [] => none
      | a :: rest => some (rest.foldl (choose cmp) a) := by
  have scan (xs : List C) (s : State) (hs : valid s) :
      winner (xs.foldl step s) = xs.foldl (choose cmp) (winner s) := by
    induction xs generalizing s with
    | nil => rfl
    | cons x xs ih =>
      obtain ⟨next, view⟩ := preserve s x hs
      rw [List.foldl_cons, ih _ next, view, List.foldl_cons]
  match visits with
  | [] => rfl
  | [_] => rfl
  | a :: b :: rest =>
    rw [delayed, scan _ _ (init a).1, (init a).2]

/-- A sound rejection is an identity step. Building or declining the
    bound just before the second visit therefore gives the same complete
    object on every finite stream, including the empty and singleton cases. -/
theorem delayed_strict {C : Type}
    (cmp : C → C → Ordering) (reject : C → C → Bool)
    (sound : ∀ x a, reject x a = true → cmp x a = .gt) (xs : List C) :
    delayed id (fun a x => if reject x a then a else choose cmp a x) id xs =
      match xs with
      | [] => none
      | a :: rest => some (rest.foldl (choose cmp) a) := by
  apply delayed_refines cmp _ _ _ (fun _ => True) (by intro; exact ⟨trivial, rfl⟩)
  intro a x _
  cases h : reject x a with
  | false => exact ⟨trivial, rfl⟩
  | true => simp [choose, sound x a h]

end PrefixOrder

namespace PrefixOrder.Nested

/-! Structural values omit evidence. A tie must identify the very same
    structure, whereas the enclosing selection still carries its evidence.
    No comparison is inferred from an unavailable projection. -/
variable {T Key H : Type}

def Evidence (cmp : T → T → Ordering) (x y : T) (o : Ordering) : Prop :=
  (o = .eq ∧ x = y) ∨ (o = .gt ∧ cmp x y = .gt)

/-- Order of local slot keys, with the full structural value breaking ties.
    Equality of local keys alone does not authorize consuming an occurrence. -/
def sortedBy (key : T → Key) (kc : Key → Key → Ordering) (cmp : T → T → Ordering)
    (x y : T) : Prop :=
  field kc cmp (key x, x) (key y, y) ≠ .gt

theorem antisymm {key : T → Key} {kc : Key → Key → Ordering} {cmp : T → T → Ordering}
    (flip : ∀ a b, kc a b = .lt → kc b a = .gt)
    (tie : ∀ a b, kc a b = .eq → kc b a = .eq)
    (reverse : ∀ a b, cmp a b = .lt → cmp b a = .gt)
    (exactEq : ∀ a b, cmp a b = .eq → a = b)
    {x y : T} (xy : sortedBy key kc cmp x y) (yx : sortedBy key kc cmp y x) : x = y := by
  simp only [sortedBy, field] at xy yx
  cases h : kc (key x) (key y) with
  | gt => simp [h] at xy
  | lt => simp [flip _ _ h] at yx
  | eq =>
    simp only [h] at xy
    simp only [tie _ _ h] at yx
    cases c : cmp x y with
    | gt => exact (xy c).elim
    | lt => exact (yx (reverse _ _ c)).elim
    | eq => exact exactEq _ _ c

abbrev Test (T : Type) := T → T → Ordering → Prop

/-- A strict ordered decision needs only an equal prefix. -/
inductive InOrder (p : Test T) : List T → List T → Ordering → Prop where
  | empty : InOrder p [] [] .eq
  | worse {x y xs ys} (first : p x y .gt) : InOrder p (x :: xs) (y :: ys) .gt
  | step {x y xs ys o} (first : p x y .eq) (rest : InOrder p xs ys o) :
      InOrder p (x :: xs) (y :: ys) o

/-- A match removes exactly one occurrence. For strict loss every earlier
    row must also exclude a smaller child. An exact bag match alone can
    establish a tie irrespective of the order in which matches are found. -/
inductive Bag (p : Test T) : List T → List T → Ordering → Prop where
  | empty : Bag p [] [] .eq
  | worse {xs y ys} (ne : xs ≠ []) (all : ∀ x ∈ xs, p x y .gt) :
      Bag p xs (y :: ys) .gt
  | step {xs x y rest ys o}
      (remove : xs.Perm (x :: rest)) (one : p x y .eq)
      (safe : o = .gt → ∀ a ∈ xs, p a y .eq ∨ p a y .gt)
      (tail : Bag p rest ys o) : Bag p xs (y :: ys) o

theorem ordered_sound {cmp : T → T → Ordering} {p : Test T}
    (refl : ∀ a, cmp a a = .eq) (ih : ∀ x y o, p x y o → Evidence cmp x y o)
    {xs ys o} (run : InOrder p xs ys o) : Evidence (lex cmp) xs ys o := by
  induction run with
  | empty => exact .inl ⟨rfl,rfl⟩
  | worse first =>
    have h := ih _ _ _ first
    simp [Evidence] at h
    exact .inr ⟨rfl, by simp [lex,h]⟩
  | step first _ rest =>
    have h := ih _ _ _ first
    simp [Evidence] at h
    subst_vars
    simpa [Evidence,lex,refl] using rest

theorem bag_sound {cmp : T → T → Ordering} {p : Test T}
    (ih : ∀ x y o, p x y o → Evidence cmp x y o)
    {xs ys o} (run : Bag p xs ys o) :
    (o = .eq ∧ xs.Perm ys) ∨ (o = .gt ∧ OperandLoss cmp xs ys) := by
  induction run with
  | empty => exact .inl ⟨rfl,.nil⟩
  | worse ne all =>
    exact .inr ⟨rfl,.worse ne (fun x hx => by simpa [Evidence] using ih _ _ _ (all x hx))⟩
  | step remove one safe _ tail =>
    have same := ih _ _ _ one
    simp [Evidence] at same
    subst_vars
    rcases tail with ⟨eq,perm⟩ | ⟨gt,loss⟩
    · exact .inl ⟨eq,remove.trans (perm.cons _)⟩
    · refine .inr ⟨gt,.matchOne remove ?_ loss⟩
      intro a ha
      rcases safe gt a ha with h | h
      · left; simpa [Evidence] using ih _ _ _ h
      · right; simpa [Evidence] using ih _ _ _ h

/-- Only for exact matches do we need the two sorted orders to agree.
    A proven strict loss works for any permutation, even with repeated keys. -/
theorem reordered_sound {cmp : T → T → Ordering} {p : Test T} {before : T → T → Prop}
    (refl : ∀ a, cmp a a = .eq)
    (anti : ∀ a b, before a b → before b a → a = b)
    (ih : ∀ x y o, p x y o → Evidence cmp x y o)
    {raw xs ys o} (perm : raw.Perm xs) (sx : xs.Pairwise before)
    (sy : ys.Pairwise before) (run : Bag p raw ys o) :
    Evidence (lex cmp) xs ys o := by
  rcases bag_sound ih run with ⟨eq,same⟩ | ⟨gt,loss⟩
  · exact .inl ⟨eq,(perm.symm.trans same).eq_of_pairwise
        (fun a b _ _ => anti a b) sx sy⟩
  · exact .inr ⟨gt,loss.sound refl xs perm⟩

/-- The depth index bounds a derivation, not the arity or depth of terms.
    Children in raw order are the fully projected subtrees, before their
    parent orientation. The host supplies the actual sorted permutation.
    Headers include the projected atom, tag and arity. -/
def Projection (children : T → List T) (header : T → T → Ordering)
    (before : T → T → Prop) : Nat → Test T
  | 0 => fun _ _ _ => False
  | n+1 => fun x y o =>
    (o = .gt ∧ header x y = .gt) ∨
    (header x y = .eq ∧
      (InOrder (Projection children header before n) (children x) (children y) o ∨
       ∃ raw : List T, raw.Perm (children x) ∧ (children x).Pairwise before ∧
         (children y).Pairwise before ∧
         Bag (Projection children header before n) raw (children y) o))

theorem projection_sound (cmp header : T → T → Ordering) (children : T → List T)
    (before : T → T → Prop) (anti : ∀ a b, before a b → before b a → a = b)
    (refl : ∀ a, cmp a a = .eq) (exactEq : ∀ a b, cmp a b = .eq → a = b)
    (order : ∀ a b, cmp a b = match header a b with
      | .eq => lex cmp (children a) (children b)
      | c => c)
    (depth : Nat) (x y : T) (o : Ordering)
    (run : Projection children header before depth x y o) : Evidence cmp x y o := by
  induction depth generalizing x y o with
  | zero => exact False.elim run
  | succ n ih =>
    rcases run with ⟨gt,h⟩ | ⟨h,proof⟩
    · exact .inr ⟨gt,by rw [order x y, h]⟩
    have result : Evidence (lex cmp) (children x) (children y) o := by
      rcases proof with ordered | ⟨raw, perm, sx, sy, bag⟩
      · exact ordered_sound refl ih ordered
      · exact reordered_sound refl anti ih perm sx sy bag
    rcases result with ⟨eq,same⟩ | ⟨gt,loss⟩
    · refine .inl ⟨eq,exactEq x y ?_⟩
      rw [order x y,h,same]
      suffices ∀ xs, lex cmp xs xs = .eq from this _
      intro xs
      induction xs with
      | nil => rfl
      | cons a xs tail => simp [lex,refl,tail]
    · exact .inr ⟨gt,by rw [order x y,h]; exact loss⟩

/-- A strict projected body comparison after a tied declaration prefix
    preserves the complete first winner, even when evidence differs on ties.
    The first and second clauses cover the old domain and new body tests. -/
theorem winner {C : Type} (cmp : C → C → Ordering) (prefixCmp : C → C → Ordering)
    (body : C → T) (tc : T → T → Ordering) (test : Test T)
    (sound : ∀ x y o, test x y o → Evidence tc x y o)
    (order : ∀ a b, cmp a b = match prefixCmp a b with
      | .eq => tc (body a) (body b)
      | c => c)
    (reject : C → C → Bool) (proof : ∀ x y, reject x y = true →
      prefixCmp x y = .gt ∨ (prefixCmp x y = .eq ∧ test (body x) (body y) .gt))
    (xs : List C) :
    delayed id (fun a x => if reject x a then a else choose cmp a x) id xs =
      match xs with
      | [] => none
      | a :: rest => some (rest.foldl (choose cmp) a) := by
  apply delayed_strict
  intro x y h
  rw [order x y]
  rcases proof x y h with gt | ⟨eq,loss⟩
  · rw [gt]
  · simpa [Evidence,eq] using sound _ _ _ loss

end PrefixOrder.Nested

namespace PrefixOrder
variable {Label Tag Domain : Type}

/-- When the payload is a function of the exact partition, sorting target
labels gives one complete declaration prefix for the whole family. A type
alone is insufficient without the functional-dependency hypothesis. -/
theorem fixed_prefix {before : Label → Label → Prop}
    (strict : ∀ a b, before a b → before b a → False)
    (payload : Tag → Domain)
    {xs ys : List (Decl Label Tag Domain)}
    (ok : Aligned before xs ys)
    (left : ∀ x ∈ xs, x.2 = payload x.1.2)
    (right : ∀ y ∈ ys, y.2 = payload y.1.2) :
    xs = ys := by
  let build := fun p : Label × Tag => (p, payload p.2)
  have reconstruct (zs : List (Decl Label Tag Domain))
      (consistent : ∀ z ∈ zs, z.2 = payload z.1.2) :
      (zs.map Prod.fst).map build = zs := by
    rw [List.map_map]
    exact (List.map_congr_left (f := build ∘ Prod.fst) (g := id) (fun z hz => Prod.ext rfl (consistent z hz).symm)).trans (List.map_id _)
  exact (reconstruct xs left).symm.trans
    ((congrArg (List.map build) (ok.keys strict)).trans (reconstruct ys right))

/-- Any cached incumbent gives the exact same domain array. Even when
the winner changes, the full domain scan would proceed to the body. -/
theorem cached_domains {C : Type} {before : Label → Label → Prop}
    (strict : ∀ a b, before a b → before b a → False)
    (decls : C → List (Decl Label Tag Domain))
    (aligned : ∀ a b, Aligned before (decls a) (decls b))
    (payload : Tag → Domain)
    (fixed : ∀ a, ∀ x ∈ decls a, x.2 = payload x.1.2)
    (cmp : Domain → Domain → Ordering) (refl : ∀ x, cmp x x = .eq)
    (candidate incumbent cached : C) :
    let domains := fun c => (decls c).map Prod.snd
    domains candidate = domains cached ∧
      lex cmp (domains candidate) (domains incumbent) = .eq := by
  have eq (a b : C) := fixed_prefix strict payload (aligned a b) (fixed a) (fixed b)
  have self (xs : List Domain) : lex cmp xs xs = .eq := by
    induction xs with
    | nil => rfl
    | cons x xs ih => simp [lex, refl, ih]
  dsimp only
  exact ⟨congrArg (List.map Prod.snd) (eq candidate cached),
    by rw [eq candidate incumbent]; apply self⟩

end PrefixOrder
