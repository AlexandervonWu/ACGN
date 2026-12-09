"""Verify the compact five-stage CanDis experiment from its measured ledgers and source corpus."""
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
    reference_file = e/"inputs/references.jsonl.gz"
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
    historical_losses=load(e/"inputs/v33-changed-v31-pool-zeros.json")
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
    source=e/"inputs/classroom"
    distances=example["distances"]
    check([(v["sourceId"],v["targetId"]) for v in distances]==[(192,193),(193,192)] and all(v["fast"]==v["certified"]>=0 for v in distances),"Classroom selectors or scores")
    check(example["runId"]==h["runId"] and example["commit"]==h["source"]["commit"] and example["jarSha256"]==load(e/"run-receipt.json")["experimentJar"]["sha256"],"Unbound classroom scalars")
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


def five_stage(e,h):
    r=load(e/'run-receipt.json')
    m=load(e/'run-manifest.json.gz')
    with gzip.open(e/'run-manifest.json.gz','rb') as stream: manifest_digest=stream_sha(stream)
    check(m['status']=='complete' and r['manifestSha256']==manifest_digest and not m['git']['dirty'], 'Incomplete source manifest')
    for k in ('runId','source','git','dataset','configuration','runtime','experimentJar','dependencies','status'):
        check(m[k]==r[k],'Run receipt '+k)
    check(h['runId']==r['runId'] and h['source']==r['git'] and h['provenance']==r['experimentJar'],'Headline producer')
    signoff=load(e/'independent/result.json')
    check((signoff['status'],signoff['runId'],signoff['commit'],signoff['jarSha256'],signoff['manifestSha256'])==('VERIFIED',r['runId'],r['git']['commit'],r['experimentJar']['sha256'],manifest_digest),'Independent input binding')
    for path,hash_ in signoff['evidence'].items():
        check(Path(path).name==path and hashed(e/'independent'/path)==hash_,'Independent evidence '+path)
    evidence=load(e/'independent/natural.json')
    check(evidence['pairedNativeMatched']==h['measured'] and evidence['refs']==h['correctPools']['references'] and evidence['refPairs']==h['correctPools']['pairs'],'Independent natural census')
    check({arm:v['correctZeros'] for arm,v in evidence['ablation'].items()}==h['armZeroCounts'],'Independent ablation')
    seven=load(e/'natural-seven-arm.json')
    peaks=load(e/'natural-arm-maxima.json')
    check(len(seven['runs'])==7 and {r['engine'] for r in seven['runs']}==set(peaks)==set(h['armStats']),'Missing arm')
    for arm in seven['runs']:
        peak=peaks[arm['engine']]
        check(h['armStats'][arm['engine']]==dict(arm,maxFileWallSeconds=peak['totalNanos']/10**9),'Fresh arm metrics '+arm['engine'])
    cap=load(e/'capability.json')
    check(cap['pairCount']==h['capabilityPairs'] and len(cap['families'])==11 and all(f['arms'][arm]['evaluated']==500==f['arms'][arm]['zero'] and not f['arms'][arm]['errors'] for f in cap['families'] for arm in ('canonical','typed-slotted-port-egraph')), 'Capability denominator or outcomes')
    slots=load(e/'natural-slot-typing.json')
    check({a['engine']:a['equivalentPairs'] for a in slots['runs']}=={arm:v['correctZeros'] for arm,v in evidence['naturalSlottedTyping'].items()},'Natural slot-typing coverage')
    rk=load(e/'independent/ranking.json')
    check(rk['referenceScores']==h['nearest']['comparisons'] and h['nearest']['numericRankingDisagreements']==0,'Independent ranking')
    sc=load(e/'independent/grid.json')
    check(sc['observations']==h['synthetic']['trials'] and sc['sourceCommit']==r['git']['commit'],'Independent synthetic trials')
    cmp=load(e/'prior-comparison/summary.json')
    check(cmp['students']['compared']==cmp['ablation']['compared']==h['measured'] and cmp['references']['compared']==h['correctPools']['pairs'],'Historical comparison denominators')
    for label,entry in cmp.items():
        changes=e/'prior-comparison'/(label+'-changes.jsonl.gz')
        check(hashed(changes)==entry['changesSha256'],'Changed delta ledger '+label)
        fields=collections.Counter()
        keys=set()
        for item in rows(changes):
            key=json.dumps(item['pair'])
            check(key not in keys,'Duplicate historical change '+key)
            keys.add(key)
            changed=item['changes']
            check(changed and all(a!=b for a,b in changed.values()),'Empty historical change')
            fields.update(changed.keys())
        check(len(keys)==entry['changedPairs'] and dict(fields)==entry['changedByField'],'Historical change counts '+label)
    gate=load(e/'paid-rank-witnesses.json')
    check(gate['status']=='PASS' and gate['runId']==r['runId'] and gate['jarSha256']==r['experimentJar']['sha256'] and gate['directions']==gate['matched']==2*gate['pairs'] and not gate['failures'],'Historical paid directions')
    native=list(rows(e/'paid-rank-witnesses-replays.jsonl'))
    ids=set()
    for item in native:
        key=tuple(item[k] for k in ('submission','predicate','reference','referencePredicate','direction'))
        check(key not in ids and item['passed'] and item['status']=='MATCHED' and item['fastDistance']==item['certifiedDistance']==item['expected'],'Historical paid replay')
        ids.add(key)
    check(len(ids)==gate['matched'],'Historical directions denominator')
    component=load(e/'historical-coverage.json')
    check(component['status']=='PASS' and not component['connectedSatControls'] and all(not v['lost'] for v in component['metrics'].values()),'Historical retention')
    check(h['previousEdition']['identityChanges']==cmp and h['previousEdition']['ranking']==rk,'Historical headline binding')

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo',type=Path,required=True)
    p.add_argument('--results',type=Path,default=Path(__file__).resolve().parent)
    args=p.parse_args();repo=args.repo.resolve();e=args.results.resolve()
    sys.path.insert(0,str(e/'reproduction'))
    sums=e/'HEADLINE-SHA256SUMS'
    names=set()
    for line in sums.read_text().splitlines():
        digest,name=line.split('  ',1)
        check(name not in names and (e/name).resolve().is_relative_to(e) and hashed(e/name)==digest,'Invalid five-stage digest '+name)
        names.add(name)
    h=load(e/'five-stage-headlines.json')
    check(h['schema']=='acgn-five-stage-edition-v1','Unknown headline schema')
    receipt=load(e/'run-receipt.json')
    for directory,ext,field in (('classified-data','.als','dataset'),('src','.java','source')):
        files=sorted(p for p in (repo/directory).rglob('*'+ext) if p.is_file())
        digest=hashlib.sha256();size=0
        for f in files:
            data=f.read_bytes();size+=len(data)
            digest.update(f.relative_to(repo/directory).as_posix().encode()+b'\0'+data+b'\xff')
        check((digest.hexdigest(),size,len(files))==tuple(receipt[field][k] for k in ('sha256','byteCount','fileCount')),'Checked-out '+directory+' differs from measured inputs')
    for library in receipt['dependencies']:
        check(hashed(repo/library['path'])==library['sha256'],'Runtime dependency '+library['path'])
    incorrect=paired(repo,e,h)
    refs,groups=reference_graph(repo,e,h)
    ranking(e,h,incorrect,refs,groups)
    synthetic(repo,e,h)
    five_stage(e,h)
    print(f"Verified {h['measured']:,} student pairs, {h['correctPools']['pairs']:,} reference pairs, {h['nearest']['comparisons']:,} rank scores and {h['synthetic']['trials']:,} timed synthetic observations for {h['source']['commit']}.")

if __name__=='__main__':
    main()
