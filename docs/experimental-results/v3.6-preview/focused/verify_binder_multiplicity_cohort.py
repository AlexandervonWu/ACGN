#!/usr/bin/env python3
"""Replay the 3,876 binder multiplicity comparisons or the 384 wider-prefix comparisons (JDK 17+).

From the repository root:
    python3 scripts/verify_binder_multiplicity_cohort.py --output /tmp/binder-cohort
Add --wider for the 384 distinct wider-prefix comparisons.
Use --classes DIR for a precompiled workspace, or --verify-rows DIR to check saved output.
"""
import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from copy import deepcopy
from functools import cache
import hashlib
from itertools import groupby, permutations, product
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "scripts/binder-multiplicity"
ENDPOINTS_SHA = "e70ec7e4106c5744bcb93056beb3ea9e9417d23aea8ff409356f74eb7b479b0c"
PAIRS_SHA = "1eb3957ec70e847cd3bb502cbce1cdda8990af1b89dbc72df251967c705dacce"
BASELINE_SHA = "0c350f3d9453bb7211cab62bdb8834e68b620868b674ed2c94c079fd7dbbbf91"
# Both ordered program arrays from the independently captured 1,776-prior-match study.
MATCHED_PROGRAMS_SHA = "c277bbdeb34028f1cb17e9489f7516f4e511eb8e57f2ea827995d825a081667b"
# Excluding eight lower-cost disjoint witnesses leaves this exact v39 digest.
PRESERVED_V39_PROGRAMS_SHA = "01f96b52e447ed0efa41ae44566d54041033e1ffedd2ba5e7cdb9f4fe369d249"
V41_NATIVE_BASELINE_SHA = "315b02383a3c03a15fedb5d846e6a436462e7d16941aece623dfc84984007db0"
V41_MATCHED_PROGRAMS_SHA = "3455c9f63a6cd0c09094e8373ba91bd7d442a60d39555c5990ccdb16ed36fb32"
V41_COMPONENTS_SHA = "9915dd8839ea3799a7ca5ac5387e2b92d7dd3cf4791861e275578b118d2dddbd"
NEW_MATCHED_PROGRAMS_SHA = "9db256ded7379e39204a184266360f50c4962ba6d84283f4587cc34398e43d41"
WIDER_MULTIPLICITIES = ("one one one", "one set lone", "set set set", "some lone set", "set lone set")
WIDER_ENDPOINTS_SHA = "ab6f0175cca33d127e79d0c10a979c70d26ae64cc5d6452296b1eeb681d2a50f"
WIDER_PAIRS_SHA = "a789b441e83d066bf75fb2a5c23add497dcff65767e29ee80faa583180ad2528"
WIDER_EXCEPTIONS_SHA = "a587edc216372a7d422f08448610c7c8a831ad51334e0f8573d39d5d65ca419b"
WIDER_PREVIOUS_COSTS_SHA = "573f810ca1955f0b3deaa9caf8465562f5be0436d9edbb7b159721377f9c6ce7"
WIDER_PREVIOUS_PROGRAMS_SHA = "5c4e3d7d40c9a6c27864eeedee878bc329f57d8a480283307a303c4c8eecb09d"
WIDER_NEW_PROGRAMS_SHA = "fbe86d02e5b99cc940e1f5fc6402db61958f0f58ac1d86ecbd8914a1c3e175cd"
WIDER_DEPENDENCY_PROGRAMS_SHA = "a371f4ed8eeb05a874b6606ff76cc87d4157550d6a19efa218cdcbbc9c3422c2"
SHARD_SIZE = 100


def require(condition, message):
    if not condition:
        raise ValueError(message)


def check_digest(data, expected, label):
    require(hashlib.sha256(data).hexdigest() == expected, f"{label} digest differs from the frozen cohort")


