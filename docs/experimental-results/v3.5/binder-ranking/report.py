"""Verify the natural scalar coverage and attribute every observed v45-to-v46 score change."""
import argparse
import collections
import csv
import gzip
import hashlib
import itertools
import json
from pathlib import Path

from shared import digest, read, require, write_json
from scope import Corpus, reference_views, selections
from shared import compact, mapped, closest

DIRECT = ("shard","ordinal","submission","leftPredicate","leftSha256","referenceId","reference","rightPredicate","rightSha256","v45Fast","v45Certified","v46Fast","v46Certified","leftOriginalWidth","rightOriginalWidth","reasons")
DIFF = DIRECT[:9] + ("v34Fast","v34Certified") + DIRECT[9:13]


def checked_controls(base):
    expected = {
        "v45":{"wide":(True,False,False,4,10),"small":(False,False,False,3,3),"range":(False,True,True,4,4),"multi":(False,False,False,2,2)},
        "v46":{"wide":(True,True,False,2,2),"small":(False,False,False,3,3),"range":(False,True,True,4,4),"multi":(False,False,False,2,2)},
    }
    checked = {}
    for edition,want in expected.items():
        got = {}
        path = base/(edition+".tsv")
        with path.open() as stream:
            for fields in csv.reader(stream,delimiter="\t"):
                require(len(fields)==17 and edition in fields[2], "control columns/version")
                key,way = fields[:2]
                require((key,way) not in got and way in ("forward","reverse"), "control directions")
                flags = tuple(x=="true" for x in fields[12:15])
                require(all(x in ("true","false") for x in fields[12:15]), "control flags")
                observed = flags + tuple(map(int,fields[15:17]))
                require(observed == want[key], ("control behavior",edition,key,way,observed))
                got[(key,way)] = True
        require(len(got)==8, "control coverage")
        checked[edition] = {"sha256":digest(path),"directions":len(got),"expected":want}
    return checked


class DirectRows:
    def __init__(self, path):
        self.fp=gzip.open(path,"rt")
        self.it=csv.DictReader(self.fp,delimiter="\t")
        require(tuple(self.it.fieldnames)==DIRECT,"direct observation columns")

    def score(self,sid,ord,row,reasons):
        d = next(self.it)
        require((d["shard"],int(d["ordinal"]),d["submission"],d["leftPredicate"],d["leftSha256"],int(d["referenceId"]),d["reference"],d["rightPredicate"],d["rightSha256"]) == (sid,ord,*row[:7]), ("direct observed identity",sid,ord))
        require((int(d["v46Fast"]),int(d["v46Certified"]))==tuple(row[7:9]) and d["reasons"]=="|".join(reasons), "direct comparison context")
        require(min(int(d["v45Fast"]),int(d["v45Certified"])) >= 0,"negative score")
        return (int(d["v45Fast"]),int(d["v45Certified"]))

    def finish(self):
        require(next(self.it,None) is None,"extra direct scalar")
        self.fp.close()


def collect(work,native,combined_dir=None):
    gate=work/"gate"
    corpus=Corpus(native,work)
    views,_=reference_views(gate/"reference-views.tsv",corpus)
    output=gate/"direct-observations.tsv.gz"
    binding=[]
    with output.open("wb") as compressed,gzip.GzipFile("",mode="wb",fileobj=compressed,mtime=0,compresslevel=6) as ledger:
        ledger.write(("\t".join(DIRECT)+"\n").encode())
        for spec,rows in corpus.chunks():
            sid=spec["id"]
            prelude=int(sid[6:])<=4
            path=(combined_dir if combined_dir is not None else (work/"results" if prelude else gate/"targeted/results"))/(sid+".tsv.gz")
            selected=[(i,row,selections(spec,i,row[3],corpus,views)) for i,row in enumerate(rows)]
            selected=[record for record in selected if record[-1]]
            if not selected:
                require(not path.exists(),"unexpected scored output "+sid)
                continue
            require(path.is_file(),"missing scores "+sid)
            binding.append({"shard":sid,"kind":"original-direct" if prelude else "candidate-and-control",
                            "rows":len(selected),"gzipSha256":digest(path)})
            with gzip.open(path,"rt") as measured:
                for local,(idx,row,reasons) in enumerate(selected):
                    obs=next(measured).rstrip("\n").split("\t")
                    require(len(obs)==8 and (int(obs[0]),obs[1],obs[2],int(obs[3]))==(local,row[0],row[1],row[3]),("actual original scorer row",sid,idx))
                    f,c,lw,rw=map(int,obs[4:])
                    columns=(sid,idx,*row[:7],f,c,*row[7:9],lw,rw,"|".join(reasons))
                    ledger.write(("\t".join(map(str,columns))+"\n").encode())
                require(not measured.readline(),"extra original scorer rows "+sid)
    write_json(gate/"direct-inventory.json",binding)


