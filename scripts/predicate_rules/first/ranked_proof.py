"""Lower the resolved, static pattern fragment to first-order Lean propositions.

Signatures are unary predicates, R/S/T/V binary predicates and F ternary.
A binder names one atom. No strings from student models become Lean syntax.
"""
from dataclasses import dataclass
import re
from typing import Callable


@dataclass(frozen=True)
class Relation:
    arity: int
    predicate: Callable
    atom: str | None = None

    def __call__(self, *args):
        if len(args) != self.arity:
            raise ValueError("Relation arity mismatch")
        return self.predicate(*args)


def require(condition):
    if not condition:
        raise ValueError("Unsupported ranked rule syntax or arity")


class Lower:
    def __init__(self):
        self.counter = 0

    def var(self):
        self.counter += 1
        return f"x{self.counter}"

    def rel(self, tree, env):
        op, *xs = tree
        if re.fullmatch("sig:this/[ABCD]", op):
            return Relation(1, lambda x: f"{op[-1]} {x}")
        if re.fullmatch("field:this/U/[RSTV]", op):
            return Relation(2, lambda x, y: f"{op[-1]} {x} {y}")
        if op == "field:this/U/F":
            return Relation(3, lambda x, y, z: f"(F {x} {y} {z})")
        if op == "sig:none":
            return Relation(1, lambda x: "False")
        if op == "const:IDEN:0:":
            return Relation(2, lambda x, y: f"({x} = {y})")
        if re.fullmatch("bound:[1-9][0-9]*", op):
            a = env[-int(op.split(":")[1])]
            return Relation(1, lambda x: f"({x} = {a})", a)
        if op == "TRANSPOSE":
            a = self.rel(xs[0], env)
            require(a.arity == 2)
            return Relation(2, lambda x, y: a(y, x))
        if op in ("CLOSURE", "RCLOSURE"):
            a = self.rel(xs[0], env)
            require(a.arity == 2)
            edge = f"(fun s t => {a('s', 't')})"
            if op == "CLOSURE":
                return Relation(2, lambda x, y: f"(Walk {edge} {x} {y})")
            return Relation(2, lambda x, y: f"({x} = {y} ∨ Walk {edge} {x} {y})")
        a, b = [self.rel(x, env) for x in xs]
        if op == "ARROW":
            require(a.arity + b.arity <= 3)
            return Relation(a.arity + b.arity,
                            lambda *ts: f"({a(*ts[:a.arity])} ∧ {b(*ts[a.arity:])})")
        if op == "DOMAIN":
            require(a.arity == 1 and b.arity == 2)
            return Relation(2, lambda x, y: f"({a(x)} ∧ {b(x,y)})")
        if op == "JOIN":
            n = a.arity + b.arity - 2
            require(n in (1, 2, 3))
            if a.atom:
                return Relation(n, lambda *ys: b(a.atom, *ys))
            if b.atom:
                return Relation(n, lambda *xs: a(*xs, b.atom))

            def joined(*ts):
                v = self.var()
                p = a(*ts[:a.arity-1], v)
                q = b(v, *ts[a.arity-1:])
                return f"(∃ {v}, {p} ∧ {q})"

            return Relation(n, joined)
        logic = {"MINUS": "∧ ¬", "PLUS": "∨", "INTERSECT": "∧"}[op]
        require(a.arity == b.arity)
        return Relation(a.arity, lambda *ts: f"({a(*ts)} {logic} {b(*ts)})")

    def mult(self, op, rel):
        vs = [self.var() for _ in range(rel.arity)]
        name = " ".join(vs)
        if op in ("SOME", "NO"):
            pos = f"(∃ {name}, {rel(*vs)})"
            return pos if op == "SOME" else f"(¬ {pos})"
        require(rel.arity == 1 and op in ("LONE", "ONE"))
        v, w = vs[0], self.var()
        unique = f"(∀ {w}, {rel(w)} → {w} = {v})"
        if op == "ONE":
            return f"(∃ {v}, {rel(v)} ∧ {unique})"
        return f"(∀ {v}, {rel(v)} → {unique})"

    def arrow(self, rel, tree, env):
        op, left, right = tree
        source, target = op.split("_ARROW_")
        a, b = self.rel(left,env), self.rel(right,env)
        require(a.arity == b.arity == 1 and rel.arity == 2)
        x, y = self.var(), self.var()
        parts = [f"(∀ {x} {y}, {rel(x,y)} → {a(x)} ∧ {b(y)})"]
        if source != "ANY":
            col = Relation(1, lambda t: f"({a(t)} ∧ {rel(t,y)})")
            parts.append(f"(∀ {y}, {b(y)} → {self.mult(source, col)})")
        if target != "ANY":
            row = Relation(1, lambda t: f"({b(t)} ∧ {rel(x,t)})")
            parts.append(f"(∀ {x}, {a(x)} → {self.mult(target, row)})")
        return "(" + " ∧ ".join(parts) + ")"

    def prop(self, tree, env=()):
        op, *xs = tree
        if op.startswith("qt:"):
            q = op[3:]
            require(q in ("ALL", "SOME", "NO", "ONE", "LONE"))
            require(q not in ("ONE","LONE") or len(xs) == 2)

            def bind(ds, ctx):
                if not ds:
                    return self.prop(xs[-1],ctx)
                decl, *rest = ds
                if decl[0] in ("decl:2:false:false:false", "decl:3:false:false:false"):
                    # Only independent atom choices over a closed signature.
                    # NO negates the complete tuple existential once, below.
                    require(q in ("SOME", "NO") and decl[1][0] == "ONEOF"
                            and re.fullmatch("sig:this/[ABCD]", decl[1][1][0]))
                    single = ["decl:1:false:false:false", decl[1]]
                    return bind([single] * int(decl[0].split(":")[1]) + rest, ctx)
                if decl[0] == "decl:2:true:false:false":
                    require(q == "ALL" and decl[1][0] == "ONEOF")
                    domain = self.rel(decl[1][1], ctx)
                    require(domain.arity == 1)
                    v, w = self.var(), self.var()
                    return (f"(∀ {v} {w}, {domain(v)} → {domain(w)} → {v} ≠ {w} → "
                            f"{bind(rest, ctx+(v,w))})")
                require(decl[0] == "decl:1:false:false:false" and decl[1][0] == "ONEOF")
                domain = self.rel(decl[1][1],ctx)
                require(domain.arity == 1)
                if q == "ALL":
                    v = self.var()
                    return f"(∀ {v}, {domain(v)} → {bind(rest,ctx+(v,))})"
                return self.mult("SOME" if q == "NO" else q, Relation(
                    1, lambda v: f"({domain(v)} ∧ {bind(rest,ctx+(v,))})"))

            formula = bind(xs[:-1],env)
            return f"(¬ {formula})" if q == "NO" else formula
        if op in ("NO", "SOME", "ONE", "LONE"):
            return self.mult(op,self.rel(xs[0],env))
        if op == "NOT":
            return f"(¬ {self.prop(xs[0],env)})"
        if op in ("AND","OR","IFF","IMPLIES"):
            word = {"AND":" ∧ ", "OR":" ∨ ", "IFF":" ↔ ", "IMPLIES":" → "}[op]
            return "(" + word.join(self.prop(t,env) for t in xs) + ")"
        require(op in ("IN","NOT_IN","EQUALS","NOT_EQUALS"))
        a = self.rel(xs[0],env)
        if "_ARROW_" in xs[1][0]:
            require(op == "IN")
            return self.arrow(a,xs[1],env)
        b = self.rel(xs[1],env)
        require(a.arity == b.arity)
        if op.endswith("IN") and a.atom:
            test = b(a.atom)
        elif op.endswith("IN") and (atoms := self.singleton_tuple(xs[0], env)):
            test = b(*atoms)
        elif op.endswith("EQUALS") and a.atom and b.atom:
            test = f"({a.atom} = {b.atom})"
        else:
            vs = [self.var() for _ in range(a.arity)]
            link = "→" if op.endswith("IN") else "↔"
            test = f"(∀ {' '.join(vs)}, {a(*vs)} {link} {b(*vs)})"
        return f"(¬ {test})" if op.startswith("NOT_") else test

    def singleton_tuple(self, tree, env):
        # An arrow of bound atoms names a single tuple in left-to-right order.
        op, *parts = tree
        if op.startswith("bound:"):
            return (self.rel(tree, env).atom,)
        if op == "ARROW":
            left, right = (self.singleton_tuple(p, env) for p in parts)
            if left and right:
                return left + right
        return ()


