"""Derive release headline measurements from the completed supervised run."""
import csv
import gzip
import hashlib
import itertools
import json
import statistics
import sys
from collections import Counter, defaultdict
from pathlib import Path

ARMS = ("raw-egraph", "raw-egraph-debruijn", "java-egglog", "java-egglog-debruijn",
        "slotted-egraph", "canonical", "typed-slotted-port-egraph")
FAST, CERT = ARMS[-2:]


def json_file(path):
    return json.loads(path.read_text())


def read_csv(path):
    with path.open(newline="") as stream:
        return list(csv.DictReader(stream))


def json_rows(path, section):
    with path.open() as stream:
        for line in stream:
            if line.strip() == f'"{section}": [':
                break
        else:
            raise ValueError(f"Missing {section} in {path}")
        for line in stream:
            if line.strip().startswith("]"):
                return
            if line.startswith("    {"):
                fields = [line]
                for field in stream:
                    fields.append(field)
                    if field.startswith("    }"):
                        break
                yield json.loads("".join(fields).strip().rstrip(","))
        raise ValueError(f"Unterminated array in {path}")


def summary_field(path, last=False):
    with path.open("rb") as f:
        if last:
            f.seek(max(0,path.stat().st_size - 2**22))
        text=f.read(2**22).decode(errors="replace")
    return json.JSONDecoder().raw_decode(text.split('\n  "summary": ',1)[1])[0]


def mapping(rows, key):
    result = {}
    for row in rows:
        identity = key(row)
        if identity in result:
            raise ValueError(f"Duplicate row: {identity}")
        result[identity] = row
    return result


