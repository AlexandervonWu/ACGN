import EscapeLawsV37

/- The rendered Alloy patterns and their propositions share the same constructors.
   A, B, C are relation variables. R is binary. X denotes a singleton.
   The Java side is responsible for extracting these parameters and guards. -/
namespace SideRules
open EscapeLawsV37

structure Term (β : Type) where
  code : String
  val : β

abbrev P := Term Prop
abbrev S (α : Type) := Term (Rel α)
abbrev R (α : Type) := Term (α → α → Prop)
variable {α : Type}

def binary (op : String) (f : β → γ → δ) (a : Term β) (b : Term γ) : Term δ :=
  ⟨"(" ++ a.code ++ " " ++ op ++ " " ++ b.code ++ ")", f a.val b.val⟩

def diff (a b : S α) := binary "-" Diff a b
def union (a b : S α) := binary "+" Union a b
def inter (a b : S α) := binary "&" Inter a b
def incl (a b : S α) := binary "in" Included a b
def eqSet (a b : S α) := binary "=" Equiv a b
def noneOf (a : S α) : P := ⟨"(no " ++ a.code ++ ")", Empty a.val⟩
def uniqueOf (a : S α) : P := ⟨"(one " ++ a.code ++ ")", One a.val⟩
def implies (p q : P) := binary "=>" (fun x y : Prop => x → y) p q
def neg (p : P) : P := ⟨"(not " ++ p.code ++ ")", ¬ p.val⟩
def mem (x : Term α) (a : S α) := binary "in" (fun y b => b y) x a
def absent (x : Term α) (a : S α) := binary "!in" (fun y b => ¬ b y) x a
def singleton (x : Term α) : S α := ⟨x.code, Single x.val⟩
def image (a : S α) (r : R α) := binary "." Image a r
def row (x : Term α) (r : R α) : S α := binary "." (fun y s => s y) x r
def edge (x y : Term α) (r : R α) : P :=
  ⟨"((" ++ x.code ++ " -> " ++ y.code ++ ") in " ++ r.code ++ ")", r.val x.val y.val⟩

-- A sample element only renders syntax. The meaning ranges over the full domain.
def allIn (a : S α) (x : Term α) (p : Term α → P) : P :=
  ⟨"(all " ++ x.code ++ " : " ++ a.code ++ " | " ++ (p x).code ++ ")",
   ∀ t, a.val t → (p ⟨x.code, t⟩).val⟩
def noIn (a : S α) (x : Term α) (p : Term α → P) : P :=
  ⟨"(no " ++ x.code ++ " : " ++ a.code ++ " | " ++ (p x).code ++ ")",
   ¬ ∃ t, a.val t ∧ (p ⟨x.code, t⟩).val⟩
def someIn (a : S α) (x : Term α) (p : Term α → P) : P :=
  ⟨"(some " ++ x.code ++ " : " ++ a.code ++ " | " ++ (p x).code ++ ")",
   ∃ t, a.val t ∧ (p ⟨x.code, t⟩).val⟩
def oneIn (a : S α) (x : Term α) (p : Term α → P) : P :=
  ⟨"(one " ++ x.code ++ " : " ++ a.code ++ " | " ++ (p x).code ++ ")",
   One fun t => a.val t ∧ (p ⟨x.code, t⟩).val⟩
def allPairs (a : S α) (x y : Term α) (p : Term α → Term α → P) (grouped : Bool) : P :=
  let decl := if grouped then x.code ++ ", " ++ y.code ++ " : " ++ a.code
              else x.code ++ " : " ++ a.code ++ ", " ++ y.code ++ " : " ++ a.code
  ⟨"(all " ++ decl ++ " | " ++ (p x y).code ++ ")",
   ∀ u, a.val u → ∀ v, a.val v → (p ⟨x.code,u⟩ ⟨y.code,v⟩).val⟩

/- A quantifier ranges over assignments, including whole tuples for joint
   declarations. Never replace uniqueness of a tuple by nested uniqueness. -/