def premise(text):
    if text == "partition:A:B:C":
        return "(∀ x, A x ↔ (B x ∨ C x)) ∧ (∀ x, B x → ¬ C x)"
    kind, a, b = text.split(":")
    require(b in list("ABCD"))
    if a == "F":
        column = {"first": "x", "middle": "y", "last": "z"}[kind]
        return f"∀ x y z, F x y z → {b} {column}"
    if kind == "sub":
        require(a in list("ABCD"))
        return f"∀ x, {a} x → {b} x"
    require(kind in ("dom","ran") and a in list("RSTV"))
    return f"∀ x y, {a} x y → {b} " + ("x" if kind == "dom" else "y")


WALKS = """-- Nonempty finite walks, with no assumptions about finiteness of U.
inductive Walk (E : U → U → Prop) : U → U → Prop where
  | edge {x y} : E x y → Walk E x y
  | concat {x y z} : Walk E x y → Walk E y z → Walk E x z

theorem endpoints (E : U → U → Prop) {x y} (p : Walk E x y) :
    (∃ z, E x z) ∧ (∃ z, E z y) := by
  induction p with
  | edge h => exact ⟨⟨_, h⟩, ⟨_, h⟩⟩
  | concat _ _ a b => exact ⟨a.1, b.2⟩

theorem transitive_iff (E : U → U → Prop) :
    (∀ x y, E x y ↔ Walk E x y) ↔ (∀ x y z, E x y → E y z → E x z) := by
  constructor
  · intro h x y z a b
    exact (h x z).mpr (.concat (.edge a) (.edge b))
  · intro h x y
    refine ⟨Walk.edge, ?_⟩
    intro p
    induction p with
    | edge e => exact e
    | concat _ _ a b => exact h _ _ _ a b
"""


