# Binary formats, authority and Ledger

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Guide to the wire contracts.** Unsigned integers, big-endian. Lengths count bytes and there is no extra padding. In M5 contexts `\0` is one NUL byte. The kit preserves the normative formats and their exact schemas.

## Binary layout {#layout}

```text
vault.bin v1/v2
0       8       10      12      16          48        60           60+N
magic8 | ver:u16 | suite:u16 | N:u32 | salt[32] | nonce[12] | ciphertext[N] | tag[16]

manifest = authority_pk[32] || backup_pk[32] || history_pk[32] || signature[64]
cert     = device_pk[32] || serial[16] || permissions:u8=3 || signature[64]

AUTARK5 envelope
0       8        10   11   12      14      16       18      22       54
magic8 | ver:u16 | kind:u8 | mode:u8 | kem:u16 | kdf:u16 | aead:u16 | C:u32 | enc[32] | ciphertext[C]

AUTKPART
magic8 || version:u16 || set[16] || index:u8 || total:u8 || threshold:u8
       || N:u32 || share[N] || SHA256(all preceding bytes)[32]

Ledger frame = event_id[16] || previous_hash[32] || certificate[113]
               || C:u32 || kind_2_envelope[C] || device_signature[64]
Ledger anchor = next_previous_hash[32] || authority_signature[64]
```

## Local vault and transactions {#vault}

Magic `AUTARKE\0`, suite 1, AES-256-GCM. N is the JSON/ciphertext length excluding tag, 1..16 MiB. The 60-byte header is AAD. The 32-byte operational Vault Key feeds HKDF-SHA-256 with header salt and exact ASCII info `autarke/v1/vault-file` (without NUL), output 32. Salt and nonce are fresh OS CSPRNG values. Authenticate before parsing JSON; reject incompatible versions, keys, lengths or schemas. The v1 schema stores UUID and credentials under specific limits. The v2 local wrapper keeps vault v1 plus `manifest`, `certificate`, `policy`, `ledger`, `retentionDays` and `pending` according to optional-field rules. The 16 MiB limit applies to combined JSON.

macOS locks a stable file and compares last ciphertext to catch stale state. It creates a same-directory exclusive encrypted temporary file, writes and syncs, renames and syncs the directory. After uncertain post-replacement state, reread and authenticate. Atomic replacement does not prevent all physical failures or replay of an old authentic state. Interrupted enrollment only resumes an attributable stage. Export intent retains names and digests until reconciliation without overwriting existing external files.

## Authority, envelope and authentication {#sovereign}

Authority is an Ed25519 seed; Backup and History separately feed X25519 `DeriveKeyPair`. SHA-256 of the Authority public key identifies the sovereign identity, separate from the operational UUID. The device seed is fresh, certified with permission mask 3 (backup and event) and excluded from backups. Compare the full manifest to the phrase-derived manifest on restore and the locally pinned manifest during operation. M5 certifies installations; M6 pairing, epochs and revocation remain pending.

```text
manifest signature: ASCII("autarke/m5/manifest\0") || manifest[0:96]
certificate signature: ASCII("autarke/m5/device\0") || SHA256(manifest) || cert[0:49]
envelope signature: info || manifest || certificate || exact_JSON_octets
frame signature: ASCII("autarke/m5/chain\0") || frame_without_signature
anchor signature: ASCII("autarke/m5/cut\0") || SHA256(manifest) || next_previous_hash
```

Envelope magic is `AUTARK5\0`, version 1. Kind 1 is backup and kind 2 event. HPKE Base mode 0, KEM `0x0020` DHKEM(X25519, HKDF-SHA256), KDF 1 HKDF-SHA256, AEAD 3 ChaCha20-Poly1305. One operation with fresh encapsulation at sequence zero. AAD is all 54 header bytes. Exact info `autarke/m5/backup\0` or `autarke/m5/event\0`. C includes a 16-byte tag, capped at 64 MiB + 16; file cap is 64 MiB + 70. Base encrypts to a recipient. Identity and author verification additionally depend on Autarké signatures and certificates. After opening, require `manifest[160] || certificate[113] || signature[64] || exact_JSON_octets` and verify signatures before applying schema. Backup fields: `created`, `reference`, `vault`, `ledger`. Reject unsupported selectors and unknown, duplicate or inconsistent fields. Do not reserialize for signature verification. [RFC 9180](https://www.rfc-editor.org/rfc/rfc9180.html#section-5.1.1)

## Distributed shares {#shares}

Version 1, indices 1–3, total 3 and threshold 2. Split the already encrypted envelope only, over GF(2^8) modulo `0x11b` with an independent uniform coefficient per byte. Each share is N+65 bytes. Reject duplicates, distinct sets, and inconsistent headers, sizes or checksums; with three inputs require all three reconstructions to agree. Checksum detects accidental corruption. After interpolation check the envelope and use the phrase to authenticate and decrypt. A single share cannot reconstruct. Storage is roughly three times the source, and the maximum-size structural test did not verify full recovery performance on every implementation.

## Ledger, cuts and completeness {#ledger}

An event frame links SHA-256 of the entire previous frame (32 zero bytes without a predecessor or anchor), certifies its author and carries a kind 2 envelope for History. Verify unique ID, order, permissions and matching inner/outer author certificate. Schema: `id`, `previous`, `created`, `action`, `record`. No passwords are stored. Limit 4,096 events and 8 MiB raw. History off is the default, full is opt-in and limited retention uses 1–3,650 days in the UI. A cut requires the phrase and an Authority anchor; cancellation or pre-commit interruption preserves the prior committed state. Reading encrypted history needs sovereign authorization. The chain and signatures check present events and order; a valid old prefix can verify without an external trusted head. It cannot prove completeness or immutability. [Threat model](threats.md).

A Ledger object requires `frames` (an array of lowercase hex ledger frames). The optional `anchor` may be omitted or set to `null`; both mean no anchor. Compatible readers must accept both, and writers may emit either. A non-null `anchor` must satisfy the existing structural, signature and chain continuity checks. The backup must still contain the top-level `ledger` field, which may be `null`.

## Findings resolved in W4.1 {#findings}

**W4-D01.** The original wording implied both `anchor` and `frames` were required. Rust and Python read authenticated backups using either representation of an absent anchor, and Swift's encoder omits a nil anchor. The owner approved the rule above to preserve compatibility with those backups.

**W4-D02.** A historical Spanish paragraph said “path and digest”. The corrected text matches the English specification, local v2 and `ExportIntent`: generated file names and SHA-256 digests of the encrypted outputs, with absolute paths excluded from the persisted intent.
