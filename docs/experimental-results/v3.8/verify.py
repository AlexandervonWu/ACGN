"""Verify CanDis v3.8 on the corrected corpus and recount structural and scoped distances.

Use --json for a machine-readable release summary. During preparation, --study-only
--headline PATH verifies a completed compact study before regression packaging.
"""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PAIRED_RUN = "2aa28e5b-6489-437d-89b9-7b9152d2201a"
PAIRED_MANIFEST = "7475e8166a85f8432706eba037b06b705d51cc934fd4f3ccc8da7ce0432b4cd5"
STUDY_RUN = "9fbe566a-b249-4936-b803-79beb3e079aa"
NATIVE_RUN = "c61159ec-9241-4836-994d-031fab02239d"
JAR_SHA = "c778e589a6a52d4afb44ac472c15ca24a5768542abfab2d557384a010351f0ce"
SOURCE_SHA = "c003a01d5730d1517d712a6c123a7a7f1f0f2ba2ca868814f25837dcab985748"
LIBRARIES_SHA = "f322366cf73dcd8ba1b65fe585c5748ae2007e65b893a75ee830bcf03be0a4a8"
BEFORE = "2157a02f04a5879789bec1bb4623024afb011a33"
PRODUCER = "fa0511cb21a2d136e43d2ee8468a21a1fdbe0e38"
PRODUCER_TREE = "248e6fddcb02b0a27efa1ac3416495d290925146"
CORPUS_TREE = "d6190687c0fae8153d86f8cc398a35adbf7e94c9"
SYNTHETIC_TREE = "2627b069f2e48599dff1d941dfdd771b8027cc37"
CORPUS_SHA = "12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3"
DIRECTIONAL_SHA = "9d6e492bafb0d685e7527c033d6e824b4afd899078f914bbc9993012b30a4a23"
STATUSES = {"under": "UNDERCONSTRAINED", "over": "OVERCONSTRAINED", "both": "BOTH", "correct": "CORRECT"}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read(path):
    return json.loads(path.read_bytes())


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def inventory(root):
    manifest = root / "SHA256SUMS"
    require(manifest.is_file() and not manifest.is_symlink(), "Missing release inventory")
    seen = set()
    for line in manifest.read_text().splitlines():
        digest, name = line.split("  ", 1)
        path = root / name
        require(name not in seen and path.resolve().is_relative_to(root) and not path.is_symlink()
                and sha(path) == digest, "Changed or duplicate release artifact " + name)
        seen.add(name)
    files = set()
    for path in root.rglob("*"):
        require(not path.is_symlink(), "Unexpected link " + str(path))
        if path.is_file() and path != manifest:
            files.add(path.relative_to(root).as_posix())
    require(files == seen, "Release inventory differs " + str(sorted(files ^ seen)))


