"""Import or verify the v3.8 native ranking and within-pool regression evidence."""
import argparse
import gzip
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
RESULTS = REPO / "docs/experimental-results/v3.8"
sys.path.insert(0, str(RESULTS / "native"))
import verify as audit
from verify import digest, fields, read, require, sha

POOL_FILES = ("PoolScalars.java", "control.json", "identity.json", "reference-catalog.tsv", "scores.tsv.gz",
              "shard-receipts.json", "summary.json", "verify.py", "audit.py", "launch.sh")


def copy(source, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, target)


def member(archive, name, blob):
    info = zipfile.ZipInfo(name, date_time=(2000, 1, 1, 0, 0, 0))
    info.create_system = 3
    info.external_attr = 0o100644 << 16
    archive.writestr(info, blob)


def stage_native(run, stage):
    native = run / "native"
    host = read(native / "host.json")
    final = read(native / "final-results.json")
    sealed = read(run / "sealed.json")
    event = json.loads((run / "launch-events.jsonl").read_text().splitlines()[-1])
    fields(event, stage="verified_current_native_census", finalSha256=sha(native / "final-results.json"))
    fields(final, status="VERIFIED", nativeRunId=sealed["nativeRunId"], jarSha256=sealed["jarSha256"],
           commit=sealed["commit"], nonconforming=0, rows=event["rows"], referencePairs=event["referencePairs"])
    for name, value in sealed["files"].items():
        require(sha(run / name) == value, "Sealed control file changed " + name)
    for name, value in read(native / "controls.json")["files"].items():
        require(sha(native / name) == value, "Native control file changed " + name)
    require(sha(run / "acgn-experiments.jar") == sha(native / "run/engine/candidate.jar")
            == final["jarSha256"], "Wrong measured JAR")
    for name in (*audit.CONTROLS, "controls.json", "checks/registered.json", "final-results.json",
                 "enrollment.json", "fault-controls.json"):
        copy(native / name, stage / name)
    for name in audit.COHORT:
        copy(native / "cohort" / name, stage / "cohort" / name)
    for name in audit.HEADLINE_FILES:
        copy(run / "headline" / name, stage / "admission" / name)
    for name in ("runner-identity.json", "producer-complete.json", "fresh/input-recount.json"):
        copy(native / "run" / name, stage / Path(name).name)
    copy(native / "measured-driver-control/outcome.json", stage / "measured-driver-control.json")
    copy(native / "measured-driver-control/inflight/control.jsonl", stage / "measured-driver-control.jsonl")
    archive = Path(host["bulk"]) / "independent-final"
    for name in ("summary.json", "shard-bindings.json", "execution-plan-hashes.json", "source-index.tsv.gz",
                 "nonmatching.jsonl.gz"):
        copy(archive / name, stage / "independent" / name)
    for chunk in archive.glob("native-ranking-*.jsonl.gz"):
        copy(chunk, stage / "independent" / chunk.name)
    require(not list((archive / "incidents").glob("*.json.gz")), "Unresolved native incident")
    # Include the portable scripts in the staged copy so verification reads exactly the files being published.
    for name in ("verify.py", "occurrences.py", "replay_shard.py", "README.md"):
        copy(RESULTS / "native" / name, stage / name)


def package_shards(results, asset, stage):
    """Preserve raw receipts, every temporal stamp and the actual compressed witness bytes."""
    summary = read(stage / "independent/summary.json")
    fields(summary, shardBindingsSha256=sha(stage / "independent/shard-bindings.json"), status="VERIFIED",
           nonconforming=0)
    bindings = read(stage / "independent/shard-bindings.json")
    expected = {item["shard"] for item in bindings}
    require(len(expected) == len(bindings) == summary["required"] == summary["shardsChecked"]
            and {p.stem for p in results.glob("shard-*.jsonl")} == expected
            and {p.name.removesuffix(".receipt.json") for p in results.glob("shard-*.receipt.json")} == expected
            and not list((results / "incidents").glob("*.json.gz")), "Incomplete or discrepant native results")
    root = results / "temporal-witnesses"
    members = set()
    size = 0
    stamps = stage / "temporal-digests.jsonl.gz"
    with (zipfile.ZipFile(asset, "x") as archive,
          gzip.GzipFile(stage / "shard-receipts.jsonl.gz", "wb", mtime=0) as receipts,
          gzip.GzipFile(stamps, "wb", mtime=0) as hashes):
        for index, item in enumerate(bindings):
            name = f"shard-{index:04d}"
            receipt = (results / (name + ".receipt.json")).read_bytes()
            fields(item, shard=name, receiptSha256=digest(receipt))
            receipts.write((json.dumps(receipt.decode()) + "\n").encode())
            h = hashlib.sha256()
            length = 0
            with (results / (name + ".jsonl")).open("rb") as stream:
                for ordinal, line in enumerate(stream):
                    length += 1
                    h.update(line)
                    if b'"temporalWitnessSha256"' not in line:
                        continue
                    key = f"{name}/{ordinal}.json.gz"
                    blob = (root / key).read_bytes()
                    stamp = digest(blob)
                    fields(json.loads(line), ordinal=ordinal, sequenceKind=audit.TEMPORAL, checked=True,
                           temporalWitnessSha256=stamp)
                    member(archive, key, blob)
                    hashes.write((json.dumps([key, stamp]) + "\n").encode())
                    members.add(key)
                    size += len(blob)
            fields(item, rows=length, resultSha256=h.hexdigest())
    require(len(members) == summary["matchedModes"].get(audit.TEMPORAL, 0)
            and members == {p.relative_to(root).as_posix() for p in root.rglob("*.json.gz")},
            "Missing or additional temporal witnesses")
    descriptor = dict(schema="acgn-native-temporal-witnesses-v1", asset=asset.name, bytes=asset.stat().st_size,
                      captures=len(members), compressedCaptureBytes=size, sha256=sha(asset),
                      nativeRunId=summary["candidateRunId"], digestsSha256=sha(stamps))
    (stage / "temporal-witnesses.json").write_text(json.dumps(descriptor, indent=2, sort_keys=True) + "\n")
    return descriptor


