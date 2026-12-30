"""Render the six evaluation tables from one verified CanDis compact study."""
import argparse
import csv
import gzip
import hashlib
import io
import json
from collections import Counter, defaultdict
from pathlib import Path

CANDIS = r"\CanDis{}"
ARMS = {
    "raw-egraph": "Raw",
    "raw-egraph-debruijn": "Raw + De Bruijn",
    "java-egglog": "Java egglog",
    "java-egglog-debruijn": "Java egglog + De Bruijn",
    "slotted-egraph": "Slotted",
    "canonical": CANDIS,
}
CERTIFIED = "typed-slotted-port-egraph"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def release_label(h):
    """Map measured development editions to their releases while preserving the ledgers."""
    if h["edition"] == "graph-build":
        require(h["source"]["commit"] == "0b6e624fe70fe6300d2d6dec65a414403db85073"
                and h["runId"] == "39442537-ba6a-4d8b-b959-59d38dee3c42"
                and h["provenance"]["sha256"] == "a2a50755c49c503a80dfc9f06ef81c576fd8a922090533440abf8dfd11c0baaa",
                "Unrecognized graph-build run")
        return "v3.8.5"
    if h["edition"] == "slot-reuse":
        require(h["source"]["commit"] == "ab4f342b4cdfb487e0c514adb47ce28f8f07c87b"
                and h["runId"] == "a6cf4981-ede2-4730-8f65-c6450ee810f3",
                "Unrecognized slot-reuse run")
        return "v3.8.4"
    require(h["edition"] in ("v3.8", "v3.8.2", "v3.8.3"), "Unrecognized study edition")
    return h["edition"]


def study_inputs(root):
    """Share the verified cohort and per-invariant counts with the figures."""
    pins = {name: digest for digest, name in
            (s.split(None, 1) for s in (root / "HEADLINE-SHA256SUMS").read_text().splitlines())}

    def load(name):
        raw = (root / name).read_bytes()
        require(hashlib.sha256(raw).hexdigest() == pins[name], "Changed study input " + name)
        if name.endswith(".pdf"):
            return raw
        if name.endswith(".json"):
            return json.loads(raw)
        if name.endswith(".gz"):
            raw = gzip.decompress(raw)
        if name.endswith(".jsonl.gz"):
            return map(json.loads, raw.splitlines())
        return csv.DictReader(io.StringIO(raw.decode("utf-8")))

    h = load("five-stage-headlines.json")
    receipt = load("run-receipt.json")
    release_label(h)
    require(h["schema"] == "acgn-five-stage-edition-v1" and h["publicationStatus"] == "FIVE_STAGE_VERIFIED"
            and receipt["git"]["dirty"] is False and h["dataset"] == receipt["dataset"]
            and h["protocol"] == receipt["configuration"]
            and receipt["status"] == "complete" and receipt["fullManifestVerified"]
            and (h["runId"], h["identitySha256"], h["source"], h["provenance"]) ==
            (receipt["runId"], receipt["identitySha256"], receipt["git"], receipt["experimentJar"]),
            "Expected one verified CanDis study")
    pools = list(load("correct-pools.csv"))
    # The pair ledger's left/rightStructuralKey fields already identify the
    # selected representative. Only each member carries its own initial digest.
    references, members = defaultdict(set), defaultdict(set)
    digests = defaultdict(set)
    for ref in load("inputs/references.jsonl.gz"):
        references[tuple(ref["group"])].add((ref["name"], ref["source"]))
    for form in load("correct-pool-forms.jsonl.gz"):
        key = form["questionSet"], form["invariantId"]
        for member in form["structuralMembers"]:
            alias = member["name"], member["source"]
            require(alias not in members[key] and len(member["digest"]) == 64,
                    f"Invalid or duplicate reference {key} {alias}")
            members[key].add(alias)
            digests[key].add(member["digest"])
    require(members == references and len(pools) == len(members) == h["correctPools"]["groups"],
            "Reference membership differs from study")
    for pool in pools:
        key = pool["questionSet"], pool["invariantId"]
        pool["initialDigests"] = len(digests[key])
        require(int(pool["structuralClasses"]) <= pool["initialDigests"] <= len(members[key]) == int(pool["references"])
                and int(pool["commandScopedComponents"]) == int(pool["normalizedStructuralClasses"]),
                f"Unexpected digest counts or further command-specific merges in {key}")
    return h, pools, load


