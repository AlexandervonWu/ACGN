"""Check or update the v3.5 README from the two published measurement reports."""
import argparse
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
RESULTS = Path("docs/experimental-results/v3.5")
ANCHOR = '<a id="measured-results"></a>'


def markdown(h):
    base = RESULTS.as_posix()
    native = h["freshNativeRanking"]
    pools = h["correctPools"]
    timing = h["synthetic"]
    cross_release = h["previousEdition"]["ranking"]
    typed = timing["all"]["typed"]["completed"]
    untyped = timing["all"]["untyped"]["completed"]
    median = timing["ratioOfMatchedMedians"]
    return "\n".join([
        "## Measured results · v3.5",
        "",
        f"- **Student–oracle pairs.** Both engines found structural distance zero on "
        f"{h['structuralZeros']:,} of {h['correct']:,} correct pairs with different syntax trees. "
        f"All {h['incorrect']:,} incorrect pairs had positive distance. "
        f"[Paired results]({base}/README.md#student-and-reference-results)",
        f"- **Repair ranking.** {native['checkedOrderedNativeWitnesses']:,} of {native['rows']:,} "
        f"student-to-reference comparisons had matching ordered native replays. Across {pools['groups']:,} "
        f"reference pools, the engines found {pools['structuralZeros']:,} zero-distance pairs. "
        f"Compared with v3.4, {cross_release['changedScores']:,} scores changed across "
        f"{cross_release['submissionsWithChangedScores']:,} submissions. "
        f"[Replay census]({base}/README.md#native-replay) · [Ranking changes]({base}/ranking-changes/README.md)",
        f"- **Synthetic runtime.** With {timing['timeoutSeconds']:,} seconds per predicate, "
        f"typed slots completed {typed:,} of {timing['predicates']:,} and untyped slots completed {untyped:,}. "
        f"On the {timing['jointlyCompleted']:,} predicates both finished, the ratio of untyped to typed "
        f"medians was {median['medianEngineSeconds']:.2f}× for engine time and {median['medianWallSeconds']:.2f}× "
        f"end to end. [Timing results]({base}/README.md#slot-typing)",
    ])


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--write", action="store_true")
    args = p.parse_args()
    folder = ROOT / RESULTS
    ledger = (folder / "headlines.json").read_bytes()
    inventory = (folder / "SHA256SUMS").read_text().splitlines()
    required = hashlib.sha256(ledger).hexdigest() + "  headlines.json"
    if inventory.count(required) != 1:
        raise SystemExit("The headline ledger does not match the release inventory")
    readme = ROOT / "README.md"
    contents = readme.read_text()
    if contents.count(ANCHOR) != 1:
        raise SystemExit("Expected one measured-results anchor")
    prefix, rest = contents.split(ANCHOR)
    current, heading, tail = rest.lstrip("\n").partition("\n## ")
    expected = markdown(json.loads(ledger))
    if not heading or not current.startswith("## Measured results · v3.5\n"):
        raise SystemExit("Expected the v3.5 results followed by another README section")
    if current.rstrip("\n") != expected:
        if not args.write:
            raise SystemExit("README results differ from the measured v3.5 ledger")
        readme.write_text(prefix + ANCHOR + "\n\n" + expected + "\n" + heading + tail)


if __name__ == "__main__":
    main()
