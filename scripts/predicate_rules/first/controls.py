"""Focused proof and guard tests for the default whole-predicate rule matcher."""
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent


def test_cases():
    tests = []

    def case(context, source, candidate, expected, scope=0, width=0):
        request = dict(context=context, source=source, candidate=candidate, scope=scope, bitwidth=width)
        tests.append((request, expected.split()))

    for name, row in json.loads(HERE.joinpath("sets.json").read_text()).items():
        for label, context in row["contexts"].items():
            case(context, row["source"], row["candidate"], "" if label.startswith("omit") else name)

    ctx = "sig U { f : set U } sig P, Q in U {} one sig V in U {}"
    case(ctx, "some x:P | x in Q", "some (P & Q)", "someWitness")
    case(ctx, "one x:P | x in Q", "one (P & Q)", "oneWitness")
    case(ctx, "no x:P | x in Q", "no (P & Q)", "noWitness")
    case(ctx, "some x:P | some x.f", "some P.f", "someImage")
    case(ctx, "some x:P | some (Q & x.f)", "some (P.f & Q)", "someRestrictedImage")
    case(ctx, "some x:P | some (Q & f.x)", "some (Q.f & P)", "somePreimage")
    case(ctx, "all b:U | some a:U | a->b in f", "f in U some -> U", "someColumn someWitness")
    case(ctx, "all b:U | one a:U | a->b in f", "f in U one -> U", "oneColumn oneWitness")
    case(ctx, "all a:U | some b:U | a->b in f", "f in U -> some U", "someRow someWitness")
    case(ctx, "all a:U | one b:U | a->b in f", "f in U -> one U", "oneRow oneWitness")
    case(ctx, "(all a:U | some b:U | a->b in f) and (all b:U | one a:U | a->b in f)",
         "f in U one -> some U", "oneColumnSomeRow someWitness oneWitness")
    case(ctx, "all b:U | one a:U | a->b in f", "f in P one -> U", "")
    case(ctx, "all a:U | some b:U | a->b in f", "f in U -> some P", "")
    case(ctx, "all b:U | one a:U | a->b in f", "f in U -> one U", "")
    case(ctx, "some U.f", "some f", "someField")
    case(ctx, "all y:U | one x:U | y in x.f", "all t:U | one f.t", "oneWitness")
    case(ctx, "all y:U | one x:P | y in x.f", "all t:U | one f.t", "")
    case(ctx, "all y:U | some x:P | x->y in f", "all t:U | some (P & f.t)", "someWitness")
    case(ctx, "all y:U | some x:P | x->y in f", "all t:U | some f.t", "")
    case(ctx, "all y:U | one x:U | x->y in f", "all t:U | one t.f", "")
    case(ctx, "some x:U | x->x in f", "some f", "")
    case(ctx, "one x:U | some x.f", "one U.f", "")
    case(ctx, "one x:U, y:U | x->y in f", "one x:U | one y:U | x->y in f", "")
    case(ctx, "one x:P | x in Q", "some (P & Q)", "")
    case(ctx, "some x:U | one y:U | y in x.f", "some x:U | one x.f", "oneWitness")
    case(ctx, "one x:U | some y:U | y in x.f", "one x:U | some x.f", "someWitness")
    case(ctx, "all z:U | some x:U | x->z in f and z->x in f",
         "all z:U | some (z.f & f.z)", "someWitness")
    case("sig U { f : U -> U }", "all x:U | all y:U | some z:U | x->y->z in f",
         "all a:U,b:U | some b.(a.f)", "someWitness")
    case("sig U { f : U -> U } sig P in U {}", "all x:P | all y:U | some z:U | x->y->z in f",
         "all a:P,b:U | some a.(b.f)", "")
    case(ctx, "all p:P, q:Q | some x:U | p->x in f and x->q in f",
         "all q:Q, p:P | some (p.f & f.q)", "someWitness")
    case(ctx, "all p:P, q:Q | some x:U | p->x in f and x->q in f",
         "all q:Q, p:P | some (q.f & f.p)", "")
    case("sig A { r: set C } sig B { r: set C } sig C {}",
         "all c:C | one a:A | c in a.r", "all c:C | one (A <: r).c", "oneWitness")
    case("sig A { r: set C } sig B { r: set C } sig C {}",
         "all c:C | one a:A | c in a.r", "all c:C | one (B <: r).c", "")
    # Each of the preceding negative controls has a concrete countermodel at 3/3.
    solver_prefix = len(tests)
    case(ctx, "V !in P", "one (V - P)", "missingTuple")
    case(ctx, "V !in P", "V - P = V", "absentDiff")
    case(ctx, "V in P", "V - P != V", "presentDiff")
    case(ctx, "P in Q", "Q + P = Q", "unionIncluded")
    case(ctx, "P in Q", "no (P - Q)", "noDifference")
    case(ctx, "all v : P | v !in Q", "P - Q = P", "disjointDiff")
    case(ctx, "P !in Q", "P - Q = P", "")
    case(ctx, "P !in Q", "one (P - Q)", "")
    case(ctx, "V !in P", "V - Q = V", "")
    case(ctx, "all a,b:U | a->b !in f", "all x,y:U | x->y - f = x->y", "absentDiff")
    case(ctx, "all a,b:U | a->b !in f", "all x,y:U | y->x - f = y->x", "")
    case(ctx, "all a:U | a !in P", "all x:Q | x - P = x", "")
    case(ctx, "(V in P) implies V !in Q", "(no (V - P)) implies V - Q = V",
         "noDifference absentDiff")
    case(ctx, "(V in P) implies V !in Q", "(no (V - P)) implies V - P = V", "")
    case(ctx, "all a: set U | a !in P", "all a: set U | a - P = a", "")
    case("sig U {} sig D in U {} sig P in D + U {} sig Q in D {}",
         "D - Q in P", "P + Q = D", "")
    for width in (3, 4):
        half = 1 << (width - 1)
        for operand in ("U", "f.V", "V.f"):
            for op, mult, limit, rule in [
                (">", "some", half, "countPositive"), ("=", "no", 2 * half, "countZero")
            ]:
                lhs, rhs = f"#{operand} {op} 0", f"{mult} ({operand})"
                case(ctx, lhs, rhs, "")
                case(ctx, lhs, rhs, rule, limit - 1, width)
                case(ctx, lhs, rhs, "", limit, width)
    for lhs, mult, rule in [
        ("0 = #U", "no", "countReverse"),
        ("#U in 0", "no", "countInZero"),
        ("0 in #U", "no", "zeroInCount"),
        ("no (#U - 0)", "no", "countMinus"),
        ("no (0 - #U)", "no", "reverseMinus"),
        ("#U != 0", "some", "countNonzero"),
        ("#U !in 0", "some", "countNotInZero"),
        ("some (#U - 0)", "some", "someCountMinus"),
        ("one (#U - 0)", "some", "oneCountMinus"),
    ]:
        case(ctx, lhs, mult + " U", rule, 7, 3)
        case(ctx, lhs, mult + " U", "", 8, 3)
    case(ctx, "#f = 0", "no f", "", 3, 3)
    case(ctx, "some U", "not (#U in 0)", "countInZero", 7, 3)
    case(ctx, "some U", "not (#U in 0)", "", 8, 3)
    case(ctx, "some U", "(#U in 0) or (0 = #U)", "", 7, 3)
    case(ctx, "V in P implies no (f.V)", "V !in P or (#(f.V) = 0)", "countZero", 7, 3)
    case(ctx, "V in P implies no (f.V)", "V !in Q or (#(f.V) = 0)", "", 7, 3)
    case(ctx, "V in P implies no (f.V)", "V !in P or (#(f.V) = 0)", "", 8, 3)
    return tests, solver_prefix