def load_study(root):
    h, pools, load = study_inputs(root)
    natural = load("natural-slot-typing.json")
    require(natural["runManifest"]["gitSha"] == h["synthetic"]["sourceCommit"] == h["source"]["commit"]
            and natural["runManifest"]["datasetSha256"] == h["dataset"]["sha256"], "Slot study mismatch")
    return h, natural, load("capability.json"), pools


def row(*cells):
    return " & ".join(f"{x:,}" if isinstance(x, int) else str(x) for x in cells) + r"\\"


def panel(header, body, *footer, extra=""):
    width = header.count(" & ")
    parts = [r"\begin{tabular}{@{}l" + "r" * width + r"@{}}", r"\toprule"]
    if extra:
        parts.append(extra)
    parts.extend([header, r"\midrule", *body])
    if footer:
        parts.extend([r"\midrule", *footer])
    return "\n".join([*parts, r"\bottomrule", r"\end{tabular}"])


def table(label, caption, spacing, *panels):
    return "\n".join([r"\begin{table}[H]", r"\centering", r"\caption{" + caption + "}",
                      r"\label{tab:" + label + "}", r"\scriptsize", rf"\setlength{{\tabcolsep}}{{{spacing}pt}}",
                      "\n\n\\medskip\n".join(panels), r"\end{table}", ""])


def natural_table(h):
    arms, scoped = h["armStats"], h["command"]
    stats = ("correctEquivalentPairs", "incorrectEquivalentPairs", "averageDistance", "averageCorrectDistance",
             "averageIncorrectDistance", "p50Distance", "p95Distance")
    require(all(arms["canonical"][k] == arms[CERTIFIED][k] for k in stats), "Different natural CanDis results")
    lines = []
    for key, name in ARMS.items():
        arm = arms[key]
        require(arm["distancePairs"] == h["measured"] and arm["failures"] == 0, "Incomplete arm " + key)
        correct, incorrect, mean, good, bad, p50, p95 = (arm[k] for k in stats)
        lines.append(row(name, correct, incorrect, f"{mean:.3f}", f"{good:.3f}", f"{bad:.3f}", f"{p50} / {p95}"))
    caption = (f"Structural distances for {h['measured']:,} distinct-AST pairs "
               f"({h['correct']:,} correct and {h['incorrect']:,} incorrect). Both {CANDIS} arms agree. "
               f"Fixed-command rules match {scoped['matchedPaths']:,} pairs across both labels. "
               r"Table~\ref{tab:v38-means} separates the resulting scores by label.")
    return table("ablation-natural", caption, 2.1, panel(row("Arm", "Correct $d=0$", r"Incorr.\ $d=0$",
                 "All mean", r"Corr.\ mean", r"Inc.\ mean", "P50 / P95"), lines))