def check(repo, output, headline, jar=None, witnesses=None):
    native = output / "native"
    pool = output / "reference-scalars"
    final = read(native / "final-results.json")
    identity = read(pool / "identity.json")
    fields(identity, nativeReceiptSha256=sha(native / "final-results.json"),
           catalog=sha(native / "cohort/reference-catalog.tsv"), dependencies=final["orderedDependencies"])
    fields(identity["engine"], commit=final["commit"], jar=final["jarSha256"], runId=final["headlineRunId"])
    for name, value in read(pool / "control.json").items():
        require(sha(pool / name) == value, "Changed pool control " + name)
    pool_report = read(pool / "summary.json")
    fields(pool_report, status="VERIFIED", pairs=final["referencePairs"], references=final["references"],
           pools=final["pools"], disagreements=0, zeroDecisionErrors=0)
    args = [sys.executable, "-B", pool / "verify.py", "--repo", repo, "--v38", headline]
    verified = json.loads(subprocess.check_output(args, text=True))
    fields(verified, status="VERIFIED", pairs=pool_report["pairs"], disagreements=0, zeroDecisionErrors=0)
    native_report = audit.verify(native, repo, headline, jar=jar, candidate_witnesses=witnesses)
    return dict(status="VERIFIED", native=native_report, referenceScalars=verified)


def package(run, reference_run, assets, output=RESULTS, repo=REPO):
    for root in (REPO, repo, run, reference_run, output):
        require(not assets.is_relative_to(root), "Keep external assets outside the repository and measurement trees")
    require(not output.is_relative_to(run) and not output.is_relative_to(reference_run),
            "Choose a publication directory outside the measurement trees")
    progress = read(reference_run / "progress.json")
    fields(progress, stage="VERIFIED", summarySha256=sha(reference_run / "summary.json"))
    assets.mkdir(parents=True, exist_ok=True)
    output.mkdir(parents=True, exist_ok=True)
    with (tempfile.TemporaryDirectory(dir=output, prefix=".regression-") as staging,
          tempfile.TemporaryDirectory(dir=assets, prefix=".assets-") as external):
        stage = Path(staging)
        target = stage / "native"
        stage_native(run, target)
        for name in POOL_FILES:
            copy(reference_run / name, stage / "reference-scalars" / name)
        archive = Path(external) / audit.ASSET
        jar = Path(external) / audit.JAR_ASSET
        copy(run / "acgn-experiments.jar", jar)
        desc = package_shards(run / "native/run/results", archive, target)
        report = check(repo, stage, run / "headline/compact", jar, archive)
        files = [(archive, assets / archive.name), (jar, assets / jar.name)]
        for src in sorted(stage.rglob("*")):
            if src.is_file():
                require(src.stat().st_size < 90_000_000, "Oversized repository artifact " + str(src))
                files.append((src, output / src.relative_to(stage)))
        for src, dst in files:
            require(not dst.is_symlink() and (not dst.exists() or sha(src) == sha(dst)),
                    "Conflicting artifact " + str(dst))
        for src, dst in files:
            if not dst.exists():
                dst.parent.mkdir(parents=True, exist_ok=True)
                src.rename(dst)
        return dict(report, temporalAsset=desc, jarAsset=dict(asset=jar.name, sha256=sha(assets / jar.name)))


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("run", nargs="?", type=Path, help="Completed study control directory")
    cli.add_argument("--reference-run", type=Path, help="Defaults to the sibling RUN-reference-scalars")
    cli.add_argument("--assets", type=Path, help="External release asset directory")
    cli.add_argument("--repo", type=Path, default=REPO, help="Checkout containing the measured corpus")
    cli.add_argument("--results", type=Path, default=RESULTS, help="Publication results directory")
    cli.add_argument("--check", action="store_true", help="Only verify an existing publication")
    cli.add_argument("--jar", type=Path, help="Optional measured JAR for --check")
    cli.add_argument("--witnesses", type=Path, help="Optional temporal ZIP for --check")
    args = cli.parse_args()
    repo = args.repo.resolve()
    out = args.results.resolve()
    if args.check:
        if args.run or args.reference_run:
            cli.error("--check reads the publication directly")
        jar = args.jar or (args.assets / audit.JAR_ASSET if args.assets else None)
        captures = args.witnesses or (args.assets / audit.ASSET if args.assets else None)
        report = check(repo, out, out / "headline", jar, captures)
    else:
        if not args.run or not args.assets or args.jar or args.witnesses:
            cli.error("supply RUN and --assets DIR for import")
        run = args.run.resolve()
        reference = args.reference_run or run.with_name(run.name + "-reference-scalars")
        report = package(run, reference.resolve(), args.assets.resolve(), out, repo)
    print(json.dumps(report, sort_keys=True))


if __name__ == "__main__":
    main()
