# Architecture

## M6.1 design boundary · 2026-12-15

The M5 acceptance record is current. The proposed connection is local transport → mutual TLS → bounded frames → authenticated operational state; file ingress skips the live channel but authenticates package and objects. Authority and epoch control, current operational DAG, sovereign Ledger and M5 recovery remain distinct. The proposed encrypted local transaction binds vault, DAG and policy-selected Ledger; portable recovery formats remain unchanged. No new service, storage engine or network permission has been added. [Design](NETWORK_PROTOCOL.md) · [Local transaction proposal](SYNC_EVENT_FORMAT.md#atomicity-and-memory).

## Historical material

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/ARCHITECTURE.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

## Current system and smallest next system

M1 derivation is specified and M2 provides an experimental Rust library/test adapter and an independent Python reference with fixed public vectors: input → validated canonical parameters → derivation → output. No protocol code is shared across implementations; both use established cryptographic libraries. Python uses cryptography HKDF and standard-library HMAC/SHA-256; Rust uses RustCrypto HKDF/HMAC/SHA-256 and bip39. M3 now adds an independent JavaScript/Web Crypto engine embedded with its UI, styles and dictionary in one recovery.html. The separate Python CLI shares parsing/framing helpers with the reference but computes a traceless password-only stream. No ordinary recovery entrypoint invokes trace adapters. There is no service layer, database, event bus or generic plugin framework. See [Testing](TESTING.md) for the narrow evidence and dependency preparation.

## Proposed key lifecycle

| Material | Purpose | Intended persistence |
| --- | --- | --- |
| Mnemonic / entropy / PRK | Establish root and derive sectors | Transient only; never transmitted between devices |
| Password Key | Derive deterministic passwords | Local OS protected operational storage |
| Vault Key | Encrypt local vault | Local OS protected operational storage |
| Sync Key Material | Separate sync domain from other sectors | Exact lifecycle pending; future epochs must be random and not computable from a compromised prior epoch |
| Discovery Key | Private local discovery | OS protected if needed; exposure/linkability and rotation pending |
| Authority Key Material | Derive sovereign certification key | Transient private material; public verification key may persist |
| Backup Key Material | Sovereign backup recipient | Transient private material; public encryption key may persist |
| History Key Material | Sovereign history recipient | Transient private material; public encryption key may persist |
| Device private keys | Installation signing and transport | OS protected; generated independently per installation |

The exact conversions from sector material to asymmetric private keys are not specified. Do not reuse Ed25519 keys as X25519 keys or choose ad hoc conversions. Per-device vault subkeys/wrapping may be justified later to avoid shared nonce domains; not added now.

## Single-device macOS application

SwiftUI interface → narrow Rust core boundary → authenticated local vault and OS key storage. The UI distinguishes derivation identity from descriptive metadata and autofill permission. Biometric unlocking should release operational access without requiring the mnemonic routinely. Candidate persistence is one encrypted local file with atomic replacement, until measured needs justify a database.

Unlocking exposes working plaintext to the process. Locking should discard transient keys and derived passwords where feasible. Concrete APIs are now implemented below. Actual Keychain controls/cloud exclusions and the authenticated lifecycle passed the recorded local acceptance; simulated tests remain separately labeled.

## Vault, ledger, synchronization and backup are distinct

Vault: current working state, readable during ordinary use. Ledger: private historical record, proposed encrypted to a sovereign public recipient, signed with authorized device keys and linked to prior records. A device can append using public encryption material without retaining the sovereign reading key. [HPKE](https://www.rfc-editor.org/rfc/rfc9180.html) is a candidate envelope; Base mode alone does not authenticate the writer. Device signatures and trusted public-key binding remain necessary.

Synchronization transfers authorized operations between devices; it is not automatically a sovereign archive or backup. A backup is a portable recovery artifact and must be restorable independently. Separate recipients and keys are needed wherever permissions differ. Same-process malware can still copy plaintext or invoke available operational keys.

Ledger events should cover create, edit, rotate, domain/user changes, delete, export, device authorization and revocation, with the historical derivation parameters required for recovery. Seeds, clipboard contents and plaintext deterministic passwords are excluded. Deletion versus an append-only archive needs a reviewed retention/key-destruction policy; no immutable ledger is promised.

## Future integrations

Native browser extensions keep no seed, Password Key or Vault Key. A narrow, authenticated local native-messaging channel requests a concrete credential with explicit origin authorization. Domain equivalence for generation must never imply autofill permission. No local HTTP server is justified now.

Migration keeps two identities temporarily and tracks pending/completed manual service-password changes. No website automation initially. iOS/Android native clients and evaluation of Tauri for Windows/Linux follow macOS. Networking, event sourcing and DAGs remain deferred designs in [Network](NETWORK.md), not dependencies of the core milestone.

## M4 concrete architecture and verified boundary

`apps/macos/Sources` contains SwiftUI, AppModel/Codable state, VaultStore, KeychainStore, IdentityTransactions and CryptoBridge. `core/src/runtime.rs` owns validation/crypto/generation through seven bounded C operations. Flow: UI → in-process Rust → native Keychain/atomic file → UI. One encrypted file and two Keychain accounts cover current single-device needs; no service layer, database, network or generic event infrastructure.

KeyCustodian is a narrow seam for partial-failure tests; production always instantiates the actual KeychainStore. There is no selectable mock backend. TESTING fixture injection/capture app are excluded from Autarke.app. The separately signed acceptance probe uses real services and the same effective entitlements; it outputs no operational keys/plaintext state.

Session cancellation/generation guards background results; lock drops decrypted state, keys and contexts. Only preferences are outside ciphertext. Operational previous derivation parameters stay inside it; sovereign append-without-read history and portable backup remain M5. [Exact format](VAULT_FORMAT.md), [build](MACOS_BUILD.md), [actual evidence](M4_ACCEPTANCE.md).

## M5 sovereignty

Swift manages system authentication, file selection and transactions. The Rust sovereign feature owns portable cryptography and version-2 local vault validation. Python independently implements portable verification and recovery. Credential updates and required ledger events share a single atomic local commit. External export uses a durable local intent followed by publication and finalization. If publication spans multiple files, reconcile against the recorded digests or authorize an interruption with the seed. [Transaction and format details](SOVEREIGN_BACKUP_FORMAT.md).
