import Std

/-!
An ordered record tree may be rendered by first making all child strings
or by appending each child's text to the same accumulator. Words are lists
of arbitrary units, e.g. UTF-16 code units. Tags need no escaping, delimiter
exclusion, or uniqueness. An opaque fragment already has its own rendering.
-/
namespace FormulaRendering

variable {U : Type}

inductive Shape (U : Type) where
  | opaque (text : List U)
  | node (tag : List U) (children : List (Shape U))

structure Format (U : Type) where
  opening : List U
  middle : List U
  separator : List U
  closing : List U

variable (fmt : Format U)

/-- The record and list specifications concatenate the separately rendered
    fields and separate adjacent rendered children, including empty ones. -/
def render : Shape U → List U
  | .opaque text => text
  | .node tag children =>
    fmt.opening ++ tag ++ fmt.middle ++
      List.intercalate fmt.separator (children.map render) ++ fmt.closing

mutual
  def write (acc : List U) : Shape U → List U
    | .opaque text => acc ++ text
    | .node tag children =>
      writeChildren (acc ++ fmt.opening ++ tag ++ fmt.middle) true children ++ fmt.closing

  def writeChildren (acc : List U) (first : Bool) : List (Shape U) → List U
    | [] => acc
    | x :: xs =>
      writeChildren (write (if first then acc else acc ++ fmt.separator) x) false xs
end

/-- One accumulator gives exactly the same units for any initial content.
    The list induction accounts for the separator at a noninitial position. -/
theorem write_eq (acc : List U) (t : Shape U) :
    write fmt acc t = acc ++ render fmt t := by
  induction acc, t using write.induct fmt (motive_2 := fun acc first xs =>
    writeChildren fmt acc first xs =
      (if first || xs.isEmpty then acc else acc ++ fmt.separator) ++
      List.intercalate fmt.separator (xs.map (render fmt))) with
  | case1 => rw [write, render]
  | case2 acc tag children ih =>
    rw [write, ih, render]
    simp [List.append_assoc]
  | case3 => simp [writeChildren]
  | case4 acc first x xs h ht =>
    rw [writeChildren, ht, h]
    cases xs <;> cases first <;>
      simp [List.intercalate_cons_cons, List.append_assoc]

/-- This covers both the pure spelling order and any tie-breaker after
    an independent primary comparison. Equality includes exact ties. -/
theorem order_eq {R : Type} (order : Shape U → Shape U → List U → List U → R)
    (x y : Shape U) :
    order x y (write fmt [] x) (write fmt [] y) =
      order x y (render fmt x) (render fmt y) := by
  simp [write_eq]

end FormulaRendering
