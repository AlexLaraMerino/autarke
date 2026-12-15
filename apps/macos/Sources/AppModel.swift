import SwiftUI
import AppKit
import LocalAuthentication
#if SOVEREIGN
import CryptoKit
#endif

final class ClipboardGuard {
    private var work:DispatchWorkItem?
    private var count:Int?
    func copy(_ value:String,seconds:Int){work?.cancel();let board=NSPasteboard.general;board.clearContents();board.setString(value,forType:.string);board.setData(Data(),forType:NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"));count=board.changeCount;let job=DispatchWorkItem{[weak self] in self?.clearIfOwned()};work=job;DispatchQueue.main.asyncAfter(deadline:.now()+Double(seconds),execute:job)}
    func clearIfOwned(){work?.cancel();if let count=count,NSPasteboard.general.changeCount==count{NSPasteboard.general.clearContents()};count=nil;work=nil}
}

@MainActor final class AppModel:ObservableObject {
    @Published var preferences:Preferences
    @Published var vault:VaultState?
    @Published var busy=false
    @Published var selection:String?
    @Published var page="credentials"
    @Published var search=""
    @Published var seed=""
    @Published var generated=false
    @Published var confirmationWords=["","",""]
    @Published var allowEmpty=false
    @Published var message:(String,String)?
    @Published var editor:Credential?
    @Published var renewal:Credential?
    @Published var shownPassword=""
    @Published var session=UUID()
    private var keys:OperationalKeys?
    private var baseline:Data?
    private var generation=0
    private var token=Cancellation()
    private var authentication:LAContext?
    private var activity=Date()
    #if SOVEREIGN
    private var nextScheduleCheck:UInt64=0
    var recoveryFormActive=false
    #endif
    private var timer:Timer?
    private var monitors:[NSObjectProtocol]=[]
    private var eventMonitor:Any?
    let store:VaultStore
    let keychain=KeychainStore()
    let clipboard=ClipboardGuard()
    var unlocked:Bool {vault != nil && keys != nil}
    var hasVault:Bool {FileManager.default.fileExists(atPath:store.file.path)}
    func t(_ en:String,_ es:String)->String {preferences.language=="es" ? es:en}
    init(store:VaultStore=VaultStore()) {
        self.store=store;preferences=store.loadPreferences()
        timer=Timer.scheduledTimer(withTimeInterval:1,repeats:true){[weak self] _ in Task{@MainActor in guard let self=self else{return};if self.hasActiveSession && Date().timeIntervalSince(self.activity)>=Double(self.preferences.idleSeconds){self.lock()}
            #if SOVEREIGN
            self.runDueBackup()
            #endif
        }}
        eventMonitor=NSEvent.addLocalMonitorForEvents(matching:[.keyDown,.leftMouseDown,.rightMouseDown,.scrollWheel,.mouseMoved]){[weak self] event in Task{@MainActor in self?.activity=Date()};return event}
        for name in [NSWorkspace.willSleepNotification,NSWorkspace.sessionDidResignActiveNotification]{monitors.append(NSWorkspace.shared.notificationCenter.addObserver(forName:name,object:nil,queue:.main){[weak self] _ in Task{@MainActor in self?.lock()}})}
        monitors.append(DistributedNotificationCenter.default().addObserver(forName:NSNotification.Name("com.apple.screenIsLocked"),object:nil,queue:.main){[weak self] _ in Task{@MainActor in self?.lock()}})
    }
    private var hasActiveSession:Bool {
        #if SOVEREIGN
        return unlocked || busy || recoveryFormActive || !seed.isEmpty
        #else
        return unlocked
        #endif
    }
    #if SOVEREIGN
    func recoveryFormChanged(active:Bool) {
        recoveryFormActive=active
        if active {activity=Date()}
    }
    #endif
    func lock(){
        #if SOVEREIGN
        recoveryFormActive=false
        #endif
        generation+=1;token.cancel();token=Cancellation();authentication?.invalidate();authentication=nil;keys?.clear();keys=nil;vault=nil;baseline=nil;selection=nil;search="";seed="";generated=false;confirmationWords=["","",""];editor=nil;renewal=nil;shownPassword="";busy=false;session=UUID();clipboard.clearIfOwned();message=nil
    }
    func savePreferences(){preferences.validate();do{try store.savePreferences(preferences)}catch{failure(error)}}
    private func failure(_ error:Error){
        switch error {
        case AppFailure.signing:message=("A signed macOS provisioning profile is required for the approved Keychain. No weaker fallback is enabled.","Hace falta un perfil macOS firmado para el Keychain aprobado. No se habilita una alternativa más débil.")
        case AppFailure.keychain(let code):message=("System key access failed (\(code)). Cancellation, missing permissions or unavailable authentication leave the vault unchanged.","Falló el acceso a claves del sistema (\(code)). Cancelación, permisos ausentes o autenticación no disponible conservan la bóveda.")
        case AppFailure.cancelled:message=("Operation cancelled.","Operación cancelada.")
        case AppFailure.enrollmentNeedsResume:
            message=("Interrupted enrollment detected. Choose Resume interrupted enrollment and authorize the protected checks.",
                     "Se detectó un alta interrumpida. Elige Reanudar alta interrumpida y autoriza las comprobaciones protegidas.")
        case AppFailure.enrollmentUnbound:
            message=("The existing keys or staged state cannot be matched to this vault. Use the original verified backup or preserve this installation and restore into a separate one.",
                     "Las claves existentes o el estado preparado no corresponden a esta bóveda. Usa el respaldo original verificado o conserva esta instalación y restaura en otra independiente.")
        case AppFailure.capacity:message=("Capacity reached. The change was not saved. If history is retained, authorize compaction in Sovereignty and retry.","Capacidad agotada. El cambio no se guardó. Si conservas historial, autoriza la compactación en Soberanía y vuelve a intentarlo.")
        case AppFailure.exportPublication(let confirmed,let unconfirmed):
            let names=confirmed.joined(separator:", ")
            let published=confirmed.isEmpty ? ("No files confirmed.","Ningún archivo confirmado.") :
                ("Published files: \(names).","Archivos publicados: \(names).")
            if let unconfirmed {
                message=("\(published.0) Publication stopped at \(unconfirmed). Check the destination before retrying.",
                         "\(published.1) La publicación se detuvo en \(unconfirmed). Comprueba el destino antes de reintentar.")
            } else {
                message=("\(published.0) The local confirmation could not be completed. Reopen and check the pending export.",
                         "\(published.1) La confirmación local no se pudo completar. Reabre y comprueba la exportación pendiente.")
            }
        case AppFailure.storage(let code):message=("Storage operation failed (\(code)). The existing file is preserved; reopen and verify before retrying.","Falló el almacenamiento (\(code)). Se conserva el archivo existente; reabre y verifica antes de reintentar.")
        default:message=("Invalid input or authentication failed. No sensitive details are logged. Check the mnemonic, parameters or vault file.","Entrada no válida o autenticación fallida. No se registran detalles sensibles. Comprueba frase, parámetros o archivo.")
        }
    }
    private func run<T>(_ work:@escaping(Cancellation)throws->T,done:@escaping(T)->Void){
        guard !busy else{return};activity=Date();busy=true;message=nil;let ticket=generation;let cancel=token
        DispatchQueue.global(qos:.userInitiated).async {
            let result=Result{try cancel.check();return try work(cancel)}
            DispatchQueue.main.async {
                guard ticket==self.generation else{return}
                self.busy=false
                switch result {
                case .success(let value):done(value)
                case .failure(let error):
                    switch error {
                    case AppFailure.storage, AppFailure.exportPublication:self.lock()
                    default:break
                    }
                    self.failure(error)
                }
            }
        }
    }
    func newIdentity(){run({_ in try CryptoBridge.newMnemonic()}){phrase in self.seed=phrase;self.generated=true;self.confirmationWords=["","",""];self.allowEmpty=false}}
    var seedConfirmed:Bool {let words=seed.split(separator:" ").map(String.init);return words.count==24 && zip([0,11,23],confirmationWords).allSatisfy{words[$0.0]==$0.1.lowercased()}}
    func completeIdentity(restoring:Bool){
        guard KeychainStore.hasProfile else{failure(AppFailure.signing);return}
        if !hasVault && !allowEmpty {message=("Explicitly authorize creating an empty vault first.","Autoriza expresamente crear una bóveda vacía.");return}
        if !restoring && !seedConfirmed{return}
        let phrase=seed;let store=store;let chain=keychain;let context=LAContext();authentication=context
        let reason=t("Restore fictional Autarké identity","Restaurar identidad ficticia de Autarké")
        let allowEmpty=allowEmpty
        run({cancel in
            try IdentityTransactions.establish(phrase:phrase,restoring:restoring,allowEmpty:allowEmpty,store:store,chain:chain,context:context,reason:reason,cancel:cancel)
        }){state,file,operational in self.vault=state;self.baseline=file;self.keys=operational;self.seed="";self.generated=false;self.confirmationWords=["","",""];self.activity=Date();self.authentication?.invalidate();self.authentication=nil;self.session=UUID()}
    }
    func unlock(){
        guard KeychainStore.hasProfile else{failure(AppFailure.signing);return}
        let context=LAContext();authentication=context;let reason=t("Unlock Autarké credentials","Desbloquear credenciales de Autarké");let chain=keychain;let store=store
        run({cancel in var operational=try chain.readBoth(context:context,reason:reason);do{try cancel.check();guard let bytes=try store.read() else{throw AppFailure.storage("missing_vault")};let state=try CryptoBridge.open(bytes,key:operational.vault);try cancel.check();return(state,bytes,operational)}catch{operational.clear();throw error}}){state,bytes,operational in self.vault=state;self.baseline=bytes;self.keys=operational;self.activity=Date();self.authentication?.invalidate();self.authentication=nil;self.session=UUID()}
    }
    func persist(_ proposed:VaultState, action:String="edit", record:String?=nil){guard let keys=keys else{return};let key=keys.vault;let base=baseline;let store=store
        #if SOVEREIGN
        let context=LAContext()
        let chain=keychain
        if proposed.sovereignty?.policy != nil && proposed.sovereignty?.policy != "off" {authentication=context}
        #endif
        run({cancel in
            var next=proposed
            #if SOVEREIGN
            if var metadata=next.sovereignty, metadata.policy != "off" {
                defer{context.invalidate()}
                var device=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké Ledger")
                defer{device.resetBytes(in:0..<device.count)}
                try Sovereignty.append(action,record:record,metadata:&metadata,seed:device)
                next.sovereignty=metadata
            }
            #endif
            return (next,try store.save(next,key:key,expected:base,cancel:cancel))
        }){next,bytes in self.vault=next;self.baseline=bytes;self.editor=nil;self.renewal=nil;self.shownPassword=""}
    }
    func duplicate(_ params:Derivation,excluding:String?=nil)->Bool {vault?.credentials.contains{c in guard c.id != excluding,let p=c.derivation else{return false};return p.protocolID==params.protocolID && p.normalization==params.normalization && p.domain==params.domain && p.username.utf8.elementsEqual(params.username.utf8) && p.revision==params.revision && p.profile==params.profile} ?? false}
    func saveCredential(_ credential:Credential){guard var state=vault else{return};var c=credential;c.touch();let action:String
        if let i=state.credentials.firstIndex(where:{$0.id==c.id}){
            action=state.credentials[i].derivation == c.derivation ? "edit":"renew"
            state.credentials[i]=c
        }else{action="create";state.credentials.append(c)}
        persist(state,action:action,record:c.id)}
    func mutate(_ id:String,_ edit:(inout Credential)->Void){guard var state=vault,let index=state.credentials.firstIndex(where:{$0.id==id}) else{return};let before=state.credentials[index].deletedAt
        edit(&state.credentials[index]);state.credentials[index].touch()
        let after=state.credentials[index].deletedAt
        let action=before == after ? "edit" : (after == nil ? "restore" : "trash")
        persist(state,action:action,record:id)}
    func purge(_ id:String){guard var state=vault else{return};state.credentials.removeAll{$0.id==id};persist(state,action:"purge",record:id)}
    func obtain(_ c:Credential,copy:Bool=false){guard let key=keys?.password else{return};let id=c.id
        run({_ in if let p=c.derivation{return try CryptoBridge.password(p,key:key)};guard let value=c.password else{throw AppFailure.crypto(1)};return value}){value in guard self.selection==id else{return};if copy{self.clipboard.copy(value,seconds:self.preferences.clipboardSeconds);self.message=("Copied. Clipboard history may retain copies.","Copiado. El historial puede conservar copias.")}else{self.shownPassword=value}}
    }
    func compare(_ old:Derivation,_ candidate:Derivation,done:@escaping(String,String)->Void){guard let key=keys?.password else{return};run({_ in (try CryptoBridge.password(old,key:key),try CryptoBridge.password(candidate,key:key))}){a,b in done(a,b)}}
    func generatedPassword(length:Int,groups:Int,done:@escaping(String)->Void){run({_ in try CryptoBridge.random(length:length,groups:groups)}){done($0)}}
    func deleteIdentity(){
        guard unlocked else{return};let context=LAContext();context.touchIDAuthenticationAllowableReuseDuration=0;authentication=context
        let chain=keychain,store=store;let reason=t("Reauthenticate to delete this fictional local identity","Reautentica para eliminar esta identidad local ficticia")
        run({cancel in var verified=try chain.readBoth(context:context,reason:reason);defer{verified.clear();context.invalidate()};try cancel.check();try store.exclusive{guard let file=try store.read() else{throw AppFailure.storage("missing_vault")};let authenticatedState = try CryptoBridge.open(file,key:verified.vault);_ = authenticatedState;try cancel.check();do{
            #if SOVEREIGN
            if authenticatedState.sovereignty != nil {try chain.delete(Sovereignty.deviceAccount)}
            #endif
            try chain.delete("password");try chain.delete("vault")}catch{throw AppFailure.storage("partial_identity_deletion")};do{try FileManager.default.removeItem(at:store.file)}catch{throw AppFailure.storage("identity_file_cleanup")}}}){_ in self.lock()}
    }
    #if TESTING
    // Compiled exclusively into the separate test executables, never Autarke.app.
    func installFictionalState(_ state:VaultState,keys:OperationalKeys,ciphertext:Data){self.vault=state;self.keys=keys;self.baseline=ciphertext;self.activity=Date()}
    #endif

}

#if SOVEREIGN
extension AppModel {
    var sovereigntyCapacity: SovereigntyCapacity? {
        guard let baseline, let metadata=vault?.sovereignty else { return nil }
        return SovereigntyCapacity(vaultBytes:max(0,baseline.count-76),ledger:metadata.ledger)
    }

    private func localCommit(_ state:VaultState, bytes:Data) {
        authentication?.invalidate()
        authentication=nil
        vault=state
        baseline=bytes
    }

    func enableSovereignty(_ phrase:String,resume:Bool=false) {
        guard let state=vault, state.sovereignty==nil, let keys=keys, let expected=baseline else{return}
        let store=store,chain=keychain
        let context=LAContext();authentication=context
        let reason=t("Authorize resuming sovereignty enrollment","Autoriza reanudar el alta de Soberanía")
        run({cancel in
            defer{context.invalidate()}
            var supplied=try CryptoBridge.keys(phrase)
            defer{supplied.clear()}
            guard supplied.vault==keys.vault && supplied.password==keys.password else{throw AppFailure.crypto(1)}
            return try SovereigntyEnrollment.complete(state:state,ledger:SovereignLedger(),phrase:phrase,keys:supplied,
                expected:expected,resume:resume,store:store,chain:chain,context:context,reason:reason,cancel:cancel)
        }){self.localCommit($0,bytes:$1)}
    }

    func previewSovereignBackup(_ urls:[URL], phrase:String, done:@escaping(Int,UInt64,Data)->Void) {
        run({cancel in
            let container=try Sovereignty.container(urls)
            try cancel.check()
            let backup=try Sovereignty.openBackup(container,phrase:phrase)
            return (backup.vault.credentials.count,backup.created,Data(SHA256.hash(data:container)))
        }){done($0,$1,$2)}
    }

    func restoreSovereignBackup(_ urls:[URL],phrase:String,approvedDigest:Data,resume:Bool=false) {
        guard KeychainStore.hasProfile else{failure(AppFailure.signing);return}
        guard !hasVault else{failure(AppFailure.storage("existing_vault"));return}
        let store=store,chain=keychain
        let context=LAContext();authentication=context
        let reason=t("Authorize resuming sovereign restoration","Autoriza reanudar la recuperación soberana")
        run({cancel in
            defer{context.invalidate()}
            let payload=try Sovereignty.container(urls)
            guard Data(SHA256.hash(data:payload))==approvedDigest else{throw AppFailure.storage("backup_changed_reverify")}
            let backup=try Sovereignty.openBackup(payload,phrase:phrase)
            try cancel.check()
            var keys=try CryptoBridge.keys(phrase)
            do {
                let (state,ciphertext)=try SovereigntyEnrollment.complete(state:backup.vault,
                    ledger:backup.ledger ?? SovereignLedger(),phrase:phrase,keys:keys,expected:nil,
                    resume:resume,store:store,chain:chain,context:context,reason:reason,cancel:cancel)
                return (state,ciphertext,keys)
            } catch {keys.clear();throw error}
        }){state,bytes,keys in
            self.keys=keys
            self.localCommit(state,bytes:bytes)
            self.page="sovereignty"
            self.activity=Date()
            self.session=UUID()
        }
    }

    func sovereigntyPolicy(_ policy:String, days:Int?=nil) {
        guard var state=vault, var metadata=state.sovereignty, let keys=keys else{return}
        guard policy != metadata.policy || days != metadata.retentionDays else{return}
        let expected=baseline, store=store, chain=keychain
        let context=LAContext();authentication=context
        run({cancel in
            defer{context.invalidate()}
            var seed=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké Ledger")
            defer{seed.resetBytes(in:0..<seed.count)}
            try Sovereignty.append("policy",record:nil,metadata:&metadata,seed:seed)
            metadata.policy=policy
            metadata.retentionDays=days
            state.sovereignty=metadata
            return(state,try store.save(state,key:keys.vault,expected:expected,cancel:cancel))
        }){self.localCommit($0,bytes:$1)}
    }

    func readLedger(_ phrase:String, done:@escaping([String])->Void) {
        guard let metadata=vault?.sovereignty else{return}
        run({cancel in
            try Sovereignty.verify(phrase,against:metadata)
            var bytes=Data(phrase.utf8)
            defer{bytes.resetBytes(in:0..<bytes.count)}
            return try metadata.ledger.frames.map {frame in
                try cancel.check()
                return try CryptoBridge.text(27,Data(sovereignHex:frame),key:bytes)
            }
        },done:done)
    }

    func compactLedger(_ phrase:String, remove count:Int, expiredOnly:Bool=false) {
        guard var state=vault, var metadata=state.sovereignty, let keys=keys,
              (expiredOnly || count>0), count<=metadata.ledger.frames.count else{return}
        let expected=baseline,store=store,chain=keychain
        let context=LAContext();authentication=context
        run({cancel in
            defer{context.invalidate()}
            try Sovereignty.verify(phrase,against:metadata)
            var words=Data(phrase.utf8)
            defer{words.resetBytes(in:0..<words.count)}
            let removalCount:Int
            if expiredOnly {
                guard metadata.policy=="limited", let days=metadata.retentionDays, (1...3650).contains(days) else{throw AppFailure.crypto(1)}
                let horizon=UInt64(days)*86400
                let now=Sovereignty.now
                let cutoff=now>horizon ? now-horizon : 0
                struct Dated:Decodable{let created:UInt64}
                var expired=0
                for frame in metadata.ledger.frames {
                    try cancel.check()
                    var data=try CryptoBridge.call(27,Data(sovereignHex:frame),key:words)
                    defer{data.resetBytes(in:0..<data.count)}
                    if try JSONDecoder().decode(Dated.self,from:data).created>=cutoff {break}
                    expired+=1
                }
                removalCount=expired
            }else{removalCount=count}
            guard removalCount>0, let expected=expected else{throw AppFailure.cancelled}
            var seed=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké Ledger")
            defer{seed.resetBytes(in:0..<seed.count)}
            try Sovereignty.compact(removalCount,metadata:&metadata,phrase:words,device:seed)
            state.sovereignty=metadata
            return(state,try store.save(state,key:keys.vault,expected:expected,cancel:cancel))
        }){self.localCommit($0,bytes:$1)}
    }

    func exportSovereignBackup(_ destinations:[URL], includeLedger:Bool, scheduled:Bool=false,scopedFolder:URL?=nil) {
        guard var state=vault, var metadata=state.sovereignty, let keys=keys, [1,3].contains(destinations.count) else{return}
        guard metadata.pending==nil else{failure(AppFailure.storage("resolve_export_first"));return}
        let chain=keychain,store=store,expected=baseline
        let context=LAContext();authentication=context
        run({cancel in
            defer{context.invalidate()}
            let scope=scopedFolder?.startAccessingSecurityScopedResource() ?? false
            defer{if scope{scopedFolder?.stopAccessingSecurityScopedResource()}}
            var seed=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Create Autarké backup")
            defer{seed.resetBytes(in:0..<seed.count)}
            let blob=try Sovereignty.makeBackup(state,seed:seed,includeLedger:includeLedger)
            try cancel.check()
            _ = try CryptoBridge.call(29,blob)
            let payloads:[Data]
            if destinations.count==3 {
                let parts=try CryptoBridge.call(24,blob)
                let size=parts.count/3
                guard size>0, parts.count==3*size else{throw AppFailure.crypto(1)}
                payloads=(0..<3).map{Data(parts[$0*size..<($0+1)*size])}
            }else{payloads=[blob]}
            let intent=ExportIntent(names:destinations.map(\.lastPathComponent),
                                    digests:payloads.map{Data(SHA256.hash(data:$0)).lowercaseHex})
            // Validate and encrypt both outcomes before publishing any file.
            var finalState=state
            var finalMetadata=metadata
            if metadata.policy != "off" {
                try Sovereignty.append("backup",record:nil,metadata:&finalMetadata,seed:seed)
            }
            finalState.sovereignty=finalMetadata
            let finalBytes=try CryptoBridge.seal(finalState,key:keys.vault)
            metadata.pending=intent
            state.sovereignty=metadata
            let pendingBytes=try CryptoBridge.seal(state,key:keys.vault)
            let confirmed=try Sovereignty.publishExport(payloads,to:destinations,store:store,
                                                        pending:pendingBytes,final:finalBytes,expected:expected,cancel:cancel)
            return (finalState,finalBytes,confirmed.count)
        }){state,bytes,count in
            self.localCommit(state,bytes:bytes)
            if scheduled {self.preferences.sovereignSchedule?.lastSuccess=Sovereignty.now;self.savePreferences()}
            self.message=("\(count) encrypted files created. Structure checked. Recovery not yet verified.",
                          "\(count) archivos cifrados creados. Estructura comprobada. Recuperación aún sin verificar.")
        }
    }

    func configureSovereignSchedule(_ folder:URL?, hours:Int=24) {
        guard let folder=folder else{preferences.sovereignSchedule=nil;savePreferences();return}
        guard (1...720).contains(hours) else{return}
        do {
            let bookmark=try folder.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
            preferences.sovereignSchedule=SovereignSchedule(folder:bookmark,intervalHours:hours,lastSuccess:nil)
            savePreferences()
        }catch{failure(error)}
    }

    private func runDueBackup() {
        let now=Sovereignty.now
        guard unlocked, !busy, let metadata=vault?.sovereignty, metadata.pending==nil,
              let schedule=preferences.sovereignSchedule,schedule.isDue(at:now),
              now>=nextScheduleCheck else{return}
        nextScheduleCheck=now+300
        var stale=false
        do {
            let folder=try URL(resolvingBookmarkData:schedule.folder,options:[.withSecurityScope,.withoutUI],relativeTo:nil,bookmarkDataIsStale:&stale)
            guard !stale else{throw AppFailure.storage("backup_folder_reselect")}
            exportSovereignBackup([folder.appendingPathComponent("Autarke-\(UUID().uuidString.lowercased()).autarke")],includeLedger:true,scheduled:true,scopedFolder:folder)
        }catch{failure(error)}
    }

    func inspectExport(_ paths:[URL],done:@escaping(ExportInspection)->Void) {
        guard let intent=vault?.sovereignty?.pending else{return}
        run({cancel in try intent.inspect(paths,cancel:cancel)},done:done)
    }

    func resolveExport(_ paths:[URL], abandonWith phrase:String?=nil) {
        guard let state=vault,state.sovereignty?.pending != nil,let keys=keys,let expected=baseline else{return}
        let store=store,chain=keychain
        let context=LAContext();authentication=context
        run({cancel in
            defer{context.invalidate()}
            return try Sovereignty.reconcileExport(state,expected:expected,paths:paths,abandonWith:phrase,
                key:keys.vault,store:store,cancel:cancel) {
                    try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké Ledger")
                }
        }){self.localCommit($0,bytes:$1)}
    }
}
#endif
