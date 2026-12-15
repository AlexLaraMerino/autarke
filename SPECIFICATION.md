# Protocol specification

## M6.1 network specification · 2026-12-15

M5 and the deterministic v1 remain the existing implemented contracts. The versioned [Autarké Network draft](NETWORK_PROTOCOL.md) specifies proposed transport, authority, event/discovery/epoch formats and gates. Its separate encrypted sync file and proposed optional epoch companion require owner approval. The existing `.autarke`, fragments, Ledger and recovery independently retain their established bytes and guarantees.

## Historical material

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/SPECIFICATION.md) · [Index](README.md)

Status: owner-approved M1 derivation specification; experimental, not audited · 2026-12-10

## Scope and approval

P-01–P-04 were approved by the owner on 2026-12-10. This document fixes the `autarke/v1` derivation bytes and the `domain-v1` normalization rules for M2. Approval is not a security guarantee or a stable public release. M3 adds independent local individual-password recovery without changing these bytes. Asymmetric conversions, storage, network and sovereign artifacts remain outside M1–M3. Only fictional seeds and credentials are permitted during development.

## P-01 — Root derivation

Decode the official English BIP39 mnemonic to its original **32 bytes** of entropy, with checksum validation. Do not use BIP39 PBKDF2, its 64-byte wallet seed or an additional passphrase. Generate new identity entropy only with the OS CSPRNG; M2 uses fixed public test entropy instead and does not provide production identity creation.

Apply complete HKDF-SHA256 per [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html). The salt is the exact 15 ASCII bytes `autarke/v1/root`, without NUL or newline. `PRK = HMAC-SHA256(key=salt, message=entropy)`. For each info below, independently expand to 32 bytes. Since SHA-256 outputs 32 bytes, `OKM = HMAC-SHA256(key=PRK, message=ASCII(info) || 0x01)`. The final byte is the HKDF block index, not ASCII `1`. Use established HKDF libraries; these equations specify their required behavior.

| Sector | Exact ASCII info | Output bytes |
| --- | --- | --- |
| Password Key | `autarke/v1/password` | 32 |
| Vault Key | `autarke/v1/vault` | 32 |
| Sync Key Material | `autarke/v1/sync` | 32 |
| Discovery Key | `autarke/v1/discovery` | 32 |
| Authority Key Material | `autarke/v1/authority` | 32 |
| Backup Key Material | `autarke/v1/backup` | 32 |
| History Key Material | `autarke/v1/history` | 32 |

Info strings have no length prefix, terminator or newline. Do not derive one sector from another. Asymmetric conversions are pending; sector bytes are not yet specified Ed25519/X25519 private keys. Mnemonic, entropy, PRK and sovereign private keys must not be persisted in operational software. Explicit public fixtures and test traces contain fictional roots only.

## P-02 — Serialization and HMAC stream

`u32be(x)` encodes an unsigned integer in exactly four big-endian bytes. `LP(b) = u32be(len(b)) || b`; lengths count bytes, not Unicode code points. No BOM, separator, NUL terminator, JSON, extra version field or newline belongs to the serialized message.

```text
prefix = LP(ASCII("autarke/v1/credential"))
      || LP(UTF8(canonical_domain))
      || LP(UTF8(exact_username))
      || u32be(revision)
      || LP(ASCII(profile_id))
message(counter) = prefix || u32be(counter)
block(counter) = HMAC-SHA256(key=PasswordKey, message=message(counter))
stream = block(0) || block(1) || ... || block(4294967295)
```

The context length is 21 (`00000015`). Revision is 1 through 4294967295 inclusive; default and initial revision are 1, never 0. Counter starts at 0 and increases once per block; revision and counter are distinct. Consume block bytes in digest order. Preserve unused block bytes across candidate boundaries. Generate a new block only when needed. After the last byte of counter 4294967295, a request for another byte fails with `counter_exhausted`; never wrap or reuse a block. Completing a password with that last byte succeeds. No small arbitrary retry cap is part of the protocol; caller cancellation may fail without producing an alternative password.

### Exact alphabets and profiles

```text
full = ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%&*+-_
alphanumeric = ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789
numeric = 0123456789
```

| Profile ID | Length | Alphabet size | Accept byte b when | Composition |
| --- | --- | --- | --- | --- |
| `standard-v1` (default) | 24 | 72 | b < 216 | At least one ASCII uppercase, lowercase, digit and symbol |
| `extended-v1` | 32 | 72 | b < 216 | Same as standard |
| `compatible-v1` | 16 | 62 | b < 248 | At least one ASCII uppercase, lowercase and digit |
| `pin-v1` | 6 | 10 | b < 250 | No composition constraint; retain leading zeros |