theorem someCongr (a b : Rel α) (h : Equiv a b) : (∃ x, a x) ↔ ∃ x, b x :=
  ⟨fun ⟨x,hx⟩ => ⟨x, (h x).mp hx⟩, fun ⟨x,hx⟩ => ⟨x, (h x).mpr hx⟩⟩

theorem oneCongr (a b : Rel α) (h : Equiv a b) : One a ↔ One b := by
  constructor
  · rintro ⟨x, hx, uniq⟩
    exact ⟨x, (h x).mp hx, fun y hy => uniq y ((h y).mpr hy)⟩
  · rintro ⟨x, hx, uniq⟩
    exact ⟨x, (h x).mpr hx, fun y hy => uniq y ((h y).mp hy)⟩

theorem someIff (a : Rel α) : (∃ x, a x) ↔ ¬ Empty a := by
  constructor
  · exact fun ⟨x,t⟩ e => e x t
  · exact fun h => Classical.byContradiction fun n => h fun x t => n ⟨x,t⟩

-- A dropped intersection factor must contain all possible witnesses.
theorem dropDomain (a b : Rel α) (h : Included b a) : Equiv (Inter a b) b :=
  fun x => ⟨And.right, fun t => ⟨h x t,t⟩⟩

theorem witnessAnd (p q a b : Rel α) (hp : Equiv p a) (hq : Equiv q b) :
    Equiv (fun t => p t ∧ q t) (Inter a b) :=
  fun t => and_congr (hp t) (hq t)

theorem rowWitness (r : α → α → Prop) (x : α) :
    Equiv (fun y => r x y) (Image (Single x) r) := by
  intro y
  exact ⟨fun t => ⟨x, rfl, t⟩, fun ⟨z, hz, t⟩ => (show z = x from hz) ▸ t⟩

theorem colWitness (r : α → α → Prop) (y : α) :
    Equiv (fun x => r x y) (Image (Single y) (fun v u => r u v)) :=
  rowWitness (fun v u => r u v) y

theorem ternaryWitness (r : α → α → α → Prop) (x y : α) :
    Equiv (fun z => r x y z) (fun z => ∃ v, Single y v ∧ ∃ u, Single x u ∧ r u v z) := by
  intro z
  constructor
  · exact fun t => ⟨y,rfl,x,rfl,t⟩
  · rintro ⟨v,hv,u,hu,t⟩
    exact (show v = y from hv) ▸ (show u = x from hu) ▸ t

theorem someRestrictedImage (a b : Rel α) (r : α → α → Prop) :
    (∃ x, a x ∧ ¬ Empty (Inter b (r x))) ↔ ¬ Empty (Inter (Image a r) b) := by
  rw [← someIff]
  constructor
  · rintro ⟨x,ax,h⟩
    obtain ⟨y,by',xy⟩ := (someIff _).mpr h
    exact ⟨y,⟨x,ax,xy⟩,by'⟩
  · rintro ⟨y,⟨x,ax,xy⟩,by'⟩
    exact ⟨x,ax,(someIff _).mp ⟨y,by',xy⟩⟩

theorem someImage (a : Rel α) (r : α → α → Prop) :
    (∃ x, a x ∧ ¬ Empty (r x)) ↔ ¬ Empty (Image a r) := by
  rw [← someIff]
  constructor
  · rintro ⟨x,ax,h⟩
    obtain ⟨y,xy⟩ := (someIff _).mpr h
    exact ⟨y,x,ax,xy⟩
  · rintro ⟨y,x,ax,xy⟩
    exact ⟨x,ax,(someIff _).mp ⟨y,xy⟩⟩

