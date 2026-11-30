"""Independent source oracle for edits to four dependent Alloy declarations."""
import argparse
from functools import cache
from itertools import combinations
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from verify_binder_multiplicity_cohort import (
    check_dependency_endpoint, check_dependency_maps, native_program, owner_path, require, tree_paths, tree_size,
)

ORDERED_PROGRAMS_SHA = "c81ed301bf942a88de8abaaa1db54cd02bf9605487c5f823342fc0f3d81ce210"

# The four original held-out pairs. Each binder occurs in the body; each
# dependent range also contributes its own guard when Alloy lowers the prefix.
CASES = {
    "edge": (("A", "v0.r", "v1.s", "v2.r"), ("A", "v0.r", "v0.s", "v1.r")),
    "unionedge": (("A", "v0.r", "v0.s", "v1 + v2"), ("A", "v0.r", "v0.s", "v0 + v2")),
    "relation": (("A", "v0.r", "v0.s", "v1.r"), ("A", "v0.r", "v0.s", "v1.s")),
    "gap": (("A", "v0.r", "v0.s", "v1.r"), ("A", "v0.r", "v0.s", "v1.r")),
}
COMMUTATIVE = {"OR", "AND", "EQUALS", "PLUS", "INTERSECT"}


def expression(label, domains, cards, rhs=0):
    header = ", ".join(f"{label}{i}: {card} ({domain.replace('v', label)})"
                       for i, (card, domain) in enumerate(zip(cards, domains)))
    body = [f"{label}3.s = {label}{rhs}", *(f"some {label}{i}.r" for i in range(4))]
    return f"all {header} | " + " and ".join(body)


def fixtures():
    endpoints, pairs = {}, []
    for name, sides in CASES.items():
        keys = [f"{name}.left", f"{name}.right"]
        cards = (("one", "set", "set", "one"), ("lone", "some", "lone", "some"))
        if name == "gap":
            cards = (("one", "set", "lone", "one"), ("set", "lone", "one", "set"))
        for key, label, domains, multiplicities in zip(keys, "pq", sides, cards):
            endpoints[key] = expression(label, domains, multiplicities)
        pairs.extend((tuple(keys), tuple(reversed(keys))))
    return endpoints, pairs


@cache
def read_expression(expression):
    prefix, body = expression.split(" | ")
    quantifier, declarations = prefix.split(" ", 1)
    require(quantifier in ("all", "some"), "unexpected quantifier")
    names, cards, guards = [], [], []

    def term(text):
        text = text.strip()
        if text.startswith("(") and text.endswith(")"):
            return term(text[1:-1])
        for operator, label in ((" + ", "PLUS"), (" & ", "INTERSECT")):
            if operator in text:
                left, right = map(term, text.split(operator))
                # The projected union/intersection orders its operands and
                # contracts a repeated input to one copy.
                return left if left == right else (label, *sorted((left, right)))
        if "." in text:
            receiver, *fields = text.split(".")
            require(set(fields) <= {"r", "s"}, f"unexpected fields {fields}")
            return ("JOIN", term(receiver), *((field,) for field in fields))
        require(text in names or text == "B", f"unknown variable or range {text}")
        return (text,)

    for item in declarations.split(", "):
        name, card, domain = re.fullmatch(r"(\w+): (one|set|some|lone) \((.+)\)", item).groups()
        require(name not in names, "duplicate source binder")
        # B is a declared subset of A in the common Alloy fixture module.
        # Like the dependent ranges, it issues its own membership guard.
        if domain != "A":
            guards.append(("NOT_IN" if quantifier == "all" else "IN", (name,), term(domain)))
        names.append(name)
        cards.append(card)
    equalities, existentials = [], []
    for conjunct in body.split(" and "):
        if conjunct.startswith("some "):
            existentials.append(("SOME", term(conjunct[5:])))
        else:
            equalities.append(("EQUALS", *(term(side) for side in conjunct.split("="))))
    matrix = (("OR", ("AND", *equalities, *existentials), *guards) if quantifier == "all"
              else ("AND", *equalities, *guards, *existentials))
    return tuple(names), tuple(cards), ("PREDICATE", matrix)


