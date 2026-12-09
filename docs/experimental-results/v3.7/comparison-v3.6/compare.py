"""Compare two full headline cohorts by source identity and reference assignment."""
import argparse
import csv
import gzip
import json
from collections import Counter, defaultdict
from itertools import zip_longest
from pathlib import Path

def require(condition, message):
    if not condition:
        raise ValueError(message)

def json_rows(path):
    with gzip.open(path, "rt", encoding="utf8") as source:
        for line in source:
            yield json.loads(line)

def aligned(old, new, name):
    for a, b in zip_longest(json_rows(old / name), json_rows(new / name)):
        require(a is not None and b is not None, f"Unequal ledger lengths in {name}")
        yield a, b

def zero_counts(counts, before, after):
    key = ("preservedZero" if after else "lostZero") if before else ("gainedZero" if after else "preservedNonzero")
    counts[key] += 1

def compare(old, new, output):
    output.mkdir(parents=True, exist_ok=False)
    result = {}
    paired = defaultdict(Counter)
    seen = set()
    with gzip.open(output/"student-score-changes.jsonl.gz", "wt", encoding="utf8") as changes:
        for a,b in aligned(old, new, "paired-comparisons.jsonl.gz"):
            p = a["path"]
            require(p not in seen and all(a[k] == b[k] for k in ("path","left","right","rawAstDistance","status")), f"Wrong paired enrollment {p}")
            seen.add(p)
            score = paired["correct" if a["status"] == "CORRECT" else "incorrect"]
            score["total"] += 1
            score["changedScore"] += a["distance"] != b["distance"]
            zero_counts(score, a["distance"] == 0, b["distance"] == 0)
            if a["distance"] != b["distance"]:
                row = dict(path=p, status=a["status"], leftPredicate=a["left"], rightPredicate=a["right"],
                           arm="canonical and typed-slotted-port-egraph", before=a["distance"], after=b["distance"])
                if a["distance"] == 0:
                    row["reviewStatus"] = "REQUIRES_REVIEW"
                print(json.dumps(row), file=changes)
    require(len(seen) == 61598 and paired["incorrect"]["total"] == 42386, "Paired cohort differs")
    result["studentOracle"] = paired
    cases = defaultdict(Counter)
    seen.clear()
    with gzip.open(output/"reference-zero-changes.jsonl.gz", "wt", encoding="utf8") as changes:
        for a,b in aligned(old, new, "correct-pool-pairs.jsonl.gz"):
            ks = ("questionSet","invariantId","left","leftSource","right","rightSource")
            key = tuple(a[k] for k in ks)
            require(key == tuple(b[k] for k in ks) and key not in seen, f"Wrong or duplicate reference pair {key}")
            seen.add(key)
            counts = cases[key[:2]]
            zero_counts(counts, a["structuralZero"], b["structuralZero"])
            if a["structuralZero"] != b["structuralZero"]:
                print(json.dumps([*key,a["structuralZero"],b["structuralZero"]]),file=changes)
    require(len(seen) == 132032, "Reference-pair denominator differs")
    pools = []
    def read_pools(root):
        with (root/"correct-pools.csv").open() as f:
            return {(r["questionSet"],r["invariantId"]):r for r in csv.DictReader(f)}
    aa, bb = read_pools(old), read_pools(new)
    require(aa.keys() == bb.keys() and len(aa) == 181, "Pool assignments differ")
    for key,a in sorted(aa.items()):
        b = bb[key]
        require(a["references"] == b["references"] and a["pairs"] == b["pairs"], f"Changed cohort {key}")
        pools.append(dict(exercise=key[0],invariant=key[1],rawUniqueASTs=int(b["references"]),
                          structuralBefore=int(a["structuralClasses"]),structuralAfter=int(b["structuralClasses"]),
                          scopedBefore=int(a["commandScopedComponents"]),scopedAfter=int(b["commandScopedComponents"]),
                          **{k:cases[key][k] for k in ("preservedZero","lostZero","gainedZero","preservedNonzero")}))
    with (output/"all-invariant-pools.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=pools[0].keys())
        writer.writeheader()
        writer.writerows(pools)
    result["correctReferencePools"] = {k:sum(r[k] for r in pools) for k in pools[0] if k not in ("exercise","invariant")}
    result["correctReferencePools"].update(pools=len(pools),poolsWithStructuralChange=sum(r["structuralBefore"]!=r["structuralAfter"] for r in pools))
    ranking = Counter()
    seen.clear()
    with gzip.open(output/"ranking-score-changes.jsonl.gz","wt",encoding="utf8") as changes:
        for (p,ids,fast,cert),(q,keys,nfast,ncert) in aligned(old,new,"ranking-scores.jsonl.gz"):
            require(p == q and p not in seen and ids == keys == sorted(set(ids)) and len(ids)==len(fast)==len(cert)==len(nfast)==len(ncert),f"Wrong rank identity {p}")
            seen.add(p)
            require(fast==cert,f"Baseline score mismatch for {p}")
            ranking["newEngineDisagreements"] += sum(x!=y for x,y in zip(nfast,ncert))
            diffs = [[i,a,b,c] for i,a,b,c in zip(ids,fast,nfast,ncert) if a!=b or a!=c]
            if diffs: print(json.dumps([p,diffs]),file=changes)
            ranking["total"] += len(ids)
            ranking["changedScores"] += len(diffs)
            ranking["studentsWithChangedScores"] += bool(diffs)
            oldbest,newbest=min(fast),min(nfast)
            ranking["changedBestScore"] += oldbest!=newbest
            ranking["changedNearestReferenceSets"] += [i for i,x in zip(ids,fast) if x==oldbest] != [i for i,x in zip(ids,nfast) if x==newbest]
    require(len(seen)==42386 and ranking["total"]==1894168,"Ranking denominator differs")
    result["ranking"] = dict(students=len(seen),**ranking)
    for label,root in (("before",old),("after",new)):
        receipt=json.loads((root/"run-receipt.json").read_text())
        result[label]=dict(runId=receipt["runId"],commit=receipt["git"]["commit"],jar=receipt["experimentJar"]["sha256"],dataset=receipt["dataset"]["sha256"])
    require(result["before"]["dataset"]==result["after"]["dataset"],"Dataset differs")
    (output/"results.json").write_text(json.dumps(result,indent=2,sort_keys=True)+"\n")

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    for field in ("before","after","output"): p.add_argument(field,type=Path)
    args=p.parse_args()
    compare(args.before,args.after,args.output)
