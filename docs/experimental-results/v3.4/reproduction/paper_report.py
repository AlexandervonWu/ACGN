"""Render the current report, figure and editable manuscript from released v3.4 measurements."""
import csv
import json
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

from synthetic_report import ARMS as SLOT_ARMS, read, require
from render_forms import figure

ARMS = ("raw-egraph", "raw-egraph-debruijn", "java-egglog", "java-egglog-debruijn", "slotted-egraph", "canonical", "typed-slotted-port-egraph")
NAMES = ("Raw", "Raw + De Bruijn", "Java egglog", "Java egglog + De Bruijn", "Slotted", r"\CanDis{} (Fast Rewrite)", r"\CanDis{} (Cert.-Integrated)")
def num(x): return f"{x:,}"
def fixed(x,p): return f"{x:,.{p}f}"
def tescape(text): return text.replace("_",r"\_").replace("&",r"\&")
def line(values): return " & ".join(map(str,values))+r"\\"
def put(p,text): p.write_text(text.strip()+"\n")
def section(text,start,end,new):
    require(text.count(start)==1 and text.count(end)==1,f"Ambiguous paper section {start!r} or {end!r}")
    i=text.index(start);j=text.index(end,i)
    return text[:i]+new.strip()+"\n\n"+text[j:]
def clip(text,start,new):
    require(text.count(start)==1,f"Ambiguous paper paragraph {start!r}")
    return text[:text.index(start)]+new.strip()+"\n"
def edit(p,old,new):
    txt=p.read_text();require(txt.count(old)==1,f"Paper source drift: {old}");p.write_text(txt.replace(old,new))
def table(labels,rows):
    return "\n".join((r"\begin{tabular}{@{}l"+"r"*(len(labels)-1)+r"@{}}\toprule",line(labels),r"\midrule",*(line(r) for r in rows),r"\bottomrule\end{tabular}"))
def fulltable(caption,label,table_text,position="H",size="scriptsize"):
    return "\n".join((r"\begin{table}["+position+"]",r"\centering",r"\caption{"+caption+"}",r"\label{"+label+"}",r"\\"[0]+size,r"\setlength{\tabcolsep}{2.8pt}",table_text,r"\end{table}"))
def readme_latest(h,s,previous):
    verdict=("The arms also agreed on every native program from the frozen normalized inputs." if h.get("freshNativeRanking") else "The separate v3.4 native ranking replay is pending.")
    a,p,n=h["armZeroCounts"],h["correctPools"],h["nearest"]
    return f"""## v3.4 headline results

Fast Rewrite and Certificate-Integrated returned structural distance zero on **{num(h['structuralZeros'])} of {num(h['correct'])}** correct distinct-AST student–oracle pairs. Both retained all {num(a['slotted-egraph'])} original Slotted zeros and recognized {num(h['additionalStructuralZerosVersusSlotted'])} additional pairs. All {num(h['incorrect'])} incorrect pairs had positive distance. Under the exercise commands, {num(h['command']['additionalCorrectPairs'])} further correct pairs matched a verified rule.

The {num(p['references'])} correct reference ASTs across {num(p['groups'])} pools yielded {num(p['structuralClasses'])} structural forms and {num(p['commandScopedComponents'])} fixed-command components. The two implementations agreed on all {num(n['comparisons'])} fresh ranking distances. {verdict} The v3.4 slot-typing experiment ran all {num(s['trials'])} scheduled trials. Typed slots finished {num(s['all']['typed']['completed'])}/{num(s['predicates'])} by the {s['timeoutSeconds']}-second deadline, compared with {num(s['all']['untyped']['completed'])}/{num(s['predicates'])} for untyped slots. [v3.4 results and reproduction](docs/experimental-results/v3.4/README.md) · [Paper](docs/experimental-results/v3.4/paper-v3.4.pdf) · [Editable paper sources](paper/)

"""+previous.replace("### Latest results after v3.3","### Ordered native replay after v3.3",1)