def check_pins(repo, headline):
    lines = (repo / "scripts/pipelines/v3.8.env").read_text().splitlines()
    entries = [s.split("=", 1) for s in lines if s and not s.startswith("#")]
    pins = dict(entries)
    receipt = read(headline / "run-receipt.json")
    controls = headline / "reproduction"
    first = read(controls / "stage1-manifest.json")
    require(first["runId"] == PAIRED_RUN and sha(controls / "stage1-manifest.json") == PAIRED_MANIFEST
            and [s["name"] for s in first["stages"]] == ["historical-native-controls", "canonical-batch"]
            and sha(HERE / "stage1-planned-commands.txt") == first["commands"]["sha256"],
            "Changed original Stage 1 checkpoint or plan")
    freeze = read(controls / "freeze.json")
    cohort = read(controls / "cohort.json")
    versions = read(controls / "plan.json")["versionPins"]["candidate"]
    expected = dict(producer_commit=PRODUCER, jar_sha256=receipt["experimentJar"]["sha256"],
                    source_sha256=receipt["source"]["sha256"],
                    dependency_manifest_sha256=sha(repo / "lib/dependencies.json"),
                    canonical_pipeline_version=versions["canonicalPipelineVersion"],
                    fast_metric_version=versions["fastRewriteMetricVersion"],
                    certified_metric_version=versions["quotientMetricVersion"],
                    rule_set_version=versions["ruleSetVersion"], comparison_version=versions["comparisonVersion"])
    require(len(entries) == len(pins) and pins == expected, "Measured runtime pin mismatch")
    require(receipt["runId"] == STUDY_RUN and pins["jar_sha256"] == JAR_SHA
            and pins["source_sha256"] == SOURCE_SHA and pins["dependency_manifest_sha256"] == LIBRARIES_SHA
            and receipt["status"] == "complete" and receipt["fullManifestVerified"] is True
            and receipt["git"] == dict(commit=PRODUCER, dirty=False)
            and freeze["commit"] == PRODUCER and freeze["gitTree"] == PRODUCER_TREE
            and freeze["approvedJarSha256"] == pins["jar_sha256"]
            and freeze["datasetTree"] == cohort["tree"] == CORPUS_TREE
            and freeze["syntheticTree"] == SYNTHETIC_TREE, "Wrong production commit, tree or JAR")
    require(cohort == dict(fileCount=66080, byteCount=30141317, sha256=CORPUS_SHA, tree=CORPUS_TREE,
                           commit=PRODUCER, reclassifications=434, correct=18778, incorrect=42820,
                           astIdentical=4482, reclassifiedSha256=sha(repo / "docs/predicate-rules/reclassified.csv"))
            and all(receipt["dataset"][k] == cohort[k] for k in ("fileCount", "byteCount", "sha256")),
            "Wrong corrected corpus")
    libraries = read(repo / "lib/dependencies.json")
    dependencies = read(controls / "dependencies.json")
    require(dependencies == freeze["dependencies"] and len(dependencies) == len(libraries)
            and sorted(dependencies, key=lambda d: d["path"]) == receipt["dependencies"]
            and {d["path"] for d in dependencies} == {"lib/" + name for name in libraries},
            "Different runtime dependency inventory")
    for item in dependencies:
        path = repo / item["path"]
        require(path.stat().st_size == item["sizeBytes"] and sha(path) == item["sha256"] == libraries[path.name]["sha256"],
                "Different dependency " + path.name)
    return pins


def git_moves(repo, expected):
    """Compare additions and deletions by path, avoiding ambiguous rename choices for duplicate blobs."""
    if not (repo / ".git").exists():
        return "no Git metadata"

    def git(*args, optional=False):
        result = subprocess.run(["git", "-C", repo, *args], capture_output=True, check=not optional,
                                env=dict(os.environ, GIT_NO_LAZY_FETCH="1", GIT_OPTIONAL_LOCKS="0"))
        return None if result.returncode else result.stdout

    if git("cat-file", "-e", PRODUCER + "^{commit}", optional=True) is None:
        return "producer absent from local history"
    trees = git("rev-parse", PRODUCER + "^{tree}", PRODUCER + ":classified-data",
                PRODUCER + ":synthetic-data/slot-typing-grid").decode().splitlines()
    require(trees == [PRODUCER_TREE, CORPUS_TREE, SYNTHETIC_TREE], "Unexpected measured Git trees")
    if git("cat-file", "-e", BEFORE + "^{commit}", optional=True) is None:
        return "producer verified, correction base absent from local history"
    raw = git("diff-tree", "-r", "-z", "--no-commit-id", "--no-abbrev", "--no-renames",
              BEFORE, PRODUCER, "--", "classified-data").split(b"\0")
    require(raw.pop() == b"" and len(raw) == 2 * len(expected), "Unexpected number of changed paths")
    observed = {}
    for meta, name in zip(raw[::2], raw[1::2], strict=True):
        path = name.decode()
        old_mode, new_mode, before, after, status = meta.decode().split()
        require(path not in observed and ((status, old_mode, new_mode) in
                {("D", ":100644", "000000"), ("A", ":000000", "100644")}), "Non-move change " + path)
        observed[path] = (status, before if status == "D" else after)
    require(observed == expected, "Git paths or blob identities differ from the correction ledger")
    return "verified"


