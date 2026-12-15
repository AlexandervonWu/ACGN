"""Count explicit hypotheses of the three requested rewrite inventories.

Run python3 -B docs/experimental-results/v3.8-discovery/premises.py [--check].
This is a source analysis against the recorded Lean audit. To replay the
compiled proofs separately, run python3 -B scripts/predicate_rules/proofs.py.
"""
import argparse
from collections import Counter
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
from statistics import median
import sys


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RULES = ROOT / "scripts/predicate_rules"
sys.dont_write_bytecode = True
sys.path[:0] = [str(RULES), str(RULES / "first")]
import catalog
import proofs
from ranked_proof import premise


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def summary(values):
    values = list(values)
    return dict(entries=len(values), total=sum(values), mean=round(sum(values) / len(values), 6),
                median=median(values), minimum=min(values), maximum=max(values),
                histogram={str(i): values.count(i) for i in range(max(values) + 1)})


def side_slots(code):
    """Specialize the one guard in SideRules.sound at each registered constructor."""
    spec = code.split("def spec ", 1)[1].split("theorem zeroEmpty ", 1)[0]
    guards = dict(re.findall(r"^  \| \.(\w+) => ⟨\.(\w+),", spec, re.M))
    require(len(guards) == 42 and "holds w (spec w k).guard →" in code,
            "Changed SideRules.spec or sound")
    holds = code.split("def holds ", 1)[1].split("inductive Rule ", 1)[0]
    truth = {}
    for lhs, rhs in re.findall(r"^  \| (.+?) => (.+)$", holds, re.M):
        for name in re.findall(r"\.(\w+)", lhs):
            truth[name] = rhs.split("--")[0].strip() == "True"
    require(set(guards.values()) == truth.keys() and
            {k for k, v in truth.items() if v} == {"plain", "single"}, "Changed SideRules.holds")
    return {rule: (guard, [] if truth[guard] else ["holds." + guard]) for rule, guard in guards.items()}


def indexed_slots(header):
    """Read only top-level binders preceding the equivalence in a hashed header."""
    params, sep, _ = header.partition(" :\n")
    require(sep and params.startswith("{U : Type} "), "Unexpected indexed header")
    params = params.removeprefix("{U : Type} ")
    slots = []
    while params:
        require(params.startswith("("), "Expected a parenthesized binder")
        depth = 0
        for end, char in enumerate(params):
            depth += (char == "(") - (char == ")")
            if depth == 0:
                break
        require(depth == 0, "Unbalanced binder")
        name, sep, body = params[1:end].partition(" : ")
        require(sep and body, "Untyped binder")
        if re.fullmatch(r"p\d+", name):
            require(re.fullmatch(r"(Nat → )?(U → ){1,3}Prop", body), "Changed relation parameter")
        else:
            require(re.fullmatch(r"_h\d+|hf|line|layout|foreignAtom|inh", name) and name not in slots,
                    "Unexpected indexed premise " + name)
            slots.append(name)
        params = params[end + 1:].lstrip()
    return slots


def temporal_evidence(rejected):
    """Link each later-state disposition to its original development statement."""
    with gzip.open(proofs.DOC / "development.csv.gz", "rt", encoding="utf-8") as f:
        keys = {r["path"]: r["rule_or_schema"] for r in csv.DictReader(f)}
    with (proofs.DOC / "reclassified.csv").open(encoding="utf-8", newline="") as f:
        later = {r["old_path"]: r for r in csv.DictReader(f) if r["basis"] == "LATER_SAT"}
    counts = Counter(keys[p] for p in later)
    require(set(counts) == set(rejected), "Temporal corrections differ from the rejected generalizations")
    steps = Counter()
    with gzip.open(proofs.DOC / "directional-checks.jsonl.gz", "rb") as f:
        for check in map(json.loads, f):
            if check["old_path"] not in later:
                continue
            row = later.pop(check["old_path"])
            require(row["new_path"] == check["new_path"], "Changed temporal path")
            for direction in ("over", "under"):
                result = check[direction]
                require(result["method"] == "eventually" and result["direction"] == direction
                        and result["sat"] == (row[direction] == "SAT"), "Changed temporal outcome")
                if result["sat"]:
                    require(result["time"] > 0 and result["model"], "Missing later-state witness")
                    steps[result["time"]] += 1
    require(not later, "Missing temporal checks")
    return counts, dict(refuted_extensions=len(counts), reclassified_files=sum(counts.values()),
                        directional_checks=2 * sum(counts.values()), sat_by_step=dict(sorted(steps.items())),
                        bounded_unsat=2 * sum(counts.values()) - sum(steps.values()))