def render(repo,paper,evidence,build_readme):
    h=read(evidence/"headlines.json");s=h["synthetic"];h0=h["historicalNativeReplay"];m=read(evidence/"run-receipt.json")
    classroom=read(evidence/"classroom-example.json")
    require(classroom["runId"]==h["runId"] and classroom["jarSha256"]==m["experimentJar"]["sha256"] and all(r["fast"]==r["certified"]==7 for r in classroom["distances"]),"Unverified classroom distance")
    studies=repo/"docs/experimental-results/exhaustive-ranking-replay"
    original=read(studies/"original/summary.json")
    repaired=read(studies/"repaired/summary.json")
    require(original["nonconforming"]==386 and repaired["nonconforming"]==0 and original["rows"]==repaired["rows"]==h["nearest"]["comparisons"],"Native timeline mismatch")
    native=h.get("freshNativeRanking")
    pending="The separate v3.4 native ranking replay is pending."
    methodology=("A separate v3.4 supplement replayed both native choices for each freshly ranked pair after the timed stages finished." if native else pending)
    abstract_verdict=(r"The v3.4 native replay matched ordered actions or temporal block effects on all \replayPairs{} ranking pairs." if native else pending)
    main_verdict=(f"On the same build the native replay also matched all {num(native['rows'])} ranked pairs, starting from their frozen normalized representations." if native else pending)
    summary_verdict=(f"The native replay matched on all {num(native['rows'])} newly ranked pairs." if native else pending)
    detail_verdict=(f"The independently checked v3.4 supplement also matched {num(native['matchedModes']['FLAT_ACTIONS'])} ordered action sequences and {num(native['matchedModes']['TEMPORAL_BLOCK_EFFECTS'])} ordered temporal block-effect sequences from the frozen normalized inputs." if native else pending)
    provenance=(f"The [v3.4 native supplement](../docs/experimental-results/v3.4/independent/native/README.md) checked the newly ranked {num(native['rows'])} pairs at measured commit `{h['source']['commit']}`, with supplement ID `{native['candidateRunId']}`. It ran after the timed synthetic grid." if native else pending)
    if native:
        between=h["acrossNativeReleases"]
        if between["literalProgramCommitmentsDifferent"]:
            detail_verdict+=(f" Comparing the two repaired revisions, {num(between['literalProgramCommitmentsDifferent'])} program hashes changed. Restoring their verified process-local occurrence numbers reproduced both hashes for each pair.")
        else:
            detail_verdict+=" The ordered program hashes also matched the earlier repaired revision for every pair."
    cap=read(evidence/"capability.json");slots=read(evidence/"natural-slot-typing.json")["runs"]
    p,n,j=h["correctPools"],h["nearest"],h["pairedSummary"];a=h["armStats"];f=a[ARMS[-2]];cert=a[ARMS[-1]]; c=h["command"];cfg=h["protocol"]
    slotmap={row["engine"]:row for row in slots}
    slots=[slotmap["slotted-egraph"],slotmap["slotted-egraph-typed"]]
    with (evidence/"correct-pools.csv").open() as stream: pools=list(csv.DictReader(stream))
    by_pool=defaultdict(list)
    for r in sorted(pools,key=lambda v:(v["questionSet"],int(v["invariantId"].removeprefix("inv")))):
        by_pool[r["questionSet"]].append((r["invariantId"],int(r["references"]),int(r["structuralClasses"]),int(r["commandScopedComponents"])))
    figure(by_pool,evidence/"forms-by-invariant.pdf")
    shutil.copyfile(evidence/"forms-by-invariant.pdf",paper/"figures/forms-by-invariant.pdf")
    shutil.copyfile(evidence/"repair-coverage.pdf",paper/"figures/historical_repair_coverage.pdf")
    for name in ("completion-grid.pdf","engine-speedup-surface.pdf","wall-speedup-surface.pdf"):
        shutil.copyfile(evidence/"synthetic"/"plots"/name,paper/"figures"/name)
    for k,v in {"histFiles":h["dataset"]["fileCount"],"histPairedZeros":h["structuralZeros"],"histScopedAdditional":c["additionalCorrectPairs"],"histStudentSlotted":h["armZeroCounts"]["slotted-egraph"],"histReferences":p["references"],"histPools":p["groups"],"histForms":p["structuralClasses"],"histComponents":p["commandScopedComponents"],"histReferenceZeros":p["structuralZeros"],"histIncorrect":h["incorrect"]}.items():
        path=paper/"historical-values.tex"; pattern=r"(\\newcommand\{\\"+k+r"\}\{)[^}]*\}"
        body,changed=re.subn(pattern,lambda q:q[1]+num(v)+"}",path.read_text());require(changed==1,f"Unbound macro {k}");path.write_text(body)
    put(paper/"historical-abstract.tex",r"""In the v3.4 full-corpus experiment both rewrite paths found \histPairedZeros{} correct distinct-AST pairs at distance zero, including all \histStudentSlotted{} original Slotted zeros. Neither path assigned zero to a labeled incorrect pair. Rules checked under the exercise commands recognized \histScopedAdditional{} further correct pairs. The \histReferences{} reference ASTs yielded \histForms{} structural forms and \histComponents{} fixed-command components. """+
        f"Typed slots completed {num(s['all']['typed']['completed'])} of {num(s['predicates'])} synthetic predicates within {s['timeoutSeconds']} seconds, compared with {num(s['all']['untyped']['completed'])} for untyped slots. "+abstract_verdict)
    intro=paper/"intro_compressed.tex";intro.write_text(clip(intro.read_text(),"In a supervised run over",f"""The v3.4 experiment covered {num(h['dataset']['fileCount'])} Alloy4Fun files. Both rewrite paths recognized {num(h['structuralZeros'])} of {num(h['correct'])} correct student--oracle pairs with distinct ASTs, including all {num(h['armZeroCounts']['slotted-egraph'])} original Slotted zeros and {num(h['additionalStructuralZerosVersusSlotted'])} additional pairs. All {num(h['incorrect'])} incorrect pairs had positive distance. Across {num(p['groups'])} invariant pools, {num(p['references'])} correct reference ASTs yielded {num(p['structuralClasses'])} structural forms and {num(p['commandScopedComponents'])} fixed-command components. Mean distance to the nearest correct reference was {n['means']['rawAstDistance']:.3f} raw-AST edits and {n['means']['canonicalDistance']:.3f} edits under the rewrite metric."""))
    ev=paper/"eval_compressed.tex";body=ev.read_text()
    body=section(body,"The Alloy case study",r"\subsection{Implementation",rf"""The v3.4 experiment at \texttt{{{h['source']['commit'][:8]}}} used the Alloy~6 parser, Kodkod, SAT4J and Pardinus. We reran the student--oracle comparisons, full reference rankings, seven-arm natural ablation, controlled capability benchmark, and both natural and synthetic slot-typing comparisons. {methodology}""")
    body=section(body,"Both implementations selected","To isolate representation choices",rf"""The implementations agreed on every student--oracle distance and on all {num(n['comparisons'])} reference-ranking distances in v3.4. {main_verdict}""")
    java=re.search(r'openjdk version "([^"]+)"',h["runtime"]["java"]);require(java,"Missing JVM version")
    body=section(body,"The Alloy4Fun snapshot",r"\subsection{How many",rf"""The Alloy4Fun snapshot~\cite{{alloy4funDataset2023,alloy4fun,novice}} contains {num(h['dataset']['fileCount'])} student--oracle files across {p['groups']} invariant pools and {len(by_pool)} problem variants. We account separately for {num(h['astIdentical'])} files with identical student and oracle ASTs. Of the {num(h['measured'])} remaining pairs, {num(h['correct'])} carry the \texttt{{CORRECT}} label and {num(h['incorrect'])} carry an incorrect label. The natural and controlled runs used OpenJDK~{java[1]}, {cfg['workers']} workers, an {cfg['heap'].lower().removesuffix('g')}\,GiB JVM heap limit and seed \texttt{{{cfg['seed']}}}. A structural zero denotes equality under the implemented rewrite theory.""")
    body=section(body,"Both paths returned structural distance",r"\subsection{How does",rf"""Both paths returned structural distance zero on \textbf{{{num(h['structuralZeros'])}}} correct pairs ({100*h['structuralZeros']/h['correct']:.2f}\% of {num(h['correct'])}) and on zero of {num(h['incorrect'])} incorrect pairs.

The larger endpoint in each pair averaged {j['averageRawAstSize']:.3f} raw AST nodes, {j['averageCanonicalFormSize']:.3f} repair-projection units and {j['averageCanonicalRepresentativeTreeSize']:.3f} representative-tree nodes. Mean paired distance was {j['averageDistance']:.3f} for the repair projection, {j['averageRawAstTreeDistance']:.3f} for raw ASTs, {j['averagePredicateBodyLevenshteinDistance']:.3f} for predicate text and {j['averageCanonicalRepresentativeTreeDistance']:.3f} for representative trees.""")
    body=section(body,"For each of",r"\subsection{What does",rf"""For each of {num(h['incorrect'])} incorrect submissions, the augmenter searched the full reference pool for its invariant. The pools contain {num(n['augmenterSummary']['uniqueCorrectStudentReferences'])} distinct student references and {num(n['augmenterSummary']['oracleReferences'])} oracles. All {num(n['comparisons'])} measured distances were positive. Mean nearest distance was {n['means']['rawAstDistance']:.3f} raw-AST edits and {n['means']['canonicalDistance']:.3f} \CanDis{{}} edits.

\input{{historical-figure}}

Figure~\ref{{fig:distance-coverage}} counts each submission once per metric at each inclusive edit radius. At ten edits, {num(n['coverage']['rawAstDistance']['10'])} submissions had a raw-AST reference within reach, compared with {num(n['coverage']['canonicalDistance']['10'])} under \CanDis{{}}. The metrics can select different nearest references.""")
    body=section(body,"Rules matched",r"\input{historical-addendum}",rf"""Rules matched {num(c['matchedPaths'])} student--oracle pairs, including {num(c['additionalCorrectPairs'])} correct pairs with positive structural distance. All {num(p['pairs'])} within-pool reference pairs had compatible command contexts, and {num(p['matches'])} matched a rule.

To count \emph{{structural forms}}, we connect references at structural distance zero within each invariant pool and count the connected components. Adding the command-specific edges gives the \emph{{fixed-command components}}. For example, two classroom predicates require each teacher to teach a class. One tests \texttt{{some t.Teaches}} and the other \texttt{{\#t.Teaches > 0}}. Both rewrite paths assign them structural distance seven. Their command caps the number of classes at three and uses four-bit integers. At those bounds Alloy found no counterexample to their equivalence. Across all {num(p['references'])} references, {num(p['structuralClasses'])} structural forms gave {num(p['commandScopedComponents'])} fixed-command components. Both rewrite paths retained all {num(h['slottedReferenceZeros'])} original Slotted reference zeros and recognized {num(p['structuralZeros']-h['slottedReferenceZeros'])} more.""")
    cap_totals={a:sum(x["arms"][a]["zero"] for x in cap["families"]) for a in ARMS}
    perm=next(x for x in cap["families"] if x["family"]=="binder_permutation")
    eff=[]
    for key,label in zip(ARMS[:-1],NAMES[:-1]):
        arm=a[key];label=r"\CanDis{}" if key=="canonical" else label
        eff.append([label,f"{num(arm['correctEquivalentPairs'])} ({100*arm['correctEquivalentPairs']/h['correct']:.3f}"+r"\%)",num(arm['incorrectEquivalentPairs']),fixed(arm['averageDistance'],3),f"{num(cap_totals[key])}/{num(cap['pairCount'])}",f"{num(perm['arms'][key]['zero'])}/{num(perm['arms'][key]['evaluated'])}"])
    body=section(body,"The seven-arm natural experiment",r"\subsection{When do",rf"""The seven-arm natural comparison found {num(h['structuralZeros'])} correct zeros on each \CanDis{{}} path, including {num(h['additionalStructuralZerosVersusSlotted'])} beyond Slotted. Table~\ref{{tab:eval-effectiveness}} also reports recognition across {num(len(cap['families']))} controlled transformation families.

"""+fulltable("Natural-corpus effectiveness and controlled capability coverage.","tab:eval-effectiveness",table(["Arm","Correct $d=0$","Incorrect $d=0$","Mean dist.","Cap. all","Binder perm."],eff),"t")+rf"""

Bounded Alloy checks found no counterexample for any of the {num(h['naturalSemanticClaims'])} distinct natural zero claims under the recorded commands. All seven arms rejected the {h['rejectedProbes']} negative probes. The capability study checked {h['capabilityBoundedChecks']} sampled transformations against their source models.""")
    match=s["matched"];alls=s["all"];rat=s["ratioOfMatchedMedians"];multi=s["multiType"]
    body=section(body,"The historical v3 experiment",r"\subsection{What is the runtime",rf"""The v3.4 grid comprised {num(s['sourceModels'])} pairs ({num(s['predicates'])} predicates) spanning $2\le N\le10$ outer bindings and $1\le M\le N$ types. Each of the {s['cells']} cells contains ten predicates per arm. The harness ran {num(s['trials'])} trials in {s['workers']} isolated JVMs with {s['heap'].removesuffix('m')}\,MiB per JVM and a {s['timeoutSeconds']}-second deadline per predicate and arm.

Typed slots completed \textbf{{{num(alls['typed']['completed'])}/{num(s['predicates'])}}} trials and untyped slots completed \textbf{{{num(alls['untyped']['completed'])}/{num(s['predicates'])}}}. The remaining {num(alls['typed']['timeouts'])} typed and {num(alls['untyped']['timeouts'])} untyped observations reached the deadline. On predicates with more than one type, typed slots completed {num(multi['typed']['completed'])}/{num(multi['typed']['trials'])} and untyped slots completed {num(multi['untyped']['completed'])}/{num(multi['untyped']['trials'])}.

\begin{{figure}}[tbp]
\centering
\includegraphics[width=0.94\linewidth]{{figures/completion-grid.pdf}}
\vspace{{2pt}}
\includegraphics[width=0.72\linewidth]{{figures/engine-speedup-surface.pdf}}
\caption{{v3.4 synthetic grid. The upper panels show completions within {s['timeoutSeconds']} seconds. The lower surface shows the mean paired $\log_{{10}}(\mathrm{{untyped}}/\mathrm{{typed}})$ engine time across the {s['completeCells']} cells in which all ten predicates finished in both arms.}}
\label{{fig:synthetic-grid}}
\end{{figure}}

For the {num(s['jointlyCompleted'])} predicates completed by both arms, median engine elapsed time was {match['untyped']['medianEngineSeconds']:.6f}\,s untyped and {match['typed']['medianEngineSeconds']:.6f}\,s typed ({rat['medianEngineSeconds']:.2f}$\times$). Median end-to-end time was {match['untyped']['medianWallSeconds']:.6f}\,s and {match['typed']['medianWallSeconds']:.6f}\,s ({rat['medianWallSeconds']:.2f}$\times$). These ratios use the two medians over the same successful predicates. Figure~\ref{{fig:synthetic-grid}} reports completion separately to show the censored cases.

In the matched natural slot-typing study, the untyped and typed arms recognized {num(slots[0]['equivalentPairs'])} and {num(slots[1]['equivalentPairs'])} pairs, respectively. Their summed engine CPU times were {slots[0]['engineCpuNanos']/1e9:.3f}\,s and {slots[1]['engineCpuNanos']/1e9:.3f}\,s.""")
    runtime=[[name,fixed(a[key]["wallNanos"]/1e9,3),fixed(a[key]["engineCpuNanos"]/1e9,3),fixed(a[key]["maxFileWallSeconds"],3),fixed(a[key]["peakUsedHeapBytes"]/2**20,1),fixed(a[key]["maximumRssKb"]/1024,1)] for key,name in zip(ARMS,NAMES)]
    body=section(body,"Fast Rewrite completed",r"\subsection{Scope and limitations}",rf"""Fast Rewrite completed its natural ablation arm in {f['wallNanos']/1e9:.3f}\,s with {fixed(f['maximumRssKb']/1024,1)}\,MiB maximum RSS. Certificate-Integrated took {cert['wallNanos']/1e9:.3f}\,s with {fixed(cert['maximumRssKb']/1024,1)}\,MiB maximum RSS. The two paths' resource measurements include each complete structural-ablation arm.

"""+fulltable("Natural-ablation runtime and memory, one fresh process per arm.","tab:eval-runtime",table(["Arm","Arm wall (s)","Eng. CPU (s)","Max file (s)","Heap (MiB)","RSS (MiB)"],runtime),"t")+r"""

The study did not profile the share of time spent in individual certificate checks or graph operations.""")
    ev.write_text(body)
    add=paper/"historical-addendum.tex";txt=add.read_text()
    txt=txt.replace(r"\paragraph{Historical retention and native replay.}",r"\paragraph{Historical retention and the earlier native replay.}")
    txt=txt.replace("The native checker replayed",rf"On the historical baseline at \texttt{{{original['measuredCommit'][:8]}}}, the native checker replayed")
    txt=txt.replace("Across all "+r"\replayPairs{}"+" ranked pairs the repaired engines matched on",rf"The repaired census at \texttt{{{repaired['measuredCommit'][:8]}}} found zero disagreements across all \replayPairs{{}} ranked pairs. The engines matched on")
    txt=txt.replace("All 61,598 student--oracle and 19,271 zero-distance reference replays also","In that study, all 61,598 student--oracle and 19,271 zero-distance reference replays also")
    txt=txt.replace("The release gate checks these", "That study added a release gate for these")
    txt+="\n\n"+rf"In the v3.4 run the paired benchmark replayed all {num(h['measured'])} student--oracle comparisons and the regression gate replayed {num(h['freshHistoricalPaidGate']['pairs'])} ranking pairs in both directions. {detail_verdict}"
    put(add,txt)
    con=paper/"conclusion_compressed.tex";con.write_text(section(con.read_text(),"Both Alloy rewrite paths",r"\label{end:main-text}",rf"""In v3.4 the two Alloy paths recognized {num(h['additionalStructuralZerosVersusSlotted'])} correct student--oracle pairs beyond original Slotted and assigned zero to no incorrect submission. Fixed-command rules recognized {num(c['additionalCorrectPairs'])} further correct pairs. {summary_verdict} The fresh synthetic grid quantifies the completion and timing differences due to typed slot partitions."""))
    appendix(repo,paper,evidence,h,s,cap,slots,by_pool,runtime)
    put(paper/"PROVENANCE_NOTE.md",f"""# v3.4 paper provenance

Natural and controlled results and the nearest-distance figure come from full run `{h['runId']}` at `{h['source']['commit']}`. The synthetic grid is a fresh run `{s['runId']}` with SHA-256 `{s['inputHashes']['trials.jsonl']}` for its complete 1,080-trial ledger. The archive preserves the exact source identities, deadline outcomes, matched timings and plotted cell values. Run identifiers, per-stage settings and SHA-256 bindings are available in the [v3.4 evidence](../docs/experimental-results/v3.4/README.md).

The separate [exhaustive native replay](../docs/experimental-results/exhaustive-ranking-replay/README.md) established the 1,894,168 ordered-program comparisons on measured revision `{h0['commit']}`. {provenance}""")
    readme=(repo/"README.md").read_text()
    old=readme[readme.index("### Latest results after v3.3"):readme.index("### v3.3 full-corpus results")]
    readme=readme.replace(old,readme_latest(h,s,old))
    readme=readme.replace("## Headline Results","## Archived v3 headline results (November 2026)",1)
    readme=section(readme,"The latest [exhaustive ranking replay]","The previous full study suite ran on", "The [v3.4 headline results](#v34-headline-results) give the current measurements.")
    readme=readme.replace("The previous full study suite ran on","The archived v3 full study suite ran on",1)
    readme=readme.replace("The current figures below come","The historical v2.15 figures below come",1)
    readme=readme.replace("The bounded semantic checker covers the current seven-arm union","The historical bounded semantic checker covered the seven-arm union",1)
    readme=readme.replace("Both current distance stages used pool size 100","Both archived distance stages used pool size 100",1)
    readme=readme.replace("- [Current seven-arm ablation report](egraph_ablation/summary.md)","- [v3.4 seven-arm natural ablation](docs/experimental-results/v3.4/seven-arm-run.md)\n- [Earlier seven-arm ablation](egraph_ablation/summary.md)",1)
    build_readme.write_text(readme)