def relabel(tree, mapping):
    return (mapping.get(tree[0], tree[0]), *(relabel(c, mapping) for c in tree[1:]))


@cache
def matrix_minimum(left, right):
    """Whole-subtree insert/delete, unit node updates, and unordered operands."""
    xs, ys = left[1:], right[1:]

    @cache
    def ordered(i, j):
        if i == len(xs) or j == len(ys):
            return sum(map(tree_size, xs[i:] + ys[j:]))
        return min(tree_size(xs[i]) + ordered(i + 1, j),
                   tree_size(ys[j]) + ordered(i, j + 1),
                   matrix_minimum(xs[i], ys[j]) + ordered(i + 1, j + 1))

    @cache
    def unordered(i, remaining):
        if i == len(xs):
            return sum(tree_size(ys[j]) for j in remaining)
        best = tree_size(xs[i]) + unordered(i + 1, remaining)
        for pos, j in enumerate(remaining):
            rest = remaining[:pos] + remaining[pos + 1:]
            best = min(best, matrix_minimum(xs[i], ys[j]) + unordered(i + 1, rest))
        return best

    operands = (unordered(0, tuple(range(len(ys)))) if left[0] == right[0] and left[0] in COMMUTATIVE
                else ordered(0, 0))
    return int(left[0] != right[0]) + operands


@cache
def declaration_paths(left, right):
    paths = {}
    for n in range(min(len(left), len(right)) + 1):
        for source in combinations(range(len(left)), n):
            for target in combinations(range(len(right)), n):
                links = tuple(zip(source, target))
                q = len(left) + len(right) - 2 * n + sum(left[i] != right[j] for i, j in links)
                paths.setdefault(q, []).append(links)
    return paths


def minimum_by_declarations(left, right, *, only_minimum_q=False):
    # Each monotone injection determines which declared variables may coincide
    # at zero cost in the matrix. Every other original read costs a node update.
    ln, lc, lt = read_expression(left)
    rn, rc, rt = read_expression(right)
    require(set(ln).isdisjoint(rn), "fixtures need distinct original names on both sides")
    paths = declaration_paths(lc, rc)
    frontier = {}
    for q in ([min(paths)] if only_minimum_q else paths):
        for links in paths[q]:
            names = {ln[i]: rn[j] for i, j in links}
            m = matrix_minimum(relabel(lt, names), rt)
            if q not in frontier or m < frontier[q][0]:
                frontier[q] = (m, [links])
            elif m == frontier[q][0]:
                frontier[q][1].append(links)
    return frontier


def check_tied_gap_minimum():
    domains = CASES["gap"][0]
    left = expression("p", domains, ("lone", "set", "set", "lone"))
    right = expression("q", domains, ("set", "lone", "lone", "set"), rhs=1)
    first = tuple(zip(range(3), range(1, 4)))
    second = tuple(zip(range(1, 4), range(3)))
    for source, target, best, alternative in ((left, right, first, second), (right, left, second, first)):
        ns, cs, ts = read_expression(source)
        nt, ct, tt = read_expression(target)
        for links, matrix in ((best, 7), (alternative, 8)):
            require(2 + sum(cs[i] != ct[j] for i, j in links) == 3, "original gapped tariff changed")
            require(matrix_minimum(relabel(ts, {ns[i]: nt[j] for i, j in links}), tt) == matrix,
                    "tied declaration paths have the wrong source matrix costs")
        frontier = minimum_by_declarations(source, target)
        require(min(frontier) == 3 and frontier[3] == (7, [best]), "incorrect selection among minimum paths")


