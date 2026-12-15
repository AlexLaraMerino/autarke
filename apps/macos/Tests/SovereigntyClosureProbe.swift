#if SOVEREIGN
import Foundation
import LocalAuthentication
import Security
import Darwin
import CryptoKit

// Runs only inside the signed QA probe. UUID namespaces isolate real test items.
enum SovereigntyClosureProbe {
    @MainActor static func scheduled(_ action:String,root:VaultStore)async throws {
        let phrase=String(repeating:"abandon ",count:23)+"art"
        var keys=try CryptoBridge.keys(phrase)
        defer{keys.clear()}
        guard let current=try root.read() else{exit(56)}
        var state=try CryptoBridge.open(current,key:keys.vault)
        guard state.credentials.count==1,state.sovereignty != nil else{exit(57)}
        let store=VaultStore(directory:root.directory.appendingPathComponent("scheduled-closure-fixture"))
        let destination=store.directory.appendingPathComponent("backups")
        if action=="--prepare-scheduled" {
            guard try store.read()==nil else{exit(58)}
            state.sovereignty?.pending=nil
            state.sovereignty?.policy="off"
            _=try store.save(state,key:keys.vault,expected:nil,cancel:Cancellation())
            try FileManager.default.createDirectory(at:destination,withIntermediateDirectories:false)
            let bookmark=try destination.bookmarkData(options:.withSecurityScope,includingResourceValuesForKeys:nil,relativeTo:nil)
            var preferences=store.loadPreferences()
            preferences.sovereignSchedule=SovereignSchedule(folder:bookmark,intervalHours:1,lastSuccess:Sovereignty.now-3605)
            try store.savePreferences(preferences)
            print("Signed schedule fixture saved an expired bookmark and empty destination")
            return
        }
        guard action=="--run-scheduled",let before=store.loadPreferences().sovereignSchedule?.lastSuccess,
              try FileManager.default.contentsOfDirectory(atPath:destination.path).isEmpty else{exit(59)}
        let model=AppModel(store:store)
        model.unlock()
        for _ in 0..<900 {
            if let last=store.loadPreferences().sovereignSchedule?.lastSuccess,last>before {
                let files=try FileManager.default.contentsOfDirectory(at:destination,includingPropertiesForKeys:nil)
                guard files.count==1 else{exit(60)}
                let verified=try Sovereignty.openBackup(Data(contentsOf:files[0]),phrase:phrase)
                guard verified.vault.credentials.map(\.id)==state.credentials.map(\.id) else{exit(61)}
                model.configureSovereignSchedule(nil)
                model.lock()
                print("Fresh signed AppModel: overdue schedule used the persisted bookmark, published one authenticated backup and then locked")
                return
            }
            if let message=model.message?.0, !model.busy, !message.contains("encrypted files created") {
                print("Signed scheduling stopped: \(message)")
                exit(62)
            }
            try await Task.sleep(for:.milliseconds(100))
        }
        model.lock()
        exit(63)
    }