def cohort():
    expressions = {}
    cards = [("lone", "set", "LT"), ("set", "lone", "TL"), ("one", "one", "OO"),
             ("one", "set", "OT"), ("lone", "some", "LS"), ("set", "set", "TT")]
    bodies = [("f", "x.r = y"), ("r", "y.r = x")]
    for (q, name), (x, y, card), (suffix, body) in product([("all", "a"), ("some", "s")], cards, bodies):
        flat = f"{q} x: {x} A, y: {y} A"
        local = f"({body}) and z.s=x"
        forms = {
            "simple": (flat, body),
            "dependent": (f"{q} x: {x} A, y: {y} x.r", body),
            "dependentSet": (f"{q} x: {x} A, y: {y} x", body),
            "cross": (f"{q} x: {x} A, y: {y} B", body),
            "crossBack": (f"{q} x: {x} B, y: {y} A", body),
            "domain": (f"{q} x: {x} A, y: {y} (A - B)", body),
            "sameBlockDisjoint": (f"{q} disj x,z: {x} A, y: {y} A", f"({body}) and z.r=x"),
            "separateBlocks": (f"{q} x: {x} A | one z:A | {q} y: {y} A", local),
            "retainedLocal": (flat, f"({body}) and (one z: A | z.r = x and z.s = y)"),
            "rigidHead": (f"one z:A | {flat}", local),
            "rigidTail": (f"{flat} | lone z:A", local),
            "temporal": (flat, f"after ({body})"),
            "temporalOuter": (f"eventually ({flat}", body + ")"),
            "temporalBranches": (flat, f"(after ({body})) and (eventually y.r = x)"),
            "oneblock": (f"one x: {x} A, y: {y} A", body),
        }
        for family, (prefix, matrix) in forms.items():
            expressions[f"{family}_{name}{card}{suffix}"] = f"{prefix} | {matrix}"

    pairs = set()
    for source in expressions:
        family, shape = source.split("_")
        for target in ("aOOf", "aOOr", "sOOf", "sOOr", "aTLf", "aOTf"):
            if shape[0] == target[0]:
                for other in (f"simple_{target}", f"{family}_{target}"):
                    pairs.update(((source, other), (other, source)))
    pairs = sorted(pairs)
    endpoints = (json.dumps(expressions, sort_keys=True, indent=2) + "\n").encode()
    check_digest(endpoints, ENDPOINTS_SHA, "endpoint expressions")
    check_digest(pair_bytes(pairs), PAIRS_SHA, "directed pairs")
    return endpoints, pairs


def wider_cohort():
    # Two-body templates that omit {body} intentionally collapse to one expression.
    templates = {
        "independent3": "all x:{x} A,y:{y} A,z:{z} A | {body}",
        "grouped3": "all disj x,w:{x} A,y:{y} A,z:{z} A | {body} and w.s=x",
        "counting3": "one x:{x} A,y:{y} A,z:{z} A | {body}",
        "head3": "lone w:A | some x:{x} A,y:{y} A,z:{z} A | {body} and w in y",
        "dependent3": "all x:{x} A,y:{y} x,z:{z} y.s | {body}",
        "fork3": "all x:{x} A,y:{y} x,z:{z} x.s | {body}",
        "owners3": "all x:{x} A | lone w:A | all y:{y} A,z:{z} A | {body} and w in z",
        "carriers3": "some x:{x} B,y:{y} A,z:{z} (A-B) | {body}",
        "import3": "some x:{x} A,y:{y} A,z:{z} A | after ({body})",
        "deep2": "all x:{x} A,y:{y} A | after (eventually (x.r = y) and after (y.s=x))",
        "owners2": "some x:{x} A | after (some y:{y} A | x.s=y)",
        "changedDomain2": "all x:{x} A,y:{y} (A-B) | after (x.r=y)",
        "guard2": "all x:{x} A,y:{y} x.s | x.r=y and y.s=x",
        "local2": "all x:{x} A,y:{y} A | (x in y.r) and (one w:B | x.s=w and y.s=x)",
        "unrelated": "all x:{x} B,y:{y} A | no x.r and some y.s",
    }
    bodies = ["x.r=y and z.s=x", "y.r=x and z.s=y"]
    expressions = {}
    candidates = set()
    for family, template in templates.items():
        for i, cards in enumerate(WIDER_MULTIPLICITIES):
            x, y, z = cards.split()
            for j, body in enumerate(bodies):
                expressions[f"{family}_{i}_{j}"] = template.format(x=x, y=y, z=z, body=body)
        for i, j, k in product(range(1, len(WIDER_MULTIPLICITIES)), range(2), range(2)):
            a, b = f"{family}_{i}_{j}", f"{family}_0_{k}"
            candidates.update(((a, b), (b, a)))
        for j in range(2):
            a, b = f"{family}_3_{j}", f"{family}_4_{j}"
            candidates.update(((a, b), (b, a)))
    unique = {}
    for a, b in sorted(candidates):
        unique.setdefault((expressions[a], expressions[b]), (a, b))
    pairs = list(unique.values())
    endpoints = (json.dumps(expressions, sort_keys=True, indent=2) + "\n").encode()
    check_digest(endpoints, WIDER_ENDPOINTS_SHA, "wider endpoint expressions")
    check_digest(pair_bytes(pairs), WIDER_PAIRS_SHA, "wider directed pairs")
    return endpoints, pairs