For each consumed byte, reject it if at or above the threshold; otherwise append alphabet[b modulo alphabet_size] to the candidate. Once the candidate has its profile length, accept it if composition holds. Otherwise discard the **entire** candidate and continue at the current stream position, including unused bytes of its current block. Do not reset counters, realign to blocks, recycle rejected bytes, or patch characters. Symbol means one of the ten exact full-alphabet symbols. Output is an ASCII string, including PINs. Whole-candidate rejection preserves uniformity over the profile's allowed strings under the pseudorandom-stream assumption; this is design reasoning, not a proof of implementation security.

A rotation computes a proposed new revision; the active revision changes only after explicit manual confirmation of the service password change. M2 has no state or rotation workflow; the caller supplies the revision. A six-digit PIN has only one million possibilities and needs a rate-limited target.

## P-03 — Exact domain-v1 grammar

The following deliberately small grammar is independent of system URL parsers. Input is a valid UTF-8 string consisting exclusively of printable ASCII U+0021–U+007E, excluding backslash. Reject spaces, controls and all non-ASCII anywhere, including discarded tails; do not trim, percent-decode, repair or perform IDNA conversion. Unicode paths may be entered separately as descriptive data in future applications. Punycode is accepted as explicit ASCII labels, without decoding or asserting IDNA semantic validity.

```text
input       = [ scheme ] authority [ tail ]
scheme      = "http://" / "https://"             ; ASCII case-insensitive
; authority ends at first "/", "?" or "#", or end of input
hostport    = hostname [ ":" port ]
authority   = hostport                          ; no userinfo, brackets or @
hostname    = label *( "." label ) [ "." ]
label       = alnum / alnum *61(ldh) alnum       ; 1..63 bytes
alnum       = ASCII letter / ASCII digit
ldh         = alnum / "-"
port        = 1*DIGIT                            ; decimal, value 1..65535
tail        = ( "/" / "?" / "#" ) *allowed_ascii
allowed_ascii = %x21-5B / %x5D-7E                 ; printable ASCII except backslash
```

`*61(ldh)` means zero through 61 inner characters. `allowed_ascii` is the same allowed input character set. A colon in the authority is exclusively a port separator; exactly one is permitted. Other schemes, scheme-relative `//host`, embedded credentials, empty hosts and ports are invalid. Tail text is otherwise opaque; `@` in a path/query is not embedded credentials. An unsupported scheme-like prefix fails authority validation, never falls back to another parser.

Normalize in this order:

1. Validate the entire input character set. Remove a supported scheme case-insensitively if present and split at the first tail delimiter.
2. Reject userinfo and malformed authority; separate the optional decimal port. Accept leading zeros on input, compare its significant digits to 65535 without integer overflow, require a positive value and render without leading zeros. Preserve every explicit valid port, including 80 and 443; absence is distinct from an explicit default port.
3. Remove **at most one** terminal hostname dot; a remaining terminal dot fails as an empty label. Lowercase ASCII letters. Validate labels and hostname length 1..253 bytes after this terminal-dot removal, before the optional www choice; the port is excluded. No initial/final hyphens, underscores or empty labels.
4. IPv4 dotted-decimal literals are deferred: reject exactly four all-decimal labels when every label, ignoring leading zeros, has value 0..255. Reject IPv6/bracket syntax. Numeric local names and numeric labels otherwise remain DNS labels; M2 does not resolve or interpret alternate IP spellings. No DNS or equivalence database is consulted.
5. Default `strip_www=false`. If the caller explicitly chooses true and the normalized host starts with `www.`, remove exactly that one prefix. Validate the result remains nonempty and is not a deferred IPv4 literal; for example, stripping `www.127.0.0.1` fails. Do not remove a standalone local name `www` or multiple prefixes recursively. Append the canonical port if present.

Examples: `HTTPS://WWW.Example.COM.:00443/a?x=1#f` → `www.example.com:443`; explicit strip choice → `example.com:443`. `example.com` and `example.com:443` are different identities; so are subdomains and suffixes. `localhost`, `xn--bcher-kva.example`, and `123` are accepted. `example.com..`, `https://user@example.com`, `a..b`, `http://[::1]`, `127.0.0.1`, `example.com:0`, `example.com:65536` and Unicode hostnames fail.

Retain the chosen canonical derivation domain permanently in future recovery metadata. The www choice and source URL need not be re-applied during recovery: supply the stored canonical domain with `strip_www=false`. Domain-v1 must be idempotent on its canonical results. Autofill origin authorization is separate and is not implemented here.

## P-04 — Mnemonic and username

