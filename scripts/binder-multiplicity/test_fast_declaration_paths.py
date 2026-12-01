"""Replay the 32 Fast declaration paths missing on the v3.5 graph neighborhood."""
import argparse
from copy import deepcopy
from hashlib import sha256
from itertools import groupby
import json
import os
from pathlib import Path
import re
import subprocess

from test_graph_neighborhood import CARDS, cohort
from test_dependent_graph_edits import source_lower_bound, verify_source_actions, check_matrix_actions, declaration_paths, matrix_minimum, read_expression, relabel, tree_paths
from verify_binder_multiplicity_cohort import ROOT, checked_rows, native_program, pair_bytes, require, run, validate_row, vector

PAIRS_SHA = "aca012779116b95eed45fdfc854daecfb2621acd3e8c8628aa640079e6fa234c"
# Formerly uncheckable off-grid controls, retained in both directions.
COMPLETION_CONTROL = {
    "eded173fb552": "all x:one (A),y:set (A),z:lone (x.r),w:one (y.s) | x.r=y and z.s=w",
    "87e7cc1a8462": "all x:set (A),y:lone (A),z:one (y.r),w:set (x.s) | no (x+y+z+w)",
}
OFF_GRID_EXPRESSIONS = {
    "e18ea7d6a8b1": "all x:set (A),y:lone (A),z:one (y.r),w:set (x.s) | x.r=y and z.s=w",
    "63716454a3a5": "all x:one (A),y:set (B),z:lone (x.r),w:one (y.s) | x.r=y and z.s=w",
    "c29bbb7ae5a2": "all x:set (A),y:lone (B),z:one (y.r),w:set (x.s) | x.r=y and z.s=w",
    "0a902e635a1b": "all x:one (A),y:one (B),z:one (x.r),w:one (y.s) | x.r=y and z.s=w",
    "ef3320224174": "all x:set (A),y:set (B),z:set (y.r),w:set (x.s) | (x->y) in (w->z)",
    "f7291aaf75c7": "all x:one (A),y:one (A),z:one (x.r),w:one (y.s) | x.r=y and z.s=w",
    "e318e0a7b1cb": "all x:one (A),y:one (A),z:one (y.r),w:lone (x.s) | x.r=y and z.s=w",
}
REDIRECTED_READS = ("f7291aaf75c7", "e318e0a7b1cb")
EXCHANGED_LEAVES = ("0a902e635a1b", "ef3320224174")
# Eight uniform directions and the two exchanged-leaf matches on v47/v31.
PREVIOUS_MATCHED_PROGRAMS_SHA = "cb526af67d78bb4c2420376e90380f865311ad9b308bf158bc42049d76082a88"
WIDENED_EXPRESSIONS = {
    "573947b34bbe": "all x:set (A),y:set (A),z:set (x.r),w:lone (y.s) | x.r=y and z.s=w",
    "7e536deb38af": "all x:lone (A),y:lone (A),z:lone (y.r),w:lone (x.s) | x.r=y and z.s=w",
    "4e9c93ba855b": "all x:set (A),y:set (B),z:set (x.r),w:lone (y.s) | x.r=y and z.s=w",
    "b798f3c4bb13": "all x:lone (A),y:lone (B),z:lone (y.r),w:lone (x.s) | x.r=y and z.s=w",
    "1d4213566b2e": "all x:one (A),y:set (x),z:lone (x.r),w:one (x.r) | x not in y and no z and no w",
    "254ec25a7514": "all x:set (A),y:lone (x),z:one (x.r),w:set (x.r) | x.r=y and z.s=w",
    "0f328493b03f": "all x:set (A),y:lone (x),z:one (x.r),w:set (x.s) | x.r=y and z.s=w",
}
WIDENED = {("573947b34bbe", "7e536deb38af"), ("4e9c93ba855b", "b798f3c4bb13"),
           ("1d4213566b2e", "254ec25a7514"), ("1d4213566b2e", "0f328493b03f")}
