"""Repeat the endpoint census and both production scalar calls for every directly measured row."""
import argparse
import csv
import gzip
import json
import shutil
import subprocess
from pathlib import Path
from shared import digest, read, require, stream_digest
import report
import scope


def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ("native","dataset","libraries","v45_jar","v46_jar","out"):
        p.add_argument(name,type=Path)
    cfg=p.parse_args()
    args={k:v.resolve() for k,v in vars(cfg).items()}
    origin=Path(__file__).resolve().parent
    out=args["out"]
    require(not out.exists() or not list(out.iterdir()),"recompute output directory must be empty")
    for name in ("gate/classes","gate/controls","tmp"):
        (out/name).mkdir(parents=True,exist_ok=True)
    shutil.copyfile(origin/"enrollment.json",out/"enrollment.json")
    shutil.copyfile(origin/"controls/binder.als",out/"gate/controls/binder.als")
    enroll=read(origin/"enrollment.json")
    for kind in ("v45","v46"):
        require(digest(args[kind+"_jar"])==enroll[kind+"Jar"],kind+" JAR digest")
    with (origin/"libraries.sha256").open() as stream:
        recorded={name.removeprefix("./"):sha for line in stream for sha,name in [line.rstrip("\n").split("  ",1)]}
    actual={str(path.relative_to(args["libraries"])):digest(path) for path in args["libraries"].rglob("*.jar")}
    require(actual==recorded,"vendored library inventory")
    run=lambda cmd:subprocess.run(list(map(str,cmd)),check=True)
    classes=out/"gate/classes"
    run(["javac","-J-Xmx160m","--release","17","-encoding","UTF-8","-cp",str(args["v45_jar"])+":"+str(args["libraries"]/"*"),"-d",classes,origin/"ScalarRanking.java",origin/"ReferenceGate.java"])
    version={
        "v45":("typed-fast-distance-v45-dependent-range-edits","certified-fast-rewrite-repair-distance-v30-dependent-range-edits"),
        "v46":("typed-fast-distance-v46-source-ordered-wide-binders","certified-fast-rewrite-repair-distance-v31-source-ordered-wide-binders")}
    def java(edition,cls,*tail):
        cp=":".join(map(str,(classes,args[edition+"_jar"],args["libraries"]/"*")))
        run(["java","-Xms35m","-Xmx480m","-XX:ActiveProcessorCount=1","-XX:+UseSerialGC","-Djava.io.tmpdir="+str(out/"tmp"),"-cp",cp,"is.fivefivefive.CanDis."+cls,*tail])
    for edition in version:
        java(edition,"ReferenceGate",enroll[edition+"Jar"],*version[edition],"control",out/"gate/controls/binder.als",out/("gate/controls/"+edition+".tsv"))
        require(digest(out/("gate/controls/"+edition+".tsv"))==digest(origin/("controls/"+edition+".tsv")),"synthetic controls")
    views=out/"gate/reference-views.tsv"
    java("v45","ReferenceGate",enroll["v45Jar"],*version["v45"],"census",args["dataset"],views,args["native"]/"reference-catalog.tsv")
    require(digest(views)==digest(origin/"reference-views.tsv"),"endpoint preparation and eligibility")
    target=out/"gate/targeted"
    scope.make_plan(args["native"],out,views,target,all_direct=True)
    java("v45","ScalarRanking",args["dataset"],target/"results",args["native"]/"reference-catalog.tsv",target/"plan.tsv",enroll["v45Jar"],*version["v45"])
    report.collect(out,args["native"],combined_dir=target/"results")
    new=out/"gate/direct-observations.tsv.gz"
    with gzip.open(new,"rb") as a,gzip.open(origin/"direct-observations.tsv.gz","rb") as b:
        require(stream_digest(a)==stream_digest(b),"direct observed scalar outputs")
    print(json.dumps({"status":"MATCHED","referenceViews":digest(views),"measuredComparisons":read(target/"plan-summary.json")["selectedJobRows"]}))


if __name__=="__main__":
    main()
