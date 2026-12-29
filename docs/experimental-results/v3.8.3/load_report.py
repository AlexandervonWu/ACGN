"""Report the CPU occupied by the service and by other work in each time window."""
import argparse
import gzip
import json
from datetime import datetime
from pathlib import Path

# The watchdog takes one CPU sample every ten seconds. Keep intervals
# entirely inside the respective windows, excluding both partial ends.
WINDOWS = {
    "full": ("manifest-create", "manifest-finalize"),
    "paired": ("canonical-batch", "record-canonical-batch"),
    "ranking": ("augmenter", "record-augmenter"),
    "natural": ("ablation", "semantic"),
    "capability": ("capability-arms", "capability-report"),
    "slots": ("slot-typing-natural", "record-slot-typing-natural"),
    "synthetic": ("slot-typing-synthetic", "record-slot-typing-synthetic"),
}


def compact(root):
    marks = dict(reversed(row.split()) for row in (root / "measure.log").read_text().splitlines())
    samples = []
    for row in (root / "cpu.jsonl").read_text().splitlines():
        record = json.loads(row)
        samples.append({key: record[key] for key in ("at", "monotonic", "hz", "host", "memBytes")} |
                       {"usage": record["service"]["usage_usec"], "oom": record["events"]["oom_kill"]})
    run = json.loads((root / "compact/run-receipt.json").read_bytes())
    return dict(runId=run["runId"], marks=marks, samples=samples)


def elapsed(first, last):
    return (datetime.fromisoformat(last) - datetime.fromisoformat(first)).total_seconds()


def summarize(data):
    result = {"runId": data["runId"]}
    for key, (start, stop) in WINDOWS.items():
        begin, end = data["marks"][start], data["marks"][stop]
        samples = [s for s in data["samples"] if begin <= s["at"] <= end]
        a, b = samples[0], samples[-1]
        wall = b["monotonic"] - a["monotonic"]
        busy = sum(b["host"][i] - a["host"][i] for i in (0, 1, 2, 5, 6)) / a["hz"]
        service = (b["usage"] - a["usage"]) / 1e6
        result[key] = {
            "elapsedSeconds": round(elapsed(begin, end), 3),
            "sampledSeconds": round(wall, 3),
            "meanServiceCpus": round(service / wall, 3),
            "estimatedOtherCpus": round((busy - service) / wall, 3),
            "maxSampledServiceGiB": round(max(s["memBytes"] for s in samples) / (2**30), 3),
            "serviceOomKills": b["oom"] - a["oom"],
        }
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture", nargs=2, type=Path, metavar=("OLD", "NEW"))
    args = parser.parse_args()
    here = Path(__file__).resolve().parent
    raw = here / "load-samples.json.gz"
    report = here / "load.json"
    if args.capture:
        payload = json.dumps([compact(root) for root in args.capture], sort_keys=True)
        raw.write_bytes(gzip.compress(payload.encode(), mtime=0))
    summary = [summarize(run) for run in json.loads(gzip.decompress(raw.read_bytes()))]
    if args.capture:
        report.write_text(json.dumps(summary, indent=2, sort_keys=True)+"\n")
    if summary != json.loads(report.read_bytes()):
        raise ValueError("Host load does not match samples")
    comparison = json.loads((here / "regression.json").read_bytes())
    if [r["runId"] for r in summary] != [r["runId"] for r in comparison["runs"]]:
        raise ValueError("Wrong CPU sample runs")
