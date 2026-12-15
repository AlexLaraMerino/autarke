import Foundation
import LocalAuthentication

// One test seam is needed to reproduce failures across two nontransactional stores.
// The application always supplies KeychainStore; simulated custodians exist only in tests.
enum IdentityTransactions {
    static func establish(phrase:String,restoring:Bool,allowEmpty:Bool,store:VaultStore,chain:KeyCustodian,context:LAContext,reason:String,cancel:Cancellation)throws ->(VaultState,Data,OperationalKeys) {
        var operational=try CryptoBridge.keys(phrase)
        do {
            let result:(VaultState,Data)=try store.exclusive {
                let existing=try store.read()
                #if SOVEREIGN
                if existing==nil {
                    let stage=VaultStore(directory:store.directory,fileName:"restore.pending")
                    if stage.hasFileEntry {throw AppFailure.enrollmentNeedsResume}
                    if try chain.exists(Sovereignty.deviceAccount) {throw AppFailure.enrollmentUnbound}
                }
                #endif
                guard existing != nil || allowEmpty else{throw AppFailure.storage("empty_vault_authorization")}
                if !restoring {
                    if existing != nil {throw AppFailure.storage("existing_identity")}
                    let hasPassword=try chain.exists("password")
                    let hasVault=try chain.exists("vault")
                    if hasPassword || hasVault {throw AppFailure.storage("existing_identity")}
                }
                let state=try existing.map{try CryptoBridge.open($0,key:operational.vault)} ?? VaultState()
                var added:[String]=[]
                do {
                    for (account,data) in [("password",operational.password),("vault",operational.vault)] {
                        try cancel.check()
                        if try chain.exists(account) {
                            var old=try chain.read(account,context:context,reason:reason);defer{old.resetBytes(in:0..<old.count)}
                            guard old==data else{throw AppFailure.storage("inconsistent_keys")}
                        }else{try chain.add(account,data:data);added.append(account)}
                    }
                    try cancel.check()
                    if let file=existing{return(state,file)}
                    let encrypted=try CryptoBridge.seal(state,key:operational.vault)
                    try store.replaceLocked(encrypted,expected:nil,cancel:cancel)
                    return(state,encrypted)
                }catch{
                    if !store.hasFileEntry {for account in added {do{try chain.delete(account)}catch{throw AppFailure.storage("partial_keychain_cleanup")}}}
                    throw error
                }
            }
            try cancel.check();return(result.0,result.1,operational)
        }catch{operational.clear();throw error}
    }
}