theorem somePreimage (a b : Rel α) (r : α → α → Prop) :
    (∃ y, a y ∧ ¬ Empty (Inter b (fun x => r x y))) ↔ ¬ Empty (Inter (Image b r) a) := by
  rw [← someIff]
  constructor
  · rintro ⟨y,ay,h⟩
    obtain ⟨x,bx,xy⟩ := (someIff _).mpr h
    exact ⟨y,⟨x,bx,xy⟩,ay⟩
  · rintro ⟨y,⟨x,bx,xy⟩,ay⟩
    exact ⟨y,ay,(someIff _).mp ⟨x,bx,xy⟩⟩

theorem allSwap (a b : Rel α) (p : α → α → Prop) :
    (∀ x, a x → ∀ y, b y → p x y) ↔ (∀ y, b y → ∀ x, a x → p x y) :=
  ⟨fun h y by' x ax => h x ax y by', fun h x ax y by' => h y by' x ax⟩

-- An arrow constrains both endpoint types as well as row/column multiplicities.
def Endpoints (a b : Rel α) (r : α → α → Prop) := ∀ x y, r x y → a x ∧ b y
def Rows (a b : Rel α) (r : α → α → Prop) (mult : Rel α → Prop) :=
  ∀ x, a x → mult (Inter b (r x))
def Cols (a b : Rel α) (r : α → α → Prop) (mult : Rel α → Prop) :=
  ∀ y, b y → mult (Inter a (fun x => r x y))
def NonemptyRel (a : Rel α) := ¬ Empty a

theorem nonemptyCongr {p q : Rel α} (h : Equiv p q) :
    NonemptyRel p ↔ NonemptyRel q :=
  (someIff p).symm.trans ((someCongr p q h).trans (someIff q))

theorem arrowRows {a b : Rel α} {r : α → α → Prop} (h : Endpoints a b r)
    (m : Rel α → Prop) (congr : ∀ p q, Equiv p q → (m p ↔ m q)) :
    Rows a b r m ↔ ∀ x, a x → m (r x) := by
  have eq (x : α) := congr _ _ (dropDomain b (r x) fun y t => (h x y t).2)
  exact ⟨fun f x t => (eq x).mp (f x t), fun f x t => (eq x).mpr (f x t)⟩

theorem arrowCols {a b : Rel α} {r : α → α → Prop} (h : Endpoints a b r)
    (m : Rel α → Prop) (congr : ∀ p q, Equiv p q → (m p ↔ m q)) :
    Cols a b r m ↔ ∀ y, b y → m (fun x => r x y) :=
  arrowRows (r := fun y x => r x y) (fun y x t => (h x y t).symm) m congr

theorem removeBound {p q e : Prop} (h : e) (eq : p ↔ q) : (e ∧ p) ↔ q :=
  ⟨fun t => eq.mp t.2, fun t => ⟨h, eq.mpr t⟩⟩

theorem absentDiff (x : α) (a : Rel α) :
    (¬ a x) ↔ Equiv (Diff (Single x) a) (Single x) := by
  constructor
  · intro h y
    exact ⟨fun t => t.1, fun e => ⟨e, (show y = x from e).symm ▸ h⟩⟩
  · intro h
    exact ((h x).mpr rfl).2

theorem presentDiff (x : α) (a : Rel α) :
    a x ↔ ¬ Equiv (Diff (Single x) a) (Single x) := by
  rw [← absentDiff]
  exact ⟨fun h hn => hn h, Classical.byContradiction⟩

theorem unionIncluded (a b : Rel α) : Included a b ↔ Equiv (Union b a) b :=
  ⟨fun h x => ⟨fun t => t.elim id (h x), Or.inl⟩, fun h x t => (h x).mp (.inr t)⟩

theorem noDifference (a b : Rel α) : Included a b ↔ Empty (Diff a b) :=
  ⟨fun h x t => t.2 (h x t.1), fun h x t => Classical.byContradiction fun n => h x ⟨t,n⟩⟩

theorem disjointDiff (a b : Rel α) :
    (∀ x, a x → ¬ b x) ↔ Equiv (Diff a b) a :=
  ⟨fun h x => ⟨fun t => t.1, fun t => ⟨t,h x t⟩⟩, fun h x t => ((h x).mpr t).2⟩

