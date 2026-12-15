import Foundation
import AppKit
import LocalAuthentication
import Security
import Darwin

struct CheckFailure:Error {let name:String}
func check(_ value:Bool,_ name:String)throws{if !value{throw CheckFailure(name:name)};print("PASS",name)}
func rejects(_ name:String,_ block:()throws->Void)throws{do{try block();throw CheckFailure(name:name)}catch is CheckFailure{throw CheckFailure(name:name)}catch{print("PASS",name)}}
final class SimulatedCustodian:KeyCustodian {
    var items:[String:Data]=[:]
    var failAdd:String?
    var failDelete:String?
    func exists(_ account:String)throws->Bool{items[account] != nil}
    func add(_ account:String,data:Data)throws{if account==failAdd{throw AppFailure.keychain(errSecNotAvailable)};if items[account] != nil{throw AppFailure.keychain(errSecDuplicateItem)};items[account]=data}
    func read(_ account:String,context:LAContext,reason:String)throws->Data{guard let data=items[account] else{throw AppFailure.keychain(errSecItemNotFound)};return data}
    func delete(_ account:String)throws{if account==failDelete{throw AppFailure.keychain(errSecNotAvailable)};items.removeValue(forKey:account)}
}
@main struct NativeTests {
    @MainActor static func wait(_ model:AppModel) async throws {for _ in 0..<200{if !model.busy{return};try await Task.sleep(nanoseconds:10_000_000)};throw CheckFailure(name:"async timeout")}
    @MainActor static func main() async {
        if CommandLine.arguments.count==3 && CommandLine.arguments[1]=="--try-lock" {
            do{try VaultStore(directory:URL(fileURLWithPath:CommandLine.arguments[2])).exclusive{};exit(0)}catch{exit(7)}
        }
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent("autarke-m4-tests-"+UUID().uuidString,isDirectory:true)
        defer{try? FileManager.default.removeItem(at:folder)}
        do {
            let store=VaultStore(directory:folder);let token=Cancellation();let key=Data(repeating:0x11,count:32)
            let state=VaultState();let first=try store.save(state,key:key,expected:nil,cancel:token)
            try check(try CryptoBridge.open(first,key:key).identityID==state.identityID,"native FFI encrypted roundtrip")
            try check((try FileManager.default.attributesOfItem(atPath:store.file.path)[.posixPermissions] as? NSNumber)?.intValue==0o600,"vault permissions 0600")
            let second=try store.save(state,key:key,expected:first,cancel:token)
            try check(first.subdata(in:16..<48) != second.subdata(in:16..<48) && first.subdata(in:48..<60) != second.subdata(in:48..<60),"fresh salt and nonce")
            try rejects("stale writer rejected"){_ = try store.save(state,key:key,expected:first,cancel:token)}
            for fault in [VaultStore.Fault.duringWrite,.beforeRename]{try rejects("injected interrupted write preserves old vault"){try store.exclusive{try store.replaceLocked(first,expected:second,cancel:token,fault:fault)}};try check(try store.read()==second,"old ciphertext intact after interruption")}
            try rejects("post-rename uncertain commit reported"){try store.exclusive{try store.replaceLocked(first,expected:second,cancel:token,fault:.afterRename)}}
            try check(try CryptoBridge.open(store.read()!,key:key).identityID==state.identityID,"uncertain commit contains complete authenticated state")
            try store.exclusive {
                let child=Process();child.executableURL=URL(fileURLWithPath:CommandLine.arguments[0]);child.arguments=["--try-lock",folder.path];child.standardOutput=FileHandle.nullDevice;child.standardError=FileHandle.nullDevice;try child.run();child.waitUntilExit();try check(child.terminationStatus==7,"real second-process flock exclusion")
            }
            let cancelled=Cancellation();cancelled.cancel();try rejects("cancelled write rejected"){_ = try store.save(state,key:key,expected:first,cancel:cancelled)}
            let symlinkFolder=folder.appendingPathComponent("symlink");let unsafe=VaultStore(directory:symlinkFolder);try unsafe.ensureDirectory();try FileManager.default.createSymbolicLink(at:unsafe.file,withDestinationURL:store.file);try rejects("vault symlink refused"){_ = try unsafe.read()}
            let fifoStore=VaultStore(directory:folder.appendingPathComponent("fifo"));try fifoStore.ensureDirectory()
            guard mkfifo(fifoStore.file.path,0o600)==0 else{throw CheckFailure(name:"create FIFO fixture")}
            try rejects("nonregular FIFO vault refused without blocking"){_ = try fifoStore.read()}
            var corrupt=first;corrupt[corrupt.count-1]^=1;try rejects("native wrong tag rejected"){_ = try CryptoBridge.open(corrupt,key:key)}
            let phrase=String(repeating:"abandon ",count:23)+"art"
            let partial=VaultStore(directory:folder.appendingPathComponent("partial"));let mock=SimulatedCustodian();mock.failAdd="vault"
            try rejects("SIMULATED second Keychain add failure rolls back new first key"){_ = try IdentityTransactions.establish(phrase:phrase,restoring:true,allowEmpty:true,store:partial,chain:mock,context:LAContext(),reason:"fictional test",cancel:Cancellation())}
            try check(mock.items.isEmpty && !partial.hasFileEntry,"SIMULATED no orphan key or vault after add failure")
            mock.failDelete="password"
            try rejects("SIMULATED failed cleanup is surfaced"){_ = try IdentityTransactions.establish(phrase:phrase,restoring:true,allowEmpty:true,store:partial,chain:mock,context:LAContext(),reason:"fictional test",cancel:Cancellation())}
            try check(mock.items["password"] != nil && !partial.hasFileEntry,"SIMULATED partial key state preserved for repair")
            mock.failAdd=nil;mock.failDelete=nil
            let established=try IdentityTransactions.establish(phrase:phrase,restoring:true,allowEmpty:true,store:partial,chain:mock,context:LAContext(),reason:"fictional test",cancel:Cancellation())
            try check(mock.items.count==2 && partial.hasFileEntry,"SIMULATED authorized restoration repairs missing key and creates vault")
            let snapshot=try partial.read()
            let wrong=String(repeating:"zoo ",count:23)+"vote"
            try rejects("wrong seed never replaces existing vault"){_ = try IdentityTransactions.establish(phrase:wrong,restoring:true,allowEmpty:true,store:partial,chain:mock,context:LAContext(),reason:"fictional test",cancel:Cancellation())}
            try check(try partial.read()==snapshot,"existing encrypted file unchanged after wrong seed")
            let noFile=VaultStore(directory:folder.appendingPathComponent("no-authorization"))
            try rejects("empty-vault creation needs explicit authorization"){_ = try IdentityTransactions.establish(phrase:phrase,restoring:true,allowEmpty:false,store:noFile,chain:SimulatedCustodian(),context:LAContext(),reason:"fictional test",cancel:Cancellation())}
            let model=AppModel(store:partial);model.installFictionalState(established.0,keys:established.2,ciphertext:established.1)
            let params=Derivation(originalDomain:"example.test",domain:"example.test",username:"fictional-user")
            var credential=Credential(title:"Fictional deterministic credential",derivation:params)
            model.saveCredential(credential);try await wait(model)
            try check(model.vault?.credentials.count==1,"save deterministic record")
            let oldPassword=try CryptoBridge.password(params,key:established.2.password)
            var composed=params;composed.username="é";var decomposed=params;decomposed.username="e\u{0301}"
            try check(ExactText(string:composed.username) != ExactText(string:decomposed.username),"SwiftUI text state preserves exact UTF8 changes")
            try check(composed != decomposed,"Swift derivation equality uses exact UTF8")
            try check(try CryptoBridge.password(composed,key:established.2.password) != CryptoBridge.password(decomposed,key:established.2.password),"native Unicode forms preserve distinct v1 passwords")

            model.mutate(credential.id){$0.title="Changed descriptive title";$0.url="https://other.example.test";$0.displayUsername="descriptive-only"};try await wait(model)
            try check(try CryptoBridge.password(model.vault!.credentials[0].derivation!,key:established.2.password)==oldPassword,"descriptive edits preserve deterministic password")
            try check(model.duplicate(params),"duplicate tuple detected")
            var next=params;next.revision=2
            _ = try CryptoBridge.password(next,key:established.2.password)
            try check(model.vault!.credentials[0].derivation!.revision==1,"candidate generation/cancel leaves active revision unchanged")
            credential=model.vault!.credentials[0];credential.history.append(params);credential.derivation=next;model.saveCredential(credential);try await wait(model)
            try check(model.vault!.credentials[0].history.count==1 && model.vault!.credentials[0].derivation!.revision==2,"confirmed revision retains previous parameters")
            model.mutate(credential.id){$0.deletedAt=max($0.createdAt,UInt64(Date().timeIntervalSince1970))};try await wait(model);try check(model.vault!.credentials[0].deletedAt != nil,"reversible trash")
            model.mutate(credential.id){$0.deletedAt=nil};try await wait(model);try check(model.vault!.credentials[0].deletedAt==nil,"restore from trash")
            let conventional=Credential(title:"Fictional conventional",kind:"conventional",password:"PUBLIC-FICTIONAL-CONVENTIONAL-ONLY-2026!")
            model.saveCredential(conventional);try await wait(model)
            let ciphertext=try partial.read()!;let reopened=try CryptoBridge.open(ciphertext,key:established.2.vault)
            try check(reopened.credentials.count==2 && reopened.credentials.last?.password==conventional.password,"encrypted restart with supplied test keys retains conventional data")
            try check(ciphertext.range(of:Data(phrase.utf8))==nil && ciphertext.range(of:Data(oldPassword.utf8))==nil && ciphertext.range(of:Data(conventional.password!.utf8))==nil,"no seed or passwords in persisted ciphertext")
            model.selection=credential.id;model.obtain(model.vault!.credentials[0]);model.lock();try await Task.sleep(nanoseconds:80_000_000)
            try check(!model.unlocked && model.vault==nil && model.shownPassword.isEmpty,"lock discards state and ignores stale asynchronous output")
            model.installFictionalState(reopened,keys:established.2,ciphertext:ciphertext)
            model.mutate(credential.id){$0.favorite=true};try await wait(model)
            try check(model.vault?.credentials.first?.favorite==true,"new session can persist after prior lock cancellation")
            model.preferences.idleSeconds=1
            try await Task.sleep(nanoseconds:2_100_000_000);try check(!model.unlocked,"SIMULATED short inactivity timer locks")
            let clipboard=ClipboardGuard();clipboard.copy("PUBLIC-FICTIONAL-CLIPBOARD",seconds:1)
            try await Task.sleep(nanoseconds:1_200_000_000);try check(NSPasteboard.general.string(forType:.string)==nil,"real clipboard timer clears own value")
            clipboard.copy("PUBLIC-APP-VALUE",seconds:30);NSPasteboard.general.clearContents();NSPasteboard.general.setString("PUBLIC-OTHER-APP-VALUE",forType:.string);clipboard.clearIfOwned();try check(NSPasteboard.general.string(forType:.string)=="PUBLIC-OTHER-APP-VALUE","clipboard replacement is not overwritten");NSPasteboard.general.clearContents()
            let expected=try KeychainStore.approvedAccessControl();let same=try KeychainStore.approvedAccessControl();var controlError:Unmanaged<CFError>?;let weak=SecAccessControlCreateWithFlags(nil,kSecAttrAccessibleWhenUnlockedThisDeviceOnly,[],&controlError)!
            try check(CFEqual(expected,same) && !CFEqual(expected,weak),"access-control objects distinguish userPresence from unprotected")
            let probe=KeychainStore(service:"org.autarkeproject.autarke.test."+UUID().uuidString)
            do {try probe.add("password",data:Data(repeating:0x42,count:32));let context=LAContext();context.interactionNotAllowed=true;try rejects("real protected Keychain silent read refused"){_ = try probe.read("password",context:context,reason:"fictional test")};try probe.delete("password")}
            catch AppFailure.keychain(let status){print("Unsigned DP Keychain negative control (signed acceptance is separate); observed OS status",status)}
            print("Native filesystem/FFI/state suites completed. Simulated Keychain tests do not establish OS authentication.")
        }catch {print("FAIL native suite:",error);exit(1)}
    }
}
