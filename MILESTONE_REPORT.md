# M5 closure validation · 2026-12-14

**M5 remains open.** Signed processes demonstrated attributable Keychain repair after interruption, owner-assisted cancellation and authenticated retry, with the original vault preserved. The disk-image tests cover missing, denied, full and disconnected destinations. The [updated acceptance record](M5_ACCEPTANCE.md) distinguishes signed interactive tests, deterministic process stops, automated checks and the remaining closure gates.

---

# M5 acceptance update · 2026-12-14

**M5 remains open.** The signed QA app produced a whole backup and three matching parts. Independent Python authenticated both under process-level IP denial. Four separate signed installations restored and reopened the whole file and each pair. A signed M4 fixture with two records opened in M5. The phrase for another identity was rejected, and the correct phrase enabled sovereignty. M5 reopened the migrated vault with both records. The signed Ledger accepted all three policies and a seed-authorized cut. Local automatic backup published and its schedule survived relaunch. The signed probe confirmed IP denial, protected device-key retrieval, a real cancellation and a durable partial-export intent. Swift verified near-limit rejection and seed-authorized space recovery. See the [acceptance record](M5_ACCEPTANCE.md) for what still blocks closure, measurements and evidence. The earlier reports follow unchanged.

---

# M5 experimental report · 2026-12-14

[Español](docs/es/MILESTONE_REPORT.md) · [Index](README.md)

**Implemented and partially validated. Experimental acceptance is pending.** M5 adds sovereign backups, fixed 2-of-3 ciphertext distribution and an encrypted, signed ledger. The signed QA app restored a fictional Python backup into an empty isolated installation. Real protected reopening and completed export from that installation still require owner-assisted macOS authentication.

## Specifications and recovery

- [Sovereign Backup format and permissions matrix](SOVEREIGN_BACKUP_FORMAT.md)
- [Distributed Backup format](DISTRIBUTED_BACKUP_FORMAT.md)
- [Ledger format and continuity](LEDGER_FORMAT.md)
- [Independent terminal and macOS recovery](SOVEREIGN_RECOVERY.md)
- [Frozen interoperable public fixture](tests/vectors/sovereign-m5-v1.json) and [RFC 9180 suite vector](tests/vectors/hpke-autarke-base-x25519-chacha.json)
- [Simulated Spanish UI](docs/screenshots/m5-sovereignty-es.png) and [simulated English UI](docs/screenshots/m5-sovereignty-en.png)

## Evidence

| Environment | Result |
| --- | --- |
| Real provisioned macOS | Built and verified the M5 and M5 QA signatures against the development profile. QA used its own vault directory and Keychain service with the provisioned group. The effective grants included App Sandbox, selected file access and app-scoped bookmarks. The app verified a fictional single-file Python fixture, showed its summary, accepted explicit restoration and entered the restored vault. A subsequent export requested protected device-key access. No completed output file or successful protected reopening was observed at report time. |
| Real IP denial, tests without OS Keychain authentication | OS denial probe passed. 17 Rust unit tests, 9 Python interoperability tests, and native Swift filesystem/FFI tests passed. Official HKDF, Ed25519 and HPKE vectors passed. Attempts to decrypt either artifact using the operative keys, device seed and retained public keys as X25519 inputs failed as expected. Both engines verified the frozen fixture. A+B, A+C and B+C reconstructed exactly the same bytes across both engines, with three-part consistency and authenticated recovery. Wrong seed, malformed envelope, altered or duplicated/mixed/truncated parts, invalid versions and indices, chain ordering and expected-head truncation were exercised. |
| Independent fixture and native probes | The richer state fixture exercised conventional and deterministic records, notes, favorites, trash, two prior revisions, exact Unicode, M3 password comparison and history. Device enrollment generated a different public signing key. Swift exercised v1 load, v2 commit, interruptions before and after the atomic rename, and export without overwrite. The whole file and each pair restored into separate empty directories with distinct public device signing keys, using supplied test material without physical Keychain. |
| Independent terminal | Real PTY tests under IP denial for Spanish whole-file verification and English two-part recovery. Phrase input stayed hidden and plaintext appeared only on explicit request. Redirected input and unsupported arguments were rejected without echoing their values. |
| Maximum-size structure check | Rust splits and reconstructs the exact maximum-length synthetic envelope and rejects missing or trailing bytes. The local offline measurement ran in about 14 s with approximately 929 MiB peak RSS for the Python/FFI harness, including two splits, host-side copies and reconstruction. This was a structural test. Full Python interpolation and signed macOS recovery at the maximum remain unmeasured. |
| M1–M4 regression | M2 passed 4,875 cases per implementation. M3 passed 27 frozen vectors, negative cases and local Chromium/WebKit CSP and recovery checks. M4 native and offline suites passed. Their unsigned Keychain control returned -34018 as expected. The M4 real acceptance record below remains the reference for that milestone. |

## Inventory