Mnemonic import accepts only ASCII letters and separators SP (0x20), HT (0x09), LF (0x0A), CR (0x0D). “Line breaks” is explicitly CR/LF, not VT or FF. Remove leading/trailing separators and split runs of separators; lowercase ASCII A–Z. Require exactly 24 words from the official English BIP39 wordlist in its original index order. No abbreviation, automatic correction, Unicode normalization, non-ASCII, PBKDF2 or additional passphrase.

Map each word to its 11-bit index, concatenate 264 bits in word order (most significant bit first). The first 256 bits are the original entropy; the final eight bits must equal the first byte of SHA-256(entropy). Reject a mismatch. See [BIP39](https://bitcoin.org/bip/39/). The bundled wordlist is pinned by source and checksum in the test documentation; runtime never downloads it.

Username is a valid Unicode scalar sequence encoded as strict UTF-8, length 0..1024 bytes inclusive. Empty is allowed. Preserve case, spaces and original code-point sequence: no trimming, NFC/NFKC, case folding or newline repair. Reject C0 U+0000–U+001F and C1 U+007F–U+009F (DEL is explicitly included); reject unpaired surrogates/invalid UTF-8. Space U+0020, NBSP, combining characters, emoji and format characters remain valid. Warn without changing output for extreme spaces or invisible characters. M2 emits `edge_whitespace` for an initial/final Unicode White_Space character and `invisible_characters` for Unicode general category Cf or a White_Space character other than U+0020. Warning classification is advisory and not a derivation input. Future UI may warn about more invisible characters without changing v1 bytes.

For reproducible edge detection, White_Space is the fixed set U+0009–U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000–U+200A, U+2028–U+2029, U+202F, U+205F, U+3000; disallowed controls still fail first. Cf classification may follow the runtime Unicode database and does not affect validity or passwords.

## Test contract and failure rules

M2 uses a test-only newline-delimited JSON harness over stdin, not production credential storage or an application API. One object produces one result. Require explicit `--public-test-vectors` to expose entropy, PRK, all sector keys, serialized messages, blocks, consumed/rejected positions and failed candidates. Never pass real roots to this harness. Requests are bounded to 64 KiB per JSON line, including the terminating LF when present; larger input is an adapter error, not a different password. Framing lengths remain u32; domain output is at most 259 bytes and username at most 1024 bytes.

Unknown fields, operations, versions and profiles fail; booleans/floats are not integer revisions. No password is returned on any error. Stable error classes: `invalid_request`, `invalid_domain`, `invalid_username`, `invalid_revision`, `invalid_profile`, `invalid_mnemonic`, `invalid_entropy`, `counter_exhausted`. Errors do not echo user input. Validate domain, username, revision, profile and mnemonic before deriving. Reject duplicate JSON fields and malformed UTF-8. A future adapter may impose explicit cancellation/resource errors without silently selecting another output.

Public fixtures must include zero/FF/sequential fictional entropy, all sector outputs, PRK, exact prefix and per-block messages/HMACs, rejection positions, candidate boundaries, composition rejection and final passwords. Include all profiles, leading-zero PINs, revision extremes, 1024-byte usernames, Unicode distinctions, domain boundaries and malformed inputs. Synthetic stream tests cover bytes at every rejection boundary and counter exhaustion without computing 2^32 blocks. RFC 5869 and public BIP39 known answers anchor the primitives/encoding independently of cross-language agreement.

## Outside this milestone and security limits

M3 implements an experimental recovery HTML interface and a terminal interface. M4 adds experimental native vault/generation and operational parameter retention as specified below; real secure-custody acceptance passed on the recorded Mac. Network, asymmetric conversions, sovereign history and full `.autarke` recovery remain later milestones. Keep legacy specifications and recovery vectors; reject unknown versions without fallback. Root compromise, malware, lost metadata, revocation limits and short-PIN risks remain in [Risks](RISKS.md). M2 matching vectors verifies only tested interoperability, not key separation, side-channel safety, secure erasure or an independent audit.

## M3 recovery interface contract

The owner provisionally accepted the experimental M1/M2 result and authorized M3. The protocol is still `autarke/v1`, normalization `domain-v1`; no cryptographic field, alphabet or version has changed.

`recovery.html` is a standalone file opened directly with `file://`. Its code, styles and English wordlist are inline; no server or runtime package is needed. The JavaScript protocol implementation is independent from Rust/Python and uses Web Crypto SHA-256, full HKDF and HMAC. It derives only the Password Key as a nonextractable CryptoKey; ordinary recovery does not materialize PRK or other sectors as output. A checksum of the bundled dictionary is checked before enabling recovery. No fallback cryptographic implementation or downgrade is provided if Web Crypto is unavailable.

Inputs are mnemonic, source domain, explicit keep/remove-one-www choice, exact username, revision and fixed profile ID. The canonical domain preview is the domain actually serialized. Browser textareas retain forbidden line breaks so validation rejects them rather than silently deleting them as single-line inputs can. HTML can normalize CRLF to LF, but both are invalid in domain/username and equivalent permitted mnemonic separators; accepted derivation bytes do not change. Revision input accepts 1–10 ASCII decimal digits within u32 bounds. The user must preserve all recovery parameters; a correct mnemonic does not identify the right service revision automatically.

The result starts hidden. Show/hide and explicit copy are available. Any parameter edit invalidates the old password. The mnemonic field clears on submission; explicit clear empties mnemonic, domain, username and result and restores defaults. Page hide/exit/BFCache restore events and two-minute inactivity trigger best-effort field cleanup; a shown result hides after 30 seconds. A generation token cancels stale asynchronous results after an edit or clear. There is no storage API, telemetry, form submission, network call, or automatic clipboard access in release code. Clipboard erasure requires a separate explicit action and cannot clear history.

`recovery_cli.py` is a separate interactive Python entrypoint. It uses a traceless recovery path, sharing validated Python parsing/framing helpers but not invoking experimental trace adapters. It requires a TTY, refuses secret command arguments and redirected input/output, hides mnemonic/username input, previews the canonical domain and reveals the password once only after SHOW/MOSTRAR. All prompts are bilingual. CLI input is line-oriented: enter each response, including all 24 mnemonic words, on one line; multiline pastes are unsupported. Pending TTY input is flushed best effort at exit. Python and its documented dependencies/files are needed; it is not a single-file standalone executable.

Neither entrypoint emits PRK, sector keys, HMAC blocks or rejected candidates in ordinary use. Neither provides vault recovery, secret generation or root custody. Immutable strings, native key objects, terminal/browser internals and OS copies cannot be securely erased by these tools. CSP restricts this file's behavior, not a malicious author's ability to replace both code and policy. See [Security](SECURITY.md), [Testing](TESTING.md) and [Milestone report](MILESTONE_REPORT.md).

## M4 — implemented and experimentally accepted

P-06.1–P-06.8 were specified before implementation on 2026-12-10. Real acceptance completed on 2026-12-13; [evidence](M4_ACCEPTANCE.md). The exact binary/schema/transaction contract remains [Vault format](VAULT_FORMAT.md). Derivation v1, normalization v1 and approved recovery vectors are unchanged.

SwiftUI calls the traceless Rust runtime in process. Only Password Key/Vault Key are derived for operational custody. New identities use 256 OS-random bits and a read-only 24-word BIP39 phrase, with confirmation of words 1/12/24. Restoration validates BIP39, authenticates any existing vault before key repair and requires explicit authorization to create a missing empty vault. Root material is discarded after success/cancel/lock.

Title/URL/display username/notes are descriptive. Domain, exact UTF-8 username, revision and profile determine the password; canonically equivalent Unicode byte sequences remain distinct in Swift state/equality. Renewal stages old/new outputs, requires explicit confirmation and retains previous parameters encrypted. The external-service acknowledgement was exercised only as a fictional simulation. Conventional generation is independent: 8..128 characters, default 24/all groups, byte/whole-candidate rejection, at least one of every selected group; invalid/empty masks fail. The seed alone cannot recreate conventional passwords or notes.

Production creates Data Protection Keychain items with synchronizable=false and AccessControl(WhenUnlockedThisDeviceOnly,userPresence). Actual reads validate public accessibility/synchronization attributes and use the persisted ACL with LocalAuthentication. Opaque SecAccessControl object equality is not used as a policy parser. Real positive, silent-denial and cancellation evidence is recorded separately from injected failures.

Lock invalidates work/auth and clears state/results. Defaults are 300-second activity timeout and 30-second still-owned clipboard expiry; adjustable bounds 30..3600 and 10..300 seconds. Focus loss alone does not lock. EN/ES and system/light/dark are available. No sovereign envelopes/history, network or M5 implementation was added.

## M5 experimental portable formats

The existing deterministic protocol remains v1. The M5 formats independently version the sovereign backup, 2-of-3 ciphertext shares and encrypted Ledger. The exact byte layouts, suites, JSON rules and permissions are in [Sovereign Backup](SOVEREIGN_BACKUP_FORMAT.md), [Distributed Backup](DISTRIBUTED_BACKUP_FORMAT.md) and [Ledger](LEDGER_FORMAT.md). See the [M5 report](MILESTONE_REPORT.md) for validation status.
