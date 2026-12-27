"""Check the archived v3.4 measured results, or regenerate them with --write."""

import argparse
import hashlib
import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
GITHUB = "https://github.com/AlexandervonWu/ACGN"
REPORT = f"{GITHUB}/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4"
# Original digest at the published revision
# a910595268bf22589cc55e8dbceb36a066fb8e831534dcdab1c4038be656155f
# This checkout uses the relative-path copy.
PORTABLE_SHA256 = "03fe83bee5018f45f810dcfc58cbd37b9cf50fa1c096a7d4d46a07433e8292e1"
ANCHOR = b'<a id="measured-results"></a>'
TITLE = "## Measured results · v3.4"


def render(data):
    synthetic = data["synthetic"]
    completed = synthetic["all"]
    ratios = synthetic["ratioOfMatchedMedians"]
    pools = data["correctPools"]
    return "\n".join([
        "",
        TITLE,
        "",
        "- **Student–oracle comparisons.** Both implementations gave structural distance zero to "
        f"{data['structuralZeros']:,} of {data['correct']:,} correct pairs with different syntax trees. "
        f"These include all {data['armZeroCounts']['slotted-egraph']:,} pairs recognized by the "
        f"original Slotted e-graph. All {data['incorrect']:,} incorrect pairs had positive distance. "
        f"[Student–oracle results]({REPORT}/README.md#natural-and-controlled-results)",
        "- **Repair ranking.** The two implementations agreed on all "
        f"{data['freshNativeRanking']['checkedOrderedNativeWitnesses']:,} ordered native ranking replays. "
        f"Across {pools['groups']:,} pools of correct references, they found "
        f"{pools['structuralZeros']:,} structural zero-distance pairs. "
        f"[Native replay report]({REPORT}/independent/native/README.md) · "
        f"[Reference-pool counts]({REPORT}/correct-pools.csv)",
        f"- **Synthetic runtime.** With {synthetic['timeoutSeconds']:,} seconds per predicate, "
        f"typed slots completed {completed['typed']['completed']:,} of {synthetic['predicates']:,} "
        f"predicates and untyped slots completed {completed['untyped']['completed']:,}. "
        f"On the {synthetic['jointlyCompleted']:,} both completed, the ratio of untyped to typed "
        f"median time was {ratios['medianEngineSeconds']:.2f}× for the engine and "
        f"{ratios['medianWallSeconds']:.2f}× end to end. "
        f"[Synthetic timing summary]({REPORT}/synthetic/summary.md)",
        "",
        "The published five-stage study also measured slot typing on the natural corpus and synthetic grid. "
        f"[Measured source]({GITHUB}/tree/{data['source']['commit']}) · "
        f"[Results, measurements and checksums]({REPORT}/README.md) · "
        f"[Paper (PDF)]({GITHUB}/releases/download/v3.4/paper-v3.4.pdf)",
        "",
    ])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="update the measured-results section")
    args = parser.parse_args()
    ledger = (ROOT / "docs/experimental-results/v3.4/headlines.json").read_bytes()
    if hashlib.sha256(ledger).hexdigest() != PORTABLE_SHA256:
        raise SystemExit("headlines.json differs from the portable v3.4 SHA-256")
    readme = ROOT / "docs/experimental-results/v3.4/README.md"
    contents = readme.read_bytes()
    newline = b"\r\n" if b"\r\n" in contents else b"\n"
    lines = contents.split(newline)
    if lines.count(ANCHOR) != 1:
        raise SystemExit("README.md must contain one measured-results anchor")
    start = lines.index(ANCHOR) + 1
    if lines[start:start + 2] != [b"", TITLE.encode()]:
        raise SystemExit("The measured-results anchor must immediately precede the v3.4 heading")
    end = next((i for i in range(start + 2, len(lines))
                if re.match(rb"^ {0,3}#{1,2}(?:[ \t]|$)", lines[i])), len(lines))
    section = render(json.loads(ledger)).encode().split(b"\n")
    if lines[start:end] != section:
        if not args.write:
            raise SystemExit("Stale README measurements. Run python3 scripts/render_v34_headlines.py --write")
        lines[start:end] = section
        readme.write_bytes(newline.join(lines))


if __name__ == "__main__":
    main()
