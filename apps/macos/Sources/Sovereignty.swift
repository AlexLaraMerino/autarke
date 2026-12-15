#if SOVEREIGN
import Foundation
import LocalAuthentication
import CryptoKit
import Darwin

struct SovereignSchedule: Codable {
    var folder: Data
    var intervalHours: Int
    var lastSuccess: UInt64?

    func isDue(at now:UInt64) -> Bool {
        guard (1...720).contains(intervalHours) else{return false}
        guard let lastSuccess else{return true}
        return now>=lastSuccess && now-lastSuccess>=UInt64(intervalHours)*3600
    }
}

struct SovereignLedger: Codable, Equatable {
    var anchor: String?
    var frames: [String] = []
}

struct ExportIntent: Codable {
    var names: [String]
    var digests: [String]

    func inspect(_ paths:[URL],cancel:Cancellation)throws -> ExportInspection {
        var missing=Array(digests.indices)
        var rejected:[String]=[]
        for path in paths {
            try cancel.check()
            let bytes=try? Sovereignty.readArtifact(path,max:Sovereignty.maxEnvelope+65)
            let digest=bytes.map{Data(SHA256.hash(data:$0)).lowercaseHex}
            if let index=missing.firstIndex(where:{digests[$0]==digest}) {
                missing.remove(at:index)
            } else {rejected.append(path.lastPathComponent)}
        }
        return ExportInspection(confirmed:names.indices.filter{!missing.contains($0)}.map{names[$0]},
                                missing:missing.map{names[$0]},rejected:rejected)
    }
}

struct ExportInspection {
    let confirmed:[String]
    let missing:[String]
    let rejected:[String]
    var complete:Bool {missing.isEmpty && rejected.isEmpty}
}

struct SovereignState: Codable {
    var manifest: String
    var certificate: String
    var policy = "off"
    var ledger = SovereignLedger()
    var retentionDays:Int?
    var pending: ExportIntent?
}

struct SovereigntyCapacity {
    static let vaultLimit = 16 * 1024 * 1024
    static let historyLimit = 8 * 1024 * 1024
    static let eventLimit = 4096
    let vaultBytes: Int
    let historyBytes: Int
    let events: Int

    init(vaultBytes: Int, ledger: SovereignLedger) {
        self.vaultBytes = vaultBytes
        historyBytes = ledger.frames.reduce(0) { $0 + $1.utf8.count / 2 }
        events = ledger.frames.count
    }

    var usage: Double {
        max(Double(vaultBytes) / Double(Self.vaultLimit),
            Double(historyBytes) / Double(Self.historyLimit),
            Double(events) / Double(Self.eventLimit))
    }

    var exceedsLimit: Bool { usage > 1 }
}

struct ExtendedVault: Codable {
    var vault: VaultState
    var manifest: String
    var certificate: String
    var policy: String
    var ledger: SovereignLedger
    var pending: ExportIntent?
    var retentionDays:Int?

    init(_ state: VaultState, sovereignty: SovereignState) {
        var baseline = state
        baseline.sovereignty = nil
        vault = baseline
        manifest = sovereignty.manifest
        certificate = sovereignty.certificate
        policy = sovereignty.policy
        ledger = sovereignty.ledger
        pending = sovereignty.pending
        retentionDays = sovereignty.retentionDays
    }

    var state: VaultState {
        var result = vault
        result.sovereignty = SovereignState(manifest: manifest, certificate: certificate,
                                           policy: policy, ledger: ledger, retentionDays: retentionDays, pending: pending)
        return result
    }
}

struct PortableBackup: Codable {
    var created: UInt64
    var reference: String
    var vault: VaultState
    var ledger: SovereignLedger?

    enum CodingKeys: String, CodingKey { case created, reference, vault, ledger }
    func encode(to encoder: Encoder) throws {
        var fields = encoder.container(keyedBy: CodingKeys.self)
        try fields.encode(created, forKey: .created)
        try fields.encode(reference, forKey: .reference)
        try fields.encode(vault, forKey: .vault)
        try fields.encode(ledger, forKey: .ledger)
    }
}

extension Data {
    var lowercaseHex: String { map { String(format: "%02x", $0) }.joined() }
    init(sovereignHex hex: String) throws {
        let bytes = Array(hex.utf8)
        guard bytes.count.isMultiple(of: 2), bytes.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }) else {
            throw AppFailure.crypto(1)
        }
        func digit(_ b: UInt8) -> UInt8 { b < 58 ? b-48 : b-87 }
        self = Data(capacity: bytes.count/2)
        for i in stride(from: 0, to: bytes.count, by: 2) { append(digit(bytes[i])*16 + digit(bytes[i+1])) }
    }
}

