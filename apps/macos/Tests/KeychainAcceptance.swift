// Real OS acceptance probe. No simulated custodian and no key/secret output.
import Foundation
import Security
import LocalAuthentication
import Darwin

@main struct KeychainAcceptance {
    static func ipDenied(_ family:Int32)->Bool {
        let fd=Darwin.socket(family,SOCK_STREAM,0)
        if fd<0{return errno==EPERM || errno==EACCES}
        defer{Darwin.close(fd)}
        let result:Int32
        if family==AF_INET {
            var address=sockaddr_in();address.sin_len=UInt8(MemoryLayout<sockaddr_in>.size);address.sin_family=sa_family_t(AF_INET);address.sin_port=UInt16(9).bigEndian;address.sin_addr=in_addr(s_addr:inet_addr("127.0.0.1"))
            result=withUnsafePointer(to:&address){$0.withMemoryRebound(to:sockaddr.self,capacity:1){Darwin.connect(fd,$0,socklen_t(MemoryLayout<sockaddr_in>.size))}}
        }else{
            var address=sockaddr_in6();address.sin6_len=UInt8(MemoryLayout<sockaddr_in6>.size);address.sin6_family=sa_family_t(AF_INET6);address.sin6_port=UInt16(9).bigEndian;inet_pton(AF_INET6,"::1",&address.sin6_addr)
            result=withUnsafePointer(to:&address){$0.withMemoryRebound(to:sockaddr.self,capacity:1){Darwin.connect(fd,$0,socklen_t(MemoryLayout<sockaddr_in6>.size))}}
        }
        return result<0 && (errno==EPERM || errno==EACCES)
    }
    static func main() {
        if CommandLine.arguments.contains("--network-denial") {
            let ipv4=ipDenied(AF_INET),ipv6=ipDenied(AF_INET6)
            print("REAL signed App Sandbox IPv4 denied EPERM/EACCES",ipv4,"IPv6 denied EPERM/EACCES",ipv6)
            guard ipv4 && ipv6 else{exit(1)}
            if CommandLine.arguments.count==2{return}
        }
        if CommandLine.arguments.contains("--encrypted-fixture") {
            // Fixed app-owned path only, encrypted bytes to an independent test oracle.
            // No operational key or decrypted state is exported by this probe.
            do {
                guard let bytes=try VaultStore().read(),bytes.starts(with:Data("AUTARKE\0".utf8)) else{exit(2)}
                FileHandle.standardOutput.write(bytes);return
            }catch{fputs("Cannot read app-owned encrypted fixture\n",stderr);exit(1)}
        }
        if CommandLine.arguments.contains("--capabilities") {
            let context=LAContext();var error:NSError?
            let available=context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,error:&error)
            print("REAL biometrics available",available,"Touch ID",context.biometryType == .touchID,"LA error",error?.code ?? 0)
            context.invalidate();return
        }
        if CommandLine.arguments.contains("--audit-files") {
            let store=VaultStore()
            do {
                let directoryAttributes=try FileManager.default.attributesOfItem(atPath:store.directory.path)
                let directoryMode=(directoryAttributes[.posixPermissions] as? NSNumber)?.intValue ?? 0
                guard directoryMode==0o700 else{exit(1)}
                print("REAL app directory mode",String(directoryMode,radix:8))
                let names=try FileManager.default.contentsOfDirectory(atPath:store.directory.path).sorted()
                for name in names {
                    let attributes=try FileManager.default.attributesOfItem(atPath:store.directory.appendingPathComponent(name).path)
                    print("REAL app file",name,"mode",String((attributes[.posixPermissions] as? NSNumber)?.intValue ?? 0,radix:8))
                }
                let data=try Data(contentsOf:store.directory.appendingPathComponent("preferences.json"))
                let preferences=try JSONSerialization.jsonObject(with:data) as! [String:Any]
                guard Set(preferences.keys)==Set(["language","appearance","idleSeconds","clipboardSeconds"]) else{exit(1)}
                print("REAL preferences contain only approved nonsecret fields")
                print("REAL settings language",preferences["language"] ?? "missing","idle",preferences["idleSeconds"] ?? "missing","clipboard",preferences["clipboardSeconds"] ?? "missing")
                return
            }catch{fputs("App-file audit failed\n",stderr);exit(1)}
        }
        if CommandLine.arguments.contains("--protected-read") || CommandLine.arguments.contains("--remove-fixture-vault-key") {
            let context=LAContext();context.localizedReason="Autarké M4: real protected access to a fictional test vault"
            context.touchIDAuthenticationAllowableReuseDuration=0
            let chain=KeychainStore(),store=VaultStore()
            do {
                var keys=try chain.readBoth(context:context,reason:context.localizedReason);defer{keys.clear();context.invalidate()}
                try store.exclusive {
                    guard let blob=try store.read() else{throw AppFailure.storage("missing_vault")}
                    let state=try CryptoBridge.open(blob,key:keys.vault)
                    guard state.credentials.count==2,
                          state.credentials.contains(where:{$0.title=="M4 ficticia determinista"}),
                          state.credentials.contains(where:{$0.title=="M4 convencional ficticia" && $0.password=="PUBLIC-FICTIONAL-ONLY-2026!"})
                    else{throw AppFailure.storage("not_expected_fictional_fixture")}
                    print("REAL protected retrieval and authenticated file reopen: PASS (two verified fictional records)")
                    if CommandLine.arguments.contains("--remove-fixture-vault-key") {
                        guard CommandLine.arguments.contains("--confirm-fictional-fixture"),let phrase=readLine() else{throw AppFailure.cancelled}
                        var expected=try CryptoBridge.keys(phrase);defer{expected.clear()}
                        guard expected.password==keys.password && expected.vault==keys.vault else{throw AppFailure.storage("fixture_root_mismatch")}
                        try chain.delete("vault")
                        print("REAL removed only the verified fictional Vault Key; encrypted file retained")
                    }
                }
                return
            }catch AppFailure.keychain(let status){print("REAL protected access OSStatus",status);exit(1)}
            catch{print("REAL protected fixture operation refused");exit(1)}
        }
        let account=CommandLine.arguments.count>1 ? CommandLine.arguments[1]:"password"
        guard ["password","vault"].contains(account) else{exit(2)}
        let context=LAContext();context.localizedReason="Autarké M4: inspect approved access controls for a fictional test identity";context.interactionNotAllowed = !CommandLine.arguments.contains("--interactive")
        let query:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"org.autarkeproject.autarke",kSecAttrAccount as String:account,kSecUseDataProtectionKeychain as String:true,kSecAttrSynchronizable as String:false,kSecReturnAttributes as String:true,kSecUseAuthenticationContext as String:context]
        var result:CFTypeRef?;let status=SecItemCopyMatching(query as CFDictionary,&result)
        print("REAL metadata",account,"OSStatus",status)
        guard status==errSecSuccess,let attributes=result as? [String:Any] else{exit(1)}
        print("accessible:",attributes[kSecAttrAccessible as String] ?? "missing")
        print("synchronizable:",attributes[kSecAttrSynchronizable as String] ?? "missing")
        print("group:",attributes[kSecAttrAccessGroup as String] ?? "missing")
        if let access=attributes[kSecAttrAccessControl as String] {
            print("ACL type valid:",CFGetTypeID(access as CFTypeRef)==SecAccessControlGetTypeID())
            print("ACL equals approved:",CFEqual(access as CFTypeRef,try! KeychainStore.approvedAccessControl()))
            print("Persisted ACL policy:",String(describing:access))
            print("Constructed ACL policy:",String(describing:try! KeychainStore.approvedAccessControl()))
        }
        let fresh=LAContext();fresh.interactionNotAllowed=true
        var silent=query;silent[kSecUseAuthenticationContext as String]=fresh;silent.removeValue(forKey:kSecReturnAttributes as String);silent[kSecReturnData as String]=true
        var data:CFTypeRef?;let silentStatus=SecItemCopyMatching(silent as CFDictionary,&data)
        print("REAL silent read OSStatus",silentStatus,"data returned",data != nil)
        context.invalidate();fresh.invalidate()
        // Never print or persist data; this tests protected read denial only.
        if var bytes=data as? Data{bytes.resetBytes(in:0..<bytes.count)}
    }
}
