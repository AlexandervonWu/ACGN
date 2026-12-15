#!/usr/bin/env python3
"""Count recorded whole-predicate rule identifiers in the v3.8 paired ledger.

An exercise is a question set (model directory) and student predicate name.
Each unit counts at most once per exercise, regardless of repeated aliases,
orientations or files. Joint records can contain multiple valid witnesses.
These figures measure recorded uses on this corpus, without assigning credit
for a change in distance or inferring generalization to unseen exercises.
"""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
from hashlib import sha256
import io
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
HEAD = HERE.parent / "v3.8/headline"
TOOLS = HERE.parents[2] / "scripts/predicate_rules"
sys.path.insert(0, str(TOOLS))
import catalog
import index

PAIRED = "paired-comparisons.jsonl.gz"
PAIRED_SHA = "1ff581d065b9fc9c1d82adc8cdbffbb4ca972ba852ada8151046f807074b8ca4"
STATUS = {"correct": "CORRECT", "over": "OVERCONSTRAINED", "under": "UNDERCONSTRAINED", "both": "BOTH"}
FIELDS = {"student": "leftRootRules", "oracle": "rightRootRules", "joint": "jointRootRules"}
COHORTS = ("all", "correct", "incorrect")
VIEWS = ("any", "independent", "joint", "student", "oracle")
RANKED = re.compile(r"((?:RANKED|MORE):\w+):(0|[1-9]\d*)-(0|[1-9]\d*)")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def registry():
    """Use the official reader's scopes, theorem keys and zero-based variant IDs."""
    rows = list(catalog.catalog())
    require(index.OUT.read_text() == index.render(), "TheoremIndex differs from the Lean headers")
    lines = (catalog.RULES / "FamilyPatterns.java").read_text().splitlines()
    patterns = [json.loads(s.strip().rstrip(",")) for s in lines if s.lstrip().startswith('"')]
    templates = [s for name in ("families.txt", "more.txt")
                 for s in (TOOLS / "first" / name).read_text().splitlines() if s and not s.startswith("#")]
    require(patterns == templates and any("RANKED_COUNT = 33;" in s for s in lines), "Family registry drift")

    units, lookup = defaultdict(set), {}
    categories = defaultdict(set)
    for name, scope, *_ in rows:
        stage, key = name.split(":", 1)
        if stage in ("RANKED", "MORE"):
            family, base, variant = RANKED.fullmatch(name).groups()
            require(base == "0" and variant != "0", "Unexpected family anchor " + name)
            categories["family"].add(family)
            kind, unit = "variant", name
        elif stage in ("SIDE", "ESCAPE", "CLASSIFIER"):
            kind, unit = stage.lower(), name
        else:
            # The three specialized four-bit IDs share their keys with GENERAL_COUNT.
            require(re.fullmatch("[a-f0-9]{64}", key), "Unknown theorem " + name)
            kind, unit = "indexed", key
        require(name not in lookup, "Duplicate catalog ID " + name)
        categories[kind].add(unit)
        units[unit].add((name, scope))
        lookup[name] = unit

    require({k: len(v) for k, v in categories.items()} ==
            dict(side=42, family=58, variant=501, indexed=1354, escape=5, classifier=1), "Wrong catalog totals")
    require({u for u, ids in units.items() if len(ids) > 1} == set(catalog.COUNT_THEOREMS),
            "Unexpected theorem aliases")
    categories["catalog"] = set(units)  # Family counts roll up variants and are never added twice.
    eligible = {u for u, aliases in units.items() if any(catalog.SOURCE in scope for _, scope in aliases)}
    eligible |= categories["family"]
    require(len(units) == 1903 and len(units.keys() - eligible) == 34, "Wrong structural scope split")
    translated = {name: {lookup[name]} for name, scope, *_ in rows if catalog.SOURCE in scope}

    def resolve(name):
        # i-j uses the family once, and each nonzero endpoint's theorem i~0 or j~0.
        if name not in translated and (match := RANKED.fullmatch(name)):
            family, i, j = match.groups()
            variants = {f"{family}:0-{k}" for k in (i, j) if k != "0"}
            require(i != j and variants <= categories["variant"], "Invalid family pair " + name)
            translated[name] = variants | {family}
        require(name in translated, "Unknown or command-only root ID " + name)
        return translated[name]

    # Canonical 0-j entries also contribute their family.
    for variant in categories["variant"]:
        translated[variant].add(variant.rsplit(":", 1)[0])
    digest = sha256(json.dumps(rows, separators=(",", ":")).encode()).hexdigest()
    return categories, units, eligible, resolve, digest


def inputs():
    hashes = {n: d for d, n in (line.split("  ", 1) for line in (HEAD / "HEADLINE-SHA256SUMS").read_text().splitlines())}
    for filename in (PAIRED, "run-receipt.json", "correct-pools.csv"):
        require(sha256((HEAD / filename).read_bytes()).hexdigest() == hashes[filename], "Changed input " + filename)
    receipt = json.loads((HEAD / "run-receipt.json").read_bytes())
    require(hashes[PAIRED] == PAIRED_SHA and receipt["status"] == "complete", "Different paired study")
    with (HEAD / "correct-pools.csv").open(newline="") as f:
        exercises = {(r["questionSet"], r["invariantId"]) for r in csv.DictReader(f)}
    return receipt, exercises


