"""Rebuild the five-stage runtime from registered Git objects, an independently hashed JAR and the preview drivers."""
import argparse
import hashlib
import importlib.util
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from common import COMMIT, JAR, HERE, V35, PREFIX, check, git_blob, relative, read, sha, write


def build(repo, temp):
    classes = temp/"classes"
    classes.mkdir()
    listing = temp/"sources.txt"
    names = sorted(p.relative_to(repo).as_posix() for p in (repo/"src").rglob("*.java"))
    check(len(names)==650, "Unexpected Java source list")
    listing.write_text("\n".join(names)+"\n",encoding="utf-8")
    subprocess.run(["javac","-J-Xmx512m","--release","17","-encoding","UTF-8","-cp","lib/*","-d",classes,"@"+str(listing)],cwd=repo,check=True)
    target = temp/"acgn-experiments.jar"
    subprocess.run(["jar","--create","--file",target,"--date=2000-01-01T00:00:00Z","-C",classes,"."], check=True)
    check(sha(target)==JAR,"Rebuilt JAR differs from measured preview; check Ubuntu JDK 17.0.21.1")
    return target


def prepare(args):
    repo, output = args.source.resolve(),args.output.resolve()
    check(output.parent.is_dir() and not output.exists(), "Use a fresh output under an existing directory")
    check(subprocess.check_output(["git","-C",repo,"rev-parse","HEAD"]).decode().strip()==COMMIT, "Use an isolated checkout of the measured source commit")
    listing = json.loads(git_blob(repo,V35,PREFIX+"reproduction/historical-inputs.json"))
    check(listing["commit"]=="9551f35d0f011ef1ac2c6382eaf32574d1322ff8" and len(listing["sha256"])==57,"Wrong v3.4 inventory")
    spec=importlib.util.spec_from_file_location("measured_prepare",HERE/"drivers/prepare.py")
    module=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.store=output.parent
    plot=str((args.plot_python or Path(sys.executable)).resolve())
    if not args.check_inputs:
        subprocess.run([plot,"-c","import matplotlib"],check=True)
    with tempfile.TemporaryDirectory(prefix=".preview-inputs-",dir=output.parent) as raw:
        temp=Path(raw)
        history=temp/"history"
        for name, expected in listing["sha256"].items():
            data=git_blob(repo,listing["commit"],name)
            check(hashlib.sha256(data).hexdigest()==expected,"Historical Git blob mismatch: "+name)
            dest=history/relative(name)
            dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(data)
        jar=None if args.check_inputs else args.jar or build(repo,temp)
        module.prepare(argparse.Namespace(source=repo,history=history,output=output,jar=jar,commit=COMMIT,sha256=JAR,check_inputs=args.check_inputs))
    if args.check_inputs:
        return
    h=output/"headline"
    script=h/"supervisor.py"
    original=script.read_bytes()
    # The driver is read from the original Git object, with its original interpreter.
    matches=re.findall(rb"\('synthetic-figures', \[('[^'\r\n]+'),'-B',", original)
    check(len(matches)==1 and original.count(matches[0])==1,"Unexpected plotting invocation in the historical supervisor")
    target=matches[0]
    measured=sha(script)
    script.write_bytes(original.replace(target,repr(plot).encode("utf-8")))
    hashes=read(h/"preflight/driver-hashes.json")
    check(hashes["supervisor.py"]==measured,"Unpinned supervisor")
    hashes["supervisor.py"]=sha(script)
    write(h/"preflight/driver-hashes.json",hashes)
    write(h/"preflight/portable-host.json",dict(measuredSupervisor=measured,localSupervisor=sha(script),plotPython=plot,change="Plot interpreter path only",commit=COMMIT,jarSha256=JAR,registeredHistoricalGitBlobs=len(listing["sha256"])))
    print("Prepared "+str(h)+"; start with its launch-service.sh or the documented foreground command.")
