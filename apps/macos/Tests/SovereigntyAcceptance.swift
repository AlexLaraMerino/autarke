import Foundation
import Security
import LocalAuthentication
import Darwin
import CryptoKit

@main struct SignedSovereigntyProbe {
    static func deniedIP() -> Bool {
        let fd=Darwin.socket(AF_INET,SOCK_STREAM,0)
        if fd<0 {return errno==EPERM || errno==EACCES}
        defer{Darwin.close(fd)}
        var addr=sockaddr_in()
        addr.sin_len=UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family=sa_family_t(AF_INET)
        addr.sin_port=UInt16(9).bigEndian
        addr.sin_addr=in_addr(s_addr:inet_addr("127.0.0.1"))
        let result=withUnsafePointer(to:&addr){$0.withMemoryRebound(to:sockaddr.self,capacity:1){
            Darwin.connect(fd,$0,socklen_t(MemoryLayout<sockaddr_in>.size))
        }}
        return result<0 && (errno==EPERM || errno==EACCES)
    }

    @MainActor static func main() async throws {
        guard deniedIP(),KeychainStore.hasProfile else{exit(2)}
        let chain=KeychainStore()
        let store=VaultStore()
        if FictionalInstallation.slot=="closure" {
            guard let fixture=Bundle.main.url(forResource:"qa-whole",withExtension:"autarke") else{exit(30)}
            if let action=CommandLine.arguments.dropFirst().first,action.hasSuffix("-scheduled") {
                try await SovereigntyClosureProbe.scheduled(action,root:store)
                return
            }
            try SovereigntyClosureProbe.prepareUI(Array(CommandLine.arguments.dropFirst()),fixture:fixture,store:store,chain:chain)
            return
        }
        guard FictionalInstallation.slot=="migration" else{exit(2)}
        if CommandLine.arguments.dropFirst().first?.hasPrefix("--closure-")==true {
            guard let fixture=Bundle.main.url(forResource:"qa-whole",withExtension:"autarke") else{exit(30)}
            try SovereigntyClosureProbe.run(Array(CommandLine.arguments.dropFirst()),fixture:fixture,parent:store)
            return
        }
        let fromFixture=String(repeating:"abandon ",count:23)+"art"
        var expected=try CryptoBridge.keys(fromFixture)
        defer {expected.clear()}
        guard let blob=try store.read(), blob[9]==2 else{exit(3)}
        let state=try CryptoBridge.open(blob,key:expected.vault)
        let expectedTitles=Set(["QA M4 convencional","QA M4 determinista"])
        let permittedTitles=expectedTitles.union(["QA Ledger registro descartable"])
        let titles=Set(state.credentials.map(\.title))
        guard expectedTitles.isSubset(of:titles), titles.isSubset(of:permittedTitles),
              state.credentials.count==titles.count,let metadata=state.sovereignty else {exit(4)}
        try Sovereignty.verify(fromFixture,against:metadata)
        print("Signed process: numeric IPv4 denied EPERM/EACCES, isolated QA v2 authenticated, expected fictional records confirmed")
        fflush(stdout)
        let silent=LAContext()
        silent.interactionNotAllowed=true
        defer{silent.invalidate()}
        do {
            var unexpected=try chain.read(Sovereignty.deviceAccount,context:silent,reason:"Autarké QA silent denial check")
            unexpected.resetBytes(in:0..<unexpected.count)
            exit(5)
        }catch AppFailure.keychain(let status) {
            guard status==errSecInteractionNotAllowed || status==errSecAuthFailed else{throw AppFailure.keychain(status)}
            print("Signed device Keychain silent access denied: OSStatus \(status)")
        }
        let missingAccount=try chain.exists("missing-sovereign-fictional-probe-account")
        guard !missingAccount else{exit(6)}
        print("Absent device-account control: missing as expected")
        let interrupt=CommandLine.arguments.contains("--interrupt-export")
        let auditInterruption=CommandLine.arguments.contains("--audit-interrupted-export")
        if CommandLine.arguments.contains("--partial-export") || interrupt || auditInterruption {
            let fixture=try Data(contentsOf:Bundle.main.url(forResource:"qa-whole",withExtension:"autarke")!)
            let packed=try CryptoBridge.call(24,fixture)
            let size=packed.count/3
            let pieces=(0..<3).map{Data(packed[$0*size..<($0+1)*size])}
            let runID:UUID
            if interrupt || auditInterruption {
                guard let value=CommandLine.arguments.last,let id=UUID(uuidString:value) else{exit(17)}
                runID=id
            } else {runID=UUID()}
            let scratch=VaultStore(directory:store.directory.appendingPathComponent("acceptance-partial-"+runID.uuidString))
            let files=(0..<3).map{scratch.directory.appendingPathComponent("part-\($0+1).autarkepart")}
            if auditInterruption {
                let recovered=try CryptoBridge.open(scratch.read() ?? Data(),key:expected.vault)
                let published=try Data(contentsOf:files[0])
                let digest=Data(SHA256.hash(data:published)).lowercaseHex
                guard recovered.sovereignty?.pending?.names==files.map(\.lastPathComponent),
                      recovered.sovereignty?.pending?.digests.first==digest,
                      recovered.sovereignty?.ledger.frames==metadata.ledger.frames,
                      files.dropFirst().allSatisfy({!FileManager.default.fileExists(atPath:$0.path)}) else{exit(18)}
                print("Fresh signed process verified the exact first part, unpublished remainder, pending intent and prior Ledger after SIGKILL")
                return
            }
            let baseline=try scratch.save(state,key:expected.vault,expected:nil,cancel:Cancellation())
            if !interrupt {
                try Sovereignty.publish(fixture,to:files[1],cancel:Cancellation())
            }
            var pending=state
            pending.sovereignty?.pending=ExportIntent(names:files.map(\.lastPathComponent),
                digests:pieces.map{Data(SHA256.hash(data:$0)).lowercaseHex})
            let pendingBytes=try CryptoBridge.seal(pending,key:expected.vault)
            let finalized=try CryptoBridge.seal(state,key:expected.vault)
            if interrupt {
                try scratch.exclusive {try scratch.replaceLocked(pendingBytes,expected:baseline,cancel:Cancellation())}
                try Sovereignty.publish(pieces[0],to:files[0],cancel:Cancellation())
                print("Terminating signed probe after durable intent and first encrypted part")
                fflush(stdout)
                kill(getpid(),SIGKILL)
                exit(19)
            }
            do {
                _=try Sovereignty.publishExport(pieces,to:files,store:scratch,pending:pendingBytes,
                                                final:finalized,expected:baseline,cancel:Cancellation())
                exit(14)
            } catch AppFailure.exportPublication(let confirmed,let unconfirmed) {
                guard confirmed==[files[0].lastPathComponent],unconfirmed==files[1].lastPathComponent else{exit(15)}
            }
            let current=try CryptoBridge.open(scratch.read() ?? Data(),key:expected.vault)
            let first=try Data(contentsOf:files[0])
            let conflict=try Data(contentsOf:files[1])
            guard current.sovereignty?.pending?.digests==pending.sovereignty?.pending?.digests,
                  current.sovereignty?.ledger.frames==metadata.ledger.frames,
                  first==pieces[0],conflict==fixture,!FileManager.default.fileExists(atPath:files[2].path) else{exit(16)}
            print("Signed partial export: exact file states, persistent pending intent and prior Ledger preserved")
            return
        }
        if CommandLine.arguments.contains("--restore-audit") {
            let parent=store.directory.deletingLastPathComponent()
            let slots=["Autarke-M5-Fictional-Acceptance","Autarke-QA-whole","Autarke-QA-ab","Autarke-QA-ac","Autarke-QA-bc"]
            let resource=Bundle.main.url(forResource:"qa-whole",withExtension:"autarke")!
            let verified=try Sovereignty.openBackup(Data(contentsOf:resource),phrase:fromFixture)
            let encoder=JSONEncoder()
            encoder.outputFormatting=[.sortedKeys]
            let expectedVault=try encoder.encode(verified.vault)
            var seen=Set<String>()
            for slot in slots {
                let restored=VaultStore(directory:parent.appendingPathComponent(slot))
                guard let input=try restored.read(), input[9]==2 else{exit(10)}
                var opened=try CryptoBridge.open(input,key:expected.vault)
                guard let publicState=opened.sovereignty,
                      seen.insert(String(publicState.certificate.prefix(64))).inserted,
                      publicState.ledger.frames==verified.ledger?.frames else{exit(11)}
                opened.sovereignty=nil
                guard try encoder.encode(opened)==expectedVault else{exit(12)}
                print("\(slot): all records and history match, a different certified device public key")
            }
            return
        }
        if CommandLine.arguments.contains("--cancel-device") {
            let context=LAContext()
            context.touchIDAuthenticationAllowableReuseDuration=0
            defer {context.invalidate()}
            do {
                var value=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké QA: cancel signing-key access")
                value.resetBytes(in:0..<value.count)
                print("Protected read was authorized; cancellation was not observed")
                exit(13)
            } catch AppFailure.keychain(let status) {
                guard status==errSecUserCanceled else {throw AppFailure.keychain(status)}
                print("Signed device access cancelled: OSStatus \(status), no bytes returned")
            }
            return
        }
        if !CommandLine.arguments.contains("--cycle") {return}
        let context=LAContext()
        context.touchIDAuthenticationAllowableReuseDuration=0
        defer{context.invalidate()}
        var live=try chain.readBoth(context:context,reason:"Autarké QA: verify the fictional vault with IP blocked")
        defer{live.clear()}
        guard live.password==expected.password && live.vault==expected.vault else{exit(7)}
        var device=try chain.read(Sovereignty.deviceAccount,context:context,reason:"Autarké QA: real signing key with IP blocked")
        defer{device.resetBytes(in:0..<device.count)}
        print("Signed protected operational and device key retrieval succeeded under IP denial")
        let folder=store.directory.appendingPathComponent("acceptance-artifacts-"+UUID().uuidString)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:false,attributes:[.posixPermissions:0o700])
        let backup=try Sovereignty.makeBackup(state,seed:device,includeLedger:true)
        let whole=folder.appendingPathComponent("whole.autarke")
        try Sovereignty.publish(backup,to:whole,cancel:Cancellation())
        let packed=try CryptoBridge.call(24,backup)
        let size=packed.count/3
        let paths=(0..<3).map{folder.appendingPathComponent("part-\($0+1).autarkepart")}
        let payloads=(0..<3).map{Data(packed[$0*size..<($0+1)*size])}
        _=try Sovereignty.publishAll(payloads,to:paths,cancel:Cancellation())
        for urls in [[whole],[paths[0],paths[1]],[paths[0],paths[2]],[paths[1],paths[2]]] {
            let input=try Sovereignty.container(urls)
            guard input==backup else{exit(8)}
            let restored=try Sovereignty.openBackup(input,phrase:fromFixture)
            guard restored.vault.credentials.map(\.id)==state.credentials.map(\.id),
                  restored.ledger?.frames==metadata.ledger.frames else{exit(9)}
        }
        print("Signed core/Swift cycle under IP denial: whole and three shares published; every pair authenticated, records and Ledger matched")
    }
}
