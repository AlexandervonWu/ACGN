"""Embed only proved equivalences in the default command reader."""
import argparse
from proofs import ROOT, statement_index, sources, generalizations

OUT = ROOT / "src/is/fivefivefive/CanDis/augmentation/rules/TheoremIndex.java"


def render():
    files = sources()
    guards = generalizations(files)
    lines = [
        "package is.fivefivefive.CanDis.augmentation.rules;",
        "",
        "import java.util.HashMap;",
        "import java.util.Map;",
        "",
        "// Generated from full Lean theorem statements by scripts/predicate_rules/index.py.",
        "final class TheoremIndex {",
        "    private TheoremIndex() {}",
        "    static final Map<String,String> BASIS;",
        "    static final Map<String,String> GENERALIZATIONS = Map.ofEntries(",
        ",\n".join(f'        Map.entry("{key}", "{guard}")' for key,guard in sorted(guards.items())),
        "    );",
        "    static {",
        "        var values = new HashMap<String,String>();",
    ]
    entries = [f'        values.put("{key}", "{row["basis"]}");'
               for key, row in sorted(statement_index(files).items()) if row["basis"] != "WIDER_SAT"]
    return "\n".join(lines) + "\n" + "\n".join(entries) + "\n        BASIS = Map.copyOf(values);\n    }\n}\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    if parser.parse_args().write:
        OUT.write_text(render(), encoding="utf-8")
    elif OUT.read_text(encoding="utf-8") != render():
        raise SystemExit("Default theorem registry differs from Lean headers")
