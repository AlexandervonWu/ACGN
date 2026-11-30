"""Recount the classified Alloy4Fun inputs from the measured and upstream Git trees.

From a CanDis Git checkout containing the measured revision, run
python3 -B check_dataset_origin.py OUTPUT.json with GitHub CLI access.
"""
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tarfile

UPSTREAM = "NoviceAlloyModels/NoviceAlloyStudy"
CLASSIFIED = "7ee0846bffdce3e46baf5ed79a4d964071805890"
STUDY = "b35202f2d84f64f12f9bc03e1992265304151d40"
CATEGORIES = {"correct", "over", "under", "both"}


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


def upstream_tree(oid):
    reply = subprocess.check_output(["gh", "api", f"repos/{UPSTREAM}/git/trees/{oid}"])
    data = json.loads(reply)
    if data["truncated"]:
        raise ValueError("Incomplete upstream tree " + oid)
    return {item["path"]: item["sha"] for item in data["tree"] if item["type"] == "tree"}


def local_tree(prefix):
    data = git("ls-tree", "-z", f"{STUDY}:classified-data{prefix}")
    result = {}
    for row in data.rstrip("\0").split("\0"):
        meta, name = row.split("\t")
        _, kind, oid = meta.split()
        if kind != "tree":
            raise ValueError("Unexpected file at " + name)
        result[name] = oid
    return result


def measured_dataset():
    # Read committed bytes so that an unrelated workspace edit cannot change the receipt.
    digest = hashlib.sha256()
    counts = Counter()
    total_bytes = 0
    last = ()
    with subprocess.Popen(["git", "archive", STUDY + ":classified-data"], stdout=subprocess.PIPE) as proc:
        with tarfile.open(fileobj=proc.stdout, mode="r|") as archive:
            for item in archive:
                if item.isdir():
                    continue
                parts = tuple(item.name.split("/"))
                if not item.isfile() or len(parts) != 3 or parts[1] not in CATEGORIES or not item.name.endswith(".als"):
                    raise ValueError("Unexpected study file " + item.name)
                if parts <= last:
                    raise ValueError("Archive paths differ from the measurement order at " + item.name)
                last = parts
                data = archive.extractfile(item).read()
                digest.update(item.name.encode() + b"\0" + data + b"\xff")
                counts[parts[1]] += 1
                total_bytes += len(data)
        # Git emits trailing tar padding after the last member.
        proc.stdout.read()
        if proc.wait() != 0:
            raise ValueError("Could not read committed dataset")
    return counts, total_bytes, digest.hexdigest()


def main(output):
    root = upstream_tree(CLASSIFIED)["SubmissionsByClassification"]
    upstream = upstream_tree(root)
    if upstream.keys() != local_tree("").keys():
        raise ValueError("Different exercise selection")

    def exercise(entry):
        name, oid = entry
        published = {k: v for k, v in upstream_tree(oid).items() if k in CATEGORIES}
        current = local_tree("/" + name)
        if published != current:
            raise ValueError("Different classified data in " + name)
        return name, current

    with ThreadPoolExecutor(max_workers=4) as pool:
        categories = dict(pool.map(exercise, sorted(upstream.items())))
    counts, size, sha256 = measured_dataset()
    result = dict(sourceRepository=UPSTREAM, sourceCommit=CLASSIFIED, sourceDirectory="SubmissionsByClassification",
                  sourceTree=root, studyCommit=STUDY, studyDirectory="classified-data",
                  studyTree=git("rev-parse", STUDY + ":classified-data").strip(), selectedCategories=sorted(CATEGORIES),
                  exercises=len(categories), matchingSubtrees=sum(map(len, categories.values())),
                  files=sum(counts.values()), filesByCategory=counts, categoryTrees=categories,
                  datasetSha256=sha256, datasetBytes=size)
    output.write_text(json.dumps(result, sort_keys=True, indent=2) + "\n")
    print(f"{result['exercises']} exercises, {result['matchingSubtrees']} matching Git trees, {result['files']} Alloy files, SHA-256 {sha256}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
