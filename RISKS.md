# Known risks

## M6.1 residual risks · 2026-12-15

A partition can conceal a newer revocation. A fresh restore may lack a trustworthy recent head. Authorized compromised installations can retain credentials; rotating an epoch does not rotate service passwords. P2P routing, Bonjour host metadata and OS background permissions are evidence gates. Raw operational logs carry sensitive values until a bounded cut; old copies survive. Proposed limits deliberately stop shared writes rather than discard unresolved changes. [Threat model](NETWORK_THREAT_MODEL.md) · [Approval items](DECISIONS.md#m61-review-decisions).

## Historical material

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/RISKS.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

These are known design risks, not a complete list or evidence of implemented mitigations. There is no audited product. Do not use real credentials in this phase.

| Risk | Consequence and intended mitigation or limit |
| --- | --- |
| Lost mnemonic | No reset service exists. Loss of all recovery material can be permanent; keep separate offline recovery copies and rehearse recovery with fictional data. |
| Stolen mnemonic | The attacker can reconstruct the identity, derive passwords with known parameters and exercise sovereign authority. Device revocation is insufficient; migrate identity and change service passwords manually. Never reuse a wallet mnemonic. |
| Extracted operational keys | Password Key exposes derivable passwords with known parameters; Vault Key exposes vault contents. Sector separation does not revoke stolen keys or prevent guessing common metadata. |
| Malware and compromised devices | Malware can read displayed secrets, capture seed entry, misuse unlocked keys and forge authorized edits. Offline operation and biometrics do not cure a compromised endpoint. |
| Normalization errors | A different domain, Unicode mapping or parser produces another password. Preserve original and canonical inputs and explicit normalization version. Similar-looking domains can still be phishing sites. |
| Lost metadata | Seed alone does not enumerate accounts, usernames, revisions or profiles. Random passwords and notes cannot be regenerated. Preserve encrypted backups and recovery parameters. |
| Wrong revision or profile | A valid but wrong password may lock the account. Rotation in Autarké does not change the service; track manual completion and retain necessary old parameters. |
| Synchronization conflicts | Concurrent rotations or edits may diverge. Show conflicts and require explicit resolution; never silently choose a password by timestamp. |
| Rollback | An old but authentic vault or signed prefix can be replayed. Trusted local checkpoints and comparison with other devices may detect some cases; a fresh offline restore has no guaranteed latest-state oracle. |
| Withheld records | A peer/provider can omit operations, including revocations. Signatures and a DAG cannot prove unseen data exists. Availability and global completeness are not guaranteed. |
| Revocation limits | Revocation cannot erase extracted secrets or invalidate passwords at external services. An isolated device may not know about revocation. A seed holder remains sovereign. |
| Historical copies | Deleted records may persist in exports, filesystem snapshots, flash storage or other devices. Key destruction only helps if no usable key copies remain; secure physical deletion is not guaranteed. |
| External providers | Optional storage can lose, replay or withhold files and reveal size/timing metadata even when contents are encrypted. It must not be required for recovery. |
| Distribution and updates | Tampered binaries, dependencies or recovery HTML can steal a seed. Verify provenance and trusted signatures where available; verification infrastructure can itself fail. |
| Cryptographic defects | A library flaw, weak randomness, reused GCM nonce, ambiguous encoding or biased generator can break protection. Established primitives do not validate their composition. |
| Quantum computers | Large capable quantum computers threaten Ed25519/X25519 and long-lived asymmetric envelopes. Future migration cannot undo ciphertext already collected and later decrypted. Post-quantum work is deferred. |
| No independent audit | Design review and matching implementations can share mistakes. No security certification or resistance to sophisticated attackers is established. |
| Weak destination policies | Six-digit PINs have one million possibilities; service restrictions and poor rate limiting reduce practical strength. Long passwords do not make weak services safe. |
| Memory, clipboard and autofill | Secrets can escape via clipboard history, screen capture, process memory or incorrect origin authorization. Clearing is best effort; derivation domains and autofill origins need separate checks. |
| Backups and sovereign history | An ordinary device sees data while creating it. Public-key encryption can restrict later decryption, but cannot make the author forget or prevent deliberate copies. |
| Permanent compatibility | Retaining vulnerable formats can preserve vulnerabilities. Keep explicit legacy recovery and warnings; do not silently use unsafe versions for new data. |

## Recovery facts

A password requires the exact identity, domain, username, revision, profile and protocol/normalization versions. A full vault requires an intact compatible encrypted file in addition to the mnemonic. Root material cannot reconstruct data that was never deterministically derived from it.

## Operational choices still open

Backup media and retention, mnemonic handling, independent review, device trust and software provenance need concrete procedures before release. See [Decisions](DECISIONS.md). No system can promise recovery from simultaneously lost keys, lost files and lost metadata.

## Additional M3 recovery limitations

- **File authenticity:** CSP hashes and the bundled dictionary checksum detect some accidental/partial changes; they do not authenticate a whole maliciously replaced HTML file. An attacker can replace policy, code and checksums together. The official domain is `autarkeproject.org` (acquisition date supplied by owner: 2026-12-10); no website or trusted signed release is published. Do not treat the name or a checksum downloaded with the same untrusted file as proof.
- **Browser/terminal exposure:** the entered mnemonic is visible in the HTML until submission. Text selection, accessibility services, screenshots, extensions, input methods, password managers, terminal recordings and OS memory can observe data. Private browsing and autocomplete-off are not guarantees. Managed/native memory and crashed-session copies cannot be proven erased.
- **Clipboard:** copying explicitly sends the password to the OS clipboard. History, managers and synchronization can retain it. Clearing fields does not clear clipboard; explicit erase overwrites its current contents and may overwrite newer content. No historical deletion is promised.
- **Compatibility and cleanup:** local Web Crypto/clipboard availability depends on the browser; absent crypto fails closed. Native Safari received a limited smoke check, not full automated certification. Playwright Firefox could not start in this environment and remains unverified. Cleanup timers/events are best effort and can be delayed or skipped. CLI answers, including the seed, must be one line; multiline paste is unsupported. The tool cannot infer correct forgotten recovery parameters.

No real secrets or publication are authorized in M3. Passing the tested corpus does not remove any root-compromise, supply-chain, memory or independent-audit risk.

## M4 residual risks after experimental acceptance

- Real custody/authentication passed on the recorded Mac, signing identity/profile and OS. Recheck after changes to signing, OS or distribution; no general guarantee/inextractable-key claim.
- Losing keys/file or metadata can still lose conventional passwords/notes. The seed alone cannot reconstruct them; no M5 backup exists.
- GCM detects alteration, not authentic rollback. Keychain/file changes are not a single atomic transaction; restoration may need the seed. Purge leaves possible old copies, including the retained encrypted fictional QA snapshot.
- Buffers are cleared best effort. Process compromise, swap/crash copies, screen capture, clipboard history and accessibility tools can expose unlocked material. Log inspection was bounded, VoiceOver review limited.
- Hardware power loss, OS reboot, older macOS/Intel and broader accessibility were not comprehensively tested. Historical Firefox startup/native Safari automation limits remain for recovery.
- No notarization/publication or license grant. Original centaur asset and independent review remain pending. Only fictional use is authorized; the retained empty public test identity must never hold real credentials.

## Additional M5 risks

External folders and backups can go missing, be observed, or retain old data after local deletion. The content of an authenticated old backup may be stale. Detect ledger truncation only against a trustworthy expected head. Shamir parts disclose their size and set membership, and several paths may resolve to the same hardware. Recovery can require several copies of the input in memory. The app does not promise atomicity across external destinations. A process kill at the local Keychain/file boundary can require explicit isolated repair. The [M5 report](MILESTONE_REPORT.md) tracks unverified scenarios.

## M5 capacity and acceptance follow-up

When any displayed limit approaches exhaustion, a seed-authorized cut can reclaim historical space. Full retention never silently drops events to accept a write. If the operational vault alone approaches its limit, removing history can free only the bytes history occupies. Maximum synthetic partition recovery used roughly 274 MiB peak in native Rust and 465 MiB in Python on this Mac. Real Keychain orphan repair and external destination failure handling remain acceptance gates. [Detailed measurements](M5_ACCEPTANCE.md).

## Limits of interrupted enrollment repair

A legacy Keychain device item without its authenticated candidate cannot be linked safely. Preserve the installation and use a separate recovery installation in this case. A process killed before or just after rename can leave encrypted staging files. Such files contain no raw device private key and do not authorize any change by themselves. Physical media and macOS bookmark revocation require separate evidence.