def pair_bytes(pairs):
    return "".join(f"{a}\t{b}\n" for a, b in pairs).encode()


def components(encoded):
    t, q, m = map(int, encoded.split("/"))
    return [t + q + m, t, q, m]


def baseline(pairs):
    raw = (FIXTURES / "v39-baseline.tsv").read_bytes()
    check_digest(raw, BASELINE_SHA, "v39 baseline")
    sources = {}
    expected = {}
    for line in raw.decode().splitlines():
        if not line.startswith("#"):
            source, mask, prior, witnesses = line.split("\t")
            for item in (() if witnesses == "-" else witnesses.split()):
                target, triple = item.split("=")
                require((source, target) not in expected, f"duplicate score for {source} -> {target}")
                expected[source, target] = components(triple)
            require(source not in sources, f"duplicate baseline source {source}")
            sources[source] = mask, ([] if prior == "-" else prior.split())
    markers = {}
    for source, group in groupby(pairs, key=lambda p: p[0]):
        targets = list(group)
        mask, prior = sources.pop(source)
        require(len(mask) == len(targets), f"wrong baseline width for {source}")
        matched = [pair for pair, mark in zip(targets, mask) if mark == "M"]
        require(len(prior) == len(matched), f"wrong prior-match score count for {source}")
        expected.update((pair, components(score)) for pair, score in zip(matched, prior))
        markers.update(zip(targets, mask))
    require(not sources and Counter(markers.values()) == {"D": 672, "M": 1776, ".": 1428}, "baseline counts")
    required = {pair for pair, marker in markers.items() if marker in ("M", "D")}
    # Swapping these depended-on binders once produced a spurious cheaper score
    # in both arms, so their old agreement is specifically covered too.
    dependency_controls = {(f"{family}_{a}", f"{family}_{b}") for family in ("dependent", "dependentSet")
                           for a, b in (("aTLf", "aLTr"), ("aLTr", "aTLf"))}
    require(expected.keys() == required | dependency_controls, "pinned score witness identities")
    return markers, expected


def native_baseline(pairs):
    data = (FIXTURES / "v41-native-baseline.tsv").read_bytes()
    check_digest(data, V41_NATIVE_BASELINE_SHA, "v41 native baseline")
    masks = dict(line.split("\t") for line in data.decode().splitlines() if not line.startswith("#"))
    states = {}
    for source, group in groupby(pairs, key=lambda p: p[0]):
        targets = list(group)
        mask = masks.pop(source, "M" * len(targets))
        require(len(mask) == len(targets), f"wrong v41 baseline width for {source}")
        states.update(zip(targets, mask))
    require(not masks and Counter(states.values()) == {"M": 3304, "T": 336, "U": 236}, "v41 baseline counts")
    return states


def vector(row, name):
    value = row[name]
    require(type(value) is list and len(value) == 4 and all(type(n) is int and n >= 0 for n in value)
            and value[0] == sum(value[1:]), f"invalid {name} components {value}")
    return value


def validate_row(row, expected):
    score = vector(row, "fast")
    for name in ("certified", "fastReplay", "certifiedReplay"):
        require(vector(row, name) == score, f"{name} disagrees with Fast {score}")
    if expected is not None:
        require(score == expected, f"source-witness score {expected} changed to {score}")
    status = row["status"]
    require(status == "MATCHED", f"expected checked ordered match, observed {status}")
    require(row["reason"] == "CHECKED_NATIVE_ACTIONS_EQUAL" and "firstDifference" not in row, "native mismatch")
    for key in ("endpointCorrespondenceChecked", "sourceCertificatesChecked", "fixedChoiceReplaysChecked", "scanCostBindingChecked"):
        require(row.get(key) is True, f"missing {key}")
    flat = "actions" in row
    counts = row["actions" if flat else "blocks"]
    require(type(counts) is list and len(counts) == 2 and all(type(n) is int and n >= 0 for n in counts)
            and counts[0] == counts[1] and row.get("actionsEqual" if flat else "orderedBlockEffectsEqual") is True,
            "ordered native action evidence disagrees")


