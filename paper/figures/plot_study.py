"""Render the reference figures and import synthetic plots from the same verified study.

Run python3 -B paper/figures/plot_study.py STUDY [--output DIR] [--check].
Use the same Matplotlib version and bundled DejaVu Sans fonts for byte checks.
"""
import argparse
import io
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

import matplotlib as mpl
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.figure import Figure
from matplotlib.patches import Rectangle
from matplotlib.ticker import MaxNLocator, PercentFormatter

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tables"))
from render_study import release_label, require, study_inputs


PAGES = (
    (("classroom", "courses", "cv"), "classroom, courses and CV", "fig:scoped-by-invariant"),
    (("graphs", "lts", "productionLine", "socialMedia"), "graphs, LTS, production lines and social media",
     "fig:scoped-by-invariant-middle"),
    (("trainStation", "trash"), "train stations and trash", "fig:scoped-by-invariant-last"),
)
COLORS = ("#b6c3cd", "#536ba0", "#b65a16", "#09677a")
FONT = "DejaVu Sans"
INK = "#182b38"


def load_study(root):
    h, records, read = study_inputs(root)
    pools = pool_counts(h["correctPools"], records)
    radii = coverage(h, read("nearest-distances.csv.gz"), read("repair-coverage.csv"))
    # The measured surfaces encode the original interpolation and worker timing.
    # Preserve the archived PDF bytes, including the original timestamps.
    grid = h["synthetic"]
    surface = read("synthetic/plots/surface-data.json")
    require(surface["runId"] == grid["runId"] and
            all(surface["sourceHashes"][name] == grid["inputHashes"][name]
                for name in ("manifest.json", "trials.jsonl", "summary.json")) and
            len(surface["cells"]) == grid["cells"] and
            sum(c["matched"] for c in surface["cells"]) == grid["jointlyCompleted"] and
            sum(c["completeMatchedCell"] for c in surface["cells"]) == grid["completeCells"],
            "The synthetic plots do not match the reported trial grid")
    plots = {name: read("synthetic/plots/" + name) for name in
             ("completion-grid.pdf", "engine-speedup-surface.pdf", "wall-speedup-surface.pdf")}
    return h, pools, radii, plots, surface


def pool_counts(summary, records):
    pools = defaultdict(dict)
    totals = Counter()
    for r in records:
        group, label = r["questionSet"], r["invariantId"]
        counts = tuple(int(r[key]) for key in ("references", "initialDigests",
                                              "structuralClasses", "normalizedStructuralClasses"))
        raw, digests, components, shared = counts
        pairs, matches = int(r["pairs"]), int(r["ruleMatches"])
        require(re.fullmatch(r"inv\d+", label) and label not in pools[group]
                and int(r["noCommonCommand"]) == 0 and 0 < shared <= components <= digests <= raw
                and 0 <= matches <= pairs == raw * (raw - 1) // 2,
                f"Inconsistent pool {group}/{label}")
        pools[group][label] = counts
        totals.update(groups=1, references=raw, structuralClasses=components, normalizedStructuralClasses=shared,
                      commandScopedComponents=int(r["commandScopedComponents"]), pairs=pairs, matches=matches)
    require(totals and all(summary[k] == v for k, v in totals.items()), "Pool totals differ from study")
    return pools


def coverage(h, nearest, curve):
    seen, raw, canonical = set(), Counter(), Counter()
    for row in nearest:
        path = row["path"]
        x, y = int(row["rawAstDistance"]), int(row["canonicalDistance"])
        require(path not in seen and min(x, y) >= 0 and y == int(row["legacyCanonicalDistance"]),
                "Invalid or discrepant nearest distance for " + path)
        seen.add(path)
        raw[x] += 1
        canonical[y] += 1
    summary = h["nearest"]
    n = len(seen)
    require(n == h["incorrect"] == summary["submissions"] and n > 0
            and summary["numericRankingDisagreements"] == 0, "Incomplete nearest-reference cohort")
    points = []
    x = y = 0
    for r, row in enumerate(sorted(curve, key=lambda item: int(item["radius"]))):
        x += raw[r]
        y += canonical[r]
        require((r, n, x, y) == tuple(int(row[k]) for k in
                ("radius", "allSubmissions", "rawAstWithinRadius", "canonicalWithinRadius")),
                f"Incorrect cumulative coverage at radius {r}")
        points.append((x, y))
    require(len(points) > 1, "Missing coverage curve")
    cutoffs = summary["coverage"]
    for column, metric in enumerate(("rawAstDistance", "canonicalDistance")):
        for key, count in cutoffs[metric].items():
            require(0 <= int(key) < len(points) and points[int(key)][column] == count,
                    "Cutoff differs from study " + key)
    return n, points, sorted(map(int, cutoffs["canonicalDistance"]))


