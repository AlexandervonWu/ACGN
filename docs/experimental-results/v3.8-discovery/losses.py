"""Reproduce every positive lost relative to Tier 3 and remove its one indexed witness."""
import argparse
import csv
import gzip
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from transfer import SCORES, SEEDS
from transfer_replay import HERE, JAR, ROOT, inputs, partition, donors, overlay, replace, pin, require


def inspect(jar, tmp):
    pin(jar, JAR)
    names, folds, positives, _, expected, templates = inputs()
    libs = ROOT / "lib"
    hashes = json.loads(pin(libs / "dependencies.json",
                            "f322366cf73dcd8ba1b65fe585c5748ae2007e65b893a75ee830bcf03be0a4a8"))
    for name in names:
        pin(libs / name, hashes[name]["sha256"])
    cp = os.pathsep.join(map(str, [jar.resolve(), *(libs / name for name in names)]))
    overlay(tmp)
    # Restrict the driver to loss paths and expose which side(s) changed.
    src = (HERE / "Transfer.java").read_text()
    src = replace(src, "if (!soleDonor.equals(exercise)) return true;",
                  'if (key.equals(System.getProperty("omit"))) return false;\n'
                  '        if (!soleDonor.equals(exercise)) return true;')
    src = replace(src, 'String.join(",", observed);',
                  r'String.join(",", observed) + "\t" + roots.leftRules() + "\t" + roots.rightRules() + "\t" + roots.jointRules();')
    src = replace(src, 'done.get() != 18778 || blockedKeys.get() == 0 || blockedTemplates.get() == 0',
                  'done.get() != jobs.size()')
    (tmp / "Transfer.java").write_text(src)
    subprocess.run(["javac", "--release", "17", "-proc:none", "-cp", cp, "-d", tmp,
                    tmp / "Transfer.java", tmp / "PredicateTheorems.java", tmp / "IndexedAlternatives.java"],
                   cwd=ROOT, check=True)
    with gzip.open(HERE / "middle.tsv.gz", "rt") as f:
        base = {path for path, _, score in csv.reader(f, delimiter="\t") if score == "0"}
    seeds = gzip.decompress(SEEDS.read_bytes()).decode()
    report = []
    for unit, ledger in SCORES.items():
        keys, patterns, _ = donors(seeds, expected, partition(folds, unit), templates)
        with (tmp / "donors").open("w") as f:
            for item, sources in {**keys, **patterns}.items():
                print(next(iter(sources)) if len(sources) == 1 else "*", item, sep="\t", file=f)
        with gzip.open(ledger, "rt") as f:
            losses = {p: (d, k) for p, d, k in csv.reader(f, delimiter="\t") if p in base and int(d)}
        witness, = {k for d, k in losses.values()}
        require(witness in keys, "Expected one common indexed witness")
        with (tmp / "jobs").open("w") as f:
            for row in positives:
                if row[0] in losses:
                    print(*row, file=f, sep="\t")
        for omitted in ("", witness):
            subprocess.run(["java", "-ea", "-XX:ActiveProcessorCount=2", "-Xmx1g", "-Domit=" + omitted,
                            "-Dorg.slf4j.simpleLogger.defaultLogLevel=warn", "-cp", str(tmp)+os.pathsep+cp,
                            "is.fivefivefive.CanDis.Transfer", tmp / "donors", tmp / "jobs", tmp / "scores", unit],
                           cwd=ROOT, check=True)
            seen = set()
            for line in (tmp / "scores").read_text().splitlines():
                path, score, hit, left, right, joint = line.split("\t")
                require(path in losses and path not in seen, path)
                require((score, hit) == (("0", "") if omitted else losses[path]), "Unexpected score " + path)
                seen.add(path)
                report.append(dict(fold=unit, path=path, omit=omitted, score=int(score),
                                   left=left, right=right, joint=joint))
            require(seen == losses.keys(), "Incomplete losses")
    return json.dumps(report, indent=2) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("jar", type=Path)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="ablation-losses-") as temp:
        results = inspect(args.jar, Path(temp).resolve())
    output = HERE / "losses.json"
    if args.write:
        output.write_text(results)
    else:
        require(results == output.read_text(), "Different loss controls")
    print("Verified the filtered comparison and single-key intervention for every lost pair.")
