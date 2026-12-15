#if SOVEREIGN
import Foundation
import CryptoKit
import LocalAuthentication
import Security
import AppKit

private final class EnrollmentCustodian:KeyCustodian {
    var values:[String:Data]=[:]
    var cancelRead=false
    func add(_ account:String,data:Data)throws {
        guard values[account]==nil else{throw AppFailure.keychain(errSecDuplicateItem)}
        values[account]=data
    }
    func read(_ account:String,context:LAContext,reason:String)throws -> Data {
        if cancelRead {throw AppFailure.keychain(errSecUserCanceled)}
        guard let value=values[account] else{throw AppFailure.keychain(errSecItemNotFound)}
        return value
    }
    func exists(_ account:String)throws -> Bool {values[account] != nil}
    func delete(_ account:String)throws {preconditionFailure("enrollment must not delete existing keys")}
}

@main struct SovereigntyTests {
    @MainActor static func main() async throws {
        let phrase=String(repeating:"abandon ",count:23)+"art"
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent("autarke-m5-"+UUID().uuidString)
        defer {try? FileManager.default.removeItem(at:folder)}
        let store=VaultStore(directory:folder)
        let keys=try CryptoBridge.keys(phrase)
        try checkEnrollment(folder:folder,phrase:phrase,keys:keys)
        var state=VaultState()
        let oldBytes=try store.save(state,key:keys.vault,expected:nil,cancel:Cancellation())
        precondition(oldBytes[9]==1)
        let (enrolled, seed)=try Sovereignty.enrollment(phrase)
        var metadata=enrolled
        try Sovereignty.verify(phrase,against:metadata)
        try Sovereignty.append("policy",record:nil,metadata:&metadata,seed:seed)
        let credential=Credential(title:"Public example",kind:"conventional",password:"PUBLIC-TEST-ONLY")
        state.credentials=[credential]
        try Sovereignty.append("create",record:credential.id,metadata:&metadata,seed:seed)
        state.sovereignty=metadata
        let extended=try CryptoBridge.seal(state,key:keys.vault)
        precondition(extended[9]==2)
        do {
            try store.exclusive{try store.replaceLocked(extended,expected:oldBytes,cancel:Cancellation(),fault:.beforeRename)}
            preconditionFailure("expected interruption")
        }catch AppFailure.storage("injected_before_rename"){}
        let unchanged=try store.read()
        precondition(unchanged==oldBytes)
        let committed=try store.save(state,key:keys.vault,expected:oldBytes,cancel:Cancellation())
        let loaded=try CryptoBridge.open(committed,key:keys.vault)
        precondition(loaded.credentials.first?.id==credential.id && loaded.sovereignty?.ledger.frames.count==2)
        let backup=try Sovereignty.makeBackup(loaded,seed:seed,includeLedger:true)
        let recovered=try Sovereignty.openBackup(backup,phrase:phrase)
        precondition(recovered.vault.credentials.first?.password==credential.password && recovered.ledger?.frames.count==2)
        let url=folder.appendingPathComponent("fixture.autarke")
        try Sovereignty.publish(backup,to:url,cancel:Cancellation())
        do {
            try Sovereignty.publish(Data(repeating:1,count:80),to:url,cancel:Cancellation())
            preconditionFailure("overwrote backup")
        }catch AppFailure.storage("export_exists_or_rename"){}
        let saved=try Sovereignty.readArtifact(url,max:Sovereignty.maxEnvelope)
        precondition(saved==backup)
        let firstPart=folder.appendingPathComponent("partial-first.autarkepart")
        let lastPart=folder.appendingPathComponent("partial-last.autarkepart")
        let distributed=try CryptoBridge.call(24,backup)
        let width=distributed.count/3
        let pieces=(0..<3).map{Data(distributed[$0*width..<($0+1)*width])}
        let destinations=[firstPart,url,lastPart]
        var pending=loaded
        pending.sovereignty?.pending=ExportIntent(names:destinations.map(\.lastPathComponent),
                                                   digests:pieces.map{Data(SHA256.hash(data:$0)).lowercaseHex})
        let pendingBytes=try CryptoBridge.seal(pending,key:keys.vault)
        let finalBytes=try CryptoBridge.seal(loaded,key:keys.vault)
        do {
            _=try Sovereignty.publishExport(pieces,to:destinations,store:store,pending:pendingBytes,
                                            final:finalBytes,expected:committed,cancel:Cancellation())
            preconditionFailure("publication should have stopped at the existing file")
        }catch AppFailure.exportPublication(let confirmed,let unconfirmed){
            precondition(confirmed==[firstPart.lastPathComponent] && unconfirmed==url.lastPathComponent)
        }
        let partial=try Data(contentsOf:firstPart)
        let existing=try Data(contentsOf:url)
        let interrupted=try CryptoBridge.open(store.read() ?? Data(),key:keys.vault)
        precondition(partial==pieces[0] && existing==backup && !FileManager.default.fileExists(atPath:lastPart.path))
        precondition(interrupted.sovereignty?.policy=="off" && interrupted.sovereignty?.pending?.names==destinations.map(\.lastPathComponent))
        precondition(interrupted.sovereignty?.ledger.frames==metadata.ledger.frames)
        let intent=interrupted.sovereignty!.pending!
        let absent=try intent.inspect([firstPart],cancel:Cancellation())
        precondition(absent.confirmed==[firstPart.lastPathComponent] && absent.missing.count==2)
        let refused=try intent.inspect([firstPart,firstPart,url,lastPart],cancel:Cancellation())
        precondition(!refused.complete && refused.rejected==[firstPart.lastPathComponent,url.lastPathComponent,lastPart.lastPathComponent])
        let alternate=folder.appendingPathComponent("renamed.autarkepart")
        try Sovereignty.publish(pieces[1],to:alternate,cancel:Cancellation())
        try Sovereignty.publish(pieces[2],to:lastPart,cancel:Cancellation())
        let verified=try intent.inspect([alternate,lastPart,firstPart],cancel:Cancellation())
        precondition(verified.complete && verified.confirmed==destinations.map(\.lastPathComponent))
        var full=interrupted
        full.sovereignty?.policy="full"
        let fullBytes=try store.save(full,key:keys.vault,expected:pendingBytes,cancel:Cancellation())
        let paths=[alternate,lastPart,firstPart]
        let (confirmed,confirmedBytes)=try Sovereignty.reconcileExport(full,expected:fullBytes,paths:paths,
            abandonWith:nil,key:keys.vault,store:store,cancel:Cancellation()){seed}
        precondition(confirmed.sovereignty?.pending==nil && confirmed.sovereignty?.ledger.frames.count==3)
        do {
            _=try Sovereignty.reconcileExport(full,expected:fullBytes,paths:paths,abandonWith:nil,
                key:keys.vault,store:store,cancel:Cancellation()){seed}
            preconditionFailure("stale confirmation must not append a second event")
        }catch AppFailure.storage("conflict"){}
        let unchangedAfterRetry=try store.read()
        precondition(unchangedAfterRetry==confirmedBytes)
        var again=confirmed
        again.sovereignty?.pending=intent
        let againBytes=try store.save(again,key:keys.vault,expected:confirmedBytes,cancel:Cancellation())
        let (abandoned,_)=try Sovereignty.reconcileExport(again,expected:againBytes,paths:[],
            abandonWith:phrase,key:keys.vault,store:store,cancel:Cancellation()){seed}
        let frames=abandoned.sovereignty!.ledger.frames
        precondition(abandoned.sovereignty?.pending==nil && frames.count==4)
        let event=try CryptoBridge.text(27,Data(sovereignHex:frames.last!),key:Data(phrase.utf8))
        precondition(event.contains("\"action\":\"interrupt\""))
        print("M5 reconciliation: verified publication, stale replay conflict and seed-authorized interruption PASS")
        let schedule=SovereignSchedule(folder:Data(),intervalHours:1,lastSuccess:10_000)
        precondition(!schedule.isDue(at:9999) && !schedule.isDue(at:13_599) && schedule.isDue(at:13_600))
        print("M5 partial publication: exact filenames, existing bytes, absent third output and durable intent with history off PASS")

        let packed=distributed
        let partSize=packed.count/3
        let partURLs=try (0..<3).map {index in
            let part=folder.appendingPathComponent("fixture-\(index).autarkepart")
            try Sovereignty.publish(Data(packed[index*partSize..<(index+1)*partSize]),to:part,cancel:Cancellation())
            return part
        }
        var knownDeviceKeys=Set([String(metadata.certificate.prefix(64))])
        let inputs=[[url],[partURLs[0],partURLs[1]],[partURLs[0],partURLs[2]],[partURLs[1],partURLs[2]]]
        for (index,files) in inputs.enumerated() {
            let fresh=VaultStore(directory:folder.appendingPathComponent("restored-\(index)"))
            let reconstructed=try Sovereignty.container(files)
            precondition(reconstructed==backup)
            let verified=try Sovereignty.openBackup(reconstructed,phrase:phrase)
            var (installation,_)=try Sovereignty.enrollment(phrase)
            let deviceKey=String(installation.certificate.prefix(64))
            precondition(installation.manifest==metadata.manifest && knownDeviceKeys.insert(deviceKey).inserted)
            installation.ledger=verified.ledger ?? SovereignLedger()
            var restored=verified.vault
            restored.sovereignty=installation
            let restoredKeys=try CryptoBridge.keys(phrase)
            let bytes=try CryptoBridge.seal(restored,key:restoredKeys.vault)
            do {
                try fresh.exclusive{try fresh.replaceLocked(bytes,expected:nil,cancel:Cancellation(),fault:.duringWrite)}
                preconditionFailure("expected interrupted restore")
            }catch AppFailure.storage("injected_partial_write"){}
            let unpublished=try fresh.read()
            precondition(unpublished==nil)
            do {
                try fresh.exclusive{try fresh.replaceLocked(bytes,expected:nil,cancel:Cancellation(),fault:.afterRename)}
                preconditionFailure("expected uncertain durability")
            }catch AppFailure.storage("commit_uncertain"){}
            let reopened=try fresh.read()
            let persisted=try CryptoBridge.open(reopened ?? Data(),key:restoredKeys.vault)
            precondition(persisted.credentials.first?.password==credential.password && persisted.sovereignty?.ledger.frames==metadata.ledger.frames)
        }
        try checkCombinedCapacity(folder:folder,metadata:metadata,seed:seed,phrase:phrase,key:keys.vault)
        try await checkLock(folder:folder,state:loaded,bytes:committed,fixture:url,phrase:phrase,keys:keys)
        print("M5 Swift filesystem/FFI: v1 read, v2 update, interrupted commits, whole-file and each pair into fresh directories, no-clobber export PASS")
    }

