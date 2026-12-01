"""Collect real native evidence and independently recount its finite enrollments."""
import csv
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile
import supplement_history
from common import COMMIT, JAR, PINS, check, copy, git_blob, read, relative, rows, sha, write

COHORTS = {"original":3876,"wider":384,"neighborhood":720,"natural-138":138,"natural-1725":1725,"range-holdout":128,"six-rotations":40}
JAVA_TESTS = ("NativeOperationComparisonTest","FlatPaidPresentationTest","FlatGroupedMultiplicityTest","TemporalMultiplicityPresentationTest","CrossPhaseDeclarationPresentationTest","GuardedDomainCarriersTest","DependentDeclarationScopeTest","GroupedLocalCoScopeTest","CallOperandReplayTest")
MODULES = ("Phase5SourceRules","TemporalPhaseLocalBinding","PaidDeclarationAlignment","PaidImportedBinding","GuardedDomainProjection","DependentCoScope","DependentCoScopeSelection","DependentCoScopeGaps","DependentCoScopePruning","DependentCoScopeImports")


def compress(paths, dest):
    dest.parent.mkdir(parents=True,exist_ok=True)
    with dest.open("wb") as file, gzip.GzipFile(fileobj=file,mode="wb",filename="",mtime=0,compresslevel=5) as result:
        for p in paths:
            with p.open("rb") as f:
                shutil.copyfileobj(f,result)


def raw_paths(d):
    paths = sorted(d.glob("rows*.jsonl"))
    check(paths, "No raw rows in "+str(d))
    return paths


def key(r):
    return (r["submission"],r["referenceId"]) if "submission" in r else (r["a"],r["b"])


def native_checker(bundle):
    source = bundle/"focused/verify_binder_multiplicity_cohort.py"
    spec = importlib.util.spec_from_file_location("pinned_native_checker",source)
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def source_copy(repo, name, dest):
    dest.parent.mkdir(parents=True,exist_ok=True)
    dest.write_bytes(git_blob(repo,COMMIT,name))


def capture(w, repo, dest):
    p=w/"preview"
    focus=dest/"focused"
    source_copy(repo,"scripts/verify_binder_multiplicity_cohort.py",focus/"verify_binder_multiplicity_cohort.py")
    for n in ("classes.sha256","inputs.sha256","producer.commit"):
        copy(p/"frozen"/n,focus/"build"/n)
    jar=p/"frozen/acgn-experiments.jar"
    check(sha(jar)==JAR, "Wrong focused JAR")
    with zipfile.ZipFile(jar) as archive:
        by_name={n:hashlib.sha256(archive.read(n)).hexdigest() for n in archive.namelist() if n.endswith(".class")}
    expected={s.removeprefix("./"):d for d,s in (line.split("  ",1) for line in (focus/"build/classes.sha256").read_text().splitlines())}
    check(by_name==expected and len(by_name)==1627,"Focused snapshot differs from measured JAR")
    write(focus/"build/class-check.json",dict(commit=COMMIT,jarSha256=JAR,classCount=len(by_name),classListSha256=sha(focus/"build/classes.sha256")))
    stage=p/"focused"
    for item in (sorted(stage.glob("*.log"))+[stage/"timing.tsv",stage/"sources.sha256"]):
        copy(item,focus/"java"/item.name)
    shutil.copytree(stage/"native-receipts",focus/"java/native-receipts")
    for n in ("dependent-graph-oracle","fast-declaration-paths"):
        for item in sorted((stage/n).glob("*.log")):
            copy(item,focus/"java"/n/item.name)
        for name in ("pairs.tsv","endpoints.json"):
            copy(stage/n/name,focus/"java"/n/name)
        compress(raw_paths(stage/n),focus/"java"/n/"rows.jsonl.gz")
    for name in ("result.json","pin-verification.json","smoke.log"):
        copy(p/"runner-gate"/name,focus/"runner"/name)
    copy(p/"local-owner-trace/summary.json",focus/"local-owner-trace.json")
    copy(p/"operation-scan.log",focus/"operation-scan.log")
    release=Path(read(p/"baseline.json")["release"])
    for n in [*COHORTS,"temporal-imports","parameter-audit"]:
        holdout=n in ("range-holdout","six-rotations")
        natural=n.startswith("natural-")
        d=p/n/("candidate" if natural or holdout else "")
        out=focus/n
        compress(raw_paths(d),out/"rows.jsonl.gz")
        if natural:
            compress([p/n/"jobs.jsonl"],out/"jobs.jsonl.gz")
        else:
            for name in ("endpoints.json","pairs.tsv"):
                copy(d/name,out/name)
        if n in COHORTS:
            copy(p/(n+"-comparison.json"),out/"comparison.json")
            for label,old in (("v48",p/"v48"/n/("candidate" if natural or holdout else "")),
                              ("v3.5",p/n/"release" if natural or holdout else release/("wide-"+n))):
                states=[]
                for f in raw_paths(old):
                    for r in rows(f):
                        states.append([*key(r),r["status"],r["fast"],r["certified"]])
                write(out/(label+"-scores.json"),sorted(states))
        else:
            copy(d/"report.json",out/"report.json")
            if n=="parameter-audit":
                for name in ("families.json","ParameterScanProbe.java","provenance.json"):
                    copy(d/name,out/name)
                provenance=read(d/"provenance.json")
                for arm in ("prior","v48"):
                    for historical in ("rows.jsonl","trace-only.jsonl"):
                        name="verified/flat-parameters/"+arm+"/"+historical
                        check(sha(w/name)==provenance[name],"Parameter baseline differs: "+name)
                        compress([w/name],out/arm/(historical+".gz"))
            else:
                source_copy(repo,"scripts/binder-multiplicity/temporal-import-v48.tsv",out/"temporal-import-v48.tsv")
    other=w/"more-graphs/final-preview"
    receipt=read(other/"release-evidence.json")
    copy(other/"release-evidence.json",focus/"supplement/release-evidence.json")
    for n, digest in receipt["evidenceSha256"].items():
        src=other/relative(n)
        check(sha(src)==digest,"Supplement evidence changed: "+n)
        dst=focus/"supplement"/n
        if n.endswith(".jsonl"):
            compress([src],dst.with_suffix(".jsonl.gz"))
        else:
            copy(src,dst)
    shutil.copytree(w/"more-graphs/portable-holdouts", focus/"supplement/reproduction",ignore=shutil.ignore_patterns("__pycache__","*.pyc"))
    for n in ("historical","synthetic"):
        d=w/"auxiliary/preview-definitive"/n
        copy(d/"report.json",focus/"auxiliary"/n/"report.json")
        compress(raw_paths(d),focus/"auxiliary"/n/"rows.jsonl.gz")
    for item in sorted((p/"lean").iterdir()):
        if item.is_file():
            copy(item,dest/"lean"/item.name)
    source_copy(repo,"lean-toolchain",dest/"lean/lean-toolchain")
    for line in (p/"lean/inputs.sha256").read_text().splitlines():
        digest, name=line.split("  ",1)
        source_copy(repo,relative(name),dest/"lean"/name)
        check(sha(dest/"lean"/name)==digest,"Lean source mismatch "+name)


