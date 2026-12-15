# Vault format — M4 experimental v1

[Español](docs/es/VAULT_FORMAT.md) · [Index](README.md)

Specified before implementation, 2026-12-10. P-06.1–P-06.8 are approved directions, not verified guarantees. Password derivation v1 and M1–M3 fixtures are unchanged. Only fictional data are authorized.

## Exact binary container

All integers are unsigned big-endian. No padding or trailing data. Magic is the eight bytes `41 55 54 41 52 4b 45 00` (`AUTARKE` then NUL).

| Offset | Bytes | Value |
| --- | --- | --- |
| 0 | 8 | Magic |
| 8 | 2 | Format version = 1 |
| 10 | 2 | Cipher suite = 1 (HKDF-SHA256 / AES-256-GCM) |
| 12 | 4 | Ciphertext/plaintext byte length N, 1..16777216 |
| 16 | 32 | Fresh OS-random salt |
| 48 | 12 | Fresh OS-random nonce |
| 60 | N | Ciphertext |
| 60+N | 16 | Full GCM authentication tag |

Total length is exactly N+76. All 60 header bytes are AAD, including length, nonce and salt. Reject wrong magic, unknown version/suite, impossible lengths, truncation and extra bytes before allocation/decryption. Authenticate before parsing or returning any plaintext. Authentication failure is never an empty vault.

For every full write: HKDF-SHA256 Extract+Expand with IKM=32-byte Vault Key, salt=header salt, info=exact ASCII `autarke/v1/vault-file`, L=32. Encrypt the UTF-8 JSON with this subkey, header nonce and full-header AAD. Salt and nonce are independently refreshed with OS CSPRNG; any randomness error aborts. No previous subkey is reused intentionally. Collision probabilities and implementation/RNG faults remain risks. This local file is `vault.bin`, never `.autarke` (reserved M5).

## JSON schema 1

Root exact fields: `schema` integer 1, `identity_id` random UUIDv4 lowercase string, `credentials` array (maximum 10000). Unknown/duplicate fields fail. Optional fields may be absent or null; no other implicit defaults or upgrades. UTF-8 and Unicode scalar validity are required. No index or user metadata is persisted separately.

Credential exact fields: `id` random UUIDv4 (unique), `title` (<=256 UTF-8 bytes), `url` (<=2048), `display_username` (<=1024), `notes` (<=16384), `favorite` boolean, `kind` (`deterministic` or `conventional`), `created_at`/`modified_at` nonnegative Unix seconds with modified>=created, optional `deleted_at` constrained to created_at..modified_at, optional `derivation`, `history` array (<=1000), optional `password`.

Deterministic: derivation required, password forbidden, history holds previous parameter sets only. Conventional: nonempty password <=4096 UTF-8 bytes without C0/C1/DEL, no derivation and empty history. Notes may have line breaks; arbitrary password control characters are explicitly unsupported. Title/URL/display username are descriptive and do not feed derivation.

Parameters exact fields: `protocol`=`autarke/v1`, `normalization`=`domain-v1`, `original_domain` (<=65536 UTF-8 bytes), `domain` canonical, `username` exact, `revision` 1..4294967295, `profile` approved v1 ID. Canonicalization of original with either explicit www choice must equal stored canonical domain; recovery uses the stored canonical value without stripping again. All existing derivation validation applies. Previous parameter sets remain encrypted until the credential is permanently purged; no passwords are added to history. This is ordinary operational retention, not sovereign history.

Rotation/renewal is staged in memory with old and candidate passwords. Only explicit confirmation of the external service change commits new parameters and appends the previous set. Cancel/lock leaves the active tuple unchanged. Duplicate tuples are warned, never silently merged. Trash uses deleted_at; restore clears it. Permanent purge requires explicit confirmation, with no promise to erase old snapshots/backups.

## Filesystem and transaction rules

Application Support/Autarke contains `vault.bin`, nonsecret `preferences.json`, and a stable `.vault.lock` (additional file justified by interprocess exclusion). Directory mode 0700, vault/temp/lock mode 0600. No plaintext temporary file, metadata index or root secret is written. Reject symlinks/nonregular protected files. Keep a snapshot of the last ciphertext for optimistic comparison under flock; mismatches fail instead of overwriting another process's edits.

Commit: validate full proposed state; encrypt; create same-directory exclusive random temp; write completely; fsync and F_FULLFSYNC; atomic rename; fsync directory; then report success. Failure before replacement preserves the previous vault. Failure after replacement is an uncertain commit: lock and reread/authenticate; never claim it was an empty/no-op vault. Tests inject interruptions but do not simulate every hardware power failure. Temporary leftovers are encrypted and never silently promoted.

Keychain has two separate fixed accounts, password and vault, bound to the application service/authorized signing group. Both use Data Protection=true, synchronizable=false and AccessControl(WhenUnlockedThisDeviceOnly,userPresence). No weaker fallback. Initial creation holds the file lock; add keys only if absent, never update unknown items. On partial failure retain any existing vault, clean up only newly created keys when no vault was committed, and show recovery-required state if cleanup is incomplete. A vault with missing keys is preserved and requires seed restoration; a wrong seed never replaces it. With no vault, empty-vault creation requires explicit authorization. A partial key set is never silently treated as a fresh identity.

Identity deletion requires confirmation plus fresh authenticated key access. Keep the encrypted file if any key deletion fails; if keys are gone but file deletion fails, restoration with the mnemonic can recover it. No sovereign backup is created. Keychain/device loss can lose conventional data until M5. Authenticated encryption cannot detect a replay of an old authentic file without a separate trusted freshness anchor.

## Native boundary and lifecycle

Choose a small C ABI over UniFFI: fixed operation codes, bounded borrowed buffers, owned result buffer and one explicit zeroizing release. No generator/runtime dependency or IPC process; Swift never implements deterministic crypto. Ordinary ABI operations are new mnemonic, derive only Password/Vault keys, derive password, seal/open vault, conventional generator and canonicalize domain. There is no PRK/trace operation. Trace code is excluded from the production library feature build.

Swift owns Keychain/LocalAuthentication, filesystem, clipboard and SwiftUI. Authentication is attached to actual SecItem key retrieval; UI state alone is insufficient. Loaded keys/state are transient. Sensitive actions require confirmation; identity deletion also reauthenticates. Manual/sleep/screen lock and five-minute inactivity discard state/keys, invalidate auth and pending callbacks; loss of focus alone does not lock. Clipboard clears after 30 seconds only if pasteboard changeCount still matches the app's write. Preferences contain only language, appearance and bounded timeout intervals.

Memory clearing is best effort across Rust/Swift/COW/native crypto/OS copies. Data Protection key access depends on valid signing, authorized entitlements and provisioning; report failures rather than downgrade. Actual system tests and simulated tests must be reported separately. No independent audit or production readiness is claimed.
