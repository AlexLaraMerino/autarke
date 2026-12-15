# M5 experimental acceptance record · 2026-12-14

[Español](docs/es/M5_ACCEPTANCE.md) · [Milestone history](MILESTONE_REPORT.md)

## Interactive acceptance · 2026-12-15

**M5 experimentally accepted on 2026-12-15.** This section supersedes the earlier open-status notes. The protocol, algorithms, architecture and formats were not changed during this session.

| Check | Current signed evidence |
| --- | --- |
| Confirm partial publication | Verified all three exact digests in the signed QA UI and explicitly confirmed. The intent cleared, the visible Ledger count rose from one to two, and a fresh signed probe verified the single new backup entry. Later automatic backups were separate operations. |
| Overdue schedule after relaunch | Chose a folder in the signed UI, closed the app, and aged only the fictional schedule's saved last-success value. After relaunch and protected unlock, the app published the overdue backup and recorded one event. Independent Python authenticated that file and the three included historical frames under IP denial. macOS maps -25308 to `errSecInteractionNotAllowed`. The previous headless attempt stopped while authenticating, before the schedule ran. The interactive run passed without a production change. [Apple Security code reference](https://developer.apple.com/documentation/security/errsecinteractionnotallowed) |
| Revoked destination | The signed application created a backup in the selected QA folder with write permission. macOS filesystem permissions were then changed to owner read/execute only, keeping the existing bookmark and file. After relaunch and unlock the overdue run reported zero files confirmed and preserved the intent and prior Ledger. The pre-existing file's SHA-256 remained unchanged. This tests OS write-permission revocation for an authorized destination. It does not claim that a system privacy control revoked the bookmark token itself. [Apple macOS permissions guide](https://support.apple.com/en-gb/guide/mac-help/-mchlp1203/mac) |
| Physical sleep and screen lock | With the signing authorization pending, the owner put the Mac to sleep and, in a separate attempt, locked the screen. On both returns the signed UI showed its lock screen. Fresh signed checks showed the same pending intent and exactly the same five Ledger events. After authenticated reopening the phrase field was empty and the interruption button remained disabled until re-entry. |
| Phrase-authorized interruption | After the two guarded attempts, the signed UI received the fictional words again and the owner authorized the protected signing operation. The intent cleared, and a fresh signed probe found exactly one new `interrupt` event after the five previous events. The backup file created before revocation retained its SHA-256. QA ended locked and the test schedule was disabled. |
| USB | The owner reported no USB available and no external physical disk was attached. This is a non-blocking limitation given the earlier isolated filesystem success and failure tests. |

Evidence is in `build/m5-interactive`. No application code was changed. The accepted historical evidence below was retained.

## Closure validation · 2026-12-14

**M5 remains open while the final interactive checks are pending.** This section supersedes earlier pending notes on attributable Keychain items and signed process interruption.

| Criterion | Closure evidence |
| --- | --- |
| Attributable partial enrollment | The app stages an encrypted v2 candidate in the vault directory before it adds protected entries. Start the same migration or select and verify the original backup, select **Resume interrupted enrollment**, re-enter the words and authorize macOS. Protected operational entries must match the phrase-derived keys. An existing device entry must match the prepared certificate's public key and manifest. Migration retains changes made to the authenticated v1 vault after interruption. A valid committed vault and unmatched entries are preserved. A pre-existing device item without a matching stage cannot be attributed and is left protected. |
| Real process interruption | Signed probes with separate fictional Keychain services were terminated with SIGKILL before the migration rename, after the first import entry, after the device entry, and before the compaction rename. Fresh signed processes verified the retained v1 or empty destination, expected protected entries, and the previous Ledger. Owner-assisted cancellation preserved the committed state and stage. Real authenticated resumes completed each enrollment. An unbound duplicate was rejected and preserved. |
| Export reconciliation | The signed UI identified a matching part, two missing expected parts and a foreign part, and disabled confirmation. The native tests exercised reordered or renamed matches, duplicates and unreadable files. A separate native transaction test committed a verified publication, rejected replay against a stale vault without appending a duplicate event, and recorded a seed-authorized interruption. The corresponding positive UI confirmations remain pending. All digests are rechecked at confirmation. One atomic commit clears the intent and writes the event when required. An explicit interruption continues to require the phrase and leaves external copies untouched. |
| Destinations | The production file writer rejected a nonexistent path, POSIX write denial, an existing file, ENOSPC and a detached 12 MiB HFS+ disk image. The test did not fill the system disk. No physical removable volume was present. A POSIX permission denial does not demonstrate revocation of a macOS security-scoped bookmark. |
| Lock and cancellation | Real Keychain cancellation passed. The native AppModel test checked a stale Ledger response after manual lock, a stale recovery response after an injected sleep notification, and recovery session reset through the inactivity timer. The hardware sleep case during an M5 operation remains separate. |
| Regression | M2 passed 4,875 cases per engine, M3 Chromium/WebKit and the frozen vectors passed, and the M4 native/offline and M5 Rust/Python/Swift suites passed. No protocol, crypto construction, backup-format or network-entitlement changes were made. |