def read_current(d, checker, expected, check_program=True):
    seen={}
    for r in rows(d/"rows.jsonl.gz"):
        k=key(r)
        check(k not in seen and r["version"]==PINS["fast_metric_version"] and r["certifiedVersion"]==PINS["certified_metric_version"],f"Duplicate direction or wrong metric in {d.name}: {k}")
        checker.validate_row(r,None)
        if check_program:
            checker.native_program(k,r)
        seen[k]=r
    if (d/"pairs.tsv").exists():
        enrollment=[tuple(s.split("\t")) for s in (d/"pairs.tsv").read_text().splitlines()]
        endpoints=read(d/"endpoints.json")
        check(all(a in endpoints and b in endpoints for a,b in enrollment),"Missing exact Alloy endpoint")
    else:
        enrollment=[key(x) for x in rows(d/"jobs.jsonl.gz")]
    check(len(seen)==len(enrollment)==expected and seen.keys()==set(enrollment),"Native enrollment differs: "+str(d))
    return seen


def lean(root, compile_again):
    specs=(root/"inputs.sha256").read_text().splitlines()
    names={}
    for line in specs:
        digest,name=line.split("  ",1)
        f=root/relative(name)
        check(sha(f)==digest,"Lean input hash mismatch: "+name)
        names[f.stem]=f
    check(set(names)==set(MODULES) and "version 4.35.0" in (root/"version.txt").read_text(),"Wrong Lean modules or compiler version")
    toolchain=(root/"lean-toolchain").read_text().strip()
    check(toolchain=="leanprover/lean4:v4.35.0","Unexpected Lean toolchain")
    lines=[]
    for m in MODULES:
        text=(root/(m+".log")).read_text()
        check(all(s not in text for s in ("sorryAx","error:","warning:")),"Failed Lean module "+m)
        lines.extend(x for x in text.splitlines() if "depends on axioms" in x)
    check(sorted(lines)==sorted((root/"axioms.txt").read_text().splitlines()),"Lean axiom receipt mismatch")
    if compile_again:
        import os
        with tempfile.TemporaryDirectory() as temp:
            for name in MODULES:
                subprocess.run(["lean","+"+toolchain,"-o",Path(temp)/(name+".olean"),names[name]],cwd=root,env=dict(os.environ,LEAN_PATH=temp),check=True)
    return len(names)


