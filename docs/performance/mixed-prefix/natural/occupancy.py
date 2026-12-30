"""Recount worker occupancy and adjacent JVM differences in the two natural controls."""
import json
from math import sqrt
from pathlib import Path
from statistics import mean, median, quantiles, stdev

DATA = Path(__file__).resolve().parent.parent
WORKERS = 16
JARS = (
    "0797d2d9f9aa96e017f48ae0119fccc5932b64095a02b2d55ddbf568c8106094",
    "8075e99a4983fabb81e4a5bf5357db07993a31c71dc51faa0a800fdcaa14bcbe",
)


def read_pairs():
    pairs = {"typed": [], "untyped": []}
    digests = set()
    previous = ""
    for ledger in ("repeats", "replication"):
        rows = json.loads((DATA / f"{ledger}.json").read_bytes())
        for i, (r, arm, binary) in enumerate(zip(rows, "UUTTTTUUTTUUUUTT", "0110011010011001", strict=True)):
            assert r["i"] == i and r["jar"] == JARS[int(binary)]
            assert r["arm"] == ("slotted-egraph-typed" if arm == "T" else "slotted-egraph")
            assert r["tree"] == "d6190687c0fae8153d86f8cc398a35adbf7e94c9"
            assert r["rows"] == 61598 and r["changedValues"] == 0 and r["zeros"] == 2228
            assert r["distanceSum"] == (1011552 if arm == "T" else 1005568)
            assert r["started"] > previous and r["digest"] not in digests
            previous = r["started"]
            digests.add(r["digest"])
        for i in range(0, len(rows), 2):
            old, new = sorted(rows[i:i + 2], key=lambda r: JARS.index(r["jar"]))
            assert (old["jar"], new["jar"]) == JARS and old["arm"] == new["arm"]
            arm = "typed" if old["arm"].endswith("-typed") else "untyped"
            pairs[arm].append((f"{ledger}[{i},{i+1}]", measures(old), measures(new)))
    return pairs


def measures(r):
    parse = r["parseTaskSeconds"]
    engine = r["engineTaskSeconds"]
    return {
        "Process wall": r["wall"],
        "  Parse and AST": parse / WORKERS,
        "  Engine": engine / WORKERS,
        "  Remaining loop": r["wallSeconds"] - (parse + engine) / WORKERS,
        "  Outside loop": r["wall"] - r["wallSeconds"],
        "Parse worker CPU": r["parseCpuSeconds"],
        "Parse elapsed minus CPU": parse - r["parseCpuSeconds"],
        "Engine worker CPU": r["engineCpuSeconds"],
        "Engine elapsed minus CPU": engine - r["engineCpuSeconds"],
        "  Adaptation CPU": r["adapterCpuSeconds"],
        "  Comparison CPU": r["comparisonCpuSeconds"],
        "  Two inv15 pairs CPU": r["outlierSeconds"],
        "  Rest of engine CPU": r["engineCpuSeconds"] - r["outlierSeconds"],
    }


def report(arm, pairs):
    assert len(pairs) == 8
    print(f"\n{arm.capitalize()}    8 adjacent pairs    times in milliseconds")
    print(f"{'Measure':25} {'v3.8.3':>10} {'Candidate':>10} {'Mean Δ':>9} {'Median Δ':>10}"
          f" {'95% paired t interval':>23} {'Δ < 0':>7} {'Mean Δ omitting one pair':>26}")
    for key in pairs[0][1]:
        if key == "Parse worker CPU":
            print("Summed worker times below. Engine subgroups overlap.")
        old = mean(a[key] for _, a, b in pairs) * 1000
        new = mean(b[key] for _, a, b in pairs) * 1000
        delta = [(b[key] - a[key]) * 1000 for _, a, b in pairs]
        d = mean(delta)
        margin = 2.364624252 * stdev(delta) / sqrt(8)  # t(7), two-sided 95%
        leave_one_out = [(sum(delta) - x) / 7 for x in delta]
        print(f"{key:25} {old:10.1f} {new:10.1f} {d:+9.1f} {median(delta):+10.1f}"
              f"  [{d-margin:+9.1f}, {d+margin:+9.1f}] {sum(x < 0 for x in delta):5}/8"
              f"     [{min(leave_one_out):+9.1f}, {max(leave_one_out):+9.1f}]")
        if key == "Process wall":
            q1, _, q3 = quantiles(delta, n=4, method="inclusive")
            fence = 1.5 * (q3 - q1)
            flagged = [i for i, x in enumerate(delta) if x < q1 - fence or x > q3 + fence]
            wall = delta
            sensitivity = leave_one_out
    print(f"{len(flagged)}/8 wall differences fall outside 1.5 IQR fences (inclusive quartiles). All pairs retained.")
    for i in flagged:
        print(f"  {pairs[i][0]}  Δ {wall[i]:+.1f} ms, mean Δ without this pair {sensitivity[i]:+.1f} ms")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    print("Δ = candidate minus v3.8.3. Positive elapsed Δ means slower. Each binary mean covers 8 JVMs per arm.")
    print("Process wall splits into successful parse and engine elapsed sums divided by 16 workers,")
    print("the loop remainder (including skips and idle capacity), and time outside the loop.")
    print("Occupancy includes waits. This accounting does not identify causes of latency.")
    print("Intervals assume independent paired differences and are descriptive for these two schedules.")
    for name, group in read_pairs().items():
        report(name, group)
