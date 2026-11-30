"""Enumerate the enrolled population, including known cross-edition controls and every possibly affected reference."""
import argparse
import collections
import csv
import gzip
import hashlib
import json
from pathlib import Path

from shared import digest, read, require, write_json


def table(path):
    with path.open() as f:
        return list(csv.DictReader(f, delimiter="\t"))


class Corpus:
    def __init__(self, native, work):
        self.native = native
        manifest = native / "cohort-manifest.json"
        if not manifest.is_file():
            manifest = native / "manifest.json"
        self.enroll = read(work / "enrollment.json")
        require(digest(manifest) == self.enroll["cohortManifestSha256"], "cohort manifest digest")
        self.meta = read(manifest)
        require(digest(native / "fresh-ranking-scores.jsonl.gz") == self.enroll["v46ScoresSha256"], "fresh ranking vectors")
        require(digest(native / "score-binding.json") == self.enroll["v46BindingSha256"], "fresh score binding")
        self.binding = read(native / "score-binding.json")
        require(digest(native / "score-changes.tsv") == self.binding["scoreChangesSha256"], "historical changes")
        for name in ("source-catalog.tsv", "reference-catalog.tsv"):
            require(digest(native / name) == self.meta["supportingFiles"][name], name)
        src = table(native / "source-catalog.tsv")
        self.students = {row["source"]:(row["studentPredicate"],row["sourceSha256"]) for row in src if row["status"] != "CORRECT"}
        self.source_hashes = {row["source"]:row["sourceSha256"] for row in src}
        self.refs = {int(r["referenceId"]):(r["source"],r["predicate"],r["sourceSha256"]) for r in table(native / "reference-catalog.tsv")}
        require((len(self.students),len(self.refs),len(self.source_hashes)) == (42386,4496,46701), "enrolled endpoint counts")
        self.historical = {(r["shard"],int(r["ordinal"])) for r in table(native / "score-changes.tsv")}
        require(len(self.historical) == 60, "historical changes")
        pools = set()
        self.pool_controls = set()
        for s in self.meta["shards"]:
            group = "/".join(s["pool"])
            if group not in pools:
                ordinal = int.from_bytes(hashlib.sha256(group.encode()).digest()[:4],"big") % s["rows"]
                self.pool_controls.add((s["id"],ordinal))
                pools.add(group)
        require(len(pools) == 181 and len(self.pool_controls | self.historical) == 241, "control selection")

    def chunks(self):
        combined = hashlib.sha256()
        with gzip.open(self.native / "fresh-ranking-scores.jsonl.gz", "rt") as fresh:
            for s in self.meta["shards"]:
                rows = []
                chunk = hashlib.sha256()
                for _ in range(s["submissions"]):
                    sub,ids,fast,cert = json.loads(next(fresh))
                    require(len(set(ids)) == len(ids) and len(ids) > 0, "reference identities")
                    pred,sha = self.students[sub]
                    for rid,f,c in zip(ids,fast,cert,strict=True):
                        reference,rpred,rsha = self.refs[rid]
                        fields = ("paid",sub,pred,sha,reference,rpred,rsha,str(f))
                        if f != c:
                            fields += (str(c),)
                        raw = ("\t".join(fields) + "\n").encode()
                        chunk.update(raw)
                        combined.update(raw)
                        rows.append((sub,pred,sha,rid,reference,rpred,rsha,f,c,raw))
                require(len(rows) == s["rows"] and chunk.hexdigest() == s["sha256"], ("selector rows",s["id"]))
                yield s,rows
            require(not fresh.readline() and combined.hexdigest() == self.meta["combinedInputsSha256"], "combined selector identity")

    def validate_sources(self,dataset):
        for path,h in self.source_hashes.items():
            require(digest(dataset / path) == h, "source module " + path)
        for path,pred,h in self.refs.values():
            require(self.source_hashes[path] == h, ("reference source",path,pred))