    static func checkEnrollment(folder:URL,phrase:String,keys:OperationalKeys)throws {
        for migrating in [true,false] {
            let chain=EnrollmentCustodian()
            let store=VaultStore(directory:folder.appendingPathComponent(migrating ? "migration" : "import"))
            var state=VaultState()
            state.credentials=[Credential(title:"Fictional interrupted enrollment",kind:"conventional",password:"FIXTURE")]
            var old=migrating ? try store.save(state,key:keys.vault,expected:nil,cancel:Cancellation()) : nil
            if migrating {chain.values=["password":keys.password,"vault":keys.vault]}
            let ledger=SovereignLedger()
            func enroll(_ resume:Bool,checkpoint:(SovereigntyEnrollment.Checkpoint)throws->Void={_ in})throws -> (VaultState,Data) {
                try SovereigntyEnrollment.complete(state:state,ledger:ledger,phrase:phrase,keys:keys,expected:old,
                    resume:resume,store:store,chain:chain,context:LAContext(),reason:"Fixture",cancel:Cancellation(),checkpoint:checkpoint)
            }
            do {
                _=try enroll(false) {phase in
                    if phase == .accountAdded(migrating ? Sovereignty.deviceAccount : "password") {throw AppFailure.cancelled}
                }
                preconditionFailure("expected interrupted enrollment")
            } catch AppFailure.cancelled {}
            let prior=chain.values
            let priorFile=try store.read()
            precondition(priorFile==old)
            do {_=try enroll(false);preconditionFailure("expected explicit resume")} catch AppFailure.enrollmentNeedsResume {}
            chain.cancelRead=true
            do {_=try enroll(true);preconditionFailure("expected authentication cancellation")} catch AppFailure.keychain(errSecUserCanceled) {}
            precondition(prior==chain.values)
            let stillPrior=try store.read()
            precondition(stillPrior==old)
            chain.cancelRead=false
            if migrating {
                chain.values[Sovereignty.deviceAccount]=Data(repeating:1,count:32)
            } else {
                chain.values["password"]=Data(repeating:1,count:32)
            }
            do {_=try enroll(true);preconditionFailure("expected unbound key rejection")} catch AppFailure.enrollmentUnbound {}
            let unmodified=try store.read()
            precondition(unmodified==old)
            chain.values=prior
            if migrating {
                state.credentials[0].notes="Committed after interruption"
                old=try store.save(state,key:keys.vault,expected:old,cancel:Cancellation())
            }
            let (recovered,committed)=try enroll(true)
            precondition(committed[9]==2 && recovered.credentials.first?.id==state.credentials[0].id)
            precondition(recovered.credentials.first?.notes==state.credentials[0].notes)
            precondition(chain.values.count==3)
            if migrating {precondition(chain.values[Sovereignty.deviceAccount]==prior[Sovereignty.deviceAccount])}
            do {_=try enroll(true);preconditionFailure("must not replace a committed vault")} catch AppFailure.storage("existing_vault_changed") {}
        }
        print("M5 simulated Keychain: migration/import resume, cancelled authorization, unbound duplicate and committed-vault preservation PASS")
    }

