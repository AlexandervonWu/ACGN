"""Render text quantities, timing and command-distance tables from one verified study."""
import argparse
from collections import Counter
from datetime import datetime
import csv
import gzip
import hashlib
import json
from pathlib import Path

from render_study import ARMS, CANDIS, CERTIFIED, load_study, panel, release_label, require, row, table, study_inputs
from study_reuse import DISCOVERY, HISTORICAL, RESULTS, reference_reuse, rule_reuse


def release_timings(study, h):
    """Distinguish each whole ranking stage from the single JVM it launched."""
    previous, current = json.loads((study.parent / "load.json").read_bytes())
    require(current["runId"] == h["runId"], "Load report covers a different study")
    prior = {"v3.8.4": "v3.8.3", "v3.8.5": "v3.8.4"}[release_label(h)]
    numbers = {}
    for label, root, report in (("Prior", RESULTS / prior / "headline", previous),
                                ("Current", study, current)):
        schedule = json.loads((root / "ranking-schedule.json").read_bytes())
        stage, = schedule["stages"]
        require(not schedule["split"] and report["runId"] == schedule["runId"]
                and schedule["sourceSha256"] == h["dataset"]["sha256"],
                "Expected a single ranking JVM on the same files")
        duration = datetime.fromisoformat(stage["end"]) - datetime.fromisoformat(stage["start"])
        numbers["Study" + label + "Jvm"] = f"{duration.total_seconds():.3f}"
        for key in ("ranking", "full", "synthetic"):
            numbers["Study" + label + key.title()] = f"{report[key]['elapsedSeconds']:,.3f}"
    return numbers