| Created | Purpose |
| --- | --- |
| `core/src/sovereign.rs`, `reference/python/sovereign.py`, `reference/python/requirements-m5.txt` | Independent cryptographic implementations and pinned Python environment |
| `sovereign_recovery_cli.py` | Bilingual terminal recovery with hidden input and explicit plaintext display |
| `apps/macos/Sources/Sovereignty.swift`, `apps/macos/Sources/SovereigntyView.swift` | Swift format bridge, file operations and sovereignty UI |
| `tools/test_sovereignty.py`, `tests/offline_sovereignty.py`, `tests/test_sovereign.py`, `apps/macos/Tests/SovereigntyTests.swift` | M5 offline orchestration, cross-engine checks and native probes |
| `tests/vectors/hpke-autarke-base-x25519-chacha.json`, `tests/vectors/sovereign-m5-v1.json` | Public suite and cross-language fixtures |
| Four format and recovery documents in both languages and two labeled screenshots | Portable formats, permissions, procedure and UI evidence |

Updated Rust manifests, lockfile, feature registration and runtime glue; Swift state, store, model, UI, Keychain integration and UI capture harness; macOS build and capture tools; English and Spanish specifications, architecture, decisions, security, risks, threat model, roadmap, testing, README, build guide, milestone report and dependency notices. The default macOS build still selects M4. The M1–M4 protocol, approved vectors and M3 HTML and terminal tools retain their existing formats. Dependency terms are recorded in [Third-party notices](THIRD_PARTY_NOTICES.md).

## Pending acceptance and risks

- One upstream-generated gf256 Shamir documentation example uses an invalid module import. The code example failed to compile under rustdoc. The other 23 doctests and the M5 Rust unit tests passed.

- Finish the real signed Keychain exercise for M5, including identity upgrade, protected close/reopen, standard and distributed export, cancellation and lock, scheduled export and external storage. Independently validate the outputs and restore them using each pair in separate clean signed installations.
- Exercise separate injection points for import, device-key add, interrupted compaction, cancellation while a sovereign operation runs, concurrent publication and partial multi-destination export. Existing pre-rename and no-clobber checks cover a subset. Process termination between Keychain and the local commit can leave a protected item that needs explicit repair. Cross-destination export can leave partial files and uses an authenticated local intent to resolve the result when ledger recording is enabled. Filesystems that reject full sync or exclusive rename may refuse export.
- Complete permission and transient-memory checks on the signed production-shaped target. The Python and Swift runtimes can retain temporary copies. A malicious filesystem can roll back or remove encrypted artifacts, and an old authentic backup can omit recent changes. Backup and history freshness need a trusted external reference.
- Ledger retention is capped by the local file size and frame limit. Limited policy needs explicit seed authorization to compact. Scheduled export runs while the app is open and authorized. Full-size Python memory/time and a complete signed offline export and restore path are pending.
- Rust and Python provide the two recovery engines. The M3 browser API already supports its individual recovery primitives, but the M5 HPKE plus Ed25519, Shamir and strict parsing pipeline would need a reviewed vendored library and offline interoperability tests. Sovereign browser recovery remains deferred.

Before M6, finish the outstanding M5 acceptance cases, especially multi-installation recovery and Keychain failure recovery. In a separate M6 design, specify how installations will obtain a trusted head and how certificate revocation, stale state and interruptions will be handled.

---

# Final report — M4 experimental closure

[Español](docs/es/MILESTONE_REPORT.md) · [Index](README.md)

**2026-12-13 — M4 accepted experimentally on the registered Mac.** Real validation took place on 2026-12-11 and 2026-12-13. This closes the authorized local acceptance checklist, using fictional identities/credentials only. It does not authorize real-secret use, publication or M5.

## Result

The developer-signed native application completed creation/restoration, deterministic/conventional management, close/reopen/system authentication and correct encrypted-state recovery. Actual Mac-password and Touch ID access, cancellation, missing-key repair, wrong-seed refusal, manual/inactivity/screen/sleep lock, purge and identity deletion passed. A separate canceled identity-deletion reauthentication returned -128, preserving the exact file and both protected accounts. Owner-assisted physical/VoiceOver checks and direct API/file evidence are distinguished in the [acceptance record](M4_ACCEPTANCE.md).

The original -34018 error is resolved for the properly provisioned signed app. It remains an expected negative control in the unsigned test executable. No weaker Keychain mode was introduced: Data Protection, WhenUnlockedThisDeviceOnly, userPresence and synchronizable=false remain the creation policy. Effective app entitlements are App Sandbox, correct application/team identifiers and one authorized Keychain group, with no network/debug grants.

## Files and technical decisions

| Created for real closure | Purpose |
| --- | --- |
| `apps/macos/Tests/KeychainAcceptance.swift` | Separate real-OS probe: metadata/silent denial, network denial, protected read, fixed app-file audit and guarded fictional missing-key scenario; no key/plaintext-state output |
| `tools/build_keychain_acceptance.py` | Signs the separate probe with production's effective entitlements/profile; no mock or weaker signing mode |
| `M4_ACCEPTANCE.md`, `docs/es/M4_ACCEPTANCE.md` | Detailed real/simulated/owner-assisted evidence and limitations |
| ignored `build/acceptance/` artifacts | Signature/fixture/regression logs, ad hoc independent public-fixture checker and encrypted pre-cleanup QA snapshot |