def pdf(title, pages):
    out = io.BytesIO()
    metadata = {"Title": title, "CreationDate": None, "ModDate": None, "Creator": "CanDis"}
    with PdfPages(out, metadata=metadata) as document:
        for fig in pages:
            document.savefig(fig)
    return out.getvalue()


def timing_grid(cells, metric):
    """Display each observed cell without interpolating between discrete type counts."""
    records = {(r["variables"], r["types"]): r for r in cells}
    require(len(records) == len(cells) == 54 and all(r["matched"] == r["predicates"] == 10
            and r["completeMatchedCell"] for r in cells), "Incomplete paired timing grid")
    fig = Figure(figsize=(6.2, 3.45))
    axis = fig.add_axes((0, 0, 1, 1), xlim=(-1.17, 10.04), ylim=(9.08, -1.8))
    axis.set_axis_off()
    axis.text(5, -1.35, "Number of types", ha="center", va="center", weight="bold")
    axis.text(-.91, 4.5, "Bindings", ha="center", va="center", rotation=90, weight="bold")
    for t in range(1, 11):
        axis.text(t-.5, -.46, str(t), ha="center", va="center", weight="bold")
    for n in range(2, 11):
        axis.text(-.32, n-1.5, str(n), ha="center", va="center", weight="bold")
        for t in range(1, n+1):
            ratio = 10 ** records[n, t]["matchedLog10" + metric + "Speedup"]
            background = ("#f4d9c4" if ratio < .995 else "#eef1f4" if ratio < 1.005 else
                          "#c9e7e4" if ratio < 2 else "#67beb6" if ratio < 10 else
                          "#146b70" if ratio < 100 else "#09434d")
            axis.add_patch(Rectangle((t-1, n-2), 1, 1, facecolor=background,
                                     edgecolor="white", linewidth=1.0))
            axis.text(t-.5, n-1.5, f"{ratio:.2f}" if ratio < 10 else f"{ratio:.1f}",
                      ha="center", va="center", color="white" if ratio >= 10 else INK, size=10.4)
    axis.text(6.2, .8, "Untyped time / typed time", weight="bold", size=10, va="center")
    for y, fill, label in [(1.65, "#f4d9c4", "Below 1  ·  untyped faster"),
                           (2.5, "#67beb6", "Above 1  ·  typed faster")]:
        axis.add_patch(Rectangle((6.2, y-.23), .26, .46, facecolor=fill))
        axis.text(6.6, y, label, size=9.4, va="center")
    return fig


def coverage_plot(total, points, cutoffs):
    fig = Figure(figsize=(5.5, 3.4))
    ax = fig.add_axes((.15, .16, .82, .81))
    ax.set_axisbelow(True)
    ax.grid(axis="y", color="#d8dfe2", linewidth=.55)
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    for side in ("bottom", "left"):
        ax.spines[side].set_color("#9baab0")
        ax.spines[side].set_linewidth(.6)
    metrics = (("Raw AST (node edits)", "o", "--"), ("CanDis (repair units)", "s", "-"))
    for i, (name, marker, style) in enumerate(metrics):
        ax.step(range(len(points)), [p[i] / total for p in points], where="post", label=name, color=COLORS[i + 2],
                linestyle=style, linewidth=1.6, marker=marker, markersize=4.3, markevery=cutoffs)
    ax.set(xlim=(0, len(points) - 1), ylim=(0, 1.015), xlabel="Distance threshold (inclusive)",
           ylabel="Incorrect submissions covered")
    ax.xaxis.set_major_locator(MaxNLocator(nbins=6, integer=True))
    ax.yaxis.set_major_formatter(PercentFormatter(1, decimals=0))
    ax.tick_params(length=3, width=.6, colors=INK)
    ax.legend(loc="lower right", frameon=False, handlelength=3)
    return fig


