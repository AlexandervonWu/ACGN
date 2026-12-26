"""Check structural normalization and command-only proofs through both default runners."""
import csv
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[3]
JARS = ("AlloyASG-Release.jar", "slf4j-simple-2.0.20.jar", "commons-cli-1.11.0.jar",
        "json-java.jar", "slf4j-api-2.0.20.jar", "AlloyParser.jar", "AlloyASG.jar", "alloy.jar")
RESIDUAL = "RESIDUAL:4e3c2b21fbd0faa6c170bc073a55e5eb84f69c922bfad482fbc6bd05ff9c35f3"
# Each value gives the command witness and the independent structural distance.
CASES = {
    "classroom_rl/correct/6SaKTDtHbkfiD6pbh_inv8.als": ("fiber", 11),
    # The cardinality comparison can overflow. Its IFF stays intact in the
    # structural input, while the fixed-command classifier still proves zero.
    "trainStationNew/correct/2j59AQ2mBXJ3HFHRu_inv5.als": ("classifier", 16),
    "coursesNew/correct/YrQBtYjxRadc3HhJi_inv1.als": ("role", 11),
    "socialMedia/correct/8PX5zdXt3Q226DThH_inv4.als": ("mixedRole", 17),
    "graphs/correct/Xj8o4rH8bNcE7oZ5A_inv2.als": ("difference", 8),
    "classroom_fol/correct/26zQNscBsyC5uxWLb_inv15.als": (RESIDUAL, 0),
    "productionLineNew/correct/2EbtAyho6Cz2PfkEC_inv4.als": ("SIDE:countPositive", 21),
    "classroom_fol/both/4J8sS2Kr8KrhgsN6R_inv4.als": (None, 11),
}


def check(classes, tmp):
    # Check the paired runner using the real corrected labels. The isolated
    # pool fixture preserves the original seven oracle edges, including
    # source-command matches whose two sides diverge at larger scopes.
    source, fixture = tmp / "input", tmp / "pool-fixture"
    with (ROOT / "docs/predicate-rules/reclassified.csv").open(newline="") as f:
        moves = {r["old_path"]: r for r in csv.DictReader(f)}
    actual_cases = {}
    for path, case in CASES.items():
        actual = moves[path]["new_path"] if path in moves else path
        src = ROOT / "classified-data" / actual
        if path in moves:
            assert hashlib.sha256(src.read_bytes()).hexdigest() == moves[path]["sha256"]
        actual_cases[actual] = case
        for target in (source / actual, fixture / path):
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, target)
    assert len(actual_cases) == len(CASES) and len(CASES.keys() & moves.keys()) == 6

    classpath = os.pathsep.join([str(classes), *(str(ROOT / "lib" / jar) for jar in JARS)])

    def run(runner, data, output, *flags):
        subprocess.run(["java", "-ea", "-Xmx1g", "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn",
                        "-cp", classpath, "is.fivefivefive.CanDis." + runner,
                        data, tmp / output, "--threads", "2", "--skip-rewards", *flags], check=True)

    run("CanonicalBatchTest", source, "batch", "--diagnostic-operations")
    rows = json.loads((tmp / "batch/diagnostic-operations-distances.json").read_text())["results"]
    assert len(rows) == len(CASES) and {r["relativePath"] for r in rows} == actual_cases.keys()
    for row in rows:
        rule, distance = actual_cases[row["relativePath"]]
        decision, = row["commandComparisons"]
        assert row["success"] and row["nativeOperationStatus"] == "MATCHED" and decision["carrierBounds"]
        assert row["distance"] == row["legacyCanonicalDistance"] == distance, (row["relativePath"], row["distance"])
        assert (row["statusFolder"] == "CORRECT") == (distance == 0)
        assert (row["leftStructuralKey"] == row["rightStructuralKey"]) == (distance == 0)
        assert row["jointRootRules"] == ([RESIDUAL] if rule == RESIDUAL else [])
        if rule == "classifier":
            assert any("CARDINALITY" in phase and "<=>" in phase for phase in row["leftIRTemporalFOL"])
            assert all("<=>" not in phase for phase in row["rightIRTemporalFOL"])
        if rule == RESIDUAL:
            assert RESIDUAL in row["leftRootRules"]
        assert decision["comparisonVersion"] == "fixed-command-source-v2-predicate-rules"
        assert decision["rules"] == ([rule] if rule else [])
        assert decision["native"] == ("UNSAT" if rule else "NOT_RUN")
        assert decision["comparisonDistance"] == (0 if rule else row["distance"])

    run("Alloy4FunAugmenter", fixture, "pool")
    pool = tmp / "pool"
    index = json.loads((pool / "index.json").read_text())
    edges = [json.loads(line) for line in (pool / index["defaultCorrectPoolComparisons"]).read_text().splitlines()]
    assert len(edges) == 7 and {e["leftSource"] for e in edges} == {p for p, (r, _) in CASES.items() if r}
    forms = [json.loads(line) for line in (pool / index["defaultCorrectPoolForms"]).read_text().splitlines()]
    keys = {}
    for form in forms:
        assert hashlib.sha256(form["stableForm"].encode()).hexdigest() == form["digest"]
        for kind in ("Structural", "Canonical"):
            for member in form[kind.lower() + "Members"]:
                key = (member["source"], member["name"], kind)
                assert key not in keys
                keys[key] = form["digest"]
    assert len(keys) == 2 * 15
    for edge in edges:
        rule, distance = CASES[edge["leftSource"]]
        assert edge["rightSource"] == edge["leftSource"] and edge["rules"] == [rule]
        assert edge["equivalent"] and edge["native"] == "UNSAT"
        assert edge["structuralZero"] == (distance == 0)
        assert edge["structuralRules"] == ([RESIDUAL] if rule == RESIDUAL else [])
        assert (edge["leftStructuralKey"] == edge["rightStructuralKey"]) == (distance == 0)
        assert edge["leftCanonicalKey"] == edge["rightCanonicalKey"]
        for side in ("left", "right"):
            for kind in ("Structural", "Canonical"):
                assert edge[side + kind + "Key"] == keys[edge[side + "Source"], edge[side], kind]
    counts = json.loads((pool / index["defaultCorrectPoolCounts"]).read_text())
    assert counts["structuralClasses"] == counts["normalizedStructuralClasses"] == len(forms) == 14
    assert counts["commandScopedComponents"] == 8
    assert len(counts["pools"]) == 8 and all(p["noCommonCommand"] == 0 for p in counts["pools"])
    print("Both default runners verified structural normalization, scope-only matches and a negative control.")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temporary:
        check(Path(sys.argv[1]).resolve(), Path(temporary))
