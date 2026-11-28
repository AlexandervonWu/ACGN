"""Stage v3.4 results beside an immutable measured checkout; publish no files externally."""
import argparse
import csv
import gzip
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

from verify_release import check_native_ranking
from across_releases import stage as add_native_history
from classroom_example import measured as classroom_measurement
from edition_changes import visit as compare_editions
from compact_natural import summarize_batch, summarize_nearest, summarize_pools
from paper_report import render, num
from synthetic_report import read, require, sha, summarize_grid

ROOT = Path(__file__).resolve().parent
def write(path,value):
    path.write_text(json.dumps(value,indent=2,sort_keys=True,ensure_ascii=False)+"\n")

def checksum_manifest(root):
    files=sorted(p for p in root.rglob("*") if p.is_file() and p != root/"SHA256SUMS")
    (root/"SHA256SUMS").write_text("".join(f"{sha(p)}  {p.relative_to(root).as_posix()}\n" for p in files))

def copy_to(src,target):
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(src,target)

def stable_gzip(src,dest):
    with src.open("rb") as fin,dest.open("wb") as file,gzip.GzipFile(filename="",fileobj=file,mode="wb",mtime=0,compresslevel=6) as out:
        shutil.copyfileobj(fin,out)

def stage(args):
    art=args.run_root.resolve()/"run/artifacts"
    manifest=read(art/"run-manifest.json")
    repo=Path(manifest["repositoryRoot"]).resolve()
    require(manifest["status"]=="complete" and manifest["git"]["dirty"] is False,"Unsealed natural run")
    require(read(art.parent/"live/status.json")["status"]=="COMPLETE","Supervisor has not sealed the final run")
    require(subprocess.check_output(["git","-C",str(repo),"rev-parse","HEAD"],text=True).strip()==manifest["git"]["commit"],"Wrong frozen checkout")
    require(not sys.flags.optimize,"Checks require unoptimized Python")
    subprocess.run([sys.executable,"-B",str(repo/"scripts/publication_manifest.py"),"verify","--require-complete","--manifest",str(art/"run-manifest.json")],check=True)
    dst=args.output.resolve()
    require(not dst.is_relative_to(repo) and not dst.is_relative_to(art),"Staging output must be separate from frozen inputs")
    dst.mkdir(exist_ok=False,parents=True)
    evidence=dst/"docs/experimental-results/v3.4"
    evidence.mkdir(parents=True)
    paper=dst/"paper"
    shutil.copytree(repo/"paper",paper)
    recorded={s["name"]:s for s in manifest["stages"]}
    require({"canonical-batch","augmenter","capability-report","slot-typing-natural","slot-typing-synthetic","synthetic-figures","rank-score-parity","historical-rank-witnesses","historical-coverage"}<=recorded.keys(),"Missing recorded study stages")
    require(manifest["configuration"]["limit"]==0 and manifest["configuration"]["rewardPool"]==100,"Reduced corpus or changed reward protocol")
    h=summarize_batch(repo,art,evidence)
    h["correctPools"]=summarize_pools(repo,art,evidence)
    h["nearest"]=summarize_nearest(repo,art,evidence)
    controls=read(art/"historical-native-controls/receipt.json")
    history=read(art/"historical-coverage/historical-coverage.json")
    slotted=read(art/"slotted-reference-pools.json")
    ranks=read(art/"historical-rank-witnesses/paid-rank-witnesses.json")
    parity=read(art/"ranking-score-parity/rank-score-parity.json")
    require(controls["matched"]=={"SAT":105,"UNSAT":1234} and controls["jarSha256"]==manifest["experimentJar"]["sha256"],"Unconfirmed scoped controls")
    require(history["status"]=="PASS" and history["connectedSatControls"]==[] and all(not x["lost"] for x in history["metrics"].values()),"Historical pair loss")
    require(slotted["passed"] and not slotted["missingLive"] and not slotted["missingHistorical"] and slotted["canonicalZeros"]==h["correctPools"]["structuralZeros"],"Slotted reference pair loss")
    require(ranks["status"]=="PASS" and ranks["pairs"]==469 and ranks["directions"]==ranks["matched"]==938 and not ranks["failures"] and ranks["jarSha256"]==manifest["experimentJar"]["sha256"],"Unverified native regression floor")
    require(parity["status"]=="PASS" and parity["referenceScores"]==h["nearest"]["comparisons"] and parity["positiveScoreMismatches"]==0,"Ranking scalar disagreement")
    write(evidence/"classroom-example.json",classroom_measurement(repo,art))
    grid=art/"slot-typing-synthetic"
    s=summarize_grid(grid,repo/"synthetic-data/slot-typing-grid")
    require(s["sourceCommit"]==manifest["git"]["commit"] and not read(grid/"manifest.json")["dirtyTree"],"Synthetic run source changed")
    require(s["sourceManifestSha256"]==sha(repo/"synthetic-data/slot-typing-grid/manifest.json"),"Synthetic grid input release drift")
    chart=art/"slot-typing-figures"
    metadata=read(chart/"surface-data.json")
    require(metadata["runId"]==s["runId"] and all(s["inputHashes"][n]==val for n,val in metadata["sourceHashes"].items()),"Synthetic figure came from another run")
    require(len(metadata["cells"])==s["cells"] and sum(bool(c["completeMatchedCell"]) for c in metadata["cells"])==s["completeCells"],"Synthetic figure censoring disagrees with raw ledger")
    synout=evidence/"synthetic";synout.mkdir()
    for spec in ("manifest.json","trials.jsonl","validation.json"):
        stable_gzip(grid/spec,synout/(spec+".gz"))
    for spec in ("summary.md","summary.json"):
        copy_to(grid/spec,synout/spec)
    copy_to(repo/"synthetic-data/slot-typing-grid/manifest.json",synout/"source-manifest.json")
    for spec in ("cells.csv","surface-data.json","README.md","completion-grid.pdf","engine-speedup-surface.pdf","wall-speedup-surface.pdf","completion-grid.png","engine-speedup-surface.png","wall-speedup-surface.png"):
        copy_to(chart/spec,synout/"plots"/spec)
    for src,dest in (
        ("distance_results/diagnostic-operations-summary.md","canonical-run.md"),("alloy4fun-augmented/summary.md","augmenter-run.md"),
        ("alloy4fun-augmented/ast_identical_cross_file_comparisons.csv","ast-identical-cross-file.csv"),
        ("egraph_ablation/summary.md","seven-arm-run.md"),("capability_benchmark/REPORT.md","capability-run.md"),("slot-typing-natural/summary.md","slot-typing-run.md"),
        ("slotted-reference-pairs.csv.gz","slotted-reference-pairs.csv.gz"),("slotted-reference-pools.json","slotted-reference-pools.json"),
        ("historical-native-controls/receipt.json","historical-native-controls.json"),("historical-native-controls/verified-controls.jsonl","historical-native-controls.jsonl"),
        ("historical-coverage/historical-coverage.json","historical-coverage.json"),("historical-coverage/historical-pairs.json.gz","historical-pairs.json.gz"),
        ("ranking-score-parity/rank-score-parity.json","ranking-score-parity.json"),
        ("historical-rank-witnesses/paid-rank-witnesses.json","paid-rank-witnesses.json"),("historical-rank-witnesses/measured-witnesses.jsonl","paid-rank-witnesses-measured.jsonl"),
        ("historical-rank-witnesses/native-replays.jsonl","paid-rank-witnesses-replays.jsonl"),("historical-rank-witnesses/floor.jsonl","paid-rank-witnesses-floor.jsonl"),
        ("planned-commands.txt","planned-commands.txt")):
        copy_to(art/src,evidence/dest)
    copy_to(repo/"scripts/testdata/natural-slotted-zero-paths.txt",evidence/"original-slotted-zero-paths.txt")
    stable_gzip(art/"run-manifest.json",evidence/"run-manifest.json.gz")
    receipt={k:manifest[k] for k in ("runId","startedAt","completedAt","identitySha256","source","git","dataset","configuration","runtime","experimentJar","dependencies","status")}
    receipt.update(manifestSha256=sha(art/"run-manifest.json"),stages=[dict(name=x["name"],commandSha256=x["commandSha256"],recordedAt=x["recordedAt"]) for x in manifest["stages"]],fullManifestVerified=True)
    write(evidence/"run-receipt.json",receipt)
    arch=read(repo/"docs/experimental-results/exhaustive-ranking-replay/headlines.json")
    h.update(schema="acgn-v3.4-publication-v1",synthetic=s,sourceScopeRetention=history["metrics"],slottedReferenceZeros=slotted["liveSlottedZeros"],
             nativeCommandOutcomes=controls["matched"],freshHistoricalPaidGate={k:ranks[k] for k in ("pairs","directions","matched","runId","jarSha256")},
             historicalNativeReplay=dict(commit=arch["measuredCommit"],runId=arch["rankingRun"],comparisons=arch["repairedMatched"],disagreementsBeforeRepair=arch["originalDifferent"],modes=arch["repairedModes"],evidence="docs/experimental-results/exhaustive-ranking-replay"))
    outinc=[]
    for stopped in args.stopped_attempt:
        report=read(stopped/"incident-reward/partial-summary.json");state=read(stopped/"stopped.json")
        require(state["status"]=="STOPPED" and report["commit"]==state["commit"] and report["runId"]!=h["runId"],"Mixing original interrupted attempt with measured v3.4")
        dest=evidence/"stopped-attempts"/report["runId"]
        copy_to(stopped/"incident-reward/partial-summary.json",dest/"partial-summary.json");copy_to(stopped/"stopped.json",dest/"stopped.json")
        outinc.append(dict(runId=report["runId"],commit=report["commit"],previousRows=report["completeRows"],disposition="excluded",receipt=str(dest.relative_to(evidence)/"partial-summary.json")))
    h["excludedAttempts"]=outinc
    h["historicalChanges"]=compare_editions(repo,evidence,evidence)
    require(args.solver_concurrency, "Missing stopped-attempt analysis")
    if args.five_stage_draft:
        signoff_path=args.run_root/"independent-v34/five-stage-signoff.json"
        signoff=read(signoff_path)
        require(signoff["status"]=="VERIFIED" and signoff["runId"]==h["runId"] and signoff["commit"]==h["source"]["commit"] and signoff["publicationManifestSha256"]==receipt["manifestSha256"] and signoff["jarSha256"]==receipt["experimentJar"]["sha256"],"Five-stage independent verification is unsealed")
        copy_to(signoff_path,evidence/"five-stage-checks"/signoff_path.name)
        for filename,digest in signoff["evidence"].items():
            require(Path(filename).name==filename and sha(signoff_path.parent/filename)==digest,"Independent stage digest")
            copy_to(signoff_path.parent/filename,evidence/"five-stage-checks"/filename)
        require(not args.independent and "draft" in dst.name,"Keep the preliminary five-stage draft separate from the final release")
        h["publicationStatus"]="FIVE_STAGE_DRAFT_NATIVE_SUPPLEMENT_PENDING"
    else:
        require(args.independent,"The independently verified native supplement is required for publication")
        h["freshNativeRanking"]=check_native_ranking(h,receipt,read(args.independent/"native/summary.json"))
        h["publicationStatus"]="VERIFIED_RELEASE"
    if args.solver_concurrency:
        shutil.copytree(args.solver_concurrency,evidence/"solver-concurrency")
    if args.independent:
        shutil.copytree(args.independent,evidence/"independent")
        temporal=args.temporal_reconstruction
        if temporal is None:
            registered=args.run_root.resolve().parent/("v3.4-ranking-native-"+h["freshNativeRanking"]["candidateRunId"])/"temporal-analysis/verified-temporal"
            temporal=registered if registered.is_dir() else None
        h["acrossNativeReleases"]=add_native_history(repo,evidence,temporal)
    write(evidence/"headlines.json",h)
    copy_to(ROOT/"verify_release.py",evidence/"verify.py")
    for name in ("across_releases.py","classroom_example.py","compact_natural.py","edition_changes.py","render_forms.py","synthetic_report.py","paper_report.py","stage_release.py","verify_release.py"):
        copy_to(ROOT/name,evidence/"reproduction"/name)
    finish_export(repo,evidence,paper,dst,h,args.build_root,args.five_stage_draft,args.svg_renderer)

