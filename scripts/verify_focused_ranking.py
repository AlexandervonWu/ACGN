#!/usr/bin/env python3
"""Replay a fixed sample of complete v3.4 student rankings on the measured JAR and workspace."""
import argparse
import csv
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from functools import cache
import gzip
import hashlib
import importlib.util
import io
import json
from pathlib import Path
import os
import subprocess
import sys
import time
import zipfile

from verify_binder_multiplicity_cohort import native_program, require, validate_row

ROOT = Path(__file__).resolve().parents[1]
PUBLICATION = "9551f35d0f011ef1ac2c6382eaf32574d1322ff8"
JOBS_SHA256 = "e5326cc710b4bff91166851585f35ae6c1a77f4379a48a1a61d31c38e2932617"
ESCALATED_JOBS_SHA256 = "d5e8e81a24278ac59d1afb45c6e0dd12c1f65ad9285e5739bacb72600da28deb"
REPORT = "docs/experimental-results/v3.4/"
NATIVE = REPORT + "independent/native/"
# Complete positive-distance pools from different Alloy4Fun models. The actual
# flat/temporal comparison classification is checked against the native ledger.
SUBMISSIONS = (
    "classroom_fol/both/CmHAJ4BDWAgoyfKzt_inv15.als",         # existential with eventually
    "classroom_rl/under/XvHZxufZoXs5ErQYf_inv10.als",         # nested dependent range
    "coursesNew/under/udFraedBJy7DHh54w_inv6.als",            # later binder reads s.projects
    "coursesOld/both/7BtGjFGqDPT7NivDL_inv12.als",            # explicit one Grade
    "cv_v2/over/Ame5hxtykTt63NHfW_inv3.als",                 # temporal dependent prefix
    "graphs/over/cGBHXxTzmCwrHqb74_inv6.als",                 # grouped and nested quantifiers
    "lts/under/DMNNaauMTgc3BQyHE_inv3.als",                   # primed expression
    "productionLine_v1/under/CKAcCpG6kDKQ5t4PJ_inv2.als",     # temporal dependent prefix
    "socialMedia/under/W6bCeS7cY8BLbwbJA_inv5.als",           # dependent relational range
    "trainStationOld/under/YY8XZxaqMHMkRF4vv_inv3.als",        # nested temporal scope
    "trash_fol/over/AQEwGKfzeMEChgLax_inv2.als",              # temporal binder in a FOL model
    "trash_ltl/both/6MQ7bCjd8Xmvg3c6f_inv8.als",               # nested quantifiers across phases
)


def release(path):
    return subprocess.check_output(["git", "show", PUBLICATION + ":" + path], cwd=ROOT)


def ledgers(path):
    return map(json.loads, gzip.decompress(release(path)).splitlines())


def digest(data):
    return hashlib.sha256(data).hexdigest()


def historical_submissions():
    return {json.loads(line)["submission"] for line in
            release(REPORT + "paid-rank-witnesses-measured.jsonl").splitlines()}


def escalated_submissions():
    # Select a complete ranking from every model/error stratum by the path
    # alone, independently of costs, match status and the number of references.
    excluded = historical_submissions().union(SUBMISSIONS)
    by_stratum = defaultdict(list)
    for path, *_ in ledgers(REPORT + "ranking-scores.jsonl.gz"):
        if path not in excluded:
            model, label, _ = path.split("/", 2)
            by_stratum[model, label].append(path)
    return tuple(min(paths, key=lambda path: (digest(path.encode()), path))
                 for _, paths in sorted(by_stratum.items()))


def manifest(submissions=SUBMISSIONS):
    selected = set(submissions)
    references = {r["id"]: r for r in ledgers("docs/experimental-results/2026-11-25/references.jsonl.gz")}
    submitted = {r["path"]: r["left"] for r in ledgers(REPORT + "paired-comparisons.jsonl.gz")
                 if r["path"] in selected}
    scores = {p: (ids, fast, cert) for p, ids, fast, cert in ledgers(REPORT + "ranking-scores.jsonl.gz")
              if p in selected}
    require(not historical_submissions().intersection(selected), "sample overlaps the historical ranking controls")
    chunks = defaultdict(set)
    for line in gzip.decompress(release(NATIVE + "source-index.tsv.gz")).decode().splitlines()[1:]:
        source, chunk, _, _ = line.split("\t")
        if source in selected:
            chunks[chunk].add(source)
    native = {source: entries for chunk, sources in chunks.items()
              for source, entries in ledgers(NATIVE + chunk) if source in sources}
    jobs = []
    for source in submissions:
        ids, fast, cert = scores[source]
        entries = native[source]
        require(fast == cert and len(ids) == len(fast) and len(set(ids)) == len(ids)
                and [edge[0] for edge in entries] == ids, "published score/native pools differ for " + source)
        sha = digest(release("classified-data/" + source))
        for ref_id, cost, (_, mode, length, commitment) in zip(ids, fast, entries):
            ref = references[ref_id]
            jobs.append(dict(submission=source, sourceSha256=sha, predicate=submitted[source],
                             referenceId=ref_id, reference=ref["source"], referenceSha256=ref["sha"],
                             referencePredicate=ref["operator"], cost=cost, mode=mode,
                             length=length, commitment=commitment))
    return jobs