def render(study):
    h, natural, cap, pools = load_study(study)
    edition = release_label(h)
    archived = edition == "v3.8"
    # Only the rule-tier and exclusion experiments retain the original producer.
    original = h if archived else study_inputs(HISTORICAL)[0]
    require(original["edition"] == "v3.8" and original["dataset"]["sha256"] == h["dataset"]["sha256"]
            and original["statuses"] == h["statuses"], "Discovery study used a different cohort")
    hashes = dict(line.split("  ", 1)[::-1] for line in (study / "HEADLINE-SHA256SUMS").read_text().splitlines())

    def bound(name):
        path = study / name
        require(hashlib.sha256(path.read_bytes()).hexdigest() == hashes[name], "Changed input " + name)
        return path

    by_group = {k: Counter() for k in ("Correct", "Incorrect", "All")}
    exceptions = set()
    witnesses = Counter()
    with (Path(__file__).resolve().parents[2] / "docs/predicate-rules/residual-review.csv").open(newline="") as stream:
        expected = {r["path"] for r in csv.DictReader(stream) if r["resolution"] == "COUNTERMODEL"}
    with gzip.open(bound("paired-comparisons.jsonl.gz"), "rt") as stream:
        for record in map(json.loads, stream):
            command, = record["decisions"]
            d, score = record["distance"], command["comparisonDistance"]
            correct = record["status"] == "CORRECT"
            require((record["leftStructuralKey"] == record["rightStructuralKey"]) == (d == 0)
                    and (command["leftCanonicalKey"] == command["rightCanonicalKey"]) == (score == 0)
                    and score == (0 if command["rules"] else d) and (correct or d > 0)
                    and (not command["rules"] or command["native"] == "UNSAT"),
                    "Unexpected root keys or scores for " + record["path"])
            if d == 0:
                if record["jointRootRules"]:
                    witnesses["joint"] += 1
                elif record["originalRootWitness"]:
                    witnesses["original"] += 1
                elif record["leftRootRules"] or record["rightRootRules"]:
                    witnesses["individual"] += 1
                else:
                    witnesses["other"] += 1
            if not correct and score == 0:
                exceptions.add(record["path"])
            for name in ("All", "Correct" if correct else "Incorrect"):
                by_group[name].update(pairs=1, structural=d, scoped=score, zeros=d == 0, equal=score == 0,
                                      hits=bool(command["rules"]))
    gains = h["command"]["additionalCorrectPairs"]
    require(by_group["All"]["zeros"] == h["structuralZeros"]
            and by_group["All"]["hits"] == h["command"]["matchedPaths"]
            and exceptions == expected and len(exceptions) == by_group["Incorrect"]["equal"] == 303
            and gains == 0 and by_group["Correct"]["equal"] == h["structuralZeros"] == h["correct"]
            and by_group["All"]["pairs"] == h["measured"] and by_group["Correct"]["pairs"] == h["correct"]
            and by_group["Incorrect"]["pairs"] == h["incorrect"], "Pair totals differ")
    means = table("v38-means", "Student--oracle distances on distinct ASTs. "
                  "Scoped scores use the original exercise check. Labels also reflect counterexamples "
                  "at other scopes, integer widths and observation times.", 3,
                  panel(row("Class", "Pairs", r"Structural $d=0$", r"Scoped $d=0$", "Mean structural", "Mean scoped"),
                        [row(name, x["pairs"], x["zeros"], x["equal"], f"{x['structural']/x['pairs']:.3f}",
                             f"{x['scoped']/x['pairs']:.3f}") for name, x in by_group.items()]))
    arms = h["armStats"]
    engine_names = dict(ARMS)
    engine_names["canonical"] = CANDIS + " (Fast)"
    engine_names[CERTIFIED] = CANDIS + " (Certified)"
    times = []
    for key, label in engine_names.items():
        arm = arms[key]
        times.append(row(label, f"{arm['processElapsedSeconds']:.2f}", f"{arm['engineCpuNanos']/1e9:,.2f}",
                         f"{arm['maxFileWallSeconds']:.3f}", f"{arm['peakUsedHeapBytes']/2**20:,.1f}",
                         f"{arm['maximumRssKb']/1024:,.1f}"))
    runtime = table("eval-runtime", "Natural ablation in a fresh 16-worker JVM for each arm. "
                    "CPU time sums worker measurements. RSS is the maximum resident set size.", 3,
                    panel(row("Arm", "Wall (s)", "CPU (s)", "Max file (s)", "Heap (MiB)", "RSS (MiB)"), times))
    discovery = DISCOVERY
    tiers = json.loads((discovery / "tiers.json").read_bytes())
    require((tiers["correct"], tiers["incorrect"]) == (h["correct"], h["incorrect"])
            and [x["tier"] for x in tiers["tiers"]] == [1, 2, 3, 4]
            and tiers["tiers"][0]["correct"] == original["armStats"]["slotted-egraph"]["correctEquivalentPairs"]
            and tiers["tiers"][-1]["correct"] == original["structuralZeros"]
            and not any(x["incorrect"] for x in tiers["tiers"]), "Tier cohort mismatch")
    labels = ("Typed slotted e-graph, binders, ACI", "Relational core incl. RexGen (ABZ 2018)",
              "+ Reusable predicate laws", "+ 1,354 indexed predicate certificates")
    tier_rows = []
    for x, label in zip(tiers["tiers"], labels, strict=True):
        tier_rows.append(row(str(x["tier"]) + r"\quad " + label, x["correct"],
                             f"{100*x['correct']/h['correct']:.2f}" + r"\%",
                             x.get("gained", "--"), x.get("lost", "--"), x["incorrect"]))
    tier_caption = ("Structural matches by rule tier. " if archived else
                    "Structural matches by rule tier in the archived v3.8 experiment. ")
    effectiveness = table("eval-effectiveness",
                          tier_caption + "Gains and losses compare correct pairs "
                          "with the preceding row. Tier 4 measures certified closure on the development corpus.", 3.5,
                          panel(row("Tier and available laws", "Correct", "Recall", "Gain", "Loss", "Incorrect"),
                                tier_rows))

    usage = (json.loads((discovery / "reuse.json").read_bytes()) if archived
             else rule_reuse(study, h, hashes))
    premises = json.loads((discovery / "premises.json").read_bytes())
    cohort = usage["cohorts"]["all"]
    require(usage["commit"] == h["source"]["commit"] and usage["pairedSha256"] == hashes["paired-comparisons.jsonl.gz"]
            and usage["runId"] == h["runId"] and cohort["exercises"] == h["correctPools"]["groups"]
            and cohort["rows"] == h["measured"], "Rule-use cohort mismatch")
    use, positive = cohort["views"]["any"], usage["cohorts"]["correct"]["views"]["any"]
    rows = []
    for label, kind, counts in [
        ("Side rules", "side", premises["original"]["side"]),
        ("Families", "family", premises["ranked_and_more_families"]),
        ("Variants", "variant", premises["original"]["ranked_and_more"]),
        ("Indexed", "indexed", premises["original"]["indexed"]),
    ]:
        x = use[kind]
        spans = x["exercises"]
        hist = {int(n): v for n, v in counts["histogram"].items()}
        require(x["total"] == counts["entries"] == sum(hist.values()) ==
                spans["zero"] + spans["one"] + spans["atLeastTwo"], "Rule-count mismatch " + kind)
        rows.append(row(label, x["total"], spans["zero"], spans["one"], spans["atLeastTwo"],
                        x["models"]["atLeastTwo"], hist[0], hist[1],
                        sum(hist.get(n, 0) for n in range(2, 5)), sum(v for k, v in hist.items() if k >= 5)))
    library = table("library", "Reuse of structural rules across exercises and model directories, "
                    "and explicit premises per library entry. Families and their variants are two views "
                    "of the same laws. The inventory includes rules restricted to commands.", 3.4,
                    panel(row("Unit", "Total", "0", "1", r"$\geq 2$", r"$\geq 2$", "0", "1", "2--4", r"$\geq 5$"), rows,
                          extra=r" & & \multicolumn{3}{c}{Exercises} & Models & \multicolumn{4}{c}{Premises}\\"
                                r"\cmidrule(lr){3-5}\cmidrule(lr){6-6}\cmidrule(l){7-10}"))

    transfer = json.loads((discovery / "transfer.json").read_bytes())
    require(transfer["middleTextSha256"] == tiers["middleTextSha256"]
            and transfer["measuredJarSha256"] == original["provenance"]["sha256"]
            and transfer["indexedKeys"] == use["indexed"]["total"]
            and transfer["structuralKeys"] == use["indexed"]["structuralEligible"],
            "Different transfer inputs")
    folds = []
    for level, label in (("exercise", "One exercise"), ("model", "One model directory")):
        test = transfer[level]
        require(test["positives"] == h["correct"] and test["tier3"] == tiers["tiers"][2]["correct"]
                and test["transfer"] == test["retained"] + test["gains"]
                and test["tier3"] == test["retained"] + test["losses"]
                and test["folds"] == usage["cohorts"]["correct"][level+"s"], "Fold mismatch " + level)
        folds.append(row(label, test["folds"], test["transfer"],
                         f"{100*test['transfer']/test['positives']:.2f}" + r"\%",
                         test["gains"], test["losses"], test["foldsWithGains"]))
    losses = json.loads((discovery / "losses.json").read_bytes())
    require(len(losses) == 2 * (transfer["exercise"]["losses"] + transfer["model"]["losses"])
            and len({x["path"] for x in losses}) == len(losses) // 2 == 8
            and all(x["left"] == x["joint"] == "[]" and
                    ((x["score"] == 0 and x["omit"] and "RANKED:fieldDomain:" in x["right"])
                     or (x["score"] == 5 and not x["omit"] and "RESIDUAL:78ec28d4" in x["right"]))
                    for x in losses), "Unexpected loss-control outcome")
    transfer_caption = ("Transfer of indexed laws on the same correct pairs. " if archived else
                        "Transfer of indexed laws on the same correct pairs in v3.8. ")
    holdout = table("transfer", transfer_caption +
                    "Each fold omits the indicated examples from both the theorem and template indices. "
                    "Gains and losses are relative to Tier 3.", 3.5,
                    panel(row("Withheld", "Folds", "Matches", "Recall", "Gain", "Loss", "Folds gaining"), folds))

    nearest, grid, pool = h["nearest"], h["synthetic"], h["correctPools"]
    run_ids = (("Five-stage " + edition + " run", h["runId"]),)
    if archived:
        run_ids = (("Paired run", json.loads(bound("reproduction/stage1-manifest.json").read_bytes())["runId"]),
                   ("Continuation", h["runId"]))
    reproduction = table("reproduction", "Identifiers of the measured artifacts. The release receipt "
                         "gives the complete Git and SHA-256 digests.", 4,
                         panel(row("Artifact", "Identifier"),
                               [row(label, r"\texttt{" + value + "}") for label, value in (
                                   *run_ids, ("Synthetic grid", grid["runId"]),
                                   ("Producer commit (prefix)", h["source"]["commit"][:16]),
                                   ("Corpus SHA-256 (prefix)", h["dataset"]["sha256"][:16]),
                                   ("JAR SHA-256 (prefix)", h["provenance"]["sha256"][:16]))]))
    slotted = {r["engine"]: r for r in natural["runs"]}
    with bound("ast-identical-cross-file.csv").open(newline="") as stream:
        exclusions = sum(1 for _ in csv.DictReader(stream))
    require(not h["missingStructuralZerosVersusSlotted"] and not nearest["numericRankingDisagreements"]
            and not pool["poolsWithMissingContext"], "Unexpected regression or incompatible pool")
    analysis = (json.loads((study.parent / "comparison-reduction/summary.json").read_bytes()) if archived
                else reference_reuse(study, h, hashes))
    star, full = analysis["oracle"], analysis["exhaustive"]
    partitions = analysis["partitions"]
    own, shared = partitions["ownDigest"], partitions["sharedClass"]
    require(analysis["runId"] == h["runId"] and analysis["scores"] == nearest["comparisons"]
            and analysis["queries"] == h["incorrect"] and analysis["refs"] == pool["references"]
            and analysis["pools"] == pool["groups"] and full["pairs"] == pool["pairs"]
            and full["structuralZeros"] == pool["structuralZeros"]
            and sum(p["initialDigests"] for p in pools) == own["classes"]
            and star["pairs"] == star["links"] == pool["references"] - pool["groups"]
            and shared["classes"] == pool["groups"] and not shared["missingFixedAliases"]
            and not own["variableQueries"] and not own["fallbackIncreases"]
            and sum(witnesses.values()) == h["correct"], "Comparison analysis mismatch")
    grouping = "Grouping references within invariants. "
    if not archived:
        grouping += "Independent oracle links agree with the exhaustive audit. "
    comparisons = table("pool-comparisons", grouping + "The proof column "
                        "counts only positive scores joined by a model-valid rule. Each remaining pair "
                        "in a component is connected by a path.", 4,
                        panel(row("Procedure", "Pairs tested", "Direct zeros", "Proofs", "By path", "Components"),
                              [row(name, a["pairs"], a["structuralZeros"], a["modelProofs"], a["closureOnly"],
                                   shared["classes"]) for name, a in (("Exhaustive", full), ("Oracle first", star))]))
    reuse = table("score-reuse", "Eligible comparisons for repair ranking. The last two columns "
                  "count queries with variation inside some group and queries whose minimum rises when "
                  "we retain the first eligible member of each group.", 4,
                  panel(row("Group by", "Groups", "Single-group pools", "Evaluations", "Variation", "Higher minimum"),
                        [row("Reference AST", analysis["refs"], sum(int(p["references"]) == 1 for p in pools),
                             analysis["scores"], 0, 0)] +
                        [row(label, x["classes"], x["oneClassPools"], x["fallbackScores"], x["variableQueries"], x["fallbackIncreases"])
                         for label, x in (("Independent digest", own), ("Zero component", partitions["zeroComponent"]),
                                          ("Shared form", shared))]))
    numbers = dict(StudyFiles=h["dataset"]["fileCount"], StudyPaired=h["measured"], StudyIdentical=h["astIdentical"],
                   StudyCorrect=h["correct"], StudyIncorrect=h["incorrect"], StudyBoth=h["statuses"]["BOTH"],
                   StudyUnder=h["statuses"]["UNDERCONSTRAINED"], StudyOver=h["statuses"]["OVERCONSTRAINED"],
                   StudyZeros=h["structuralZeros"], StudyCoverage=f"{100*h['structuralZeros']/h['correct']:.2f}",
                   StudyExtra=h["additionalStructuralZerosVersusSlotted"], StudyClaims=h["naturalSemanticClaims"],
                   StudyHits=h["command"]["matchedPaths"], StudyGains=gains, StudyScoped=by_group["All"]["equal"],
                   StudyLimited=len(exceptions),
                   StudyMean=f"{by_group['All']['structural']/h['measured']:.3f}",
                   StudyMeanScoped=f"{by_group['All']['scoped']/h['measured']:.3f}",
                   StudyPools=pool["groups"], StudyRefs=pool["references"], StudyPoolPairs=pool["pairs"],
                   StudyDirect=pool["structuralClasses"], StudyShared=pool["normalizedStructuralClasses"],
                   StudyDirectZeros=pool["structuralZeros"],
                   StudyComponents=pool["commandScopedComponents"], StudyPoolHits=pool["matches"],
                   StudySingle=sum(int(r["normalizedStructuralClasses"]) == 1 for r in pools),
                   StudyIndependentSingle=sum(int(r["structuralClasses"]) == 1 for r in pools),
                   StudyRanks=nearest["comparisons"], StudyExcluded=exclusions,
                   StudyNearest=f"{nearest['means']['canonicalDistance']:.3f}",
                   StudyNearestRaw=f"{nearest['means']['rawAstDistance']:.3f}",
                   StudyRadius=nearest["coverage"]["canonicalDistance"]["10"],
                   StudyRadiusRaw=nearest["coverage"]["rawAstDistance"]["10"],
                   StudyCapChecks=h["capabilityBoundedChecks"], StudyCapPairs=h["capabilityPairs"],
                   StudyTyped=grid["all"]["typed"]["completed"], StudyUntyped=grid["all"]["untyped"]["completed"],
                   StudyCommon=grid["jointlyCompleted"], StudyCells=grid["completeCells"],
                   StudyEngineRatio=f"{grid['ratioOfMatchedMedians']['medianEngineSeconds']:.2f}",
                   StudyWallRatio=f"{grid['ratioOfMatchedMedians']['medianWallSeconds']:.2f}",
                   StudyMultiTyped=grid["multiType"]["typed"]["completed"],
                   StudyMultiUntyped=grid["multiType"]["untyped"]["completed"],
                   StudyMultiTrials=grid["multiType"]["typed"]["trials"],
                   StudyNaturalTyped=slotted["slotted-egraph-typed"]["equivalentPairs"],
                   StudyNaturalUntyped=slotted["slotted-egraph"]["equivalentPairs"],
                   StudyCpuTyped=f"{slotted['slotted-egraph-typed']['engineCpuNanos']/1e9:.2f}",
                   StudyCpuUntyped=f"{slotted['slotted-egraph']['engineCpuNanos']/1e9:.2f}",
                   StudyTimeRatio=f"{arms[CERTIFIED]['processElapsedSeconds']/arms['canonical']['processElapsedSeconds']:.1f}",
                   StudyRssRatio=f"{arms[CERTIFIED]['maximumRssKb']/arms['canonical']['maximumRssKb']:.1f}")
    numbers.update(StudyJoint=witnesses["joint"], StudyOriginal=witnesses["original"],
                   StudyIndividual=witnesses["individual"], StudyOther=witnesses["other"],
                   StudyOraclePairs=star["pairs"], StudyOracleZeros=star["structuralZeros"],
                   StudyOracleProofs=star["modelProofs"], StudyProofEdges=full["modelProofs"],
                   StudySavedRate=f"{100*(1-star['pairs']/full['pairs']):.2f}",
                   StudyNontransitive=analysis["nontransitivePools"], StudyDigests=own["classes"],
                   StudyReuse=own["fallbackScores"], StudyLost=shared["fixedIncreases"],
                   StudyLowerBound=shared["bestPossibleFixedIncreases"],
                   StudyReuseRate=f"{100*(1-own['fallbackScores']/analysis['scores']):.2f}")
    numbers.update(StudyIndexExamples=transfer["seedRows"],
                   StudySeedOverlap=transfer["indexedKeys"] - transfer["exercise"]["keysBySeedFoldCount"]["1"],
                   StudyExerciseGain=transfer["exercise"]["gains"], StudyModelGain=transfer["model"]["gains"],
                   StudyExerciseTransfer=transfer["exercise"]["transfer"],
                   StudyExerciseRate=f"{100*transfer['exercise']['transfer']/h['correct']:.2f}",
                   StudyModelTransfer=transfer["model"]["transfer"],
                   StudyExerciseLoss=transfer["exercise"]["losses"], StudyModelLoss=transfer["model"]["losses"],
                   StudyOneDigest=own["oneClassPools"],
                   StudyCompression=f"{analysis['refs']/own['classes']:.1f}",
                   StudyVary=shared["variableQueries"],
                   StudyZeroLost=partitions["zeroComponent"]["fallbackIncreases"],
                   StudyRefutations=premises["temporal"]["refuted_extensions"],
                   StudyTemporalFiles=premises["temporal"]["reclassified_files"],
                   StudyTierThree=tiers["tiers"][2]["correct"], StudyIndexGain=tiers["tiers"][3]["gained"],
                   StudyTierThreeRate=f"{100*tiers['tiers'][2]['correct']/h['correct']:.2f}")
    for key in ("side", "family", "indexed"):
        numbers["StudyReuse" + key.title()] = use[key]["exercises"]["atLeastTwo"]
        numbers["StudyPositive" + key.title()] = positive[key]["exercises"]["atLeastTwo"]
    if archived:
        out = [r"% Generated from the v3.8 study and discovery replay by render_evaluation.py."]
    else:
        numbers.update(StudyEdition=edition, StudyProducer=h["source"]["commit"][:8],
                       StudyFastWall=f"{arms['canonical']['processElapsedSeconds']:.2f}",
                       StudyCertifiedWall=f"{arms[CERTIFIED]['processElapsedSeconds']:.2f}",
                       StudyEngineMedianTyped=f"{1000 * grid['matched']['typed']['medianEngineSeconds']:,.2f}",
                       StudyEngineMedianUntyped=f"{1000 * grid['matched']['untyped']['medianEngineSeconds']:,.2f}")
        if edition in ("v3.8.3", "v3.8.4", "v3.8.5"):
            cells = json.loads(bound("synthetic/plots/surface-data.json").read_bytes())["cells"]
            ratios = {(c["variables"], c["types"]): 10 ** c["matchedLog10EngineSpeedup"] for c in cells}
            require(len(ratios) == 54 and all(ratios[n, 1] < 1 for n in range(2, 11)),
                    "Check the one-type comparison in the manuscript")
            numbers.update(StudyOneType=f"{ratios[10, 1]:.2f}", StudyTenTypes=f"{ratios[10, 10]:.1f}")
            if edition in ("v3.8.4", "v3.8.5"):
                numbers.update(StudyTwoBalanced=f"{ratios[8, 2]:.2f}", **release_timings(study, h))
        out = [f"% Generated from {h['edition']} by render_evaluation.py. Rule tiers and transfer use v3.8."]
    for name, value in numbers.items():
        text = f"{value:,}" if isinstance(value, int) else str(value)
        out.append(r"\newcommand{\%s}{%s}" % (name, text))
    return {"tab_library.tex": library, "tab_transfer.tex": holdout,
            "tab_pool_comparisons.tex": comparisons, "tab_score_reuse.tex": reuse,
            "study_values.tex": "\n".join(out)+"\n", "tab_command_means.tex": means,
            "tab_effectiveness.tex": effectiveness, "tab_runtime.tex": runtime, "tab_reproduction.tex": reproduction}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("study", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parent)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    for name, text in render(args.study).items():
        dest = args.output / name
        if args.check:
            require(dest.read_text() == text, "Outdated study table " + name)
        else:
            args.output.mkdir(parents=True, exist_ok=True)
            dest.write_text(text)
