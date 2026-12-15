import Foundation

// Swift String equality folds canonically equivalent Unicode; v1 requires exact bytes.
struct ExactText:Equatable {
    var string:String
    static func ==(a:ExactText,b:ExactText)->Bool {a.string.utf8.elementsEqual(b.string.utf8)}
}
struct Derivation: Codable, Equatable {
    var protocolID = "autarke/v1"
    var normalization = "domain-v1"
    var originalDomain: String
    var domain: String
    var username: String
    var revision: UInt32 = 1
    var profile = "standard-v1"
    static func ==(a:Derivation,b:Derivation)->Bool {a.protocolID==b.protocolID && a.normalization==b.normalization && a.originalDomain==b.originalDomain && a.domain==b.domain && a.username.utf8.elementsEqual(b.username.utf8) && a.revision==b.revision && a.profile==b.profile}
    enum CodingKeys:String,CodingKey {case protocolID="protocol",normalization,originalDomain="original_domain",domain,username,revision,profile}
}
struct Credential: Codable, Identifiable {
    var id = UUID().uuidString.lowercased()
    var title = ""
    var url = ""
    var displayUsername = ""
    var notes = ""
    var favorite = false
    var kind = "deterministic"
    var createdAt = UInt64(max(0,Date().timeIntervalSince1970))
    var modifiedAt = UInt64(max(0,Date().timeIntervalSince1970))
    var deletedAt:UInt64?
    var derivation:Derivation?
    var history:[Derivation] = []
    var password:String?
    enum CodingKeys:String,CodingKey {case id,title,url,displayUsername="display_username",notes,favorite,kind,createdAt="created_at",modifiedAt="modified_at",deletedAt="deleted_at",derivation,history,password}
    mutating func touch(){modifiedAt=max(createdAt,UInt64(max(0,Date().timeIntervalSince1970)))}
}
struct VaultState:Codable {
    var schema = 1
    var identityID = UUID().uuidString.lowercased()
    var credentials:[Credential] = []
    #if SOVEREIGN
    var sovereignty: SovereignState? = nil
    enum CodingKeys:String,CodingKey {case schema,identityID="identity_id",credentials,sovereignty}
    #else
    enum CodingKeys:String,CodingKey {case schema,identityID="identity_id",credentials}
    #endif
}
struct Preferences:Codable {
    var language = "es"
    var appearance = "system"
    var idleSeconds = 300
    var clipboardSeconds = 30
    #if SOVEREIGN
    var sovereignSchedule:SovereignSchedule? = nil
    #endif
    mutating func validate(){if !["es","en"].contains(language){language="es"};if !["system","dark","light"].contains(appearance){appearance="system"};idleSeconds=max(30,min(3600,idleSeconds));clipboardSeconds=max(10,min(300,clipboardSeconds))}
}
struct OperationalKeys {
    var password:Data
    var vault:Data
    mutating func clear(){password.resetBytes(in:0..<password.count);vault.resetBytes(in:0..<vault.count);password.removeAll();vault.removeAll()}
}
enum AppFailure:Error {
    case crypto(Int32),storage(String),keychain(OSStatus),cancelled,signing,capacity
    case exportPublication(confirmed:[String],unconfirmed:String?)
    case enrollmentNeedsResume,enrollmentUnbound
}
final class Cancellation: @unchecked Sendable {
    private let lock=NSLock();private var value=false
    func cancel(){lock.lock();value=true;lock.unlock()}
    func check() throws {lock.lock();let stopped=value;lock.unlock();if stopped{throw AppFailure.cancelled}}
}