    static func prepareUI(_ arguments:[String],fixture:URL,store:VaultStore,chain:KeychainStore)throws {
        guard arguments.count==1,let action=arguments.first else{exit(50)}
        let phrase=String(repeating:"abandon ",count:23)+"art"
        var keys=try CryptoBridge.keys(phrase)
        defer{keys.clear()}
        let fixtureState=try Sovereignty.openBackup(Data(contentsOf:fixture),phrase:phrase)
        let baseline=try store.read()
        var state:VaultState
        if let baseline {
            state=try CryptoBridge.open(baseline,key:keys.vault)
        }else{
            guard action=="--prepare-ui" else{exit(51)}
            let context=LAContext()
            defer{context.invalidate()}
            (state,_)=try SovereigntyEnrollment.complete(state:fixtureState.vault,
                ledger:fixtureState.ledger ?? SovereignLedger(),phrase:phrase,keys:keys,expected:nil,
                resume:false,store:store,chain:chain,context:context,reason:"Autarké QA setup",cancel:Cancellation())
        }
        guard var metadata=state.sovereignty,state.credentials.map(\.id)==fixtureState.vault.credentials.map(\.id) else{exit(52)}
        if action=="--audit-ui" {
            let words=Data(phrase.utf8)
            let actions=try metadata.ledger.frames.map {frame in
                let event=try CryptoBridge.call(27,Data(sovereignHex:frame),key:words)
                struct Event:Decodable{let action:String}
                return try JSONDecoder().decode(Event.self,from:event).action
            }
            let schedule=store.loadPreferences().sovereignSchedule
            print("Signed UI QA: pending=\(metadata.pending != nil), actions=\(actions), scheduled=\(schedule != nil), lastSuccess=\(schedule?.lastSuccess ?? 0)")
            return
        }
        if action=="--make-due" || action=="--short-idle" {
            var preferences=store.loadPreferences()
            if action=="--make-due" {
                guard var schedule=preferences.sovereignSchedule else{exit(53)}
                schedule.lastSuccess=Sovereignty.now-UInt64(schedule.intervalHours)*3600-5
                preferences.sovereignSchedule=schedule
            }else {preferences.idleSeconds=30}
            try store.savePreferences(preferences)
            print("Test preference prepared with the UI closed")
            return
        }
        guard action=="--prepare-ui",metadata.pending==nil else{exit(54)}
        let resources=(1...3).compactMap{Bundle.main.url(forResource:"closure-\($0)",withExtension:"autarkepart")}
        guard resources.count==3 else{exit(55)}
        let parts=try resources.map{try Data(contentsOf:$0)}
        let reconstructed=try Sovereignty.container(resources)
        _=try Sovereignty.openBackup(reconstructed,phrase:phrase)
        metadata.policy="full"
        metadata.pending=ExportIntent(names:resources.map(\.lastPathComponent),
                                      digests:parts.map{Data(SHA256.hash(data:$0)).lowercaseHex})
        state.sovereignty=metadata
        let current=try store.read()
        _=try store.save(state,key:keys.vault,expected:current,cancel:Cancellation())
        print("Signed QA UI prepared with a valid pending three-file export")
    }