PREVENT_EXPRESSIONS = {
    "5b136107561a": "all x:set (A),y:lone (A),z:one (y.r),w:set (x.s) | some (x.r+y.r+z.r+w.r)",
    "f05731fdbf52": "all x:lone (A),y:lone (A),z:lone (y.r),w:lone (x.s) | (x->y) in (w->z)",
}
BOUNDARY_PAIRS = {
    ("eded173fb552", "87e7cc1a8462"),
    ("eded173fb552", "5b136107561a"),
    ("573947b34bbe", "f05731fdbf52"),
    ("eded173fb552", "e18ea7d6a8b1"),
    ("63716454a3a5", "c29bbb7ae5a2"),
    REDIRECTED_READS,
    EXCHANGED_LEAVES,
}


def enrollment():
    endpoints, families = cohort()
    expressions = json.loads(endpoints)
    abbreviations = {card: short for short, card in CARDS.items()}
    rotation = {"oslo", "slos"}
    uniform = {"oooo", "ssss"}
    pairs = []
    for pair, family in families.items():
        if family not in ("symmetric", "symmetricChanged", "differentRoots"):
            continue
        cards = {"".join(abbreviations[card] for card in read_expression(expressions[key])[1]) for key in pair}
        if cards == rotation or (family == "differentRoots" and cards == uniform):
            pairs.append(pair)
    pairs.sort()
    require(len(pairs) == 32 and sha256(pair_bytes(pairs)).hexdigest() == PAIRS_SHA,
            "changed v3.5 missing-path enrollment")
    for key, expression in (COMPLETION_CONTROL | OFF_GRID_EXPRESSIONS | WIDENED_EXPRESSIONS | PREVENT_EXPRESSIONS).items():
        require(key == sha256(expression.encode()).hexdigest()[:12], "changed control expression")
        expressions[key] = expression
    off_grid = [pair for a, b in BOUNDARY_PAIRS | WIDENED for pair in ((a, b), (b, a))]
    return json.dumps(expressions, sort_keys=True, indent=2).encode(), sorted(pairs + off_grid)


def endpoint(scope, atoms):
    names, cards, _ = read_expression(scope)
    quantifier = scope.split()[0].upper()
    aliases, order = {}, []
    for atom in atoms:
        alias, name, owner, _, _ = json.loads(atom["admission"])
        slot = names.index(name)
        require(atom["occurrence"] == f"phase/0/declaration/{slot}" and owner == f"root/predicate[0]/decl[{slot}]@pos"
                and atom["tuple"] == [quantifier, "A", cards[slot].upper(), "0"], "substituted declaration atom")
        aliases[alias] = name
        order.append(name)
    require(len(order) == len(names) == len(aliases) and set(order) == set(names), "missing or repeated binder")
    return aliases, order, tuple(cards[names.index(name)] for name in order)


def verify_path(source, target, receipt, mapping, fast):
    left, source_order, left_cards = endpoint(source, receipt["source"])
    right, target_order, right_cards = endpoint(target, receipt["target"])
    selected = {left[a]: right[b] for a, b in mapping.items()}
    declarations = declaration_paths(left_cards, right_cards)
    require(fast[2] == min(declarations), "selected declaration cost is above the fixed-order minimum")
    diagonals = []
    for side, key in (("source", "leftIndex"), ("target", "rightIndex")):
        indices = []
        for op in receipt["operations"]:
            index = op[key]
            require(index >= -1 and (op[side] is None if index < 0 else op[side] == receipt[side][index]),
                    "declaration action names the wrong occurrence")
            if index >= 0:
                indices.append(index)
        require(indices == list(range(len(receipt[side]))), "incomplete or reordered declaration execution")
    for op in receipt["operations"]:
        i, j = op["leftIndex"], op["rightIndex"]
        require(i >= 0 or j >= 0, "empty declaration action")
        cost = int(i < 0 or j < 0 or left_cards[i] != right_cards[j])
        require(op["cost"] == cost, "incorrect declaration charge")
        if i >= 0 and j >= 0:
            diagonals.append((i, j))
    require(tuple(diagonals) in declarations[fast[2]] and receipt["cost"] == receipt["replayedCost"] == fast[2],
            "emitted declaration path is not a minimum")
    links = {source_order[i]: target_order[j] for i, j in diagonals}
    require(links == selected, "native declaration diagonals differ from the matrix-selected binders")
    _, _, left_matrix = read_expression(source)
    _, _, right_matrix = read_expression(target)
    require(matrix_minimum(relabel(left_matrix, links), right_matrix) == fast[3],
            "the same original binder assignment fails to reproduce the Fast matrix cost")