-- half = 2^(bitwidth - 1). A zero comparison needs only the full modulus.
def zero (n half : Nat) := n % (2 * half) = 0
def positive (n half : Nat) := 0 < n % (2 * half) ∧ n % (2 * half) < half

theorem countZero (n half : Nat) (h : n < 2 * half) : zero n half ↔ n = 0 := by
  unfold zero
  rw [Nat.mod_eq_of_lt h]

theorem countPositive (n half : Nat) (h : n < half) : positive n half ↔ n ≠ 0 := by
  unfold positive
  rw [Nat.mod_eq_of_lt (show n < 2 * half by omega)]
  omega

example : zero 8 4 ∧ 8 ≠ 0 := by unfold zero; decide
example : ¬ positive 4 4 ∧ 4 ≠ 0 := by unfold positive; decide

-- Alloy casts integer values to singleton relations in membership and difference.
-- Residues suffice here because only equality with zero is observed.
theorem singleIncl (i j : Nat) : Included (Single i) (Single j) ↔ i = j :=
  ⟨fun h => h i rfl, fun e => by subst j; exact fun _ t => t⟩

theorem singleMinus (i j : Nat) : Empty (Diff (Single i) (Single j)) ↔ i = j :=
  (noDifference _ _).symm.trans (singleIncl i j)

structure Env (α : Type) where
  a : Rel α
  b : Rel α
  c : Rel α
  r : α → α → Prop
  x : α
  n : Nat
  half : Nat

inductive Guard where
  | plain | cover | subset | domain | target | single | modulo | signed | endpoints
  deriving Repr

def holds (w : Env α) : Guard → Prop
  | .plain | .single => True  -- X is a single element by construction.
  | .cover => Included w.b w.a ∧ Included w.c w.a
  | .subset => Included w.b w.a
  | .domain => ∀ x y, w.r x y → w.a x
  | .endpoints => Endpoints w.a w.b w.r
  | .target => ∀ x y, w.a x → w.r x y → w.b y → w.a y
  | .modulo => (w.n = 0 ↔ Empty w.a) ∧ w.n < 2 * w.half
  | .signed => (w.n = 0 ↔ Empty w.a) ∧ w.n < w.half

inductive Rule where
  | carrierCover | carrierCoverInter | subtractOnRight | addOnRight | subtractUnion
  | subtractTwice | liftRows | emptyImage | disjointImage | imageAsExcludedPairs
  | imageAsNoWitness | forbiddenRow | missingProduct | missingTuple
  | absentDiff | presentDiff | unionIncluded | noDifference | disjointDiff
  | countZero | countPositive
  | countReverse | countInZero | zeroInCount | countMinus | reverseMinus
  | countNonzero | countNotInZero | someCountMinus | oneCountMinus
  | someWitness | oneWitness | noWitness | someImage | someRestrictedImage | someField
  | somePreimage | someColumn | oneColumn | someRow | oneRow | oneColumnSomeRow
  deriving Repr

structure Pattern where
  guard : Guard
  lhs : P
  rhs : P

