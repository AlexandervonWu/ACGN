"""Reconstruct the complete v3.8 source-bound native replay and its original JSONL commitments."""
import argparse
import csv
import gzip
import hashlib
import json
import subprocess
import sys
import zipfile
from collections import Counter
from contextlib import ExitStack
from pathlib import Path

NATIVE = Path(__file__).resolve().parent
REPO = NATIVE.parents[3]
ASSET = "acgn-v3.8-temporal-witnesses.zip"
JAR_ASSET = "acgn-experiments.jar"
DATASET = "12443944f3545e4dc1fa49d5ad27017541a40a13a713d7a21b32088a72446af3"
TREE = "d6190687c0fae8153d86f8cc398a35adbf7e94c9"
FLAT = "FLAT_ACTIONS"
TEMPORAL = "TEMPORAL_BLOCK_EFFECTS"
TRANSLATED = "sourceBoundTemporalTranslation"
HEADLINE_FILES = {"completion.json": "headlineCompletionSha256",
                  "verification/result.json": "headlineVerificationSha256",
                  "service-events.jsonl": "headlineServiceHistorySha256",
                  "preflight/freeze.json": "headlineFreezeSha256"}
CONTROLS = ("runner/ExhaustiveNativeReplay.java", "runner/plans.py",
            "checks/verify_compact.py", "checks/verify_inputs.py", "checks/registry.py",
            "checks/verify_results.py", "checks/verify_fresh_inputs.py", "checks/native_commitment.py",
            "checks/fault_controls.py", "reachability/flat-evidence.json", "reachability/temporal-evidence.json",
            "reachability/historical-nonmatches.jsonl.gz", "bind_scores.py", "run-id")
COHORT = ("manifest.json", "fresh-ranking-scores.jsonl.gz", "score-binding.json",
          "source-catalog.tsv", "reference-catalog.tsv", "ast-identical-exclusions.json")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def fields(obj, **expected):
    for key, value in expected.items():
        if key not in obj or type(obj[key]) != type(value) or obj[key] != value:
            raise ValueError(f"Unexpected {key}: {obj.get(key)!r}, expected {value!r}")