def direction(row, outcome, side, scope):
    sat = row[side] == "SAT"
    method = {("under", 19): "fan", ("over", 19): "finite-path", ("under", 16): "square"}.get((side, scope), "direct")
    later = row["basis"] == "LATER_SAT"
    if later:
        method = "eventually"
        require(outcome["minTrace"] == 1 and outcome["maxTrace"] == 10 and scope == 3,
                "Wrong temporal frame " + row["old_path"])
    trace_keys = {"time", "length", "loop", "initial"}
    require(trace_keys.intersection(outcome) == (trace_keys if later and sat else set()),
            "Missing or unexpected trace fields " + row["old_path"])
    if later and sat:
        require(all(type(outcome[k]) is int for k in ("time", "length", "loop"))
                and type(outcome["initial"]) is bool and outcome["time"] in (1, 2)
                and 1 <= outcome["length"] <= 10 and 0 <= outcome["loop"] < outcome["length"],
                "Bad later-state counterexample " + row["old_path"])
        # Past operators can distinguish visits to the same loop state.
        # The first differing time can therefore reach the trace length.
        states = re.findall(r"^------State .*$", outcome["model"], re.MULTILINE)
        require(states == [f"------State {i}{' (loop)' if i == outcome['loop'] else ''}-------"
                           for i in range(outcome["length"])], "Trace shape mismatch " + row["old_path"])
    bounds = outcome["bounds"]
    width = int(row["bitwidth"])
    require(width in (0, 2, 4) and type(outcome["bitwidth"]) is int, "Unexpected integer width")
    integers = 2 ** width if width else 0
    sequence = min(scope, integers // 2 - 1) if width else 0
    require(row[side] in ("SAT", "UNSAT") and outcome["sat"] is sat and outcome["direction"] == side
            and outcome["sha256"] == row["sha256"] and outcome["method"] == method
            and outcome["scope"] == scope and outcome["bitwidth"] == width
            and bounds["Int"] == integers and bounds["seq/Int"] == sequence
            and any(k.startswith("this/") for k in bounds)
            and all(type(n) is int and n >= 0 for n in bounds.values()), "Bad directional check " + row["old_path"])
    require(("model" in outcome) == sat and (not sat or outcome["model"].startswith("---Trace---\n------State 0")),
            "Missing or unexpected countermodel " + row["old_path"])
    return sat


def corrections(repo):
    base = repo / "docs/predicate-rules"
    trace = base / "directional-checks.jsonl.gz"
    require(sha(trace) == DIRECTIONAL_SHA, "Changed directional evidence")
    with gzip.open(trace, "rt") as stream:
        receipts = [json.loads(line) for line in stream]
    evidence = {r["old_path"]: r for r in receipts}
    with gzip.open(base / "development.csv.gz", "rt", newline="") as stream:
        development = list(csv.DictReader(stream))
    expected = {r["path"]: r for r in development}
    require(len(evidence) == len(receipts) == 434 and len(expected) == len(development) == 19212,
            "Missing or duplicate correction or development records")
    changes = {}
    # Keep the original development classification separate from the later
    # counterexamples. Some moved sources still have a proof for the original check.
    moved = {}
    bases = Counter()
    new_conditions = Counter()
    labels = Counter()
    scope_counts = Counter()
    witnesses = 0
    corpus = repo / "classified-data"
    with (base / "reclassified.csv").open(newline="") as stream:
        for r in csv.DictReader(stream):
            old, new = r["old_path"], r["new_path"]
            record = evidence.pop(old)
            dev = expected.pop(old)
            scope = int(r["scope"])
            width = int(r["bitwidth"])
            if width != 4:
                basis = "WIDTH_SAT"
            elif scope != 3:
                basis = "WIDER_SAT"
            else:
                basis = "ORIGINAL_SAT" if dev["counterexample_scope"] else "LATER_SAT"
            require(record["new_path"] == new and new not in moved and r["basis"] == basis
                    and record["under"]["bounds"] == record["over"]["bounds"], "Correction mismatch " + old)
            if dev["counterexample_scope"]:
                require(dev["counterexample_scope"] == r["scope"] and dev["basis"] == basis and width == 4,
                        "Original counterexample changed " + old)
            else:
                new_conditions[(dev["basis"], scope, width)] += 1
            under = direction(r, record["under"], "under", scope)
            over = direction(r, record["over"], "over", scope)
            label = {(True, True): "both", (True, False): "under", (False, True): "over"}.get((under, over))
            problem, prior, name = old.split("/")
            require(label and prior == "correct" and new == f"{problem}/{label}/{name}" and name.endswith(".als")
                    and not (corpus / old).exists() and (corpus / new).resolve().is_relative_to(corpus)
                    and not (corpus / new).is_symlink(), "Wrong reassignment " + old)
            data = (corpus / new).read_bytes()
            require(hashlib.sha256(data).hexdigest() == r["sha256"], "Source bytes changed " + new)
            blob = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
            changes["classified-data/" + old] = "D", blob
            changes["classified-data/" + new] = "A", blob
            moved[new] = not dev["counterexample_scope"]
            bases[basis] += 1
            labels[label] += 1
            scope_counts[scope] += 1
            witnesses += under + over
    require(not evidence and len(moved) == 434 and len(expected) == 18778
            and labels == dict(under=157, over=135, both=142) and witnesses == 576
            and scope_counts == {3: 64, 4: 36, 8: 60, 16: 2, 17: 267, 19: 5}
            and bases == dict(ORIGINAL_SAT=2, WIDER_SAT=370, WIDTH_SAT=2, LATER_SAT=60)
            and new_conditions == {("FIXED_COMMAND_RULE", 17, 4): 215, ("COUNT_GUARDED", 17, 4): 26,
                                   ("OPEN_CERTIFICATE", 3, 0): 1, ("FOUR_BIT_CERTIFICATE", 3, 2): 1,
                                   ("RESIDUAL", 3, 4): 54, ("CONTINUATION", 3, 4): 5,
                                   ("OPEN_CERTIFICATE", 3, 4): 1},
            "Wrong directional census")
    summary = dict(moved=len(moved), labels=dict(labels), scopes=dict(scope_counts), countermodels=witnesses,
                   originalScope=bases["ORIGINAL_SAT"], widerScope=bases["WIDER_SAT"],
                   changedWidth=bases["WIDTH_SAT"], laterState=bases["LATER_SAT"], gitMoves=git_moves(repo, changes))
    return set(expected), moved, summary


def equal_keys(row, kind):
    left, right = (row[side + kind + "Key"] for side in ("left", "right"))
    require(all(isinstance(k, str) and re.fullmatch("[0-9a-f]{64}", k) for k in (left, right)),
            "Invalid " + kind + " key")
    return left == right


def recount(pairs, replays, correct, moved, version):
    """Separate the independent structural metric and the comparison in the source command."""
    seen = set()
    groups = defaultdict(Counter)
    for row, native in zip(pairs, replays, strict=True):
        path = row["path"]
        _, folder, _ = path.split("/")
        status = STATUSES[folder]
        is_correct = path in correct
        d = row["distance"]
        require(path not in seen and row["status"] == status and (status == "CORRECT") == is_correct
                and type(d) is int and d >= 0, "Wrong cohort label, duplicate path or invalid distance " + path)
        seen.add(path)
        require((native["path"], native["leftPredicate"], native["rightPredicate"]) == (path, row["left"], row["right"])
                and int(native["fastDistance"]) == int(native["certifiedDistance"]) == d
                and native["nativeOperationStatus"] == "MATCHED"
                and native["nativeOperationReason"] == "CHECKED_NATIVE_ACTIONS_EQUAL", "Native discrepancy " + path)
        joint = bool(row["jointRootRules"])
        require((is_correct or d > 0) and equal_keys(row, "Structural") == (d == 0) and (not joint or d == 0),
                "Inconsistent structural comparison " + path)
        decision, = row["decisions"]
        scoped = decision["comparisonDistance"]
        hit = bool(decision["rules"])
        equivalent = hit or d == 0
        require(decision["comparisonVersion"] == version
                and decision["basis"] == ("FIXED_COMMAND_RULE" if hit else "STRUCTURAL_DISTANCE")
                and decision["native"] == ("UNSAT" if hit else "NOT_RUN")
                and type(scoped) is int and scoped == (0 if hit else d)
                and decision["equivalent"] is equivalent and equal_keys(decision, "Canonical") == equivalent
                and equivalent == (is_correct or moved.get(path, False)),
                "Inconsistent original-command comparison " + path)
        buckets = ["all", "correct" if is_correct else "incorrect", status]
        if path in moved:
            buckets.append("reclassified")
        for bucket in buckets:
            groups[bucket].update(pairs=1, structuralZeros=d == 0, scopedZeros=scoped == 0,
                                  jointRulePairs=joint, commandRuleHits=hit, scopeOnly=hit and d > 0,
                                  structuralDistanceSum=d, scopedDistanceSum=scoped)
    require(correct <= seen and moved.keys() <= seen - correct, "Missing or wrongly classified source")
    for group in groups.values():
        group["meanStructuralDistance"] = group["structuralDistanceSum"] / group["pairs"]
        group["meanScopedDistance"] = group["scopedDistanceSum"] / group["pairs"]
    by_status = {key: dict(groups.pop(key)) for key in STATUSES.values() if key in groups}
    return dict({k: dict(v) for k, v in groups.items()}, byStatus=by_status)


def paired_summary(headline, correct, moved, version, h):
    with (gzip.open(headline / "paired-comparisons.jsonl.gz", "rt") as pairs,
          gzip.open(headline / "paired-native-replays.csv.gz", "rt", newline="") as replays):
        counts = recount(map(json.loads, pairs), csv.DictReader(replays), correct, moved, version)
    total = counts["all"]
    require(total["pairs"] == h["measured"] == 61598 and h["astIdentical"] == 4482
            and counts["correct"]["pairs"] == h["correct"] == counts["correct"]["scopedZeros"] == 18778
            and counts["incorrect"]["pairs"] == h["incorrect"] == 42820
            and counts["incorrect"]["structuralZeros"] == 0 and counts["reclassified"]["pairs"] == 434
            and counts["reclassified"]["scopedZeros"] == counts["incorrect"]["scopedZeros"] == 303
            and {k: v["pairs"] for k, v in counts["byStatus"].items()} == h["statuses"]
            and total["structuralZeros"] == h["structuralZeros"]
            and total["commandRuleHits"] == h["command"]["matchedPaths"] == h["command"]["matchedCommands"]
            and counts["correct"]["scopeOnly"] == h["command"]["additionalCorrectPairs"]
            and total["jointRulePairs"] == h["predicateRules"]["jointWithRules"], "Inconsistent paired totals")
    summary = h["pairedSummary"]
    native = summary["nativeOperationReplay"]
    require(native["attempted"] == native["matched"] == total["pairs"]
            and all(native[k] == 0 for k in ("unchecked", "invalidReplay", "errors", "mismatches"))
            and not summary["discrepancyFindings"]["events"] and not summary["failures"]
            and abs(summary["averageDistance"] - total["meanStructuralDistance"]) <= 1e-6, "Paired discrepancy")
    for arm in ("canonical", "typed-slotted-port-egraph"):
        report = h["armStats"][arm]
        require(report["totalDistance"] == total["structuralDistanceSum"] and all(
            abs(report[metric] - counts[key]["meanStructuralDistance"]) <= 1e-6
            for key, metric in (("all", "averageDistance"), ("correct", "averageCorrectDistance"),
                                ("incorrect", "averageIncorrectDistance"))), "Wrong distance summary " + arm)
    return counts


def verify_temporal_controls(repo, correct):
    controls = HERE / "temporal-controls"
    names = (controls / "paths.txt").read_text().splitlines()
    require(len(names) == len(set(names)) == 17 and set(names) <= set(correct), "Wrong temporal control cohort")
    with (controls / "outcomes.tsv").open(newline="") as stream:
        for name, result in zip(names, csv.DictReader(stream, delimiter="\t"), strict=True):
            require(result == dict(path=name, sha256=sha(repo / "classified-data" / name),
                                   original="UNSAT", temporal="UNSAT", minSteps="1", maxSteps="10"),
                    "Changed temporal control " + name)
    return len(names)


def verify_study(repo, headline):
    pins = check_pins(repo, headline)
    correct, moved, labels = corrections(repo)
    # This checks source and corpus byte inventories, every arm, ranking, pool partition and synthetic grid.
    subprocess.run([sys.executable, "-B", headline / "verify_headline.py", "--repo", repo, "--results", headline],
                   stdout=subprocess.PIPE, check=True)
    h = read(headline / "five-stage-headlines.json")
    paired = paired_summary(headline, correct, moved, pins["comparison_version"], h)
    parity = read(headline / "ranking-score-parity.json")
    pools, nearest = h["correctPools"], h["nearest"]
    require(parity["status"] == "PASS" and parity["positiveScoreMismatches"] == nearest["numericRankingDisagreements"] == 0
            and parity["incorrectModels"] == nearest["submissions"] == h["incorrect"]
            and parity["referenceScores"] == nearest["comparisons"] > 0
            and parity["referencePairs"] == pools["pairs"] > 0 and parity["references"] == pools["references"]
            and parity["pools"] == pools["groups"] == 181
            and pools["groups"] <= pools["commandScopedComponents"] <= pools["normalizedStructuralClasses"]
            <= pools["structuralClasses"] <= pools["references"]
            and pools["poolsWithMissingContext"] == pools["pairsWithMissingContext"] == 0,
            "Incorrect ranking coverage or reference partition")
    pool_stats = {k: v for k, v in pools.items() if isinstance(v, int)}
    independent = read(headline / "independent/ranking.json")
    for k in ("structuralImpliedPairs", "normalizedStructuralImpliedPairs", "fixedCommandImpliedPairs",
              "fixedCommandDirectOnly", "slottedRefZeros", "referenceGainsOverSlotted"):
        pool_stats[k] = independent[k]
    return dict(status="VERIFIED", scope="study", edition="v3.8", runId=h["runId"], pairedRunId=PAIRED_RUN,
                pairedManifestSha256=PAIRED_MANIFEST, commit=PRODUCER,
                jarSha256=pins["jar_sha256"], sourceSha256=pins["source_sha256"], cohortSha256=CORPUS_SHA,
                corrections=labels, temporalControls=verify_temporal_controls(repo, correct),
                astIdentical=h["astIdentical"], paired=paired, correctPools=pool_stats,
                armZeroCounts=h["armZeroCounts"], predicateRules={k: v for k, v in h["predicateRules"].items()
                                                                if isinstance(v, int)},
                capabilityPairs=h["capabilityPairs"], syntheticTrials=h["synthetic"]["trials"],
                nearest=nearest, rankingAstIdenticalExclusions=parity["astIdenticalExclusions"],
                distanceDiscrepancies=0)


def verify_regressions(repo, summary, assets):
    command = [sys.executable, "-B", repo / "scripts/predicate_rules/package_regressions.py",
               "--check", "--repo", repo, "--results", HERE]
    if assets is not None:
        command.extend(["--assets", assets])
    report = json.loads(subprocess.check_output(command, text=True))
    native, scalars = report["native"], report["referenceScalars"]
    require(report["status"] == native["status"] == scalars["status"] == "VERIFIED"
            and native["nativeRunId"] == NATIVE_RUN and native["headlineRunId"] == summary["runId"]
            and native["commit"] == summary["commit"] and native["jarSha256"] == summary["jarSha256"]
            and native["rows"] == native["checked"] == sum(native["modes"].values()) == summary["nearest"]["comparisons"]
            and native["nonconforming"] == 0 and native["jarRehashed"] is (assets is not None)
            and native["verifiedTemporalArchive"] is (assets is not None), "Native regression discrepancy")
    pools = summary["correctPools"]
    require(scalars["pairs"] == pools["pairs"] == scalars["positive"] + scalars["structuralZeros"]
            and scalars["structuralZeros"] == pools["structuralZeros"]
            and scalars["disagreements"] == scalars["zeroDecisionErrors"] == 0,
            "Reference-pair regression discrepancy")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=HERE.parents[2], help="Release checkout")
    parser.add_argument("--assets", type=Path, help="Directory with the measured JAR and temporal witness ZIP")
    parser.add_argument("--study-only", action="store_true", help="Check the study before regression packaging")
    parser.add_argument("--headline", type=Path, help="Compact study directory for --study-only")
    parser.add_argument("--json", action="store_true", help="Emit the verified summary as one JSON object")
    args = parser.parse_args()
    if args.headline and not args.study_only:
        parser.error("--headline requires --study-only")
    if args.assets and args.study_only:
        parser.error("--assets requires a complete release")
    repo = args.repo.resolve()
    if not args.study_only:
        inventory(HERE)
    summary = verify_study(repo, (args.headline or HERE / "headline").resolve())
    if not args.study_only:
        summary["regressions"] = verify_regressions(repo, summary, args.assets)
        reduction = HERE / "comparison-reduction"
        subprocess.run([sys.executable, "-B", reduction / "measure.py", "--check"], check=True,
                       stdout=subprocess.DEVNULL)
        analysis = read(reduction / "summary.json")
        require(analysis["runId"] == summary["runId"]
                and analysis["exhaustive"]["pairs"] == summary["correctPools"]["pairs"]
                and analysis["oracle"]["links"] == analysis["refs"] - analysis["pools"]
                and not analysis["partitions"]["ownDigest"]["variableQueries"],
                "Comparison count or score-reuse mismatch")
        summary["comparisonReduction"] = {k: v for k, v in analysis.items() if k != "byPool"}
        summary["scope"] = "release"
    if args.json:
        print(json.dumps(summary, sort_keys=True, allow_nan=False))
        return
    total = summary["paired"]["all"]
    print(f"Verified v3.8 {summary['scope']} for {summary['commit']} (JAR {summary['jarSha256']}).")
    print(f"Verified {summary['corrections']['moved']} corrections. Git moves {summary['corrections']['gitMoves']}.")
    print(f"{total['pairs']:,} paired native checks, {total['structuralZeros']:,} structural zeros and "
          f"{total['scopedZeros']:,} command-scoped zeros.")
    print(f"Of those command-scoped zeros, {summary['paired']['incorrect']['scopedZeros']:,} "
          "have counterexamples outside the original check. No incorrect pair has structural distance zero.")
    print(f"Mean paired distance {total['meanStructuralDistance']:.6f} structural and "
          f"{total['meanScopedDistance']:.6f} scoped.")
    if args.study_only:
        print("Study only. Release inventory and regression packages were skipped.")
    else:
        print(f"Verified {summary['regressions']['native']['checked']:,} native ranking checks and "
              f"{summary['regressions']['referenceScalars']['pairs']:,} reference-pair checks with zero discrepancies.")
        print(f"Verified {analysis['oracle']['pairs']:,} oracle comparisons and "
              f"{analysis['partitions']['ownDigest']['fallbackScores']:,} constant query–digest groups.")
        print("Verified the measured JAR and temporal ZIP." if args.assets else "External release assets were omitted.")


if __name__ == "__main__":
    main()