def spec (w : Env α) (k : Rule) : Pattern :=
  let a : S α := ⟨"A", w.a⟩
  let b : S α := ⟨"B", w.b⟩
  let c : S α := ⟨"C", w.c⟩
  let r : R α := ⟨"R", w.r⟩
  let x : Term α := ⟨"x", w.x⟩
  let y : Term α := ⟨"y", w.x⟩
  let z : Term α := ⟨"z", w.x⟩
  let t : Term α := ⟨"X", w.x⟩
  let base := incl (diff a c) b
  let cover := eqSet (union b c) a
  let excluded := allIn (image a r) y fun j => absent j b
  let pair : Term α → Term α → Term (α × α) := binary "->" Prod.mk
  let pairs : S (α × α) := ⟨"R", fun p => w.r p.1 p.2⟩
  let n : Term Nat := ⟨"(#A)", w.n % (2 * w.half)⟩
  let o : Term Nat := ⟨"0", 0⟩
  let dn := diff (singleton n) (singleton o)
  let someOf := fun (s : S α) => (⟨"(some " ++ s.code ++ ")", ¬ Empty s.val⟩ : P)
  let col := fun (i : Term α) => binary "." (fun f j => fun u => f u j) r i
  let arrow := fun (op : String) (p : Prop) =>
    (⟨"(R in A " ++ op ++ " B)", Endpoints w.a w.b w.r ∧ p⟩ : P)
  let rows := Rows w.a w.b w.r
  let cols := Cols w.a w.b w.r
  let everyRow := allIn a x (fun i => someOf (row i r))
  let uniqueCol := allIn b y (fun j => uniqueOf (col j))
  match k with
  | .somePreimage => ⟨.plain, someIn a x (fun i => someOf (inter b (col i))),
      someOf (inter (image b r) a)⟩
  | .someColumn => ⟨.endpoints, arrow "some ->" (cols NonemptyRel),
      allIn b y (fun j => someOf (col j))⟩
  | .oneColumn => ⟨.endpoints, arrow "one ->" (cols One), uniqueCol⟩
  | .someRow => ⟨.endpoints, arrow "-> some" (rows NonemptyRel), everyRow⟩
  | .oneRow => ⟨.endpoints, arrow "-> one" (rows One), allIn a x (fun i => uniqueOf (row i r))⟩
  | .oneColumnSomeRow => ⟨.endpoints, arrow "one -> some" (rows NonemptyRel ∧ cols One),
      binary "and" And everyRow uniqueCol⟩
  | .someWitness => ⟨.plain, someIn a x (fun i => mem i b), someOf (inter a b)⟩
  | .oneWitness => ⟨.plain, oneIn a x (fun i => mem i b), uniqueOf (inter a b)⟩
  | .noWitness => ⟨.plain, noIn a x (fun i => mem i b), noneOf (inter a b)⟩
  | .someImage => ⟨.plain, someIn a x (fun i => someOf (row i r)), someOf (image a r)⟩
  | .someRestrictedImage => ⟨.plain, someIn a x (fun i => someOf (inter b (row i r))),
      someOf (inter (image a r) b)⟩
  | .someField => ⟨.domain, someOf (image a r), ⟨"(some R)", ¬ (∀ i j, ¬ w.r i j)⟩⟩
  | .carrierCover => ⟨.cover, base, cover⟩
  | .carrierCoverInter => ⟨.cover, incl (diff a (inter a c)) b, cover⟩
  | .subtractOnRight => ⟨.plain, base, incl (diff a c) (diff b c)⟩
  | .addOnRight => ⟨.plain, base, incl (diff a c) (union b c)⟩
  | .subtractUnion => ⟨.plain, base, incl (diff a (union b c)) b⟩
  | .subtractTwice => ⟨.plain, base, incl (diff (diff a b) c) b⟩
  | .liftRows => ⟨.subset,
      allIn a x fun i => implies (mem i b) (incl (row i r) b),
      allIn a x fun i => implies (mem i b) (incl (image b r) b)⟩
  | .emptyImage => ⟨.domain, noneOf (image a r), ⟨"(no R)", ∀ i j, ¬ w.r i j⟩⟩
  | .disjointImage => ⟨.plain, noneOf (inter (image a r) b),
      allIn a x fun i => noneOf (inter (row i r) b)⟩
  | .imageAsExcludedPairs => ⟨.plain, excluded,
      allIn a x fun i => allIn b y fun j => absent j (row i r)⟩
  | .imageAsNoWitness => ⟨.plain, excluded,
      allIn a x fun i => noIn b y fun j => mem j (row i r)⟩
  | .forbiddenRow => ⟨.target,
      allPairs a x y (fun i j => implies (edge i j r) (absent j b)) true,
      allPairs a x y (fun i j => implies (edge i j r)
        (allIn b z fun l => neg (edge i l r))) true⟩
  | .missingProduct => ⟨.plain,
      allPairs a x y (fun i j => absent (pair i j) pairs) false,
      allPairs a x y (fun i j => uniqueOf (diff (singleton (pair i j)) pairs)) false⟩
  | .missingTuple => ⟨.single, absent t a, uniqueOf (diff (singleton t) a)⟩
  | .absentDiff => ⟨.single, absent t a, eqSet (diff (singleton t) a) (singleton t)⟩
  | .presentDiff => ⟨.single, mem t a, binary "!=" (fun l h => ¬ Equiv l h)
      (diff (singleton t) a) (singleton t)⟩
  | .unionIncluded => ⟨.plain, incl a b, eqSet (union b a) b⟩
  | .noDifference => ⟨.plain, incl a b, noneOf (diff a b)⟩
  | .disjointDiff => ⟨.plain, allIn a x fun i => absent i b, eqSet (diff a b) a⟩
  | .countZero => ⟨.modulo, ⟨"(#A = 0)", zero w.n w.half⟩, noneOf a⟩
  | .countPositive => ⟨.signed, ⟨"(#A > 0)", positive w.n w.half⟩, someOf a⟩
  | .countReverse => ⟨.modulo, binary "=" Eq o n, noneOf a⟩
  | .countInZero => ⟨.modulo, incl (singleton n) (singleton o), noneOf a⟩
  | .zeroInCount => ⟨.modulo, incl (singleton o) (singleton n), noneOf a⟩
  | .countMinus => ⟨.modulo, noneOf dn, noneOf a⟩
  | .reverseMinus => ⟨.modulo, noneOf (diff (singleton o) (singleton n)), noneOf a⟩
  | .countNonzero => ⟨.modulo, binary "!=" Ne n o, someOf a⟩
  | .countNotInZero => ⟨.modulo, absent n (singleton o), someOf a⟩
  | .someCountMinus => ⟨.modulo, ⟨"(some " ++ dn.code ++ ")", ¬ Empty dn.val⟩, someOf a⟩
  | .oneCountMinus => ⟨.modulo, uniqueOf dn, someOf a⟩