def check_domain_guard(pair, row):
    # In this frozen family the second declaration reads the first one.
    side = "target" if pair[0].startswith("simple_") else "source"
    guards = row.get("guardedCarrierMatrixActions")
    require(isinstance(guards, list) and len(guards) == 1, "missing dependent declaration guard")
    guard = guards[0]
    require(guard["side"] == side and guard["ordinal"] == 1 and guard["ownerOrdinals"] == [0]
            and type(guard["occurrence"]) is int and guard["occurrence"] > 0, "wrong dependent declaration owner")
    for arm in ("fast", "certified"):
        index = guard[arm + "Action"]
        actions = row[arm + "Actions"]
        require(type(index) is int and 0 <= index < len(actions), "guard action index outside the native program")
        action = actions[index]
        path = action[side]
        require(action["stage"] == "matrix" and isinstance(path, str) and (guard["matrixPath"] == path
                or action["kind"] == ("insert" if side == "target" else "delete")
                and guard["matrixPath"].startswith(path + "/")), "guard outside its selected matrix action")


def normalize_operation_lineages(operation, ordinals):
    # JVM-wide allocation numbers differ between runs. Preserve every equality
    # of occurrence references across the ordered program and both endpoints.
    for side in ("before", "after"):
        node = operation.get(side)
        if not isinstance(node, dict) or "nativeEvidence" not in node:
            continue
        evidence = json.loads(node["nativeEvidence"])
        for field in ("sourceOccurrenceLineage", "certificationOccurrenceLineage"):
            if field in evidence:
                lineage = evidence[field]
                require(type(lineage) is int, f"invalid {field}")
                if lineage > 0:
                    evidence[field] = ordinals.setdefault(lineage, len(ordinals) + 1)
        node["nativeEvidence"] = evidence


def stable_block_evidence(blocks, ordinals):
    blocks = deepcopy(blocks)
    for block in blocks:
        for entry in block["entries"]:
            normalize_operation_lineages(entry["payload"], ordinals)
    return blocks


def native_program(pair, row):
    if "actions" in row:
        left, right = row["fastActions"], row["certifiedActions"]
        require(type(left) is list and left == right and [len(left), len(right)] == row["actions"], "flat action arrays differ")
        kind = "actions"
    else:
        left, right = row["fastBlocks"], row["certifiedBlocks"]
        require(type(left) is list and type(right) is list and [len(left), len(right)] == row["blocks"]
                and [b["effect"] for b in left] == [b["effect"] for b in right], "temporal block effects differ")
        ordinals = {}
        left = stable_block_evidence(left, ordinals)
        right = stable_block_evidence(right, ordinals)
        kind = "blocks"
    # Keys and newlines delimit each directed comparison. Sort JSON object keys
    # throughout while retaining the native order of every array and both arms.
    return (json.dumps([*pair, kind, left, right], sort_keys=True, separators=(",", ":")) + "\n").encode()