def slot_table(h, natural):
    grid = h["synthetic"]
    arms = {r["engine"]: r for r in natural["runs"]}
    lines = []
    for key, name in (("slotted-egraph", "Untyped slots"), ("slotted-egraph-typed", "Typed slots")):
        r = arms[key]
        require(r["distancePairs"] == h["measured"] and r["failures"] == 0, "Incomplete slot arm " + key)
        lines.append(row(name, r["equivalentPairs"], f"{r['averageDistance']:.3f}", f"{r['processElapsedSeconds']:.3f}",
                         f"{r['engineCpuNanos']/1e9:.3f}", f"{r['peakUsedHeapBytes']/2**20:,.1f}", f"{r['maximumRssKb']/1024:,.1f}"))
    upper = panel(row("Natural arm", "$d=0$", "Mean dist.", r"\shortstack{Process\\wall (s)}",
                      r"Eng.\ CPU (s)", "Peak heap (MiB)", "Max RSS (MiB)"), lines)

    def trial(label, group):
        a, b = group["untyped"], group["typed"]
        require(a["trials"] == b["trials"], "Unmatched typed and untyped inputs")
        times = (arm[k] for k in ("medianEngineSeconds", "medianWallSeconds") for arm in (a, b))
        return row(label, a["trials"], a["completed"], b["completed"],
                   *("---" if x is None else f"{x:.3f}" for x in times))

    values = grid["byBinding"]
    bindings = sorted(values, key=int)
    totals = [trial("All", grid["all"])]
    if grid["jointlyCompleted"] == grid["predicates"]:
        require(grid["all"] == grid["matched"] and grid["completeCells"] == grid["cells"],
                "The complete grid and matched observations differ")
        note = f"Both arms completed all {grid['predicates']:,} predicates."
    else:
        totals.append(trial("Matched", grid["matched"]))
        note = rf"The \textsf{{Matched}} row uses the {grid['jointlyCompleted']:,} predicates both arms completed."
    lower = panel(row("$N$", "Predicates", *(["Untyped", "Typed"] * 3)),
                  [trial(n, values[n]) for n in bindings], *totals,
                  extra=r"& & \multicolumn{2}{c}{Completed} & \multicolumn{2}{c}{Med.\ engine (s)} & "
                        r"\multicolumn{2}{c}{Med.\ wall (s)}\\" "\n" r"\cmidrule(lr){3-4}\cmidrule(lr){5-6}\cmidrule(lr){7-8}")
    caption = (f"Slot typing on {h['measured']:,} natural pairs and a synthetic grid with "
               rf"${bindings[0]}\le N\le {bindings[-1]}$ bindings and $1\le M\le N$ types. "
               rf"Each synthetic trial has a {grid['timeoutSeconds']:g}\,s deadline. Medians use successful trials. "
               + note)
    return table("typing-ablation", caption, 2.8, upper, lower)


def capability_table(h, cap):
    total, target = cap["pairCount"], h["protocol"]["capabilityTarget"]
    require(total == h["capabilityPairs"] == target * len(cap["families"]), "Incomplete capability grid")
    lines, totals = [], Counter()
    for family in cap["families"]:
        arms = family["arms"]
        require(all(arms[k]["evaluated"] == target and arms[k]["errors"] == 0 for k in (*ARMS, CERTIFIED))
                and arms["canonical"]["zero"] == arms[CERTIFIED]["zero"], "Capability arm mismatch")
        name = family["displayName"].removeprefix("Composed: ").replace("2-4", "2--4")
        counts = {k: arms[k]["zero"] for k in ARMS}
        lines.append(row(name[0].upper() + name[1:], *counts.values()))
        totals.update(counts)
    caption = (f"Pairs recognized at $d=0$ in the controlled benchmark ({target:,} per family). "
               rf"\textsf{{Var.}} denotes Java egglog and \textsf{{DB}} denotes De Bruijn indexing. Both {CANDIS} arms agree.")
    return table("capability-benchmark", caption, 2.8, panel(
        row("Transformation family", "Raw", "Raw+DB", "Var.", "Var.+DB", "Slotted", CANDIS),
        lines, row(f"All families ({total:,} pairs)", *(totals[k] for k in ARMS))))


def representation_table(h):
    summary = h["pairedSummary"]
    names = {"Raw Alloy AST": "averageRawAstSize", CANDIS + " repair projection": "averageCanonicalFormSize",
             CANDIS + " representative tree": "averageCanonicalRepresentativeTreeSize"}
    caption = (f"Mean size of the larger endpoint across {h['measured']:,} distinct-AST pairs, "
               "in the units of each representation.")
    return table("compact", caption, 4, panel(row("Representation", "Mean units"),
                 [row(name, f"{summary[key]:.3f}") for name, key in names.items()]))


