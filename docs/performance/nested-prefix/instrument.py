"""Build isolated lockstep observers. Never add these to the candidate jar."""
from pathlib import Path
import hashlib, subprocess, sys

here = Path(__file__).resolve().parent
repo = here.parents[2]
work = Path(sys.argv[1])
source = Path('src/is/fivefivefive/CanDis/core/egraph/SlotCanonicalizer.java')
current = (repo/source).read_text()
previous = subprocess.check_output(['git', 'show', '8fd5391c755a0699b3ab748f56e71041e1511e09:'+str(source)],
                                   cwd=repo, text=True)
driver = (here.parent/'mixed-prefix/natural/NaturalAudit.java').read_text()
def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()
assert digest(current) == '01ac19e7c78c39a54c5582fe955cca4ab80edd4c03ebda51b25dc9509cdfdc40'
assert digest(previous) == '49be01011328fe6b5570d349d4866f5286d1d1893570354da9a20b63a66db975'
assert digest(driver) == 'd493ff24855570dce3ccd0e3f78c319143ded307c176d07ba56e3e4c4830dce8'
def once(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)
def write(name, text):
    with (work/(name+'.java')).open('x') as f:
        f.write(text)
flat = once(current, 'return nestedOrder(term.children(), best.children(), names);', 'return -1;')
for name, code in [('Previous', previous), ('Flat', flat)]:
    write(name, once(code.replace('SlotCanonicalizer', name),
                     'private static final class PrefixBound', 'static final class PrefixBound'))

extra = 'oldMixed flatMixed strictMixed tiesMixed oldUniform flatUniform strictUniform tiesUniform'.split()
driver = once(driver, '    String barrier', '    int '+', '.join(extra)+';\n    String barrier')
driver = once(driver, 'uniformPrepared, uniformLost};', 'uniformPrepared, uniformLost, '+', '.join(extra)+'};')
driver = once(driver, 'uniformLost");', 'uniformLost' + ''.join('\\t'+f for f in extra) + '");')
write('NaturalAudit', driver)

text = once(current, '        class Selection implements', '''        var audit = NaturalAudit.current.get();
        var previous = Previous.PrefixBound.prepare(term);
        var flat = Flat.PrefixBound.prepare(term);
        class Selection implements''')
text = once(text, '            private boolean prepared;', '''            private boolean prepared;
            int visits;
            AlloyTerm fullBest;''')
text = once(text, '                if (!prepared && best != null)', '''                visits++;
                if (!prepared && best != null)''')
text = once(text, '                    if (bound != null) bound.record(best);', '''                    if ((bound == null) != (previous == null) || (bound == null) != (flat == null))
                        throw new AssertionError("eligibility drift");
                    if (bound != null) {
                        bound.record(best);
                        previous.record(best);
                        flat.record(best);
                    }''')
text = once(text, '''                if (bound != null && bound.loses(names)) return;
                AlloyTerm candidate = sortCommutative(rename(term, names));''', '''                boolean skip = bound != null && bound.loses(names);
                AlloyTerm candidate = sortCommutative(rename(term, names));
                int order = fullBest == null ? -1 : candidate.compareTo(fullBest);
                if (order < 0) fullBest = candidate;
                if (bound != null) {
                    boolean old = previous.loses(names), partial = flat.loses(names);
                    if ((old && !partial) || (partial && !skip) || (skip && order <= 0))
                        throw new AssertionError("lost rejection or non-strict rejection");
                    if (bound.mixedTypes) {
                        if (old) audit.oldMixed++;
                        if (partial) audit.flatMixed++;
                        if (order > 0) audit.strictMixed++;
                        if (order == 0) audit.tiesMixed++;
                        if (skip) {
                            boolean domain = false;
                            for (int i = 0; i < bound.domains.length; i++) {
                                int cmp = bound.domains[i].compareTo(bound.incumbent.children().get(i).children().get(1));
                                if (cmp < 0) throw new AssertionError("smaller domain");
                                if (cmp > 0) { domain = true; break; }
                            }
                            if (domain) audit.domain++; else audit.operand++;
                        }
                    } else {
                        if (old) audit.oldUniform++;
                        if (partial) audit.flatUniform++;
                        if (order > 0) audit.strictUniform++;
                        if (order == 0) audit.tiesUniform++;
                        if (skip) audit.uniformLost++;
                    }
                }
                if (skip) {
                    if (best != fullBest) throw new AssertionError("rejected minimum");
                    return;
                }''')
text = once(text, '''                    if (bound != null) bound.record(candidate);
                }''', '''                    if (bound != null) {
                        bound.record(candidate);
                        previous.record(candidate);
                        flat.record(candidate);
                    }
                }
                if (best != fullBest) throw new AssertionError("different first minimum");''')
text = once(text, '        return selection.best == null', '''        var shape = PrefixBound.prepare(term);
        if (uncapped || selection.visits < 1 || selection.visits > 40320
                || selection.prepared != (selection.visits > 1)
                || (selection.bound != null) != (selection.prepared && shape != null))
            throw new AssertionError("bounded traversal");
        audit.observe(term, selection.visits, shape != null, shape != null && shape.mixedTypes,
                shape != null && COMMUTATIVE_HEADS.contains(shape.body.head()), selection.bound != null);
        return selection.best == null''')
write('SlotCanonicalizer', text)