def verify_exchanged_leaves(row):
    score = [15, 0, 4, 11]
    validate_row(row, score)
    path = row["fastDeclarationPath"]
    for record in (path["nativeProgram"], path["slice"]["components"][0]["receipt"]):
        moves = record["operations"]
        require(len(moves) == 4 and all(move["leftIndex"] >= 0 and move["rightIndex"] >= 0 for move in moves),
                "missing original declaration link on exchanged leaves")
        source = [json.loads(move["source"]["admission"]) for move in moves]
        target = [json.loads(move["target"]["admission"]) for move in moves]
        require({a[1]: b[1] for a, b in zip(source, target)} == dict(zip("xyzw", "xywz"))
                and {a[0]: b[0] for a, b in zip(source, target)} == path["matrixMapping"]
                and record["cost"] == sum(move["cost"] for move in moves) == score[2],
                "changed exchanged-leaf owners or charges")


def certified_names(bindings, data):
    names, cards, _ = data
    result = {}
    for binding in bindings:
        i = binding["ordinal"]
        require(binding["bindingPath"] == f"root/predicate[0]/decl[{i}]@pos"
                and binding["cardinality"] == cards[i].upper() and binding["role"] == "MATRIX",
                "Certified matrix binding does not name its original declaration")
        result[binding["vectorIndex"]] = names[i]
    require(set(result) == set(range(len(names))) and set(result.values()) == set(names),
            "incomplete Certified matrix owner context")
    return result


def check_widened_declarations(program, arm, sides, owners, q, path, quantifier):
    names_by_side = []
    for side, (names, cards, _) in zip(("source", "target"), sides):
        order = []
        for atom in program[side]:
            if arm == "certified":
                occurrence = json.loads(atom["occurrence"])
                i = occurrence[-1]
                bindings = {b["ordinal"]: b for b in path[side + "Bindings"]}
                require(occurrence == [False, 0, "", bindings[i]["coordinate"], i], "foreign Certified declaration occurrence")
            else:
                _, name, owner, _, _ = json.loads(atom["admission"])
                i = names.index(name)
                require(owner == f"root/predicate[0]/decl[{i}]@pos" and atom["occurrence"] == f"phase/0/declaration/{i}",
                        "foreign Fast declaration occurrence")
            require(0 <= i < len(names) and atom["tuple"] == [quantifier, "A", cards[i].upper(), "0"],
                    "wrong original multiplicity on declaration")
            order.append(names[i])
        require(len(order) == len(names) and set(order) == set(names), "declaration order omits or repeats an owner")
        names_by_side.append(order)
    moves = program["operations"]
    require(program["sliceReplayChecked"] and len(moves) == len(owners), "incomplete declaration path")
    for i, move in enumerate(moves):
        source, target = program["source"][i], program["target"][i]
        cost = int(source["tuple"] != target["tuple"])
        require(move["leftIndex"] == move["rightIndex"] == i and move["source"] == source and move["target"] == target
                and move["cost"] == cost and move["kind"] == ("update" if cost else "keep"),
                "declaration move misstates its original atom, order or charge")
    require(dict(zip(*names_by_side)) == owners and program["cost"] == program["replayedCost"] == q
            and sum(op["cost"] for op in moves) == q, "declaration path disagrees with the matrix owner map")