Modified: `tools/build_macos.py` validates profile validity/platform/device provisioning UDID, selected certificate membership, team, App ID and Keychain rights. `KeychainStore.swift` locates the profile in Contents and replaces unsupported persisted-ACL object equality with public attribute checks and protected retrieval. `Views.swift` adds bilingual accessible text-editor labels. Native/offline test messages now distinguish unsigned negative controls from separately tested signed acceptance. Updated all nine requested document pairs, build/acceptance documentation and both milestone reports; historical M1–M3 reports remain verbatim below the earlier M4 report.

A small C ABI remains the chosen Swift/Rust boundary; trace code stays excluded from production. No database, generic event system, IPC server, weaker key store or M5 component was added. The approved centaur asset remains unavailable; the name/system fonts are retained. Official domain autarkeproject.org remains recorded as acquired 2026-12-10.

## Test results

- **Real OS/UI:** certificate/profile/device/signature/entitlements, actual protected retrieval and restart, password/Touch ID, negative silent access/cancellation, wrong/correct seed and missing-key repair, confirmed renewal/history, generator/cancel, favorites/trash/restore/purge and authenticated identity deletion. Real screen/sleep each observed locked within about 40 seconds, below the 300-second timeout. Defaults restored; native Tab/EN/ES labels checked and owner confirmed limited Spanish VoiceOver review.
- **Automated regression:** 14 Rust tests; 4875 exact Rust/Python cases per implementation; 27 frozen +128 additional three-language derivations; 102 invalid JS/1024 sampler cases; eight recovery tests; actual Chromium/WebKit file/CSP/clipboard suites; 41 native assertions; seven independent vault tests and fifteen reference tests. Relevant native/offline checks repeated after custody correction. No approved expectations changed.
- **Offline:** OS IP-denial harnesses passed. The same-entitlement signed probe separately proved IPv4/IPv6 EPERM/EACCES then retrieved real protected keys and opened the actual file in one process. Python under IP denial independently decrypted app-created ciphertext and agreed with actual UI/Rust/JavaScript. This is process-scoped evidence, not whole-OS disconnection.
- **Explicit simulations:** Keychain partial-add/cleanup fault cases, injected write/RNG failures, supplied-key model state and synthetic stream/counter boundaries. Filesystem locking/permissions and pasteboard tests use actual OS APIs; model simulation does not substitute for the signed authentication evidence.

Toolchain: macOS 27.0.1 arm64, Xcode 27.2 / Swift 6.4.2 (Swift 5 language mode), Rust 1.100.1, Python 3.14.7 / cryptography 51.0.1. Recovery used Chromium 158.0.8127.108 and Playwright WebKit 26.0. Historical limited Safari 27.0.1 and Firefox 146.0.1 startup limitations remain; no new native Safari certification is claimed.

