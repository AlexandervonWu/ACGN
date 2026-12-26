import com.sun.source.tree.*;
import com.sun.source.util.*;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import java.util.stream.Collectors;
import javax.lang.model.element.*;
import javax.tools.*;

/** Closed structural/resolved-symbol grammar, not a Java-to-Lean compiler.
 * Like v2.13 ChainSequenceExtractor, no learn/accept-current-source mode exists.
 */
public final class CallAuthorityTransitionsExtractor {
    private static final String A = "is.fivefivefive.ACGN.alloy.";
    private static final String D = "is.fivefivefive.ACGN.visitor.CompiledImports";
    private static final String M = "parser.ast.nodes.ModelUnit";
    private static final String R = "parser.ast.nodes.ResolvedCallOrigins";
    private static final String V = "is.fivefivefive.ACGN.visitor.MASGVisitor";
    private static final String I = "is.fivefivefive.CanDis.ir.IRAgent";
    private static final String C = "is.fivefivefive.CanDis.core.";
    private static final String T = "is.fivefivefive.CanDis.theory.";
    private record Target(String id, String owner, String member, int arity, String firstType, String model) { }
    private static Target t(String id, String owner, String member, int arity, String model) {
        return new Target(id, owner, member, arity, "", model);
    }
    private static final List<Target> TARGETS = List.of(
        new Target("visitor-reset", V, "visit", 2, "parser.ast.nodes.ModelUnit", "resolve"),
        t("parser-declarations", M, "declarations", -1, "resolve"),
        t("parser-adapter", M, "<init>", 3, "resolve"),
        t("parser-owner", M, "wasParsedFrom", 1, "resolve"),
        t("parser-declaration", M, "resolvedDeclaration", 1, "resolve"),
        t("origin-calls", R, "originals", -1, "resolve"),
        t("origin-arguments", R, "arguments", -1, "resolve"),
        t("origin-capture", R, "addToMap", 2, "resolve"),
        t("origin-seal", R, "seal", 1, "resolve"),
        t("origin-lookup", R, "original", 1, "resolve"),
        t("origin-match", R, "matchesOccurrence", 2, "resolve"),
        t("declaration-table", V, "declarations", -1, "resolve"),
        t("declaration-refine", "is.fivefivefive.ACGN.visitor.CallableSignatures", "refinements", 1, "resolve"),
        t("declaration-visit", V, "visitPredOrFun", 2, "resolve"),
        new Target("declaration-forest", V, "getForestId", 1, "edu.mit.csail.sdg.ast.Func", "resolve"),
        t("declaration-key", V + ".CallableDescriptor", "key", 0, "resolve"),
        t("normalized-root", I, "<init>", 3, "resolve"),
        t("import-checked", V, "requireResolvedImport", 4, "resolve"),
        t("import-owner-cache", D, "catalogs", -1, "resolve"),
        t("import-catalog", D + ".Catalog", "of", 1, "resolve"),
        t("import-edge", D, "edge", 2, "resolve"),
        t("import-component", D, "append", 2, "resolve"),
        t("import-path", D, "resolve", 6, "resolve"),
        t("import-prefix", V + ".ImportedModuleDescriptor", "identityPrefix", 0, "resolve"),
        t("import-identity", V + ".ImportedCall", "identity", 0, "resolve"),
        t("ledger-contains", A + "AlloyLibraryCallableLedger", "contains", 4, "resolve"),
        t("declaration-index", V, "indexCallableDeclarations", 1, "resolve"),
        t("declaration-register", V, "registerCallable", 2, "resolve"),
        t("declaration-alias", V, "putCallableAlias", 2, "resolve"),
        t("declaration-arity", V, "declaredArity", 1, "declaredArity"),
        t("declaration-find", V, "findDeclaredCallable", 3, "resolve"),
        t("declaration-resolve", V, "resolveCallable", 3, "resolve"),
        t("declaration-descriptor", V + ".CallableDescriptor", "<init>", 5, "resolve"),
        t("import-resolve", V, "importedCallable", 1, "resolve"),
        t("import-alias", V, "registerImportedAlias", 2, "resolve"),
        t("ledger-state", A + "AlloyLibraryCallableLedger", "SIGNATURES", -1, "resolve"),
        t("ledger-table", A + "AlloyLibraryCallableLedger", "signatures", 0, "resolve"),
        t("ledger-require", A + "AlloyLibraryCallableLedger", "require", 4, "resolve"),
        t("ledger-key", A + "AlloyLibraryCallableLedger", "key", 4, "resolve"),
        t("ledger-put", A + "AlloyLibraryCallableLedger", "put", 5, "resolve"),
        t("ledger-expression", A + "AlloyLibraryCallableLedger", "expression", 4, "resolve"),
        t("ledger-formula", A + "AlloyLibraryCallableLedger", "formula", 4, "resolve"),
        t("signature-init", A + "AlloyLibraryCallableLedger.Signature", "<init>", 2, "resolve"),
        t("signature-arity", A + "AlloyLibraryCallableLedger.Signature", "arity", 0, "resolve"),
        t("signature-kind", A + "AlloyLibraryCallableLedger.Signature", "kind", 0, "resolve"),
        t("call-init", A + "CallSymbol", "<init>", 6, "resolve"),
        t("call-arity", A + "CallSymbol", "getDeclaredArity", 0, "resolve"),
        t("call-authority", A + "CallSymbol", "getArityAuthority", 0, "resolve"),
        t("call-occurrence", A + "CallSymbol", "getOccurrenceId", 0, "consume"),
        t("visitor-call", V, "visitCall", 4, "lower"),
        t("visitor-capture", V + ".CallVisitCapture", "<init>", 3, "consume"),
        t("visitor-time", V, "updateTimeOfVisit", 2, "consume"),
        t("counter-step", I, "nextTov", 2, "advance"),
        t("visit-select", I, "downlinksFor", 3, "consume"),
        t("visit-validate", I, "validateCallDownlinks", 3, "consume"),
        t("ir-build", I, "buildEGraph", 7, "lower"),
        t("ir-metadata", I, "attachSourceMetadata", 3, "resolve"),
        t("metadata-require", C + "CallMetadata", "require", 1, "resolve"),
        t("call-policy", C + "AlloyOperatorPolicy", "forShape", 4, "lower"),
        t("policy-nonflat", C + "AlloyOperatorPolicy", "nonflat", 2, "lower"),
        t("ir-policy", C + "EGraphNode", "operatorPolicy", 0, "lower"),
        t("ir-append", C + "EGraphNode", "appendChild", 2, "lowerArgs"),
        t("ir-sort-key", C + "EGraphNode", "appendSortKey", 2, "lowerArgs"),
        t("ir-semantic-head", C + "EGraphNode", "appendSemanticHead", 2, "lower"),
        t("adapter-operands", T + "TheoryAlloyAdapter.Builder", "buildOperand", 5, "lowerArgs"),
        t("adapter-node", T + "TheoryAlloyAdapter.Builder", "constructNode", 3, "lower"),
        t("adapter-head", T + "TheoryAlloyAdapter", "semanticHead", 1, "lower"),
        t("certificate-binding", T + "CallOccurrenceCertificate", "requireExactBinding", 0, "checkRepresentation")
    );
    private static final Map<String, String> HASHES = Map.ofEntries(
        Map.entry("visitor-reset", "049dbc55e4af18a087e4a3de112b7c710dfb7e1ca7f494b0800391b461eff1e3 a233ad63433e292ea063dfed8dc8e07a82422b143853dac47acb92d58008f376"),
        Map.entry("parser-declarations", "2dca2971c18e3150653c5c2197dcb53107d0fcbb692bdefb04c2581a5e85b33c cd56e984205ab2a59394a351ef87775439a7f9410edab7b79f124d2b308946a2"),
        Map.entry("parser-adapter", "f64ff633cbff6a01e36d53a6a4c43923d374eb2040b94ff9fb3c09b2cbe9dc18 502fd09bb64bf5184705b26c92669266db801208fc7807265d510868f81ddd08"),
        Map.entry("parser-owner", "12e3d0d92ef385da65f7172c8cdcdb336a4d0e1145b30dd6393bd8687bd3f3a5 4b964eec48d1e05bde2df627e1b3386890ea16cdd862382d0459c20134e4f8e1"),
        Map.entry("parser-declaration", "a459058b852e9e186b0da4b7bdccf885c13d494c7aa7fd6486604de536a88245 0a9ae79d3387a4728830d68f05a95c01f2895d5ed9354ffce528ee83105ccd4f"),
        Map.entry("origin-calls", "ca59a3e324acf2319155ad9beb8e84b4a25b4ac3d6ff4642dac1f3fb973e2283 75b2af7ec1272dee50220215914c542415d5903b44832615f49f319b77480932"),
        Map.entry("origin-arguments", "5f5ee11053c533c96df1d9a56abe6eae643322ad886a45e6b142b82fba044bde 802168b8c5e0abaf10f057f6a79d3bc82c59a7085d6fd7b687e35e20e9409df6"),
        Map.entry("origin-capture", "310356e6b37cb67d155b3b0f085430ebe2986e2df353035a6fcdeb629cb9aff8 6d945c1b63af0822ca33cdc430f1e472284ef80b31073433367267d26ef6eff4"),
        Map.entry("origin-seal", "cc24db2acc7813975130b6d85adb16f89b4278ed870caec4ed3b4a050900e3b2 c7638e5d31cf6ac9f87989e06ca582b872f74203231f79fa87ac6a906bcc9c99"),
        Map.entry("origin-lookup", "cb0136976dc602561d60f619602aafcda235c057a7187ed9ec319907c7eb3fcf 97a5251d13937e0d703adbe5a41bfcae7bdca6eac9835b87e3c3c6bbf4c07d29"),
        Map.entry("origin-match", "f19f8d0ff30c3df4778f8c9e0c306eb688b97eefdee57fe0674b5c58da6a4d8a fc687ee4a64706b00681fb62f9775aaf6780399db175bc179ae1db192ba08e0e"),
        Map.entry("declaration-table", "d4c37bc9703acd758e5b43f9d31432e3924cd3df97c3a49929daaec441c3b904 895b9cf02962772ee6a51998892da3e45316a98684c39d19bff18d2f967988ca"),
        Map.entry("declaration-refine", "759bb8c91e0012f30b1073e20652c073589ebfa5d5af5bb308424abb3b63f477 40bb3e6bfcf21c8b0fb458bcea184b7c367cab419d6493c6b8f84ed9f0bfe4df"),
        Map.entry("declaration-visit", "30e9b843b589481535adb963c3e3f0cabdb273c496fb704967e93c67a6871a59 ec4132559ff4312e7920bd304616b08a7ccfcb5db014966ec1a490340c20202f"),
        Map.entry("declaration-forest", "df2fd9b5c2733e15d8a55c0512a20ef18ca66cfce8df60834e8fe1d3b7da756c d78d861c736d21e236ec8f8de9d523775e68c3d0e8baca63db075af961df2166"),
        Map.entry("declaration-key", "fffbea0d513b1dc33c8f9e17532279835bbd745c6c40332dca28a1e65d2ffc1c 445293193e66638ced3321361872df41aa196d1e4c0c0c4a829a396d674d86e5"),
        Map.entry("normalized-root", "888bf00609fac3688d97126b263040c72f58a987ea335e145967bdde77e1264b 8c676e20ea2b4f375e08fe48ffd1475acbc805b1475c22c8b4cc1ca602ba4135"),
        Map.entry("import-checked", "d7d47de2554c84c15426bf0e5294c9019c46caa037dcef86b27aec6076d5b411 a225ca1b037cf4a05378868210f2dc04788cf689667f0ceadcb53dc7e6aa98aa"),
        Map.entry("import-owner-cache", "ca8faece49fe4982e8b90916b3f7e9e3736b57b9fdde59630595641ab955d655 255cce05501d91c3e4abec22c20ed0a72acbb838304491ba22e4508a32e04036"),
        Map.entry("import-catalog", "e6d1b162c689baa3a99bf95cde6d23d818c3f8c302c81481307ebaf9becba4e4 f1d2d9207660e0a0869c8dbf74ed809a8173a8adaec17c8f8de92c52a43ef58e"),
        Map.entry("import-edge", "cb8f7a4c824e8430faeb47b4e6bf269e12b2c1f9fca375b0f331b7552bcc737c 5c67e82cf9ed0f713366c24e476354148a90e243c3fbfb6b532c46f4a62e3229"),
        Map.entry("import-component", "a6672b4499a474785d4632424706946c45ee486cf25c992255136ddc4c71576f 5284f26bd33e91012dc5927dd9204409749051aada3e689eb8dce3db2ffecff5"),
        Map.entry("import-path", "fda1439a2cf69c506ed7ca5f26b74423787317b45c858770bc047ae83beeaf0e c2710d5bed261eee99c61733d0fab6b113fd7e3472f826f76e37952ec6110389"),
        Map.entry("import-prefix", "19f98b8b038d4682d4e62c00235d27b0619dda6f5321acaf719c45b98761d6a5 64e6e0b4a74b3ba07dde28e7fbc4e6e2c063f8357180188e7d8cacce8b9a3acd"),
        Map.entry("import-identity", "8fb04d823ec776899f0df94217e987812711e9838e5908a6db3cc171fbb76234 389ed28b6657fdc787da5b2e32315013ea00ee06669f485258c54fe62ee52b01"),
        Map.entry("ledger-contains", "9010ff9517e69f0761352e6521705e93fd4cecac7e6f3a3051bfa8cd1eb954da 4b2d822c3d3df3a8dcdc052c9891e9788514c347dcc768b120361ebf7dcb74e0"),
        Map.entry("declaration-index", "9d0156c758c2fd232398e516db9a8b5dc1e4590b6f6af22ba97dfe5f0eb7245c e12aebbf0f646ef33f6fcf4e9e13e69bd25fc2d3789f58d93666ba1ff6f4a786"),
        Map.entry("declaration-register", "a646df670f161a305408097dbfda8f548cacef6532b5bfa4f1ce0a095d7be835 0a62ee93b8f53ab864c794b5f3bb3271bb2a0c6080fd450f17d11da7b16f62f5"),
        Map.entry("declaration-alias", "2c6b814cc8c7f7e04dacf570d676328a9a13296b523a92c66a658d2f14fbcf20 33eac915ae27d304d81ff79d94a8a3f068be931f18cf4ccba49f4d1874650546"),
        Map.entry("declaration-arity", "cd052b0803af2564fc0d29aa6fed793c1756fbadb62449709b4ce62b6afd9752 3331299a9ac07de21b3e0342ec8833545d0232265c8e4c2f9a80324f2000eece"),
        Map.entry("declaration-find", "187102482436b85f9d4baa8189d1e331a15765ec14e4f6ceae52dfa436df71ec ce306c8158356cfa573fae8f00d5535fe6fc1662b84752919fb1fe22d45de03d"),
        Map.entry("declaration-resolve", "10d4b229423c6fd70ca18d1b97059c3c40eb19990042b7aaf9f9fd002ecab0d1 515e18ff5d0a2dd350f4cd909a7a450c55d378542ff3efc5c3d9a55f694dd2c6"),
        Map.entry("declaration-descriptor", "14e084adcdc05c2cb0327ebe626487cb5ae7bcb1a37e0529650cbe3e2f59ac43 19704f05cad6deb2185f92fa5cdd384329546c6fb19106a3e3b825f6bfa91865"),
        Map.entry("import-resolve", "94c793289172eff80fdef5b5e44b315ad77c23303e551416cca3b6f624bfaf5b 87bbadc3ee6c97725bc64f8d2e42075ffce95b7235ec91e6155ba5c7754d7716"),
        Map.entry("import-alias", "ab34dcd38724704434a44c91fb77dbdefaa903ea02eb84bcbb82d7512fe5c6af 3e224eae477c2bf18581842ee72c7eb9fb71d3e0a568e76242a4dd1a7ec43665"),
        Map.entry("ledger-state", "02f72e1a1375f8b40a32e5956e52a5deb042b63e863d37149a0ced5eb392b1b2 406d84bbb778dbabc490316e14e9de65c71f7b4e547623119443e7a75006db56"),
        Map.entry("ledger-table", "0cdb2e012692c77d55b05c320990cb7a90c438e32c037f2968dab670ca5fa45c 2248fc6421ef7be0c3dbfc85a6b90cebe0326796b4d1d3cdd36a473f0d01078f"),
        Map.entry("ledger-require", "41f3f492fad4e97e26fab42b28be6f17e21681ef7e1943692155c3501aff3ce6 cc1d4a95ceee19a8206163cee89ca904d5e6bb7d50edc44a55de7ae1905eee83"),
        Map.entry("ledger-key", "b46b033ca735f113e8ce2f86b199c8700d456bab9519802977bfd21898b11b6f 7cf352d2b6ba49fe72d5dfdf78f0097c2885ffc3e9a1a875c0fc2df949e650cf"),
        Map.entry("ledger-put", "eb33bd79bf64dbe383b3957b52640f1356a788a549a51edaf308505e564b02cd 0a25bcde0e5fec9bab6789805792c3fee306c1b46f14761bef8750163524e453"),
        Map.entry("ledger-expression", "15e02fe527327eb4f151ae2338b6ed316363051c3287a8d9509eb04576068ab5 7686c7887c130504c227023d88ea59ddf8b24b5eaad38e939536ca3f13f9440f"),
        Map.entry("ledger-formula", "83cf28e668266dc4051a6cc36d4fb15878d636aab584f8b5f4b77aee0a56501d 1984689fe579b8a45a511aa86607fabdbbb1a4930febdf86b05047a4da77e62c"),
        Map.entry("signature-init", "f92a5f16aef4908457d8d38f173a15e60010379fa6716a618d46b0f85c0b94a4 1a859397e5d678ee90ddfc40c9723af449b273b304ca4af77453220f6aafa30c"),
        Map.entry("signature-arity", "216753480b5878f5179d3d4747980828af15e05b845bb7852ff41065dd3d8639 a6e1ccf1ba6034281718f0fa92d0b7c35d0b80dcfcf32aa29aeb749ba44f0528"),
        Map.entry("signature-kind", "8d47123c1b2fada11e3c1ba243ff1a8105455fa1b794dfbb0df80b45b9e616b0 e66541832c00204b0778ec3e0267451b6acb0446e094883e3e34526f8752b4a6"),
        Map.entry("call-init", "d2f1c1f184cde4d8ba813e08973958cca9b84df8adaccf81a88c0401e87a07a8 3ab762e6702fe3435e65465094ae6f6fc56346df8e0244bc8f9cb110fafa89da"),
        Map.entry("call-arity", "98749e545b911638540cd3b407b3b4b7d666f5df126cc8c42bbe6d8ec1e9320b 72b0e4717c7c3998d7f675e38c1bf019041089ad85218a42377e7cf339bac79c"),
        Map.entry("call-authority", "00638cd2844378ebc68f60b6951bd93bea8b5d5131f9e0f5cee4e7f058a27452 3c5193e40de49d3df9e79133c1b2199ff643b62a1925b1ef1d949a5e27a9ccc3"),
        Map.entry("call-occurrence", "8051debd4c00af859bb3859cae336cd2d21aaed4b9c9fb8e4d79e586b52c525f 14f7a4ec7fd3b9fdd0bccb4839ed0f840f0952edba3306acd0a268e0587912a4"),
        Map.entry("visitor-call", "98f9074229a9f7ae2b8f5739e5d66e8e92d053037847885ad3397bb93d6cedff f951312b7ab987ac99e7cb3725c924b893efc304a74928c7ff116a2b7979f419"),
        Map.entry("visitor-capture", "c74ace5d90a939855bab500f6a37275a3b2edeced7993b942174e1a804749926 282cf5ac3e9c0b14db21d75e32943441ef9be42ad8dab60c87c0dfef5721e1a7"),
        Map.entry("visitor-time", "900df7caf5565593a73f3bb20efe1cdbcfdae4d23d20a83b8041c6d397d3d3bb 471597317b0132b2bc8c9adcc6107c34676ae74770aa0d5ccfb1935bba1f6b1d"),
        Map.entry("counter-step", "12aa5e443728d10bb0a6943e331848d47e2f162bbb42c3a0be1050c7bb9b44f5 3bc21ce8b86aaa8b387bbcf4faff31bf9a2a5f96fc4974d2917ab8b6dc0c1b6f"),
        Map.entry("visit-select", "2ef01c475fafe71a8ef3147e060a39994fb7be4c6fcd5eb7bbd820c6fc1fb749 abb9cbe0df10caeee4054872582cbdb7192462e84e16e9d291f86a9274afda03"),
        Map.entry("visit-validate", "e31285d22293db48dc79371b9a1356921f396fc45d8bdc675331daacdce52c1b f3f9239e2a1cde4517a8b6c7cc752c4cfa4f957441faabcef9241b3df811abde"),
        Map.entry("ir-build", "02e32d6cc7853fdfb14703c466ae76202a310756c3fbde5fd52b8fbf40a20543 941894311536e635e3cccf20692fa6866f363035ee9ba407a09764ad0c264c3b"),
        Map.entry("ir-metadata", "e064c2221b0c5453c1867efd7325a634a5bc3b3732d8f9caa41c8e7a5657a29d cea7dd31cf2afa7074d9a983f20996a6958f5d837b3140dee40318467533e63c"),
        Map.entry("metadata-require", "69401097cfad53a7ec8c5b70ca96194e670b61fcb6202223ecf8f93451c538ec d446b5a1a33b8b09c53c5cb9c736eba858e4984fff54a55a0ce245a63ffbaef3"),
        Map.entry("call-policy", "6c40534b36a68b02d76f2bfb4fe81a34da3476f8bbe5c5a180c2f18e8cd1b908 fe86e671b326be1e6bdac868a85a4bfedc5ac8c3a891081426b7ae4c699b9326"),
        Map.entry("policy-nonflat", "bf8585a75accaa2103553160a214a177bf978ae5e561514d830b47bcfa930908 298778f57cdb1570636cc6b70aebff3111f0c540743e7dc0cb7087913aa20e03"),
        Map.entry("ir-policy", "6aeb9f71ca0c8dcf971817d7bfdc962697607b4f0dd31fbf9bccfd757b51333c 18f806312715ae3915697a3c8df612dce436c58b8021daf156f076ddd6450076"),
        Map.entry("ir-append", "43962bcefd2a59b51a27b437c8a4f700f7c9b7edba7e49b5d61888052f518405 a808a670f2f3dfed8b083b2f3061acb9bf7a4f6be4a57cdefb79b598ff98de4a"),
        Map.entry("ir-sort-key", "2c3e8cf84f2c659112c951642a3f4d39a207e30c2f53c2bf4a2c63536ac3ebca eb1d69a7414586430ee8f687002b9fcb599ef76c1d807dda08930884c31289aa"),
        Map.entry("ir-semantic-head", "7722aba5ffd35631ef67b057f90e05fc3ba65eb436d660110bf48126de099ab2 aff92b0f97fa6e3a341443fa948562a93ce60ce3ec6ebb50e43d2bd0fe9cd2f8"),
        Map.entry("adapter-operands", "f2e9c94fa3e02cbccdc355acb7ad3d67d6b7d31207ba84af042d8794756e8729 8aa061ec1c72f9986ae64b9e8b88577e09905dafc60edfb332d4ddd0723bda43"),
        Map.entry("adapter-node", "5f695bebc5f200fc17a889b47ce5b0aad05cbc80753e6f2e9c8004922b42ee58 1c1f9354ef01980ea0c097063310fc5084143f2a981e45967b1b6054b6e99396"),
        Map.entry("adapter-head", "21694899b06e2b1c236a5675edd0468b3b209497ef8129124aa3f29234bd8372 1b7e8b8231ae3661093cf163a7bca9f7e8856f5ee9d83de7633a8ab53af2a2b6"),
        Map.entry("certificate-binding", "296e271c33884c7268fa43bed75a4666e42bbde703c74cedf8534a2e8b0545ec 942f842d37e2ff848fe42f7d9efd734de65edbe7c3402cde020ed03d186316aa")
    );