A signed scheduled fixture was saved with an expired bookmark and an empty destination. After relaunch, macOS refused interactive Keychain access with status -25308 before a backup could run. The signed UI session was also unavailable to automation. Actual launch of the overdue backup and the final interactive reconciliation therefore remain pending.

Closure logs are under `build/m5-closure`. The real process tests ran in a signed test executable using the same transaction and Keychain code. The interruption trigger is deterministic and specific to the isolated fixture. It does not simulate an OS authentication success.

**M5 remains open.** Signed macOS acceptance demonstrated protected reopening, ordinary export, 2-of-3 export, and independent signed restoration of the whole file and all three pairs. The remaining process-interruption, Keychain orphan repair and external destination failure cases still block closure.

## Results

| Criterion | Evidence and status |
|---|---|
| Signature and isolation | Verified the final build and QA builds against the authorized macOS development profile. Effective grants include App Sandbox, the approved Keychain group and, in M5, selected files and app-scoped bookmarks. The signatures grant neither IP networking nor debugging. Named QA slots isolate the vault directory and Keychain service. The M4 and M5 migration builds share only the fictional migration slot. |
| Real Keychain | The original QA restarted locked and unlocked through macOS. Reading the protected device key for signed export succeeded. The code creates and queries Data Protection items with WhenUnlockedThisDeviceOnly, userPresence and synchronizable=false. Physical authorization was requested. The exact method for each prompt was not independently observed. The real silent device read returned -25308 and an absent-account control returned missing. Owner-assisted cancellation returned -128 without returning signing-key bytes. Orphan repair remains pending. |
| M4 → M5 | Two records were saved in signed M4. Signed M5 opened the v1 vault, rejected the wrong valid phrase and enabled sovereignty with the correct phrase. The migrated vault reopened with both records and preserved the note and exact derivation fields. A signed process interruption is pending. Swift probes covered interrupted v2 writes. |
| Ordinary and 2-of-3 signed export | A whole backup and three matching parts were produced by the signed QA app without re-entering the phrase. The app warned that the selected parts shared a folder. The output contained a conventional credential and one included event. A separate signed export from the migrated vault contained both credential types, the favorite, note, trash, current revision 3 with prior revisions 1 and 2, and five historical events. |
| Independent Python | Under an effective deny-IP process profile, the independent reader verified HPKE, identity, author certificate, signatures, vault and decrypted event. All three native pairs produced identical ciphertext. The whole and distributed runs used different ciphertext and recovered matching state. The original fixture and signed exporter had different certified device signing keys. |
| Ledger | Included event recovery passed in the signed restore and independent Python. Rust/Python negatives cover signature, order, duplication, known-head truncation and permissions. Signed checks passed for all three policies, wrong-phrase denial, phrase-authorized read, favorite edit, two renewals, trash, backup, compaction cancellation and an authorized one-event cut with its signed continuity anchor. Creation of a disposable record and restoration from trash also succeeded in the signed UI with history active. The permanent-purge confirmation was dismissed on timeout, leaving the disposable record in trash. |
| Growth | Bilingual meters show local state, Ledger bytes and event count. Warning starts at 80% of any limit. A Swift test published a v2 state 64 bytes below 16 MiB, rejected a larger write and proved the exact previous ciphertext was preserved. A seed-authorized anchor and cut freed space and preserved operational content. |
| Atomicity and partial states | Swift injection covered before/during/after local replacement and no-clobber external writes. A forced mid-batch conflict in the signed probe confirmed the first filename, preserved the existing second file, left the third unpublished and re-opened the authenticated pending intent with the old Ledger. The UI names confirmed files and where publication stopped. Pending intent is durable with every history policy. A deliberate SIGKILL in the signed export probe after the first part left the expected files and local intent. A fresh signed process verified both and the previous Ledger. Formal orphan repair and signed UI reconciliation remain pending. |
| Scheduled, external and locking | A local folder was selected, a due backup was published and its schedule remained configured after relaunch. The schedule was then disabled and the app left locked. The final native UI was checked in the locked state. A later due run after restart and the unavailable, revoked, low-space and physical destination paths remain pending, as do interruption tests during every new operation. No removable test volume was mounted. |
| Offline scope | The Python and Swift probes and Rust tests ran under demonstrated process-level IP denial. A separately signed probe with the same effective entitlements confirmed numeric IPv4 denial in-process, used real protected Keychain and published whole and distributed artifacts. It authenticated every pair and its Ledger under that same App Sandbox. The attempt to nest the external deny-IP profile exited at startup. The signed interactive UI was not run under the external profile. |
| Regression | Rust M1–M4 and M5 unit tests, 4,875 M2 cases per engine, M3 Chromium/WebKit and 27 frozen vectors, M4 native/offline and ten M5 interoperability tests passed. The original recovery HTML and approved v1 vector hashes match. |
| Review | Cross-checked signature inputs, HPKE contexts and authenticated headers, key bindings, version checks, strict parsing and local persistence paths. Fixed Python's vault-size check to use the exact signed UTF-8 bytes and added a cross-engine boundary test. Python recovery now authenticates the inner historical events before declaring success. This is a local review. |