def verify(dest, compile_again=False):
    focus=dest/"focused"
    checker=native_checker(dest)
    frozen=read(focus/"build/class-check.json")
    check(frozen==dict(commit=COMMIT,jarSha256=JAR,classCount=1627,classListSha256=sha(focus/"build/classes.sha256")) and (focus/"build/producer.commit").read_text().strip()==COMMIT,"Focused binary identity mismatch")
    timing=list(csv.DictReader((focus/"java/timing.tsv").read_text().splitlines(),delimiter="\t"))
    check([x["stage"] for x in timing]==["dependencies","compile",*JAVA_TESTS,"dependent-graph-oracle","fast-declaration-paths"] and all(x["status"]=="PASS" and int(x["seconds"])>=0 for x in timing),"Missing focused suite/timing")
    src=(focus/"java/sources.sha256").read_text().splitlines()
    check(len(src)==650 and set(src)<=set((focus/"build/inputs.sha256").read_text().splitlines()),"Focused compiler input drift")
    runner=read(focus/"runner/result.json")
    check(runner["status"]=="VERIFIED" and runner["pins"]["producer_commit"]==COMMIT and runner["pins"]["jar_sha256"]==JAR and sha(focus/"runner/smoke.log")==runner["smokeLogSha256"],"Measured runner gate mismatch")
    for n in ("dependent-graph-oracle","fast-declaration-paths"):
        d=focus/"java"/n
        read_current(d,checker,len((d/"pairs.tsv").read_text().splitlines()))
    result={}
    for n,count in COHORTS.items():
        d=focus/n
        reports=read(d/"comparison.json")
        check({r["baseline"] for r in reports}=={"v48","v3.5"},"Missing prior baseline "+n)
        current=read_current(d,checker,count,check_program=False)
        for r in reports:
            label=r["baseline"]
            past=read(d/(label+"-scores.json"))
            check(len(past)==len(current) and {tuple(z[:2]) for z in past}==current.keys(),"Prior enrollment mismatch "+n)
            h=hashlib.sha256()
            kept=0
            for a,b,status,fast,cert in sorted(past):
                row=current[(a,b)]
                program=checker.native_program((a,b),row)
                if status=="MATCHED":
                    kept+=1
                    check(fast==row["fast"] and cert==row["certified"],"Previously matched scores changed")
                    h.update(program)
            check(r["rows"]==count and r["counts"]["priorMatches"]==kept and r["counts"]["newDisagreements"]==0 and
                  sum(r["transitions"].values())==count and all(k.endswith(" -> MATCHED") for k in r["transitions"]) and
                  not any(r[k] for k in ("changesToPreviousMatches","newUnequalPairs","widened","otherStatuses")) and
                  h.hexdigest()==r["oldMatchedProgramSHA256"]==r["newMatchedProgramSHA256"],"Prior ordered programs changed or incomplete: "+n+" "+label)
        result[n]=count
    for n,count in (("temporal-imports",1094),("parameter-audit",301)):
        d=focus/n
        current=read_current(d,checker,count,check_program=False)
        r=read(d/"report.json")
        if n=="temporal-imports":
            baseline=d/"temporal-import-v48.tsv"
            check(sha(baseline)=="768377cddbfef5375f318fdce4029da08cade524d3b3318d4fa90ccf00443d87","Temporal baseline changed")
            past=list(csv.DictReader(baseline.read_text().splitlines(),delimiter="\t"))
            check(len(past)==count and {(v["source"],v["target"]) for v in past}==current.keys(),"Temporal baseline enrollment changed")
            for v in past:
                k=v["source"],v["target"]
                program=checker.native_program(k,current[k])
                if v["v48_status"]=="MATCHED":
                    checker.validate_row(current[k],list(map(int,v["v48_fast"].split(","))))
                    check(hashlib.sha256(program).hexdigest()==v["v48_program_sha256"],"Temporal prior program changed")
            check(not r["failures"] and sum(f["matched"] for f in r["families"].values())==1094 and sum(f["preservedMatches"] for f in r["families"].values())==720,"Temporal prior-match receipt failed")
        else:
            families=read(d/"families.json")
            for group,members in families.items():
                keys=[tuple(m.split("\t")) for m in members]
                digest=hashlib.sha256()
                for k in keys:
                    digest.update(checker.native_program(k,current[k]))
                check(digest.hexdigest()==r[group]["finalOrderedProgramsSha256"],"Parameter native program receipt changed")
                for arm in ("prior","v48"):
                    past={key(v):v for v in rows(d/arm/"rows.jsonl.gz")}
                    for replacement in rows(d/arm/"trace-only.jsonl.gz"):
                        k=key(replacement)
                        check(past[k]["status"]=="NATIVE_EXCEPTION","Wrong recovered scalar wrapper record")
                        past[k]=replacement
                    previous=[k for k in keys if past[k]["status"]=="MATCHED"]
                    check(len(previous)==r[group][arm]["preservedScoreVectorsAndBothOrderedPrograms"],"Parameter prior count changed")
                    for k in previous:
                        checker.validate_row(current[k],past[k]["fast"])
                        check(checker.native_program(k,current[k])==checker.native_program(k,past[k]),"Parameter prior native edits changed")
            check(sum(f["matched"] for f in r.values())==301 and sum(f["prior"]["preservedScoreVectorsAndBothOrderedPrograms"] for f in r.values())==293,"Parameter receipt failed")
        result[n]=count
    supplement=focus/"supplement"
    s=read(supplement/"release-evidence.json")
    check(s["frozenBinary"]["sha256"]==JAR and s["frozenBinary"]["producerCommit"]==COMMIT and s["status"]=="VERIFIED" and s["currentMatched"]==954 and s["previousMatchedWithUnchangedScoresAndOrderedEdits"]==516 and s["currentScoreDisagreements"]==0,"Wrong supplement")
    dirs=set()
    for n,digest in s["evidenceSha256"].items():
        f=supplement/relative(n)
        if n.endswith(".jsonl"):
            with gzip.open(str(f)+".gz","rb") as stream:
                actual=hashlib.file_digest(stream,"sha256").hexdigest()
            dirs.add(f.parent)
        else:
            actual=sha(f)
        check(digest==actual,"Supplement receipt mismatch "+n)
    total=kept=unequal=0
    past=supplement_history.history(supplement,checker)
    unique=set()
    for d in dirs:
        expected=[tuple(line.split("\t")) for line in (d/"pairs.tsv").read_text().splitlines()]
        source=read(d/"endpoints.json")
        seen=[]
        old=past.pop(d.name)
        check(set(expected)==set(old),"Different v48 supplement enrollment: "+d.name)
        rigid_programs=hashlib.sha256()
        rigid_current={}
        for f in sorted(d.glob("rows*.jsonl.gz")):
            for row in rows(f):
                k=key(row)
                checker.validate_row(row,None)
                program=checker.native_program(k,row)
                preserved,score_gap=supplement_history.compare(row,old[k],program)
                if d.name=="rigid" and preserved:
                    rigid_current[k]=program
                kept+=preserved
                unequal+=score_gap
                seen.append(k)
        if d.name=="rigid":
            for k in expected:
                if k in rigid_current:
                    rigid_programs.update(rigid_current[k])
            check(rigid_programs.hexdigest()==supplement_history.RIGID_PROGRAMS,"Historical rigid program commitment changed")
        check(len(seen)==len(set(expected))==s["enrollment"][d.name] and set(seen)==set(expected),"Incomplete supplement "+d.name)
        unique.update((source[a],source[b]) for a,b in expected)
        total+=len(seen)
    check(not past and total==len(unique)==s["directedSourcePairs"]==954 and kept==s["previousMatchedWithUnchangedScoresAndOrderedEdits"]==516
          and unequal==s["previousScoreDisagreements"]==188 and total-kept==s["recoveredNonmatching"]==438,
          "Supplemental v48 score/program recount disagrees with release receipt")
    hist=read(focus/"auxiliary/historical/report.json")
    syn=read(focus/"auxiliary/synthetic/report.json")
    check(hist["directions"]==hist["checkedNativeMatches"]==938 and hist["equalBytes"] and not hist["failures"],"Historical auxiliary gate")
    check(syn["cohort"]==1480 and syn["states"]==[[["MATCHED","CHECKED_NATIVE_ACTIONS_EQUAL"],1480]] and not syn["errors"] and not syn["previouslyMatchedRowsWithChangedPrograms"],"Synthetic auxiliary gate")
    for n,count in (("historical",938),("synthetic",1480)):
        check(sum(1 for _ in rows(focus/"auxiliary"/n/"rows.jsonl.gz"))==count,"Auxiliary evidence row count: "+n)
    check("19 matched" in (focus/"operation-scan.log").read_text(), "Missing incident scan")
    return dict(nativeComparisonsByCohort=result, graphSupplement=total, auxiliary={"historical":938,"synthetic":1480},javaStages=len(timing), leanModules=lean(dest/"lean",compile_again))