def appendix(repo,paper,evidence,h,s,cap,slots,by_pool,runtime):
    d=h["pairedSummary"];n=h["nearest"];p=h["correctPools"];a=h["armStats"];synth=s
    target=paper/"tables"
    put(target/"table1_v3.tex",fulltable("Mean size of the larger endpoint in each paired comparison, in representation-specific units.","tab:compact",table(["Representation","Mean units"],[
        ["Raw Alloy AST",fixed(d["averageRawAstSize"],3)],[r"\CanDis{} repair observation",fixed(d["averageCanonicalFormSize"],3)],[r"\CanDis{} representative tree",fixed(d["averageCanonicalRepresentativeTreeSize"],3)]])))
    poolrows=[]
    for name,rows in by_pool.items():
        poolrows.append([r"\texttt{"+tescape(name)+"}",*[num(sum(r[i] for r in rows)) for i in (1,2,3)]])
    poolrows.append(["Total",num(p["references"]),num(p["structuralClasses"]),num(p["commandScopedComponents"])])
    put(target/"table2_v3.tex",fulltable("Reference counts in v3.4. Each problem total sums its invariant pools.","tab:truth_metrics",table(["Problem","Reference ASTs","Structural forms","Fixed-command components"],poolrows)))
    sizetab=table(["Distance","Unit","Paired mean","Nearest mean"],[
        ["Levenshtein","characters",fixed(d["averagePredicateBodyLevenshteinDistance"],3),fixed(n["means"]["levenshteinDistance"],3)],
        ["Raw Alloy AST","AST nodes",fixed(d["averageRawAstTreeDistance"],3),fixed(n["means"]["rawAstDistance"],3)],
        [r"\CanDis{}","repair units",fixed(d["averageDistance"],3),fixed(n["means"]["canonicalDistance"],3)],
        ["Representative TED","tree edits",fixed(d["averageCanonicalRepresentativeTreeDistance"],3),"---"]])
    small=table(["Edit radius","Raw AST","Rewrite","Relative radius","Raw AST","Rewrite"],[
        [r"$\le "+str(rad)+"$",num(n["coverage"]["rawAstDistance"][str(rad)]),num(n["coverage"]["canonicalDistance"][str(rad)]),
         r"$\le "+str(rel)+r"\%$",num(n["relativeCoverage"]["rawAstDistance"][str(rel)]),num(n["relativeCoverage"]["canonicalDistance"][str(rel)])]
        for rad,rel in zip((1,2,5,10),(5,10,20,50))])
    put(target/"table3_v3.tex",fulltable("Mean distances and the number of submissions within each nearest-reference radius. Relative radii count distance as a fraction of the measured representation size.","tab:distance-summary",sizetab+"\n\n"+r"\medskip"+"\n"+small))
    e=[]
    for key,name in zip(ARMS[:-1],NAMES[:-1]):
        v=a[key];e.append([r"\CanDis{}" if key=="canonical" else name,num(v['correctEquivalentPairs']),num(v['incorrectEquivalentPairs']),fixed(v['averageDistance'],3),fixed(v['averageCorrectDistance'],3),fixed(v['averageIncorrectDistance'],3),f"{v['p50Distance']} / {v['p95Distance']}"])
    put(target/"table6_v3.tex",fulltable("Natural ablation in v3.4. Means are over all eligible pairs or the indicated label subset. The percentiles refer to all eligible pairs.","tab:ablation-natural",table(["Arm","Correct zero","Incorr. zero","All mean","Corr. mean","Inc. mean","P50 / P95"],e)))
    frows=[]
    for family in cap["families"]:
        frows.append([tescape(family["displayName"]),*[num(family["arms"][key]["zero"]) for key in ARMS[:-1]]])
    frows.append(["All families",*[num(sum(f["arms"][k]["zero"] for f in cap["families"])) for k in ARMS[:-1]]])
    put(target/"table7_v3.tex",fulltable("Correct transformations recognized by each engine. Var. denotes Java egglog and DB denotes De Bruijn indexing.","tab:capability-benchmark",table(["Family","Raw","Raw+DB","Var.","Var.+DB","Slotted",r"\CanDis{}"],frows)))
    slotrows=[[name,num(r["equivalentPairs"]),fixed(r["averageDistance"],3),fixed(r["processElapsedSeconds"],3),fixed(r["engineCpuNanos"]/1e9,3),fixed(r["peakUsedHeapBytes"]/2**20,1),fixed(r['maximumRssKb']/1024,1)] for name,r in zip(("Untyped","Typed"),slots)]
    def median(v):
        return fixed(v,3) if v is not None else "---"
    def synthetic_row(label,arms):
        return [label,num(arms["untyped"]["trials"]),*[num(arms[k]["completed"]) for k in SLOT_ARMS],
                *[median(arms[k]["medianEngineSeconds"]) for k in SLOT_ARMS],*[median(arms[k]["medianWallSeconds"]) for k in SLOT_ARMS]]
    srows=[synthetic_row(str(i),s['byBinding'][str(i)]) for i in range(2,11)]
    srows += [synthetic_row("All",s["all"]),synthetic_row("Matched",s["matched"])]
    head=r"""\begin{tabular}{@{}lrrrrrrr@{}}\toprule
& & \multicolumn{2}{c}{Completed} & \multicolumn{2}{c}{Med. engine (s)} & \multicolumn{2}{c}{Med. wall (s)}\\
$N$ & Predicates & Untyped & Typed & Untyped & Typed & Untyped & Typed\\\midrule"""
    put(target/"table8_v3_typing.tex",fulltable("v3.4 slot typing. The upper table measures the natural corpus. The lower table retains all synthetic predicate attempts and reports median time among completions. The matched row uses predicates that completed in both arms.","tab:typing-ablation",table(["Natural slots","Zeros","Mean","Process (s)","CPU (s)","Heap (MiB)","RSS (MiB)"],slotrows)+"\n\n"+r"\medskip"+"\n"+head+"\n"+"\n".join(line(r) for r in srows)+"\n"+r"\bottomrule\end{tabular}"))
    panel=paper/"figures/scoped-by-invariant.tex";panel.write_text(panel.read_text().replace("v3.3","v3.4"))
    ap=paper/"appendix_eval.tex";body=ap.read_text()
    body=section(body,"The following appendix",r"\subsection{Pipeline Variants}",r"The tables and plots in this appendix use the v3.4 measurements reported in Section~\ref{sec:evaluation}.")
    astart=body.index(r"\caption{Synthetic typed-versus-untyped end-to-end JVM speedup")
    replacement=rf"""\caption{{Synthetic untyped-to-typed end-to-end elapsed-time ratio. The surface uses the {s['completeCells']}/{s['cells']} complete matched cells and leaves censored cells open. It complements Figure~\ref{{fig:synthetic-grid}}.}}
"""
    body=body[:astart]+replacement+body[body.index(r"\label{fig:synthetic-wall-surface}",astart):]
    body=clip(body,"The natural checker evaluated",rf"""The natural checker tested {num(h['naturalSemanticClaims'])} distinct zero claims at their recorded command bounds. It found no counterexamples. All seven arms rejected the {h['rejectedProbes']} negative controls. The capability study ran {h['capabilityBoundedChecks']} bounded source checks.

\subsection{{Reproduction identifiers}}
\begingroup
\def\UrlBreaks{{\do\-\do\_\do\/\do0\do1\do2\do3\do4\do5\do6\do7\do8\do9}}
\Urlmuskip=0mu plus 1mu\relax
The v3.4 natural and controlled run is \path{{{h['runId']}}} at commit \path{{{h['source']['commit']}}}. The corpus SHA-256 is \path{{{h['dataset']['sha256']}}}. The run used {h['protocol']['workers']} workers, an {h['protocol']['heap'].removesuffix('g')}\,GiB JVM heap and seed \texttt{{{h['protocol']['seed']}}}.
The synthetic run is \path{{{s['runId']}}}, with source-manifest SHA-256 \path{{{s['sourceManifestSha256']}}}. It used {s['workers']} JVMs, {s['heap'].removesuffix('m')}\,MiB each, seed \texttt{{{s['seed']}}} and a {s['timeoutSeconds']}-second deadline for each predicate and arm. The release includes the complete trial ledger and matched grid cells.
\endgroup""")
    ap.write_text(body)
    af=paper/"appendix_formal.tex";txt=af.read_text().replace("Bounded Alloy checked 5,137 natural zero claims in the full\nexperiment",f"Bounded Alloy checked {num(h['naturalSemanticClaims'])} natural zero claims in the v3.4\nexperiment")
    txt=txt.replace("The native checker starts at the frozen normalized IR. It replayed both",r"The native checker starts at the frozen normalized IR. In the earlier exhaustive study at \texttt{177500af}, it replayed both")
    native=h.get("freshNativeRanking")
    addendum=(f"The v3.4 supplement repeated all {num(native['rows'])} ranked comparisons at the release commit." if native else "The separate v3.4 native ranking replay is pending.")
    txt=txt.replace("The checks include the source",addendum+" The checks include the source")
    af.write_text(txt)