Unchanged SHA-256: recovery HTML `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`; vectors `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

## Problems resolved and remaining limits

Profile presence was incorrectly checked under Resources instead of Contents. Persisted/constructed opaque SecAccessControl objects were not CFEqual despite matching diagnostic descriptions, causing -25293; creation protections stayed unchanged while actual OS enforcement/public attributes replaced that invalid gate. Direct Python container access was denied; a same-permission signed diagnostic provided only encrypted fixture bytes. An externally nested sandbox trapped the signed helper in libsecinit before main; its own App Sandbox stayed enabled for actual signed-process IP-denial testing. A stale generic local confirmation after interruption did not execute against the locked session; it was discarded/restarted.

Memory clearing is best effort across Swift/COW/libraries/OS; no physical-erasure, side-channel or inextractable/Secure-Enclave symmetric-key claim. Bounded log/known-pattern scans do not cover every OS artifact. Clipboard history, screenshots, swap/crash snapshots, authentic rollback and interrupted multi-store changes remain risks. Hardware power loss, OS reboot, older macOS/Intel, exhaustive modal/accessibility behavior and independent review were not established by this milestone. Seed alone cannot recreate conventional passwords/notes/unknown parameters; no sovereign full backup exists.

License/public distribution and original brand asset decisions remain open. Before any separately authorized M5 work, review sovereign recipient/key separation, exact portable format, seed-plus-file recovery and retention/rollback/deletion policy. No M5 implementation was started.

## Delivery state and instructions

[Build/run and completed checklist](MACOS_BUILD.md) gives exact signing/testing commands. Bundle: `build/macos/Autarke.app`, locally developer-signed and sandboxed. The original fictional records/identity were deleted with owner approval; an empty public-fictional identity remains **locked** after the separate cancellation test. Actual settings are Spanish/system appearance/300-second inactivity/30-second clipboard; independent decryption confirmed zero credentials. Do not turn this known test identity into real use. The encrypted QA snapshot remains only under ignored build/acceptance.

Historical [captures](docs/screenshots/m4-credentials-es.png) are explicitly simulated UI fixtures, not proof of OS authentication. Real signed acceptance is documented separately. No signing private key export, Apple credential request, commit, publication, notarization, distribution or external deployment occurred.

---

## Historical reports — retained, not current acceptance status

The following M4 report is dated 2026-12-10; its deferred-Keychain status is superseded by this closure. Its M1–M3 historical reports are preserved.

# Milestone report — M4 Vault & macOS application

[Español](docs/es/MILESTONE_REPORT.md) · [Index](README.md)

2026-12-10 · Experimental, unreleased · Public fictional data only

## Outcome and acceptance

M4 now has a compilable native SwiftUI application linked directly to Rust, encrypted local vault storage, deterministic/conventional credential workflows and bilingual UI. Derivation v1, the 27 approved vectors and the standalone recovery tools remain compatible.

**M4 is not experimentally accepted as complete.** The required real create/restore → close → reopen → system authentication → recovered-state cycle remains unverified. A real Data Protection Keychain probe returned `errSecMissingEntitlement` (-34018). Available local provisioning profiles are for iOS, not this macOS app. The owner explicitly chose to leave real verification pending. No legacy Keychain or weaker access-control fallback was introduced. The ad hoc preview fails closed for identity establishment/unlock. Simulated tests and screenshots are not substitutes for this acceptance criterion.

No real secrets, commits, publication, service deployment or M5 features were used. This is local implementation/test evidence, not an independent audit or a production release.

## Implemented behavior

- CSPRNG-generated read-only 24-word BIP39 identity with confirmation of words 1/12/24; validated restoration, existing-vault authentication before repair, explicit authorization for a new empty vault and partial-state cleanup without overwriting existing files.
- Native Data Protection Keychain implementation requests non-synchronizable, WhenUnlockedThisDeviceOnly/userPresence protection for only Password/Vault keys. LocalAuthentication attaches to key retrieval; identity deletion uses a fresh context. Effective OS behavior is pending.
- Strict versioned authenticated AES-256-GCM file, full HKDF-SHA256 per write, new 32-byte salt/12-byte nonce, bounded UTF-8 JSON, 0700 directory/0600 vault, ciphertext-only temporary files, fsync/F_FULLFSYNC, atomic rename, interprocess flock and stale-write comparison.
- Deterministic and conventional records, local search, notes, favorites, exact derivation details, descriptive edits, staged/confirmed renewal, encrypted previous parameters, reversible trash and confirmed purge. Conventional generator: 8..128 characters, default 24/all groups, rejection sampling and required group composition.
- Manual/model lock, sleep/screen notification hooks, 300-second activity timeout, 30-second clipboard timeout only while still owned, configurable intervals, async session invalidation, masked/revealed/copy workflows and EN/ES with system/light/dark appearance. Actual sleep/screen behavior remains to be tested.
- Brand name/system fonts only: the original approved centaur asset was unavailable and was not redrawn. Official domain remains `autarkeproject.org`, acquired 2026-12-10; no website was deployed.

## Files created and modified

| Created | Purpose |
| --- | --- |
| `core/src/runtime.rs` | Traceless C ABI, operational derivation, strict vault validation/encryption and random generation |
| `apps/macos/Bridge/autarke.h` | Two-function bounded request/result ownership contract |
| `apps/macos/Sources/{AutarkeApp,Views,Models,AppModel,CryptoBridge,KeychainStore,VaultStore,IdentityTransactions}.swift` | Native app, state, OS services and transactions |
| `apps/macos/Tests/{NativeTests,UICapture}.swift` | Native integration/state tests and separate labeled fixture renderer |
| `tests/test_vault.py`, `tests/offline_native.py` | Independent Python/FFI crypto checks and mandatory OS IP-denial harness |
| `tools/{build_macos,test_macos,capture_macos}.py` | Offline build/signing, native verification and local screenshots |
| `VAULT_FORMAT.md`, `docs/es/VAULT_FORMAT.md` | Exact bytes/schema/lifecycle specified before implementation |
| `MACOS_BUILD.md`, `docs/es/MACOS_BUILD.md` | Build/run and deferred real-device acceptance checklist |
| `docs/screenshots/m4-{onboarding-es,credentials-es,settings-en-light}.png` | Actual SwiftUI views with clearly labeled fictional supplied-key sessions |

Modified: `core/Cargo.toml`/`Cargo.lock` add optional established AES-GCM/OS-random/zeroization and serde-derive dependencies plus static/dynamic library outputs; `core/src/lib.rs` and `main.rs` gate diagnostic traces away from the runtime build. `.gitignore` excludes `/build/`. All nine requested documentation pairs, both reports and third-party notices are updated. Historical M1–M3 report evidence remains below. No approved fixture expectations were rewritten.

Local output: `build/macos/Autarke.app` is a sandboxed ad hoc preview, not a fully provisioned functional release. Test binaries and fixture renderer live separately in ignored `build/tests/`.

## Results

| Check | Result and scope |
| --- | --- |
| Rust | 14 tests passed: 8 historical +6 runtime; all 27 vectors and operational keys, malformed/corrupted/truncated containers, wrong keys, RNG failure injection, generator groups/schema |
| Independent vault interoperability | 7 Python/FFI tests passed, including Python HKDF/AESGCM decrypting Rust files and Rust decrypting independently produced Python files; bytewise corruption, authenticated malformed schema, ABI bounds/nulls and group masks |
| Native filesystem/FFI/state | 41 assertions passed: permissions/fresh randomness, real second-process exclusion, stale writes, partial writes and uncertain commits, symlink/FIFO rejection, exact Unicode, descriptive edits, staged parameters, trash/restore, supplied-key reopening, session cancellation and clipboard timers/replacement |
| Simulated Keychain | Explicitly labeled partial-add/cleanup/missing-item repair tests passed; not evidence of system authentication |
| M4 offline | Numeric IP loopback denied with EPERM/EACCES before all native assertions, 7 vault and 15 reference Python tests passed under macOS IP denial; Unix IPC allowed. Actual authenticated app use offline remains unverified. |
| M1/M2 regression | 4875 exact Rust/Python cases per implementation passed again with IP denied |
| M3 regression | 27 fixed +128 additional three-language derivations, 102 invalid JS requests, 1024 sampler cases, 8 recovery Python tests and actual local-file Chromium/WebKit UI/CSP/clipboard suites passed under IP denial |
| Build and UI | Native preview builds/signs locally; three fixture screenshots reviewed in Spanish dark and English light. Text contrast corrected for sidebar labels/icons/selection. Full keyboard/VoiceOver acceptance pending. |
| Real Keychain/auth/session | **Pending by owner choice**, OS probe -34018. No claim for Touch ID/fallback, cancellation, persisted ACL verification, sync/device-only behavior, signed-app restart, real sleep/screen or authenticated identity deletion |

Toolchain: Xcode 27.2 / Swift 6.4.2, Rust 1.100.1, Python 3.14.7 / cryptography 51.0.1, macOS arm64. Chromium 158.0.8127.108 and Playwright WebKit 26.0 were used for regression. The earlier limited Safari 27.0.1 smoke result remains historical; native Safari was not newly retested in M4. Firefox 146.0.1 still has the documented startup environment limitation.

Unchanged SHA-256: recovery HTML `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`; vectors `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

