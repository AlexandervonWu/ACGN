#!/usr/bin/env python3
"""Verify or assemble the CanDis v3.6-preview five-stage evidence. Requires Python 3.11+."""
import sys
sys.dont_write_bytecode = True
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

from common import BASE, COMMIT, HERE, JAR, PREFIX, V35, check, copy, git_blob, git_roundtrip, inventory, listed, read, relative, sha, write
import focus
import timing
from ranking import compare_scores, identity, recount
from reproduce import prepare


def dump(data):
    print(json.dumps(data,indent=2,sort_keys=True))


def stage_receipts(root, recorded=False):
    count=inventory(root,"HEADLINE-SHA256SUMS")
    ident=identity(root)
    top=read(root/"five-stage-headlines.json")
    run=read(root/"run-receipt.json")
    with gzip.open(root/"run-manifest.json.gz","rb") as f:
        raw=f.read()
    manifest=json.loads(raw)
    digest=hashlib.sha256(raw).hexdigest()
    stage_names=("historical-native-controls","canonical-batch","augmenter","rank-score-parity","historical-rank-witnesses","semantic","capability-report","slot-typing-natural","historical-coverage","slot-typing-synthetic","synthetic-figures")
    check(tuple(s["name"] for s in run["stages"])==stage_names,"Incomplete five-stage receipt")
    check(top["publicationStatus"]=="FIVE_STAGE_VERIFIED" and top["runId"]==run["runId"]==manifest["runId"] and digest==run["manifestSha256"],"Incomplete five-stage manifest")
    check(top["source"]["commit"]==ident["commit"] and top["provenance"]["sha256"]==ident["jarSha256"] and not manifest["git"]["dirty"],"Wrong five-stage provenance")
    check((top["measured"],top["correct"],top["incorrect"],top["correctPools"]["pairs"],top["nearest"]["comparisons"],top["synthetic"]["trials"])==(61598,19212,42386,132032,1894168,1080),"Incomplete five-stage enrollment")
    audit=read(root/"independent/result.json")
    check(audit["status"]=="VERIFIED" and all(audit[k]==v for k,v in ident.items()) and audit["manifestSha256"]==digest,"Independent producer differs")
    for n,v in audit["evidence"].items():
        check(sha(root/"independent"/relative(n))==v,"Independent evidence hash mismatch: "+n)
    if recorded:
        check(ident["commit"]==COMMIT and ident["jarSha256"]==JAR and top["edition"]=="v3.6-preview","A different run/edition cannot be used as the preview")
    return ident, count, digest


def natural(prior, current, comp):
    driver=current/"reproduction/compare_releases.py"
    check(sha(driver)=="156e8a5f2e7bc6bfdd81134bd919d2ca71de4acfdc3c36f21db1539254994901","Unexpected natural comparison verifier")
    with tempfile.TemporaryDirectory() as tmp:
        out=Path(tmp)/"comparison"
        subprocess.run([sys.executable,"-B",driver,"--prior",prior,"--fresh",current,"--output",out],check=True,stdout=subprocess.DEVNULL)
        check(read(out/"summary.json")==read(comp/"summary.json"),"Reconstructed per-identity natural changes differ")
        for n in ("ablation","references","students"):
            name=n+"-changes.jsonl.gz"
            check(sha(out/name)==sha(comp/name),"Different reconstructed delta rows: "+name)


