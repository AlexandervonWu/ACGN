"""Recount the stopped publication attempt and verify its replacement observation."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ORIGINAL = "01cf669ce60b062ae029d91792dc5e9b99bef39b"
REPAIRED = "9fadcfbc974813d947cd1a4991b407d6d638116e"

def digest(data):
    return hashlib.sha256(data).hexdigest()

def check(truth, message):
    if not truth:
        raise ValueError(message)

def partial_rows(raw):
    text = raw.decode()
    pending = text.split('  "results": [', 1)[1].lstrip()
    decoder = json.JSONDecoder()
    rows = []
    while pending:
        try:
            row, length = decoder.raw_decode(pending)
        except json.JSONDecodeError:
            break
        rows.append(row)
        pending = pending[length:].lstrip().removeprefix(",").lstrip()
    return rows

def verify(repo, fresh_raw=None):
    read = lambda name: json.loads((HERE / name).read_bytes())
    stopped = read("stopped.json")
    old = read("partial-summary.json")
    current = read("resolved-row.json")
    raw = gzip.decompress((HERE / "stopped-ledger.partial.json.gz").read_bytes())
    check(stopped["status"] == "STOPPED" and stopped["exitCode"] != 0, "Stopped attempt status changed")
    check(old["commit"] == stopped["commit"] == ORIGINAL and old["runId"] != current["runId"], "Run binding changed")
    check(old["freezeSha256"] == stopped["freezeSha256"] and old["partialSha256"] == digest(raw), "Partial ledger changed")
    rows = partial_rows(raw)
    check(len(rows) == old["completeRows"] == 69, "Incomplete preserved rows")
    problems = [r for r in rows if r.get("rewardError")]
    check(len(problems) == len(old["failureRows"]) == 1, "Wrong number of affected observations")
    before, after = problems[0], current["row"]
    binding = old["failureRows"][0]
    check(binding["row"] == before and current["measuredCommit"] == REPAIRED, "Source or receipt drift")
    same = ("relativePath", "leftPredicate", "rightPredicate", "distance", "rewardPoolSize", "nativeOperationStatus")
    check(all(before[k] == after[k] for k in same), "Replacement source selection or native result changed")
    check(before["rewardError"].startswith("ClassCastException:") and before["candidateReward"] is None, "Original failure missing")
    check(after["distance"] == 21 and after["rewardPoolSize"] == 100 and after["nativeOperationStatus"] == "MATCHED", "Invalid replacement comparison")
    check(not after.get("rewardError") and 0 <= after["candidateReward"] <= 1 and 0 <= after["groundTruthReward"] <= 1, "Rewards incomplete")
    for commit in (ORIGINAL, REPAIRED):
        source = subprocess.check_output(["git", "-C", str(repo), "show", commit + ":classified-data/" + after["relativePath"]])
        check(digest(source) == binding["pathSha256"], "Predicate input changed")
    check("Each solver translation must start with an empty root scope" in (HERE / "original-regression.log").read_text(), "Old scope regression missing")
    check("32 reward assertions passed" in (HERE / "repaired-regression.log").read_text(), "Reward control missing")
    stage = read("canonical-stage-receipt.json")
    checked = [o for o in stage["outputs"] if o["path"] == "diagnostic-operations-distances.json"]
    check(len(checked) == 1 and checked[0]["sha256"] == current["rawBatchSha256"], "Raw stage receipt changed")
    if fresh_raw is not None:
        import sys
        sys.path.insert(0, str(repo / "scripts"))
        from verify_historical_pair_coverage import batch_rows
        with fresh_raw.open("rb") as f:
            h = hashlib.sha256()
            for chunk in iter(lambda: f.read(1024 * 1024), b""):
                h.update(chunk)
        check(h.hexdigest() == current["rawBatchSha256"], "Fresh full batch changed")
        matches = (r for r in batch_rows(fresh_raw) if r["relativePath"] == after["relativePath"])
        check(list(matches) == [after], "Fresh comparison differs from the recorded result")
    return {"originalRun": old["runId"], "resolvedIn": current["runId"], "originalCompletedRows": len(rows),
            "source": after["relativePath"], "distance": after["distance"], "candidateReward": after["candidateReward"],
            "groundTruthReward": after["groundTruthReward"], "includedPartialRows": 0}

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--fresh-batch", type=Path)
    args = parser.parse_args()
    print(json.dumps(verify(args.repo.resolve(), args.fresh_batch), sort_keys=True))
