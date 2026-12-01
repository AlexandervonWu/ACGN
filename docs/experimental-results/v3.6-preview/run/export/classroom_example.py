"""Replay the classroom paper example on the measured release JAR."""
import argparse
import csv
import hashlib
import json
import subprocess
import tempfile
from pathlib import Path


def load(path):
    return json.loads(path.read_bytes())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def need(test, context):
    if not test:
        raise ValueError(context)


def measured(repo, art):
    repo,art=repo.resolve(),art.resolve()
    native=art/"historical-native-controls"
    manifest=load(art/"run-manifest.json")
    jar=art/"build/acgn-experiments.jar"
    arch=repo/"docs/experimental-results/exhaustive-ranking-replay/reference-pool-scores"
    comparator=arch/"PoolScalars.java"
    refs=arch/"reference-catalog.tsv"
    with refs.open() as stream:
        selected={int(r["referenceId"]):r for r in csv.DictReader(stream,delimiter="\t") if r["referenceId"] in {"192","193"}}
    for i,r in selected.items():
        need(r["questionSet"]=="classroom_fol" and r["invariantId"]=="inv6" and r["sourceSha256"]==sha(repo/"classified-data"/r["source"]),f"Classroom identity {i}")
    need(set(selected)=={192,193} and selected[192]["predicate"]=="inv6c" and selected[193]["predicate"]=="inv6","Classroom source selectors")
    control_receipt=load(native/"receipt.json")
    jar_hash=sha(jar)
    need(manifest["status"]=="complete" and manifest["experimentJar"]["sha256"]==control_receipt["jarSha256"]==jar_hash,"Frozen engine")
    options=[row for row in map(json.loads,(native/"verified-controls.jsonl").read_text().splitlines()) if row["pair"]==[192,193]]
    need(len(options)==1 and options[0]["moduleSha256"]==sha(arch/"example.als") and options[0]["native"]=="UNSAT","Original command mismatched")
    classpath=f"{jar}:{repo}/lib/*"
    with tempfile.TemporaryDirectory() as temp:
        tmp=Path(temp)
        subprocess.run(["javac","-J-Xmx180m","-J-XX:ActiveProcessorCount=1","--release","17","-encoding","UTF-8","-cp",classpath,"-d",str(tmp),str(comparator)],check=True)
        jobs,out=tmp/"jobs.tsv",tmp/"scores.tsv"
        jobs.write_text("192\t193\n193\t192\n")
        proc=subprocess.run(["java","-Xmx250m","-XX:ActiveProcessorCount=1","-Dacgn.pool.cache=2","-cp",f"{tmp}:{classpath}","is.fivefivefive.CanDis.PoolScalars",str(repo/"classified-data"),str(refs)],input=f"{jobs}\t{out}\n",capture_output=True,text=True,check=True)
        need(proc.stdout.strip()=="2","Unfinished classroom score batch")
        result=[dict(zip(("sourceId","targetId","fast","certified"),map(int,line.split()))) for line in out.read_text().splitlines()]
    need([(r["sourceId"],r["targetId"]) for r in result]==[(192,193),(193,192)] and all(r["fast"]==r["certified"]>=0 for r in result),"Unverified classroom example")
    return dict(runId=manifest["runId"],commit=manifest["git"]["commit"],jarSha256=jar_hash,driverSha256=sha(comparator),catalogSha256=sha(refs),nativeControlsSha256=sha(native/"verified-controls.jsonl"),originalCommand=options[0],endpoints=list(selected.values()),distances=result)


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo",required=True,type=Path)
    p.add_argument("--artifacts",required=True,type=Path)
    p.add_argument("--out",required=True,type=Path)
    a=p.parse_args()
    summary=measured(a.repo,a.artifacts)
    a.out.write_text(json.dumps(summary,indent=2,sort_keys=True)+"\n")