def check_actions(actions, left, right, quantifier, source_labels, target_labels, links):
    ln, lc, _ = left
    rn, rc, _ = right
    require(actions[0] == dict(stage="declarationPermutation", source=list(range(len(lc))),
                               target=list(range(len(rc))), cost=0), "reordered source declaration")
    declarations = [op for op in actions[1:] if op["stage"] == "declaration"]
    matrix = [op for op in actions[1:] if op["stage"] == "matrix"]
    require(actions[1:] == declarations + matrix, "interleaved declaration and matrix operations")
    require([op["source"] for op in declarations if op["source"] is not None] == list(range(len(lc)))
            and [op["target"] for op in declarations if op["target"] is not None] == list(range(len(rc))),
            "declaration program consumed the wrong original slots")
    require(tuple((op["source"], op["target"]) for op in declarations
                  if op["source"] is not None and op["target"] is not None) == links,
            "keep/update changed a source-selected binder link")
    for op in declarations:
        i, j = op["source"], op["target"]
        kind = "insert" if i is None else "delete" if j is None else "keep" if lc[i] == rc[j] else "update"
        a = None if i is None else [quantifier, "A", lc[i].upper(), "0"]
        b = None if j is None else [quantifier, "A", rc[j].upper(), "0"]
        require((i is not None or j is not None) and (op["kind"], op["cost"], op["sourceTuple"], op["targetTuple"])
                == (kind, int(kind != "keep"), a, b), "misplaced original declaration operation")

    by_path = {}
    covered = {"source": set(), "target": set()}
    variable_map = {ln[i]: rn[j] for i, j in links}
    for op in matrix:
        a, b, kind = op["source"], op["target"], op["kind"]
        if kind == "node":
            require(a in source_labels and b in target_labels, "unknown matrix node")
            x, y = source_labels[a], target_labels[b]
            require(op["cost"] == int(variable_map.get(x, x) != y), "wrong original matrix update charge")
            require(a not in covered["source"] and b not in covered["target"], "reused a matrix node")
            covered["source"].add(a)
            covered["target"].add(b)
            by_path[a] = b
        else:
            require(kind in ("delete", "insert"), "unknown matrix edit")
            side, path, labels = ("source", a, source_labels) if kind == "delete" else ("target", b, target_labels)
            require((b is None if kind == "delete" else a is None) and path in labels, "invalid subtree endpoint")
            subtree = {p for p in labels if p == path or p.startswith(path + "/")}
            require(len(subtree) == op["cost"] and subtree.isdisjoint(covered[side]), "wrong subtree charge")
            covered[side].update(subtree)
    require(covered["source"] == source_labels.keys() and covered["target"] == target_labels.keys(),
            "matrix operations did not cover both original trees exactly once")
    require(by_path.get("$") == "$", "wrong matrix root")
    children = {}
    for a, b in by_path.items():
        if a == "$":
            continue
        parent_a, side_a = a.rsplit("/", 1)
        parent_b, side_b = b.rsplit("/", 1)
        require(by_path.get(parent_a) == parent_b, "matrix move jumped between parents")
        if source_labels[parent_a] != target_labels[parent_b] or source_labels[parent_a] not in COMMUTATIVE:
            children.setdefault(parent_a, []).append((int(side_a), int(side_b)))
    for pairs in children.values():
        require(sorted(pairs) == sorted(pairs, key=lambda p: p[1]), "matrix move exchanged ordered children")
    return sum(op["cost"] for op in matrix)