def variants(families):
    context = "sig U { R, S, T, V: set U, F: U -> U } sig A, B, C, D in U {}"
    cases = []

    def add(name, left, right, ctx=context):
        cases.append((name, dict(id=str(len(cases)), context=ctx, source=left, candidate=right)))

    # Exercise every theorem against a declaration that satisfies the premises.
    for f in families:
        if "partition:A:B:C" in f["guards"]:
            for other in f["forms"][1:]:
                add(f["name"], f["forms"][0]["source"], other["source"],
                    "abstract sig A {R:set A} sig B,C extends A {}")
            continue
        uppers = {guard.split(":")[2] for guard in f["guards"]}
        raw = [re.sub(r"\b[A-D]\b", lambda m: "U" if m[0] in uppers else m[0], v["source"])
               for v in f["forms"]]
        for other in raw[1:]:
            add(f["name"], raw[0], other)
    add("noSelfEdge", "no iden & R", "all x:U | not (x in x.~R)")
    add("fieldDomain", "R in A->U", "all x,y:U | y in x.R implies x in A")
    add("carrierUnion", "C+B=U", "all x:U | x in B or x in C")
    add(None, "R in A->B", "R.U in A")
    add(None, "R in A->U", "all x:B | x !in A implies no x.R")
    add(None, "R in A->U", "all x:U | x !in A implies no R.x")
    add(None, "R in A->U", "all x:U | x !in A implies no x.S")
    add(None, "R in A->U", "all x:U | x !in B implies no x.R")
    add(None, "no iden & R", "all x:B | x !in x.R")
    add(None, "no iden & R", "all disj x,y:U | x->y in R implies x!=y")
    add(None, "no R & ~R", "all x,y:U | x->y in R implies x->y !in R")
    add(None, "A=B+C", "all x:A | x in B or x in C")
    add(None, "A=B+C", "all x:A | x in B or x in C",
        "sig U {} sig A in U {} sig B in A+U {} sig C in A {}")
    add(None, "all x:A | B in x.R.S", "all x:A | B = x.R.S")
    add(None, "all x:U | lone x.R", "all x:U | one y:U | x->y in R")
    add(None, "R = ~R", "all x:U, y:U | x->y in R implies x->y in R")
    add(None, "all x:U | some x.R", "U in S.U")
    add(None, "no U.R & A", "no A.R")
    add(None, "R = ^R", "R.R = R")
    add(None, "all x:U | U in x.*R", "all x:U | U in x.^R")
    add(None, "all x:U | A = x.*R", "all x:U | A in x.*R")
    add(None, "all x:U | x in A iff no x.R", "all x:U | x in A iff no ^R.x")
    add(None, "no (A <: R)", "no R")
    add(None, "all x:A & B | no x.R.S & D", "no B.R.S & D")
    add("forbiddenJoin", "all x:A & B | no x.R.S & D", "no B.R.S & D",
        "sig U {} sig A extends U { R:set C } sig B in U {} sig C { S:set D } sig D {}")
    add(None, "A.F.U in D", "F in U->D->U")
    add(None, "U.F.A in D", "F in U->D->U")
    add(None, "U.F.U in D", "F in U->U->D")
    add(None, "U.F.U in D", "all x:U, y:A, z:U | x->y->z in F implies y in D")
    add(None, "U.F.U in D", "all x:U, y:U, z:U | x->z->y in F implies y in D")
    add(None, "all y:U, x:U | lone y.(x.F)", "all x:U,y:U | lone z:C | y->z in x.F")
    add(None, "all x:U | x.F.U in R.x", "F.U in R")
    add(None, "U.F.U in D", "F in U->D->U", "sig D in U {} sig U {F: U -> (U+E)} sig E {}")
    add(None, "U.F.U in D", "all x:U,y:U,z:U | x->y->z in F implies y in D",
        "sig U {F: (U+E) -> U} sig D in U {} sig E {}")
    add(None, "all x:B,y:C | y in x.*R", "all disj x,y:A | x in B and y in C implies y in x.^R")
    add(None, "all x:B,y:C | y in x.*R", "B->C in ^R")
    add(None, "A in B", "A = B")
    add(None, "all y:U | some B & R.y", "U in R.B")
    add(None, "all x:B | some x.R", "B=R.U")
    add(None, "all x:U | no x.R & x.S", "no R & ~S")
    add(None, "all x:U | x !in x.^R", "no R & iden")
    add(None, "all x:U | x !in x.^R", "all x:A | x !in x.^R")
    add(None, "all x:U | x.R-B in x.S.T", "all x:U | x.R in x.T.S+B")
    add(None, "all x:U | x.R-B in x.S.T", "all x:U | x.R in x.S.T")
    add(None, "all y:U | one R.y", "all y:U | lone R.y")
    add(None, "no R", "not (some disj x,y:U | x->y in R)")
    add(None, "no R", "no x,y:B | x->y in R")
    part = "(all x:B | some x.R) and (all x:C | no x.R)"
    for ctx in ("sig A {R:set A} sig B,C extends A {}",
                "abstract sig A {R:set A} sig B,C,D extends A {}",
                "sig A {R:set A} sig B,C in A {}"):
        add(None, part, "R.A=B", ctx)
    return cases