def summarize_batch(repo, run, out):
    manifest = json_file(run / "run-manifest.json")
    assert manifest["status"] == "complete" and manifest["git"]["dirty"] is False
    batch = run / "distance_results/diagnostic-operations-distances.json"
    ablation = run / "egraph_ablation"
    rows = mapping(read_csv(ablation / FAST / "pairs.csv"), lambda r: r["relativePath"])
    with gzip.open(repo / "docs/experimental-results/2026-11-21-studies/measurements/natural-ablation/pair-distances.csv.gz",
                   "rt", newline="") as stream:
        history = mapping(csv.DictReader(stream), lambda r: r["relativePath"])
    assert rows.keys() == history.keys() and len(rows) == 61598
    original = {p for p, row in history.items() if int(row["slotted-egraph"]) == 0}
    previous = {p for p, row in history.items() if int(row[FAST]) == 0}
    assert len(original) == 2228 and len(previous) == 4413
    original_missing = sorted(original - previous)
    observed, zeros, scoped_gains = set(), set(), set()
    stats, rules = Counter(), Counter()
    arm_stats, max_file_wall = {}, {}
    with gzip.open(out / "paired-comparisons.jsonl.gz", "wt") as stream, gzip.open(out / "paired-native-replays.csv.gz","wt",newline="") as replay_stream:
        replay=csv.writer(replay_stream)
        replay.writerow(["path","leftPredicate","rightPredicate","fastDistance","certifiedDistance","nativeOperationStatus","nativeOperationReason"])
        for row in json_rows(batch, "results"):
            path = row["relativePath"]
            assert path not in observed
            observed.add(path)
            base = rows[path]
            distance = row["distance"]
            identity = ("leftPredicate", "rightPredicate")
            assert row["success"] and row["nativeOperationStatus"] == "MATCHED"
            assert all(row[k] == base[k] for k in identity)
            replay.writerow([path,row["leftPredicate"],row["rightPredicate"],row["legacyCanonicalDistance"],distance,row["nativeOperationStatus"],row["nativeOperationReason"]])
            assert distance == row["legacyCanonicalDistance"] == int(base["distance"])
            if distance == 0:
                assert base["status"] == "CORRECT"
                zeros.add(path)
            decisions = row.get("commandComparisons", ())
            stats["eligibleWithCommand"] += bool(decisions)
            stats["commandsEvaluated"] += len(decisions)
            hits = [d for d in decisions if d["basis"] == "FIXED_COMMAND_RULE"]
            if hits:
                assert base["status"] == "CORRECT"
                stats["matchedPaths"] += 1
                for decision in hits:
                    assert decision["native"] == "UNSAT" and decision["comparisonDistance"] == 0
                    rules.update(decision["rules"])
                    stats["matchedCommands"] += 1
                if distance:
                    scoped_gains.add(path)
            entry = dict(path=path, status=base["status"], distance=distance,
                         rawAstDistance=row["rawAstTreeDistance"], left=base["leftPredicate"],
                         right=base["rightPredicate"], decisions=list(decisions))
            stream.write(json.dumps(entry, separators=(",", ":")) + "\n")
    actual_corpus = {f.relative_to(repo/"classified-data").as_posix() for f in (repo/"classified-data").rglob("*.als")}
    assert len(actual_corpus) == 66080 and observed == rows.keys()
    skips = actual_corpus - observed
    independently_skipped = mapping(read_csv(run / "alloy4fun-augmented/ast_identical_predicate_pairs.csv"),
                                    lambda row:row["relativePath"])
    assert len(skips)==4482 and skips==independently_skipped.keys()
    (out / "ast-identical-paths.txt").write_text("\n".join(sorted(skips)) + "\n")
    zeros_by_arm = {}
    columns_by_arm = {}
    for engine in ARMS:
        arm = mapping(read_csv(ablation / engine / "pairs.csv"), lambda r: r["relativePath"])
        assert arm.keys() == rows.keys()
        max_file_wall[engine] = max(int(row["totalNanos"]) for row in arm.values()) / 10**9
        zeros_by_arm[engine] = set()
        columns_by_arm[engine] = {}
        for path, row in arm.items():
            assert row["success"] == "true" and all(row[k] == rows[path][k] for k in (*identity, "status"))
            d = int(row["distance"])
            columns_by_arm[engine][path] = d
            assert (d == 0) == (row["equivalent"] == "true")
            if d == 0:
                assert row["status"] == "CORRECT"
                zeros_by_arm[engine].add(path)
    assert columns_by_arm[FAST] == columns_by_arm[CERT]
    assert original <= zeros_by_arm["slotted-egraph"] and zeros_by_arm["slotted-egraph"] < zeros
    assert zeros == zeros_by_arm[FAST] == zeros_by_arm[CERT] and previous <= zeros
    assert not scoped_gains & zeros
    count = Counter(row["status"] for row in rows.values())
    soundness = json_file(ablation / "semantic_soundness.json")
    claims = mapping(soundness["checks"], lambda r:r["relativePath"])
    assert claims.keys() == set.union(*zeros_by_arm.values())
    assert all(r["outcome"] == "NO_COUNTEREXAMPLE" and not r.get("error") for r in claims.values())
    assert len(soundness["targetedProbes"]) == 4 and all(
        p["alloyCounterexample"] and not any(p["mergedByEngine"].values()) and not p.get("error")
        for p in soundness["targetedProbes"])
    comparison = json_file(ablation / "comparison.json")
    assert comparison["slottedZeroCoverage"]["status"] == "PASSED"
    for arm in comparison["runs"]:
        engine=arm["engine"]
        arm_stats[engine]=dict(arm, maxFileWallSeconds=max_file_wall[engine])
    assert sorted(original_missing)==sorted(r["path"] for r in json_file(
        repo/"docs/experimental-results/2026-11-26/comparison.json")["historicalLosses"])
    paired_summary=summary_field(batch,last=True)
    cap_dir=run/"capability_benchmark"
    cap=json_file(cap_dir/"results.json")
    assert cap["pairCount"]==5500 and len(cap["families"])==11
    assert all(f["arms"][a]["zero"]==500 for f in cap["families"] for a in (FAST,CERT))
    cap_sound=json_file(cap_dir/"soundness.json")
    slots=json_file(run/"slot-typing-natural/comparison.json")
    assert len(slots["runs"])==2
    for arm in slots["runs"]:
        slot_engine = arm["engine"]
        slot_rows = mapping(read_csv(run / "slot-typing-natural" / slot_engine / "pairs.csv"), lambda r:r["relativePath"])
        assert slot_rows.keys() == rows.keys() and all(r["success"] == "true" for r in slot_rows.values())
        slot_zeros = {path for path, r in slot_rows.items() if r["distance"] == "0"}
        assert original <= slot_zeros and arm["equivalentPairs"] == len(slot_zeros) and arm["incorrectEquivalentPairs"] == 0
        assert all(rows[path]["status"] == "CORRECT" for path in slot_zeros)
        if slot_engine == "slotted-egraph":
            assert slot_zeros == zeros_by_arm[slot_engine]
    (out/"capability.json").write_text(json.dumps(cap,sort_keys=True,indent=2)+"\n")
    (out/"bounded-capability-checks.json").write_text(json.dumps(cap_sound,sort_keys=True,indent=2)+"\n")
    with gzip.open(out/"bounded-natural-checks.json.gz","wt") as stream:
        json.dump(soundness,stream,sort_keys=True,separators=(",",":"))
    (out/"natural-slot-typing.json").write_text(json.dumps(slots,sort_keys=True,indent=2)+"\n")
    with gzip.open(out / "ablation-distances.csv.gz","wt",newline="") as stream:
        writer=csv.writer(stream)
        writer.writerow(("path","status","left","right",*ARMS))
        for path in sorted(rows):
            row=rows[path]
            writer.writerow((path,row["status"],row["leftPredicate"],row["rightPredicate"],
                             *(columns_by_arm[a][path] for a in ARMS)))
    return {"statuses":dict(count),"protocol":manifest["configuration"], "source":manifest["git"], "runId":manifest["runId"],
            "identitySha256":manifest["identitySha256"], "dataset":manifest["dataset"],
            "runtime":manifest["runtime"], "provenance": manifest["experimentJar"],
            "measured":len(rows),"astIdentical":len(skips),"correct":count["CORRECT"],
            "incorrect":len(rows)-count["CORRECT"], "structuralZeros":len(zeros),
            "restoredSlottedPaths":original_missing,
            "additionalStructuralZerosVersusV31":len(zeros-previous),
            "additionalStructuralZerosVersusSlotted":len(zeros-original),
            "naturalSemanticClaims":len(claims),"rejectedProbes":len(soundness["targetedProbes"]),
            "command":dict(stats, ruleCommandHits=dict(rules), additionalCorrectPairs=len(scoped_gains)),
            "armZeroCounts":{engine:len(paths) for engine,paths in zeros_by_arm.items()},
            "armStats":arm_stats,"pairedSummary":paired_summary,
            "capabilityPairs":cap["pairCount"],"capabilityBoundedChecks":len(cap_sound["checks"])}


