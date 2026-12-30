"""Add the optional second observation to the instrumented copy, in a new output tree."""
import csv, gzip, sys
from pathlib import Path

work, catalog, output = map(Path, sys.argv[1:])
output.mkdir()
text = (work/'SlotCanonicalizer.java').read_text()
def replace(old, new):
    global text
    assert text.count(old)==1, old
    text=text.replace(old,new)

replace('                if (bound != null && bound.loses(names)) {', '''                if (bound != null && bound.mixedTypes) bound.reason = "alignment";
                if (bound != null && bound.loses(names)) {''')
replace('                if (best == null || candidate.compareTo(best) < 0) {', '''                if (bound != null && bound.mixedTypes) {
                    int order = candidate.compareTo(best);
                    String outcome = order < 0 ? "win" : order == 0 ? "tie" : "loss";
                    audit.retained.merge(outcome + "/" + bound.reason, 1, Integer::sum);
                }
                if (best == null || candidate.compareTo(best) < 0) {''')
replace('        private AlloyTerm incumbent;', '''        private AlloyTerm incumbent;
        private String reason;

        // Distinguish uncertainty from a known smaller projected operand.
        private static String negative(AlloyTerm x, AlloyTerm y, Map<String,String> names) {
            if (!x.head().equals(y.head())) return "smallerHead";
            if (x.isVariable()) return names.get(x.atom()) == null ? "unmapped" : "smallerLeaf";
            if (!x.atom().equals(y.atom())) return "atom";
            if (!x.slotType().equals(y.slotType())) return "type";
            if (x.children().size() != y.children().size()) return "arity";
            if (isBinder(x) || x.head().startsWith("DECL/")) return "binder";
            if (COMMUTATIVE_HEADS.contains(x.head())) return "nested-" + x.head();
            for (int i=0; i<x.children().size(); i++) {
                AlloyTerm a = x.children().get(i), b = y.children().get(i);
                int c = projectedOrder(a,b,names);
                if (c<0) return negative(a,b,names);
                if (c>0) break;
            }
            throw new AssertionError("not negative");
        }''')
replace('                if (cmp != 0) return cmp > 0;', '''                if (cmp != 0) { reason="domain"; return cmp > 0; }''')
replace('            if (!COMMUTATIVE_HEADS.contains(body.head())) return false;', '''            if (!COMMUTATIVE_HEADS.contains(body.head())) {
                reason="body-" + body.head();
                return false;
            }
            reason="equalBag";''')
replace('                    if (cmp < 0) return false;', '''                    if (cmp < 0) {
                        if (mixedTypes) reason=negative(body.children().get(j),best.get(i),names);
                        return false;
                    }''')
(output/'SlotCanonicalizer.java').write_text(text)
text=(Path(__file__).parent/'NaturalAudit.java').read_text()
replace('    String barrier =', '''    final TreeMap<String,Integer> retained = new TreeMap<>();
    String barrier =''')
replace('        output.println(line);', '''        for (var row : a.retained.entrySet())
            reasons.println(id+"\\t"+index+"\\t"+row.getKey()+"\\t"+row.getValue());
        output.println(line);''')
replace('    static PrintWriter output, modules, pairs;', '    static PrintWriter output, modules, pairs, reasons;')
replace('        var done =', '''        reasons = writer(out,"retained","id\\tindex\\treason\\tcount");
        var done =''')
replace('List.of(output,modules,pairs)', 'List.of(output,modules,pairs,reasons)')
(output/'NaturalAudit.java').write_text(text)
with gzip.open(catalog/'ordinary/audit/modules.csv.gz','rt') as f:
    names = {r['representative'] for r in csv.DictReader(f) if int(r['predicates'] or 0)>0}
with (work.parent/'ordinary.tsv').open() as source, (output/'ordinary.tsv').open('x') as dest:
    for row in source:
        if row.split('\t')[0] in names:
            dest.write(row)