def run_arm(output, engine, libraries, jobs, label):
    arm = output / label
    arm.mkdir()
    path = os.pathsep.join((str(engine), str(libraries / "*")))
    fixtures = ROOT / "scripts/binder-multiplicity"
    subprocess.run(["javac", "--release", "17", "-cp", path, "-d", arm, fixtures / "BinderMultiplicityProbe.java",
                    fixtures / "RankingPoolProbe.java"], check=True)
    with (arm / "run.log").open("wb") as log:
        subprocess.run(["java", "-Xmx900m", "-XX:+UseSerialGC", "-XX:ActiveProcessorCount=2", "-cp", os.pathsep.join((str(arm), path)),
                        "is.fivefivefive.CanDis.RankingPoolProbe", ROOT / "classified-data", jobs, arm / "rows.jsonl"],
                       cwd=arm, check=True, stdout=log, stderr=subprocess.STDOUT)
    return arm / "rows.jsonl"


def published_module(output, name, path):
    module_path = output / (name + ".py")
    module_path.write_bytes(release(path))
    spec = importlib.util.spec_from_file_location(name, module_path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


class PublishedTemporalReceipts:
    def __init__(self, output):
        prior = "docs/experimental-results/exhaustive-ranking-replay/"
        package = REPORT + "temporal-analysis/verified-temporal/"
        self.verifier = published_module(output, "occurrences", prior + "temporal-program-replay/occurrences.py")
        pairs = list(csv.DictReader(io.StringIO(release(prior + "previously-matched-program-changes.csv").decode())))
        self.captures = zipfile.ZipFile(io.BytesIO(release(package + "fresh-cold-receipts.zip")))
        self.records = {}
        for rec in json.loads(release(package + "offsets.json")):
            pair = pairs[rec["index"]]
            self.records[pair["submission"], int(pair["referenceId"])] = (pair, rec)

    def check(self, job, key, row, sequence):
        require(key in self.records, "no archived occurrence certificate for this pair")
        pair, rec = self.records[key]
        require(all(job[k] == pair[k] for k in ("sourceSha256", "referenceSha256", "reference", "referencePredicate"))
                and job["predicate"] == pair["sourcePredicate"] and job["commitment"] == rec["archivedProgramSha256"],
                "wrong archived temporal endpoints or commitment")
        raw = self.captures.read(f"{rec['index']:03d}.json")
        require(digest(raw) == rec["sourceCaptureSha256"], "archived cold temporal receipt changed")
        original = self.verifier.project(raw, job["cost"], job["length"])
        owners = row["temporalOwners"]
        require(owners["allNativeEntriesRetained"] is True and all(
            phase["correspondence"]["sourceOccurrenceTransportChecked"] is True
            for side in ("source", "target") for phase in owners[side + "LocalOwners"]), "incomplete temporal owner receipt")
        costs = {arm: dict(zip(("distance", "temporalDistance", "quantifierDistance", "matrixDistance"), row[arm], strict=True))
                 for arm in ("fast", "certified")}
        observed = dict(program=sequence, costs=costs, sourceOwners=owners["sourceLocalOwners"],
                        targetOwners=owners["targetLocalOwners"], sourcePhases=owners["sourcePhases"],
                        targetPhases=owners["targetPhases"], sourceBoundary=owners["sourceBoundary"])
        offset = self.verifier.offset_between(original, observed)
        shift = rec["offset"] - offset
        require(self.verifier.digest(self.verifier.archived_label_reconstruction(sequence, shift)) == job["commitment"],
                "published source-bound reconstruction differs at the archived occurrence numbers")
        return shift


def check_observation(job, key, row, commitment, temporal_receipts):
    require((row["submission"], row["referenceId"]) == key, "different pair identity")
    validate_row(row, None)
    require(row["fast"][0] == job["cost"], f"published score {job['cost']} changed to {row['fast'][0]}")
    require(("F" if "actions" in row else "T") == job["mode"], "wrong native sequence kind")
    blocks = row.get("fastBlocks")
    sequence = row["fastActions"] if blocks is None else [[b["component"], b["effect"]] for b in blocks]
    require(len(sequence) == job["length"], "native program length differs from publication")
    observed_digest = digest(commitment.canonical(sequence).encode())
    if observed_digest != job["commitment"] and blocks is not None:
        return temporal_receipts().check(job, key, row, sequence)
    require(observed_digest == job["commitment"],
            f"ordered program digest {observed_digest} differs from published {job['commitment']}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--classes", type=Path, required=True, help="freshly compiled workspace classes")
    parser.add_argument("--output", type=Path, required=True, help="new output directory")
    parser.add_argument("--escalated", action="store_true", help="sample a separate complete ranking for each model and error category")
    args = parser.parse_args()
    start = time.monotonic()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=False)
    classes = args.classes.resolve(strict=True)
    libraries = ROOT / "lib"
    runtime = Path(subprocess.check_output([ROOT / "scripts/prepare_v34_runtime.sh"], text=True).strip())
    jar = runtime / "acgn-experiments.jar"
    submissions = escalated_submissions() if args.escalated else SUBMISSIONS
    jobs = manifest(submissions)
    jobs_file = output / "jobs.jsonl"
    jobs_file.write_text("".join(json.dumps(j, sort_keys=True) + "\n" for j in jobs))
    require(digest(jobs_file.read_bytes()) == (ESCALATED_JOBS_SHA256 if args.escalated else JOBS_SHA256), "focused ranking inputs differ from the enrolled sample")
    # Include class names and bytes so an unstaged workspace build is uniquely identified.
    class_manifest = output / "workspace-classes.sha256"
    class_manifest.write_text("".join(f"{digest(p.read_bytes())}  {p.relative_to(classes).as_posix()}\n"
                                      for p in sorted(classes.rglob("*.class"))))
    # Use the original commitment serializer for the archived program digest.
    commitment = published_module(output, "native_commitment", NATIVE + "reproduce/native_commitment.py")

    @cache
    def temporal_receipts():
        return PublishedTemporalReceipts(output)

    with ThreadPoolExecutor(max_workers=2) as workers:
        measured = workers.submit(run_arm, output, jar, runtime / "source/lib", jobs_file, "measured")
        current = workers.submit(run_arm, output, classes, libraries, jobs_file, "workspace")
        paths = [measured.result(), current.result()]
    modes, versions, groups = Counter(), set(), defaultdict(list)
    old_digest, new_digest = hashlib.sha256(), hashlib.sha256()
    errors, reconstructions = [], []
    with paths[0].open() as baseline, paths[1].open() as workspace:
        for job, old, new in zip(jobs, baseline, workspace, strict=True):
            key = job["submission"], job["referenceId"]
            try:
                old, new = [json.loads(line, parse_float=commitment.SerializedNumber) for line in (old, new)]
                for arm, row in (("measured", old), ("workspace", new)):
                    try:
                        shift = check_observation(job, key, row, commitment, temporal_receipts)
                        if shift is not None:
                            reconstructions.append(dict(submission=key[0], referenceId=key[1], engine=arm,
                                                        occurrenceOffsetToArchive=shift))
                    except (ValueError, KeyError, TypeError) as error:
                        raise ValueError(f"{arm}: {error}") from error
                require(old["fast"] == new["fast"], "score components changed between builds")
                old_program, new_program = (native_program(key, row) for row in (old, new))
                old_digest.update(old_program)
                new_digest.update(new_program)
                require(old_program == new_program, "ordered native programs differ between builds")
                versions.add((old["version"], old["certifiedVersion"], new["version"], new["certifiedVersion"]))
                modes[job["mode"]] += 1
                groups[key[0]].append((job["cost"], key[1]))
            except (ValueError, KeyError, TypeError) as error:
                errors.append(dict(submission=key[0], referenceId=key[1], error=str(error)))
    report = dict(publication=PUBLICATION, jobsSha256=digest(jobs_file.read_bytes()),
                  measuredJarSha256=digest(jar.read_bytes()), workspaceClassesSha256=digest(class_manifest.read_bytes()),
                  measuredRowsSha256=digest(paths[0].read_bytes()), workspaceRowsSha256=digest(paths[1].read_bytes()),
                  versions=sorted(versions),
                  comparisons=len(jobs), nativeMatches=dict(modes), submittedPools=len(submissions), historicalOverlap=0,
                  rankings={k: sorted(v) for k, v in groups.items()}, errors=errors,
                  temporalCommitmentReconstructions=reconstructions,
                  measuredProgramSha256=old_digest.hexdigest(), workspaceProgramSha256=new_digest.hexdigest(),
                  elapsedSeconds=round(time.monotonic() - start, 2))
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    require(not errors and len(versions) == 1 and len(modes) == 2 and len(groups) == len(submissions),
            f"focused ranking regression failed; see {output / 'report.json'}")
    print(f"{len(jobs)} published comparisons across {len(groups)} complete ranking pools passed. "
          f"{modes['F']} flat action sequences and {modes['T']} temporal block-effect sequences. "
          f"Report: {output / 'report.json'}")


if __name__ == "__main__":
    main()