def gates(bundle, source=None, compile_lean=False, published=False):
    headline=bundle/"headline"
    ident, count, digest=stage_receipts(headline,True)
    if published or (bundle/"ranking-timing.json").exists():
        with gzip.open(headline/"run-manifest.json.gz","rb") as stream:
            timing.verify(bundle,json.load(stream))
    actual=bundle/"run"
    completed=read(actual/"completion.json")
    frozen=read(actual/"preflight/freeze.json")
    check(completed["status"]=="COMPLETE" and completed["exitCode"]==0 and all(completed[k]==v for k,v in ident.items()) and completed["manifestSha256"]==digest,"Unbound or unsuccessful supervisor receipt")
    check(completed["freezeSha256"]==sha(actual/"preflight/freeze.json") and frozen["approvedJarSha256"]==JAR and frozen["commit"]==COMMIT,"Supervisor freeze mismatch")
    for n,v in read(actual/"preflight/driver-hashes.json").items():
        check(sha(actual/relative(n))==v,"Actual run driver mismatch: "+n)
    for n,v in frozen["controlHashes"].items():
        check(sha(actual/relative(n))==v,"Frozen invocation differs: "+n)
    for n,v in read(actual/"preflight/independent-checks.json").items():
        check(sha(actual/"verification"/relative(n))==v,"Independent checker differs: "+n)
    plan=read(actual/"preflight/plan.json")
    check(plan["separateExhaustiveNativeRankingReplay"] is False and plan["edition"]=="v3.6-preview" and plan["priorScalarComparison"]=="v3.5","Wrong release scope")
    check(sha(headline/"verify_headline.py")=="dbc9a4a421a422d338dd2b9119643c370b941a23a480f43e1a0e212804d79890","Unregistered five-stage verifier")
    if source:
        subprocess.run([sys.executable,"-B",headline/"verify_headline.py","--repo",source,"--results",headline],check=True)
    comp=bundle/"comparison-v3.5"
    prior=bundle/"baseline-v3.5"
    counts=compare_scores(prior,headline,comp)
    natural(prior,headline,comp)
    focused=focus.verify(bundle,compile_lean)
    check(read(bundle/"scope.json")==scope(ident),"Incorrect claim scope")
    return dict(identity=ident,manifestSha256=digest,headlineInventoryEntries=count,scalarComparisonWithV35=counts,focused=focused,exhaustiveNativeRankingReplay="NOT_RUN")


def scope(identity_fields):
    return dict(edition="v3.6-preview",producer=identity_fields,fullRankingScalarComparisons=1894168,
                incorrectSubmissions=42386,exhaustiveNativeRankingReplay="NOT_RUN",
                nativeEvidence="Finite native checks cover the enrolled student pairs, measured ranking controls and focused suites. Some suites overlap. The complete ranking ledger records two scalar engine scores per enrolled pair.",
                formalEvidence="Lean 4.35.0 checks the included model and selection lemmas. The submitted Java implementation, Alloy frontend and observed test coverage have separate evidence.")


def historical(options):
    base=options.baseline.resolve(); comp=options.comparison.resolve()
    ident,count,digest=stage_receipts(base)
    check(ident["commit"]=="b35202f2d84f64f12f9bc03e1992265304151d40" and ident["jarSha256"]=="039197415999c9265a818c9311e72adf9b1bfd98881fe8f62c3588f4438341e8","Unexpected historical producer")
    out=compare_scores(base,base,comp)
    natural(base,base,comp)
    check(out["changedScores"]==out["changedNearestReferenceSets"]==0,"Historical self-comparison changed")
    result=dict(historicalProducer=ident,headlineInventoryEntries=count,manifestSha256=digest,scoreRecount=out)
    if options.v34:
        old=options.v34.resolve()
        archived=read(base/"independent/ranking.json")
        check(sha(old/"ranking-scores.jsonl.gz")==archived["priorScoresSha256"],"Unexpected archived v3.4 scores")
        diff=recount(old,base,base/"independent/ranking-score-changes.jsonl")
        check(diff["comparisons"]==archived["referenceScores"] and all(diff[n]==archived[n] for n in diff if n!="comparisons"),"Historical change ledger did not replay")
        result["publishedV34ToV35"]=diff
    dump(result)


def capture_focus(options):
    output=options.output.resolve()
    check(not output.exists(),"Use a new output directory")
    with tempfile.TemporaryDirectory(prefix=".focus-",dir=output.parent) as tmp:
        work=Path(tmp)/"evidence"
        work.mkdir()
        focus.capture(options.experiment.resolve(),options.source.resolve(),work)
        result=focus.verify(work)
        write(work/"focus-verification.json",result)
        inventory(work,"FOCUSED-SHA256SUMS",True)
        work.rename(output)
    dump(result)