## Independent signed restorations

| Input | Empty signed slot | Verified before restoring | Observed state | Protected close/reopen |
|---|---|---|---|---|
| Whole, exported by QA | `whole` | 1 credential | 1 credential and 1 event | Passed; credential visible after relaunch |
| A+B | `ab` | 1 credential | 1 credential and 1 event | Passed; credential visible after relaunch |
| A+C | `ac` | 1 credential | 1 credential and 1 event | Passed; credential visible after relaunch |
| B+C | `bc` | 1 credential | 1 credential and 1 event | Passed; credential visible after relaunch |

A signed read-only probe authenticated the four actual local v2 vaults, matched all records and frames against the signed artifact, and checked that every device public signing key differed from the exporter and other slots. The four UI restorations used the conventional fixture. The richer signed export separately passed independent Python validation and the three deterministic revisions matched M3.

Whole ciphertext was 2,487 bytes and had SHA-256 `9de88e82835e12cfd21d3dd609013d71940d0ff74f5d4de88df14e690585e3f6`. Each distributed part was 2,552 bytes. Each pair reconstructed ciphertext with SHA-256 `0f4d29523f094aade7928fd54809cd43f3d9ce58d618afafd8c859fea92343e1`. The two exports used different HPKE encapsulations. All three parts were coherent. Existing full files in the folder came from separate operations. No extra full file appeared after the distribution.

The migrated signed artifact was 10,009 bytes, SHA-256 `505e8176ee97c27f8b835342eec58ef3d3421497f019f00200eed5213379b231`. A separate signed automatic export after compaction was 15,072 bytes.

## Deliverables added during acceptance

