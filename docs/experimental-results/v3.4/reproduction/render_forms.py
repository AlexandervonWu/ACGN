"""Render fresh v3.4 correct-reference pools in the published per-invariant layout."""
def figure(groups, out):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.backends.backend_pdf import PdfPages
    from matplotlib.gridspec import GridSpec
    from matplotlib.lines import Line2D

    colors = ["#bfc5c8", "#ad6323", "#145a72"]
    labels = ["Raw unique ASTs", "v3.4 structural", "v3.4 fixed command"]
    items = list(groups.items())
    plt.rcParams["pdf.fonttype"] = 42
    with PdfPages(out, metadata={"Title": "Unique forms by invariant", "CreationDate": None}) as pdf:
        for start in range(0, len(items), 6):
            page = items[start:start+6]
            ratios = [max(len(rs) for _, rs in page[i:i+2]) + 4 for i in range(0, len(page), 2)]
            fig = plt.figure(figsize=(7.0, 8.2))
            grid = GridSpec(len(ratios), 2, height_ratios=ratios, left=.07, right=.985,
                            top=.91, bottom=.025, wspace=.20, hspace=.22)
            fig.legend([Line2D([0], [0], color=c, lw=4) for c in colors], labels, frameon=False,
                       loc="upper center", ncol=3, fontsize=9.7)
            for j, (name, rows) in enumerate(page):
                ax = fig.add_subplot(grid[j//2, j%2])
                maximum = max(r[1] for r in rows)
                for i, (inv, *values) in enumerate(rows):
                    for n, c, offset in zip(values, colors, (-.24, 0, .24)):
                        ax.barh(i + offset, n, height=.20, color=c)
                    ax.text(maximum*1.05, i, " / ".join(map(str, values)), va="center", fontsize=8.7)
                ax.set_yticks(range(len(rows)), labels=[r[0] for r in rows], fontsize=8.5)
                ax.set_ylim(len(rows)-.4, -.75)
                ax.set_xlim(0, maximum*1.63)
                ax.set_xticks([])
                ax.set_title(name, loc="left", fontsize=11, weight="bold", pad=3)
                ax.tick_params(axis="y", length=0, pad=3)
                ax.spines[:].set_visible(False)
            pdf.savefig(fig)
            plt.close(fig)