def generate(families, more=False):
    lines = ["-- Generated from the parsed trees of scripts/side_rules/families.txt.",
             "-- Rebuild with python3 -B scripts/side_rules/ranked.py --emit-lean",
             "import Init", "namespace RankedRules",
             "variable {U : Type} (A B C D : U → Prop) (R S T V : U → U → Prop)", "", WALKS]
    if more:
        lines = ["-- Generated from the parsed trees of scripts/side_rules/more.txt.",
                 "-- Rebuild with python3 -B scripts/side_rules/ranked.py --extended --emit-lean",
                 "import RankedRules", "namespace MoreRules", "open RankedRules",
                 "variable {U : Type} (A B C D : U → Prop) (R S T V : U → U → Prop)",
                 "  (F : U → U → U → Prop)", ""]
    names = []
    for f in families:
        name = f["name"]
        require(re.fullmatch("[a-z][a-zA-Z0-9]*", name) and len(f["forms"]) > 1)
        guards = "".join(f"(_h{i} : {premise(g)}) " for i,g in enumerate(f["guards"]))
        ref, *alts = f["forms"]
        lines.append(f"-- {name} 0   {ref['source']}")
        base = Lower().prop(ref["tree"])
        for i, item in enumerate(alts, 1):
            symbol = f"{name}_{i}"
            names.append(symbol)
            tactic = "by grind"
            if name == "transitive":
                tactic = "by rw [transitive_iff]; grind"
            elif name in ("sources", "sinks"):
                tactic = ("by\n  have edge : ∀ x y, R x y → Walk R x y := fun _ _ h => .edge h"
                          "\n  grind [→ endpoints]")
            elif "Walk " in base:
                tactic = "by grind [→ endpoints]"
            lines += [f"-- {name} {i}   {item['source']}",
                      f"theorem {symbol} {guards}:",
                      f"    {base} ↔", f"    {Lower().prop(item['tree'])} := {tactic}", ""]
    require(len(names) == len(set(names)))
    return "\n".join([*lines, "end MoreRules" if more else "end RankedRules", ""]), names