    @MainActor static func checkLock(folder:URL,state:VaultState,bytes:Data,fixture:URL,
                                     phrase:String,keys:OperationalKeys)async throws {
        let model=AppModel(store:VaultStore(directory:folder.appendingPathComponent("locking")))
        model.installFictionalState(state,keys:keys,ciphertext:bytes)
        var lateResult=false
        model.readLedger(phrase){_ in lateResult=true}
        model.lock()
        try await Task.sleep(for:.milliseconds(160))
        precondition(!model.unlocked && !model.busy && !lateResult)
        let sleepSession=model.session
        model.previewSovereignBackup([fixture],phrase:phrase){_,_,_ in lateResult=true}
        NSWorkspace.shared.notificationCenter.post(name:NSWorkspace.willSleepNotification,object:nil)
        try await Task.sleep(for:.milliseconds(160))
        precondition(model.session != sleepSession && !model.unlocked && !model.busy && !lateResult)
        model.preferences.idleSeconds=1
        let session=model.session
        model.recoveryFormChanged(active:true)
        for _ in 0..<50 where model.session==session {try await Task.sleep(for:.milliseconds(100))}
        precondition(model.session != session && !model.unlocked)
        print("M5 AppModel: manual lock discards delayed Ledger result; injected sleep notification discards recovery result; inactivity resets recovery session PASS")
    }