def measure(resolve, exercises):
    seen, statuses = set(), Counter()
    counts, paths, labels = Counter(), Counter(), Counter()
    uses, covered = defaultdict(set), defaultdict(set)
    with gzip.open(HEAD / PAIRED, "rt") as stream:
        for row in map(json.loads, stream):
            path, invariant = row["path"], row["left"]
            model, folder, filename = path.split("/")
            exercise = model, invariant
            require(path not in seen and STATUS[folder] == row["status"] and exercise in exercises
                    and filename.endswith("_" + invariant + ".als") and row["right"].lower() == invariant.lower() + "c",
                    "Invalid paired source " + path)
            seen.add(path)
            statuses[row["status"]] += 1
            fields = {}
            for view, field in FIELDS.items():
                ids = row[field]
                require(isinstance(ids, list) and all(isinstance(i, str) for i in ids), "Invalid IDs " + path)
                labels[view] += len(ids)
                fields[view] = set().union(*(resolve(i) for i in ids))
            require(not fields["joint"] or row["distance"] == 0, "Nonzero joint witness " + path)
            fields["independent"] = fields["student"] | fields["oracle"]
            fields["any"] = fields["independent"] | fields["joint"]
            for cohort in ("all", "correct" if folder == "correct" else "incorrect"):
                counts[cohort] += 1
                covered[cohort].add(exercise)
                for view, units in fields.items():
                    paths[cohort, view] += bool(units)
                    for u in units:
                        uses[cohort, view, u].add(exercise)
    require(counts == dict(all=61598, correct=18778, incorrect=42820)
            and covered["all"] == exercises and len(exercises) == 181, "Incomplete v3.8 cohort")
    return uses, counts, paths, labels, statuses, covered


def bins(numbers):
    return dict(zero=numbers.count(0), one=numbers.count(1),
                atLeastTwo=sum(n >= 2 for n in numbers), maximum=max(numbers))


def models(exercises):
    return len({model for model, _ in exercises})


def render():
    receipt, exercises = inputs()
    categories, aliases, eligible, resolve, digest = registry()
    uses, counts, paths, labels, statuses, covered = measure(resolve, exercises)
    summary = dict(runId=receipt["runId"], commit=receipt["git"]["commit"], pairedSha256=PAIRED_SHA,
                   catalogSha256=digest, statuses=statuses, recordedLabels=labels, cohorts={},
                   exercise="questionSet/invariantId", fields=FIELDS,
                   independent="student or oracle", any="independent or joint",
                   counting="One occurrence per exercise per unit. Each family pair includes both nonzero variant indices.",
                   scope="Only recorded root IDs. Command decisions and reference-pool witnesses are excluded.")
    for cohort in COHORTS:
        views = {}
        for view in VIEWS:
            stats = dict(rowsWithRules=paths[cohort, view])
            for kind, group in categories.items():
                occurrences = [uses.get((cohort, view, u), ()) for u in group]
                stats[kind] = dict(total=len(group), structuralEligible=len(group & eligible),
                                   commandOnly=len(group - eligible), exercises=bins(list(map(len, occurrences))),
                                   models=bins(list(map(models, occurrences))))
            views[view] = stats
        summary["cohorts"][cohort] = dict(rows=counts[cohort], exercises=len(covered[cohort]),
                                          models=models(covered[cohort]), views=views)

    csv_text = io.StringIO()
    writer = csv.writer(csv_text, lineterminator="\n")
    columns = [(c, v) for c in COHORTS for v in VIEWS]
    writer.writerow(["kind", "unit", "catalogIds", "structuralEligible",
                     *(f"{c}_{v}_exercises" for c, v in columns),
                     *(f"{c}_any_models" for c in COHORTS), *(f"{c}_any_exercise_list" for c in COHORTS)])
    for kind, group in categories.items():
        if kind == "catalog":
            continue
        for u in sorted(group):
            ids = "|".join(sorted(name for name, _ in aliases.get(u, ())))
            lists = [uses.get((c, "any", u), ()) for c in COHORTS]
            writer.writerow([kind, u, ids, int(u in eligible), *(len(uses.get((c, v, u), ())) for c, v in columns),
                             *map(models, lists), *(" ".join(f"{m}/{i}" for m, i in sorted(items)) for items in lists)])
    return {"reuse.json": json.dumps(summary, indent=2, sort_keys=True) + "\n", "reuse.csv": csv_text.getvalue()}


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true", help="Check both generated files without writing them")
    args = cli.parse_args()
    for name, data in render().items():
        output = HERE / name
        if args.check:
            require(output.read_bytes() == data.encode(), "Changed report " + name)
        else:
            output.write_bytes(data.encode())
        print("Verified" if args.check else "Wrote", name)
