"""Verify the compact v3.4 release against ledgers and the checked-out source inputs."""
import argparse
import collections
import csv
import gzip
import hashlib
import json
import shutil
import statistics
import subprocess
import sys
import tempfile
from pathlib import Path


def check(ok, detail):
    if not ok:
        raise ValueError(detail)


def load(path):
    with (gzip.open(path, "rt") if path.suffix == ".gz" else path.open()) as stream:
        return json.load(stream)


def rows(path, is_csv=False):
    with (gzip.open(path, "rt", newline="") if path.suffix == ".gz" else path.open(newline="")) as stream:
        yield from csv.DictReader(stream) if is_csv else map(json.loads, stream)


def stream_sha(stream):
    h=hashlib.sha256()
    for block in iter(lambda:stream.read(1<<20),b""):
        h.update(block)
    return h.hexdigest()

def hashed(path):
    with path.open("rb") as stream:
        return stream_sha(stream)


def keyed(stream, key):
    result = {}
    for r in stream:
        k = key(r)
        check(k not in result, f"Duplicate identity {k}")
        result[k] = r
    return result


def checksums(e):
    document = e / "SHA256SUMS"
    expected = {}
    for line in document.read_text().splitlines():
        checksum, name = line.split("  ", 1)
        file = (e / name).resolve()
        check(file.is_relative_to(e) and file not in expected, f"Invalid checksum entry {name}")
        expected[file] = checksum
    actual = {p for p in e.rglob("*") if p.is_file() and p != document}
    check(actual == expected.keys(), "Files missing from checksum inventory or package")
    for p in actual:
        check(hashed(p) == expected[p], f"Checksum failed on {p}")


def paired(repo, e, h):
    measured = {}
    incorrect = set()
    zeros = set()
    frequencies = collections.Counter()
    scoped = set()
    for r in rows(e / "paired-comparisons.jsonl.gz"):
        path = r["path"]
        check(path not in measured and r["distance"] >= 0, "Repeated or invalid comparison")
        measured[path] = (r["left"], r["right"], r["status"], r["distance"])
        frequencies[r["status"]] += 1
        if r["status"] != "CORRECT":
            incorrect.add(path)
        if r["distance"] == 0:
            check(r["status"] == "CORRECT", path)
            zeros.add(path)
        hits = [d for d in r["decisions"] if d["basis"] == "FIXED_COMMAND_RULE"]
        for d in hits:
            check(d["native"] == "UNSAT" and d["comparisonDistance"] == 0 and d["rules"] and r["status"] == "CORRECT", path)
        if r["distance"] > 0 and hits:
            scoped.add(path)
    check(dict(frequencies) == h["statuses"] and len(measured) == h["measured"] and h["correct"] == frequencies["CORRECT"] and len(incorrect) == h["incorrect"], "Paired denominators")
    check(len(zeros) == h["structuralZeros"] and len(scoped) == h["command"]["additionalCorrectPairs"], "Structural or fixed-command student counts")
    skipped = set((e / "ast-identical-paths.txt").read_text().splitlines())
    all_files = {p.relative_to(repo/"classified-data").as_posix() for p in (repo/"classified-data").rglob("*.als")}
    check(len(skipped) == h["astIdentical"] and measured.keys().isdisjoint(skipped) and all_files == measured.keys() | skipped, "Missing source paths")
    original = set((e/"original-slotted-zero-paths.txt").read_text().splitlines())
    check((e/"original-slotted-zero-paths.txt").read_bytes() == (repo/"scripts/testdata/natural-slotted-zero-paths.txt").read_bytes(), "Historical Slotted zero register")
    arms = collections.defaultdict(set)
    seen = set()
    for r in rows(e / "ablation-distances.csv.gz", True):
        p = r["path"]
        check(p not in seen and (r["left"], r["right"], r["status"], int(r["canonical"])) == measured[p] and r["canonical"] == r["typed-slotted-port-egraph"], p)
        seen.add(p)
        for arm in h["armZeroCounts"]:
            if int(r[arm]) == 0:
                check(p not in incorrect, p)
                arms[arm].add(p)
    check(seen == measured.keys() and {k:len(v) for k,v in arms.items()} == h["armZeroCounts"], "Ablation evidence")
    check(original <= arms["slotted-egraph"] < zeros and arms["canonical"] == zeros and len(zeros - arms["slotted-egraph"]) == h["additionalStructuralZerosVersusSlotted"], "Strict Slotted inclusion")
    seen.clear()
    for r in rows(e/"paired-native-replays.csv.gz",True):
        p = r["path"]
        check(p not in seen and (r["leftPredicate"], r["rightPredicate"]) == measured[p][:2] and int(r["fastDistance"]) == measured[p][3] == int(r["certifiedDistance"]), p)
        check(r["nativeOperationStatus"] == "MATCHED" and r["nativeOperationReason"] == "CHECKED_NATIVE_ACTIONS_EQUAL", p)
        seen.add(p)
    check(seen == measured.keys(), "Native paired identity coverage")
    sound = load(e/"bounded-natural-checks.json.gz")
    bounded = keyed(sound["checks"], lambda r:r["relativePath"])
    check(bounded.keys() == set.union(*arms.values()) and len(bounded) == h["naturalSemanticClaims"] and all(r["outcome"]=="NO_COUNTEREXAMPLE" and not r.get("error") for r in bounded.values()), "Natural command checks")
    check(len(sound["targetedProbes"]) == h["rejectedProbes"] and all(r["alloyCounterexample"] and len(r["mergedByEngine"]) == len(arms) and not any(r["mergedByEngine"].values()) for r in sound["targetedProbes"]), "Negative controls")
    return {p:measured[p][0] for p in incorrect}