A limited manual smoke test of the actual ad hoc preview also passed: onboarding in EN/ES, read-only masked generated phrase and word-confirmation fields, Tab movement between confirmation fields, cancel/clear, reopening the preview and Command-Shift-L dismissing/clearing restoration input. No identity was established and no Keychain authentication is inferred. Native macOS menu/dialog language follows the OS; product labels and the custom lock command follow the app language. Full keyboard/VoiceOver acceptance remains pending.

## Review findings and decisions

A small C ABI was chosen over UniFFI for seven concrete operations, avoiding generator/runtime dependencies. Inputs are borrowed/bounded; owned result buffers have one zeroizing release, null/error checks and unwind containment. Swift has no duplicate crypto and no child-process/HTTP bridge. `--no-default-features --features runtime --lib` excludes diagnostic interfaces; only two operational sectors are derived. Manual ownership still needs security review.

Swift String equality treats canonically equivalent Unicode as equal. v1 requires exact bytes; Derivation and SwiftUI exact-text state now compare UTF-8, with a regression proving distinct passwords. Renewal candidates carry request/field checks to reject stale results; locking replaces cancellation tokens so a subsequent session works. Nonregular file opens are nonblocking before type validation, preventing FIFO stalls. A committed-but-unsynced outcome is explicitly uncertain rather than reported as an untouched vault. Repeated UI captures use a separate explicit AppKit test window so saved-window restoration cannot silently suppress output.

## Limitations, pending decisions and M5 preparation

Follow the exact [build/run instructions and deferred checklist](MACOS_BUILD.md). Supply a compatible macOS provisioning profile and matching identity before attempting real acceptance; no external developer-account changes were made. Persisted access-control equality may require further investigation on the properly provisioned OS. Do not treat constructed ACL tests as proof.

Best-effort buffer clearing cannot guarantee physical erasure across Swift strings/Data/COW, Rust libraries, OS swap, crash snapshots or clipboard managers. Secrets are process-readable after authorized access; symmetric keys are not claimed inextractable or directly stored in Secure Enclave. Source review/fixture ciphertext scans found no application seed/deterministic-password persistence or runtime secret logging, but do not prove absence from all OS artifacts. Hardware power failure, older macOS/Intel, full accessibility and actual protected-device lifecycle remain unverified. Software fault/RNG injection is explicitly simulated.

GCM does not detect authentic rollback. Keychain/file changes are not a single atomic transaction; recovery may require the seed. Purge cannot erase old copies. A seed alone cannot restore conventional passwords, notes or unknown metadata. No sovereign backup/history, pairing, sync, network, wallet or other M5+ feature is implemented.