def pack(opts):
    h=opts.headline.resolve()
    out=opts.output.resolve()
    src=opts.source.resolve()
    check(not out.exists(),"Use a new output directory")
    check((h/"completion.json").is_file() and (h/"verification/result.json").is_file() and (h/"comparison-v3.5/ranking.json").is_file(),"Full five-stage completion, independent postrun and v3.5 scalar comparison required")
    with tempfile.TemporaryDirectory(prefix=".publish-",dir=out.parent) as tmp:
        bundle=Path(tmp)/"evidence"
        bundle.mkdir()
        shutil.copytree(h/"compact",bundle/"headline",ignore=shutil.ignore_patterns("__pycache__","*.pyc"))
        shutil.copytree(h/"comparison-v3.5",bundle/"comparison-v3.5")
        for n in BASE:
            copy(h/"archive-v3.5"/n,bundle/"baseline-v3.5"/n)
        shutil.copytree(HERE,bundle/"reproduction",ignore=shutil.ignore_patterns("__pycache__","*.pyc"))
        act=bundle/"run"
        copy(h/"completion.json",act/"completion.json")
        copy(h/"run/artifacts"/timing.STATUS,act/timing.STATUS)
        shutil.copytree(h/"preflight",act/"preflight")
        for n in read(h/"preflight/driver-hashes.json")|read(h/"preflight/freeze.json")["controlHashes"]:
            copy(h/relative(n),act/n)
        for n in read(h/"preflight/independent-checks.json"):
            copy(h/"verification"/relative(n),act/"verification"/n)
        if opts.focused:
            f=opts.focused.resolve()
            inventory(f,"FOCUSED-SHA256SUMS")
            for n in ("focused","lean"):
                shutil.copytree(f/n,bundle/n)
            check(read(f/"focus-verification.json")==focus.verify(bundle),"Focused verification receipt changed")
        else:
            focus.capture(opts.experiment.resolve(),src,bundle)
        write(bundle/"scope.json",scope(identity(bundle/"headline")))
        (bundle/".gitattributes").write_bytes(b"* -text\n")
        receipt=gates(bundle,src)
        write(bundle/"verification.json",receipt)
        inventory(bundle,"SHA256SUMS",True)
        git_roundtrip(bundle)
        bundle.rename(out)
    dump(receipt)


def check_seal(opts):
    b=opts.bundle.resolve()
    if opts.command=="verify":
        inventory(b,"SHA256SUMS")
    else:
        # Only permit the documented publisher additions to an existing package.
        orig=listed(b/"SHA256SUMS")
        have=set()
        for path in b.rglob("*"):
            if path.is_file() and path!=b/"SHA256SUMS":
                name=path.relative_to(b).as_posix()
                have.add(name)
                if name in orig:
                    check(sha(path)==orig[name],"Previously sealed evidence changed: "+name)
                else:
                    check(name in ("README.md","ranking-timing.json") or name.startswith("ranking-timing/"),"Unregistered publisher addition: "+name)
        check(set(orig)<=have,"Previously sealed evidence is missing")
    expected=gates(b,opts.source.resolve() if opts.source else None,opts.lean,published=True)
    check(expected==read(b/"verification.json"),"Verification summary differs")
    if opts.command=="seal":
        inventory(b,"SHA256SUMS",True)
    if opts.git_roundtrip or opts.command=="seal":
        git_roundtrip(b)
    dump(expected)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    commands=p.add_subparsers(dest="command",required=True)
    q=commands.add_parser("prepare",help="Build an exact JAR and reconstruct the complete supervisor in a fresh directory")
    q.add_argument("--source",type=Path,required=True);q.add_argument("--output",type=Path,required=True)
    q.add_argument("--jar",type=Path);q.add_argument("--plot-python",type=Path);q.add_argument("--check-inputs",action="store_true")
    q=commands.add_parser("check-historical",help="Validate the published v3.5 self-comparison")
    q.add_argument("--baseline",type=Path,required=True);q.add_argument("--comparison",type=Path,required=True)
    q.add_argument("--v34",type=Path,help="Also reproduce the published nonzero v3.4 to v3.5 score changes")
    q=commands.add_parser("capture-focused",help="Preserve and check the completed frozen focused and Lean evidence")
    for name in ("output","source","experiment"):
        q.add_argument("--"+name,type=Path,required=True)
    q=commands.add_parser("pack",help="Require completed measured results and assemble an evidence package")
    for name in ("headline","source","output"):
        q.add_argument("--"+name,type=Path,required=True)
    group=q.add_mutually_exclusive_group(required=True)
    group.add_argument("--experiment",type=Path);group.add_argument("--focused",type=Path)
    for n in ("verify","seal"):
        q=commands.add_parser(n,help="Check the release byte inventory and all bundled evidence" if n=="verify" else "Seal author-supplied release README and ranking timing evidence")
        q.add_argument("--bundle",type=Path,required=True);q.add_argument("--source",type=Path)
        q.add_argument("--lean",action="store_true");q.add_argument("--git-roundtrip",action="store_true")
    args=p.parse_args()
    {"prepare":prepare,"capture-focused":capture_focus,"pack":pack,"verify":check_seal,"seal":check_seal,"check-historical":historical}[args.command](args)


if __name__=="__main__":
    main()