- `apps/macos/Tests/SovereigntyAcceptance.swift` and `tools/build_sovereignty_acceptance.py` reproduce real signed-process tests with the original entitlement set and explicitly fictional records.
- `apps/macos/Tests/SovereigntyTests.swift` covers the combined size limit, partial publication, and approved compaction without OS authentication. `tests/test_sovereign.py` checks the exact embedded vault byte limit across engines.
- The final M5 app is `build/macos-m5/Autarke.app`. Acceptance used distinct QA variants. The final partial-publication and capacity implementations were exercised by the current probes. The signed GUI workflows used the corresponding QA build available at the time.
- The simulated screenshots are downloadable from this record. The real Spanish Sovereignty capture was emitted in the acceptance chat and labeled in its tool result.

## Performance

Times measure the function interval in seconds. RSS is the process peak in MiB, including allocation, input and any retained output. The Rust and Python share benchmarks used the same synthetic structurally valid sizes and checked byte-exact reconstruction. They did not decrypt the synthetic payload. Each share added 65 bytes. Timing varied under concurrent load. These measurements describe this Mac only.

| Engine and operation | 4 KiB | 4 MiB | 64 MiB + 70 bytes |
|---|---:|---:|---:|
| Rust split, no FFI | <0.001 s / 1.8 MiB | 0.080 s / 21.9 MiB | 13.701 s / 321.5 MiB |
| Rust join, no FFI | 0.001 s / 1.9 MiB | 0.838 s / 28.1 MiB | 48.566 s / 273.6 MiB |
| Python split | 0.001 s / 29.5 MiB | 1.068 s / 63.5 MiB | 60.726 s / 464.8 MiB |
| Python join | 0.001 s / 29.4 MiB | 0.642 s / 59.8 MiB | 44.019 s / 465.2 MiB |

| Swift probe including FFI, file I/O and cryptography | 883 bytes | 4,253,773 bytes | 16,697,659 bytes |
|---|---:|---:|---:|
| Export | 0.016 s / 7.5 MiB | 0.151 s / 62.9 MiB | 0.559 s / 224.3 MiB |
| Recover | 0.002 s / 7.7 MiB | 0.775 s / 52.0 MiB | 3.173 s / 175.0 MiB |

The largest Swift case represents a vault close to the M4/M5 local byte limit. The Swift probe includes the same file publication and recovery routines as macOS and uses supplied fictional keys. Signed UI latency, OS dialogs and physical external media were not benchmarked. The earlier approximately 929 MiB measurement included two splits, ctypes concatenation and reconstruction in one process. It is not a standalone algorithm peak.

The measurements support reducing full-size allocations by passing separate buffers through the native interface, hashing through buffer views and evaluating shares in blocks over the existing field. These changes could preserve wire bytes. They remain unevaluated on Linux and lower-memory ARM64 systems. No limits or formats changed in this pass.

## gf256 documentation failure

The procedural macro injects the module-level Shamir example. That example imports the default `shamir` implementation from `gf256::shamir::*`, while the default implementation is gated on `thread-rng`. The standard shipping configuration invokes a custom module and leaves that feature disabled. Default `rustdoc` still reports one compile failure and 23 successes. A diagnostic run with `gf256/thread-rng` reports 24 successes. Its repaired example exercises the upstream default, while the Autarké runtime uses its configured field and cross-language tests. The dependency and production features stayed pinned. No upstream release with a corrected template was identified. [Upstream template](https://docs.rs/crate/gf256/0.3.1/source/templates/shamir.rs) · [Feature documentation](https://docs.rs/gf256/0.3.1/gf256/shamir/)

## Evidence and gate

- [Simulated Spanish capacity screen](docs/screenshots/m5-sovereignty-es.png) and [simulated English capacity screen](docs/screenshots/m5-sovereignty-en.png).
- Local evidence under `build/m5-acceptance` includes signature checks, artifact hashes, four-restoration audit, signed offline and cancellation results, partial publication, regression, timings and both rustdoc runs. Probe source and build instructions are in [macOS build](MACOS_BUILD.md).
- The remaining acceptance gates include real process interruption during migration, import and compaction, explicit Keychain orphan repair, signed UI reconciliation and destination-failure coverage. If an interruption leaves the device item after the protected add but before a v2 commit, the present UI has no explicit repair path and a later add can hit a duplicate. Source review found no deliberate persistence of sovereign private keys. System-level copies and transient memory are outside that conclusion.