def components(nodes, edges):
    parent = {node: node for node in nodes}
    def find(node):
        while parent[node] != node:
            node = parent[node]
        return node
    for left, right in edges:
        parent[find(left)] = find(right)
    return {node:find(node) for node in nodes}


def summarize_pools(repo, run, out):
    augmented = run / "alloy4fun-augmented"
    counts = json_file(augmented / "default_correct_pool_counts.json")
    groups = mapping(counts["pools"], lambda p:(p["questionSet"],p["invariantId"]))
    decisions = defaultdict(dict)
    rules = Counter()
    combined_parts = {}
    with (augmented / "default_correct_pool_equivalences.jsonl").open() as source, gzip.open(
            out / "correct-pool-pairs.jsonl.gz", "wt") as output:
        for line in source:
            row = json.loads(line)
            group = (row["questionSet"], row["invariantId"])
            endpoints = tuple(sorted((row[p+"Source"],row[p]) for p in ("left","right")))
            assert group in groups and endpoints[0] != endpoints[1] and endpoints not in decisions[group]
            match = row["scopeStatus"] == "FIXED_COMMAND_RULE"
            assert row["equivalent"] == (row["structuralZero"] or match)
            if match:
                assert row["native"] == "UNSAT" and row["rules"]
                rules.update(row["rules"])
            decisions[group][endpoints] = row
            output.write(line)
    with (out / "correct-pools.csv").open("w",newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(counts["pools"][0]))
        writer.writeheader()
        for group, record in sorted(groups.items()):
            rows = decisions[group]
            nodes = set(itertools.chain.from_iterable(rows))
            n = record["references"]
            assert n*(n-1)//2 == len(rows) == record["pairs"]
            if n > 1:
                assert len(nodes) == n
                structural = len(set(components(nodes,[k for k,v in rows.items() if v["structuralZero"]]).values()))
                combined_parts[group] = components(nodes,[k for k,v in rows.items() if v["equivalent"]])
                combined = len(set(combined_parts[group].values()))
                assert structural == record["structuralClasses"]
            else:
                combined = n
            unavailable = sum(r["scopeStatus"]=="NO_COMMON_COMMAND" for r in rows.values())
            matches = sum(r["scopeStatus"]=="FIXED_COMMAND_RULE" for r in rows.values())
            assert unavailable==record["noCommonCommand"] and matches==record["ruleMatches"]
            assert (None if unavailable else combined)==record["commandScopedComponents"]
            writer.writerow(record)
    assert len(groups)==181
    assert sum(g["references"] for g in groups.values())==4496
    assert sum(g["pairs"] for g in groups.values())==132032
    base = repo/"docs/experimental-results/2026-11-25"
    with gzip.open(base/"references.jsonl.gz","rt") as stream:
        refs = mapping(map(json.loads,stream),lambda r:str(r["id"]))
    historical_sat = 0
    earlier_zeros = 0
    historical_gains = 0
    historical_losses = []
    historical_matches = 0
    with gzip.open(base/"pairs.csv.gz","rt",newline="") as stream:
        for old in csv.DictReader(stream):
            left,right=(refs[old[side]] for side in ("left","right"))
            group=tuple(left["group"])
            pair=tuple(sorted((end["source"],end["name"]) for end in (left,right)))
            decision=decisions[group][pair]
            if old["baseline_zero"] == "1":
                earlier_zeros+=1
                if not decision["structuralZero"]:
                    historical_losses.append({"leftSource":left["source"],"leftPredicate":left["operator"],
                        "rightSource":right["source"],"rightPredicate":right["operator"],"group":group})
            elif decision["structuralZero"]:
                historical_gains+=1
            if old["native"] == "SAT":
                assert combined_parts[group][pair[0]] != combined_parts[group][pair[1]]
                historical_sat+=1
            expected=set(filter(None,old["forward"].split("|")))
            if expected:
                assert decision["scopeStatus"]=="FIXED_COMMAND_RULE"
                assert expected==set(decision["rules"])==set(old["reverse"].split("|"))
                historical_matches+=1
    assert historical_sat==105 and earlier_zeros==11882 and historical_matches==1234
    assert not historical_losses, historical_losses
    (out/"changed-v31-pool-zeros.json").write_text(json.dumps(historical_losses,indent=2)+"\n")
    return {"groups":len(groups), "references":4496,"historicalNativeCounterexamplesKeptSeparate":historical_sat,
            "v31StructuralZerosRetained":earlier_zeros-len(historical_losses),
            "v31StructuralZerosLost":len(historical_losses),"v31StructuralZerosGained":historical_gains,
            "v32ScopedRuleMatchesRetained":historical_matches,"pairs":132032,
            "structuralClasses":counts["structuralClasses"],
            "commandScopedComponents":counts["commandScopedComponents"],
            "poolsWithMissingContext":sum(g["noCommonCommand"]>0 for g in groups.values()),
            "pairsWithMissingContext":sum(g["noCommonCommand"] for g in groups.values()),
            "matches":sum(g["ruleMatches"] for g in groups.values()), "rulePairHits":dict(rules),
            "structuralZeros":sum(v["structuralZero"] for g in decisions.values() for v in g.values())}