def reference_views(path,corpus):
    result = {}
    counts = collections.Counter()
    for row in table(path):
        rid = int(row["referenceId"])
        require(rid not in result and (row["path"],row["predicate"],row["sha256"]) == corpus.refs[rid], ("right endpoint",rid))
        flags = {}
        for side in ("original","comparison","certified"):
            n,w,d = (int(row[side+key]) for key in ("Phases","Width","Dependency"))
            require(n >= 0 and d in (0,1) and ((n==1 and w>=0) or (n!=1 and w==-1 and d==0)), ("preparation view",rid,side))
            eligible = n==1 and w>6 and d==1
            flags[side]=(n,eligible)
            counts[side+"MaxFlatWidth"] = max(counts[side+"MaxFlatWidth"],w)
            counts[side+"Flat"] += n==1
            counts[side+"FlatWithDependency"] += n==1 and d==1
            counts[side+"FlatWide"] += n==1 and w>6
            counts[side+"FlatWideWithDependency"] += eligible
            counts[side+"MultiplePhases"] += n>1
        counts["certifiedFlatFromMultipleOriginalPhases"] += flags["original"][0]>1 and flags["certified"][0]==1
        fast = flags["original"][0] == flags["comparison"][0] == 1 and (flags["original"][1] or flags["comparison"][1])
        cert = flags["certified"][1]
        require(row["fastCandidate"] == str(fast).lower() and row["certifiedCandidate"] == str(cert).lower(), ("membership",rid))
        result[rid]=(fast,cert)
    require(result.keys()==corpus.refs.keys(), "complete right endpoint coverage")
    return result, counts


def selections(spec,ordinal,rid,corpus,refs):
    name = spec["id"]
    key = (name,ordinal)
    reasons = []
    if int(name[6:]) <= 4:
        reasons.append("original-direct")
    if any(refs[rid]):
        reasons.append("candidate")
    if key in corpus.pool_controls:
        reasons.append("pool-control")
    if key in corpus.historical:
        reasons.append("historical-score-change")
    return reasons


def make_plan(native,work,views,target,all_direct=False):
    corpus = Corpus(native,work)
    refs,refcounts = reference_views(views,corpus)
    allcounts = collections.Counter()
    target.mkdir(parents=True,exist_ok=True)
    (target/"jobs").mkdir(exist_ok=True)
    (target/"results").mkdir(exist_ok=True)
    plan = []
    for s,rows in corpus.chunks():
        selected = bytearray()
        n = 0
        for ordinal,row in enumerate(rows):
            rid = row[3]
            reasons = selections(s,ordinal,rid,corpus,refs)
            allcounts["population"]+=1
            for reason in reasons:
                allcounts[reason]+=1
            allcounts["directUnique"]+=bool(reasons)
            allcounts["excludedWithoutRescoring"]+=not reasons
            required = reasons and (all_direct or "original-direct" not in reasons)
            if required:
                n+=1
                selected.extend(row[-1])
        if selected:
            dest = target/"jobs"/(s["id"]+".tsv")
            dest.write_bytes(selected)
            plan.append((s["id"],"/".join(s["pool"]),dest.resolve(),digest(dest),n))
    (target/"plan.tsv").write_text("".join("\t".join(map(str,r))+"\n" for r in plan))
    result = {"naturalRows":dict(allcounts),"referenceCounts":dict(refcounts),"selectedJobRows":sum(x[-1] for x in plan),"selectedShards":len(plan),"allDirect":all_direct}
    write_json(target/"plan-summary.json",result)
    print(json.dumps(result,sort_keys=True))


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("native",type=Path)
    p.add_argument("work",type=Path,help="directory with enrollment.json")
    p.add_argument("views",type=Path)
    p.add_argument("target",type=Path)
    p.add_argument("--all-direct",action="store_true",help="include the five contiguous direct-score shards")
    a=p.parse_args()
    make_plan(a.native,a.work,a.views,a.target,a.all_direct)