def check_widened_matrix(operations, arm, sides, names_by_vector, owners, expected):
    labels = [dict(tree_paths(side[2])) for side in sides]
    projected = []
    for op in operations:
        kind = op["kind"]
        require(kind in ("insert", "delete", "metric-align", "read-keep", "update"), "unknown matrix operation")
        require(op["cost"] == int(kind in ("insert", "delete", "update")), "incorrect unit matrix operation charge")
        step = {"kind": kind if kind in ("insert", "delete") else "node", "cost": op["cost"]}
        for i, (side, node) in enumerate((("source", "before"), ("target", "after"))):
            native = op[side]
            path = None if native is None else native.replace("root", "$").replace("/child/", "/")
            step[side] = path
            if path is None:
                require(op[node] is None, "orphaned matrix node payload")
                continue
            head = json.loads(op[node]["head"])
            label = head[0]
            if label == "VARIABLE":
                label = names_by_vector[i][head[2]] if arm == "certified" else head[2]
            elif label == "GLOBALBINDING":
                label = (head[1].split(";")[0].removeprefix("identity=").removeprefix("alloy/signature/")
                         if arm == "certified" else head[2])
            require(labels[i].get(path) == label, "matrix action names the wrong original field, owner or guard")
        projected.append((op["premise"], step))
    edits, premise_order = [], []
    for premise, group in groupby(projected, key=lambda record: record[0]):
        require(re.fullmatch(r"derivation(?:/children/\d+/edit)*", premise), "invalid matrix premise")
        premise_order.append(tuple(map(int, re.findall(r"\d+", premise))))
        steps = [step for _, step in group]
        root = steps[0]
        if root["kind"] in ("delete", "insert"):
            index = int(root["kind"] == "insert")
            side = ("source", "target")[index]
            path = root[side]
            subtree = [p for p in labels[index] if p == path or p.startswith(path + "/")]
            require([s[side] for s in steps] == subtree and all(s["kind"] == root["kind"] for s in steps),
                    "incomplete or reordered unit edits for a matrix subtree")
            root = dict(root, cost=len(steps))
        else:
            require(len(steps) == 1, "repeated matrix alignment for one premise")
        edits.append(root)
    require(premise_order == sorted(set(premise_order)), "matrix program did not execute premises in order")
    require(check_matrix_actions(edits, *labels, owners) == expected, "wrong source-derived matrix cost")


def verify_widened(pair, row, expressions):
    sides = tuple(read_expression(expressions[key]) for key in pair)
    score, choices = source_lower_bound(*sides)
    for arm in ("fast", "certified"):
        require(vector(row, arm) == vector(row, arm + "Replay") == score, f"{arm} misses source minimum on {pair}")
        path = row[arm + "DeclarationPath"]
        if arm == "certified":
            names = [certified_names(path[side + "Bindings"], data) for side, data in zip(("source", "target"), sides)]
            owners = {names[0][i]: names[1][j] for i, j in enumerate(path["matrixMapping"])}
            native, = [p for p in path["nativePrograms"] if p["source"]]
        else:
            native = path["nativeProgram"]
            names = [{json.loads(atom["admission"])[0]: json.loads(atom["admission"])[1] for atom in native[side]}
                     for side in ("source", "target")]
            owners = {names[0][a]: names[1][b] for a, b in path["matrixMapping"].items()}
        require(tuple(sides[1][0].index(owners[n]) for n in sides[0][0]) in choices,
                "matrix owner map does not attain the source minimum")
        receipt, = [c["receipt"] for c in path["slice"]["components"] if c["phase"] == 0]
        for program in (native, receipt):
            check_widened_declarations(program, arm, sides, owners, score[2], path, expressions[pair[0]].split()[0].upper())
        check_widened_matrix(path["matrixOperations"], arm, sides, names, owners, score[3])
    if row["status"] == "MATCHED":
        validate_row(row, score)
    verify_source_actions(expressions, row)


def reject_widened_tampering(pair, row, expressions):
    def rejected(test_row, expected):
        try:
            verify_widened(pair, test_row, expressions)
        except ValueError as error:
            require(str(error) == expected, f"unexpected rejection on {pair}: {error}")
            return
        raise ValueError(f"accepted altered original-owner program on {pair}: {expected}")

    for arm in ("fast", "certified"):
        damaged = deepcopy(row)
        path = damaged[arm + "DeclarationPath"]
        receipt, = [c["receipt"] for c in path["slice"]["components"] if c["phase"] == 0]
        receipt["operations"][0]["target"] = receipt["operations"][1]["target"]
        rejected(damaged, "declaration move misstates its original atom, order or charge")
        damaged = deepcopy(row)
        operations = damaged[arm + "DeclarationPath"]["matrixOperations"]
        operations[0], operations[1] = operations[1], operations[0]
        rejected(damaged, "matrix program did not execute premises in order")
        operations[0], operations[1] = operations[1], operations[0]
        paid = next(op for op in operations if op["kind"] == "update")
        root = operations[0]
        paid["kind"], root["kind"] = root["kind"], paid["kind"]
        paid["cost"], root["cost"] = root["cost"], paid["cost"]
        rejected(damaged, "wrong original matrix update charge")