WARM = ("shard","ordinal","submission","leftPredicate","referenceId","v46Fast","v46Certified")


def collect_warm(work,native):
    corpus=Corpus(native,work)
    wanted=corpus.pool_controls | corpus.historical
    with (work/"gate/v46-control-observations.tsv").open("w") as output:
        writer=csv.writer(output,delimiter="\t",lineterminator="\n");writer.writerow(WARM)
        for spec,rows in corpus.chunks():
            sid=spec["id"]; selected=[(i,row) for i,row in enumerate(rows) if (sid,i) in wanted]
            if not selected:continue
            with gzip.open(work/"control"/(sid+".tsv.gz"),"rt") as src:
                for local,(idx,row) in enumerate(selected):
                    fields=next(src).rstrip("\n").split("\t")
                    sub,pred,_,rid,_,_,_,f,c,_=row
                    require((int(fields[0]),fields[1],fields[2],int(fields[3]),int(fields[4]),int(fields[5]))==(local,sub,pred,rid,f,c),"v46 original control")
                    writer.writerow((sid,idx,sub,pred,rid,int(fields[4]),int(fields[5])))
                require(not src.readline(),"extra warm controls")



def summarize(work,native,prior,current,out,verify_sources=None):
    out.mkdir(parents=True,exist_ok=True)
    corpus=Corpus(native,work)
    if verify_sources is not None:
        corpus.validate_sources(verify_sources)
    inputs=read(work/"enrollment.json")
    require(digest(work/"ScalarRanking.java")==inputs["sourceSha256"],"scalar probe")
    controls=checked_controls(work/"controls")
    warm=read(work/"control-pass.json")
    require(warm["status"]=="PASSED" and warm["pools"]==181 and warm["rows"]==241 and warm["v34changedRows"]==60,"v46 control results")
    refs,refstats=reference_views(work/"reference-views.tsv",corpus)
    with (work/"reference-views.tsv").open() as source:
        widths=collections.defaultdict(lambda:[0,0])
        for r in csv.DictReader(source,delimiter="\t"):
            for side in ("original","comparison","certified"):
                phases=int(r[side+"Phases"]);width=int(r[side+"Width"]);dep=int(r[side+"Dependency"])
                key=(side,phases,width);widths[key][0]+=1;widths[key][1]+=dep
    for side in ("original","comparison","certified"):
        for width in range(refstats[side+"MaxFlatWidth"]+1):
            widths.setdefault((side,1,width),[0,0])
    flat_distribution={side:{str(width):n for (arm,phase,width),(n,d) in sorted(widths.items()) if arm==side and phase==1} for side in ("original","comparison","certified")}
    with (out/"width-distribution.tsv").open("w") as dst:
        wr=csv.writer(dst,delimiter="\t",lineterminator="\n")
        wr.writerow(("view","phaseCount","retainedWidth","references","withDependentFrame"))
        for (arm,phase,width),(n,d) in sorted(widths.items()):
            wr.writerow((arm,phase,width if phase==1 else "NA",n,d if phase==1 else "NA"))
    require(digest(prior)=="d2e711efc659f546ba48cf6343989a59adc2dd33ad739d8bc3177428b36dd229","published v3.4 ranking")
    require(digest(current)=="29f8dde2fc162d19e019a2cfd56fef91a0431fff8e378d9957ce899633c18f7b","published v3.5 ranking")
    old=compact(prior);new=compact(current)
    observed=DirectRows(work/"direct-observations.tsv.gz")
    stats=collections.Counter()
    prelude=collections.Counter()
    arms={arm:collections.Counter() for arm in ("fast","certified")}
    with (work/"v46-control-observations.tsv").open() as src:
        warm_rows={(r["shard"],int(r["ordinal"])):(r["submission"],r["leftPredicate"],int(r["referenceId"]),int(r["v46Fast"]),int(r["v46Certified"])) for r in csv.DictReader(src,delimiter="\t")}
    require(warm_rows.keys()==corpus.pool_controls|corpus.historical,"complete v46 controls")
    coverage=[]
    seen=set();seen_refs=set();changed_subs=set();changed_refs=set()
    nearest=collections.Counter()
    selector_hash=hashlib.sha256()
    diff=out/"differences.tsv"
    with diff.open("w") as fp:
        ledger=csv.writer(fp,delimiter="\t",lineterminator="\n");ledger.writerow(DIFF)
        for spec,rows in corpus.chunks():
            sid=spec["id"];index=0;start=stats.copy()
            for sub,group in itertools.groupby(rows,key=lambda row:row[0]):
                require(sub not in seen,"repeated submission");seen.add(sub)
                before=mapped(old.pop(sub));fresh=mapped(new.pop(sub));orig={}
                require(before.keys()==fresh.keys(),("reference membership",sub))
                for row in group:
                    idx=index;index+=1
                    sub,pred,subhash,rid,right,rpred,rhash,vf,vc,_=row
                    require(rid not in orig and (vf,vc)==fresh[rid],("fresh score vector",sid,idx))
                    seen_refs.add(rid);reasons=selections(spec,idx,rid,corpus,refs)
                    selector_hash.update(("\t".join(map(str,(sid,idx,*row[:3],right,rpred,rhash,rid)))+"\n").encode())
                    if (sid,idx) in warm_rows:
                        require(warm_rows.pop((sid,idx))==(sub,pred,rid,vf,vc),"v46 calibration join")
                    eligible=refs[rid]
                    stats["comparisons"]+=1;stats["candidateComparisons"]+=any(eligible)
                    stats["candidateFastComparisons"]+=eligible[0];stats["candidateCertifiedComparisons"]+=eligible[1]
                    for reason in reasons:
                        stats[reason]+=1
                    if reasons:
                        mf,mc=observed.score(sid,idx,row,reasons);stats["directMeasured"]+=1
                        if not any(eligible):stats["directlyCheckedExcludedRows"]+=1
                        if "original-direct" not in reasons:stats["additionalDirect"]+=1
                    else:
                        require(not any(eligible),"unscored eligible pair")
                        mf,mc=vf,vc;stats["excludedBySourceOnly"]+=1
                    if "original-direct" in reasons:
                        prelude["rows"]+=1
                        prelude["fast"]+=mf!=vf
                        prelude["certified"]+=mc!=vc
                    orig[rid]=(mf,mc)
                    uf,uc=before[rid];stats["v45CrossArmDisagreements"]+=mf!=mc
                    stats["v46CrossArmDisagreements"]+=vf!=vc
                    stats["v34ToV45ChangedPairs"]+=(uf,uc)!=(mf,mc)
                    stats["v34ToV46ChangedPairs"]+=(uf,uc)!=(vf,vc)
                    if (mf,mc)!=(vf,vc):
                        require(reasons,"unmeasured change")
                        stats["v45ToV46ChangedPairs"]+=1;changed_subs.add(sub);changed_refs.add(rid)
                        ledger.writerow((sid,idx,*row[:7],uf,uc,mf,mc,vf,vc))
                    for label,one,two,three,may_change in (("fast",uf,mf,vf,eligible[0]),("certified",uc,mc,vc,eligible[1])):
                        a=arms[label]
                        require(may_change or two==three,("unsound excluded arm",label,sid,idx))
                        a["v34ToV45"]+=one!=two;a["v34ToV46"]+=one!=three;a["v45ToV46"]+=two!=three
                        a["revertedToV34"]+=two!=three and one==three
                        a["firstChangedAfterV45"]+=two!=three and one==two
                        a["changedTwiceToThirdScore"]+=len({one,two,three})==3
                        a["increases"]+=three>two;a["decreases"]+=three<two
                require(orig.keys()==fresh.keys(),("all reference IDs",sub))
                for arm,label in enumerate(("fast","certified")):
                    v45=closest({k:v[arm] for k,v in orig.items()});v46=closest({k:v[arm] for k,v in fresh.items()})
                    nearest[label+"BestScoreChanges"]+=v45[0]!=v46[0]
                    nearest[label+"NearestSetChanges"]+=v45[1]!=v46[1]
            d=stats-start
            coverage.append([sid,spec["sha256"],d["comparisons"],d["candidateFastComparisons"],d["candidateCertifiedComparisons"],d["candidateComparisons"],d["directMeasured"],d["original-direct"],d["directlyCheckedExcludedRows"],d["excludedBySourceOnly"]])
    observed.finish()
    require(not warm_rows,"unjoined warm score")
    with (out/"source-excluded-coverage.tsv").open("w") as dest:
        cw=csv.writer(dest,delimiter="\t",lineterminator="\n")
        cw.writerow(("shard","inputSha256","rows","fastCandidates","certifiedCandidates","unionCandidates","directScored","originalDirect","sourceExcludedAlsoDirectScored","sourceExcludedOnly"))
        cw.writerows(coverage)
    require(not old and not new and stats["comparisons"]==1894168 and stats["original-direct"]==6633,"corpus and direct counts")
    require(len(seen)==42386 and len(seen_refs)==4496 and stats["v34ToV46ChangedPairs"]==60,"published cross-check")
    require(stats["candidateComparisons"]<=stats["directMeasured"] and stats["excludedBySourceOnly"] + stats["directMeasured"]==1894168,"coverage")
    require(all(a["v34ToV46"]==60 for a in arms.values()),"historical scalar changes")
    inv=read(work/"direct-inventory.json")
    require(sum(r["rows"] for r in inv)==stats["directMeasured"],"measured inventory")
    receipt=read(work/"original-direct-receipt.json")
    require(dict(prelude)==receipt["counts"],"independent prelude scalar receipt")
    require(all(binding["gzipSha256"]==row["observationSha256"] and binding["rows"]==row["rows"] and binding["shard"]==row["id"] for binding,row in zip([item for item in inv if item["kind"]=="original-direct"],receipt["shards"],strict=True)),"original direct input inventory")
    counts=dict(stats)
    for k in ("candidateComparisons","candidateFastComparisons","candidateCertifiedComparisons","v45ToV46ChangedPairs","v45CrossArmDisagreements","v46CrossArmDisagreements"):
        counts.setdefault(k,0)
    result={
       "status":"VERIFIED","scope":"Directed, positive natural incorrect-to-reference ranking selectors. Exact scalar exclusion by reference eligibility for unmeasured rows. Synthetic controls are separate. No native traces were inferred.",
       "versions":{k:inputs[k] for k in ("v45Jar","v46Jar","v45Commit","v46Commit","datasetTree")},
       "submissions":len(seen),"references":len(seen_refs),"pools":corpus.meta["pools"],"shards":len(corpus.meta["shards"]),
       "counts":counts,"directFastAndCertifiedScores":2*stats["directMeasured"],"byArm":arms,"nearest":nearest,
       "changedSubmissions":len(changed_subs),"changedReferences":len(changed_refs),
       "referenceViews":dict(refstats),"flatWidthDistribution":flat_distribution,"widthDistributionSha256":digest(out/"width-distribution.tsv"),"candidateReferences":sum(any(v) for v in refs.values()),"controlDetails":controls,
       "sourceFilesInVerifiedCatalog":len(corpus.source_hashes),
       "files":{name:digest(work/name) for name in ("enrollment.json","ScalarRanking.java","ReferenceGate.java","direct-observations.tsv.gz","reference-views.tsv","direct-inventory.json","source-index.json","scalar-source.diff","controls/binder.als","control-pass.json","v46-control-observations.tsv","original-direct-receipt.json")},
       "priorPublishedScoresSha256":digest(prior),"currentPublishedScoresSha256":digest(current),"orderedSelectorSha256":selector_hash.hexdigest(),
       "combinedSelectorBytesSha256":corpus.meta["combinedInputsSha256"],"differencesSha256":digest(diff),"sourceExcludedCoverageSha256":digest(out/"source-excluded-coverage.tsv")
    }
    write_json(out/"verification.json",result)
    print(json.dumps({"status":"VERIFIED","counts":counts,"candidateReferences":result["candidateReferences"],"changes":len(changed_subs)},sort_keys=True))


if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    subs=p.add_subparsers(dest="op",required=True)
    collect_args=subs.add_parser("collect",help="bind original production-scorer outputs to a portable ledger")
    collect_args.add_argument("work",type=Path);collect_args.add_argument("native",type=Path)
    summ=subs.add_parser("verify",help="repeat the entire scalar coverage join")
    summ.add_argument("package",type=Path)
    summ.add_argument("native",type=Path,nargs="?",help="public native directory (also accepted as --native)")
    for k in ("prior","current","out"):summ.add_argument(k,type=Path)
    summ.add_argument("--native",type=Path,dest="native_option",help="public native directory containing cohort-manifest.json, catalogs and scores")
    summ.add_argument("--dataset",type=Path,help="independently rehash every selected Alloy module")
    args=p.parse_args()
    if args.op=="collect":
        collect(args.work,args.native);collect_warm(args.work,args.native)
    else:
        if (args.native is None) == (args.native_option is None):
            summ.error("supply the public native directory once, as the second argument or with --native")
        summarize(args.package,args.native_option or args.native,args.prior,args.current,args.out,args.dataset)
