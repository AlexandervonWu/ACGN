"""Join historical and current structural decisions by the identities of both source predicates."""
import gzip
import hashlib
import json
from pathlib import Path


def read_rows(path):
    with gzip.open(path, "rt") as stream:
        yield from map(json.loads, stream)


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def zero_paths(directory):
    return {(r["path"], r["left"], r["right"]) for r in read_rows(directory / "paired-comparisons.jsonl.gz") if r["distance"] == 0}


def zero_edges(directory):
    def endpoints(r):
        pair = sorted(((r["leftSource"], r["left"]), (r["rightSource"], r["right"])))
        return (r["questionSet"], r["invariantId"], *pair[0], *pair[1])
    return {endpoints(r) for r in read_rows(directory / "correct-pool-pairs.jsonl.gz") if r["structuralZero"]}


def visit(repo, current, output=None):
    current_sets = [zero_paths(current), zero_edges(current)]
    changes = {}
    for name in ("v3.3", "historical-retention"):
        previous = repo / "docs/experimental-results" / name
        headline = json.loads((previous / "headlines.json").read_text())
        entry = dict(commit=headline["source"]["commit"], runId=headline["runId"],
                     structuralForms=headline["correctPools"]["structuralClasses"],
                     fixedCommandComponents=headline["correctPools"]["commandScopedComponents"],
                     pairedLedgerSha256=digest(previous / "paired-comparisons.jsonl.gz"),
                     referenceLedgerSha256=digest(previous / "correct-pool-pairs.jsonl.gz"))
        details = []
        for label, prior, now in zip(("studentOracle", "correctReference"), (zero_paths(previous), zero_edges(previous)), current_sets):
            lost, gained = prior - now, now - prior
            if lost:
                raise ValueError(f"Lost {len(lost)} direct {label} zeros against {name}: {min(lost)}")
            entry[label] = dict(previous=len(prior), current=len(now), retained=len(prior & now), gained=len(gained), lost=len(lost))
            details.extend([label, *k] for k in sorted(gained))
        changes[name] = entry
        if output:
            with gzip.open(output / (name + "-additional-direct-zeros.jsonl.gz"), "wt", compresslevel=7) as stream:
                for row in details:
                    stream.write(json.dumps(row, separators=(",", ":")) + "\n")
    return changes