def verify(directory, endpoints, pairs):
    expressions = json.loads(endpoints)
    missing = []
    uniform_matches = 0
    projected_count = 0
    previous_matches = sha256()
    for (a, b), row in checked_rows(directory, pairs, sha256(endpoints).hexdigest(), sha256(pair_bytes(pairs)).hexdigest()):
        validate_row(row, None)
        if "coScopedPresentation" in row:
            verify_widened((a, b), row, expressions)
            require(row.get("coScopeTamperRejections") == 6, "missing native co-scope tampering checks")
            projected_count += 1
            if (a, b) in WIDENED or (b, a) in WIDENED:
                reject_widened_tampering((a, b), row, expressions)
            continue
        if EXCHANGED_LEAVES in ((a, b), (b, a)):
            verify_exchanged_leaves(row)
            previous_matches.update(native_program((a, b), row) + bytes(vector(row, "fast")))
            continue
        fast = vector(row, "fast")
        require(fast == vector(row, "fastReplay"), f"Fast scalar and executed trace disagree for {a} -> {b}")
        decision = row["fastDeclarationPath"]
        components = decision["slice"].get("components")
        if not components:
            missing.append((a, b, decision["slice"].get("error")))
            continue
        require(len(components) == 1 and components[0]["phase"] == 0, "expected one flat phase")
        require(row.get("fastDeclarationTamperRejections") == 3,
                f"missing native replay rejection for a removed receipt, swapped order or changed guard owner: {a} -> {b}")
        for receipt in (decision["nativeProgram"], components[0]["receipt"]):
            verify_path(expressions[a], expressions[b], receipt, decision["matrixMapping"], fast)
        target = expressions[a] if " b0:" in expressions[a] else expressions[b]
        if read_expression(target)[1] == ("set",) * 4:
            matrix = 2 if " | b3.s=b0 " in target else 1
            validate_row(row, [4 + matrix, 0, 4, matrix])
            previous_matches.update(native_program((a, b), row) + bytes(fast))
            uniform_matches += 1
    require(not missing, f"{len(missing)}/32 missing declaration paths; first refusal {missing[:1]}")
    require(uniform_matches == 8, "lost a uniform distinct-root match")
    require(previous_matches.hexdigest() == PREVIOUS_MATCHED_PROGRAMS_SHA,
            "v47 scores or complete ordered actions changed on the ten previous focused matches")
    require(projected_count == 44, "missing source-checked native presentations")
    print(f"All {len(pairs)} directions matched. All 32 recovered paths execute and all ten prior matches "
          "retain their scores and ordered edits. Both native programs attain the source minimum in 44 "
          "directions, with 264 rejected domain, owner or map mutations and 48 rejected edit mutations.")



def verify_reordered_guard_paths(output, classes):
    classpath = os.pathsep.join((str(classes.resolve()), str(ROOT / "lib/*")))
    probe = output / "probe"
    source = Path(__file__).with_name("GuardedCarrierPathTest.java")
    subprocess.run(["javac", "--release", "17", "-cp", classpath, "-d", probe, source], check=True)
    with (output / "reordered-guard-paths.log").open("w") as log:
        subprocess.run(["java", "-Xmx320m", "-XX:ActiveProcessorCount=1", "-cp", os.pathsep.join((str(probe), classpath)),
                        "is.fivefivefive.CanDis.core.GuardedCarrierPathTest"], stdout=log, stderr=subprocess.STDOUT, check=True)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    mode = cli.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for native captures")
    mode.add_argument("--verify-rows", type=Path, help="recheck a previous capture")
    cli.add_argument("--classes", type=Path, help="reuse precompiled classes or the measured JAR")
    args = cli.parse_args()
    if args.verify_rows and args.classes:
        cli.error("use --classes only with --output")
    endpoints, pairs = enrollment()
    if args.output:
        run(args.output.resolve(), args.classes, 1, endpoints, pairs, probe_option="--fast-declaration-paths")
    verify(args.output or args.verify_rows, endpoints, pairs)
    if args.output:
        verify_reordered_guard_paths(args.output, args.classes or args.output / "classes")
