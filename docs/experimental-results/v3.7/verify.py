"""Verify the v3.7 release bundle from the complete scalar and native ledgers."""
import argparse
import csv
import gzip
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import tarfile
from contextlib import contextmanager
from pathlib import Path


import verify_arms
import projected_scores


BUNDLE = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(path, opener=open):
    digest = hashlib.sha256()
    with opener(path, "rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def run(script, *args):
    subprocess.run([sys.executable, "-B", script, *args], check=True)


def verify_inventory():
    manifest = BUNDLE / "SHA256SUMS"
    actual = {path.relative_to(BUNDLE).as_posix() for path in BUNDLE.rglob("*")
              if path.is_file() and path != manifest}
    seen = set()
    for line in manifest.read_text().splitlines():
        digest, name = line.split("  ", 1)
        require(name in actual and name not in seen, f"Unexpected checksum entry {name}")
        require(sha(BUNDLE / name) == digest, f"Checksum mismatch for {name}")
        seen.add(name)
    require(seen == actual, f"Missing checksum entries {sorted(actual - seen)}")


@contextmanager
def source_overlay(repo, compact, expected):
    receipt=read(compact / "run-receipt.json")
    require(receipt["git"]["commit"]==expected and re.fullmatch(r"[a-f0-9]{40}",expected), "Unexpected headline source commit")
    # The historical verifier recalculates the complete Java source digest and reads its original Slotted register.
    # The immutable corpus and runtime JARs can be shared since the verifier hashes them against this run.
    with tempfile.TemporaryDirectory() as tmp:
        overlay=Path(tmp)
        for name in ("classified-data","lib"):
            (overlay/name).symlink_to(repo/name, target_is_directory=True)
        archive=overlay/"historical.tar"
        with archive.open("wb") as dest:
            subprocess.run(["git","-C",repo,"archive","--format=tar",expected,"--","src",
                            "scripts/testdata/natural-slotted-zero-paths.txt","synthetic-data/slot-typing-grid"],
                           check=True,stdout=dest)
        with tarfile.open(archive) as tar:
            tar.extractall(overlay,filter="data")
        yield overlay


def verify_pinned_headline(repo,compact,expected):
    with source_overlay(repo,compact,expected) as overlay:
        if expected!=verify_arms.INTERMEDIATE:
            run(compact / "verify_headline.py","--repo",overlay,"--results",compact)
            return
        receipt=read(compact/"run-receipt.json")
        partial=read(compact/"partial-receipt.json")
        stopped=read(compact/"stopped.json");gate=read(compact/"historical-coverage.json")
        require(receipt["status"]=="STOPPED" and not receipt["fullManifestVerified"] and
                partial["status"]=="STOPPED_PARTIAL_CONTROL" and partial["commit"]==expected and
                partial["jarSha256"]==verify_arms.INTERMEDIATE_JAR==stopped["jarSha256"] and partial["runId"]==receipt["runId"]
                and partial["manifestSha256"]==receipt["manifestSha256"]==sha(compact/"run-manifest.json.gz",gzip.open)
                and stopped["status"]=="STOPPED" and stopped["exitCode"]==1 and
                sha(compact/"stopped.json")==partial["stoppedReceiptSha256"] and
                sha(compact/"freeze.json")==stopped["freezeSha256"] and
                partial["historicalCoverageSha256"]==sha(compact/"historical-coverage.json") and
                read(compact/"stopped-stage.json")["stage"]=="historical-coverage" and gate["status"]=="FAIL" and
                not gate["connectedSatControls"] and {k:len(v["lost"]) for k,v in gate["metrics"].items() if v["lost"]}==
                {"poolStructural":10,"poolStructuralComponents":10,"poolFixedComponents":10} and
                (partial["naturalStudentRows"],partial["naturalReferencePairs"],partial["rankingRows"],partial["syntheticRows"],
                 partial["nativeRankingCensusRows"])==(61598,132032,1894168,0,0),"Wrong intermediate extent or failed gate")
        for folder,ext,field in (("src",".java","source"),("classified-data",".als","dataset")):
            paths=sorted(p for p in (overlay/folder).rglob("*"+ext) if p.is_file())
            h=hashlib.sha256();size=0
            for p in paths:
                data=p.read_bytes();h.update(p.relative_to(overlay/folder).as_posix().encode()+b"\x00"+data+b"\xff");size+=len(data)
            require((h.hexdigest(),size,len(paths))==tuple(receipt[field][k] for k in ("sha256","byteCount","fileCount")),
                    "Intermediate source or corpus changed")
        for f in receipt["dependencies"]:require(sha(overlay/f["path"])==f["sha256"],"Intermediate dependency differs")
        print("Verified the STOPPED historical retention verdict, completed-stage extent, and pinned source for "+expected)


def verify_rewrite_inventory(repo):
    register = repo / "docs/section3-repair-audit/rewrite-rule-traceability.tsv"
    with register.open(newline="") as stream:
        rows = list(csv.DictReader(stream, delimiter="\t"))
    expected = {row["rule_id"] for row in rows}
    pattern = re.compile(r"\bR0-[A-Z]+-[0-9]{3}\b")
    observed = set()
    for name in ("canonicalization-rewrites.md", "formula-rewrite-inventory.md",
                 "relational-rewrite-inventory.md"):
        observed.update(pattern.findall((BUNDLE / name).read_text()))
    require(len(expected) == len(rows) == 69 and observed == expected,
            f"Rewrite inventory differs from the measured register: {sorted(observed ^ expected)}")
    new_families = {f"R0-REL-{i:03d}" for i in range(35, 39)}
    anchors = {ref for row in rows if row["rule_id"] in new_families
               for ref in row["lean_refs"].split(";")}
    require(len(anchors) == 66, "Different proof inventory for the new relational families")


def verify_scalar_comparison(comparison, baseline, target=None):
    with tempfile.TemporaryDirectory() as scratch:
        rebuilt = Path(scratch) / "comparison"
        run(BUNDLE / "comparison-v3.6/compare.py", baseline,
            target or BUNDLE / "headline", rebuilt)
        require({f.name for f in comparison.iterdir() if f.name not in ("compare.py", "same-scores.json")} ==
                {f.name for f in rebuilt.iterdir()}, "Scalar comparison inventory differs")
        for file in sorted(rebuilt.iterdir()):
            opener = gzip.open if file.suffix == ".gz" else open
            require(sha(file, opener) == sha(comparison / file.name, opener),
                    f"Different recomputed comparison in {file.name}")


def verify_intermediate_control():
    control=BUNDLE/"intermediate-control"; intermediate=BUNDLE/"intermediate-headline"
    receipt=read(control/"receipt.json"); note=read(control/"canceled-native.json")
    observed=read(intermediate/"run-receipt.json"); prepatch=read(BUNDLE/"prepatch-headline/run-receipt.json")
    inputs=BUNDLE/"all-arm-review/inputs"
    require((note["commit"],note["jarSha256"],note["headlineRunId"])==
            (verify_arms.INTERMEDIATE,verify_arms.INTERMEDIATE_JAR,observed["runId"]) and
            note["nativeRunId"]!=read(BUNDLE/"native/final-results.json")["nativeRunId"] and
            note["nativeRows"]==0 and note["registeredNativeCohort"] is False and
            read(control/"canceled-preparation.json")["nativeRunId"]==note["nativeRunId"] and
            sha(control/"canceled-preparation.json")==note["preparationSha256"] and
            sha(control/"canceled-controls.json")==note["nativeRegistrationSha256"] and
            sha(control/"canceled-native.json")==receipt["canceledRegistrationSha256"] and
            note["status"]==receipt["nativeStatus"]=="CANCELED_BEFORE_NATIVE_ADMISSION",
            "Superseded native registration differs")
    require(receipt["status"]=="VERIFIED_COMPLETED_STAGES_OF_STOPPED_RUN" and receipt["nativeRows"]==0 and
            receipt["headlineRunId"]==observed["runId"] and receipt["prepatchRunId"]==prepatch["runId"] and
            receipt["intermediateManifestSha256"]==observed["manifestSha256"] and
            receipt["intermediateArmReviewSha256"]==sha(control/"arm-review/summary.json") and
            all(sha(intermediate/Path(p).relative_to("partial-headline") if p.startswith("partial-headline/") else control/p)==h for p,h in receipt["files"].items()), "Intermediate natural receipt differs")
    verify_scalar_comparison(control/"v36",BUNDLE.parent/"v3.6-preview/headline",intermediate)
    verify_scalar_comparison(control/"prepatch",BUNDLE/"prepatch-headline",intermediate)
    def changes(p,before,after):
        with gzip.open(p,"rt") as stream:
            return {tuple(r[:6]) for r in map(json.loads,stream) if r[6:]==[before,after]}
    old=control/"prepatch/reference-zero-changes.jsonl.gz"
    new=BUNDLE/"comparison-intermediate/reference-zero-changes.jsonl.gz"
    required=changes(old,True,False); gains=changes(new,False,True)
    check=control/"required-reference-matches.json"; restored=read(control/"reference-restoration.json")
    require(len(required)==12 and required<=gains and sorted(map(list,required))==read(check) and
            restored==dict(required=12,restored=12,missing=[],inputSha256=sha(check),comparisonSha256=sha(new)),
            "Source-identified valid lost reference matches were not all recovered")


def verify_native(repo, v36_witnesses, v37_witnesses):
    native = BUNDLE / "native"
    headline = read(BUNDLE / "headline/run-receipt.json")
    completion = read(native / "final-results.json")
    summary = read(native / "independent/summary.json")
    delta = read(native / "comparison-v3.6/summary.json")
    require(completion["status"] == "VERIFIED" and completion["commit"] == headline["git"]["commit"]
            and completion["jarSha256"] == headline["experimentJar"]["sha256"]
            and completion["headlineRunId"] == headline["runId"]
            and completion["nativeRunId"] == summary["candidateRunId"] == delta["v37RunId"],
            "Five-stage and native run identities differ")
    require(completion["summarySha256"] == sha(native / "independent/summary.json")
            and completion["comparisonSha256"] == sha(native / "comparison-v3.6/summary.json")
            and delta["candidateRecountSha256"] == completion["summarySha256"]
            and delta["exceptionsSha256"] == sha(native / "comparison-v3.6/exceptions.jsonl.gz"),
            "Native receipts disagree")
    asset=read(native / "temporal-witnesses.json")
    require(asset["schema"]=="acgn-native-temporal-witnesses-v1" and asset["nativeRunId"]==completion["nativeRunId"]
            and asset["captures"]==summary["matchedModes"]["TEMPORAL_BLOCK_EFFECTS"] and
            re.fullmatch(r"[a-f0-9]{64}",asset["sha256"]) and asset["bytes"]>=asset["compressedCaptureBytes"]>0,
            "Unbound corrected temporal archive")
    prior = read(BUNDLE.parent / "v3.6/native/verification.json")
    prior_modes = {"FLAT_ACTIONS": prior["withinRun"]["flat"],
                   "TEMPORAL_BLOCK_EFFECTS": prior["withinRun"]["temporal"]}
    require(delta["status"] == "VERIFIED" and delta["v36RunId"] == prior["nativeRunId"]
            and delta["v36Modes"] == prior_modes
            and delta["v37Modes"] == completion["nativeModes"] == summary["matchedModes"]
            and sum(delta["categories"].values()) == delta["rows"] == completion["rows"] == 1_894_168,
            "Native comparison extent or mode counts differ")
    run(native / "checks/verify_compact.py", native / "independent", repo,
        native / "cohort/manifest.json", native / "runner-identity.json")
    controls = read(native / "measured-driver-control.json")
    require(read(native / "fault-controls.json")["status"] == controls["status"] == "VERIFIED"
            and controls["wrongDualArmBindingRejected"] == 1
            and controls["producerIdentitySha256"] == completion["producerIdentitySha256"], "Native test controls")
    require(sha(native / "producer-complete.json") == completion["producerCompletionSha256"]
            and read(native / "producer-complete.json")["attemptedRows"] == completion["rows"], "Native producer completion")
    options = ("--v36-witnesses", v36_witnesses, "--v37-witnesses", v37_witnesses) if v36_witnesses else ()
    run(native / "verify_comparison.py", *options)
    ranking = read(BUNDLE / "comparison-v3.6/results.json")["ranking"]
    require(delta["scoreChanges"] == {"fastDistance": ranking["changedScores"],
                                      "certifiedDistance": ranking["changedScores"]},
            "Native score changes differ from the full scalar ranking")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=BUNDLE.parents[2])
    parser.add_argument("--v36-witnesses", type=Path, help="v3.6 temporal capture directory or release zip")
    parser.add_argument("--v37-witnesses", type=Path, help="corrected v3.7 temporal capture directory or zip")
    parser.add_argument("--projected-witnesses",type=Path,help="4c472e5b partial native temporal captures directory or zip")
    parser.add_argument("--replay-official-witnesses",type=Path,help="26fc stopped official temporal captures")
    parser.add_argument("--replay-diagnostic-witnesses",type=Path,help="26fc standalone diagnostic temporal captures")
    parser.add_argument("--historical-headline",type=Path,help="check one archived historical compact with its exact Git source")
    args = parser.parse_args()
    if bool(args.replay_official_witnesses)!=bool(args.replay_diagnostic_witnesses):
        parser.error("Supply both 26fc witness origins for its complete native comparison.")
    if (args.v36_witnesses or args.projected_witnesses or args.replay_official_witnesses) and not args.v37_witnesses:
        parser.error("Supply the final witness archive along with external historical captures.")
    repo = args.repo.resolve()
    if args.historical_headline:
        compact=args.historical_headline.resolve()
        commit=read(compact/"run-receipt.json")["git"]["commit"]
        require(commit in (verify_arms.V36,verify_arms.PREPATCH,verify_arms.INTERMEDIATE,verify_arms.PROJECTED,verify_arms.REPLAY),"Unrecognized historical producer")
        verify_pinned_headline(repo,compact,commit)
        return
    verify_inventory()
    verify_rewrite_inventory(repo)
    verify_pinned_headline(repo,BUNDLE/"headline",read(BUNDLE/"headline/run-receipt.json")["git"]["commit"])
    verify_pinned_headline(repo,BUNDLE/"prepatch-headline",verify_arms.PREPATCH)
    verify_pinned_headline(repo,BUNDLE/"intermediate-headline",verify_arms.INTERMEDIATE)
    verify_pinned_headline(repo,BUNDLE/"projected-headline",verify_arms.PROJECTED)
    verify_pinned_headline(repo,BUNDLE/"replay-headline",verify_arms.REPLAY)
    history = BUNDLE/"replay-history"
    require((history/"same-scores.json").is_file(), "Missing comparison before the ordered repair")
    projected_scores.compare(BUNDLE/"projected-headline", BUNDLE/"replay-headline", history/"all-arm-summary.json",
                             history/"same-scores.json")
    with tempfile.TemporaryDirectory() as scratch:
        rebuilt = Path(scratch)/"projected-to-replay"
        run(BUNDLE/"comparison-v3.6/compare.py", BUNDLE/"projected-headline", BUNDLE/"replay-headline", rebuilt)
        require(read(rebuilt/"results.json") == read(history/"results.json"), "Changed historical natural comparison")
    verify_scalar_comparison(BUNDLE/"comparison-replay", BUNDLE/"replay-headline")
    require((BUNDLE/"comparison-replay/same-scores.json").is_file(), "Missing prior replay comparison")
    projected_scores.compare(BUNDLE/"replay-headline", BUNDLE/"headline", BUNDLE/"all-arm-review/summary.json",
                             BUNDLE/"comparison-replay/same-scores.json")
    verify_scalar_comparison(BUNDLE / "comparison-projected",BUNDLE/"projected-headline")
    require((BUNDLE/"comparison-projected/same-scores.json").is_file(),"Missing same-score gate")
    projected_scores.compare(BUNDLE/"projected-headline",BUNDLE/"headline",BUNDLE/"all-arm-review/summary.json", BUNDLE/"comparison-projected/same-scores.json")
    verify_scalar_comparison(BUNDLE / "comparison-v3.6", BUNDLE.parent / "v3.6-preview/headline")
    verify_scalar_comparison(BUNDLE / "comparison-prepatch", BUNDLE / "prepatch-headline")
    verify_scalar_comparison(BUNDLE / "comparison-intermediate", BUNDLE / "intermediate-headline")
    verify_intermediate_control()
    verify_arms.verify(BUNDLE, repo)
    verify_native(repo, args.v36_witnesses, args.v37_witnesses)
    sys.path.insert(0,str(BUNDLE/"native"))
    import historical_captures
    import verify_projected
    import verify_replay_census
    packaged = historical_captures.verify(BUNDLE)
    final_witnesses = args.v37_witnesses
    if final_witnesses and final_witnesses.is_file():
        require(sha(final_witnesses) == read(BUNDLE/"native/temporal-witnesses.json")["sha256"],
                "Wrong final temporal archive")
    verify_projected.verify(BUNDLE, args.projected_witnesses or packaged["projected"], final_witnesses)
    source_roots = None
    if final_witnesses:
        source_roots = {verify_replay_census.SEED: args.replay_official_witnesses or packaged[verify_replay_census.SEED],
                        verify_replay_census.DIAG: args.replay_diagnostic_witnesses or packaged[verify_replay_census.DIAG],
                        "final": final_witnesses}
    verify_replay_census.verify_bundle(BUNDLE, source_roots)
    run(BUNDLE/"verification/native-replay-controls/verify.py","compact",BUNDLE)
    run(BUNDLE/"verification/target-block-controls/verify.py","--compact",BUNDLE)
    run(BUNDLE/"native/replay_diagnostic.py","verify",BUNDLE)
    run(BUNDLE/"verification/ordered-repair-preflight/verify.py", "verify", BUNDLE)
    print("Verified the v3.7 release inventory, five-stage corpus, all five historical scalar comparisons, twelve source-identified recoveries, complete arm and synthetic deltas, and native census.")


if __name__ == "__main__":
    main()