Now: keep experimental acceptance open and preserve the current recovery compatibility. Before M5 authorization: review sovereign recipient/key separation, exact portable backup format, seed-plus-file full recovery, conventional-data retention and rollback/deletion policy. Keep P-05, P-07 licensing/distribution, missing official logo asset and independent review open. No real-secret use or public release is authorized.

## Screenshots — fictional UI fixtures

![Spanish onboarding — simulated UI](docs/screenshots/m4-onboarding-es.png)

![Spanish credentials — simulated UI](docs/screenshots/m4-credentials-es.png)

![English light settings — simulated UI](docs/screenshots/m4-settings-en-light.png)

---

# Milestone report — M3 Recovery

[Español](docs/es/MILESTONE_REPORT.md) · [Index](README.md)

Date: 2026-12-10 · Unreleased experiment; public fictional seeds only

## Outcome and scope

Following the owner's provisional acceptance of M1/M2, M3 now provides standalone bilingual `recovery.html` with an independent JavaScript/Web Crypto implementation and a separate interactive traceless Python terminal tool. The derivation protocol is unchanged. Individual-password recovery is implemented locally; no vault recovery, synchronization, history, native application, random credential generation or public release was added. This is local test evidence, not independent security review or authorization to use real secrets.

## Files created

| Files | Purpose |
| --- | --- |
| `recovery.html`, `recovery.html.sha256` | Fully self-contained dark English/Spanish recovery UI and companion checksum |
| `recovery_cli.py` | Bilingual TTY entrypoint, hidden seed/username input and explicit one-time password reveal |
| `recovery/cli_core.py` | Password-only recovery path without diagnostic traces; reuses Python parsing helpers |
| `recovery/engine.js` | Independent protocol implementation using Web Crypto SHA-256, full HKDF and HMAC |
| `recovery/ui.js`, `recovery/style.css`, `recovery/layout.html` | UI source, minimal local styling, translations and static markup |
| `tools/build_recovery.py` | Deterministic bundle, embedded dictionary/license, CSP hashes and checksum generation/check |
| `tests/js_recovery.cjs` | Three-language checks, negative inputs and synthetic stream/counter boundaries |
| `tests/browser_recovery.cjs` | Actual local-file UI, vectors, clipboard, cleanup and enforced CSP tests |
| `tests/test_recovery.py` | Eight recovery/TTY/static-security tests with subcases |
| `tests/offline_recovery.py`, `tests/offline.sb` | OS IP-denial probe and offline suites; only Unix-domain browser IPC permitted |

## Documentation modified

Updated the seven requested documents in English and Spanish: SPECIFICATION.md, ROADMAP.md, DECISIONS.md, SECURITY.md, RISKS.md, TESTING.md and MILESTONE_REPORT.md. Synchronized README.md, ARCHITECTURE.md, THREAT_MODEL.md and THIRD_PARTY_NOTICES.md in both languages to remove outdated M3 status and document entrypoints, boundaries and embedded attribution. Earlier M1/M2 report content is retained below as historical evidence. Existing public vectors and Rust/Python reference code were not changed.

## Interoperability results

- **27/27 fixed vectors:** JavaScript, Rust and Python agree on password and recovery metadata. M3 intentionally returns no intermediate keys. The traceless CLI core separately passes all 27.
- **128 further derivations:** three-language agreement across profiles, ports/www, Unicode/empty/max-length usernames and revision extremes.
- **1024 synthetic sampler cases:** all 256 byte values under each of four profiles, plus complete-candidate rejection, current-stream continuation, exact framing, final-counter exhaustion and completion with the final byte.
- **102 JavaScript negative cases**, plus separators/checksum/Unicode/cancellation and wordlist-integrity checks.
- **8 Python M3 tests with subcases:** real pseudoterminal English reveal and Spanish discard, no echoed mnemonic/username, invalid seed without tracebacks, redirected/secret-argument refusal, no trace-path invocation and static bundle/CSP checks.
- **4875 original Rust/Python cases per implementation** passed again with IP traffic denied. The 15 reference Python tests also passed again.

## Browser and clipboard results

| Environment | Result | Scope |
| --- | --- | --- |
| Chromium / Google Chrome 158.0.8127.108, temporary automation profile | Passed | All 27 vectors through final file:// UI; EN/ES, previews, masking, copying/explicit clipboard overwrite, invalidation, forbidden newline rejection, cleanup/timers and mobile width |
| Playwright WebKit 26.0 | Passed | Same full local-file suite |
| Native Safari 27.0.1 | Limited manual pass | Final artifact, public `root-0-standard-v1`, canonical domain, seed clearing, masked/revealed expected result and explicit cleanup |
| Playwright Firefox 146.0.1 | Could not launch; unverified | Sandbox extension permission and SWGL framebuffer errors followed by timeout; no derivation failure inferred |

