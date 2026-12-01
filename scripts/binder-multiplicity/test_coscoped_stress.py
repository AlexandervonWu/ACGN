"""Replay the 512 off-grid binder comparisons and preserve every v48 match."""
import argparse
from collections import Counter
import csv
from hashlib import sha256
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verify_binder_multiplicity_cohort import checked_rows, native_program, pair_bytes, require, run, validate_row

FIXTURES = Path(__file__).resolve().parent
ENDPOINTS = FIXTURES / "co-scope-stress-endpoints.json"
BASELINE = FIXTURES / "co-scope-stress-v48.tsv"
ENDPOINTS_SHA = "b766cdab08f3bfee48a216f22bc23c0141a85530bc4d1bf04dbaa4d9fd8e24ff"
BASELINE_SHA = "99f44bc58e73e19dce71d29673bb57a10050a02f40609adb0231d90cc781362b"


def cohort():
    endpoints = ENDPOINTS.read_bytes()
    baseline = BASELINE.read_bytes()
    require(sha256(endpoints).hexdigest() == ENDPOINTS_SHA, "off-grid endpoint fixtures changed")
    require(sha256(baseline).hexdigest() == BASELINE_SHA, "off-grid pair enrollment or v48 evidence changed")
    rows = csv.DictReader(baseline.decode().splitlines(), delimiter="\t")
    previous = {(r["source"], r["target"]): r for r in rows}
    families = Counter(a.split("/")[0] for a, _ in previous)
    require(families == {"live": 320, "unused": 180, "negative": 12}, "wrong off-grid enrollment")
    require({name for pair in previous for name in pair} == set(json.loads(endpoints)), "missing off-grid endpoint")
    require(all((b, a) in previous for a, b in previous), "missing reverse comparison")
    return endpoints, previous


def verify(directory, previous):
    pairs = list(previous)
    versions = set()
    scores = {}
    old_statuses = Counter()
    old_disagreements = 0
    for pair, row in checked_rows(directory, pairs, ENDPOINTS_SHA, sha256(pair_bytes(pairs)).hexdigest()):
        old = previous[pair]
        old_statuses[old["v48_status"]] += 1
        old_disagreements += old["v48_fast"] != old["v48_certified"]
        retained = old["v48_status"] == "MATCHED"
        expected = list(map(int, old["v48_fast"].split(","))) if retained else None
        try:
            validate_row(row, expected)
            program = native_program(pair, row)
            if retained:
                require(old["v48_fast"] == old["v48_certified"], "v48 MATCHED component scores differ")
                require(sha256(program).hexdigest() == old["v48_program_sha256"], "v48 ordered edits changed")
        except (KeyError, ValueError, AssertionError) as error:
            raise ValueError(f"{pair}: {error}") from error
        scores[pair] = row["fast"]
        versions.add((row["version"], row["certifiedVersion"]))
    require(old_statuses == {"MATCHED": 208, "UNCHECKABLE": 294, "INVALID_REPLAY": 8, "MISMATCH": 2}
            and old_disagreements == 158, "wrong v48 baseline population")
    require(all(score == scores[b, a] for (a, b), score in scores.items()), "reverse component scores differ")
    require(len(versions) == 1, "mixed engine versions")
    return dict(matched=len(scores), scoreDisagreements=0, v48Statuses=old_statuses,
                v48ScoreDisagreements=old_disagreements, preservedMatches=old_statuses["MATCHED"],
                versions=sorted(versions))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for native captures and report")
    mode.add_argument("--verify-rows", type=Path, help="check an existing capture")
    parser.add_argument("--classes", type=Path, help="precompiled workspace classes")
    parser.add_argument("--workers", type=int, default=3)
    args = parser.parse_args()
    if args.workers < 1 or (args.verify_rows and args.classes):
        parser.error("use positive --workers and supply --classes only with --output")
    endpoints, previous = cohort()
    if args.output:
        run(args.output.resolve(), args.classes, args.workers, endpoints, list(previous))
    report = json.dumps(verify(args.output or args.verify_rows, previous), indent=2, sort_keys=True)
    if args.output:
        (args.output / "report.json").write_text(report + "\n")
    print(report)


if __name__ == "__main__":
    main()