def inventory():
    files = proofs.sources()
    audit_bytes = (proofs.GENERATED / "audit.json").read_bytes()
    audit = json.loads(audit_bytes)
    require(audit["kernel_replay"] is True and
            {m: digest(s.encode()) for m, s in files.items()} ==
            {m: v["source_sha256"] for m, v in audit["modules"].items()}, "Proof source or audit changed")
    index = proofs.statement_index(files)
    lifts = proofs.generalizations(files)
    rejected = proofs.later_time_refutations(files, lifts)
    require(lifts == audit["generalizations"] and rejected == audit["later_time_refutations"],
            "Changed lifted headers or refutations")
    temporal_paths, temporal = temporal_evidence(rejected)
    headers = {k: h for m in proofs.KEYED for k, h in proofs.HEADER.findall(files[m])}
    side = side_slots(files["SideRules"])
    families, rows = {}, []
    for rule, route, anchor, guard, *_ in catalog.catalog():
        group, key = rule.split(":", 1)
        if group in {"ESCAPE", "CLASSIFIER", "FOUR_BIT_CERTIFICATE"}:
            # The three four-bit certificates reappear under their GENERAL_COUNT aliases.
            continue
        original, selected = anchor, anchor
        family, extra, refutation = "", [], ""
        if group == "SIDE":
            expected, slots = side.pop(key)
            require(expected == guard and anchor == "SideRules.sound", "Changed guard for " + rule)
            module = "SideRules"
        elif group in {"RANKED", "MORE"}:
            family, variant = key.split(":")
            module, name = anchor.split(".")
            require(name == family + "_" + variant.removeprefix("0-"), "Wrong variant for " + rule)
            conditions = [] if guard == "plain" else guard.split()
            slots = [f"_h{i}" for i in range(len(conditions))]
            binders = "".join(f"({s} : {premise(g)}) " for s, g in zip(slots, conditions))
            require(f"\ntheorem {name} {binders}:\n" in files[module], "Mismatched hypotheses for " + rule)
            require(families.setdefault((group, family), guard) == guard, "Inconsistent guards in " + family)
        else:
            record = index[key]
            require(group == record["basis"] or
                    (group == "GENERAL_COUNT" and record["basis"] == "FOUR_BIT_CERTIFICATE"),
                    "Unknown statement " + rule)
            group = "INDEXED"
            module = record["module"]
            original = record["namespace"] + ".r" + key
            slots = indexed_slots(headers[key])
            if lifts.get(key) in {"POSITIVE_WIDTH", "WIDTH_AT_LEAST_THREE"}:
                extra = ["hw"]
            if key in temporal_paths:
                require(guard == "command at initial time", "Unexpected time guard for " + rule)
                refutation = "LaterTimeCounterexamples.c" + key
        rows.append(dict(group=group, family=family, rule_id=rule, route=route, catalog_guard=guard,
                         original_module=module, original_theorem=original, premises=" ".join(slots),
                         premise_count=len(slots), selected_theorem=selected,
                         additional_premises=" ".join(extra), selected_premise_count=len(slots + extra),
                         refuted_generalization=refutation, later_state_files=temporal_paths[key]))
    require(not side and len(families) == 58 and len({r["rule_id"] for r in rows}) == len(rows)
            and Counter(r["group"] for r in rows) == dict(SIDE=42, RANKED=230, MORE=271, INDEXED=1354)
            and {r["rule_id"].split(":")[1] for r in rows if r["group"] == "INDEXED"} ==
            {k for k, v in index.items() if v["basis"] != "WIDER_SAT"}, "Incomplete rule inventory")
    return rows, families, temporal, digest(audit_bytes)


def render():
    rows, families, temporal, audit_hash = inventory()
    out = io.StringIO()
    writer = csv.DictWriter(out, fieldnames=list(rows[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
    csv_bytes = out.getvalue().encode()
    groups = dict(side={"SIDE"}, ranked={"RANKED"}, more={"MORE"}, ranked_and_more={"RANKED", "MORE"},
                  indexed={"INDEXED"}, all={"SIDE", "RANKED", "MORE", "INDEXED"})

    def distributions(field):
        return {name: summary(r[field] for r in rows if r["group"] in group) for name, group in groups.items()}

    report = dict(
        measure="Nontrivial explicit hypotheses per registered proof entry, before the conclusion.",
        interpretation=[
            "Count each proof binder once, including finiteness and model facts. A bundled conjunction counts once.",
            "Exclude type, relation, time and width parameters and all tests inside the two formulas.",
            "SideRules.sound has one guard. After specialization, plain and single reduce to True and count zero.",
            "The matcher still verifies singleton inputs. Zero premises does not imply unrestricted rewriting.",
            "Ranked and More count each variant against its family reference once. The family summary weights each family once.",
            "Indexed counts use the original hashed headers. Selected counts add hw for the three width generalizations.",
            "The 12 time generalizations add k as a parameter. The 21 refutations rule out arbitrary-time extensions only.",
            "This inventory excludes the four existential countermodels, Escape, tuple classification and separate command readers.",
            "Counts describe statement syntax. They do not measure minimal assumptions, proof difficulty or checking cost.",
        ],
        original=distributions("premise_count"), selected=distributions("selected_premise_count"),
        ranked_and_more_families=summary(0 if g == "plain" else len(g.split()) for g in families.values()),
        side_guard_frequency=dict(sorted(Counter(r["catalog_guard"] for r in rows if r["group"] == "SIDE").items())),
        temporal=temporal, recorded_audit_sha256=audit_hash, premises_csv_sha256=digest(csv_bytes))
    return {"premises.csv": csv_bytes, "premises.json": (json.dumps(report, indent=2) + "\n").encode()}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify both recorded files byte for byte")
    args = parser.parse_args()
    for name, data in render().items():
        if args.check:
            require((HERE / name).read_bytes() == data, "Outdated " + name)
        else:
            (HERE / name).write_bytes(data)
    print("Verified premise counts for 42 side rules, 501 variants in 58 families and 1,354 indexed statements.")
