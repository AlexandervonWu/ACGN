import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.zip.ZipFile;
import jdk.internal.org.objectweb.asm.*;
/** Report symbolic instruction targets before any reachability inference. */
public final class Symbols {
    static final Set<String> seen=new HashSet<>();
    static PrintWriter out=new PrintWriter(new BufferedWriter(new OutputStreamWriter(System.out)));
    static void scan(byte[] b) {
        var c=new ClassReader(b);String own=c.getClassName();
        if(!seen.add(own))return;
        c.accept(new ClassVisitor(Opcodes.ASM8) {
            public void visit(int v,int a,String n,String sig,String parent,String[] intfs) {
                out.println("C\t"+n+"\t"+parent+"\t"+String.join(",",intfs));
            }
            @Override public void visitPermittedSubclassExperimental(String subclass) {}
            @Override public MethodVisitor visitMethod(int access,String n,String desc,String sig,String[] ex) {
                String m=own+" "+n+desc;
                out.println("M\t"+m+"\t"+access);
                return new MethodVisitor(Opcodes.ASM8) {
                    void emit(String op,String to){out.println("E\t"+m+"\t"+op+"\t"+to);}
                    void handle(Handle h){emit("H"+h.getTag(),h.getOwner()+" "+h.getName()+h.getDesc());}
                    public void visitMethodInsn(int op,String o,String n,String d,boolean i){emit(""+op,o+" "+n+d);}
                    public void visitInvokeDynamicInsn(String n,String d,Handle boot,Object... a){handle(boot);for(Object v:a)if(v instanceof Handle h)handle(h);}
                    public void visitFieldInsn(int op,String o,String n,String d){if(op==Opcodes.GETSTATIC || op==Opcodes.PUTSTATIC)emit("INIT",o);}
                    public void visitTypeInsn(int op,String t){if(op==Opcodes.NEW)emit("INIT",t);}
                    public void visitLdcInsn(Object v){if(v instanceof String s && (s.contains("NestedSet") || s.contains("FOL2BoolTranslator")))emit("NAME",s);}
                };
            }
        },ClassReader.SKIP_DEBUG|ClassReader.SKIP_FRAMES);
    }
    public static void main(String[] args)throws Exception {
        for(String arg:args) {
            Path path=Path.of(arg);
            if(Files.isDirectory(path)){try(var files=Files.walk(path)){for(var p:files.filter(i->i.toString().endsWith(".class")).sorted().toList())scan(Files.readAllBytes(p));}}
            else try(var z=new ZipFile(path.toFile())){for(var e:z.stream().filter(t->t.getName().endsWith(".class") && !t.getName().startsWith("META-INF/versions/") && !t.getName().equals("module-info.class")).sorted(Comparator.comparing(x->x.getName())).toList())try(var in=z.getInputStream(e)){scan(in.readAllBytes());}}
        }out.flush();
    }
}