def sha(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def rows(path):
    with gzip.open(path, "rb") as stream:
        yield from map(json.loads, stream)


def raw_result(source, predicate, target, operator, ordinal, score, count, program, witness=None):
    """Reproduce the measured JSON-java field order so that a changed value fails the shard SHA."""
    row = dict(reason="CHECKED_NATIVE_ACTIONS_EQUAL")
    if witness is not None:
        row["certifiedBlockCount"] = count
    row.update(kind="paid", sourceCertificatesChecked=True, expected=score,
               endpointCorrespondenceChecked=True, fastSequenceSha256=program, fixedChoiceReplaysChecked=True,
               fastDistance=score, right=target, leftPredicate=predicate)
    if witness is None:
        row["fastActionCount"] = count
    row.update(left=source, sequenceKind=FLAT if witness is None else TEMPORAL, rightPredicate=operator)
    if witness is not None:
        row["fastBlockCount"] = count
    row.update(nativeSequencesEqual=True, certifiedDistance=score, checked=True)
    if witness is None:
        row["certifiedActionCount"] = count
    else:
        row.update(temporalWitnessSha256=witness, orderedBlockEffectsEqual=True)
    row.update(ordinal=ordinal, status="MATCHED", certifiedSequenceSha256=program)
    return (json.dumps(row, separators=(",", ":"), ensure_ascii=False) + "\n").encode()


def temporal_arm(score, count, program, witness):
    return dict(sequenceKind=TEMPORAL, fastDistance=score, certifiedDistance=score,
                fastSequenceSha256=program, certifiedSequenceSha256=program, fastBlockCount=count,
                certifiedBlockCount=count, temporalWitnessSha256=witness)


def projection(helper, blob, arm):
    require(digest(blob) == arm["temporalWitnessSha256"], "Temporal capture digest mismatch")
    data = helper.project(gzip.decompress(blob), arm["fastDistance"], arm["fastBlockCount"])
    require(helper.digest(data["program"]) == arm["fastSequenceSha256"], "Temporal program digest mismatch")
    return data


def table(path):
    with path.open(newline="") as stream:
        yield from csv.DictReader(stream, delimiter="\t")


def check_provenance(native, repo, headline, jar=None):
    """Bind the raw producer, portable checks, catalogs, dependencies and measured JAR."""
    receipt = read(headline / "run-receipt.json")
    fields(receipt, status="complete", fullManifestVerified=True)
    fields(receipt["git"], dirty=False)
    fields(receipt["dataset"], sha256=DATASET, fileCount=66080)
    run = (native / "run-id").read_text().strip()
    study = receipt["runId"]
    revision = receipt["git"]["commit"]
    binary = receipt["experimentJar"]["sha256"]
    if jar is not None:
        require(sha(jar) == binary, "Wrong measured JAR")
    with gzip.open(headline / "run-manifest.json.gz", "rb") as stream:
        raw = stream.read()
    fields(receipt, manifestSha256=digest(raw))
    manifest = json.loads(raw)
    fields(manifest, **{k: receipt[k] for k in ("runId", "status", "git", "dataset", "dependencies", "experimentJar")})
    parity = read(headline / "ranking-score-parity.json")
    fields(parity, status="PASS", runId=study, commit=revision, jarSha256=binary, incorrectModels=42820,
           correctModels=18778, pools=181, positiveScoreMismatches=0,
           rankingSha256=sha(headline / "ranking-scores.jsonl.gz"),
           referencesSha256=sha(headline / "inputs/references.jsonl.gz"))
    census = dict(rows=parity["referenceScores"], submissions=parity["incorrectModels"],
                  references=parity["references"], pools=parity["pools"])
    require(census["rows"] > 0 and census["references"] > 0 and parity["referencePairs"] > 0, "Empty cohort")
    final = read(native / "final-results.json")
    enrollment = read(native / "enrollment.json")
    fields(enrollment, **census, referencePairs=parity["referencePairs"], commit=revision,
           nativeRunId=run, headlineRunId=study, jarSha256=binary, headlineManifestSha256=digest(raw),
           rankingSha256=parity["rankingSha256"], controlInventorySha256=sha(native / "controls.json"))
    controls = read(native / "controls.json")["files"]
    for file in CONTROLS:
        require(sha(native / file) == controls[file], "Changed registered driver or calibration " + file)
    for name, key in HEADLINE_FILES.items():
        require(sha(native / "admission" / name) == enrollment[key], "Admission record changed " + name)
    completed = read(native / "admission/completion.json")
    identity = dict(runId=study, commit=revision, jarSha256=binary, manifestSha256=digest(raw))
    fields(completed, **identity, status="COMPLETE", exitCode=0, freezeSha256=enrollment["headlineFreezeSha256"])
    fields(read(native / "admission/verification/result.json"), **identity, status="VERIFIED")
    require(sha(headline / "independent/result.json") == enrollment["headlineVerificationSha256"],
            "Different independent headline verification")
    last = (native / "admission/service-events.jsonl").read_text().splitlines()[-1]
    freeze = read(native / "admission/preflight/freeze.json")
    fields(json.loads(last), stage="COMPLETE", exitCode=0, commit=revision, jarSha256=binary,
           systemdInvocation=freeze["systemdInvocation"])
    fields(freeze, commit=revision, approvedJarSha256=binary, datasetTree=TREE,
           dependencies=enrollment["orderedDependencies"])
    deps = enrollment["orderedDependencies"]
    require(sorted(deps, key=lambda d: d["path"]) == receipt["dependencies"], "Wrong library set")
    for d in deps:
        path = repo / d["path"]
        require(sha(path) == d["sha256"] and path.stat().st_size == d["sizeBytes"], "Changed library " + str(path))
    reg = read(native / "checks/registered.json")
    runner_id = sha(native / "runner-identity.json")
    cohort = native / "cohort"
    fields(reg, uuid=run, sourceRun=study, commit=revision, jar=binary, build=digest(raw),
           producerIdentitySha256=runner_id, cohort=sha(cohort / "manifest.json"),
           freshScoresSha256=sha(cohort / "fresh-ranking-scores.jsonl.gz"),
           scoreBindingSha256=sha(cohort / "score-binding.json"),
           fiveStageCompletionSha256=enrollment["headlineCompletionSha256"],
           rawAugmenterSha256=parity["referenceIndexSha256"])
    for name, value in reg["controls"].items():
        require(controls[name] == value, "Changed native registration " + name)
    meta = read(cohort / "manifest.json")
    fields(meta, **census, measuredRunId=study, measuredCommit=revision, jarSha256=binary,
           combinedInputsSha256=reg["combined"], publishedScoreSha256=reg["freshScoresSha256"],
           astIdenticalExclusions=parity["astIdenticalExclusions"], selectedSourceFiles=61598)
    fields(meta["dataset"], gitTree=TREE, sha256=DATASET, fileCount=66080, bytes=receipt["dataset"]["byteCount"])
    shards = len(meta["shards"])
    require(shards > 0 and sum(r["rows"] for r in meta["shards"]) == census["rows"], "Missing native shards")
    fields(read(cohort / "score-binding.json"), **identity, **census, status="VERIFIED", shards=shards,
           bothArmNumericDisagreements=0, zeroScoreRows=0, combinedInputsSha256=reg["combined"],
           freshScoresSha256=reg["freshScoresSha256"], rawAugmenterSha256=reg["rawAugmenterSha256"],
           headlineScoresSha256=parity["rankingSha256"], referenceInventorySha256=parity["referencesSha256"],
           datasetTree=TREE, datasetSha256=DATASET, checkerSha256=controls["bind_scores.py"])
    runner = read(native / "runner-identity.json")
    fields(runner, candidateRunId=run, orderedDependencies=deps, inputManifestSha256=reg["cohort"],
           rows=census["rows"], submissions=census["submissions"], shards=shards, dataset=meta["dataset"])
    fields(runner["files"], **{"engine/candidate.jar": binary, "engine/build-receipt.json": digest(raw),
           "runner/ExhaustiveNativeReplay.java": controls["runner/ExhaustiveNativeReplay.java"],
           "runner/plans.py": controls["runner/plans.py"], "fresh/score-binding.json": reg["scoreBindingSha256"],
           "fresh/q2-completion.json": reg["fiveStageCompletionSha256"]})
    for d in deps:
        require(runner["files"]["original-inputs/" + d["path"]] == d["sha256"], "Different runtime library")
    fields(read(native / "input-recount.json"), status="VERIFIED", rows=census["rows"], freshScalarDisagreements=0,
           zeroScoreRows=0, checkerSha256=controls["checks/verify_fresh_inputs.py"],
           manifestSha256=reg["cohort"], combinedInputsSha256=reg["combined"])
    fields(read(native / "fault-controls.json"), status="VERIFIED", historicalNonmatchesRejected=386,
           rejectedInjectedCorruptions={"flat": 24, "temporal": 25},
           historicalNonmatchingSha256=controls["reachability/historical-nonmatches.jsonl.gz"])
    fields(read(native / "measured-driver-control.json"), status="VERIFIED", producerIdentitySha256=runner_id,
           measuredJarSha256=binary, nativeRunId=run, checkedCurrentSamples=2, wrongDualArmBindingRejected=1,
           controlRowsSha256=sha(native / "measured-driver-control.jsonl"))
    fields(read(native / "producer-complete.json"), candidateRunId=run, identitySha256=runner_id,
           attemptedRows=census["rows"], targetRows=census["rows"], pendingShards=0, completedShards=shards,
           running=[], completedShardStatusCounts={"MATCHED": census["rows"]})
    summary = native / "independent/summary.json"
    fields(read(summary), status="VERIFIED", complete=True, checkedOrderedNativeWitnesses=census["rows"],
           matchedModes=final["nativeModes"], nonconforming=0, required=shards, shardsChecked=shards,
           checkerSha256=controls["checks/verify_results.py"], inputCheckerSha256=controls["checks/verify_fresh_inputs.py"])
    fields(final, **enrollment, status="VERIFIED", orderedWitnesses=census["rows"], nonconforming=0,
           producerIdentitySha256=runner_id, producerCompletionSha256=sha(native / "producer-complete.json"),
           summarySha256=sha(summary))
    return reg


def check_receipts(native, reg):
    bindings = read(native / "independent/shard-bindings.json")
    specs = read(native / "cohort/manifest.json")["shards"]
    with gzip.open(native / "shard-receipts.jsonl.gz", "rb") as stream:
        for i, (spec, item, line) in enumerate(zip(specs, bindings, stream, strict=True)):
            name = f"shard-{i:04d}"
            raw = json.loads(line).encode()
            require(digest(raw) == item["receiptSha256"], "Changed receipt " + name)
            fields(spec, id=name, path=f"jobs/{name}.tsv")
            fields(item, shard=name, rows=spec["rows"], inputSha256=spec["sha256"])
            size = item["rows"]
            receipt = json.loads(raw)
            fields(receipt, shard=name, identitySha256=reg["producerIdentitySha256"], jarSha256=reg["jar"],
                   candidateRunId=reg["uuid"], engineCommit=reg["commit"], engineBuildReceiptSha256=reg["build"],
                   originalScoreRunId=reg["sourceRun"], executionPlanSha256=item["planSha256"], rows=size,
                   inputSha256=item["inputSha256"], outputSha256=item["resultSha256"], statusCounts={"MATCHED": size})
            require(0 <= receipt["resumedRows"] <= size, "Invalid resumed count " + name)
            fields(receipt["measurement"], shard=name, rows=size, newRows=size - receipt["resumedRows"])
    return bindings


def compact(native):
    root = native / "independent"
    summary = read(root / "summary.json")
    fields(summary, status="VERIFIED", nonconforming=0)
    for i, chunk in enumerate(summary["chunks"]):
        path = root / f"native-ranking-{i:03d}.jsonl.gz"
        fields(chunk, path=path.name, sha256=sha(path), bytes=path.stat().st_size)
        yield from rows(path)


def witnesses(stack, path, descriptor):
    if path is None:
        return None
    fields(descriptor, sha256=sha(path), bytes=path.stat().st_size)
    archive = stack.enter_context(zipfile.ZipFile(path))
    names = archive.namelist()
    require(len(names) == len(set(names)) == descriptor["captures"]
            and sum(x.file_size for x in archive.infolist()) == descriptor["compressedCaptureBytes"],
            "Temporal archive inventory mismatch")
    return archive


def reconstruct(native, headline, bindings, archive):
    """Regenerate the ordered source selector and JSON-java row bytes for every measured pair."""
    source = {r["source"]: r["studentPredicate"] for r in table(native / "cohort/source-catalog.tsv")
              if r["status"] != "CORRECT"}
    refs = {int(r["referenceId"]): r for r in table(native / "cohort/reference-catalog.tsv")}
    with gzip.open(headline / "inputs/references.jsonl.gz") as f:
        for i, (r, item) in enumerate(zip(refs.values(), map(json.loads, f), strict=True)):
            require(item == dict(id=i, name=r["name"], source=r["source"], kind=r["kind"],
                                 group=[r["questionSet"], r["invariantId"]], operator=r["predicate"],
                                 sha=r["sourceSha256"]), "Different headline reference selector")
    scores = {}
    for p, ids, fast, cert in rows(headline / "ranking-scores.jsonl.gz"):
        require(p in source and p not in scores and len(ids) == len(fast) > 0 and fast == cert
                and ids == sorted(set(ids)) and all(type(n) is int and n > 0 for n in fast + cert),
                "Missing, repeated, zero or disagreeing ranking " + p)
        scores[p] = (ids, fast)
    require(source.keys() == scores.keys(), "Different headline and replay assignments")
    captures = rows(native / "temporal-digests.jsonl.gz")
    measured = rows(native / "cohort/fresh-ranking-scores.jsonl.gz")
    modes = Counter()
    shard = ordinal = 0
    h = hashlib.sha256()
    if archive is not None:
        sys.path.insert(0, str(native))
        import occurrences
    for (p, entries), measured_row in zip(compact(native), measured, strict=True):
        ids, fast = scores.pop(p)
        require(measured_row == [p, ids, fast, fast], "Changed fresh scores or order " + p)
        for ref, score, item in zip(ids, fast, entries, strict=True):
            name = bindings[shard]["shard"]
            target = refs[ref]
            rid, mode, count, program = item
            require(ref == rid and mode in ("T", "F"), "Missing reference or unsupported mode")
            witness = None
            if mode == "T":
                key, witness = next(captures)
                require(key == f"{name}/{ordinal}.json.gz", "Wrong temporal witness address " + key)
                if archive is not None:
                    projection(occurrences, archive.read(key), temporal_arm(score, count, program, witness))
                modes[TEMPORAL] += 1
            else:
                modes[FLAT] += 1
            h.update(raw_result(p, source[p], target["source"], target["predicate"], ordinal,
                                score, count, program, witness))
            ordinal += 1
            if ordinal == bindings[shard]["rows"]:
                require(h.hexdigest() == bindings[shard]["resultSha256"], "Changed raw replay " + name)
                shard += 1
                ordinal = 0
                h = hashlib.sha256()
    sentinel = object()
    require(not scores and shard == len(bindings) and ordinal == 0 and next(captures, sentinel) is sentinel,
            "Incomplete or extra native observation")
    return dict(modes)


def verify(native, repo, headline, jar=None, candidate_witnesses=None):
    reg = check_provenance(native, repo, headline, jar)
    result = read(native / "final-results.json")
    bindings = check_receipts(native, reg)
    sub = subprocess.check_output([sys.executable, "-B", native / "checks/verify_compact.py",
                                  native / "independent", repo, native / "cohort/manifest.json",
                                  native / "runner-identity.json"], text=True)
    fields(json.loads(sub), status="VERIFIED", nonconforming=0, rows=result["rows"], checked=result["rows"],
           summarySha256=result["summarySha256"])
    descriptor = read(native / "temporal-witnesses.json")
    fields(descriptor, schema="acgn-native-temporal-witnesses-v1", asset=ASSET, nativeRunId=reg["uuid"],
           captures=result["nativeModes"].get(TEMPORAL, 0), digestsSha256=sha(native / "temporal-digests.jsonl.gz"))
    with ExitStack() as stack:
        archive = witnesses(stack, candidate_witnesses, descriptor)
        modes = reconstruct(native, headline, bindings, archive)
    require(modes == result["nativeModes"] and sum(modes.values()) == result["rows"], "Unaccounted native replays")
    return dict(status="VERIFIED", nativeRunId=reg["uuid"], headlineRunId=reg["sourceRun"],
                commit=reg["commit"], jarSha256=reg["jar"], shards=len(bindings), rows=result["rows"],
                checked=result["orderedWitnesses"], modes=modes, nonconforming=0,
                jarRehashed=jar is not None, verifiedTemporalArchive=candidate_witnesses is not None)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--repo", type=Path, default=REPO)
    cli.add_argument("--headline", type=Path, default=NATIVE.parent / "headline")
    cli.add_argument("--jar", type=Path)
    cli.add_argument("--witnesses", type=Path, help="Release ZIP with every original temporal capture")
    args = cli.parse_args()
    print(json.dumps(verify(NATIVE, args.repo.resolve(), args.headline.resolve(), args.jar, args.witnesses), sort_keys=True))