enum Sovereignty {
    static let maxEnvelope = 64*1024*1024 + 70
    static let deviceAccount = "sovereign-device"

    static func enrollment(_ phrase: String) throws -> (SovereignState, Data) {
        var bytes = Data(phrase.utf8)
        defer { bytes.resetBytes(in: 0..<bytes.count) }
        var result = try CryptoBridge.call(21, bytes)
        defer { result.resetBytes(in: 0..<result.count) }
        guard result.count == 305 else { throw AppFailure.crypto(1) }
        let state = SovereignState(manifest: Data(result.prefix(160)).lowercaseHex,
                                   certificate: Data(result[160..<273]).lowercaseHex)
        return (state, Data(result.suffix(32)))
    }

    static func publicManifest(_ phrase: String) throws -> Data {
        var bytes = Data(phrase.utf8)
        defer { bytes.resetBytes(in: 0..<bytes.count) }
        return try CryptoBridge.call(20, bytes)
    }

    static func verify(_ phrase: String, against metadata: SovereignState) throws {
        let expected = try Data(sovereignHex: metadata.manifest)
        guard try publicManifest(phrase) == expected else { throw AppFailure.crypto(1) }
    }

    static func makeBackup(_ state: VaultState, seed: Data, includeLedger: Bool) throws -> Data {
        guard let metadata = state.sovereignty else { throw AppFailure.crypto(1) }
        var vault = state
        vault.sovereignty = nil
        let reference = UUID().uuidString.lowercased().replacingOccurrences(of: "-", with: "")
        let payload = PortableBackup(created: now, reference: reference, vault: vault,
                                     ledger: includeLedger ? metadata.ledger : nil)
        var request = try publicBundle(metadata)
        request.append(try JSONEncoder().encode(payload))
        defer { request.resetBytes(in: 0..<request.count) }
        return try CryptoBridge.call(22, request, key: seed)
    }

    static func container(_ urls:[URL]) throws -> Data {
        guard (1...3).contains(urls.count) else { throw AppFailure.crypto(1) }
        let files=try urls.map {try readArtifact($0,max:maxEnvelope+65)}
        if files.count==1 { return files[0] }
        var request=Data([UInt8(files.count)])
        for file in files {request.append(file)}
        return try CryptoBridge.call(25,request)
    }

    static func openBackup(_ bytes: Data, phrase: String) throws -> PortableBackup {
        var phraseBytes = Data(phrase.utf8)
        defer { phraseBytes.resetBytes(in: 0..<phraseBytes.count) }
        var json = try CryptoBridge.call(23, bytes, key: phraseBytes)
        defer { json.resetBytes(in: 0..<json.count) }
        return try JSONDecoder().decode(PortableBackup.self, from: json)
    }

    static func append(_ action: String, record: String?, metadata: inout SovereignState, seed: Data) throws {
        let head: Data
        if let frame = metadata.ledger.frames.last {
            head = Data(SHA256.hash(data: try Data(sovereignHex: frame)))
        } else if let anchor = metadata.ledger.anchor {
            head = try Data(sovereignHex: anchor).prefix(32)
        } else {
            head = Data(repeating: 0, count: 32)
        }
        var request = try publicBundle(metadata)
        request.append(try JSONSerialization.data(withJSONObject: ["previous": Array(head), "created": now,
                                                                    "action": action, "record": record as Any? ?? NSNull()]))
        let frame = try CryptoBridge.call(26, request, key: seed)
        metadata.ledger.frames.append(frame.lowercaseHex)
    }

    static func cutPrefix(_ count:Int, ledger:inout SovereignLedger, phrase:Data) throws {
        guard count>0, count<=ledger.frames.count else { throw AppFailure.cancelled }
        let lastRemoved=try Data(sovereignHex:ledger.frames[count-1])
        let predecessor=Data(SHA256.hash(data:lastRemoved))
        ledger.anchor=try CryptoBridge.call(28,predecessor,key:phrase).lowercaseHex
        ledger.frames.removeFirst(count)
    }

    static func compact(_ count:Int,metadata:inout SovereignState,phrase:Data,device:Data)throws {
        try cutPrefix(count,ledger:&metadata.ledger,phrase:phrase)
        try append("compact",record:nil,metadata:&metadata,seed:device)
    }

