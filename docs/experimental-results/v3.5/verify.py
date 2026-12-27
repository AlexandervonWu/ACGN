"""Verify the joint five-stage and native ranking study in this distribution."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


REPORT_NAME = "augmenter-run.md"
HEADLINE_INVENTORY = "HEADLINE-SHA256SUMS"
# Original measured headline inventory SHA-256 8b6648ab576f948f1889ab5144e7e586f9499df16724673d6731028ed9498577
PORTABLE_HEADLINE_INVENTORY_SHA256 = "d82733f3d9361c7bdc541c74d4cd4e260b0a49434a488ea871283d2630cf9e26"
COMPACT_LINKS = (
    (b"[counts by invariant](default_correct_pool_counts.json)", b"[counts by invariant](correct-pools.csv)"),
    (b"[all pair decisions](default_correct_pool_equivalences.jsonl)", b"[all pair decisions](correct-pool-pairs.jsonl.gz)"),
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read(path):
    return json.loads(path.read_bytes())


def digest(path):
    hasher = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            hasher.update(chunk)
    return hasher.hexdigest()


def verify_inventory(root):
    manifest = root / "SHA256SUMS"
    seen = set()
    for line in manifest.read_text().splitlines():
        checksum, name = line.split("  ", 1)
        path = (root / name).resolve()
        require(root in path.parents and path not in seen and path.is_file(), f"Invalid inventory entry {name}")
        require(digest(path) == checksum, f"Checksum mismatch for {name}")
        seen.add(path)
    actual = {p for p in root.rglob("*") if p.is_file() and p != manifest}
    require(seen == actual, "Release inventory and distributed files differ")


def publication_report(raw):
    for original, published in COMPACT_LINKS:
        require(raw.count(original) == 1, "Expected exactly one measured link " + original.decode())
        raw = raw.replace(original, published)
    return raw


def publication_headline_inventory(original, raw, published):
    require(hashlib.sha256(original).hexdigest() == PORTABLE_HEADLINE_INVENTORY_SHA256,
            "Unexpected portable five-stage compact inventory")
    def line(content):
        return f"{hashlib.sha256(content).hexdigest()}  {REPORT_NAME}\n".encode()
    require(original.count(line(raw)) == 1, "Raw augmenter report differs from the sealed compact")
    return original.replace(line(raw), line(published))


def verify_headline_delivery(root):
    head = root / "headline"
    archived = root / "inputs/measured-headline"
    raw = (archived / (REPORT_NAME + ".raw")).read_bytes()
    original = (archived / HEADLINE_INVENTORY).read_bytes()
    published = publication_report(raw)
    require((head / REPORT_NAME).read_bytes() == published, "Displayed augmenter report differs beyond the two links")
    expected = publication_headline_inventory(original, raw, published)
    require((head / HEADLINE_INVENTORY).read_bytes() == expected, "Published five-stage inventory differs")
    names = set()
    for entry in expected.decode().splitlines():
        checksum, name = entry.split("  ", 1)
        require(digest(head / name) == checksum, "Five-stage delivery changed " + name)
        names.add(name)
    actual = {p.relative_to(head).as_posix() for p in head.rglob("*") if p.is_file()
              and p != head / HEADLINE_INVENTORY}
    require(actual == names, "Delivered five-stage files differ from the measured inventory")


def combined(root):
    verify_headline_delivery(root)
    receipt = read(root / "headline/run-receipt.json")
    five = read(root / "headline/five-stage-headlines.json")
    native = read(root / "native/summary.json")
    score = native["freshScoreAuthority"]
    compare = read(root / "native/compare-v34/summary.json")
    recount = read(root / "native/compare-v34/portable-recount.json")
    source = receipt["git"]["commit"]
    jar = receipt["experimentJar"]["sha256"]
    ci = read(root / "ci/summary.json")
    require(source in ci, "Missing measured-source CI")
    for commit, record in ci.items():
        path = root / "ci" / (commit + ".json")
        run = read(path)
        require(run["headSha"] == record["commit"] == commit and run["status"] == "completed" and
                run["conclusion"] == record["conclusion"] == "success" and
                record["jobs"] == {job["name"]: job["conclusion"] for job in run["jobs"]} and
                digest(path) == record["receiptSha256"], "Unbound CI result")
    dataset = receipt["dataset"]
    origin = read(root / "inputs/corpus-provenance.json")
    require((origin["studyCommit"], origin["datasetSha256"], origin["files"], origin["datasetBytes"]) ==
            (source, dataset["sha256"], dataset["fileCount"], dataset["byteCount"]),
            "Classified data provenance and measured inputs differ")
    require(sum(origin["filesByCategory"].values()) == origin["files"] and
            origin["exercises"] == len(origin["categoryTrees"]) and
            origin["matchingSubtrees"] == sum(map(len, origin["categoryTrees"].values())),
            "Inconsistent classified data counts")
    focused = root / "focused"
    regression = read(focused / "summary.json")
    build = read(focused / "build.json")
    require(build["commit"] == regression["source"] == source and
            build["jarSha256"] == regression["jarSha256"] == jar and
            build["naturalTree"] == origin["studyTree"], "Different focused regression candidate")
    before_after = {**read(focused / "original-wider-comparison.json"), **read(focused / "neighborhood-comparison.json")}
    require(regression["beforeAndAfter"] == before_after, "Focused comparison reports differ")
    width_audit = read(root / "binder-ranking/verification.json")
    counts = width_audit["counts"]
    require(width_audit["status"] == "VERIFIED" and
            width_audit["currentPublishedScoresSha256"] == digest(root / "headline/ranking-scores.jsonl.gz") and
            counts["comparisons"] == native["rows"] == counts["directMeasured"] + counts["excludedBySourceOnly"] and
            (counts["directMeasured"], counts["candidateComparisons"], counts["v45ToV46ChangedPairs"]) == (6871, 0, 0),
            "Wide-binder ranking effect does not match its independent audit")
    graph = read(focused / "graph-neighborhood.json")["totals"]
    require(before_after["original"]["after"] == {"MATCHED": 3876} and
            before_after["wider"]["after"] == {"MATCHED": 384} and
            before_after["graph-neighborhood"]["after"] == {"MATCHED": 592, "UNCHECKABLE": 128} and
            (graph["rows"], graph["matched"], graph["unequal"]) == (720, 592, 60),
            "Review the focused results against the reported populations")
    require(receipt["status"] == "complete" and receipt["git"]["dirty"] is False, "Incomplete producer run")
    require(five["edition"] == "v3.5" and five["publicationStatus"] == "FIVE_STAGE_VERIFIED", "Missing five-stage signoff")
    require(five["source"]["commit"] == native["measuredCommit"] == score["commit"] == source, "Different source revisions")
    require(native["measuredJarSha256"] == score["jarSha256"] == jar, "Different experiment JARs")
    require(score["runId"] == five["runId"] == receipt["runId"], "Native scores came from another run")
    require(native["complete"] and native["rows"] == five["nearest"]["comparisons"] == compare["rows"], "Different ranking cohorts")
    require(compare["freshSummarySha256"] == digest(root / "native/summary.json") and
            compare["currentJarSha256"] == jar, "Different native census in the historical comparison")
    require(recount["status"] == "VERIFIED" and recount["counts"] == compare["counts"] and
            recount["rows"] == compare["rows"] and recount["currentNativeRunId"] == native["candidateRunId"] and
            recount["comparisonSummarySha256"] == digest(root / "native/compare-v34/summary.json") and
            recount["differencesSha256"] == compare["differencesSha256"] == digest(root / "native/compare-v34/differences.jsonl"),
            "Historical comparison differs from the portable recount")
    signed_path = root / "inputs/signed-ranking-census-binding.json"
    binding = read(signed_path)
    change_recount = read(root / "native/compare-v34/changed-ranking-recount.json")
    require(change_recount["status"] == "VERIFIED" and
            change_recount["changedRows"] == change_recount["historicalNativeCommitments"] ==
            change_recount["freshNativeCommitments"] == change_recount["priorDiagnostics"] ==
            five["previousEdition"]["ranking"]["changedScores"] and
            change_recount["signedCensusBindingSha256"] == digest(signed_path) and
            binding["freshCensusSha256"] == change_recount["v35NativeSummarySha256"] == compare["freshSummarySha256"] and
            binding["priorCensusSha256"] == change_recount["v34NativeSummarySha256"] == compare["priorSummarySha256"] and
            binding["freshChangedLeafSetSha256"] == digest(root / "native/score-changes.tsv") and
            binding["pairFileSha256"] == digest(root / "ranking-changes/pairs.tsv"),
            "Changed rankings and ordered replay censuses are bound to different evidence")
    for label, name in (("v34", "v34"), ("prior", "prior-v45"), ("current", "v35")):
        require(binding["captureSha256"][label] == digest(root / f"ranking-changes/traces/{name}.jsonl.gz"),
                "Changed ranking diagnostic differs from the signed census binding for " + name)
    paper = dict(five)
    paper.update(schema="acgn-v3.5-publication-v1", freshNativeRanking={
        k: native[k] for k in ("candidateRunId", "measuredCommit", "measuredJarSha256", "rows",
                               "status", "nonconforming", "checkedOrderedNativeWitnesses", "matchedModes")
    }, acrossNativeReleases=compare, experimentJar=receipt["experimentJar"]["sha256"])
    return paper


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True, help="CanDis checkout containing the measured source, libraries and inputs")
    parser.add_argument("--v34", type=Path, help="Full v3.4 results directory for independent cross-release recounts")
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    repo = args.repo.resolve()
    verify_inventory(root)
    require(read(root / "headlines.json") == combined(root), "Integrated headlines differ from the two original reports")
    subprocess.run([sys.executable, "-B", root / "headline/verify_headline.py", "--repo", repo], check=True)
    native = root / "native"
    changes = root / "ranking-changes"
    subprocess.run([sys.executable, "-B", changes / "verify.py", "--package", changes, "--dataset", repo / "classified-data",
                    "--headline", root / "headline", "--native-score-changes", native / "score-changes.tsv"], check=True)
    checked = subprocess.run([sys.executable, "-B", native / "reproduce/checks/verify_compact.py",
                              native, repo, native / "cohort-manifest.json", native / "runner-identity.json"],
                             capture_output=True, text=True)
    require(checked.returncode in (0, 2) and checked.stdout and
            json.loads(checked.stdout) == read(native / "portable-verification.json"),
            "Native ledger verification differs from the published result: " + checked.stderr)
    if args.v34:
        previous = args.v34.resolve()
        comparison = native / "compare-v34"
        jobs = (("verify.py", "portable-recount.json", []),
                ("verify_changed_rankings.py", "changed-ranking-recount.json",
                 ["--ranking-changes", changes, "--binding", root / "inputs/signed-ranking-census-binding.json"]))
        for script, receipt, extra in jobs:
            cmd = [sys.executable, "-B", comparison / script, "--v34", previous, *extra]
            again = subprocess.run(cmd, capture_output=True, text=True, check=True)
            require(json.loads(again.stdout) == read(comparison / receipt), "Cross-release recount differs for " + script)
        binder = root / "binder-ranking"
        with TemporaryDirectory() as temporary:
            output = Path(temporary) / "recount"
            subprocess.run([sys.executable, "-B", binder / "report.py", "verify", binder, native,
                            previous / "ranking-scores.jsonl.gz", root / "headline/ranking-scores.jsonl.gz",
                            output, "--dataset", repo / "classified-data"], check=True, stdout=subprocess.DEVNULL)
            for name in ("verification.json", "differences.tsv", "source-excluded-coverage.tsv", "width-distribution.tsv"):
                require(digest(output / name) == digest(binder / name), "Different wide-binder audit result for " + name)
    print("Verified the archive inventory, the five-stage results, the native replay census and the changed rankings.")


if __name__ == "__main__":
    main()