    static func checkCombinedCapacity(folder:URL,metadata:SovereignState,seed:Data,phrase:String,key:Data) throws {
        let store=VaultStore(directory:folder.appendingPathComponent("capacity"))
        var state=VaultState()
        var history=metadata
        for _ in 0..<4 {try Sovereignty.append("backup",record:nil,metadata:&history,seed:seed)}
        state.sovereignty=history
        state.credentials=(0..<1024).map {_ in Credential(title:"Fictional capacity fixture",kind:"conventional",password:"TEST")}
        let overhead=try JSONEncoder().encode(ExtendedVault(state,sovereignty:history)).count
        var remaining=SovereigntyCapacity.vaultLimit-overhead-64
        let notes=String(repeating:"x",count:16384)
        for index in state.credentials.indices where remaining>0 {
            let size=min(remaining,notes.utf8.count)
            state.credentials[index].notes=String(notes.prefix(size))
            remaining-=size
        }
        precondition(remaining==0)
        let baseline=try store.save(state,key:key,expected:nil,cancel:Cancellation())
        let capacity=SovereigntyCapacity(vaultBytes:baseline.count-76,ledger:history.ledger)
        precondition(capacity.usage>=0.99 && !capacity.exceedsLimit)
        state.credentials[0].title=String(repeating:"y",count:256)
        do {
            _=try store.save(state,key:key,expected:baseline,cancel:Cancellation())
            preconditionFailure("oversized update was accepted")
        }catch AppFailure.capacity{}
        let unchanged=try store.read()
        precondition(unchanged==baseline)
        try Sovereignty.cutPrefix(history.ledger.frames.count,ledger:&history.ledger,phrase:Data(phrase.utf8))
        try Sovereignty.append("compact",record:nil,metadata:&history,seed:seed)
        state.sovereignty=history
        let compacted=try store.save(state,key:key,expected:baseline,cancel:Cancellation())
        let recovered=try CryptoBridge.open(compacted,key:key)
        precondition(compacted.count<baseline.count)
        precondition(recovered.sovereignty?.ledger.anchor != nil && recovered.sovereignty?.ledger.frames.count==1)
        precondition(recovered.credentials.map(\.notes)==state.credentials.map(\.notes))
        precondition(recovered.credentials.map(\.id)==state.credentials.map(\.id))
        print("M5 combined size: near-limit commit, explicit oversized-write rejection, byte-preserving failure and seed-authorized space recovery PASS")
    }
}
#endif
