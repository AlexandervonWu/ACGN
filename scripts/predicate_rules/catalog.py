"""List whole-predicate proof routes, guarded patterns and Lean anchors as TSV."""
from collections import Counter
import json
import re

from proofs import HEADER, KEYED, ROOT, generalizations, sources, statement_index


SOURCE = "SOURCE_NORMALIZATION"
COMMAND = "FIXED_COMMAND"
BOTH = SOURCE + "," + COMMAND
RULES = ROOT / "src/is/fivefivefive/CanDis/augmentation/rules"
ESCAPE = {
    "differenceExchange": ("same arity", "A-C in B", "A-B in C"),
    "equalityAsInclusions": ("same arity", "A in B and B in A", "A=B"),
    "existsAbsorbedByNonempty": ("same unary domain", "(some x:A | P[x]) or some A", "some A"),
    "nonemptyGuardOnUniversal": ("same unary domain", "some A implies (all x:A | P[x])", "all x:A | P[x]"),
    "equalityFromLoneAndSome": ("A lone or one, B some or one (signatures)", "B in A", "A=B"),
}


def patterns():
    for name, (guard, left, right) in ESCAPE.items():
        yield "ESCAPE:" + name, SOURCE, "EscapeLaws." + name, guard, left, right
    for raw in (RULES / "LeanPatterns.java").read_text().splitlines():
        if raw.lstrip().startswith('"SideRules.Rule.'):
            name, guard, left, right = json.loads(raw.strip().rstrip(",")).split("\t")
            guard = guard.split(".")[-1]
            scope = COMMAND if guard in {"modulo", "signed"} else BOTH
            yield "SIDE:" + name.split(".")[-1], scope, "SideRules.sound", guard, left, right
    for group, module, name in [("RANKED", "RankedRules", "families.txt"),
                                ("MORE", "MoreRules", "more.txt")]:
        for raw in (ROOT / "scripts/predicate_rules/first" / name).read_text().splitlines():
            if not raw or raw.startswith("#"):
                continue
            if raw.startswith("@"):
                family, *conditions = raw[1:].split()
                index = 0
            elif index == 0:
                base = raw
                index = 1
            else:
                yield (f"{group}:{family}:0-{index}", BOTH, f"{module}.{family}_{index}",
                       " ".join(conditions) or "plain", base, raw)
                index += 1


# These names and their exact lifted statements are checked by proofs.generalizations.
COUNT_THEOREMS = {
    "31ef12d023a6620039ec61c269155676d98248308e877646a2ac9dc3ef1411a7": "workerCover",
    "86b7ef3655fe32fb79aca29e1bed5447895663a59b674019af185b70e90f2e8b": "workstationLine",
    "380e694e4c7ed61e0c44ce0e8daa22c0b17d01958ba24cef58d613302312ac97": "functionalLink",
}


def indexed_guard(statement, lifted):
    """Distinguish declaration laws, model-root premises and fixed-check premises."""
    if lifted == "ANY_TIME":
        return "declarations"
    if lifted == "POSITIVE_WIDTH":
        return "model root with positive integer width"
    if lifted == "WIDTH_AT_LEAST_THREE":
        return "command bitwidth >= 3"
    for premise, guard in (("line", "model root with resolved totalOrder"),
                           ("layout", "model root with coverage fact"),
                           ("foreignAtom", "model root with declared outside atom or command with positive width"),
                           ("inh", "command with nonempty universe and positive width")):
        if f"({premise} :" in statement:
            return guard
    # Past modalities bound a fresh time by the current instant. BEFORE
    # uses a predecessor and tests positivity instead.
    if re.search(r"\bx([0-9]+) : Nat, x\1 ≤ | - 1\)", statement):
        return "command at initial time"
    return "declarations"


def catalog():
    files = sources()
    anchors = {module: set(re.findall(r"^theorem (\w+)", files[module], re.MULTILINE))
               for module in ("EscapeLaws", "SideRules", "RankedRules", "MoreRules")}
    for row in patterns():
        module, theorem = row[2].split(".")
        if theorem not in anchors[module]:
            raise ValueError("Missing Lean theorem " + row[2])
        yield row
    arms = ROOT / "docs/section3-repair-audit/formal/AdaptiveClassifierArms.lean"
    if not {"classify_split", "duplicate"} <= set(re.findall(r"^theorem (\w+)", arms.read_text(), re.MULTILINE)):
        raise ValueError("Missing tuple classifier proof")
    yield ("CLASSIFIER:tuples", SOURCE, "AdaptiveClassifierArms.classify_split",
           "static declarations and matching tuple multiplicity", arms.name)
    statements = {k: s for module in KEYED for k, s in HEADER.findall(files[module])}
    lifted = generalizations(files)
    guards = Counter()
    for key, record in sorted(statement_index(files).items()):
        basis = record["basis"]
        if basis == "WIDER_SAT":
            continue
        guard = indexed_guard(statements[key], lifted.get(key))
        guards[guard] += 1
        module, theorem = record["module"], record["namespace"] + ".r" + key
        if lifted.get(key) == "ANY_TIME":
            module, theorem = "PastPatterns", "PastPatterns.r" + key
        elif basis == "FOUR_BIT_CERTIFICATE":
            if lifted.get(key) not in {"POSITIVE_WIDTH", "WIDTH_AT_LEAST_THREE"}:
                raise ValueError("Missing count generalization " + key)
            # A four-bit source command retains its original proof ID.
            yield (basis + ":" + key, COMMAND, theorem, "command bitwidth = 4", module + ".lean")
            module, theorem = "GeneralCount", "GeneralCount." + COUNT_THEOREMS[key]
            basis = "GENERAL_COUNT"
        yield (basis + ":" + key, COMMAND if guard.startswith("command ") else BOTH,
               theorem, guard, module + ".lean")
    if guards != {"declarations": 1298, "command at initial time": 21,
                  "model root with resolved totalOrder": 29, "model root with coverage fact": 1,
                  "model root with declared outside atom or command with positive width": 1,
                  "model root with positive integer width": 2, "command bitwidth >= 3": 1,
                  "command with nonempty universe and positive width": 1}:
        raise ValueError("Unexpected indexed guard inventory " + str(guards))


def main():
    rows = list(catalog())
    if (len({row[0] for row in rows}) != len(rows) or
            Counter(row[1] for row in rows) != {SOURCE: 6, BOTH: 31 + 501 + 1298 + 33, COMMAND: 11 + 23 + 3}):
        raise ValueError("Unexpected proof inventory or scope split")
    for row in rows:
        print(*row, sep="\t")


if __name__ == "__main__":
    main()