def reference_graph(repo, e, h):
    reference_file = repo/"docs/experimental-results/2026-11-25/references.jsonl.gz"
    refs = keyed(rows(reference_file), lambda r:r["id"])
    ids = {(r["source"], r["name"]):i for i,r in refs.items()}
    graph = [list(range(len(refs))), list(range(len(refs)))]
    def root(g,i):
        while i != g[i]:
            g[i] = g[g[i]]
            i = g[i]
        return i
    def union(g,a,b):
        g[root(g,a)] = root(g,b)
    groups = collections.defaultdict(set)
    for i,r in refs.items():
        groups[tuple(r["group"])].add(i)
    all_edges, zeros, scoped = set(), set(), set()
    for r in rows(e/"correct-pool-pairs.jsonl.gz"):
        a,b = sorted(ids[r[s+"Source"],r[s]] for s in ("left","right"))
        key = r["questionSet"],r["invariantId"]
        check(a != b and (a,b) not in all_edges and {a,b} <= groups[key], "Pool edge identity")
        all_edges.add((a,b))
        rule = r["scopeStatus"]=="FIXED_COMMAND_RULE"
        check(r["equivalent"] == (r["structuralZero"] or rule), "Pool scope")
        if r["structuralZero"]:
            zeros.add((a,b))
            union(graph[0],a,b)
        if rule:
            check(r["native"]=="UNSAT" and r["rules"], "Unverified rule")
            scoped.add((a,b))
        if r["equivalent"]:
            union(graph[1],a,b)
    counts = load(e/"slotted-reference-pools.json")
    slotted = keyed(rows(e/"slotted-reference-pairs.csv.gz",True), lambda r:tuple(sorted((int(r["left"]),int(r["right"])))))
    orig = {k for k,v in slotted.items() if int(v["distance"])==0}
    check(len(all_edges) == sum(len(v)*(len(v)-1)//2 for v in groups.values()) and slotted.keys() == all_edges, "Reference universe")
    check(orig < zeros and len(orig) == counts["liveSlottedZeros"] == h["slottedReferenceZeros"], "Slotted reference inclusion")
    original_ids={(r["source"],r["operator"]):i for i,r in refs.items()}
    historical_losses=load(repo/"docs/experimental-results/v3.3/changed-v31-pool-zeros.json")
    recovered={tuple(sorted(original_ids[r[k+"Source"],r[k+"Predicate"]] for k in ("left","right"))) for r in historical_losses}
    check(len(recovered)==len(historical_losses)==7 and recovered<=zeros, "One of the seven tagged v3.3 regressions returned")
    out = h["correctPools"]
    check(len(zeros) == out["structuralZeros"] and len(scoped) == out["matches"] and len(all_edges)==out["pairs"] and len(groups)==out["groups"] and len(refs)==out["references"], "Reference totals")
    pool_rows = keyed(rows(e/"correct-pools.csv",True), lambda r:(r["questionSet"],r["invariantId"]))
    check(pool_rows.keys()==groups.keys(), "Pool inventory")
    for index,field in enumerate(("structuralClasses","commandScopedComponents")):
        values = {k:len({root(graph[index],i) for i in v}) for k,v in groups.items()}
        check(all(int(pool_rows[k][field])==v for k,v in values.items()) and sum(values.values()) == out[field], field)
    native = keyed(rows(e/"historical-native-controls.jsonl"), lambda r:tuple(sorted(r["pair"])))
    outcomes = collections.Counter(r["native"] for r in native.values())
    check(dict(outcomes) == h["nativeCommandOutcomes"] and {k for k,r in native.items() if r["native"]=="UNSAT"} == scoped, "Scoped control identities")
    for (a,b),r in native.items():
        if r["native"]=="SAT":
            check(root(graph[1],a) != root(graph[1],b), "Connected historical counterexample")
    example=load(e/"classroom-example.json")
    source=repo/"docs/experimental-results/exhaustive-ranking-replay/reference-pool-scores"
    expected=[{"sourceId":a,"targetId":b,"fast":7,"certified":7} for a,b in ((192,193),(193,192))]
    check(example["distances"]==expected and example["runId"]==h["runId"] and example["commit"]==h["source"]["commit"] and example["jarSha256"]==load(e/"run-receipt.json")["experimentJar"]["sha256"],"Unbound classroom scalars")
    check(example["originalCommand"]==native[192,193] and example["nativeControlsSha256"]==hashed(e/"historical-native-controls.jsonl") and example["originalCommand"]["moduleSha256"]==hashed(source/"example.als") and example["driverSha256"]==hashed(source/"PoolScalars.java"),"Unbound classroom control")
    with (source/"reference-catalog.tsv").open() as stream:
        selected=[r for r in csv.DictReader(stream,delimiter="\t") if r["referenceId"] in {"192","193"}]
    check(example["endpoints"]==selected and example["catalogSha256"]==hashed(source/"reference-catalog.tsv"), "Classroom predicate identity")
    return refs, groups


def ranking(e, h, incorrect, refs, groups):
    nearest = keyed(rows(e/"nearest-distances.csv.gz",True), lambda r:r["path"])
    paid = keyed(rows(e/"paid-rank-witnesses-measured.jsonl"), lambda r:(r["submission"],r["predicate"],r["reference"],r["referencePredicate"]))
    pending = set(paid)
    required = collections.defaultdict(list)
    names = {(r["source"],r["operator"]):i for i,r in refs.items()}
    for key,r in paid.items():
        required[key[0]].append((key,names[key[2:]]))
    by_selected={(r["source"],r["name"]):i for i,r in refs.items()}
    skipped=collections.defaultdict(set)
    for r in rows(e/"ast-identical-cross-file.csv",True):
        p=r["incorrectPath"]
        i=by_selected[r["referenceSource"],r["referenceName"]]
        check(i not in skipped[p] and (r["questionSet"],r["invariantId"])==tuple(refs[i]["group"]) and incorrect[p]==r["invariantId"],"Cross-file AST-identical exclusion")
        skipped[p].add(i)
    seen = set()
    total = 0
    for p, ids, fast, cert in rows(e/"ranking-scores.jsonl.gz"):
        pool = p.split("/")[0], incorrect[p]
        check(p not in seen and ids==sorted(set(ids)) and set(ids)==groups[pool]-skipped[p] and len(ids)==len(fast)==len(cert) and fast==cert and min(fast)>0, p)
        check(min(fast)==int(nearest[p]["canonicalDistance"])==int(nearest[p]["legacyCanonicalDistance"]), p)
        for key,i in required[p]:
            check(i in ids and incorrect[p]==key[1] and fast[ids.index(i)] == paid[key]["expected"], str(key))
            pending.remove(key)
        total += len(ids)
        seen.add(p)
    check(not pending and len(seen)==h["nearest"]["submissions"] and total==h["nearest"]["comparisons"] and seen==nearest.keys()==incorrect.keys(), "Rank inventory")
    for col,mean in h["nearest"]["means"].items():
        check(statistics.mean(int(r[col]) for r in nearest.values())==mean, "Mean "+col)
    radii = keyed(rows(e/"repair-coverage.csv",True),lambda r:int(r["radius"]))
    check(set(radii) == set(range(51)), "Figure radii")
    for col,field in (("rawAstDistance","rawAstWithinRadius"),("canonicalDistance","canonicalWithinRadius")):
        hist = collections.Counter(int(r[col]) for r in nearest.values())
        cum = 0
        for radius,r in sorted(radii.items()):
            cum += hist[radius]
            check(int(r["allSubmissions"]) == len(seen) and int(r[field]) == cum, "Figure radius "+str(radius))
            if str(radius) in h["nearest"]["coverage"][col]:
                check(h["nearest"]["coverage"][col][str(radius)] == cum, "Headline cutoff")
    return paid


def releases(repo, e, h, paid, draft):
    import verify_historical_rank_traces as historical
    receipt = load(e/"run-receipt.json")
    with gzip.open(e/"run-manifest.json.gz", "rb") as stream:
        data=stream.read()
    manifest=json.loads(data)
    check(hashlib.sha256(data).hexdigest()==receipt["manifestSha256"] and receipt["fullManifestVerified"] and manifest["status"]=="complete", "Run manifest")
    for k in ("runId","configuration","experimentJar","dependencies","status","source","git","dataset","runtime","identitySha256","startedAt","completedAt"):
        check(receipt[k]==manifest[k], "Manifest field "+k)
    import publication_manifest as producer
    check(producer.canonical_hash(producer.identity_payload(manifest))==receipt["identitySha256"], "Manifest identity")
    check(producer.fingerprint(repo/"src",".java")==manifest["source"] and producer.dependencies(repo)==manifest["dependencies"], "Java source or dependency drift")
    census=producer.fingerprint(repo/"classified-data",".als")
    check(all(receipt["dataset"][k]==v for k,v in census.items()), "Source dataset changed")
    check(h["source"]==manifest["git"] and not h["source"]["dirty"] and h["runId"] == receipt["runId"] and h["dataset"] == receipt["dataset"], "Natural source binding")
    check(h["freshHistoricalPaidGate"]["runId"]==receipt["runId"] and h["freshHistoricalPaidGate"]["jarSha256"]==manifest["experimentJar"]["sha256"], "Native JAR binding")
    floor=keyed(rows(e/"paid-rank-witnesses-floor.jsonl"),historical.identity)
    witness=load(e/"paid-rank-witnesses.json")
    check(witness["status"]=="PASS" and floor.keys()==paid.keys() and len(floor)==witness["pairs"]==h["freshHistoricalPaidGate"]["pairs"]==469, "Historical witness floor")
    for r in floor.values():
        for side,hash_field in (("reference","referenceSha256"),("submission","sourceSha256")):
            check(hashed(repo/"classified-data"/r[side])==r[hash_field], "Paid source digest")
    replays=list(rows(e/"paid-rank-witnesses-replays.jsonl"))
    check(not historical.inspect_results(paid.values(), replays) and len(replays)==witness["matched"]==witness["directions"]==h["freshHistoricalPaidGate"]["directions"]==938, "Native control integrity")
    if not draft:
        check_native_ranking(h,receipt,load(e/"independent/native/summary.json"))
    for filename,k in (("paid-rank-witnesses-floor.jsonl","floorSha256"),("paid-rank-witnesses-measured.jsonl","measuredSha256"),("paid-rank-witnesses-replays.jsonl","replaysSha256")):
        check(witness[k] == hashed(e/filename), filename)
    from edition_changes import visit
    with tempfile.TemporaryDirectory() as temp:
        check(visit(repo,e,Path(temp))==h["historicalChanges"], "Historical structural retention")
        for name in h["historicalChanges"]:
            fname=name+"-additional-direct-zeros.jsonl.gz"
            with gzip.open(e/fname,"rb") as saved, gzip.open(Path(temp)/fname,"rb") as rebuilt:
                check(stream_sha(saved)==stream_sha(rebuilt), fname)
    arch=load(repo/"docs/experimental-results/exhaustive-ranking-replay/headlines.json")
    check(h["historicalNativeReplay"]["commit"]==arch["measuredCommit"] and h["historicalNativeReplay"]["comparisons"]==arch["repairedMatched"], "Archived native study")
    imported=load(e/"historical-coverage.json")
    check(h["sourceScopeRetention"]==imported["metrics"] and imported["status"]=="PASS" and not imported["connectedSatControls"] and all(not v["lost"] for v in imported["metrics"].values()), "Historical pair coverage")


def check_native_ranking(h,receipt,native):
    check(native["status"]=="VERIFIED" and native["complete"] is True and native["nonconforming"]==0,"Incomplete full native ranking replay")
    check(native["measuredCommit"]==h["source"]["commit"] and native["measuredJarSha256"]==receipt["experimentJar"]["sha256"] and native["sourceRunId"]==receipt["runId"] and native["candidateRunId"]!=native["sourceRunId"],"Native supplement source binding")
    check(set(native["matchedModes"])=={"FLAT_ACTIONS","TEMPORAL_BLOCK_EFFECTS"} and all(type(k) is int and k>=0 for k in native["matchedModes"].values()) and native["rows"]==native["checkedOrderedNativeWitnesses"]==sum(native["matchedModes"].values())==h["nearest"]["comparisons"],"Native ranking cohort")
    item={k:native[k] for k in ("sourceRunId","candidateRunId","measuredJarSha256","measuredCommit","status","complete","matchedModes","rows","checkedOrderedNativeWitnesses","nonconforming","inputManifestSha256","producerIdentitySha256")}
    if "freshNativeRanking" in h:
        check(h["freshNativeRanking"]==item, "Published native headline")
    return item


def synthetic(repo,e,h):
    from synthetic_report import summarize_grid
    src=repo/"synthetic-data/slot-typing-grid"
    check(hashed(src/"manifest.json")==hashed(e/"synthetic/source-manifest.json"),"Synthetic source manifest changed")
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        for name in ("trials.jsonl","validation.json","manifest.json"):
            with gzip.open(e/"synthetic"/(name+".gz"),"rb") as a, (tmp/name).open("wb") as b:
                shutil.copyfileobj(a,b)
        shutil.copyfile(e/"synthetic/summary.json",tmp/"summary.json")
        check(summarize_grid(tmp,src)==h["synthetic"] and h["synthetic"]["sourceCommit"]==h["source"]["commit"],"Fresh synthetic trial census")
    surface=load(e/"synthetic/plots/surface-data.json")
    check(surface["runId"]==h["synthetic"]["runId"] and all(h["synthetic"]["inputHashes"][k]==v for k,v in surface["sourceHashes"].items()),"Synthetic figure binding")


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo",required=True,type=Path)
    p.add_argument("--five-stage-draft",action="store_true")
    p.add_argument("--results",type=Path,default=Path(__file__).resolve().parent)
    args=p.parse_args()
    repo,e=args.repo.resolve(),args.results.resolve()
    sys.path[:0]=[str(e/"reproduction"),str(repo/"scripts")]
    checksums(e)
    h=load(e/"headlines.json")
    expected_status=("FIVE_STAGE_DRAFT_NATIVE_SUPPLEMENT_PENDING" if args.five_stage_draft else "VERIFIED_RELEASE")
    check(expected_status==h["publicationStatus"] and (("freshNativeRanking" in h) != args.five_stage_draft), "Wrong release or draft mode")
    incorrect=paired(repo,e,h)
    refs,groups=reference_graph(repo,e,h)
    paid=ranking(e,h,incorrect,refs,groups)
    releases(repo,e,h,paid,args.five_stage_draft)
    synthetic(repo,e,h)
    for component in (("solver-concurrency",) if args.five_stage_draft else ("independent","solver-concurrency")):
        subprocess.run([sys.executable,"-B",str(e/component/"verify.py"),"--repo",str(repo)],check=True)
    if not args.five_stage_draft:
        from across_releases import inspect
        check(inspect(repo,e,replay=True)==h["acrossNativeReleases"], "Wrong cross-version native headline")
    label="five-stage draft" if args.five_stage_draft else "release"
    print(f"Verified {label} {h['runId']}: {h['measured']:,} native paired comparisons, {h['correctPools']['pairs']:,} reference pairs, {h['nearest']['comparisons']:,} ranking scores, 938 historical native replays and {h['synthetic']['trials']:,} synthetic trials.")


if __name__=="__main__":
    main()