Chromium and WebKit reported no application remote requests during ordinary recovery. Clipboard write promises succeeded, followed by explicit overwrite with empty text. No earlier user clipboard content or history was inspected. Full native Safari automation remained disabled; no Safari preference or user browser profile was changed. Native Safari's smoke test was not performed under OS IP denial and is not equivalent to the full automated WebKit result. Firefox needs a working test environment before claiming compatibility.

## CSP and offline results

The final HTML contains a restrictive meta policy allowing only exact SHA-256 script/style hashes; connections, external resources, objects, frames/workers, base URI and forms are denied. In both Chromium and WebKit, actual unauthorized script/style, image, fetch, base and form probes produced the expected CSP violations. Altering script bytes without changing the CSP hash left recovery disabled. The valid hashed application still reproduced the vectors. A meta policy cannot supply frame-ancestors and is not claimed to authenticate the file.

**Final M3 suite passed with IP traffic blocked by macOS.** The harness independently required EPERM/EACCES from a numeric loopback connection before running JavaScript, both reference adapters, real TTY tests and both browser suites. The policy permits Unix-domain sockets required for browser process/profile IPC; IP, including TCP loopback, remains denied. Denying every socket class also passed non-browser tests but prevented Chromium's local singleton IPC, which justified the narrow exception. The scope is tested processes, not the whole operating system or unrelated background services.

The runtime HTML needs no build tools, server or adjacent files. Test setup downloaded Playwright/Firefox/WebKit into local caches. CLI needs the documented Python packages and repository helper/dictionary files. Neither a fresh-machine offline build nor a bundled standalone CLI binary is claimed. Reproduction commands are in [Testing](TESTING.md).

Final HTML SHA-256: `d263e8a63b5e32e66b47b7fe8675c6021acec281afd59c0097fd40579cf03260`. The companion checksum helps compare trusted copies; an attacker can replace both it and the HTML.

## Security review findings and remaining limits

- Browser single-line controls can silently drop pasted line breaks. Domain, username and revision now use textareas styled as single rows so invalid line breaks reach validation and fail. HTML CRLF-to-LF normalization does not change any accepted domain/username and preserves mnemonic separator equivalence.
- Only Password Key is derived in ordinary recovery. JavaScript uses a nonextractable Web Crypto HMAC key; it does not display PRK, other sector keys or traces. Nonextractability is not protection against a malicious page using the key. CLI computes no trace and suppresses input-bearing errors.
- Clear/edit invalidates pending output, seed clears on submit, output starts masked, visible output re-masks after 30 seconds, fields clear on hidden/pagehide/restore events or two minutes idle. Tests verify visible/DOM behavior, not physical erasure.
- Immutable strings, native CryptoKeys, browser/terminal/OS memory, clipboard managers, screenshots, extensions, input methods, swap, crashes and recordings remain outside guaranteed control. Seed entry is visible in HTML. Once terminal output is explicitly revealed, scrollback can retain it. CLI responses must be single lines; flushing pending input is best effort.
- CSP limits this file's behavior but cannot authenticate a whole malicious replacement. Wordlist hashes and a checksum from the same untrusted source do not solve provenance. Trusted signing/distribution, independent review and own-code licenses remain unresolved.

## Official domain and pending decisions

Recorded `autarkeproject.org` as the official project domain, acquired **10 December 2026**, as stated by the owner. No registrar, DNS, hosting, email, certificate or publication action was performed; no security contact was invented.

P-05–P-11 remain open: sovereign envelopes/asymmetric conversions, storage/nonces/key custody, licenses/Apple distribution, network/epochs, deletion, legacy compatibility and independent security reporting/review. For M3 specifically, Firefox verification and a trusted distribution/signing process remain pending. Only fictional data were used. No repository initialization, commits, publication or real credential changes occurred.

## Historical M1/M2 report

The following record describes the state at M2, before M3 authorization; future-tense or absence statements in it are historical.

### Outcome

Owner-approved P-01–P-04 have been incorporated into a byte-level derivation specification. The initial local review found no blocking contradiction in the approved HKDF, HMAC, profile or mnemonic decisions after the grammar/boundary clarifications below. M2 therefore began and now has two independently written implementations that reproduce the same fictional password and intermediate results offline. This is not a stable protocol release, independent security audit or production credential manager.

### Files modified

Seven foundation documents and their Spanish counterparts: README.md, SPECIFICATION.md, DECISIONS.md, ROADMAP.md, ARCHITECTURE.md, SECURITY.md, THREAT_MODEL.md. The remaining foundation documents were preserved. `.gitignore` now excludes `core/target/` in addition to the existing local-environment exclusions.

### Files created