    static func run(_ arguments:[String],fixture:URL,parent:VaultStore)throws {
        guard arguments.count==3,let id=UUID(uuidString:arguments[2]) else{exit(30)}
        let action=arguments[0],phase=arguments[1]
        guard ["migration","import","device","compact","duplicate"].contains(phase) else{exit(30)}
        let tag="m5-closure-"+phase+"-"+id.uuidString
        let store=VaultStore(directory:parent.directory.appendingPathComponent(tag))
        let chain=KeychainStore(service:KeychainStore().service+"."+tag)
        let phrase=String(repeating:"abandon ",count:23)+"art"
        var keys=try CryptoBridge.keys(phrase)
        defer{keys.clear()}
        let artifact=try Sovereignty.openBackup(Data(contentsOf:fixture),phrase:phrase)
        let context=LAContext()
        defer{context.invalidate()}
        let reason="Autarké QA: authorize interrupted enrollment repair"
        let migration=phase=="migration"
        var ledger=migration ? SovereignLedger() : (artifact.ledger ?? SovereignLedger())
        let oldBytes=try store.read()
        if phase=="compact" {
            try compact(action:action,store:store,artifact:artifact,phrase:phrase,keys:keys,previous:oldBytes)
            return
        }
        let stage=VaultStore(directory:store.directory,fileName:migration ? "migration.pending" : "restore.pending")
        if action=="--closure-audit" {
            guard let staged=try stage.read() else{exit(31)}
            let pending=try CryptoBridge.open(staged,key:keys.vault)
            guard pending.sovereignty != nil,pending.credentials.map(\.id)==artifact.vault.credentials.map(\.id) else{exit(32)}
            if migration {
                guard let oldBytes,oldBytes[9]==1 else{exit(33)}
                let old=try CryptoBridge.open(oldBytes,key:keys.vault)
                guard old.sovereignty==nil,old.credentials.map(\.id)==artifact.vault.credentials.map(\.id) else{exit(34)}
            } else if oldBytes != nil {exit(35)}
            let hasPassword=try chain.exists("password"),hasVault=try chain.exists("vault")
            let hasDevice=try chain.exists(Sovereignty.deviceAccount)
            guard hasPassword,(phase=="import" ? (!hasVault && !hasDevice) : (hasVault && hasDevice)) else{exit(36)}
            print("Signed fresh audit: \(phase) left the expected real protected items and preserved the committed state")
            return
        }
        if action=="--closure-resume" || action=="--closure-cancel" {
            if action=="--closure-cancel" {context.localizedReason="Autarké QA: cancel interrupted enrollment repair"}
            do {
                let (state,bytes)=try SovereigntyEnrollment.complete(state:artifact.vault,ledger:ledger,phrase:phrase,
                    keys:keys,expected:migration ? oldBytes : nil,resume:true,store:store,chain:chain,context:context,
                    reason:action=="--closure-cancel" ? "Autarké QA: cancel interrupted enrollment repair" : reason,cancel:Cancellation())
                guard action=="--closure-resume",bytes[9]==2, state.sovereignty != nil else{exit(37)}
                guard try store.read()==bytes,try stage.read()==nil else{exit(38)}
                print("Signed protected resume: \(phase) committed one authenticated v2 vault")
            }catch AppFailure.keychain(errSecUserCanceled) {
                guard action=="--closure-cancel",try store.read()==oldBytes,try stage.read() != nil else{exit(39)}
                print("Signed repair authorization cancelled; committed state and staged candidate preserved")
            }
            return
        }
        guard action=="--closure-stage",oldBytes==nil,try stage.read()==nil else{exit(40)}
        if phase=="duplicate" {
            try chain.add(Sovereignty.deviceAccount,data:Data(repeating:1,count:32))
            do {
                _=try SovereigntyEnrollment.complete(state:artifact.vault,ledger:ledger,phrase:phrase,keys:keys,expected:nil,
                    resume:true,store:store,chain:chain,context:context,reason:reason,cancel:Cancellation())
                exit(41)
            }catch AppFailure.enrollmentUnbound {
                guard try chain.exists(Sovereignty.deviceAccount),try store.read()==nil,try stage.read()==nil else{exit(42)}
                print("Signed real unbound device item refused and preserved")
            }
            return
        }
        var expected:Data?
        if migration {
            try chain.add("password",data:keys.password)
            try chain.add("vault",data:keys.vault)
            expected=try store.save(artifact.vault,key:keys.vault,expected:nil,cancel:Cancellation())
            ledger=SovereignLedger()
        }
        _=try SovereigntyEnrollment.complete(state:artifact.vault,ledger:ledger,phrase:phrase,keys:keys,
            expected:expected,resume:false,store:store,chain:chain,context:context,reason:reason,cancel:Cancellation()) {step in
                let cut:SovereigntyEnrollment.Checkpoint=migration ? .beforeVaultCommit :
                    .accountAdded(phase=="import" ? "password" : Sovereignty.deviceAccount)
                if step==cut {stop(phase)}
            }
        exit(43)
    }

    private static func compact(action:String,store:VaultStore,artifact:PortableBackup,
                                phrase:String,keys:OperationalKeys,previous:Data?)throws {
        if action=="--closure-audit" {
            guard let previous else{exit(44)}
            let state=try CryptoBridge.open(previous,key:keys.vault)
            guard state.credentials.map(\.id)==artifact.vault.credentials.map(\.id),
                  state.sovereignty?.ledger.frames==artifact.ledger?.frames,
                  state.sovereignty?.ledger.anchor==artifact.ledger?.anchor else{exit(45)}
            print("Signed fresh audit: compaction preserved the authenticated prior vault and exact Ledger")
            return
        }
        guard action=="--closure-stage",previous==nil,let ledger=artifact.ledger,!ledger.frames.isEmpty else{exit(46)}
        var (metadata,device)=try Sovereignty.enrollment(phrase)
        defer{device.resetBytes(in:0..<device.count)}
        metadata.ledger=ledger
        var state=artifact.vault
        state.sovereignty=metadata
        let baseline=try store.save(state,key:keys.vault,expected:nil,cancel:Cancellation())
        try Sovereignty.compact(1,metadata:&metadata,phrase:Data(phrase.utf8),device:device)
        state.sovereignty=metadata
        let candidate=try CryptoBridge.seal(state,key:keys.vault)
        try store.exclusive {
            try store.replaceLocked(candidate,expected:baseline,cancel:Cancellation()) {stop("compact")}
        }
        exit(47)
    }

    private static func stop(_ phase:String) -> Never {
        print("Signed process interrupted at \(phase) checkpoint")
        fflush(stdout)
        kill(getpid(),SIGKILL)
        exit(48)
    }
}
#endif
