"""Check both directions of every edit in two six-predicate rigid-scope neighborhoods."""
import argparse
from hashlib import sha256
from itertools import permutations
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verify_binder_multiplicity_cohort import checked_rows, native_program, pair_bytes, require, run, validate_row

ENDPOINTS_SHA = "d36b0d7e2f615f307a33281311b3088405ba2dc6eb90d5fe6eca7df3b6d7c87e"
PAIRS_SHA = "ae068a3e01fc5003c128ed857fe95f9fcc814f12a597acf9a346069609cec024"
V48_PROGRAMS_SHA = "15e5c0795cb5c7a2c2057d1578b22fd8657549210d4de51f312c07b2e556112d"


def cohort():
    expressions = {}
    pairs = []
    families = [
        ("head", ["one", "lone"], "{} y:A | all x:set A,z:set A | ",
         ["x.r=y and z.r=x", "z.r=y and x.r=z", "x.s=y and z.r=x"]),
        ("inner", ["one", "set"], "all x:set A,y:set A | lone z:A | all w:{} A | ",
         ["x.r=y and w.s=z", "y.r=x and w.s=z", "x.s=y and w.s=z"]),
    ]
    for family, choices, prefix, bodies in families:
        keys = []
        for h, kind in enumerate(choices):
            for b, body in enumerate(bodies):
                key = f"{family}{h}{b}"
                expressions[key] = prefix.format(kind) + body
                keys.append(key)
        pairs.extend(permutations(keys, 2))
    endpoints = (json.dumps(expressions, sort_keys=True, indent=2) + "\n").encode()
    require(sha256(endpoints).hexdigest() == ENDPOINTS_SHA and sha256(pair_bytes(pairs)).hexdigest() == PAIRS_SHA,
            "rigid-scope inputs changed")
    return endpoints, pairs


def verify(directory, pairs):
    old_programs = sha256()
    preserved = renamed = paid = 0
    for (a, b), row in checked_rows(directory, pairs, ENDPOINTS_SHA, PAIRS_SHA):
        declaration = int(a[-2] != b[-2])
        field = int((a[-1] == "2") != (b[-1] == "2"))
        swapped = (a[-1] == "1") != (b[-1] == "1")
        # With no declaration charge, the two SET siblings may rename together.
        # A charge on the rigid head or the distant inner declaration fixes
        # the unequal owner names at two body reads. The field update is independent.
        matrix = field + (2 * declaration if swapped else 0)
        validate_row(row, [declaration + matrix, 0, declaration, matrix])
        program = native_program((a, b), row)
        if not swapped:
            old_programs.update(program)
            preserved += 1
        elif declaration:
            paid += 1
        else:
            renamed += 1
    require((preserved, paid, renamed) == (28, 16, 16), "wrong rigid-scope coverage")
    require(old_programs.hexdigest() == V48_PROGRAMS_SHA, "previous v48 ordered edits changed")
    return dict(matched=len(pairs), scoreDisagreements=0, preservedMatches=preserved,
                repairedPaidPaths=paid, recoveredUnpaidRenamings=renamed, oldProgramsSha256=old_programs.hexdigest())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for the native capture")
    mode.add_argument("--verify-rows", type=Path, help="check a previous capture")
    parser.add_argument("--classes", type=Path, help="precompiled workspace classes")
    args = parser.parse_args()
    if args.verify_rows and args.classes:
        parser.error("supply --classes only with --output")
    endpoints, pairs = cohort()
    if args.output:
        run(args.output.resolve(), args.classes, 1, endpoints, pairs)
    report = json.dumps(verify(args.output or args.verify_rows, pairs), sort_keys=True, indent=2)
    if args.output:
        (args.output / "report.json").write_text(report + "\n")
    print(report)


if __name__ == "__main__":
    main()
