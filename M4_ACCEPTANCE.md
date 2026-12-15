# M4 acceptance record — completed experimentally

[Español](docs/es/M4_ACCEPTANCE.md) · [Report](MILESTONE_REPORT.md) · [Build](MACOS_BUILD.md)

**Experimental acceptance passed: 2026-12-13.** Real validation ran on 2026-12-11 and 2026-12-13, on the registered Mac with macOS 27.0.1 arm64. Fictional data only. This is local evidence, not independent audit, production readiness or distribution approval. M5 was not started.

## Signing and custody

Profile: `~/Downloads/Autarke_macOS_Development.provisionprofile`, OSX, team PC7SYLKHXJ, App ID org.autarkeproject.autarke, valid 2026-12-11–2027-12-11. Its authorized device matches this Mac's **provisioning UDID**, distinct from hardware UUID. Profile SHA-256: `4f170892de2dba9cbded0d72b01644385eadc9540e9c8bd3d2806e724abb3317`.

`security find-identity -v -p codesigning` found Apple Development: Alex Lara (QD8YKA3N3Y), certificate SHA-1 `DEF22DC597F207B240587B4646441F786245A859`, included in the profile with matching team OU. Certificate validity ends 2027-09-14, earlier than the profile. Strict codesign verification with explicit Apple anchor/App ID/team/certificate requirement passed again on 2026-12-13. Effective rights are App Sandbox, matching app/team identifiers and only `PC7SYLKHXJ.org.autarkeproject.autarke` as Keychain group. No network/debug grants.

Production still creates Data Protection=true, synchronizable=false and AccessControl(WhenUnlockedThisDeviceOnly,userPresence) items. Actual public metadata showed `aku`, synchronizable 0 and the authorized group; successful production reads enforce those public attributes and the persisted ACL. Fresh silent reads of both accounts returned -25308, while authorized system password/Touch ID access succeeded. No signing private key was exported, no Apple credentials requested and no weaker store introduced.

## Real application/system tests

| Check | Result/evidence |
| --- | --- |
| Create | Random read-only 24-word BIP39 identity, word-confirmation UI, actual operational items and encrypted file; independent recovery later matched this fictional seed |
| Existing restoration | Wrong valid seed failed with exact ciphertext unchanged; original seed authenticated and recovered both records without rewriting the file |
| Partial custody | Signed authenticated probe removed only the root-matched fictional Vault Key; app refused unlock (-25300); seed restoration repaired it and preserved exact ciphertext/records |
| Missing-file restoration | After confirmed deletion, seed restoration required explicit empty-vault authorization; produced an empty state without recovering old conventional data |
| Authentication | Actual signed retrieval passed; owner separately confirmed Mac-password and Touch ID methods |
| Cancellation/negative access | Actual unlock cancellation -128; fresh no-interaction denial -25308; separate identity-deletion reauthentication canceled -128, preserving the same identity, exact ciphertext and both protected accounts |
| Restart/persistence | Actual app close/reopen/authentication recovered deterministic + conventional records and the expected conventional password; OS reboot was not tested |
| Deterministic interoperability | Password displayed by real native UI matched Rust/Python/JavaScript recovery; original 27 vectors unchanged |
| Conventional generator | Real UI generated a 24-character candidate with all selected groups; cancel preserved the original stored public password |
| Edits/renewal | Descriptive/model tests preserve derivation; actual candidate cancel kept revision 1; fictional confirmation activated revision 2 and encrypted previous parameters. No external service was changed |
| Favorites/deletion | Actual favorite toggle, confirmed trash/restore and permanent purge; Python independently verified the conventional record absent and revision/history retained |
| Identity deletion | Owner confirmed irreversible test deletion and authorized system authentication; both Keychain accounts returned -25300 and the current vault file was absent |
| Manual/idle lock | Actual shortcut removed results; actual 30-second test timeout locked; default 300 seconds restored |
| Screen/sleep | Owner performed each real transition; app observed locked with the previously visible password absent after about 40 seconds, below its 300-second activity timeout; subsequent signed unlock succeeded |
| Keyboard/accessibility | Native Tab navigation and EN/ES field labels checked; owner confirmed understandable labels/navigation in a limited Spanish VoiceOver review |
| File hygiene | Actual directory 0700, vault/preferences/lock 0600; only four nonsecret preference fields; known fictional seed/password byte strings absent from actual ciphertext |
| Logs | Bounded two-hour Autarke/KeychainProbe unified-log scan during validation found no known fictional mnemonic/password byte strings; not proof about every OS artifact |
| Offline | Same-entitlement signed probe actually received EPERM/EACCES for IPv4/IPv6 loopback, then retrieved protected keys and reopened the real file in that same process. Independent Python oracle/three-language checks and regression harnesses ran with OS IP denial |