def distance_table(h):
    p, n = h["pairedSummary"], h["nearest"]
    require(p["successes"] == p["representationSamples"] == h["measured"] and n["submissions"] == h["incorrect"]
            and n["numericRankingDisagreements"] == 0, "Incomplete distance measurements")
    metrics = (("Levenshtein", "character edits", "averagePredicateBodyLevenshteinDistance", "levenshteinDistance"),
               ("Raw Alloy AST", "node edits", "averageRawAstTreeDistance", "rawAstDistance"),
               (CANDIS + " repair projection", "repair units", "averageDistance", "canonicalDistance"),
               ("Representative TED", "tree edits", "averageCanonicalRepresentativeTreeDistance", None))
    upper = panel(row("Metric", "Unit", "Paired mean", "Nearest mean"),
                  [row(name, unit, f"{p[k]:.3f}", f"{n['means'][j]:.3f}" if j else "---") for name, unit, k, j in metrics])
    absolute, relative = n["coverage"], n["relativeCoverage"]
    lines = [row(rf"$\le {x}$", absolute["rawAstDistance"][x], absolute["canonicalDistance"][x],
                 rf"$\le {y}\%$", relative["rawAstDistance"][y], relative["canonicalDistance"][y])
             for x, y in zip(sorted(absolute["rawAstDistance"], key=int), sorted(relative["rawAstDistance"], key=int), strict=True)]
    lower = panel(row("Threshold", "Raw AST", CANDIS, "Relative threshold", "Raw AST", CANDIS), lines)
    caption = (f"Mean distances for {h['measured']:,} student--oracle pairs and nearest eligible references "
               f"for {n['submissions']:,} incorrect submissions. The lower panel counts queries at or below "
               f"each threshold in AST node edits or {CANDIS} repair units. Percentages use the size "
               "of the query in the corresponding representation.")
    return table("distance-summary", caption, 3.5, upper, lower)


def truth_table(h, pools):
    keys = ("references", "initialDigests", "structuralClasses", "normalizedStructuralClasses", "ruleMatches")
    groups, total, seen = defaultdict(Counter), Counter(), set()
    for pool in pools:
        identity = pool["questionSet"], pool["invariantId"]
        counts = Counter({k: int(pool[k]) for k in keys}, groups=1, pairs=int(pool["pairs"]))
        raw, digests, components, shared, matches = (counts[k] for k in keys)
        require(identity not in seen and int(pool["noCommonCommand"]) == 0
                and 0 < shared <= components <= digests <= raw
                and 0 <= matches <= counts["pairs"] == raw * (raw - 1) // 2, f"Inconsistent pool {identity}")
        seen.add(identity)
        groups[pool["questionSet"]].update(counts)
        total.update(counts)
    require(seen and all(total[k] == h["correctPools"]["matches" if k == "ruleMatches" else k]
                         for k in ("groups", "pairs", *keys) if k != "initialDigests"),
            "Reference-pool totals differ from study")
    lines = [row(r"\texttt{" + name.replace("_", r"\_") + "}", group["groups"], *(group[k] for k in keys))
             for name, group in sorted(groups.items())]
    caption = (f"Counts summed over {total['groups']:,} invariant pools. Digests identify the forms of "
               "independently prepared references. Components connect references by paths of zero-distance "
               "edges. Shared forms also use whole-predicate proofs. The final column counts direct pairs "
               "matched by a command rule. These matches make no further merges.")
    return table("truth_metrics", caption, 3.5, panel(
        row("Problem", "Pools", "ASTs", r"\shortstack{Initial\\digests}", r"\shortstack{Zero-distance\\components}",
            r"\shortstack{Shared\\forms}", r"\shortstack{Command\\matches}"),
        lines, row("Total", total["groups"], *(total[k] for k in keys))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("study", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parent)
    parser.add_argument("--check", action="store_true", help="fail if any checked-in table differs")
    args = parser.parse_args()
    h, slots, cap, pools = load_study(args.study)
    tables = dict(natural_ablation=natural_table(h), slot_typing=slot_table(h, slots),
                  capability_benchmark=capability_table(h, cap), representation_sizes=representation_table(h),
                  distance_summary=distance_table(h), truth_pools=truth_table(h, pools))
    if not args.check:
        args.output.mkdir(parents=True, exist_ok=True)
    for name, text in tables.items():
        path = args.output / f"tab_{name}.tex"
        if args.check:
            require(path.read_text() == text, "Outdated table " + str(path))
        else:
            path.write_text(text, encoding="utf-8")
    print(f"{len(tables)} tables from {h['edition']} study {h['runId']}")


if __name__ == "__main__":
    main()