def invariant_page(pools, names):
    # Coordinates in PDF points keep text and bars aligned across columns.
    width, height = 504, 590
    fig = Figure(figsize=(width / 72, height / 72))
    ax = fig.add_axes((0, 0, 1, 1))
    ax.set(xlim=(0, width), ylim=(height, 0))
    ax.set_axis_off()

    def text(x, y, label, size=9.7, align="left", weight="normal"):
        ax.text(x, y, label, fontsize=size, ha=align, va="center", weight=weight, color=INK)

    def bar(x, y, length, thickness, color):
        ax.add_patch(Rectangle((x, y - thickness / 2), length, thickness, facecolor=color, linewidth=0))

    legend = ("Distinct ASTs", "Initial digests", "Zero-distance components", "Shared forms")
    for x, label, color in zip((4, 115, 226, 405), legend, COLORS, strict=True):
        bar(x, 9, 19, 4, color)
        text(x + 24, 9, label, size=10.5)
    for column, origin in enumerate((0, 259)):
        exercises = names[column::2]
        y, heading, gap = 29, 19, 13
        available = height - y - (heading + gap) * len(exercises) + gap - 3
        pitch = available / sum(len(pools[k]) for k in exercises)
        require(pitch >= 11, "Too many entries to render legibly on one page")
        for name in exercises:
            rows = pools[name]
            scale = 99 / max(counts[0] for counts in rows.values())
            text(origin + 1, y + 6, name, size=11.6, weight="bold")
            y += heading
            thickness = min(3.3, .185 * pitch)
            for label in sorted(rows, key=lambda s: int(s[3:])):
                center = y + pitch / 2
                text(origin + 28, center, label, align="right")
                for i, count in enumerate(rows[label]):
                    bar(origin + 32, center + (i - 1.5) * thickness * 1.18, count * scale, thickness, COLORS[i])
                    text(origin + 155 + 29 * i, center, f"{count:,}", align="right")
                for x in (161, 190, 219):
                    text(origin + x, center, "/", size=9)
                y += pitch
            y += gap
    return fig


def render(pools, curve):
    pages = []
    tex = [r"""\newcommand{\invariantpanel}[3]{%
\begin{figure}[H]\centering
\includegraphics[page=#1,width=\linewidth]{figures/forms-by-invariant.pdf}
\caption{#2. Each row counts distinct ASTs, initial digests, connected
components of zero-distance pairs and shared structural forms.
Command rules leave the last count unchanged. Each exercise has its own scale.}\label{#3}
\end{figure}}"""]
    included = set()
    for page, (prefixes, title, label) in enumerate(PAGES, 1):
        names = sorted(name for name in pools if name.startswith(prefixes))
        require(len(names) >= 2 and included.isdisjoint(names), "Missing or repeated exercise on page " + str(page))
        included.update(names)
        pages.append(invariant_page(pools, names))
        tex.append(rf"\invariantpanel{{{page}}}{{Reference forms by invariant for {title}}}{{{label}}}")
    require(included == pools.keys(), "Unassigned problems " + str(pools.keys() - included))
    return {"repair-coverage.pdf": pdf("Nearest-reference coverage", [coverage_plot(*curve)]),
            "forms-by-invariant.pdf": pdf("Reference forms by invariant", pages),
            "scoped-by-invariant.tex": ("\n".join(tex) + "\n").encode("utf-8")}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("study", type=Path)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parent)
    parser.add_argument("--check", action="store_true", help="check existing files without writing")
    args = parser.parse_args()
    h, pools, curve, synthetic, surface = load_study(args.study)
    with mpl.rc_context({"font.family": FONT, "font.size": 10.5, "pdf.fonttype": 42,
                         "text.color": INK, "axes.labelcolor": INK, "text.usetex": False}):
        files = render(pools, curve)
        files.update(synthetic)
        if release_label(h) in ("v3.8.3", "v3.8.4", "v3.8.5"):
            for key in ("Engine", "Wall"):
                files[key.lower() + "-time-grid.pdf"] = pdf(key + " time by bindings and types",
                                                              [timing_grid(surface["cells"], key)])
    if not args.check:
        args.output.mkdir(parents=True, exist_ok=True)
    for name, data in files.items():
        path = args.output / name
        if args.check:
            require(path.read_bytes() == data, "Outdated figure " + str(path))
        else:
            path.write_bytes(data)
    print(f"Checked reference and synthetic figures for {h['edition']} study {h['runId']}")


if __name__ == "__main__":
    main()
