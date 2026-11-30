"""Escalate binder regressions across declaration ranges, multiplicities and body edits."""
import argparse
from collections import Counter
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from test_dependent_graph_edits import verify_source_actions
from verify_binder_multiplicity_cohort import checked_rows, native_program, pair_bytes, require, run, validate_row, vector

FIXTURES = Path(__file__).resolve().parent
CARDS = {"o": "one", "s": "set", "l": "lone", "m": "some"}
CARD_PAIRS = [("osso", "lmlm"), ("oslo", "slos"), ("sool", "ooss"), ("osos", "osos"),
              ("oooo", "ssss"), ("lomm", "loml")]
FORK = ("A", "@0.r", "@0.s", "@1.r")
CHAIN = ("A", "@0.r", "@1.s", "@2.r")
DIAMOND = (*FORK[:3], "(@1 + @2)")
TWINS = ("A", "@0.r", "@0.r", "@0.s")
TERNARY = ("A", "@0.s", "@0.r")
RANGES = {
    "stableFork": (FORK, FORK), "stableChain": (CHAIN, CHAIN), "redirectTwo": (CHAIN, FORK),
    "redirectLeaf": (FORK, (*FORK[:3], "@2.r")), "changeField": (FORK, (*FORK[:3], "@1.s")),
    "replaceUnionInput": (DIAMOND, (*DIAMOND[:3], "(@0 + @2)")),
    "unionSwap": (DIAMOND, (*DIAMOND[:3], "(@2 + @1)")),
    "repeatedUnionInput": (DIAMOND, (*DIAMOND[:3], "(@1 + @1)")),
    "changeUnionOp": (DIAMOND, (*DIAMOND[:3], "(@1 & @2)")),
    "addProjection": (FORK, (*FORK[:3], "@1.r.s")), "symmetric": (TWINS, TWINS),
    "symmetricChanged": (TWINS, (*TWINS[:3], "@0.r")),
    "differentRoots": (("A", "B", "@0.r", "@1.s"), ("A", "B", "@1.r", "@0.s")),
    "threeBinder": (TERNARY, ("A", "@0.s", "@1.r")), "threeBinderUnchanged": (TERNARY, TERNARY),
}
ENDPOINTS_SHA = "10849907a851261c53c6ea0278f901681c40c996c4df1e7b35bf16ead9a6207f"
BASELINE_SHA = "d4610a39a69f939a0e812c86b753fb707cb5582f5b16c6a509bce077be9add0c"
# These twelve families replay in all 48 directions each. The v44 baseline
# identifies sixteen additional native matches in the remaining families.
ENROLLED_FAMILIES = {
    "stableFork", "stableChain", "redirectTwo", "redirectLeaf", "changeField", "replaceUnionInput",
    "unionSwap", "repeatedUnionInput", "changeUnionOp", "addProjection", "threeBinder", "threeBinderUnchanged",
}
ENROLLED_PROGRAMS_SHA = "e885bd536ba5fc85fb5211b1966b6333286267907f5f6d30527579d7f1347e12"
PRIOR_PROGRAMS_SHA = "6a7306b1d1779914875701851444adf4fdec1f26155614bcbc3e327c5c9b5479"


def expression(ranges, cards, quantifier, variable, changed_body):
    decls = ", ".join(f'{variable}{i}: {CARDS[card]} ({domain.replace("@", variable)})'
                      for i, (domain, card) in enumerate(zip(ranges, cards)))
    uses = " and ".join(f"some {variable}{i}.r" for i in range(len(ranges)))
    body = f"{variable}{len(ranges)-1}.s={variable}{int(changed_body)} and {uses}"
    return f"{quantifier} {decls} | {body}"


def cohort():
    endpoints, families = {}, {}

    def record(expr):
        key = sha256(expr.encode()).hexdigest()[:12]
        require(endpoints.setdefault(key, expr) == expr, "duplicate endpoint ID")
        return key

    for family, (left, right) in RANGES.items():
        for (ca, cb), edit, quant in product(CARD_PAIRS, (False, True), ("all", "some")):
            a = record(expression(left, ca, quant, "a", False))
            b = record(expression(right, cb, quant, "b", edit))
            families[a, b] = families[b, a] = family
    data = json.dumps(endpoints, sort_keys=True, indent=2).encode()
    require(sha256(data).hexdigest() == ENDPOINTS_SHA and len(families) == 720, "changed graph neighborhood")
    return data, families