Methods: system APIs/file checks were executed by the agent; physical password/Touch ID, screen/sleep and VoiceOver actions were performed or confirmed by the owner. Successful positive access is not inferred from mocks. A prior local-confirmation cancellation was not counted as system reauthentication cancellation; the latter was repeated and verified separately on the empty fixture.

## Automated and simulated evidence

Passed: 14 Rust tests (8 historical +6 runtime), 4875 exact Rust/Python cases per implementation, 27 fixed +128 additional three-language derivations, 102 invalid JS cases/1024 sampler cases, eight recovery tests, actual Chromium/WebKit file/CSP/clipboard suites, 41 native assertions, seven independent vault tests and fifteen reference tests. Relevant final native/offline suites were repeated after the Keychain correction. No fixture expectations were regenerated.

Native tests include real filesystem permissions, second-process exclusion, FFI and pasteboard behavior, plus supplied-key model tests and explicitly **simulated** Keychain partial-add/cleanup failures, injected writes/RNG failure and shortened model timers. Those do not establish OS authentication. The unsigned DP probe's -34018 remains an expected negative control, distinct from the signed app's success.

Local logs are in ignored `build/acceptance/`, including signing-check.json, partial-key-removal.log, missing-key-repair.log, wrong-seed-preservation.log, permanent-purge.log, identity-deletion.log, canceled-identity-deletion.log, final-state.log and regression logs. An encrypted pre-cleanup fictional QA snapshot is retained there; purging current data cannot erase old copies. The independent ad hoc oracle script/public fixture is a development artifact, not a production recovery interface.

## Corrections and limitations

- Profile preflight now reads Contents/embedded.provisionprofile, not Resources. Build validates profile dates/platform/device, certificate membership, identity/team/App ID and Keychain rights before signing.
- Persisted SecAccessControl objects were not CFEqual to newly constructed objects even with matching debug policy descriptions. That invalid equality gate caused -25293. It was replaced by public attribute/type checks and actual persisted-ACL retrieval. Creation protections were unchanged; descriptions are never parsed to authorize.
- Text-editor accessibility labels were added in both languages. A stale generic local confirmation after the long interruption did not execute against the locked session; it was dismissed/restarted. No old confirmation was counted as a new authorization.
- Direct Python container access was denied. A separate correctly signed/sandboxed probe accesses only the app-owned location and outputs encrypted fixture bytes, never operational keys/plaintext state. Nested external sandbox execution trapped that helper in libsecinit before main; its own App Sandbox stayed enabled and supplied actual signed-process IP-denial evidence. Unrelated OS services/global connectivity were not disabled.
- No physical-erasure, side-channel or inextractable/Secure-Enclave symmetric-key guarantee. Swift/COW/OS/clipboard/swap/crash/capture copies remain risks. Hardware power loss, other OS/architectures, comprehensive accessibility and independent security review remain outside this evidence. Historical Firefox startup/native Safari automation limitations remain.
- GCM cannot detect authentic rollback. Keychain/file operations are not a single atomic transaction. Seed alone cannot recreate conventional passwords/notes/unknown metadata; no sovereign backup/history before M5. License/public distribution and the original centaur asset remain unresolved.

## Final state

The original fictional credentials/identity were purged/deleted. For the separate canceled-deletion test, an **empty public-fictional identity remains**, locked, with both protected operational items. Independent Python decryption confirmed zero credentials; exact ciphertext survived cancellation. Preferences: Spanish, system appearance, inactivity 300 seconds, clipboard 30 seconds. Never use this known public test identity for real credentials. No commit, publication, notarization, distribution or M5 implementation occurred.