def finish_export(repo,evidence,paper,dst,h,build_root,five_stage_draft,svg_renderer):
    import os
    figure_env=dict(os.environ)
    if svg_renderer:
        require(svg_renderer.is_file() and svg_renderer.name=="rsvg-convert","Invalid SVG vector rendering path")
        figure_env["PATH"]=str(svg_renderer.resolve().parent)+os.pathsep+figure_env["PATH"]
    draw=repo/"docs/experimental-results/historical-retention/draw_coverage.py"
    subprocess.run([sys.executable,"-B",str(draw),str(evidence/"nearest-distances.csv.gz"),str(evidence/"repair-coverage"),"--repo",str(repo),"--expected",str(h["incorrect"])],check=True,env=figure_env)
    render(repo,paper,evidence,dst/"README.md")
    report(read(evidence/"headlines.json"),evidence)
    build=build_root or dst.parent/(dst.name+"-typesetting")
    shutil.copytree(paper,build)
    with (build/"typesetting.log").open("w") as log:
        subprocess.run(["tectonic","--only-cached","-k","--keep-logs","full_draft.tex"],cwd=build,stdout=log,stderr=subprocess.STDOUT,check=True)
    copy_to(build/"full_draft.pdf",evidence/"paper-v3.4.pdf")
    checksum_manifest(evidence)
    verifier=[sys.executable,"-B",str(evidence/"verify.py"),"--repo",str(repo)]
    if five_stage_draft:
        verifier.append("--five-stage-draft")
    subprocess.run(verifier,check=True)
    print("Staged verified v3.4 paper and evidence at",dst)