def summarize_nearest(repo, run, out):
    with gzip.open(repo / "docs/experimental-results/2026-11-25/references.jsonl.gz", "rt") as registry:
        refs = {(r["source"],r["name"]):r["id"] for r in map(json.loads,registry)}
    assert len(refs) == 4496 and len(set(refs.values())) == 4496
    augmented = run / "alloy4fun-augmented"
    columns = ["levenshteinDistance","rawAstDistance","canonicalDistance","legacyCanonicalDistance"]
    seen = set()
    distances = {name:[] for name in columns}
    comparisons = 0
    ranking_disagreements = 0
    relative = {name:Counter() for name in columns}
    with gzip.open(out / "nearest-distances.csv.gz", "wt",newline="") as stream, gzip.open(out / "ranking-scores.jsonl.gz", "wt",compresslevel=6) as paid:
        writer=csv.writer(stream)
        writer.writerow(("path",*columns))
        for row in json_rows(augmented / "index.json", "incorrectNearest"):
            path = row["relativePath"]
            assert path not in seen
            seen.add(path)
            keys=("levenshtein","rawAst","canonical","legacyCanonical")
            ranks=[row[key+"Ranking"] for key in keys]
            assert len({len(rank) for rank in ranks}) == 1 and ranks[0]
            actual=[min(r["distance"] for r in rank) for rank in ranks]
            assert actual[2] == actual[3] > 0
            cert = mapping(ranks[2], lambda r:(r["referenceSource"],r["referenceName"]))
            fast = mapping(ranks[3], lambda r:(r["referenceSource"],r["referenceName"]))
            assert cert.keys()==fast.keys()
            ranking_disagreements += sum(r["distance"]!=fast[k]["distance"] for k,r in cert.items())
            ordered = sorted((refs[k],fast[k]["distance"],cert[k]["distance"]) for k in cert)
            ids, a, b = zip(*ordered)
            paid.write(json.dumps([path,ids,a,b],separators=(",",":"))+"\n")
            for key, measured in zip(columns,actual):
                distances[key].append(measured)
                size = row[key.replace('Distance','Size')]
                for radius in (5,10,20,50):
                    relative[key][radius] += 100*measured <= radius*size
            comparisons += len(ranks[0])
            writer.writerow((path,*actual))
    totals=summary_field(augmented / "index.json")
    assert len(seen) == totals["incorrectModels"] == 42386
    assert ranking_disagreements==0
    assert comparisons==1894168
    return {"submissions":len(seen),"comparisons":comparisons,"augmenterSummary":totals,
            "numericRankingDisagreements":ranking_disagreements,
            "means":{k:statistics.mean(v) for k,v in distances.items()},
            "relativeCoverage":{k:dict(v) for k,v in relative.items()},
            "coverage":{k:{r:sum(d<=r for d in v) for r in (1,2,5,10)} for k,v in distances.items()}}


def main():
    repo, run, output = map(Path,sys.argv[1:])
    output.mkdir(parents=True,exist_ok=True)
    headline=summarize_batch(repo,run,output)
    headline["correctPools"]=summarize_pools(repo,run,output)
    headline["nearest"]=summarize_nearest(repo,run,output)
    for path in sorted(output.iterdir()):
        print(path.name, path.stat().st_size)
    (output/"headlines.json").write_text(json.dumps(headline,indent=2,sort_keys=True)+"\n")


if __name__ == "__main__":
    main()
