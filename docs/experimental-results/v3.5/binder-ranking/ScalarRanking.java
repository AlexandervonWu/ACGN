package is.fivefivefive.CanDis;

import edu.mit.csail.sdg.alloy4.A4Reporter;
import edu.mit.csail.sdg.parser.CompUtil;
import is.fivefivefive.ACGN.util.GlobalVariables;
import is.fivefivefive.ACGN.visitor.MASGVisitor;
import is.fivefivefive.CanDis.core.CanonicalDistance;
import is.fivefivefive.CanDis.metric.QuotientRepairDistance;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.*;
import java.util.zip.GZIPOutputStream;
import parser.ast.nodes.ModelUnit;
import parser.util.AlloyUtil;

/** Recalculate both scalar scores on the original modules listed in the signed ranking jobs. */
public final class ScalarRanking {
    record Key(String path, String predicate, String hash) {}
    record Prepared(Canonical.Prepared fast, CanonicalAlloyPipeline.Prepared certified, int width) {}
    record Reference(int id, Key key, Prepared endpoint) {}

    static String digest(Path p) throws Exception {
        var hash=MessageDigest.getInstance("SHA-256");
        try(var input=Files.newInputStream(p)) {
            byte[] buf=new byte[65536];
            for(int n; (n=input.read(buf))!=-1;) hash.update(buf,0,n);
        }
        return HexFormat.of().formatHex(hash.digest());
    }

    static Prepared load(Path dataset, Key key) throws Exception {
        Path file=dataset.resolve(key.path()).toRealPath();
        if(!file.startsWith(dataset) || !digest(file).equals(key.hash()))
            throw new IOException("Changed module " + key.path());
        var module=file.getParent().endsWith("correct")
                ? CompUtil.parseEverything_fromFile(A4Reporter.NOP,new HashMap<>(),file.toString())
                : AlloyUtil.compileAlloyModule(file.toString());
        var visitor=new MASGVisitor(new GlobalVariables(),module);
        visitor.visit(new ModelUnit(null,module),null);
        var id=visitor.getForestId(key.predicate());
        if(id==null || visitor.getForest().get(id)==null) throw new IOException("Unresolved selector "+key);
        var fast=Canonical.prepare(visitor.getForest().get(id));
        var certified=CanonicalAlloyPipeline.prepare(fast).compactForComparison();
        var forms=fast.normalizedForms();
        int width=forms.size()==1?forms.get(0).getMatrixQuantiVars().size():-1;
        return new Prepared(fast,certified,width);
    }

    public static void main(String[] args) throws Exception {
        Path dataset=Path.of(args[0]).toRealPath(), work=Path.of(args[1]).toRealPath();
        Path actual=Path.of(Canonical.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        Path cert=Path.of(CanonicalAlloyPipeline.class.getProtectionDomain().getCodeSource().getLocation().toURI());
        if(!actual.toRealPath().equals(cert.toRealPath()) || !digest(actual).equals(args[4]))throw new IOException("Wrong production JAR");
        // Use reflection to read each loaded JAR's actual version; constants compiled into the probe are uninformative.
        String fastVersion=(String)CanonicalDistance.class.getField("VERSION").get(null);
        String certVersion=(String)QuotientRepairDistance.class.getField("VERSION").get(null);
        System.err.println("RUN " + Instant.now()+" "+actual+" "+args[4]+" "+fastVersion+" "+certVersion);
        if(!args[5].equals(fastVersion) || !args[6].equals(certVersion))throw new IOException("Wrong engine versions");
        System.setOut(new PrintStream(OutputStream.nullOutputStream()));
        Map<Key,Integer> referenceIds=new HashMap<>();
        try(var catalog=Files.newBufferedReader(Path.of(args[2]))) {
            String header=catalog.readLine();
            if(!header.equals("referenceId\tquestionSet\tinvariantId\tname\tkind\tsource\tpredicate\tsourceSha256"))throw new IOException("Reference catalog");
            for(String line;(line=catalog.readLine())!=null;){
                String[] f=line.split("\t",-1);
                if(f.length!=8 || referenceIds.put(new Key(f[5],f[6],f[7]),Integer.parseInt(f[0]))!=null)throw new IOException("Duplicate reference");
            }
        }
        Map<Key,Reference> cache=new HashMap<>();
        String priorPool=null;
        long total=0;
        for(String spec:Files.readAllLines(Path.of(args[3]))) {
            String[] item=spec.split("\t",-1);
            String shard=item[0], pool=item[1]; Path input=Path.of(item[2]);
            if(!digest(input).equals(item[3]))throw new IOException("Changed comparison shard "+shard);
            if(!pool.equals(priorPool)){cache.clear();priorPool=pool;}
            Path temp=work.resolve(shard+".partial.gz"),out=work.resolve(shard+".tsv.gz");
            // A completed shard is joined and verified against the entire input again by verify.py.
            if(Files.exists(out)){total+=Integer.parseInt(item[4]);continue;}
            int rows=0;
            try(var reader=Files.newBufferedReader(input);var writer=new BufferedWriter(new OutputStreamWriter(
                    new GZIPOutputStream(Files.newOutputStream(temp),64*1024),StandardCharsets.UTF_8))) {
                Key last=null;Prepared student=null;
                for(String line;(line=reader.readLine())!=null;) {
                    String[] f=line.split("\t",-1);
                    if(!(f.length==8 || f.length==9) || !f[0].equals("paid"))throw new IOException("Bad job");
                    var left=new Key(f[1],f[2],f[3]);var right=new Key(f[4],f[5],f[6]);
                    if(!left.equals(last)){student=load(dataset,left);last=left;}
                    var ref=cache.get(right);
                    if(ref==null){
                        var id=referenceIds.get(right);
                        if(id==null)throw new IOException("Unknown reference "+right);
                        ref=new Reference(id,right,load(dataset,right));cache.put(right,ref);
                    }
                    int fast=Canonical.distance(student.fast(),ref.endpoint().fast());
                    int certified=CanonicalAlloyPipeline.distance(student.certified(),ref.endpoint().certified());
                    if(fast<0 || certified<0)throw new IOException("Negative score");
                    writer.write(rows+"\t"+left.path()+"\t"+left.predicate()+"\t"+ref.id()+"\t"+fast+"\t"+certified+
                            "\t"+student.width()+"\t"+ref.endpoint().width()+"\n");
                    rows++;
                }
            }
            if(rows!=Integer.parseInt(item[4]))throw new IOException("Row count "+shard);
            Files.move(temp,out,StandardCopyOption.ATOMIC_MOVE);
            total+=rows;
            System.err.println("COMPLETED "+Instant.now()+" "+shard+" "+rows+" cumulative="+total+" cachedReferences="+cache.size());
        }
    }
}
