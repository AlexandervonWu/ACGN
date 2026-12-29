"""Recount grouping and ranking on a verified compact study.

Test the independent oracle replay against its subset of reference decisions.
Full-pool partitions use only zero decisions and structural laws.
The ranked query scores are independently restricted to each partition.
Print the current per-pool results with python3 -B paper/tables/study_reuse.py STUDY.
Pass --check to compare with the published comparison-reduction/summary.json.
"""
import argparse
import importlib.util
import json
from pathlib import Path

from render_study import require, study_inputs

RESULTS = Path(__file__).resolve().parents[2] / "docs/experimental-results"
DISCOVERY = RESULTS / "v3.8-discovery"
HISTORICAL = RESULTS / "v3.8/headline"


def helpers(source, study):
    """Load only repository code. Give its readers a private input directory."""
    spec = importlib.util.spec_from_file_location(source.stem, source)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.HEAD = study
    return module


def reference_reuse(study, h, hashes):
    # Reuse the original measure.py without modifying the archived evidence.
    # It compares the independent oracle replay against every relevant unordered
    # reference score and checks every structural-zero decision against the compact.
    m = helpers(RESULTS / "v3.8/comparison-reduction/measure.py", study)
    m.SCALARS = study.parent / "reference-scalars"
    m.ORACLE = study.parent / "comparison-reduction/oracle.tsv"
    inputs = ("ranking-score-parity.json", "correct-pool-forms.jsonl.gz", "correct-pools.csv",
              "correct-pool-pairs.jsonl.gz", "inputs/references.jsonl.gz", "ast-identical-cross-file.csv",
              "paired-comparisons.jsonl.gz", "ranking-scores.jsonl.gz", "nearest-distances.csv.gz")
    parity = json.loads((study / "ranking-score-parity.json").read_bytes())
    require(parity["status"] == "PASS" and parity["positiveScoreMismatches"] == 0
            and parity["runId"] == h["runId"] and parity["commit"] == h["source"]["commit"]
            and parity["jarSha256"] == h["provenance"]["sha256"]
            and parity["referencesSha256"] == hashes["inputs/references.jsonl.gz"]
            and parity["rankingSha256"] == hashes["ranking-scores.jsonl.gz"],
            "Ranking ledger and measured producer differ")
    analysis = m.measure()
    require(analysis["scores"] == h["nearest"]["comparisons"]
            and analysis["nearestSum"] / analysis["queries"] == h["nearest"]["means"]["canonicalDistance"],
            "Ranking summary disagrees with the headline")
    scalar = json.loads((m.SCALARS / "summary.json").read_bytes())
    if "oracleSha256" in scalar:
        require(scalar["oracleSha256"] == analysis["oracleSha256"]
                and scalar["producer"]["commit"] == parity["commit"]
                and scalar["producer"]["jarSha256"] == parity["jarSha256"]
                and scalar["producer"]["references"] == parity["referencesSha256"]
                and scalar["scalarPairs"] == analysis["exhaustive"]["pairs"]
                and scalar["directZeros"] == analysis["exhaustive"]["structuralZeros"]
                and scalar["oracleLinks"] == analysis["oracle"]["pairs"]
                and scalar["additionalProofs"] == analysis["oracle"]["modelProofs"],
                "Independent replay and exhaustive audit disagree")
    analysis.update(inputs={name: hashes[name] for name in inputs},
                    scoresSha256=m.sha(m.SCALARS / "scores.tsv.gz"),
                    scalarAuditSha256=m.sha(m.SCALARS / "summary.json"))
    return analysis


def rule_reuse(study, h, hashes):
    """Rebind the paired input to its verified digest while keeping the catalog fixed."""
    rules = helpers(DISCOVERY / "reuse.py", study)
    rules.PAIRED_SHA = hashes[rules.PAIRED]
    usage = json.loads(rules.render()["reuse.json"])
    previous = json.loads((DISCOVERY / "reuse.json").read_bytes())
    require(usage["catalogSha256"] == previous["catalogSha256"], "Rule inventories differ")
    require(usage["statuses"] == h["statuses"], "Different status counts in the paired ledger")
    return usage


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("study", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    headline, _, _ = study_inputs(args.study)
    pins = {name: key for key, name in (line.split(None, 1)
            for line in (args.study / "HEADLINE-SHA256SUMS").read_text().splitlines())}
    results = {"comparisons": reference_reuse(args.study, headline, pins),
               "ruleUse": rule_reuse(args.study, headline, pins)}
    if args.check:
        saved = json.loads((args.study.parent / "comparison-reduction/summary.json").read_bytes())
        if headline["edition"] == "v3.8":
            # The archived reports were separate and predated the extra hash fields.
            for field in ("inputs", "scoresSha256", "scalarAuditSha256"):
                del results["comparisons"][field]
            saved = {"comparisons": saved, "ruleUse": json.loads((DISCOVERY / "reuse.json").read_bytes())}
        require(saved == results, "Outdated comparison and reuse summary")
    else:
        print(json.dumps(results, indent=2, sort_keys=True))
