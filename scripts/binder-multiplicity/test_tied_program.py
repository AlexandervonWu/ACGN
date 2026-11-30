#!/usr/bin/env python3
"""Check ordered programs and occurrence identity against a saved cohort run.

    python3 scripts/binder-multiplicity/test_tied_program.py /tmp/acgn-binder-cohort
    python3 scripts/binder-multiplicity/test_tied_program.py --wider /tmp/acgn-wider-cohort
"""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

VERIFIER = Path(__file__).resolve().parents[1] / "verify_binder_multiplicity_cohort.py"
TIED_PAIR = ("sameBlockDisjoint_aOOf", "sameBlockDisjoint_aTTf")
DOMAIN_PAIR = ("simple_aOTf", "dependentSet_aOTf")
PRIOR_PROGRAM_FAILURE = "ordered native program fingerprint differs on the 1,768"
TEMPORAL_PAIR = ("simple_aOOf", "temporalBranches_aOOf")


def change_tied_order(row):
    if any(row[key] != [3, 0, 3, 0] for key in ("fast", "certified", "fastReplay", "certifiedReplay")):
        raise ValueError("unexpected tied score")
    for arm in ("fastActions", "certifiedActions"):
        actions = row[arm]
        permutation, = (a for a in actions if a["stage"] == "declarationPermutation")
        paid_indices = [i for i, a in enumerate(actions) if a["stage"] == "declaration" and a["cost"] > 0]
        paid = [actions[i] for i in paid_indices]
        if (permutation["source"] != [2, 0, 1] or permutation["target"] != [2, 0, 1]
                or [a["source"] for a in paid] != [2, 0, 1] or any(a["target"] != a["source"] for a in paid)):
            raise ValueError("unexpected preserved v39 declaration program")
        permutation.update(source=[0, 1, 2], target=[0, 1, 2])
        for i, action in zip(paid_indices, sorted(paid, key=lambda a: a["source"])):
            actions[i] = action
    if row["fastActions"] != row["certifiedActions"]:
        raise ValueError("the tampered arms must still agree")


def change_lineage(row, break_alias):
    changed = 0
    for arm in ("fastBlocks", "certifiedBlocks"):
        for block in row[arm]:
            for entry in block["entries"]:
                for side in ("before", "after"):
                    node = entry["payload"].get(side)
                    if not isinstance(node, dict) or "nativeEvidence" not in node:
                        continue
                    evidence = json.loads(node["nativeEvidence"])
                    source = evidence.get("sourceOccurrenceLineage", 0)
                    certified = evidence.get("certificationOccurrenceLineage", 0)
                    if break_alias:
                        if source > 0 and source == certified:
                            evidence["certificationOccurrenceLineage"] = source + 1_000_000
                            node["nativeEvidence"] = json.dumps(evidence)
                            return
                    else:
                        for field in ("sourceOccurrenceLineage", "certificationOccurrenceLineage"):
                            if evidence.get(field, 0) > 0:
                                evidence[field] += 1_000_000
                                changed += 1
                        node["nativeEvidence"] = json.dumps(evidence)
    if not changed:
        raise ValueError("no matching positive occurrence lineage on the chosen temporal pair")


def reorder_domain_actions(row):
    for arm in ("fastActions", "certifiedActions"):
        actions = row[arm]
        first, second = next((i, i + 1) for i in range(len(actions) - 1)
                             if actions[i]["stage"] == actions[i + 1]["stage"]
                             and actions[i] != actions[i + 1])
        actions[first], actions[second] = actions[second], actions[first]


def check_variant(directory, command, pair, edit, expected_failure=None):
    with TemporaryDirectory(prefix="acgn-binder-program-control-") as path:
        temporary = Path(path)
        for source in [directory / "endpoints.json", directory / "pairs.tsv"]:
            (temporary / source.name).symlink_to(source)
        changes = 0
        for shard in sorted(directory.glob("rows-*.jsonl")):
            rows = [json.loads(line) for line in shard.read_bytes().splitlines()]
            for row in rows:
                if (row["a"], row["b"]) == pair:
                    edit(row)
                    (temporary / shard.name).write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8")
                    changes += 1
            if not (temporary / shard.name).exists():
                (temporary / shard.name).symlink_to(shard)
        if changes != 1:
            raise ValueError(f"expected one directed control, changed {changes}")
        result = subprocess.run([*command, temporary], capture_output=True, text=True)
        if expected_failure is None and result.returncode:
            raise RuntimeError(f"bijective lineage transport lost its fingerprint\n{result.stderr}")
        if expected_failure and (result.returncode == 0 or expected_failure not in result.stderr):
            raise RuntimeError(f"changed program passed or the wrong check failed\n{result.stderr}")


