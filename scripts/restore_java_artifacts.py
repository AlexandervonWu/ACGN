#!/usr/bin/env python3
"""Restore checksum-pinned Java dependencies and, optionally, archived build artifacts."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from urllib.error import URLError
from urllib.parse import quote
from urllib.request import urlopen


ROOT = Path(__file__).resolve().parents[1]
# Last public default-branch snapshot containing these exact build artifacts.
REVISION = "aa1be1ed3496c40ce40c051b3287b7f8aaeb4c25"
REPOSITORY = "AlexandervonWu/ACGN"
RELEASE_TAGS = {
    "57f5a2d8-f501-494d-81d5-b3f1396dbe18": "v2.1",
    "6000d695-8b5e-4972-b0ea-3d9e55111245": "artifact-freeze-v2",
    "659e248c-d3d6-4a2b-8d99-67a0ebcf9eb4": "v2.17",
    "db9f89bf-0965-4d74-8080-d9191d5f1aec": "v2.15",
    "dc368829-9623-4856-8bf1-b655aeaf59e0": "artifact-freeze-v1",
    "df4d8d4c-6265-4fe7-88d5-3aceee60398b": "v2.14",
}


def fetch(relative, use_git):
    if use_git:
        return subprocess.check_output(
            ["git", "cat-file", "blob", f"{REVISION}:{relative}"], cwd=ROOT
        )
    if relative.startswith("publication_runs/") and relative.endswith("/acgn-experiments.jar"):
        tag = RELEASE_TAGS[relative.split("/")[1]]
        release = f"https://github.com/{REPOSITORY}/releases/download/{tag}/acgn-experiments.jar"
        try:
            with urlopen(release, timeout=60) as response:
                return response.read()
        except URLError:
            pass  # The identical historical Git blob is a second download source.
    url = f"https://raw.githubusercontent.com/{REPOSITORY}/{REVISION}/{quote(relative)}"
    with urlopen(url, timeout=60) as response:
        return response.read()


def restore(relative, expected, use_git):
    target = ROOT / relative
    if target.is_symlink():
        raise ValueError(f"expected a regular file at {target}")
    if target.exists():
        if hashlib.sha256(target.read_bytes()).hexdigest() != expected:
            raise ValueError(f"checksum mismatch for existing {target}; move it aside before restoring")
        return
    data = fetch(relative, use_git)
    if hashlib.sha256(data).hexdigest() != expected:
        raise ValueError(f"downloaded bytes differ from the recorded SHA-256 of {relative}")
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(dir=target.parent, prefix=".restore-")
    temporary = Path(name)
    try:
        with os.fdopen(fd, "wb") as tmp:
            tmp.write(data)
        os.replace(temporary, target)
    finally:
        temporary.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--historical", action="store_true",
                        help="also restore the archived experiment JARs, verifier build, and Lean objects")
    parser.add_argument("--verifier-build", action="store_true",
                        help="also restore the exact prebuilt verifier inputs used by closure checks")
    options = parser.parse_args()
    libraries = json.loads((ROOT / "lib/dependencies.json").read_text(encoding="utf-8"))
    expected = {f"lib/{name}": spec["sha256"] for name, spec in libraries.items()}
    if options.historical or options.verifier_build:
        inventory = ROOT / "scripts/historical-java-artifacts.sha256"
        for line in inventory.read_text(encoding="utf-8").splitlines():
            digest, relative = line.split("  ", 1)
            if options.historical or relative.startswith("certificate-verifier/build/"):
                expected[relative] = digest
    use_git = shutil.which("git") and subprocess.run(
        ["git", "cat-file", "-e", f"{REVISION}^{{commit}}"], cwd=ROOT,
        stderr=subprocess.DEVNULL
    ).returncode == 0
    with ThreadPoolExecutor(max_workers=8) as workers:
        list(workers.map(lambda item: restore(*item, use_git), expected.items()))
    print(f"Verified {len(expected)} Java dependencies and build artifacts.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"Could not restore Java artifacts: {error}")
