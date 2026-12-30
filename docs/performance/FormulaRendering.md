# Rendering formula shapes during extraction

## Invariant and interpretation

[StructuralReuse.projection](StructuralReuse.lean) permits replacing a pure
observation if each result stays equal. Here the observation is the exact
Java 17 record spelling of a formula. [FormulaRendering.lean](FormulaRendering.lean)
proves this equality without requiring unambiguous text or an injective key.
Both theorems passed Lean 4.35.0 before the source change.

* `write_eq` permits writing a whole ordered tree into an existing buffer.
  Every child contributes its text once per occurrence, with a separator
  before each child after the first. This also covers empty child lists and
  repeated children. The proof applies to arbitrary sequences of UTF-16
  units for both tags and delimiters.
* `order_eq` allows any consumer of two such spellings and their original
  trees. In particular, comparing node counts first and breaking ties by
  Java string order gives the same result, including ties. Comparing tag
  text alone could fail when one tag ends just before punctuation.

The Java format uses `FormulaShape[tag=`, `, children=[`, `, ` and `]]`.
An opaque part has its own text. The proof covers this rendering algorithm.
The mapping of Java records and lists to that format is checked separately.

## Coupling review before editing Java

* [FormulaShape](../../src/is/fivefivefive/CanDis/augmentation/rules/FormulaShape.java)
  is a public record. Its parser uses `List.of`, `List.copyOf` and
  `Stream.toList`. Expand only recognized immutable list classes observed
  through public factories. Delegate unfamiliar lists to their own
  `toString`, including caller-defined spellings and mutable lists.
  Preserve Java's `null` text for nulls. Keep the canonical constructor,
  record fields, equality and hashing. Use a fresh buffer for every call.
* [SideRules](../../src/is/fivefivefive/CanDis/augmentation/rules/SideRules.java)
  uses this spelling after node counts. `RankedRules` and
  `EscapeAlternatives` also use that comparator. `WitnessProjection` sorts
  by the spelling alone. `PredicateNormalizer` uses these orders to choose
  a decreasing candidate and rechecks its proof. No changes are needed to
  those comparators, candidate lists, proof lookup, binder or scope checks.
* The pattern and indexed-template generators compile this record in
  isolation. Keep it self-contained. Neither generator pins its source.
  The Java compiler extractors have no FormulaShape entry. The producer
  source and JAR digests necessarily change. The v3.8.4 release pins stay
  fixed. The bounded CI workflow includes the new Lean file through the
  existing performance proof glob.

## Focused checks

The new [FormulaRenderingTest](../../src/is/fivefivefive/CanDis/augmentation/rules/FormulaRenderingTest.java)
uses a nested reference record with the same simple name and components,
so the JDK generates its default spelling. The test reads the existing
package-visible node counter and order. No production class references the
fixture. Include two structurally distinct trees that collide in the string
order by moving a delimiter between a tag and its child. Neither matching
nor structural equality may rely on this text being injective.

With Java 17 the fixture passed for both the measured v3.8.4 JAR and the
same JAR with just the revised FormulaShape class first on the classpath.
The checks covered 67 shapes and all 4,489 ordered pairs, including duplicate
children, delimiter-like and non-BMP text, an unpaired surrogate, and the
lexical tie. Separate cases exercised nulls and mutable custom list text.
The existing `scripts/predicate_rules/EscapeTest.java` also passed on both
classpaths with assertions enabled. These checks establish agreement on the
tested inputs. They do not measure the net speedup.
