"""Generate a throwaway observing copy only. Never include it in the measured JAR."""
from pathlib import Path
import hashlib, sys

source, work = map(Path, sys.argv[1:])
assert hashlib.sha256(source.read_bytes()).hexdigest() == '49be01011328fe6b5570d349d4866f5286d1d1893570354da9a20b63a66db975'
text = source.read_text()
def replace(old, new):
    global text
    assert text.count(old) == 1, old
    text = text.replace(old, new)

replace('        class Selection implements', '''        var audit = NaturalAudit.current.get();
        class Selection implements''')
replace('            private boolean prepared;', '''            private boolean prepared;
            int visits;''')
replace('                if (!prepared && best != null)', '''                visits++;
                if (!prepared && best != null)''')
replace('                if (bound != null && bound.loses(names)) return;', '''                if (bound != null && bound.loses(names)) {
                    if (bound.mixedTypes) {
                        if (sortCommutative(rename(term, names)).compareTo(best) <= 0)
                            throw new AssertionError("non-strict rejection");
                        boolean domain = false;
                        for (int i = 0; i < bound.domains.length; i++) {
                            int cmp = bound.domains[i].compareTo(bound.incumbent.children().get(i).children().get(1));
                            if (cmp < 0) throw new AssertionError("smaller domain");
                            if (cmp > 0) { domain = true; break; }
                        }
                        if (domain) audit.domain++; else audit.operand++;
                    } else audit.uniformLost++;
                    return;
                }''')
replace('        return selection.best == null', '''        var shape = PrefixBound.prepare(term);
        if (uncapped || selection.visits < 1 || selection.visits > 40320
                || selection.prepared != (selection.visits > 1)
                || (selection.bound != null) != (selection.prepared && shape != null))
            throw new AssertionError("bounded traversal");
        audit.observe(term, selection.visits, shape != null, shape != null && shape.mixedTypes,
                shape != null && COMMUTATIVE_HEADS.contains(shape.body.head()),
                selection.bound != null);
        return selection.best == null''')
with (work/source.name).open("x") as f:
    f.write(text)
