#if SOVEREIGN
import Foundation
import LocalAuthentication
import CryptoKit

enum SovereigntyEnrollment {
    enum Checkpoint: Equatable {
        case accountAdded(String)
        case beforeVaultCommit
    }

    static func complete(state:VaultState,ledger:SovereignLedger,phrase:String,keys:OperationalKeys,
                         expected:Data?,resume:Bool,store:VaultStore,chain:KeyCustodian,
                         context:LAContext,reason:String,cancel:Cancellation,
                         checkpoint:(Checkpoint)throws->Void={_ in})throws -> (VaultState,Data) {
        try store.exclusive {
            let existing=try store.read()
            guard existing==expected, state.sovereignty==nil else {throw AppFailure.storage("existing_vault_changed")}
            if let existing {
                let active=try CryptoBridge.open(existing,key:keys.vault)
                guard active.sovereignty==nil,try sameVault(active,state) else {
                    throw AppFailure.storage("existing_vault_changed")
                }
            }
            let stage=VaultStore(directory:store.directory,fileName:existing==nil ? "restore.pending" : "migration.pending")
            let stagedBytes=try stage.read()
            let hasDevice=try chain.exists(Sovereignty.deviceAccount)
            if hasDevice && stagedBytes==nil {throw AppFailure.enrollmentUnbound}

            let operational=[("password",keys.password),("vault",keys.vault)]
            var missing:[(String,Data)]=[]
            if existing==nil || resume {
                for (account,key) in operational {
                    try cancel.check()
                    if try chain.exists(account) {
                        guard resume else {throw AppFailure.enrollmentNeedsResume}
                        var protected=try chain.read(account,context:context,reason:reason)
                        defer{protected.resetBytes(in:0..<protected.count)}
                        guard protected==key else{throw AppFailure.enrollmentUnbound}
                    } else {missing.append((account,key))}
                }
            }
            guard stagedBytes==nil || resume else {throw AppFailure.enrollmentNeedsResume}

            var candidate=state
            var adoptLatestVault=false
            if let stagedBytes {
                candidate=try CryptoBridge.open(stagedBytes,key:keys.vault)
                guard let metadata=candidate.sovereignty,metadata.policy=="off",
                      metadata.pending==nil,metadata.ledger==ledger,
                      candidate.identityID==state.identityID else{throw AppFailure.enrollmentUnbound}
                try Sovereignty.verify(phrase,against:metadata)
                if try !sameVault(candidate,state) {
                    guard existing != nil else{throw AppFailure.enrollmentUnbound}
                    candidate=state
                    candidate.sovereignty=metadata
                    adoptLatestVault=true
                }
            }

            var newDevice=Data()
            defer{newDevice.resetBytes(in:0..<newDevice.count)}
            let encrypted:Data
            if hasDevice {
                guard let metadata=candidate.sovereignty,let stagedBytes else{throw AppFailure.enrollmentUnbound}
                try cancel.check()
                var protected=try chain.read(Sovereignty.deviceAccount,context:context,reason:reason)
                defer{protected.resetBytes(in:0..<protected.count)}
                let publicKey=try Curve25519.Signing.PrivateKey(rawRepresentation:protected).publicKey.rawRepresentation
                guard publicKey.lowercaseHex==String(metadata.certificate.prefix(64)) else{throw AppFailure.enrollmentUnbound}
                if adoptLatestVault {
                    encrypted=try CryptoBridge.seal(candidate,key:keys.vault)
                    try stage.replaceLocked(encrypted,expected:stagedBytes,cancel:cancel)
                }else{encrypted=stagedBytes}
            } else {
                var metadata:SovereignState
                (metadata,newDevice)=try Sovereignty.enrollment(phrase)
                metadata.ledger=ledger
                candidate.sovereignty=metadata
                encrypted=try CryptoBridge.seal(candidate,key:keys.vault)
                try stage.replaceLocked(encrypted,expected:stagedBytes,cancel:cancel)
            }

            for (account,key) in missing {
                try cancel.check()
                try chain.add(account,data:key)
                try checkpoint(.accountAdded(account))
            }
            if !hasDevice {
                try cancel.check()
                try chain.add(Sovereignty.deviceAccount,data:newDevice)
                try checkpoint(.accountAdded(Sovereignty.deviceAccount))
            }
            try store.replaceLocked(encrypted,expected:existing,cancel:cancel) {try checkpoint(.beforeVaultCommit)}
            // Only an authenticated candidate identical to the just-committed vault is removed.
            if (try? stage.read())==encrypted {try? FileManager.default.removeItem(at:stage.file)}
            return (candidate,encrypted)
        }
    }

    private static func sameVault(_ first:VaultState,_ second:VaultState)throws -> Bool {
        var a=first, b=second
        a.sovereignty=nil
        b.sovereignty=nil
        let encoder=JSONEncoder()
        encoder.outputFormatting=[.sortedKeys]
        return try encoder.encode(a)==encoder.encode(b)
    }
}
#endif