def verify_source_actions(expressions, row, *, require_unique=False):
    left, right = (expressions[row[key]] for key in ("a", "b"))
    left_data, right_data = read_expression(left), read_expression(right)
    frontier = minimum_by_declarations(left, right, only_minimum_q=True)
    # CanDis charges the minimum declaration path first, then minimizes the
    # matrix cost among programs that replay that path on the same owner map.
    q = min(frontier)
    m, choices = frontier[q]
    if require_unique:
        require(len(choices) == 1, "fixture no longer has a unique minimum declaration/owner witness")
    expected = [q + m, 0, q, m]
    for key in ("fast", "certified", "fastReplay", "certifiedReplay"):
        require(row[key] == expected, f"{key} {row[key]} differs from source oracle {expected}")
    require(row["status"] == "MATCHED" and row["reason"] == "CHECKED_NATIVE_ACTIONS_EQUAL"
            and row["fastActions"] == row["certifiedActions"], "engines selected different original actions")
    for key in ("endpointCorrespondenceChecked", "sourceCertificatesChecked", "fixedChoiceReplaysChecked",
                "scanCostBindingChecked"):
        require(row[key] is True, f"missing {key}")
    links = tuple((op["source"], op["target"]) for op in row["fastActions"] if op["stage"] == "declaration"
                  and op["source"] is not None and op["target"] is not None)
    require(links in choices, "selected declaration paths did not attain the source minimum")
    quantifier = left.split(" ", 1)[0].upper()
    require(right.startswith(quantifier.lower() + " "), "quantifier changed outside fixture scope")
    labels = [dict(tree_paths(data[2])) for data in (left_data, right_data)]
    cost = check_actions(row["fastActions"], left_data, right_data, quantifier, *labels, links)
    require(cost == m, f"selected program did not replay minimum source matrix charge {m}")
    return expected, links


def verify_row(expressions, row, *, require_unique=True):
    expected, links = verify_source_actions(expressions, row, require_unique=require_unique)
    left, right = (expressions[row[key]] for key in ("a", "b"))
    left_data, right_data = read_expression(left), read_expression(right)
    endpoints = row["dependencyMatrixEndpoints"]
    require(len(endpoints) == 2, "incomplete matrix source witnesses")
    for nodes, (names, _, tree) in zip(endpoints, (left_data, right_data)):
        check_dependency_endpoint(nodes, dict(tree_paths(tree)), names)
    for arm in ("fast", "certified"):
        check_dependency_maps(arm, row[arm + "DependencyMaps"], left_data[1], right_data[1], dict(links))
    if row["a"].startswith("gap."):
        frontier = minimum_by_declarations(left, right)
        require(expected == [10, 0, 2, 8] and frontier[4][0] == 0, "wrong minimum selection for rotation")
    return expected


def check_ordered_programs(rows):
    digest = hashlib.sha256()
    for pair, row in rows.items():
        digest.update(native_program(pair, row))
    require(digest.hexdigest() == ORDERED_PROGRAMS_SHA, "full ordered native programs changed")


