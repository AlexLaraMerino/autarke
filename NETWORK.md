# Autarké Network

[Español](docs/es/NETWORK.md) · [Index](README.md)

**Current status, 2026-12-15:** M5 experimentally accepted. M6.1 produced a specification for owner review. Existing signed app remains offline. [M5 acceptance](M5_ACCEPTANCE.md) · [Network protocol](NETWORK_PROTOCOL.md) · [Open decisions](DECISIONS.md#m61-review-decisions) · [Implementation gates](NETWORK_TEST_PLAN.md).

Network sync is optional. Every installation can derive, use and recover locally under the documented M0–M5 constraints. Shared state stays within one sovereign identity using local authenticated transport or an explicit encrypted file. The proposed network target and its permissions require separate approval.

## Historical foundational draft · 2026-12-10

# Local device network

[Español](docs/es/NETWORK.md) · [Index](README.md)

Status: foundational draft · Updated: 2026-12-10

## Status

Future design only; no networking or synchronization is implemented. BLE and local Wi-Fi are proposed transports, not a security protocol. No mandatory Internet, project servers, relays or global discovery. Each device must work autonomously. Background discovery and transfer depend on OS permissions and scheduling; automatic synchronization is best effort.

## Proposed enrollment

1. A device creates a new identity or restores one by entering the mnemonic locally; no other device sends it the seed. Generate fresh per-installation signing and transport keys.
2. A transient sovereign ceremony certifies the installation public keys and identity binding. A restored device can work alone before pairing. Certification format and limits remain open.
3. Pair later with a short-lived, single-use QR containing only scoped bootstrap material, never a seed or permanent operational key. Bind both identities, roles, fresh challenges and the session transcript. Expiry cannot depend solely on an untrusted wall clock.
4. Use reviewed mutual authentication and an encrypted channel, plus explicit human confirmation where needed. Define replay consumption, failure handling and initial state verification before transferring any data.
5. Certificates from the same authority permit a connected local network without every pair needing manual enrollment. This does not imply simultaneous connectivity, transitive trust in arbitrary content or guaranteed discovery.

## Operations and conflicts

The proposed Event Sourcing/DAG design is deferred until concurrent multi-device work exists. Do not add a generic event engine now. A future record needs a canonical signed envelope binding protocol, identity, author, authorization, epoch, parents, operation identifier and payload. Exact encoding and causal rules remain open.

Each recipient independently verifies bounded parsing, identity, authorization, signatures, authenticated encryption, parents/continuity, duplicates, semantic validity and conflicts. Invalid data must not replace good state. Independent edits may merge; concurrent password rotations, identity changes and delete/edit conflicts need explicit user resolution. No last-writer-wins based on device clocks. Do not synchronize by overwriting whole vaults.

## Revocation and epochs

Sovereign authorization revokes an installation and establishes a new random synchronization epoch, delivered only to remaining authorized devices. Do not derive the new epoch from a compromised prior key or expose it merely through a shared old root-derived sync secret. Define sovereign recovery envelopes for each random epoch; the mnemonic cannot regenerate lost random epoch keys without these envelopes.

A returning revoked installation must reset, generate new keys, enter the mnemonic and obtain new certification/pairing. Never reactivate its old installation identity. Honest-client behavior cannot constrain an attacker who possesses the mnemonic and can act as sovereign authority. Identity migration is required if the root is compromised.

Pending: competing sovereign revocations, causal cutoff for offline operations, epoch transitions across partitions, certificate lifecycle and retired discovery keys. Epoch number alone does not prove that the claimed authority or state is current.

## Integrity, freshness and availability

Signatures identify authorized authors; they do not prove truth, completeness or latest state. Hash links reveal missing known parents but not an unseen fork or withheld suffix. Local checkpoints and peer comparison may detect rollback; an offline restore without a trusted recent anchor cannot determine global freshness. A revoked device may retain all prior records and passwords, and peers may accept old operations until they learn the revocation.

Optional external storage is an untrusted file transport: it can omit, replay or destroy records and reveal metadata. It must remain optional and distinct from local synchronization, sovereign history and independent backups.

## Before implementation

Specify and review pairing, cryptographic suites, certificate/signature bytes, public-key binding, epoch recovery, DAG semantics, conflict UI and resource limits. Test QR replay, impersonation, malformed records, duplicate/reordered operations, partitions, withheld revocations, stale restores and post-revocation reappearance. These tests are planned, not passed.
