"""Replay the 480 restricted-range and 614 wider temporal comparisons against v48."""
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
ENDPOINTS_SHA = "3103c475cf98b57ff75c3b73a87113bfa43fc505d0a0e659458ac507d7f67d95"
V48_SHA = "768377cddbfef5375f318fdce4029da08cade524d3b3318d4fa90ccf00443d87"


def cohort():
    endpoints = (FIXTURES / "temporal-import-endpoints.json").read_bytes()
    baseline = (FIXTURES / "temporal-import-v48.tsv").read_bytes()
    require(sha256(endpoints).hexdigest() == ENDPOINTS_SHA and sha256(baseline).hexdigest() == V48_SHA,
            "temporal fixture or v48 evidence digest changed")
    entries = list(csv.DictReader(baseline.decode().splitlines(), delimiter="\t"))
    previous = {(row["source"], row["target"]): row for row in entries}
    require(len(entries) == len(previous) == 1094 and list(previous) == sorted(previous),
            "expected 1,094 distinct ordered temporal comparisons")
    require({key for pair in previous for key in pair} == set(json.loads(endpoints))
            and all((b, a) in previous for a, b in previous), "incomplete temporal enrollment")
    return endpoints, previous


def verify(directory, previous):
    pairs = list(previous)
    failures = Counter()
    first_failure = {}
    totals = {}
    versions = set()
    for pair, row in checked_rows(directory, pairs, ENDPOINTS_SHA, sha256(pair_bytes(pairs)).hexdigest()):
        family = "restrictedRange" if pair[0].startswith("t") else "wide"
        counters = totals.setdefault(family, Counter())
        counters["directions"] += 1
        counters["matched"] += row["status"] == "MATCHED"
        counters["scoreDisagreements"] += row["fast"] != row["certified"]
        versions.add((row["version"], row["certifiedVersion"]))
        old = previous[pair]
        retained = old["v48_status"] == "MATCHED"
        counters["v48Matched"] += retained
        counters["v48ScoreDisagreements"] += old["v48_fast"] != old["v48_certified"]
        try:
            expected = list(map(int, old["v48_fast"].split(","))) if retained else None
            validate_row(row, expected)
            require("blocks" in row and "actions" not in row, "expected ordered temporal blocks")
            # Both full native arrays are included. Only fresh allocation counters
            # are reindexed, preserving every alias, operation order, and charge.
            program = native_program(pair, row)
            if retained:
                require(sha256(program).hexdigest() == old["v48_program_sha256"], "previous temporal program changed")
                counters["preservedMatches"] += 1
        except (KeyError, ValueError, AssertionError) as exc:
            key = f"{family}/{row['status']}" if row["status"] != "MATCHED" else f"{family}/invalid match"
            failures[key] += 1
            first_failure.setdefault(key, {"pair": pair, "reason": row.get("reason"), "detail": str(exc)})
    require(len(versions) == 1, "mixed temporal capture versions")
    for family, expected in (("restrictedRange", (480, 400, 16)), ("wide", (614, 320, 226))):
        require(tuple(totals[family][key] for key in ("directions", "v48Matched", "v48ScoreDisagreements")) == expected,
                f"wrong v48 enrollment for {family}")
    return {"versions": sorted(versions), "families": totals, "failures": failures, "firstFailure": first_failure}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--output", type=Path, help="new directory for native captures and report")
    mode.add_argument("--verify-rows", type=Path, help="check a completed capture")
    parser.add_argument("--classes", type=Path, help="precompiled current workspace classes")
    parser.add_argument("--workers", type=int, default=2)
    args = parser.parse_args()
    if args.workers < 1 or (args.verify_rows and args.classes):
        parser.error("supply positive --workers and use --classes only with --output")
    endpoints, previous = cohort()
    if args.output:
        run(args.output.resolve(), args.classes, args.workers, endpoints, list(previous))
    result = verify(args.output or args.verify_rows, previous)
    report = json.dumps(result, sort_keys=True, indent=2)
    print(report)
    if args.output:
        (args.output / "report.json").write_text(report + "\n")
    return int(bool(result["failures"]))


if __name__ == "__main__":
    raise SystemExit(main())