def check_wider_controls(directory, command):
    pair = ("fork3_0_0", "fork3_1_1")

    def change_decl(row):
        for arm in ("fastActions", "certifiedActions"):
            row[arm][2]["sourceTuple"][2] = "SOME"

    def move_read_cost(row):
        # Keep both engines, totals and action counts equal.
        for arm in ("fastActions", "certifiedActions"):
            matrix = [op for op in row[arm] if op["stage"] == "matrix"]
            paid = next(op for op in matrix if op["cost"] > 0)
            paid["cost"], matrix[0]["cost"] = 0, paid["cost"]

    def change_guard_owner(row):
        guard_read = next(n for n in row["dependencyMatrixEndpoints"][0] if n["certifiedPath"] == "$/0/2/1/0")
        guard_read["originalOwner"] = "root/predicate[0]/decl[1]@pos"

    def reorder_matrix(row):
        for arm in ("fastActions", "certifiedActions"):
            row[arm][-2:] = reversed(row[arm][-2:])

    def remove_kept_link(row):
        maps = row["fastDependencyMaps"]
        kept, = maps["selected"].keys() - maps["paid"].keys()
        del maps["selected"][kept]

    def remove_paid_link(row):
        row["certifiedDependencyMaps"]["paid"].popitem()

    for edit, failure in ((change_decl, "original declaration diagonals or charges"),
                          (move_read_cost, "changed source matrix edits or guard reads"),
                          (change_guard_owner, "wrong original owner of matrix read"),
                          (remove_kept_link, "wrong kept or paid native binder map"),
                          (remove_paid_link, "wrong paid native binder map"),
                          (reorder_matrix, "wider 44 dependency programs changed"),
                          (lambda r: r.update(fixedChoiceReplaysChecked=False), "missing fixedChoiceReplaysChecked")):
        check_variant(directory, command, pair, edit, failure)
    print("Rejected changes to a source declaration, a matrix charge, a guard owner, a kept link, "
          "a paid link, matrix action order and fixed-choice replay evidence.")


def main():
    cli = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    cli.add_argument("directory", type=Path, help="saved portable verifier output")
    cli.add_argument("--wider", action="store_true", help="test original-slot and matrix evidence on the wider cohort")
    args = cli.parse_args()
    directory = args.directory.resolve(strict=True)
    if args.wider:
        command = [sys.executable, "-O", str(VERIFIER), "--wider", "--verify-rows"]
        subprocess.run([*command, directory], check=True)
        check_wider_controls(directory, command)
        return
    command = [sys.executable, "-O", str(VERIFIER), "--verify-rows"]
    subprocess.run([*command, directory], check=True)
    check_variant(directory, command, TIED_PAIR, change_tied_order, PRIOR_PROGRAM_FAILURE)
    check_variant(directory, command, TEMPORAL_PAIR, lambda r: change_lineage(r, break_alias=False))
    check_variant(directory, command, TEMPORAL_PAIR, lambda r: change_lineage(r, break_alias=True), PRIOR_PROGRAM_FAILURE)
    check_variant(directory, command, DOMAIN_PAIR,
                  lambda r: r["guardedCarrierMatrixActions"][0].update(ownerOrdinals=[1]),
                  "wrong dependent declaration owner")
    check_variant(directory, command, DOMAIN_PAIR, reorder_domain_actions,
                  "ordered native program fingerprint differs on the 572 new matches")
    check_variant(directory, command, DOMAIN_PAIR, lambda r: r.update(status="UNCHECKABLE"),
                  "expected checked ordered match")
    print("Rejected a substituted guard owner, a replay downgrade, two equal-cost action reorders "
          "and a broken occurrence alias. Accepted a bijective lineage renaming.")


if __name__ == "__main__":
    main()
