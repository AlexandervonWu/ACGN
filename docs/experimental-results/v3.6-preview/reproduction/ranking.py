"""Recount the complete scalar ledger against its exact endpoint assignment and all delta rows."""
from itertools import zip_longest
from collections import defaultdict
from common import BASE, check, read, rows, sha


def identity(root):
    r = read(root/"run-receipt.json")
    check(r["status"]=="complete" and r["fullManifestVerified"] is True, "Incomplete run receipt")
    return {"commit":r["git"]["commit"], "runId":r["runId"], "jarSha256":r["experimentJar"]["sha256"]}


def recount(prior, current, delta):
    ref = "inputs/references.jsonl.gz"
    check(sha(current/ref)==BASE[ref], "Reference catalog changed")
    catalog = defaultdict(list)
    all_ids = set()
    for r in rows(current/ref):
        i = r["id"]
        check(type(i) is int and i not in all_ids,"Duplicate reference ID")
        catalog[tuple(r["group"])].append(i)
        all_ids.add(i)
    check(len(all_ids)==4496 and len(catalog)==181,"Incomplete reference catalog")
    for group in catalog.values():
        group.sort()
    paths = {}
    for r in rows(current/"paired-comparisons.jsonl.gz"):
        if r["status"]!="CORRECT":
            path = r["path"]
            check(path not in paths, "Duplicate incorrect submission")
            paths[path] = (path.split("/")[0], r["left"])
    counts = dict(comparisons=0, submissions=0, changedScores=0, submissionsWithChangedScores=0,
                  changedBestScore=0, changedNearestReferenceSets=0)
    ledger = "ranking-scores.jsonl.gz"
    changes = rows(delta)
    previous_path = ""
    for old, new in zip_longest(rows(prior/ledger),rows(current/ledger)):
        check(old and new and len(old)==len(new)==4, "Unequal or malformed score ledgers")
        p, ids, fast, cert = new
        old_path, old_ids, before, old_cert = old
        check(previous_path < p and old_path == p, f"Endpoint order differs: {p}")
        previous_path = p
        expected = catalog[paths.pop(p)]
        check(all(type(i) is int for i in (*ids,*old_ids)) and ids==old_ids==sorted(set(ids)) and set(ids).issubset(expected) and len(ids)>0 and len(fast)==len(before)==len(ids),f"Reference enrollment mismatch: {p}")
        check(fast==cert and before==old_cert and all(type(x) is int and x>0 for x in (*fast,*cert,*before,*old_cert)),f"Engine score disagreement: {p}")
        counts["submissions"] += 1
        counts["comparisons"] += len(ids)
        diffs = [[k,x,y] for k,x,y in zip(ids,before,fast) if x!=y]
        if diffs:
            check(next(changes,None)=={"path":p,"changes":diffs},f"Incorrect delta row: {p}")
            counts["changedScores"] += len(diffs)
            counts["submissionsWithChangedScores"] += 1
            a,b = min(before),min(fast)
            counts["changedBestScore"] += a!=b
            counts["changedNearestReferenceSets"] += [i for i,x in zip(ids,before) if x==a]!=[i for i,x in zip(ids,fast) if x==b]
    check(not paths and next(changes,None) is None, "Incomplete ranking enrollment or trailing delta")
    check(counts["comparisons"]==1894168 and counts["submissions"]==42386, "Wrong ranking denominator")
    return counts


def compare_scores(prior, current, comparisons):
    for n, digest in BASE.items():
        check(sha(prior/n)==digest, "Baseline hash mismatch: "+n)
    ledger="ranking-scores.jsonl.gz"
    ref="inputs/references.jsonl.gz"
    delta=comparisons/"ranking-score-changes.jsonl"
    counts=recount(prior,current,delta)
    report=read(comparisons/"ranking.json")
    expected = dict(counts, prior=identity(prior), current=identity(current), status="VERIFIED",
                    exhaustiveNativeRankingReplay="NOT_RUN", changesSha256=sha(delta),
                    priorScoresSha256=sha(prior/ledger), currentScoresSha256=sha(current/ledger),
                    referenceCatalogSha256=BASE[ref], natural=read(comparisons/"summary.json"))
    check(report==expected, "v3.5 comparison receipt differs from independently recounted values")
    for key, name, size in (("students","paired-comparisons.jsonl.gz",61598),("references","correct-pool-pairs.jsonl.gz",132032),("ablation","ablation-distances.csv.gz",61598)):
        entry=expected["natural"][key]
        file=comparisons/(key+"-changes.jsonl.gz")
        check(entry["compared"]==size and sha(prior/name)==entry["beforeSha256"] and sha(current/name)==entry["afterSha256"] and sha(file)==entry["changesSha256"] and sum(1 for _ in rows(file))==entry["changedPairs"], "Natural comparison receipt differs: "+key)
    return counts
