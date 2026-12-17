# M5 sovereign backup format v1

[Español](docs/es/SOVEREIGN_BACKUP_FORMAT.md)

Specification recorded before the M5 implementation. All integers are unsigned big endian. All ASCII contexts below include their terminating NUL. Domain separation is part of the wire format.

## Identity and permissions

Use the existing original entropy and full HKDF-SHA256 with ASCII salt `autarke/v1/root`. Authority sector is the 32-byte Ed25519 seed. Backup and History sectors feed separate RFC 9180 X25519 `DeriveKeyPair` calls. Raw public keys are 32 bytes, Ed25519 signatures 64 bytes. Define the sovereign ID as SHA-256 of the Authority public key. An M4 vault UUID is an operational identifier, independent of the sovereign ID.

| Material | Capabilities |
| --- | --- |
| Password and Vault keys | Existing operative derivation and vault access |
| Certified device private seed, plus verified public manifest | Sign backups and events, encrypt to public recipients |
| Authority private seed | Sign manifests, certify installations and authorize history cuts |
| Backup private key | Open backup HPKE, including already-encrypted optional ledger attachments |
| History private key | Open history HPKE |
| Public metadata alone | Verify signatures and encrypt, without signing or private decryption |

Manifest M is exactly `authority_pk[32] || backup_pk[32] || history_pk[32] || signature[64]`, signed by Authority over `autarke/m5/manifest\0 || first96`. Certificate D is `device_pk[32] || serial[16] || permissions[1] || signature[64]`, signed by Authority over `autarke/m5/device\0 || SHA256(M) || first49`; serial is OS random, permission mask must be exactly 3 (backup and event). Identity binding must compare to the manifest derived from the supplied root when restoring and to the pinned manifest on the device when appending. Device seeds are random, installation-specific and never backed up.

## Envelope

Fixed 54-byte header `AUTARK5\0[8] || version:u16=1 || kind:u8 || mode:u8=0 || kem:u16=0x0020 || kdf:u16=1 || aead:u16=3 || length:u32 || enc[32]`. Kind 1 is backup, 2 is event. Length is exact ciphertext length including the 16-byte AEAD tag. Maximum ciphertext is 64 MiB + 16; reject unknown codes, truncation or trailing bytes. One HPKE Base message at sequence zero with fresh encapsulation. `info` is `autarke/m5/backup\0` or `autarke/m5/event\0`. AAD is all 54 header bytes.

Decrypted body `M[160] || D[113] || signature[64] || JSON bytes`. Signature is Ed25519 over `info || M || D || JSON bytes` with the certified device seed. Preserve the exact JSON octets for verification, rather than reserializing to check the signature. Verify M and D, full expected manifest, signature and schema before exposing or applying state. Backup JSON has exactly `created` (u64 Unix seconds), `reference` (32 lowercase hex characters encoding 16 random bytes), `vault` (M4 vault schema), and `ledger` (required, `null` for operational-only, otherwise a Ledger object). A Ledger object requires `frames` (an array of lowercase hex ledger frames). The optional `anchor` may be omitted or set to `null`; both mean no anchor. Compatible readers must accept both, and writers may emit either. A non-null `anchor` must encode the signed continuity anchor in lowercase hex and satisfy the existing structural, signature and chain continuity checks. The vault retains its UUID, metadata, notes, trash and parameter history. No derived passwords or private custody material. Reject duplicate and unknown keys, invalid UTF-8/Unicode scalar values, invalid numbers and out-of-bounds inputs. Validate the existing vault contract and included ledger chain separately. Timestamps do not establish freshness. File size, header, path and filesystem dates are visible.

Use Rust hpke, ed25519-dalek and the existing HKDF; Python uses PyHPKE and cryptography, with no HPKE construction in application code. See RFC 9180 and RFC 8032. The experimental suite excludes post-quantum claims.

## Local transactions

Keep M4's atomic replacement and interprocess serialization. Store the enabled manifest, certificate, policy and encrypted ledger frames in a new encrypted local state format committed in the same file replacement as the vault model, with the old M4 schema still readable. Append and seal before publication of a credential change. Lock/cancel before replacement leaves old state. After rename, uncertain durability is resolved by reopening the file. An export uses no-clobber publication of a same-directory synced 0600 encrypted temporary. Coordinate external publication using a durable encrypted pending intent with generated filename and digest, retry by checking exact bytes, and reject conflicts. Ledger records a confirmed external backup only when publication is known to have succeeded. Multi-path exports can be partially published and must report which parts exist. Import verifies everything before confirmation, creates new device custody, and preserves any preexisting vault. Newly added Keychain items require compensating cleanup when no state commits.

The local version-2 container keeps the M4 magic, lengths, AES-GCM suite and HKDF file key, with version `2` authenticated in the header. JSON wrapper fields are `vault`, `manifest`, `certificate`, `policy`, `retentionDays` (optional), `ledger`, and `pending` (optional). Public metadata and encrypted frames are lowercase hex. `pending` contains generated filenames and SHA-256 digests of the exact encrypted outputs. The intent is persisted for all retention policies. Resolve by reselecting all outputs and matching digests, or use the seed to record an interruption. A successful export with history off clears the intent without a new backup event. Neither case deletes externally published files. The combined local JSON is capped at M4's 16 MiB. An oversized save fails without replacing the prior ciphertext.
