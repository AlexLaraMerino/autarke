# Threat model

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/THREAT_MODEL.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

## Scope and assumptions

Current scope: owner-approved derivation specification and experimental Rust/Python offline derivation using public data. Matching test outputs are documented evidence of interoperability for tested inputs; they do not establish security under adversarial use. Network threats are recorded now but require a separate protocol review before networking work. Assume honest OS randomness and trusted cryptographic libraries only as prerequisites, not verified facts. The user must have a trustworthy device during mnemonic entry.

## Assets and trust boundaries

| Asset | Boundary and exposure |
| --- | --- |
| Mnemonic, original entropy, PRK | Transient root ceremony; compromise crosses every sector boundary |
| Password Key | Native custody to derivation engine; disclosure exposes derivable passwords |
| Vault Key and plaintext metadata | OS store to unlocked application; filesystem should contain only authenticated ciphertext |
| Sovereign authority/history/backup private keys | Derived temporarily for sovereign operations; not routine device storage |
| Device signing and transport keys | Installation identity; not interchangeable with sovereign authority |
| Passwords, notes and recovery files | Display, clipboard, browser IPC, exports and removable media are separate exposure paths |
| Certificates, epochs and checkpoints | Authenticity and freshness boundary between local state and untrusted peers/files |

Root compromise dominates sector separation. Discovery identifiers and ciphertext lengths may leak relationships even without plaintext. No claim is made that a symmetric operational key is hardware-nonextractable.

## Adversaries and expected defenses

| Adversary | Intended defense | Residual limitation |
| --- | --- | --- |
| Thief of encrypted disk/files | OS key protection and authenticated encryption | Unlocked device, weak OS security or copied keys defeat this |
| Malicious file or local peer | Bounded parsing, authentication, certificates and semantic validation | Authentic old data may still be stale |
| Revoked or compromised authorized device | New random sync epochs and explicit authorization checks | Old data and known passwords remain exposed; partitioned peers lack fresh revocations |
| Malicious website or extension | Native custody and per-request origin authorization | Endpoint malware can bypass UI intentions; IPC design is pending |
| Supply-chain attacker | Reviewed dependencies, trusted distribution and offline recovery verification | Neither open source nor signatures eliminate trusted-author compromise |
| Seed thief or coercive actor | Physical seed security and identity migration | No cryptographic defense once the identity root is disclosed |

## Security goals requiring evidence

Independent reproducible derivation, compartmentalized keys, authenticated confidential storage, root-free everyday operation, sovereign-only later history decryption and independent recovery. Each needs implementation-specific tests and review. M2 establishes matching deterministic derivation on the documented public corpus only; M4 storage is implemented/tested experimentally, actual custody passed local experimental acceptance, and sovereign permissions/full recovery remain future work.

## Explicit non-guarantees

No protection against a fully compromised endpoint during use, global latest-state knowledge while offline, guaranteed physical erasure, availability under lost backups, hiding all traffic metadata, or rollback detection after total local state loss. Sovereign encryption cannot prevent a writer retaining the plaintext it produced.

## Review triggers

Update this model when adding storage, root ceremonies, recovery HTML, native IPC, synchronization, external providers or new distribution channels. Verify user-facing warnings in both languages and tie any claimed mitigation to concrete evidence rather than a roadmap item.

## M3 added trust boundary

The recovery HTML and the browser executing it become trusted root-handling components, as do the CLI, Python packages and terminal. A hostile replacement can bypass or replace CSP; a hostile extension/OS can observe input or results. Nonextractable Web Crypto keys do not prevent authorized malicious code from invoking them. Local CSP enforcement, no storage/network calls, hidden-by-default output and best-effort cleanup reduce accidental exposure only. The proof of offline execution applies to the tested processes under the recorded OS policy, not arbitrary future browsers, downloaded copies or background services. Official domain ownership does not cross this authenticity boundary.

## M4 tested boundaries

The new boundaries are Swift↔Rust borrowed/owned C buffers and native custody↔transient plaintext. Authenticate files before schema use; reject ambiguity/unknown versions with allocation bounds. flock and stale-ciphertext comparison protect cooperative writers, not same-user/process malware or hostile parent-path replacement.

Actual key loss did not recreate/overwrite the vault; correct-seed repair preserved the exact ciphertext, while wrong-seed input failed. Actual system cancellation left the file and protected items intact. Screen/sleep/manual/idle paths cleared the UI; model fault/callback tests supplement actual OS tests. Ciphertext alteration, wrong keys and malformed schema fail; authentic rollback remains possible. Injected interruptions are not disk/controller power-loss tests.

A compromised system authenticator or injected signed app can read operational keys. Conventional data still need the encrypted file; no full sovereign backup before M5. A bounded log-pattern scan and best-effort memory clearing are not proof against OS copies. See [acceptance scope](M4_ACCEPTANCE.md).

## M5 proposed boundaries

A certified writer can produce plausible false backups and events. A root can authorize new writers and cuts. Pin the signed full public manifest locally, rederive it from the root at recovery, and validate every referenced author. An untrusted filesystem can roll back all references together. A valid older copy remains a risk. See the [backup](SOVEREIGN_BACKUP_FORMAT.md), [distributed](DISTRIBUTED_BACKUP_FORMAT.md) and [ledger](LEDGER_FORMAT.md) contracts.