def reject_tampering(expressions, rows):
    from copy import deepcopy

    # Move a unit charge to an unrelated leaf in both arms. Totals, action
    # counts, and inter-engine agreement survive.
    changed = deepcopy(rows["relation.left", "relation.right"])
    for arm in ("fastActions", "certifiedActions"):
        edits = [op for op in changed[arm] if op["stage"] == "matrix"]
        next(op for op in edits if op["cost"] == 0)["cost"] = 1
        next(op for op in reversed(edits) if op["cost"] == 1)["cost"] = 0
    # Substitute a real but foreign guard owner at the same apparent coordinate.
    forged = deepcopy(rows["unionedge.left", "unionedge.right"])
    guard = next(n for n in forged["dependencyMatrixEndpoints"][0]
                 if n["certifiedPath"].startswith("$/0/3/1/") and n["sourceName"] == "p1")
    guard["originalOwner"] = owner_path(0)
    gap = deepcopy(rows["gap.left", "gap.right"])
    for arm in ("fastActions", "certifiedActions"):
        keeps = [op for op in gap[arm] if op["stage"] == "declaration" and op["kind"] == "keep"]
        keeps[0]["target"], keeps[1]["target"] = keeps[1]["target"], keeps[0]["target"]
    shortcut = deepcopy(rows["gap.right", "gap.left"])
    for key in ("fast", "certified", "fastReplay", "certifiedReplay"):
        shortcut[key] = [4, 0, 4, 0]
    for label, row in (("foreign matrix charge", changed), ("forged range owner", forged),
                       ("permuted gapped keep", gap), ("wrong minimum-selection policy", shortcut)):
        try:
            verify_row(expressions, row)
        except ValueError:
            continue
        raise ValueError(f"accepted {label}")

    same_cost = deepcopy(rows)
    r = same_cost["edge.left", "edge.right"]
    for arm in ("fastActions", "certifiedActions"):
        r[arm][-1], r[arm][-2] = r[arm][-2], r[arm][-1]
    verify_row(expressions, r)
    try:
        check_ordered_programs(same_cost)
    except ValueError:
        return
    raise ValueError("accepted an equal-cost operation reorder")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new output directory for a fresh JDK 17 run")
    mode.add_argument("--verify-rows", type=Path, help="recheck the saved output and tamper controls")
    mode.add_argument("--source-only", action="store_true", help="compute the exact source-derived costs")
    parser.add_argument("--classes", type=Path, help="compiled CanDis workspace (required with --output)")
    args = parser.parse_args()
    check_tied_gap_minimum()
    endpoints, pairs = fixtures()
    if args.source_only:
        for a, b in pairs:
            f = minimum_by_declarations(endpoints[a], endpoints[b])
            print(a, b, {q: f[q][0] for q in sorted(f)})
        return
    if args.output:
        if not args.classes:
            parser.error("--output requires --classes")
        out = args.output.resolve()
        out.mkdir()
        inputs = out / "endpoints.json"
        jobs = out / "pairs.tsv"
        inputs.write_text(json.dumps(endpoints, indent=2, sort_keys=True) + "\n")
        jobs.write_text("".join(a + "\t" + b + "\n" for a, b in pairs))
        cp = f"{args.classes.resolve(strict=True)}:{ROOT}/lib/*"
        driver = out / "driver"
        driver.mkdir()
        subprocess.run(["javac", "--release", "17", "-cp", cp, "-d", driver,
                        Path(__file__).with_name("BinderMultiplicityProbe.java"),
                        Path(__file__).with_name("DependentGraphTamperProbe.java")], check=True)
        java = ["java", "-ea", "-Xmx650m", "-XX:+UseSerialGC", "-XX:ActiveProcessorCount=2",
                f"-Djava.io.tmpdir={out}", "-cp", f"{driver}:{cp}"]
        with (out / "probe.log").open("w") as log:
            subprocess.run([*java, "is.fivefivefive.CanDis.BinderMultiplicityProbe", inputs, jobs,
                            out / "rows.jsonl", "--all-dependency-witnesses"],
                           stdout=log, stderr=subprocess.STDOUT, check=True)
        with (out / "native-tamper.log").open("w") as log:
            subprocess.run([*java, "is.fivefivefive.CanDis.DependentGraphTamperProbe", inputs],
                           stdout=log, stderr=subprocess.STDOUT, check=True)
        print("Native compareCaptured rejected all 14 altered executable receipts.")
    else:
        out = args.verify_rows
    require(json.loads((out / "endpoints.json").read_text()) == endpoints, "saved Alloy inputs changed")
    require((out / "pairs.tsv").read_text().splitlines() == ["\t".join(p) for p in pairs],
            "saved directed pairs changed")
    rows = [json.loads(line) for line in (out / "rows.jsonl").read_text().splitlines()]
    require([(r["a"], r["b"]) for r in rows] == pairs, "incomplete directed captures")
    for (a, b), row in zip(pairs, rows):
        print(a, b, verify_row(endpoints, row))
    captured = dict(zip(pairs, rows))
    check_ordered_programs(captured)
    reject_tampering(endpoints, captured)
    print("All 8 directed source witnesses and ordered programs passed. Rejected 5 tamper controls.")


if __name__ == "__main__":
    main()
