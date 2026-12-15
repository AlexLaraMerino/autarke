# Device identity and sovereign authority

[Español](docs/es/DEVICE_AUTHORITY.md) · [Common encoding](NETWORK_PROTOCOL.md)

## Certificates and permissions

Use exact authenticated M5 manifest bytes `M`, `mid=H(M)`, and sovereign ID `H(M.authority_pk)`. Pin `M` from local seed derivation or an authenticated existing M5 installation. A peer/QR cannot replace it. Each installation generates independent OS-CSPRNG Ed25519 signing seed, X25519 transport private key, and serial b16. Kind 1 body `[mid:b32,serial:b16,sign_pk:b32,transport_pk:b32,mask:u16,m5_cert_hash:b32|null]`, signed by the sovereign Authority. Installation ID `H(D("installation")||C([mid,serial,sign_pk,transport_pk]))`; roster and signatures additionally bind the full certificate ID. A mask uses bits 0 (participate/read live sync), 1 (write events, requires 0), 2 (transfer the checkpoint already signed by Authority, requires 0). Unknown bits, bit 0 missing and duplicate serials or public keys within one identity are rejected. No authorization by possession of a valid certificate alone. Network v1 does not reissue the same certificate identity for changed permissions; enroll new keys and retire the old identity explicitly.

| Holder | Can act | Requires separately |
| --- | --- | --- |
| Authority private seed, transient from 24 words | Certify, authorize state/checkpoint, revoke and reconcile forks; authorize epoch creation | Recipient key or recovery artifact for opening random epoch data |
| Active device / permission 0 + epoch S,D | Receive current shared state; derive discovery tokens; serve exact signed objects it may read under protocol gates | Permission 1 for edits; 2 for checkpoint transfer |
| Active device / permission 1 | Sign and encrypt authorized operational events | User choice for sensitive conflicts; Authority for membership |
| Active device / permission 2 | Send the snapshot named by the signed state | Authority for replacing/changing the checkpoint |
| Transport private key | Open wraps/packages addressed to its certificate; prove possession | Active membership, signed object validation and keys for event use |
| Signing seed alone | Prove signing possession and create signatures | Transport proof for pairing; current roster and epoch keys for sync |
| Password / Vault keys | Exact v1 derivation and local ciphertext use | Independent epoch keys; M5 sovereign private recipients for backup/history |
| Backup / History private key | Their respective M5 recipients; Backup Key can open the M6 companion | Authority ceremony and new enrollment for future epochs |
| Public or revoked peer | Verify signed public records or retain prior information it already had | No new grants for the retired ID |

M5 upgrade requires seed authorization and local proof of the M5 signing seed. It may retain that Ed25519 seed on its original nonretired installation, create a fresh X25519 key and set `m5_cert_hash=H(exact_m5_certificate)`. Verify the M5 certificate and matching public signing key separately. Consider M5 certificate bytes unchanged; M6 permissions grant no M5 rights. A clean Network installation generates both keys; never transport either private key. Store device keys and active epoch keys in the approved OS custody under device-local, non-synchronizable, user-presence controls (macOS M5 Data Protection, WhenUnlockedThisDeviceOnly); copies in a locked session are invalidated. No weaker cross-platform fallback. The seed and sovereign private keys are operation-local.

## Enrollment proof

In an owner-controlled local ceremony, freeze the candidate kind 1 body `B` for the pinned manifest. The authority side generates independent random nonzero b32 values `r` and `q`. Send `C([B,r,enc,ct])`, where HPKE seals the exact 32 bytes q to B.transport_pk with `info=D("enroll-proof")` and `AAD=C([B.mid,H(C(B)),r])`. The candidate verifies B against its proposed keys and scope, opens the challenge and returns `C([r,q,sig])`, with `sig=Ed25519.Sign(sign_sk,D("enroll-proof")||C([B,r,q]))`. The authority side verifies the exact B, r and q of the outstanding attempt and the signature with B.sign_pk before certifying, after explicit owner approval. Expire the one-use challenge after 120 seconds measured by a monotonic clock. Cancel, mismatch or timeout clears transient state and requires fresh random values. This exchange contains no private keys or phrase.

## Kind 2 state and causal cut

Authority-signed body `[mid, parents:[b32], mode:u8, epoch:b32, epoch_commit:b32, active:[cert_id:b32], retired:[b32], retired_sign:[b32], retired_transport:[b32], cuts:[[parent:b32,frontier:[event_hash:b32]]], snapshot_hash:b32]`. Parent and roster IDs, retired public keys and frontiers are strictly sorted sets; cuts sorted by parent. Epoch is a new nonzero CSPRNG b32. Mode 0 genesis has no parents/cuts, prior local data imported only after explicit review. Mode 1 linear update has exactly one parent and its cut. Mode 2 merge has 2..8 pairwise incomparable parents and a cut per parent; it requires seed-confirmed reconciliation. Limit active 16, retired 1024, each cut 4096 hashes, signed authority object 2 MiB, and locally verified public chain ≤4096 states / 64 MiB. On exhaustion stop authority advancement and seek owner-reviewed archival or migration; never discard learned retirements to make room. Each retired installation ID has its original signing and transport public keys in the retired sets (validate via the known certificate chain). Every removed active ID and its key pair must be included; all parent retired sets must be retained. No active ID or key may intersect the union. At an enrollment, require proofs of possession for both public keys via a signature and HPKE challenge under owner control before signing the new state. Signed states are accepted only with their verified ancestry, corresponding certificates and signed snapshot binding, subject to resource limits. A peer lacking parents can request bounded prerequisites or import a verified bundle. It may quarantine material and may not advance an active head using an unknown branch.

The cut is the exact maximal set of old-epoch event hashes selected and reviewed by the sovereign ceremony. With a complete old graph, only their ancestor closure was admitted to the cut; a signed snapshot commits the new state, and a recipient without old ancestors uses snapshot data rather than importing raw historical payloads. Missing old ancestry for a late event is uncertainty, not acceptance. Late events by a revoked installation outside the cut go to bounded encrypted quarantine or are refused after its limit, even if they were authored before the owner learned of compromise. Same rule for an honest offline install's excluded operations: review and manually re-express approved effects as new current events. Prior approved records remain unless the owner explicitly decides otherwise. Freeze cross-branch sync and preserve local material on incomparable valid heads. Accept a merge only after seeing every locally known unresolved head it is meant to supersede and all mandatory revocations. If another unknown fork appears later, freeze again. Authority reconciliation selects a current snapshot with explicit record decisions and a fresh epoch. Local known descendant or retired evidence is never discarded for a received old head. A new restore cannot infer globally latest state; import an independently retained trusted head before reenabling sync, or remain offline pending verification.

Example A→B revokes D at cut {x}; D's response y after x is not in the cut. A stale peer can accept y until it learns B, then quarantine y and reconcile against B. In concurrent B and C, where only C revokes E, merge D′ includes both B and C, remembers both revocations, admits neither signing nor transport key, and generates a new epoch. If the owner has recovered the old physical device, enroll completely new keys/serial and review any offline changes in a separate read-only view. A holder of the seed can act as Authority; recovery from root compromise requires a new sovereign identity and service-password rotation.

```mermaid
flowchart LR
  A[Known authority A] --> B[Branch B revokes D]
  A --> C[Branch C revokes E]
  B --> M[Owner-approved merge]
  C --> M
  M --> N[Fresh epoch; D and E retired]
```
