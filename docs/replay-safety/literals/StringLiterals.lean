import Std

/-!
  A parser supplies a decoded payload, an occurrence and a sort. The source
  printer quotes that payload. The structural operator alphabet also excludes
  whitespace, so the typed label uses fixed-width hex units. The repair
  comparison keeps the quoted spelling on both sides.
-/
namespace ReplaySafety.StringLiterals

abbrev Unit16 := Fin 65536
abbrev Text := List Unit16
def quote : Unit16 := 34
def slash : Unit16 := 92
def lf : Unit16 := 10
def n : Unit16 := 110

/-- Escape the three characters recognized by the pinned Alloy lexer. -/
def escape : Text → Text
  | [] => []
  | c :: xs =>
    if c = quote then slash :: quote :: escape xs
    else if c = slash then slash :: slash :: escape xs
    else if c = lf then slash :: n :: escape xs
    else c :: escape xs

def spell (xs : Text) := quote :: (escape xs ++ [quote])

/-- Read up to the closing quote. Retain the exact unconsumed token stream. -/
def scan : Bool → Text → Option (Text × Text)
  | _, [] => none
  | true, c :: xs =>
    if c = quote ∨ c = slash ∨ c = n then
      (scan false xs).map fun (ys, tail) => ((if c = n then lf else c) :: ys, tail)
    else none
  | false, c :: xs =>
    if c = quote then some ([], xs)
    else if c = slash then scan true xs
    else (scan false xs).map fun (ys, tail) => (c :: ys, tail)

theorem scan_escape (xs tail : Text) :
    scan false (escape xs ++ quote :: tail) = some (xs, tail) := by
  have s : slash ≠ quote := by decide +revert
  have qn : quote ≠ n := by decide +revert
  have sn : slash ≠ n := by decide +revert
  induction xs with
  | nil => simp [escape, scan]
  | cons c xs ih =>
    by_cases hq : c = quote
    · subst c
      simp [escape, scan, s, qn, ih]
    by_cases hs : c = slash
    · subst c
      simp [escape, scan, s, sn, ih]
    by_cases hl : c = lf
    · subst c
      simp [escape, scan, hq, hs, s, ih]
    simp [escape, scan, hq, hs, hl, ih]

def parse : Text → Option (Text × Text)
  | [] => none
  | c :: rest => if c = quote then scan false rest else none

theorem reparse (xs tail : Text) : parse (spell xs ++ tail) = some (xs, tail) := by
  simp [spell, parse, scan_escape]

theorem spelling_injective {a b : Text} (h : spell a = spell b) : a = b := by
  have eq := congrArg (fun w => parse (w ++ [])) h
  change parse (spell a ++ []) = parse (spell b ++ []) at eq
  simpa only [reparse, Option.some.injEq, Prod.mk.injEq, and_true] using eq

/-- The sixteen visible digits are represented here by their numeric values.
The prefix of the operator is fixed and carries the literal sort. -/
def digits (x : Unit16) : List Nat :=
  [x.val / 4096, (x.val / 256) % 16, (x.val / 16) % 16, x.val % 16]

def hex : Text → List Nat
  | [] => []
  | c :: xs => digits c ++ hex xs

def unpack : List Nat → List Nat
  | a :: b :: c :: d :: rest => (4096*a + 256*b + 16*c + d) :: unpack rest
  | _ => []

theorem recover_units (xs : Text) : unpack (hex xs) = xs.map Fin.val := by
  induction xs with
  | nil => rfl
  | cons c xs ih =>
    simp only [hex, digits, List.cons_append, List.nil_append, unpack, ih, List.map_cons]
    congr 1
    omega