    static func publicBundle(_ metadata: SovereignState) throws -> Data {
        try Data(sovereignHex: metadata.manifest) + Data(sovereignHex: metadata.certificate)
    }

    static var now: UInt64 { UInt64(max(0, Date().timeIntervalSince1970)) }

    static func readArtifact(_ url: URL, max: Int) throws -> Data {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let fd = Darwin.open(url.path, O_RDONLY | O_NOFOLLOW | O_NONBLOCK)
        guard fd >= 0 else { throw AppFailure.storage("artifact_read") }
        let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        var metadata = stat()
        guard fstat(fd, &metadata) == 0, (metadata.st_mode & S_IFMT) == S_IFREG,
              metadata.st_size > 0, metadata.st_size <= max else { throw AppFailure.storage("artifact_size") }
        let bytes = try handle.read(upToCount: max + 1) ?? Data()
        guard bytes.count == metadata.st_size else { throw AppFailure.storage("artifact_changed") }
        return bytes
    }

    // Create a private sibling, then use an exclusive atomic rename. The old
    // destination is never unlinked, even if a different process wins the race.
    static func publish(_ bytes: Data, to url: URL, cancel: Cancellation) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let directory = url.deletingLastPathComponent()
        let temp = directory.appendingPathComponent(".autarke-\(UUID().uuidString).tmp")
        let fd = Darwin.open(temp.path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { throw AppFailure.storage("export_temporary") }
        let file = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        defer { try? FileManager.default.removeItem(at: temp) }
        try file.write(contentsOf: bytes)
        guard fsync(fd) == 0, fcntl(fd, F_FULLFSYNC) == 0 else { throw AppFailure.storage("export_sync") }
        try cancel.check()
        guard renamex_np(temp.path, url.path, UInt32(RENAME_EXCL)) == 0 else { throw AppFailure.storage("export_exists_or_rename") }
        let parent = Darwin.open(directory.path, O_RDONLY | O_DIRECTORY)
        guard parent >= 0 else { throw AppFailure.storage("export_commit_uncertain") }
        defer { Darwin.close(parent) }
        guard fsync(parent) == 0 else { throw AppFailure.storage("export_commit_uncertain") }
    }

    static func publishAll(_ payloads:[Data],to destinations:[URL],cancel:Cancellation) throws -> [String] {
        guard !destinations.isEmpty, payloads.count==destinations.count else {throw AppFailure.crypto(1)}
        var confirmed:[String]=[]
        for (file,bytes) in zip(destinations,payloads) {
            do { try publish(bytes,to:file,cancel:cancel) }
            catch { throw AppFailure.exportPublication(confirmed:confirmed,unconfirmed:file.lastPathComponent) }
            confirmed.append(file.lastPathComponent)
        }
        return confirmed
    }

    static func publishExport(_ payloads:[Data],to destinations:[URL],store:VaultStore,
                              pending:Data,final:Data,expected:Data?,cancel:Cancellation) throws -> [String] {
        guard !destinations.isEmpty, payloads.count==destinations.count else {throw AppFailure.crypto(1)}
        try store.exclusive {try store.replaceLocked(pending,expected:expected,cancel:cancel)}
        let confirmed=try publishAll(payloads,to:destinations,cancel:cancel)
        do {try store.exclusive {try store.replaceLocked(final,expected:pending,cancel:cancel)}}
        catch {throw AppFailure.exportPublication(confirmed:confirmed,unconfirmed:nil)}
        return confirmed
    }

    static func reconcileExport(_ state:VaultState,expected:Data,paths:[URL],abandonWith phrase:String?,
                                key:Data,store:VaultStore,cancel:Cancellation,
                                signingKey:()throws->Data)throws -> (VaultState,Data) {
        guard var metadata=state.sovereignty,let intent=metadata.pending else {
            throw AppFailure.storage("no_pending_export")
        }
        let action:String
        if let phrase {
            try verify(phrase,against:metadata)
            action="interrupt"
        }else{
            guard try intent.inspect(paths,cancel:cancel).complete else {
                throw AppFailure.storage("export_digests_mismatch")
            }
            action="backup"
        }
        try cancel.check()
        if metadata.policy != "off" || action=="interrupt" {
            var device=try signingKey()
            defer{device.resetBytes(in:0..<device.count)}
            try append(action,record:nil,metadata:&metadata,seed:device)
        }
        metadata.pending=nil
        var next=state
        next.sovereignty=metadata
        return(next,try store.save(next,key:key,expected:expected,cancel:cancel))
    }
}
#endif
