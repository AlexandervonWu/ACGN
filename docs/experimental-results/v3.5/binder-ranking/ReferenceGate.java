package is.fivefivefive.CanDis;

import is.fivefivefive.CanDis.core.CanonicalDistance;
import is.fivefivefive.CanDis.core.NormalForm;
import is.fivefivefive.CanDis.core.SourceDependencyScope;
import is.fivefivefive.CanDis.metric.QuotientRepairDistance;
import java.io.*;
import java.lang.reflect.Field;
import java.nio.file.*;
import java.util.*;

/** Read the production-prepared right endpoint at each of the two changed scalar call sites. */
public final class ReferenceGate {
    static List<NormalForm> comparisonForms(Canonical.Prepared fast) throws Exception {
        Field delegate=Canonical.Prepared.class.getDeclaredField("delegate");
        delegate.setAccessible(true);
        Field forms=CanonicalDistance.Prepared.class.getDeclaredField("normalForms");
        forms.setAccessible(true);
        List<?> values=(List<?>)forms.get(delegate.get(fast));
        return values.stream().map(NormalForm.class::cast).toList();
    }

    record View(int phases,int width,boolean dependency) {
        static View from(List<NormalForm> list) {
            if (list.size()!=1) return new View(list.size(),-1,false);
            var vars=list.get(0).getMatrixQuantiVars();
            boolean dep=vars.stream().flatMap(q->q.getDeclarationFrames().stream())
                    .anyMatch(frame->!frame.dependencies().isEmpty());
            return new View(1,vars.size(),dep);
        }
        boolean candidate() {return phases==1 && width>6 && dependency;}
        String fields(){return phases+"\t"+width+"\t"+(dependency?1:0);}
    }

    record Views(View original, View comparison, View certified) {
        static Views from(ScalarRanking.Prepared item) throws Exception {
            var original=item.fast().normalizedForms();
            var projected=item.certified().repairView();
            var cert=View.from(projected.originalPhaseSources(original));
            if (projected.phases().size()!=cert.phases() || cert.phases()==1
                    && projected.phases().get(0).quantifiers().size()!=cert.width())
                throw new IOException("Mismatch between retained declaration count and projected count");
            return new Views(View.from(original),View.from(comparisonForms(item.fast())),cert);
        }
        boolean fastCandidate() {
            return original.phases()==1 && comparison.phases()==1 && (original.candidate() || comparison.candidate());
        }
        boolean candidate(){return fastCandidate() || certified.candidate();}
    }

    static ScalarRanking.Prepared load(Path dataset,String path,String predicate,String sha) throws Exception {
        return ScalarRanking.load(dataset,new ScalarRanking.Key(path,predicate,sha));
    }

    static void control(Path file,PrintWriter writer,String current) throws Exception {
        var dataset=file.getParent().toRealPath();
        String src=file.getFileName().toString(),hash=ScalarRanking.digest(file);
        for (String label:List.of("wide","small","range","multi")) {
            var lp=load(dataset,src,label+"Left",hash);var rp=load(dataset,src,label+"Right",hash);
            for (boolean reversed:List.of(false,true)) {
                var a=reversed?rp:lp;var b=reversed?lp:rp;
                var lhs=a.fast().normalizedForms();var rhs=b.fast().normalizedForms();boolean flat=lhs.size()==1 && rhs.size()==1;
                var view=Views.from(b);
                boolean admitted=flat && SourceDependencyScope.admits(lhs.get(0),rhs.get(0));
                boolean changed=flat && SourceDependencyScope.admitsChangedRanges(lhs.get(0),rhs.get(0));
                int fast=Canonical.distance(a.fast(),b.fast());int cert=CanonicalAlloyPipeline.distance(a.certified(),b.certified());
                writer.println(String.join("\t",label,reversed?"reverse":"forward",current,view.original.fields(),
                        view.comparison.fields(),view.certified.fields(),""+view.candidate(),""+admitted,""+changed,""+fast,""+cert));
                writer.flush();
            }
        }
    }

    public static void main(String[] args) throws Exception {
        Path actual=Path.of(Canonical.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        if (!ScalarRanking.digest(actual).equals(args[0]) || !actual.equals(Path.of(CanonicalAlloyPipeline.class.getProtectionDomain().getCodeSource().getLocation().toURI())))
            throw new IOException("Wrong production JAR");
        String fast=(String)CanonicalDistance.class.getField("VERSION").get(null);
        String certified=(String)QuotientRepairDistance.class.getField("VERSION").get(null);
        if (!args[1].equals(fast) || !args[2].equals(certified)) throw new IOException("Wrong production versions");
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        Path out=Path.of(args[5]);
        try (var writer=new PrintWriter(Files.newBufferedWriter(out))) {
            if (args[3].equals("control")) {control(Path.of(args[4]),writer,fast);return;}
            if (!args[3].equals("census")) throw new IOException("mode");
            Path dataset=Path.of(args[4]).toRealPath(); Path catalog=Path.of(args[6]);
            writer.println("referenceId\tpath\tpredicate\tsha256\toriginalPhases\toriginalWidth\toriginalDependency\tcomparisonPhases\tcomparisonWidth\tcomparisonDependency\tcertifiedPhases\tcertifiedWidth\tcertifiedDependency\tfastCandidate\tcertifiedCandidate");
            try (var reader=Files.newBufferedReader(catalog)) {
                String header=reader.readLine();
                if (!header.equals("referenceId\tquestionSet\tinvariantId\tname\tkind\tsource\tpredicate\tsourceSha256")) throw new IOException("reference columns");
                int rows=0;
                for (String line;(line=reader.readLine())!=null;) {
                    String[] cols=line.split("\t",-1);
                    var view=Views.from(load(dataset,cols[5],cols[6],cols[7]));
                    writer.println(String.join("\t",cols[0],cols[5],cols[6],cols[7],view.original.fields(),view.comparison.fields(),
                            view.certified.fields(),""+view.fastCandidate(),""+view.certified.candidate()));
                    if (++rows%50==0) writer.flush();
                    if (rows%500==0) System.err.println(java.time.Instant.now()+" references "+rows);
                }
                if (rows!=4496) throw new IOException("reference population "+rows);
                System.err.println(java.time.Instant.now()+" references "+rows);
            }
            if (writer.checkError()) throw new IOException("Output failure");
        }
    }
}