def report(h,evidence):
    p=h["correctPools"]; n=h["nearest"]; s=h["synthetic"]; old=h["historicalNativeReplay"]
    at=n["coverage"]; native=h.get("freshNativeRanking")
    verdict=(f"The separate v3.4 native supplement checked all {num(native['rows'])} freshly ranked pairs on the same build. The arms agreed on {num(native['matchedModes']['FLAT_ACTIONS'])} ordered action sequences and {num(native['matchedModes']['TEMPORAL_BLOCK_EFFECTS'])} ordered temporal block-effect sequences. [Fresh all-ranking native evidence](independent/native/README.md)" if native else "**Five-stage draft.** The separate full v3.4 native ranking replay is pending.")
    changes=h["historicalChanges"]["v3.3"]; post=h["historicalChanges"]["historical-retention"]
    text=f"""# CanDis v3.4 full-corpus and synthetic results

The five-stage run measured {num(h['dataset']['fileCount'])} Alloy4Fun source files at commit `{h['source']['commit']}`. It ran the paired benchmark, full reference ranking, natural ablation, controlled capabilities and slot typing. The slot-typing study includes a fresh synthetic grid and the matched natural ablation. [Paper](paper-v3.4.pdf) · [Editable sources](../../../paper/) · [Measured configuration](run-receipt.json)

## Natural and controlled results

- Both rewrite paths assigned distance zero to **{num(h['structuralZeros'])} of {num(h['correct'])} correct distinct-AST student–oracle comparisons**. All {num(h['armZeroCounts']['slotted-egraph'])} original Slotted zeros were retained and {num(h['additionalStructuralZerosVersusSlotted'])} more correct pairs reached zero. All {num(h['incorrect'])} incorrect comparisons had positive distance. All {num(h['measured'])} eligible paired native replays matched. The corpus also contains {num(h['astIdentical'])} AST-identical files.
- The {num(p['references'])} correct references form {num(p['groups'])} invariant pools and give {num(p['pairs'])} within-pool comparisons. There were {num(p['structuralZeros'])} direct structural zeros, including all {num(h['slottedReferenceZeros'])} original Slotted zeros. The zero-edge graph has {num(p['structuralClasses'])} connected components. Adding verified command-specific edges yields {num(p['commandScopedComponents'])} components. For example, the two classroom predicates have structural distance seven in each arm, and their original command admits no counterexample to equivalence. [Source predicates and command](classroom-example.json)
- Fixed commands recognized another {num(h['command']['additionalCorrectPairs'])} correct student–oracle pairs at positive structural distance.
- Across {num(n['comparisons'])} ranked comparison scores, both paths agreed on each scalar. For an incorrect submission, the mean nearest-reference distance was {n['means']['rawAstDistance']:.3f} raw-AST edits and {n['means']['canonicalDistance']:.3f} rewrite edits. At an inclusive radius of ten, the corresponding counts were {num(at['rawAstDistance']['10'])} and {num(at['canonicalDistance']['10'])}. [Coverage figure](repair-coverage.pdf) · [Counts for all plotted radii](repair-coverage.csv)
- Both paths recognized all {num(h['capabilityPairs'])} controlled transformations. Bounded Alloy checks tested {num(h['naturalSemanticClaims'])} distinct natural zero claims under their original commands. All seven arms rejected the {h['rejectedProbes']} negative probes. [Capability results](capability.json) · [Natural ablation](seven-arm-run.md)

Compared with the tagged v3.3 measurements, the current run retained all {num(changes['studentOracle']['retained'])} correct student–oracle structural zeros and all {num(changes['correctReference']['retained'])} direct reference zeros. It recognized {num(changes['studentOracle']['gained'])} and {num(changes['correctReference']['gained'])} additional pairs in the two cohorts. All seven direct reference zeros lost between v3.1 and v3.3 returned. [The seven source pairs](../v3.3/changed-v31-pool-zeros.json)

Against the later historical-retention run, the respective gains were {num(post['studentOracle']['gained'])} and {num(post['correctReference']['gained'])}, with zero losses in both cohorts. [Additional source pairs since v3.3](v3.3-additional-direct-zeros.jsonl.gz) · [Historical-retention measurements](../historical-retention/README.md)

## Synthetic slot typing

The grid used {s['sourceModels']} source pairs, {s['predicates']} predicates and {num(s['trials'])} trials across {s['cells']} combinations of binding count and type count. Each arm received {s['timeoutSeconds']} seconds per predicate. Typed slots completed **{s['all']['typed']['completed']}/{s['predicates']}**, with {s['all']['typed']['timeouts']} timeouts. Untyped slots completed **{s['all']['untyped']['completed']}/{s['predicates']}**, with {s['all']['untyped']['timeouts']} timeouts. The {s['jointlyCompleted']} predicates that completed in both arms gave a {s['ratioOfMatchedMedians']['medianEngineSeconds']:.2f}× untyped-to-typed engine-time ratio and a {s['ratioOfMatchedMedians']['medianWallSeconds']:.2f}× end-to-end ratio, each computed from the two medians. The speed surfaces include only the {s['completeCells']} complete matched cells. [Complete synthetic ledger](synthetic/trials.jsonl.gz) · [Grid counts and timings](synthetic/plots/cells.csv) · [Timing summary](synthetic/summary.json)

## Native replay, historical checks and provenance

The v3.4 gate replayed {num(h['freshHistoricalPaidGate']['pairs'])} previously divergent ranking pairs in both directions ({num(h['freshHistoricalPaidGate']['directions'])} native comparisons). {verdict} The earlier exhaustive study at `{old['commit']}` checked all {num(old['comparisons'])} native ranking programs from frozen normalized inputs after repairing {num(old['disagreementsBeforeRepair'])} equal-score witness disagreements. [Current regression checks](paid-rank-witnesses.json) · [Archived exhaustive native replay](../exhaustive-ranking-replay/README.md)

The natural run ID is `{h['runId']}`. The synthetic run ID is `{s['runId']}`. [All headline measurements](headlines.json) · [Full raw-manifest inventory](run-manifest.json.gz) · [SHA-256 checksums](SHA256SUMS)
"""
    if native:
        between=h["acrossNativeReleases"]
        text+=(f"\nComparing v3.4 with the earlier repaired native census at `{between['priorCommit'][:8]}`, {num(between['literalProgramCommitmentsEqual'])} of {num(between['rows'])} source-matched pairs had identical ordered program commitments and {num(between['literalProgramCommitmentsDifferent'])} differed. [Ordinal comparison]({between['comparison']}) · [All changed source pairs]({between['table']})\n")
        if between["literalProgramCommitmentsDifferent"]:
            text+=f"\nFor all {num(between['reconstructedTemporalLabelDifferences'])} changed pairs, the checker reconstructed both recorded hashes by restoring the process-local labels of verified variable occurrences. The ordered edits and temporal block effects agreed after accounting for those labels. [Exact temporal preimages]({between['temporalEvidence']})\n"
    if h["excludedAttempts"]:
        text+="\nAn earlier v3.4 attempt stopped in the reward worker during the paired benchmark. The release uses only the subsequent completed run. "+ " ".join(f"[Stopped attempt {i+1}]({a['receipt']})" for i,a in enumerate(h["excludedAttempts"]))+"\n"
    if (evidence/"solver-concurrency").is_dir():
        text+="\nThe stopped ledger contains 69 complete paired rows, including one reward error. Fresh solver translations in the repaired build use independent Pardinus state. [Original exception, repair and replay](solver-concurrency/README.md)\n"
    text+="\n## Verify\n\nFrom the release checkout run `python3 -B docs/experimental-results/v3.4/verify.py --repo .`. The verifier recounts source pairs, scoped controls, rank scores, historical paid witnesses and all synthetic trials from the compact ledgers. It also runs the independent native-program census and the preserved solver-incident check. The original five-stage commands and per-stage source manifests are retained alongside the report. [Commands](planned-commands.txt) · [Reproduction sources](reproduction/)\n"
    if not native:
        text=text.replace("# CanDis v3.4 full-corpus and synthetic results","# Five-stage draft for CanDis v3.4")
        text=text.replace("verify.py --repo .","verify.py --five-stage-draft --repo .")
        text=text.replace("the independent native-program census and the preserved solver-incident check.","the preserved solver-incident check. The independent native census will join the final report after completion.")
    (evidence/"README.md").write_text(text)

if __name__=="__main__":
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--run-root",type=Path,required=True)
    ap.add_argument("--output",type=Path,required=True)
    ap.add_argument("--build-root",type=Path)
    ap.add_argument("--solver-concurrency",type=Path,required=True)
    ap.add_argument("--independent",type=Path)
    ap.add_argument("--temporal-reconstruction",type=Path,help="Optional external verified-temporal bundle if it is not already in the independent archive")
    ap.add_argument("--five-stage-draft",action="store_true")
    ap.add_argument("--svg-renderer",type=Path,help="Optional absolute path to the librsvg rsvg-convert executable")
    ap.add_argument("--stopped-attempt",type=Path,action="append",default=[])
    stage(ap.parse_args())