def checked_rows(directory, pairs, endpoints_digest, pairs_digest):
    check_digest((directory / "endpoints.json").read_bytes(), endpoints_digest, "run endpoints")
    check_digest((directory / "pairs.tsv").read_bytes(), pairs_digest, "run pairs")
    paths = sorted(directory.glob("rows-*.jsonl"))
    require(len(paths) == (len(pairs) + SHARD_SIZE - 1) // SHARD_SIZE, "missing or extra result shards")
    for i, path in enumerate(paths):
        expected = pairs[i * SHARD_SIZE:(i + 1) * SHARD_SIZE]
        require(path.name == f"rows-{i:02}.jsonl", f"unexpected shard {path.name}")
        lines = path.read_bytes().splitlines()
        require(len(lines) == len(expected), f"wrong row count in {path.name}")
        for line, pair in zip(lines, expected):
            row = json.loads(line)
            require((row["a"], row["b"]) == pair, f"{path.name} row key differs from {pair}")
            yield pair, row


def wider_witness_score(pair, row):
    (family, a, body_a), (other, b, body_b) = (name.split("_") for name in pair)
    require(family == other and family in ("changedDomain2", "import3"), "unknown wider source witness")
    width = 2 if family == "changedDomain2" else 3
    left, right = (WIDER_MULTIPLICITIES[int(level)].split()[:width] for level in (a, b))
    if body_a != body_b:
        # The two import3 bodies are identical under x <-> y. All three
        # singleton declarations on the level-0 endpoint can exchange at zero cost.
        require(family == "import3" and "0" in (a, b), "unlicensed exchange for the reversed source body")
    else:
        # Diagonal links retain each read in the unchanged after phase, including
        # the distinct A and (A-B) ranges in changedDomain2.
        require("0" in (a, b) or {a, b} == {"3", "4"}, "unexpected source multiplicity edit")
    # From all ONE each non-ONE slot has to change. Levels 3 and 4 differ only
    # at x. These lower bounds are attained without editing the phase or its body.
    slots = [f"root/predicate[0]/decl[{i}]@pos" for i in range(width)]
    quantifier = "SOME" if family == "import3" else "ALL"
    expected = {}
    for i, source in enumerate(slots):
        j = 1 - i if body_a != body_b and i < 2 else i
        cost = int(left[i] != right[j])
        expected[source] = (slots[j], left[i].upper(), right[j].upper(), cost)
    for arm in ("fastBlocks", "certifiedBlocks"):
        observed = {}
        for block in row[arm]:
            if block["component"] == "matrix":
                require(all(op["cost"] == 0 for op in block["effect"]), "charged edit in the unchanged matrix")
            if block["component"] != "declaration":
                continue
            for move in block["effect"]:
                x, y = move["source"], move["target"]
                source = x["bindingPath"]
                require(source not in observed and move["kind"] in ("keep", "update")
                        and x["tuple"][0] == y["tuple"][0] == quantifier, "unexpected native declaration move")
                observed[source] = (y["bindingPath"], x["tuple"][2], y["tuple"][2], move["cost"])
        require(observed == expected, f"{arm} does not replay the original declaration slots and charges")
    updates = sum(witness[3] for witness in expected.values())
    return [updates, 0, updates, 0]


def dependency_endpoint(expression):
    # Parse the frozen Alloy, before either engine projects its guards or renames its slots.
    header, matrix = expression.split(" | ")
    require(header.startswith("all "), "non-universal dependency fixture")
    declares = [item.split(":") for item in header[4:].split(",")]
    names = [name for name, _ in declares]
    cards, ranges = zip(*(decl.split() for _, decl in declares))
    require(names == ["x", "y", "z"] and ranges[:2] == ("A", "x") and ranges[2] in ("x.s", "y.s"),
            "unknown dependency source roles")

    def term(text):
        if text in names:
            return (text,)
        owner, field = text.split(".")
        require(owner in names and field in ("r", "s"), "unknown source join")
        return ("JOIN", (owner,), (field,))

    equations = [("EQUALS", *(term(side) for side in eq.split("="))) for eq in matrix.split(" and ")]
    # all y:x, z:v.s | B issues (B or y not in x or z not in v.s).
    guards = [("NOT_IN", (name,), term(domain)) for name, domain in zip(names[1:], ranges[1:])]
    return cards, ("PREDICATE", ("OR", ("AND", *equations), *guards))


@cache
def tree_size(tree):
    return 1 + sum(tree_size(child) for child in tree[1:])


@cache
def dependency_matrix_minimum(left, right):
    # Enumerate every unordered matching at OR/AND/EQUALS. For each order,
    # include subtree insertion/deletion and ordered pairing (also at JOIN).
    def sequences(xs, ys):
        if not xs or not ys:
            return sum(map(tree_size, xs + ys))
        return min(tree_size(xs[0]) + sequences(xs[1:], ys),
                   tree_size(ys[0]) + sequences(xs, ys[1:]),
                   dependency_matrix_minimum(xs[0], ys[0]) + sequences(xs[1:], ys[1:]))

    orders = (right[1:],)
    if left[0] == right[0] and left[0] in ("OR", "AND", "EQUALS"):
        orders = permutations(right[1:])
    return int(left[0] != right[0]) + min(sequences(left[1:], ys) for ys in orders)


def tree_paths(tree, path="$"):
    yield path, tree[0]
    for i, child in enumerate(tree[1:]):
        yield from tree_paths(child, f"{path}/{i}")


def check_dependency_endpoint(nodes, expected, names=("x", "y", "z")):
    # The native action paths use projected coordinates. The bridge attaches
    # each read's issuing Alloy declaration to that coordinate.
    labels = {}
    for node in nodes:
        path = node["certifiedPath"]
        require(path not in labels, "duplicate matrix endpoint path")
        label = node["typedCoordinateHead"].split("/", 1)[0]
        if label == "VARIABLE":
            label = node["sourceName"]
            require(label in names and node["originalOwner"] == owner_path(names.index(label)),
                    "wrong original owner of matrix read")
        elif label == "GLOBALBINDING":
            label = node["sourceName"]
            require(node["typedCoordinateHead"].startswith(f"GLOBALBINDING/identity={label};"),
                    "wrong field identity in matrix join")
        labels[path] = label
    require(labels == expected, "matrix endpoint differs from Alloy body or dependency guards")


def owner_path(ordinal):
    return f"root/predicate[0]/decl[{ordinal}]@pos"


def check_dependency_maps(arm, maps, cards_a, cards_b, expected=None):
    certified = arm == "certified"

    def identities(side, cards):
        result = {}
        for binding in maps[side]:
            i = binding["ordinal"]
            require(type(i) is int and 0 <= i < len(cards)
                    and binding["bindingPath" if certified else "owner"] == owner_path(i)
                    and binding["cardinality"] == cards[i].upper(), "wrong original owner in native binding context")
            key = binding["vectorIndex" if certified else "alphaName"]
            require(key not in result, "repeated native binding coordinate")
            result[key] = i
        require(sorted(result.values()) == list(range(len(cards))), "incomplete original binding context")
        return result

    a, b = identities("source", cards_a), identities("target", cards_b)
    selected, paid = maps["selected"], maps["paid"]
    if certified:
        require(len(selected) == len(a), "incomplete certified owner vector")
        selected = {i: j for i, j in enumerate(selected) if j != -1}
        paid = {int(i): j for i, j in paid.items()}
    if expected is None:
        expected = {i: i for i in range(len(cards_a))}
    charged = {i: j for i, j in expected.items() if cards_a[i] != cards_b[j]}
    require({a[i]: b[j] for i, j in selected.items()} == expected, "wrong kept or paid native binder map")
    require({a[i]: b[j] for i, j in paid.items()} == charged, "wrong paid native binder map")


def dependency_witness_score(left, right, row):
    cards_a, tree_a = dependency_endpoint(left)
    cards_b, tree_b = dependency_endpoint(right)
    require(tree_a[1][2:] == tree_b[1][2:], "dependency graph or range changed")
    slots = list(range(len(cards_a)))
    expected = [dict(stage="declarationPermutation", cost=0, source=slots, target=slots)]
    for i, (a, b) in enumerate(zip(cards_a, cards_b)):
        expected.append(dict(stage="declaration", source=i, target=i, cost=int(a != b),
                             kind="keep" if a == b else "update", sourceTuple=["ALL", "A", a.upper(), "0"],
                             targetTuple=["ALL", "A", b.upper(), "0"]))
    declaration_cost = sum(op["cost"] for op in expected)
    # Any declaration update/insert/delete can remove at most one excess
    # multiplicity. On these pairs the original diagonal hits this lower bound.
    require(declaration_cost == sum((Counter(cards_a) - Counter(cards_b)).values()), "nonminimal source diagonals")
    labels_a, labels_b = dict(tree_paths(tree_a)), dict(tree_paths(tree_b))
    endpoints = row["dependencyMatrixEndpoints"]
    require(len(endpoints) == 2, "incomplete dependency endpoints")
    for nodes, labels in zip(endpoints, (labels_a, labels_b)):
        check_dependency_endpoint(nodes, labels)
    matrix = {path: dict(stage="matrix", source=path, target=path, kind="node", cost=int(label != labels_b[path]))
              for path, label in labels_a.items()}
    matrix_cost = sum(op["cost"] for op in matrix.values())
    require(matrix_cost == dependency_matrix_minimum(tree_a, tree_b), "nonminimal source matrix program")
    for arm in ("fast", "certified"):
        check_dependency_maps(arm, row[arm + "DependencyMaps"], cards_a, cards_b)
        actions = row[arm + "Actions"]
        require(actions[:len(expected)] == expected, f"{arm} changed original declaration diagonals or charges")
        rest = actions[len(expected):]
        require(len(rest) == len(matrix) and {op["source"]: op for op in rest} == matrix,
                f"{arm} changed source matrix edits or guard reads")
    return [declaration_cost + matrix_cost, 0, declaration_cost, matrix_cost]


def validate_wider(directory, pairs):
    expressions = json.loads((directory / "endpoints.json").read_bytes())
    data = (FIXTURES / "wider-exceptions.tsv").read_bytes()
    check_digest(data, WIDER_EXCEPTIONS_SHA, "wider exception ledger")
    exceptions = {}
    for line in data.decode().splitlines():
        if not line.startswith("#"):
            a, b, status, old_fast, old_cert = line.split("\t")
            exceptions[a, b] = (status, components(old_fast), components(old_cert))

    old_costs = hashlib.sha256()
    old_programs = hashlib.sha256()
    new_programs = hashlib.sha256()
    dependency_programs = hashlib.sha256()
    outcomes = Counter()
    versions = set()
    for pair, row in checked_rows(directory, pairs, WIDER_ENDPOINTS_SHA, WIDER_PAIRS_SHA):
        versions.add((row["version"], row["certifiedVersion"]))
        status, old_fast, old_certified = exceptions.pop(pair, ("MATCHED", None, None))
        try:
            if status == "UNCHECKABLE":
                require(old_fast != old_certified, "historical refusal with agreeing costs")
                score = dependency_witness_score(*(expressions[name] for name in pair), row)
                validate_row(row, score)
                dependency_programs.update(native_program(pair, row))
                outcomes["dependencies"] += 1
                continue
            validate_row(row, wider_witness_score(pair, row) if status == "MISMATCH" else None)
            program = native_program(pair, row)
            if status == "MISMATCH":
                new_programs.update(program)
                outcomes["corrected"] += 1
            else:
                old_costs.update((json.dumps([*pair, row["fast"]], separators=(",", ":")) + "\n").encode())
                old_programs.update(program)
                outcomes["preserved"] += 1
        except (KeyError, TypeError, ValueError) as error:
            raise ValueError(f"{pair[0]} -> {pair[1]}: {error}") from error
    require(not exceptions and outcomes == {"preserved": 304, "corrected": 36, "dependencies": 44},
            "wider cohort membership changed")
    require(old_costs.hexdigest() == WIDER_PREVIOUS_COSTS_SHA, "wider 304 prior component vectors changed")
    require(old_programs.hexdigest() == WIDER_PREVIOUS_PROGRAMS_SHA, "wider 304 prior native programs changed")
    require(new_programs.hexdigest() == WIDER_NEW_PROGRAMS_SHA, "wider 36 corrected native programs changed")
    require(dependency_programs.hexdigest() == WIDER_DEPENDENCY_PROGRAMS_SHA, "wider 44 dependency programs changed")
    require(len(versions) == 1 and all(isinstance(v, str) and v for v in next(iter(versions))), "missing or mixed engine versions")
    print(f"{' / '.join(versions.pop())}: 384 wider comparisons MATCHED. "
          "340 previous programs preserved, 44 dependency programs checked against original slots, guards and matrix edits.")


def validate(directory, pairs, markers, expected_scores):
    states_before = native_baseline(pairs)
    costs = hashlib.sha256()
    previous_native = hashlib.sha256()
    newly_matched = hashlib.sha256()
    programs = hashlib.sha256()
    preserved = hashlib.sha256()
    # These comparisons improved from (5, 0, 3, 2) to (4, 0, 3, 1). The
    # declarations and matrix programs changed together in both directions.
    improved = set()
    for quantifier, (one_body, set_body) in product("as", [("f", "r"), ("r", "f")]):
        one = f"sameBlockDisjoint_{quantifier}OO{one_body}"
        multiple = f"sameBlockDisjoint_{quantifier}TT{set_body}"
        improved.update(((one, multiple), (multiple, one)))
    statuses = Counter()
    versions = set()
    for pair, row in checked_rows(directory, pairs, ENDPOINTS_SHA, PAIRS_SHA):
        try:
            validate_row(row, expected_scores.get(pair))
            if states_before[pair] == "U" and any(k.startswith("simple_") for k in pair):
                check_domain_guard(pair, row)
            program = native_program(pair, row)
            costs.update((json.dumps([*pair, row["fast"]], separators=(",", ":")) + "\n").encode())
            if states_before[pair] == "M":
                previous_native.update(program)
            else:
                newly_matched.update(program)
            if markers[pair] == "M":
                programs.update(program)
                if pair not in improved:
                    preserved.update(program)
        except (KeyError, TypeError, ValueError) as error:
            raise ValueError(f"{pair[0]} -> {pair[1]}: {error}") from error
        versions.add((row["version"], row["certifiedVersion"]))
        statuses[row["status"]] += 1
    require(preserved.hexdigest() == PRESERVED_V39_PROGRAMS_SHA, "ordered native program fingerprint differs on the 1,768 preserved v39 programs")
    require(programs.hexdigest() == MATCHED_PROGRAMS_SHA, "ordered native program fingerprint differs on the 1,776 prior matches")
    require(costs.hexdigest() == V41_COMPONENTS_SHA, "component fingerprint differs from the 3,876 v41 scores")
    require(previous_native.hexdigest() == V41_MATCHED_PROGRAMS_SHA, "ordered native program fingerprint differs on the 3,304 v41 matches")
    require(newly_matched.hexdigest() == NEW_MATCHED_PROGRAMS_SHA, "ordered native program fingerprint differs on the 572 new matches")
    require(len(versions) == 1, "mixed engine versions")
    fast_version, certified_version = versions.pop()
    require(all(isinstance(v, str) and v for v in (fast_version, certified_version)), "missing engine version")
    print(f"{fast_version} / {certified_version}: {len(pairs)} component and trace comparisons passed, "
          f"3,304 previous programs preserved, 336 mismatches and 236 refusals resolved. "
          f"New programs SHA-256 {newly_matched.hexdigest()}. Native outcomes {dict(statuses)}")


def run(output, classes, workers, endpoints, pairs, *, wider=False, probe_option=None):
    output.mkdir(parents=True, exist_ok=False)
    (output / "endpoints.json").write_bytes(endpoints)
    (output / "pairs.tsv").write_bytes(pair_bytes(pairs))
    libraries = str(ROOT / "lib/*")
    if classes is None:
        classes = output / "classes"
        classes.mkdir()
        subprocess.run(["javac", "--release", "17", "-encoding", "UTF-8", "-cp", libraries, "-d", classes,
                        *sorted((ROOT / "src").rglob("*.java"))], cwd=ROOT, check=True)
    classpath = os.pathsep.join((str(classes.resolve(strict=True)), libraries))
    probe = output / "probe"
    probe.mkdir()
    subprocess.run(["javac", "--release", "17", "-cp", classpath, "-d", probe,
                    FIXTURES / "BinderMultiplicityProbe.java"], cwd=ROOT, check=True)
    classpath = os.pathsep.join((str(probe), classpath))
    if wider:
        probe_option = "--dependency-witnesses"

    def shard(i):
        jobs = output / f"jobs-{i:02}.tsv"
        selected = pairs[i * SHARD_SIZE:(i + 1) * SHARD_SIZE]
        jobs.write_bytes(pair_bytes(selected))
        with (output / f"shard-{i:02}.log").open("wb") as log:
            subprocess.run(["java", "-Xms48m", "-Xmx650m", "-XX:+UseSerialGC", "-XX:ActiveProcessorCount=2",
                            "-cp", classpath, "is.fivefivefive.CanDis.BinderMultiplicityProbe",
                            output / "endpoints.json", jobs, output / f"rows-{i:02}.jsonl",
                            *([probe_option] if probe_option else [])],
                           cwd=ROOT, check=True, stdout=log, stderr=subprocess.STDOUT)

    with ThreadPoolExecutor(max_workers=workers) as pool:
        list(pool.map(shard, range((len(pairs) + SHARD_SIZE - 1) // SHARD_SIZE)))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for build, logs and native observations")
    mode.add_argument("--verify-rows", type=Path, help="verify all row shards from a previous execution")
    parser.add_argument("--classes", type=Path, help="reuse a precompiled Java classes directory")
    parser.add_argument("--workers", type=int, default=2, help="concurrent JVMs with 650 MiB heaps (default 2)")
    parser.add_argument("--wider", action="store_true", help="check the 384 distinct wider-prefix comparisons")
    args = parser.parse_args()
    if args.workers < 1 or args.verify_rows is not None and args.classes is not None:
        parser.error("use positive --workers and supply --classes only with --output")
    endpoints, pairs = wider_cohort() if args.wider else cohort()
    if args.output:
        run(args.output.resolve(), args.classes, args.workers, endpoints, pairs, wider=args.wider)
    directory = args.output or args.verify_rows
    if args.wider:
        validate_wider(directory, pairs)
    else:
        validate(directory, pairs, *baseline(pairs))


if __name__ == "__main__":
    main()