| Path | Purpose |
| --- | --- |
| `core/Cargo.toml`, `core/Cargo.lock` | Rust package, cryptographic/format dependencies and locked versions; publishing disabled |
| `core/src/lib.rs` | Derivation, normalization, validation, public traces and Rust unit tests |
| `core/src/main.rs` | Explicit public-test JSON-lines adapter |
| `reference/python/autarke.py` | Independent Python reference and adapter |
| `reference/python/english.txt` | Bundled official English BIP39 dictionary, checksum verified at runtime |
| `reference/python/requirements.txt` | Tested pinned Python dependency versions |
| `tests/build_vectors.py` | Explicit fictional-fixture generation, separate from ordinary verification |
| `tests/test_reference.py` | Python known answers and semantic boundary tests |
| `tests/verify.py` | Frozen-vector, cross-language, invalid-input and offline-denial verification |
| `tests/vectors/derivation-v1.json` | 27 public expected results with all intermediate values |
| `TESTING.md`, `docs/es/TESTING.md` | Setup, adapter contract, fixture provenance and offline reproduction |
| `THIRD_PARTY_NOTICES.md`, `docs/es/THIRD_PARTY_NOTICES.md` | Wordlist attribution/MIT permission and dependency license metadata |
| `MILESTONE_REPORT.md`, `docs/es/MILESTONE_REPORT.md` | This report in both languages |

### Interoperability results

**Passed: 4875 cases per implementation**, with exact decoded JSON comparisons. These include 27 frozen derivation vectors, 30 normalization/idempotence checks, 209 malformed/invalid/boundary requests, 4097 BIP39 encoding/decoding/separator cases, 256 fictional-entropy conversions and 256 full derivations over a deterministic corpus. Both adapters also refuse to run without the explicit public-test flag.

Every successful derivation comparison includes canonical parameters, PRK, seven sector keys, prefix, counter/message/HMAC blocks, byte rejection positions, whole-candidate outcomes, stream consumption and final password. Vectors contain actual composition rejections for Standard/Extended/Compatible and a leading-zero PIN. Python produced frozen expectations; separate Rust code checked all fields. Known RFC/BIP39 answers and a manually specified serialization layout provide additional anchors; the vector corpus is not an external audit oracle.

### Limits and invalid-input results

**Passed: 8 Rust unit tests and 15 Python unit tests**, including subcases. Coverage includes RFC 5869 case 1, RFC 4231 HMAC case 1, BIP39 zero/FF answers, all 256 sampler byte values for all profiles, UTF-8 length versus character length, all forbidden username controls, hostname/port bounds, exact framing, full-candidate rejection, current-stream continuity and counter exhaustion. Counter exhaustion is tested by starting at the final counter, not by computing 2^32 blocks. No claim is made to have exhaustively tested all possible HMAC streams.

### Offline execution results

**Passed under OS-enforced network denial on macOS arm64.** The verification process first received EPERM on a numeric loopback connection, then successfully ran both implementations and all 4875 cross-language cases each. Rust `cargo test --offline --locked` and the Python unit suite also passed under the same network-denial policy.

Toolchain: Rust/Cargo 1.100.1, Python 3.14.7, cryptography 51.0.1. Rust was initially absent; it was installed with official rustup into `~/.cache/autarke-m2/` without editing terminal startup files. Python dependencies are isolated in the ignored project `.venv/`. Setup used downloads; execution tests did not. Toolchains/dependencies are not vendored, and no fresh-machine or other-platform offline build guarantee is asserted. Commands are in [Testing](TESTING.md).

### Review findings and resolved ambiguities

- Exact salt/context strings are 15 and 21 bytes respectively. Their literal bytes, not any informal label length, determine serialization. The context prefix is `00000015`.
- Alphabet sizes are 72, 62 and 10; the approved thresholds 216, 248 and 250 eliminate modulo bias before composition rejection. Whole-candidate rejection does not reset or align the stream.
- The domain parser is explicit ASCII grammar, with no system URL/IDNA parser. Explicit 80/443 remain distinct from absent ports. Leading-zero input ports have canonical decimal output.
- Removing www can expose a deferred IPv4 literal. Such a choice is rejected, preserving canonical idempotence; ordinary `www` and repeated `www.www` behave explicitly.
- CR/LF, DEL, non-ASCII URL tails, Punycode syntax, malformed UTF-8 and Cf/whitespace advisory warnings now have explicit rules. Warning Unicode versions may differ without affecting derived passwords.
- Successful completion may use the last byte of the final HMAC block; only requesting a subsequent byte fails. Revisions start at 1 independently of the block counter at 0.
- Rotation remains a caller-supplied derivation parameter. No active-revision state or false claim of changing an external service is introduced.

### Pending decisions and next steps

P-01–P-04 are approved for derivation; asymmetric conversions intentionally remain pending. P-05–P-11 still cover sovereign envelopes, vault/nonce/key custody, licenses and Apple distribution, network/epochs, deletion, legacy compatibility and independent security reporting/review. No LICENSE file grants rights for Autarké's own code yet; dependency metadata inspection does not close P-07.

Review the documented grammar clarifications and public vectors before preparing M3 standalone recovery. M3 needs a production-appropriate input/output design and provenance; the current trace adapters must never receive real roots. No vault, network, history, GUI, wallet or conventional random credential generator was added. No repository was published, no git repository was initialized and no commits were made.
