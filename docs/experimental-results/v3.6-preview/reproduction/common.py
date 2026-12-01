"""Byte-level evidence primitives. All paths in inventories are relative and unambiguous."""
import gzip
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
PINS = dict(line.split("=", 1) for line in (HERE / "v3.6-preview.env").read_text().splitlines() if line and not line.startswith("#"))
COMMIT = PINS["producer_commit"]
JAR = PINS["jar_sha256"]
V35 = "e618529d7105c8bc0af148062a0972f0f46931e6"
PREFIX = "docs/experimental-results/v3.5/headline/"
BASE = {
    "inputs/references.jsonl.gz": "a135caa38f3c6720fb5c00581fe4a72808068081c6e2a2d7b4f4e44ed3e51524",
    "paired-comparisons.jsonl.gz": "af75a67eeee43673e09b25856bea524c84b548f0691734ed09e7d0262dd76f23",
    "correct-pool-pairs.jsonl.gz": "f5551ce7094ac6d8dbe205f39a6ef819c228afd1e15f8317ef5b71f8bdd4a85f",
    "ablation-distances.csv.gz": "89865c732d885ae9ad2b3f5ac4b2350ff19cb25a5be5ffdb03145dba321e48bb",
    "ranking-scores.jsonl.gz": "29f8dde2fc162d19e019a2cfd56fef91a0431fff8e378d9957ce899633c18f7b",
    "run-receipt.json": "7169a90996c75141366285b3c23c0ed53d3861e20f448fa2c101fcbef774e879"
}


def check(ok, message):
    if not ok:
        raise ValueError(str(message))


def sha(path):
    with path.open("rb") as handle:
        return hashlib.file_digest(handle, "sha256").hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def rows(path):
    with (gzip.open(path, "rt", encoding="utf-8") if path.suffix == ".gz" else path.open(encoding="utf-8")) as handle:
        yield from map(json.loads, handle)


def relative(name):
    p = PurePosixPath(name)
    check(name == p.as_posix() and p.parts and not p.is_absolute() and ".." not in p.parts and all(ord(c)>=32 and c!='\\' for c in name), f"Unsafe inventory path {name!r}")
    return name


def listed(path):
    result = {}
    for line in path.read_bytes().decode().splitlines():
        digest, name = line.split("  ", 1)
        name = relative(name)
        check(name not in result and re.fullmatch("[0-9a-f]{64}", digest), f"Invalid checksum line {line!r}")
        result[name] = digest
    return result


def files(root, skip):
    result = []
    for path in root.rglob("*"):
        check(not path.is_symlink(), f"Unexpected symlink {path}")
        if path.is_file() and path != root / skip:
            result.append(path.relative_to(root).as_posix())
    return sorted(result)


def inventory(root, filename, write_new=False):
    actual = {name: sha(root/name) for name in files(root, filename)}
    output = root / filename
    if write_new:
        output.write_bytes("".join(f"{digest}  {name}\n" for name, digest in actual.items()).encode())
    else:
        declared = listed(output)
        check(actual == declared, f"Byte inventory mismatch in {root}: " + str(sorted(set(actual)^set(declared) | {n for n in actual.keys() & declared.keys() if actual[n]!=declared[n]})[:8]))
    return len(actual)


def copy(source, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, dest)


def git_blob(repo, commit, name):
    return subprocess.check_output(["git", "-C", repo, "show", commit + ":" + relative(name)])


def git_roundtrip(root):
    """Use a new isolated Git index with CRLF conversion enabled. Never touch a source Git index."""
    root = root.resolve()
    with tempfile.TemporaryDirectory() as temp:
        g = Path(temp)/"index.git"
        subprocess.run(["git", "init", "-q", "--bare", "--object-format=sha1", g], check=True)
        cmd = ["git", "--git-dir", str(g), "--work-tree", str(root), "-c", "core.autocrlf=true"]
        subprocess.run([*cmd, "add", "-f", "."], cwd=root, check=True)
        index = {}
        for record in subprocess.check_output([*cmd, "ls-files", "--stage", "-z"], cwd=root).split(b"\0"):
            if record:
                mode, oid, name = re.fullmatch(rb"([0-7]+) ([0-9a-f]{40}) 0\t(.+)", record).groups()
                index[name.decode()] = oid.decode()
        check(set(index)==set(files(root, "")), "Git index coverage mismatch")
        for name, oid in index.items():
            path = root/name
            h = hashlib.sha1(f"blob {path.stat().st_size}\0".encode())
            with path.open("rb") as stream:
                while block := stream.read(1024*1024):
                    h.update(block)
            check(h.hexdigest()==oid, f"Git changed bytes on add: {name}")
    return len(index)