def check(command, cases):
    report = subprocess.run(command, input="".join(json.dumps(x)+"\n" for x in cases),
                            text=True, stdout=subprocess.PIPE, check=True)
    rows = [json.loads(line) for line in report.stdout.splitlines()]
    if len(rows) != len(cases):
        raise ValueError("Missing Java result")
    return rows


def test(command, families, out):
    from generate import lean
    examples, prefix = test_cases()
    fixtures = []
    for i, (row, expected) in enumerate(examples):
        fixture = dict(row)
        if i < prefix or (row["scope"] and "#U" in row["source"]) or (expected and not row["scope"]):
            fixture.update(scope=row["scope"] or 3, bitwidth=row["bitwidth"] or 3, unsat=bool(expected))
        fixtures.append(fixture)
    rows = check(command, fixtures)
    seen = set()
    tautologies = set()
    for (request, expected), result in zip(examples, rows):
        if result["side"] != expected or (expected and result["match"] != ["SIDE:"+n for n in expected]):
            raise ValueError(f"{request}: expected {expected}, got {result}")
        seen.update(expected)
        tautologies.update(result["tautologies"])
    if len(seen) != 42:
        raise ValueError("Not all 42 rules were reached")
    if tautologies:
        if any(not re.fullmatch(r"∀ (?:p[0-5] )+: Bool, [()p0-5!&|= ]+", term) for term in tautologies):
            raise ValueError("Invalid Boolean expression")
        code = "import Init\n" + "".join("example : " + t + " := by decide\n" for t in sorted(tautologies))
        lean(out, "--stdin", code=code)
    tests = variants(families)
    inputs = [dict(row, scope=3, bitwidth=4, unsat=bool(name)) for name, row in tests]
    matches = check(command, inputs)
    for (name, row), result in zip(tests, matches):
        if name:
            if not result["match"] or not any(m.split(":")[1] == name for m in result["families"]):
                raise ValueError(f"Missing {name} for {row}, got {result}")
        elif result["match"]:
            raise ValueError(f"Unexpected comparison for {row}, got {result}")
    context = "sig U {R:set U} sig A in U {}"
    rejects = [
        (context, "no R", "no R"),
        (context, "all x:U | no x.R", "all renamed:U | no renamed.R"),
        (context, "A in U", "A in U"),
        (context + " pred aux { no R }", "aux", "all x:U | no x.R"),
        ("var sig U {R:set U}", "no R", "all x:U | no x.R"),
        (context, "always (no R)", "always (all x:U | no x.R)"),
    ]
    for result in check(command, [dict(context=c, source=l, candidate=r, inspect=False)
                                  for c, l, r in rejects]):
        if result["match"]:
            raise ValueError(f"Unsupported case matched {result}")
    print(f"Checked both directions of {len(examples)} side and {len(tests)} family controls,"
          f" {sum('unsat' in f for f in fixtures)+len(inputs)} native checks and {len(rejects)} exclusions.")