theorem zeroEmpty (w : Env α) (h : holds w .modulo) :
    w.n % (2 * w.half) = 0 ↔ Empty w.a :=
  (countZero w.n w.half h.2).trans h.1

theorem sound (w : Env α) (k : Rule) :
    holds w (spec w k).guard → ((spec w k).lhs.val ↔ (spec w k).rhs.val) := by
  cases k
  case somePreimage => exact fun _ => somePreimage w.a w.b w.r
  case someColumn =>
    exact fun (h : Endpoints w.a w.b w.r) =>
      removeBound h (arrowCols h NonemptyRel (fun _ _ => nonemptyCongr))
  case oneColumn =>
    exact fun (h : Endpoints w.a w.b w.r) => removeBound h (arrowCols h One oneCongr)
  case someRow =>
    exact fun (h : Endpoints w.a w.b w.r) =>
      removeBound h (arrowRows h NonemptyRel (fun _ _ => nonemptyCongr))
  case oneRow =>
    exact fun (h : Endpoints w.a w.b w.r) => removeBound h (arrowRows h One oneCongr)
  case oneColumnSomeRow =>
    exact fun (h : Endpoints w.a w.b w.r) => removeBound h
      (and_congr (arrowRows h NonemptyRel (fun _ _ => nonemptyCongr)) (arrowCols h One oneCongr))
  case someWitness => exact fun _ => someIff (Inter w.a w.b)
  case oneWitness => exact fun _ => oneCongr _ _ (fun _ => Iff.rfl)
  case noWitness =>
    exact fun _ => ⟨fun h x hx => h ⟨x,hx⟩, fun h ⟨x,hx⟩ => h x hx⟩
  case someImage => exact fun _ => someImage w.a w.r
  case someRestrictedImage => exact fun _ => someRestrictedImage w.a w.b w.r
  case someField => exact fun h => not_congr (emptyImage w.a w.r h)
  case carrierCover => exact fun h => carrierCover w.a w.b w.c h.1 h.2
  case carrierCoverInter => exact fun h => carrierCoverInter w.a w.b w.c h.1 h.2
  case subtractOnRight => exact fun _ => subtractOnRight w.a w.b w.c
  case addOnRight => exact fun _ => addOnRight w.a w.b w.c
  case subtractUnion => exact fun _ => subtractUnion w.a w.b w.c
  case subtractTwice => exact fun _ => subtractTwice w.a w.b w.c
  case liftRows => exact fun h => liftRows w.a w.b w.b w.r h
  case emptyImage => exact fun h => emptyImage w.a w.r h
  case disjointImage => exact fun _ => disjointImage w.a w.b w.r
  case imageAsExcludedPairs => exact fun _ => imageAsExcludedPairs w.a w.b w.r
  case imageAsNoWitness => exact fun _ => imageAsNoWitness w.a w.b w.r
  case forbiddenRow => exact fun h => forbiddenRow w.a w.b w.a w.r h
  case missingProduct => exact fun _ => missingProduct w.a w.a (fun p => w.r p.1 p.2)
  case missingTuple => exact fun _ => missingTuple w.x w.a
  case absentDiff => exact fun _ => absentDiff w.x w.a
  case presentDiff => exact fun _ => presentDiff w.x w.a
  case unionIncluded => exact fun _ => unionIncluded w.a w.b
  case noDifference => exact fun _ => noDifference w.a w.b
  case disjointDiff => exact fun _ => disjointDiff w.a w.b
  case countZero => exact fun h => (countZero w.n w.half h.2).trans h.1
  case countPositive => exact fun h => (countPositive w.n w.half h.2).trans (not_congr h.1)
  case countReverse => exact fun h => eq_comm.trans (zeroEmpty w h)
  case countInZero => exact fun h => (singleIncl _ _).trans (zeroEmpty w h)
  case zeroInCount => exact fun h => (singleIncl _ _).trans (eq_comm.trans (zeroEmpty w h))
  case countMinus => exact fun h => (singleMinus _ _).trans (zeroEmpty w h)
  case reverseMinus => exact fun h => (singleMinus _ _).trans (eq_comm.trans (zeroEmpty w h))
  case countNonzero => exact fun h => not_congr (zeroEmpty w h)
  case countNotInZero => exact fun h => not_congr (zeroEmpty w h)
  case someCountMinus => exact fun h => not_congr ((singleMinus _ _).trans (zeroEmpty w h))
  case oneCountMinus =>
    exact fun h => (missingTuple (w.n % (2 * w.half)) (Single 0)).symm.trans
      (not_congr (zeroEmpty w h))

def registry : List Rule :=
  [.carrierCover, .carrierCoverInter, .subtractOnRight, .addOnRight, .subtractUnion,
   .subtractTwice, .liftRows, .emptyImage, .disjointImage, .imageAsExcludedPairs,
   .imageAsNoWitness, .forbiddenRow, .missingProduct, .missingTuple, .absentDiff,
   .presentDiff, .unionIncluded, .noDifference, .disjointDiff, .countZero, .countPositive,
   .countReverse, .countInZero, .zeroInCount, .countMinus, .reverseMinus,
   .countNonzero, .countNotInZero, .someCountMinus, .oneCountMinus,
   .someWitness, .oneWitness, .noWitness, .someImage, .someRestrictedImage, .someField,
   .somePreimage, .someColumn, .oneColumn, .someRow, .oneRow, .oneColumnSomeRow]

def render (k : Rule) : String :=
  let w : Env Unit := ⟨fun _ => False, fun _ => False, fun _ => False,
                       fun _ _ => False, (), 0, 4⟩
  let p := spec w k
  String.intercalate "\t" [reprStr k, reprStr p.guard, p.lhs.code, p.rhs.code]

end SideRules