    private static void require(boolean ok, String message) {
        if (!ok) throw new IllegalArgumentException(message);
    }
    private static String digest(List<String> tokens) throws Exception {
        MessageDigest hash = MessageDigest.getInstance("SHA-256");
        for (String token : tokens) {
            byte[] bytes = token.getBytes(StandardCharsets.UTF_8);
            hash.update((bytes.length + ":").getBytes(StandardCharsets.US_ASCII));
            hash.update(bytes);
        }
        return HexFormat.of().formatHex(hash.digest());
    }
    private static List<String> shape(Tree tree) {
        List<String> result = new ArrayList<>(JoinGuardExtractor.shape(tree));
        new TreeScanner<Void, Void>() {
            @Override public Void visitLiteral(LiteralTree literal, Void unused) {
                if (literal.getValue() instanceof String value) result.add("string:" + value);
                return super.visitLiteral(literal, unused);
            }
        }.scan(tree, null);
        return result;
    }
    private static String modifiers(Element element) {
        return element == null ? "" : element.getModifiers().stream().map(Object::toString).sorted().collect(Collectors.joining(","));
    }
    private static List<String> bindings(CompilationUnitTree unit, Tree root, Trees trees) {
        List<String> result = new ArrayList<>();
        new TreeScanner<Void, Void>() {
            private void bind(Tree tree) {
                Element e = trees.getElement(TreePath.getPath(unit, tree));
                require(e != null, "Unresolved symbol: " + tree);
                Element owner = e.getEnclosingElement();
                result.add(tree.getKind() + ":" + e.getKind() + ":" + owner + ":" + e + ":" + e.asType()
                        + ":" + modifiers(e) + ":owner=" + modifiers(owner));
            }
            @Override public Void visitMethod(MethodTree tree, Void unused) {
                bind(tree); return super.visitMethod(tree, unused);
            }
            @Override public Void visitVariable(VariableTree tree, Void unused) {
                bind(tree); return super.visitVariable(tree, unused);
            }
            @Override public Void visitIdentifier(IdentifierTree tree, Void unused) {
                bind(tree); return super.visitIdentifier(tree, unused);
            }
            @Override public Void visitMemberSelect(MemberSelectTree tree, Void unused) {
                bind(tree); return super.visitMemberSelect(tree, unused);
            }
            @Override public Void visitMethodInvocation(MethodInvocationTree tree, Void unused) {
                bind(tree); return super.visitMethodInvocation(tree, unused);
            }
            @Override public Void visitNewClass(NewClassTree tree, Void unused) {
                bind(tree); return super.visitNewClass(tree, unused);
            }
            @Override public Void visitMemberReference(MemberReferenceTree tree, Void unused) {
                bind(tree); return super.visitMemberReference(tree, unused);
            }
        }.scan(root, null);
        return result;
    }
    public static void main(String[] args) throws Exception {
        require(args.length == 2, "Usage: CallAuthorityTransitionsExtractor snapshotRoot outputTSV");
        Path root = Path.of(args[0]).toAbsolutePath().normalize(), output = Path.of(args[1]);
        Files.deleteIfExists(output);
        require(Runtime.version().feature() == 17, "Resolved grammar pinned to JDK 17");
        JavaCompiler compiler = ToolProvider.getSystemJavaCompiler();
        require(compiler != null, "Full JDK required");
        List<Path> sources, jars;
        try (var files = Files.walk(root.resolve("src"))) {
            sources = files.filter(p -> p.toString().endsWith(".java")).sorted().toList();
        }
        try (var files = Files.list(root.resolve("lib"))) {
            jars = files.filter(p -> p.toString().endsWith(".jar")).sorted().toList();
        }
        DiagnosticCollector<JavaFileObject> diagnostics = new DiagnosticCollector<>();
        try (var fm = compiler.getStandardFileManager(diagnostics, Locale.ROOT, StandardCharsets.UTF_8)) {
            JavacTask task = (JavacTask) compiler.getTask(null, fm, diagnostics, List.of("--release", "17",
                    "-proc:none", "-implicit:none", "-encoding", "UTF-8", "-sourcepath", root.resolve("src").toString(),
                    "-classpath", jars.stream().map(Path::toString).collect(Collectors.joining(File.pathSeparator))),
                    null, fm.getJavaFileObjectsFromPaths(sources));
            List<CompilationUnitTree> units = new ArrayList<>();
            task.parse().forEach(units::add);
            task.analyze();
            for (var d : diagnostics.getDiagnostics()) require(d.getKind() != Diagnostic.Kind.ERROR, "JAVAC_ERROR: " + d);
            Trees trees = Trees.instance(task);
            List<String> rows = new ArrayList<>(List.of("object\towner\tmethod\tarity\tshapeSha256\tbindingsSha256\tmodel"));
            List<String> failures = new ArrayList<>();
            for (Target target : TARGETS) {
                List<Map.Entry<CompilationUnitTree, Tree>> found = new ArrayList<>();
                TypeElement owner = task.getElements().getTypeElement(target.owner);
                require(owner != null, "Missing exact owner: " + target.owner);
                for (Element e : owner.getEnclosedElements()) {
                    if (!e.getSimpleName().contentEquals(target.member)) continue;
                    boolean matches = target.arity == -1 ? e.getKind() == ElementKind.FIELD
                            : e instanceof ExecutableElement method && method.getParameters().size() == target.arity
                            && (target.firstType.isEmpty() || method.getParameters().get(0).asType().toString().equals(target.firstType));
                    if (matches) {
                        TreePath path = trees.getPath(e);
                        require(path != null, "Object must be in snapshot source: " + target.id);
                        found.add(Map.entry(path.getCompilationUnit(), path.getLeaf()));
                    }
                }
                require(found.size() == 1, "Missing/ambiguous exact source object: " + target.id);
                var entry = found.get(0);
                String shape = digest(shape(entry.getValue()));
                String bindings = digest(bindings(entry.getKey(), entry.getValue(), trees));
                if (!(shape + " " + bindings).equals(HASHES.get(target.id))) failures.add(target.id + " observed " + shape + " " + bindings);
                rows.add(String.join("\t", target.id, target.owner, target.member, Integer.toString(target.arity),
                        shape, bindings, target.model));
            }
            require(failures.isEmpty(), "UNMODELED_SOURCE:\n" + String.join("\n", failures));
            require(TARGETS.size() == 68 && HASHES.size() == 68, "Incomplete source census");
            Files.writeString(output, String.join("\n", rows) + "\n", StandardCharsets.UTF_8);
            System.out.println("CallAuthorityTransitionsExtractor: objects=68");
        }
    }
}
