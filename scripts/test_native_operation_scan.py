#!/usr/bin/env python3
"""Finite new-mode CLI checks only; no corpus run or certification grant."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--classpath", required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--engine", choices=("workspace", "measured-v34"), default="workspace")
    args = parser.parse_args()
    if not __debug__:
        parser.error("This test requires Python assertions. Run without -O or PYTHONOPTIMIZE.")
    root = Path(__file__).resolve().parents[1]
    args.output = args.output.resolve()
    args.output.mkdir(parents=True, exist_ok=False)
    fixtures = args.output / "fixtures" / "both"
    fixtures.mkdir(parents=True)
    reduced = fixtures / "actions_inv.als"
    reduced.write_text("sig A { r,s:set A } pred inv { some r and some s } pred invc { no r and no s }\n")
    mixed = fixtures / "mixed_inv.als"
    mixed.write_text("sig A { r, s: set A }\n"
                     "pred inv { all x: set A, y: A | y in x.r and y in x.s }\n"
                     "pred invc { some A }\n")
    parameterized = fixtures / "parameterized_inv.als"
    parameterized.write_text("sig A { r: set A }\n"
                             "pred inv[x: A] { some x.r }\n"
                             "pred invc[x: A] { no x.r }\n")
    expected_refusals = {}
    expected_metric = "typed-fast-distance-v54-predicate-rules"
    expected_quotient = "certified-fast-rewrite-repair-distance-v37-predicate-rules"
    if args.engine == "measured-v34":
        expected_quotient = "certified-fast-rewrite-repair-distance-v25-retained-phase-representation"
        expected_metric = "typed-fast-distance-v38-selected-temporal-references"
        expected_refusals["parameterized"] = "PARAMETER_OR_IMPORTED_SCOPE_UNSUPPORTED"
        expected_refusals["mixed-multiplicity"] = "MIXED_MULTIPLICITY_ORDER_UNSUPPORTED"
    cases = [
        ("sase", root / "classified-data/classroom_fol/both/SASEHD8jPo2HgsuoJ_inv14.als"),
        ("jonx", root / "classified-data/classroom_fol/both/JoNXaXfKNJzGh3BFa_inv12.als"),
        ("wdi", root / "classified-data/classroom_fol/both/wdiLn4gC6q3bbYBad_inv3.als"),
        ("d3n2", root / "classified-data/classroom_rl/both/D3n2EfPhBboewRm7z_inv14.als"),
        ("ae26", root / "classified-data/classroom_rl/over/AE26k3aCggeBrqCrh_inv8.als"),
        ("5xc5", root / "classified-data/classroom_rl/under/5xC5nGeD2S6zDjCCo_inv14.als"),
        ("2cc", root / "classified-data/coursesNew/both/2CCEGTS6iiHpRqvCu_inv14.als"),
        ("5tvx", root / "classified-data/coursesNew/both/5TvX7MDJN22SSvqyR_inv13.als"),
        ("5vxy", root / "classified-data/coursesNew/both/5vxYh7NCpEPMmC47p_inv14.als"),
        ("ljrf", root / "classified-data/coursesNew/both/LJrfWwJdKiTdyytci_inv14.als"),
        ("wnq", root / "classified-data/coursesNew/correct/wnqMPtpNxnPYzru3g_inv14.als"),
        ("pvub", root / "classified-data/coursesNew/over/PvuBZf9iKQbBARbsj_inv14.als"),
        ("dcx", root / "classified-data/coursesNew/under/dcxEP6ZgQAktuDbeT_inv10.als"),
        ("2ek", root / "classified-data/coursesOld/both/2EKgnipH28DLyp8uK_inv13.als"),
        ("3mnrs", root / "classified-data/coursesOld/both/3mNrsLxL8mPXSK6gH_inv13.als"),
        ("temporal", root / "classified-data/classroom_fol/both/4J8sS2Kr8KrhgsN6R_inv4.als"),
        ("reduced", reduced),
        ("mixed-multiplicity", mixed),
        ("parameterized", parameterized),
    ]
    checks = []
    for label, source in cases:
        expected_refusal = expected_refusals.get(label)
        available = next(int(line.split()[1]) * 1024 for line in Path("/proc/meminfo").read_text().splitlines()
                         if line.startswith("MemAvailable:"))
        if available < 7 * 1024**3:
            raise RuntimeError("Need 1 GiB probe plus 6 GiB reserve")
        output = args.output / label
        command = ["java", "-Xmx1g", "-XX:+ExitOnOutOfMemoryError", "-Djava.io.tmpdir=" + str(args.output),
                   "-cp", args.classpath, "is.fivefivefive.CanDis.CanonicalBatchTest", str(source), str(output),
                   "--threads", "1", "--skip-rewards", "--diagnostic-operations"]
        with (args.output / (label + ".log")).open("w") as log:
            result = subprocess.run(command, cwd=root, stdout=log, stderr=subprocess.STDOUT, timeout=300)
        stopped = result.returncode != 0
        assert result.returncode == (1 if expected_refusal else 0), (label, expected_refusal, result.returncode)
        report = json.loads((output / ("diagnostic-operations-distances.partial.json" if stopped
                                     else "diagnostic-operations-distances.json")).read_text())
        assert report["parityPolicy"] == "diagnostic-native-operations-v1"
        assert report["quotientMetricVersion"] == expected_quotient, (args.engine, report["quotientMetricVersion"])
        assert report["fastRewriteMetricVersion"] == expected_metric, (args.engine, report["fastRewriteMetricVersion"])
        assert report["certificationStatus"] == "BLOCKED" and not report["publicationAllowed"]
        coverage = report["summary"]["nativeOperationReplay"]
        assert coverage["attempted"] == sum(coverage[k] for k in ("matched", "unchecked", "mismatches", "invalidReplay", "errors")) == 1
        if stopped:
            incident = json.loads((output / "parity-incident.json").read_text())
            assert incident["status"] == "STOPPED" and incident["reason"] == "TRACE_CORRESPONDENCE_DEFECT", incident
            assert incident["scanMode"] == "DIAGNOSTIC_OPERATIONS"
            assert incident["sourceSha256"] == hashlib.sha256(source.read_bytes()).hexdigest()
            replay = json.loads((output / "parity-native-replay.json").read_text())
            assert replay["captureStatus"] == "CAPTURED" and replay["sourceSha256"] == incident["sourceSha256"]
            sidecar = replay["diagnostic"]
            traces = sidecar["selectedNativeTraces"]
            assert all(traces[arm]["metricRepresentationExecutionChecked"] for arm in ("fast", "certified"))
            assert sidecar["status"] == "UNCHECKABLE" and sidecar["reason"] == expected_refusal, (label, sidecar["reason"])
            assert not sidecar["complete"] and not sidecar["publicationAllowed"]
            assert coverage["uncheckedReasons"] == {sidecar["reason"]: 1} and coverage["unchecked"] == 1
            if label == "mixed-multiplicity":
                assert sidecar["scanFast"] == sidecar["scanCertified"] == [13, 0, 2, 11]
            assert not (output / "diagnostic-operations-distances.json").exists()
            assert not (output / "diagnostic-operations-summary.md").exists()
        else:
            row, = report["results"]
            assert row["success"] and row["nativeOperationStatus"] == "MATCHED", (label, row)
            assert row["nativeOperationReason"] == "CHECKED_NATIVE_ACTIONS_EQUAL"
            assert coverage["matched"] == 1 and not coverage["uncheckedReasons"]
            if label == "wnq" and args.engine == "workspace":
                assert row["statusFolder"] == "CORRECT" and row["distance"] == row["legacyCanonicalDistance"] == 0
                assert row["leftStructuralKey"] == row["rightStructuralKey"]
            if label in ("mixed-multiplicity", "parameterized"):
                certified = [row[key] for key in ("distance", "quotientTemporalDistance",
                                                  "quotientQuantifierDistance", "quotientMatrixDistance")]
                fast = [row[key] for key in ("legacyCanonicalDistance", "legacyTemporalDistance",
                                             "legacyQuantifierDistance", "legacyMatrixDistance")]
                expected = [13, 0, 2, 11] if label == "mixed-multiplicity" else [1, 0, 0, 1]
                assert certified == fast == expected
            assert not (output / "parity-incident.json").exists()
            assert not (output / "diagnostic-operations-distances.partial.json").exists()
        inventory = {p: hashlib.sha256(p.read_bytes()).hexdigest() for p in output.iterdir() if p.is_file()}
        retry_log = args.output / (label + "-no-overwrite.log")
        with retry_log.open("w") as log:
            rerun = subprocess.run(command, cwd=root, stdout=log, stderr=subprocess.STDOUT, timeout=300)
        refusal = ("Refusing to overwrite an unresolved parity incident" if stopped
                   else "Use a fresh output directory")
        assert rerun.returncode == 1 and refusal in retry_log.read_text(), label
        assert inventory == {p: hashlib.sha256(p.read_bytes()).hexdigest() for p in output.iterdir() if p.is_file()}
        checks.append(dict(case=label, stopped=stopped, coverage=coverage))
    (args.output / "checks.json").write_text(json.dumps(checks, indent=2) + "\n")
    stopped_count = sum(check["stopped"] for check in checks)
    print(f"PASS: {args.engine}, {len(checks) - stopped_count} matched, "
          f"first incidents retained={stopped_count}, rejected overwrites, certification BLOCKED")


if __name__ == "__main__":
    main()