theorem valid_digits (xs : Text) : ∀ d ∈ hex xs, d < 16 := by
  induction xs with
  | nil => simp [hex]
  | cons c xs ih =>
    intro d hd
    simp only [hex, digits, List.mem_append, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with h | h
    · rcases h with h | h | h | h <;> omega
    exact ih d h

theorem hex_injective {a b : Text} (h : hex a = hex b) : a = b := by
  have eq := congrArg unpack h
  rw [recover_units, recover_units] at eq
  clear h
  induction a generalizing b with
  | nil => cases b <;> simp_all
  | cons x xs ih =>
    cases b with
    | nil => simp at eq
    | cons y ys =>
      simp only [List.map_cons, List.cons.injEq] at eq
      rw [Fin.ext eq.1, ih eq.2]

/-- Separate constructors prevent a digit-only payload or Boolean-looking
    source spelling from inheriting control or arithmetic semantics. -/
inductive Label where
  | stringRelation (digits : List Nat)
  | integer (i : Int)
  | truth (b : Bool)
  | other (id : Nat)
  deriving DecidableEq

def label (a : Text) := Label.stringRelation (hex (spell a))

theorem typed_iff (a b : Text) : label a = label b ↔ a = b := by
  constructor
  · intro h
    exact spelling_injective (hex_injective (Label.stringRelation.inj h))
  · exact congrArg label

theorem separation (a : Text) (i : Int) (b : Bool) (k : Nat) :
    label a ≠ .integer i ∧ label a ≠ .truth b ∧ label a ≠ .other k := by
  simp [label]

/-- The private occurrence table contains entries only for strings from the
    original sealed model. A mutable adapter cannot change the literal. -/
def admitted {Ω : Type} (issued : Ω → Option Text) (owner : Ω)
    (isUnaryString : Bool) (body : Text) : Option Label :=
  if isUnaryString ∧ issued owner = some body then some (label body) else none

theorem authority_iff {Ω : Type} (issued : Ω → Option Text) (owner : Ω)
    (ok : Bool) (current original : Text) :
    admitted issued owner ok current = some (label original) ↔
      ok = true ∧ issued owner = some original ∧ current = original := by
  by_cases h : current = original
  · subst current
    simp [admitted]
  simp [admitted, h, typed_iff]

/-- Same spelling iff same full typed key. One side observes the payload in
    a fast action and the other recovers it by lexing the printed source. -/
theorem replay_iff (a b : Text) :
    (spell a = spell b ↔ label a = label b) ∧
    (∀ tail, parse (spell a ++ tail) = some (b, tail) ↔ a = b) := by
  constructor
  · rw [typed_iff]
    exact ⟨spelling_injective, congrArg spell⟩
  · intro tail
    simp only [reparse, Option.some.injEq, Prod.mk.injEq, and_true]

/-- Interning requires equality of payloads, never equality of their hashes. -/
theorem intern_unique {Slot : Type} (lookup : Slot → Option Text)
    {slot : Slot} {a b : Text} (ha : lookup slot = some (spell a))
    (hb : lookup slot = some (spell b)) : a = b := by
  exact spelling_injective (Option.some.inj (ha.symm.trans hb))

/-- Contexts can inspect the entire ordered sequence, including repeated
    arguments. The consumer, result type and continuation are arbitrary. -/
theorem contextual_replay {α : Type} (use : List (Option (Text × Text)) → α)
    (args : List (Text × Text)) :
    use (args.map fun (body, tail) => parse (spell body ++ tail)) =
      use (args.map some) := by
  simp [reparse]

#print axioms contextual_replay
#print axioms replay_iff
#print axioms authority_iff
#print axioms separation
#print axioms valid_digits
#print axioms intern_unique
/-- Attaching a previously issued literal to a graph requires both an exact
    copy of its spelling and a parser-authenticated type from the same model. -/
def attach {Ω M : Type} [DecidableEq M] (issued : Ω → Option Text)
    (owner : Ω) (parser : M) (carrier : Option M) (isUnaryString : Bool)
    (payload spelling : Text) : Option Label :=
  if carrier = some parser ∧ spelling = spell payload then
    admitted issued owner isUnaryString payload
  else none

theorem attachment_iff {Ω M : Type} [DecidableEq M] (issued : Ω → Option Text)
    (owner : Ω) (parser : M) (carrier : Option M) (ok : Bool) (body spelling original : Text) :
    attach issued owner parser carrier ok body spelling = some (label original) ↔
    carrier = some parser ∧ spelling = spell original ∧ ok = true ∧
      issued owner = some original ∧ body = original := by
  simp only [attach]
  split <;> simp only [authority_iff, reduceCtorEq] <;> grind

/-- A quote at any position survives surrounding padding. This keeps
    untrusted text from becoming a literal when the ordinary printer trims
    whitespace or removes redundant parentheses. -/
theorem padded_spelling_has_quote (left body right : Text) :
    quote ∈ left ++ spell body ++ right := by
  simp [spell]

#print axioms attachment_iff
#print axioms padded_spelling_has_quote
end ReplaySafety.StringLiterals