def verify(directory, families):
    expressions = json.loads((directory / "endpoints.json").read_bytes())
    pairs = sorted(families)
    baseline_file = FIXTURES / "dependent-graph-v44.tsv"
    lines = baseline_file.read_bytes()
    require(sha256(lines).hexdigest() == BASELINE_SHA, "changed v44/v29 baseline")
    previous = {tuple(cols[:2]): cols[2:] for cols in
                (line.split("\t") for line in lines.decode().splitlines()[1:])}
    require(set(previous) == set(pairs), "v44/v29 baseline does not cover this neighborhood")
    rows = dict(checked_rows(directory, pairs, ENDPOINTS_SHA, sha256(pair_bytes(pairs)).hexdigest()))
    totals, by_family, prior_programs, versions = Counter(), {}, sha256(), set()
    enrolled_programs = sha256()
    for pair in pairs:
        row = rows[pair]
        old_status, old_fast, old_cert = previous[pair]
        fast, certified = vector(row, "fast"), vector(row, "certified")
        versions.add((row["version"], row["certifiedVersion"]))
        require(fast == vector(row, "fastReplay") and certified == vector(row, "certifiedReplay"), f"replay drift {pair}")
        require(row["status"] in ("MATCHED", "UNCHECKABLE", "MISMATCH"), f"invalid native replay {pair}")
        reverse = rows[pair[::-1]]
        require((row["status"], fast, certified) == (reverse["status"], reverse["fast"], reverse["certified"]),
                f"asymmetric scores or replay status {pair}")
        enrolled = families[pair] in ENROLLED_FAMILIES or old_status == "MATCHED"
        if enrolled:
            require(row["status"] == "MATCHED", f"lost enrolled native match {pair}")
            enrolled_programs.update(native_program(pair, row))
            enrolled_programs.update(bytes(fast))
        equal = fast == certified
        require(equal or old_fast != old_cert, f"new score disagreement {pair}")
        if row["status"] == "MATCHED":
            validate_row(row, None)
            verify_source_actions(expressions, row)
        if old_status == "MATCHED":
            require(row["status"] == old_status and fast == json.loads(old_fast) and certified == json.loads(old_cert),
                    f"previous native match or score changed {pair}")
            prior_programs.update(native_program(pair, row))
            prior_programs.update(bytes(fast))
        counts = Counter(rows=1, enrolled=int(enrolled), previouslyMatched=int(old_status == "MATCHED"), matched=int(row["status"] == "MATCHED"),
                         previouslyUnequal=int(old_fast != old_cert), unequal=int(not equal))
        totals.update(counts)
        by_family.setdefault(families[pair], Counter()).update(counts)
    require(prior_programs.hexdigest() == PRIOR_PROGRAMS_SHA, "previously matched ordered programs changed")
    require(totals["enrolled"] == 592 and enrolled_programs.hexdigest() == ENROLLED_PROGRAMS_SHA,
            "enrolled original scores or ordered native programs changed")
    require(len(versions) == 1, "mixed engine versions")
    report = dict(totals=totals, families=by_family, versions=sorted(versions),
                  priorProgramsSha256=prior_programs.hexdigest(), enrolledProgramsSha256=enrolled_programs.hexdigest())
    print(json.dumps(report, indent=2, sort_keys=True))


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    mode = cli.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for native captures")
    mode.add_argument("--verify-rows", type=Path, help="check a previous capture")
    cli.add_argument("--classes", type=Path, help="precompiled workspace classes")
    cli.add_argument("--workers", type=int, default=3)
    args = cli.parse_args()
    if args.workers < 1 or (args.verify_rows and args.classes):
        cli.error("use positive --workers and supply --classes only with --output")
    endpoints, families = cohort()
    if args.output:
        run(args.output.resolve(), args.classes, args.workers, endpoints, sorted(families))
    verify(args.output or args.verify_rows, families)


if __name__ == "__main__":
    main()
