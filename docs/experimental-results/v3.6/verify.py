#!/usr/bin/env python3
"""Verify the official CanDis v3.6 release from its two measured runs (Python 3.11+)."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

if sys.version_info < (3, 11):
    raise SystemExit("Use Python 3.11 or later to verify the release.")
sys.dont_write_bytecode = True
RELEASE = Path(__file__).resolve().parent
PREVIEW = RELEASE.with_name("v3.6-preview")
sys.path.insert(0, str(PREVIEW / "reproduction"))
from common import check, inventory, read, sha


# The original inventories predate the official native run.
# Original preview inventory SHA-256 931a6f470e9a59fd4a8b932ff9cf2e7ab325eb33a10cc1fa506c0c3369336ca8
PORTABLE_PREVIEW_INVENTORY = "9c080acb0116ec16f4ce35e37b4ef64ac0875347548642852f5c612148252c7a"
V35_NATIVE_INVENTORY = "ffe7973a44620d7cc0527168fd67f7e7de363c7d44609beb9d36fbe5d4fe3655"
NATIVE_RUN = "d9996a71-0f68-4af0-96e2-810795b67692"


def release_summary(repo):
    native = read(RELEASE / "native/verification.json")
    headline = read(PREVIEW / "headline/five-stage-headlines.json")
    receipt = read(PREVIEW / "headline/run-receipt.json")
    historical = read(PREVIEW / "verification.json")
    scores = historical["scalarComparisonWithV35"]
    pins = dict(line.split("=", 1) for line in
                (repo / "scripts/pipelines/v3.6.env").read_text().splitlines()
                if line and not line.startswith("#"))
    check(native["status"] == "VERIFIED" and native["nativeRunId"] == NATIVE_RUN,
          "Expected the verified v3.6 native census")
    check(native["measuredCommit"] == receipt["git"]["commit"] == pins["producer_commit"]
          and native["measuredJarSha256"] == receipt["experimentJar"]["sha256"] == pins["jar_sha256"]
          and receipt["source"]["sha256"] == pins["source_sha256"] and receipt["git"]["dirty"] is False,
          "The native run, headline run and stable runtime must use the same measured producer")
    check(native["scoreRunId"] == historical["identity"]["runId"] == receipt["runId"] == headline["runId"]
          and historical["manifestSha256"] == receipt["manifestSha256"],
          "Native census used a different headline run")
    total = native["rows"]
    within = native["withinRun"]
    check(total == native["checked"] == scores["comparisons"] == 1_894_168
          and native["logicalPairs"] - native["astIdenticalExclusions"] == total
          and native["submissions"] == scores["submissions"] == 42_386,
          "Incomplete ranking coverage")
    check(within["statusCounts"].get("MATCHED") == total and sum(within["statusCounts"].values()) == total
          and within["flat"] + within["temporal"] == total and native["nonconforming"] == 0,
          "Each enrolled comparison must have a checked ordered native replay")
    for key in ("fastCertifiedScoreDisagreements", "fastPublishedScoreChanges",
                "certifiedPublishedScoreChanges", "orderedProgramDisagreements"):
        check(within[key] == 0, f"Nonzero discrepancy count in {key}")
    prior = native["comparedWithV35"]
    check(prior["rows"] == total and prior["fastScoreChanges"] == prior["certifiedScoreChanges"]
          == scores["changedScores"] == 0 and scores["changedBestScore"] == scores["changedNearestReferenceSets"] == 0,
          "Cross-release ranking changed")
    check(prior["literalOrderedCommitments"] + prior["verifiedOccurrenceTranslations"] == total
          and all(prior[k] == 0 for k in ("changedFlatPrograms", "changedTemporalPrograms", "changedModes")),
          "The v3.5 ordered native programs were not all accounted for and preserved")
    pools = headline["correctPools"]
    check((native["pools"], native["references"]) == (pools["groups"], pools["references"]),
          "Native and five-stage reference pools differ")
    paired = headline["pairedSummary"]["nativeOperationReplay"]
    check(paired["matched"] == paired["attempted"] == headline["measured"],
          "Five-stage paired replay is incomplete")
    check(headline["pairedSummary"]["incorrectCanonicalZero"] == headline["armStats"]["canonical"]["incorrectEquivalentPairs"] == 0,
          "Incorrect pairs at structural distance zero")
    witnesses = read(RELEASE / "native/temporal-witnesses.json")
    temporal = read(RELEASE / "native/temporal-verification.json")
    check(temporal["status"] == "VERIFIED" and witnesses["asset"] == temporal["asset"] == "acgn-v3.6-temporal-witnesses.zip"
          and witnesses["sha256"] == temporal["assetSha256"] and witnesses["bytes"] == temporal["assetBytes"]
          and witnesses["captures"] == within["temporal"] == temporal["captures"]
          and witnesses["compressedCaptureBytes"] == temporal["compressedCaptureBytes"],
          "Temporal witness archive and its independent verification differ")
    clock = read(RELEASE / "native/timing.json")
    check(clock["nativeRunId"] == NATIVE_RUN and clock["headlineRunId"] == receipt["runId"]
          and clock["jarSha256"] == pins["jar_sha256"] and clock["rows"] == total,
          "Native timing receipt belongs to another run")
    rebuilt = read(RELEASE / "build-verification.json")
    check(rebuilt["producerCommit"] == native["measuredCommit"] and rebuilt["cmp"] is True
          and rebuilt["rebuiltSha256"] == rebuilt["officialCandidateSha256"] == native["measuredJarSha256"]
          and rebuilt["bytes"] == receipt["experimentJar"]["sizeBytes"]
          and rebuilt["dependencyManifestSha256"] == pins["dependency_manifest_sha256"],
          "Independent JAR rebuild differs")
    runtime = headline["synthetic"]
    return {
        "edition": "v3.6",
        "status": "VERIFIED",
        "producer": {"commit": native["measuredCommit"], "jarSha256": native["measuredJarSha256"],
                     "sourceSha256": pins["source_sha256"]},
        "headline": {"runId": receipt["runId"], "manifestSha256": receipt["manifestSha256"],
                     "previewInventorySha256": PORTABLE_PREVIEW_INVENTORY},
        "native": {"runId": native["nativeRunId"], "verificationSha256": sha(RELEASE / "native/verification.json"),
                   "logicalPairs": native["logicalPairs"], "astIdenticalExclusions": native["astIdenticalExclusions"],
                   "submissions": native["submissions"], "compared": total, "checked": native["checked"],
                   "nonconforming": native["nonconforming"], **within},
        "temporalWitnesses": {"asset": witnesses["asset"], "sha256": witnesses["sha256"], "bytes": witnesses["bytes"],
                              "captures": temporal["captures"],
                              "orderedCaptureAndProgramBindingsSha256": temporal["orderedCaptureAndProgramBindingsSha256"]},
        "wallTime": {"nativeReplay": clock["nativeReplay"], "nativeService": clock["service"]},
        "v35Comparison": {"nativeInventorySha256": V35_NATIVE_INVENTORY, "native": prior, "ranking": scores},
        "studentOracle": {"files": headline["dataset"]["fileCount"], "compared": headline["measured"],
                          "matched": paired["matched"], "correct": headline["correct"], "incorrect": headline["incorrect"],
                          "structuralZeros": headline["structuralZeros"],
                          "incorrectZeros": headline["armStats"]["canonical"]["incorrectEquivalentPairs"]},
        "pools": {key: pools[key] for key in ("groups", "references", "structuralClasses", "pairs", "structuralZeros",
                                              "matches", "commandScopedComponents")},
        "slotTyping": {"timeoutSeconds": runtime["timeoutSeconds"], "predicates": runtime["predicates"],
                       "typedCompleted": runtime["all"]["typed"]["completed"],
                       "untypedCompleted": runtime["all"]["untyped"]["completed"],
                       "bothCompleted": runtime["jointlyCompleted"], "medianRatios": runtime["ratioOfMatchedMedians"]},
    }


def headline_section(data):
    n = data["native"]
    p = data["pools"]
    s = data["studentOracle"]
    t = data["slotTyping"]
    report = "docs/experimental-results/v3.6/README.md"
    reductions = 100 * (p["references"] - p["structuralClasses"]) / p["references"]
    return "\n".join([
        "## Measured results · v3.6",
        "",
        f"- **Full ranking replay.** Fast and Certified matched scores and ordered native edits on "
        f"**{n['checked']:,}/{n['compared']:,}** eligible student-to-reference comparisons across "
        f"{n['submissions']:,} submissions. Every comparison was checkable. [Replay evidence]({report}#native-replay)",
        f"- **Canonical forms.** Across {p['groups']} correct-reference pools, "
        f"**{p['references']:,} distinct ASTs yielded {p['structuralClasses']:,} structural forms** "
        f"({reductions:.1f}% fewer). Adding verified fixed-command matches gave "
        f"{p['commandScopedComponents']:,} command-scoped components. [Pool results]({report}#canonical-forms)",
        f"- **Student–oracle pairs.** All {s['matched']:,} eligible pairs had matching ordered replays. "
        f"Both engines scored {s['structuralZeros']:,} of {s['correct']:,} correct pairs at zero and all "
        f"{s['incorrect']:,} incorrect pairs above zero. [Paired results]({report}#five-stage-experiment)",
        f"- **Slot typing.** With a {t['timeoutSeconds']}-second limit, typed slots completed "
        f"{t['typedCompleted']} of {t['predicates']} synthetic predicates and untyped slots completed "
        f"{t['untypedCompleted']}. For the {t['bothCompleted']} both completed, the untyped-to-typed median "
        f"time ratio was {t['medianRatios']['medianEngineSeconds']:.2f}× for engine time and "
        f"{t['medianRatios']['medianWallSeconds']:.2f}× end to end. [Timing results]({report}#five-stage-experiment)",
    ])


def check_readme(repo, data):
    text = (repo / "README.md").read_text()
    marker = '<a id="measured-results"></a>'
    check(text.count(marker) == 1, "Expected one measured-results section")
    section = text.split(marker)[1].strip().partition("\n## ")[0]
    check(section.rstrip() == headline_section(data), "README results differ from the measured v3.6 evidence")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True, help="Full checkout of the v3.6 release")
    parser.add_argument("--jar", type=Path, help="Also check the measured JAR or public release download")
    parser.add_argument("--temporal-witnesses", type=Path,
                        help="Also decode and verify every original temporal capture in the separate release ZIP")
    parser.add_argument("--inventory-only", action="store_true",
                        help="Check inventories, release identities and README without replaying the stored ledgers")
    args = parser.parse_args()
    if args.inventory_only and args.temporal_witnesses:
        parser.error("--temporal-witnesses requires the ledger recount")
    repo = args.repo.resolve()
    baseline = repo / "docs/experimental-results/v3.5/native"
    check(sha(PREVIEW / "SHA256SUMS") == PORTABLE_PREVIEW_INVENTORY, "Unexpected portable preview inventory")
    check(sha(baseline / "SHA256SUMS") == V35_NATIVE_INVENTORY, "Unexpected v3.5 native inventory")
    inventory(RELEASE, "SHA256SUMS")
    inventory(PREVIEW, "SHA256SUMS")
    summary = release_summary(repo)
    check(summary == read(RELEASE / "release.json"), "Published summary differs from the run receipts")
    check_readme(repo, summary)
    if args.jar:
        check(sha(args.jar) == summary["producer"]["jarSha256"], "JAR differs from both measured runs")
    if args.inventory_only:
        print("Verified v3.6 inventories, runtime identity and README measurements.")
        return
    subprocess.run([sys.executable, "-B", PREVIEW / "reproduction/preview-evidence.py",
                    "verify", "--bundle", PREVIEW], check=True)
    native = RELEASE / "native"
    native_args = [sys.executable, "-B", native / "verify.py", "--native", native, "--headline",
                   PREVIEW / "headline", "--repo", repo, "--v35", baseline]
    if args.temporal_witnesses:
        native_args.extend(["--temporal-witnesses", args.temporal_witnesses])
    subprocess.run(native_args, check=True)
    subprocess.run([sys.executable, "-B", native / "controls.py", "--repo", repo, "--native", native], check=True)
    subprocess.run([sys.executable, "-B", native / "reproduce/timing.py", "verify", native], check=True)
    print(json.dumps(summary, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
