"""Audit the compiled declarations of the predicate rules, including auxiliary definitions."""
from hashlib import sha256
import os
import re
import subprocess

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
FORBIDDEN = re.compile(
    r"(?i)\b(?:sorry\w*|admit\w*|axiom\w*|constants?|unsafe|opaque|extern|"
    r"implemented_by|native_decide|ofReduceBool|ofReduceNat|run_tac|run_elab|"
    r"set_option|macro|elab|initialize|partial)\b|(?m:^\s*syntax\b)")
INSPECT = r"""
open Lean in
run_cmd do
  let env ← getEnv
  for mod in targets do
    let some i := env.header.moduleNames.idxOf? mod
      | throwError "missing module {mod}"
    for c in env.header.moduleData[i]!.constants do
      if c matches .axiomInfo _ then
        throwError "forbidden local declaration {c.name}"
      let deps ← collectAxioms c.name
      let kind := if c.isUnsafe then "unsafe" else if c matches .thmInfo _ then "theorem" else "other"
      IO.println s!"{mod}\t{kind}\t{c.name}\t{String.intercalate "," (deps.toList.map toString)}"
"""


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return sha256(data).hexdigest()


def source_check(name, text):
    match = FORBIDDEN.search(text)
    require(not match, f"disallowed token in {name}: {match and match[0]}")
    return set(re.findall(r"^theorem\s+([A-Za-z_0-9]+)\b", text, re.M))


def run(cmd, out, code=None):
    env = dict(os.environ, ELAN_TOOLCHAIN="leanprover/lean4:v4.36.0",
               LEAN_PATH=str(out), LEAN_NUM_THREADS="1")
    p = subprocess.run(cmd, cwd=out, env=env, input=code, text=True,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    require(p.returncode == 0, f"{cmd[0]} {cmd[-1]} failed\n{p.stdout[-2000:]}")
    return p.stdout


def inspect(out, modules):
    code = "import Lean\n" + "".join(f"import {m}\n" for m in modules)
    code += "def targets : List Lean.Name := [" + ",".join(chr(96)+m for m in modules) + "]\n"
    lines = run(["lean", "-j1", "-DwarningAsError=true", "--stdin"], out, code + INSPECT)
    inventory = {name: {} for name in modules}
    for line in lines.splitlines():
        m, kind, name, deps = line.split("\t")
        actual = set(filter(None, deps.split(",")))
        require(actual <= ALLOWED, f"disallowed dependencies for {name}: {actual - ALLOWED}")
        if kind == "unsafe":
            # Lean.Meta.Constructions.CtorIdx emits these two runtime implementations.
            require(m == "SideRules" and not actual and name in
                    {"SideRules.Guard.ctorIdx._impl", "SideRules.Rule.ctorIdx._impl"},
                    f"unexpected unsafe declaration {name}")
        require(name not in inventory[m], f"duplicate {name}")
        inventory[m][name] = (kind, sorted(actual))
    return inventory


def controls(out):
    for token in ("sorry", "sorryAx", "admit", "axiom", "native_decide"):
        try:
            source_check("negative control", token)
        except ValueError:
            continue
        raise ValueError("source control accepted " + token)
    # These isolated fixtures never enter a proof module or a production build.
    for name, code, diagnostic in (
            ("Unused", "axiom foreignPremise : Prop", "forbidden local declaration"),
            ("Admitted", "theorem bogus : False := by sorry", "disallowed dependencies")):
        (out / (name + ".lean")).write_text(code + "\n")
        run(["lean", "-j1", "-o", name + ".olean", name + ".lean"], out)
        try:
            inspect(out, [name])
        except ValueError as err:
            require(diagnostic in str(err), str(err))
            continue
        raise ValueError(f"compiled control accepted {name}")
