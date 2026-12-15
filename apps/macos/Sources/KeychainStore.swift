import Foundation
import Security
import LocalAuthentication

protocol KeyCustodian {
    func add(_ account:String,data:Data) throws
    func read(_ account:String,context:LAContext,reason:String) throws ->Data
    func exists(_ account:String) throws ->Bool
    func delete(_ account:String) throws
}
final class KeychainStore:KeyCustodian {
    let service:String
    #if AUTARKE_QA
    init(service:String="org.autarkeproject.autarke.qa."+FictionalInstallation.slot){self.service=service}
    #elseif SOVEREIGN_QA
    init(service:String="org.autarkeproject.autarke.m5-fictional-acceptance"){self.service=service}
    #else
    init(service:String="org.autarkeproject.autarke"){self.service=service}
    #endif
    // macOS embeds provisioning profiles in Contents, not Contents/Resources.
    // Presence is only a preflight: code signing and SecItem enforce authorization.
    static var hasProfile:Bool {FileManager.default.fileExists(atPath:Bundle.main.bundleURL.appendingPathComponent("Contents/embedded.provisionprofile").path)}
    private func query(_ account:String)->[String:Any] {
        [kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:service,kSecAttrAccount as String:account,kSecUseDataProtectionKeychain as String:true,kSecAttrSynchronizable as String:false]
    }
    static func approvedAccessControl() throws ->SecAccessControl {
        var error:Unmanaged<CFError>?
        guard let access=SecAccessControlCreateWithFlags(nil,kSecAttrAccessibleWhenUnlockedThisDeviceOnly,.userPresence,&error) else{throw AppFailure.keychain(errSecParam)}
        return access
    }
    func add(_ account:String,data:Data) throws {
        guard data.count==32 else{throw AppFailure.crypto(1)}
        var q=query(account);q[kSecAttrAccessControl as String]=try Self.approvedAccessControl();q[kSecValueData as String]=data
        let code=SecItemAdd(q as CFDictionary,nil);guard code==errSecSuccess else{throw AppFailure.keychain(code)}
    }
    func read(_ account:String,context:LAContext,reason:String) throws ->Data {
        context.localizedReason=reason
        var q=query(account);q[kSecReturnAttributes as String]=true;q[kSecUseAuthenticationContext as String]=context
        var metadata:CFTypeRef?
        let metadataStatus=SecItemCopyMatching(q as CFDictionary,&metadata)
        guard metadataStatus==errSecSuccess,let attributes=metadata as? [String:Any],let access=attributes[kSecAttrAccessControl as String] else{throw AppFailure.keychain(metadataStatus==errSecSuccess ? errSecAuthFailed:metadataStatus)}
        // SecAccessControl is opaque: a persisted object is not CFEqual to a newly
        // constructed one even when both describe the approved policy. Do not use
        // object equality or debug descriptions as a policy parser. Validate public
        // attributes and let SecItem enforce the stored userPresence ACL on retrieval.
        guard CFGetTypeID(access as CFTypeRef)==SecAccessControlGetTypeID(),
              (attributes[kSecAttrAccessible as String] as? String)==(kSecAttrAccessibleWhenUnlockedThisDeviceOnly as String),
              (attributes[kSecAttrSynchronizable as String] as? NSNumber)?.boolValue==false
        else{throw AppFailure.keychain(errSecAuthFailed)}
        q.removeValue(forKey:kSecReturnAttributes as String);q[kSecReturnData as String]=true
        var result:CFTypeRef?;let code=SecItemCopyMatching(q as CFDictionary,&result)
        guard code==errSecSuccess,let data=result as? Data,data.count==32 else{throw AppFailure.keychain(code==errSecSuccess ? errSecDecode:code)};return data
    }
    func exists(_ account:String) throws ->Bool {
        var q=query(account);q[kSecReturnAttributes as String]=true
        let context=LAContext();context.interactionNotAllowed=true;q[kSecUseAuthenticationContext as String]=context
        let code=SecItemCopyMatching(q as CFDictionary,nil)
        if code==errSecItemNotFound{return false}
        if code==errSecSuccess || code==errSecInteractionNotAllowed || code==errSecAuthFailed{return true}
        throw AppFailure.keychain(code)
    }
    func readBoth(context:LAContext,reason:String) throws ->OperationalKeys {
        var password=try read("password",context:context,reason:reason)
        do {return OperationalKeys(password:password,vault:try read("vault",context:context,reason:reason))}
        catch {password.resetBytes(in:0..<password.count);throw error}
    }
    func delete(_ account:String) throws {
        let code=SecItemDelete(query(account) as CFDictionary)
        guard code==errSecSuccess || code==errSecItemNotFound else{throw AppFailure.keychain(code)}
    }
}
