# Decision register

**Current review:** M5 experimentally accepted on 2026-12-15. M6.1 decisions below need owner approval before implementation.

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/DECISIONS.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

## How to read status

**Confirmed**: explicit product requirement from the project brief; not a claim of technical validation. **Proposed**: design recommendation requiring review. **Pending**: unresolved choice or contradiction. **Future**: intentionally outside the current milestone. **Known risk**: documented exposure. **Verified guarantee**: requires evidence; none exist yet. Decision identifiers are shared across languages. English and Spanish must evolve together; neither translation silently overrides the other.

## Confirmed requirements

| ID | Requirement |
| --- | --- |
| C-01 | Free, intended fully open source, voluntary Bitcoin donations only; no servers, telemetry, advertising, subscriptions or premium tiers |
| C-02 | Offline essentials, independent recovery, no external user registration; clarify developer distribution accounts in P-07 |
| C-03 | 256-bit OS entropy encoded in 24 BIP39 words; original entropy is the root input; no persistent root or sovereign private keys |
| C-04 | Full HKDF-SHA256 and independent versioned sectors; no custom cryptographic primitives; construction still requires review |
| C-05 | Deterministic passwords not stored, conventional random passwords encrypted; recovery parameters preserved |
| C-06 | Local AES-256-GCM vault and OS-protected operational keys; verify implementation before claiming security |
| C-07 | English/Spanish project material, English code, macOS first, protocol before application |
| C-08 | Sovereign actions require mnemonic; device revocation never reactivates an old installation identity |
| C-09 | No silent password conflict resolution, seed transfer or required Internet services |
| C-10 | No commits, repository publication or overwriting existing work without authorization |

## Owner-approved derivation decisions — 2026-12-10

These four decisions are approved requirements, not verified security guarantees. Exact bytes and grammar are in [Specification](SPECIFICATION.md).

| ID | Approved decision | Evidence and remaining scope |
| --- | --- | --- |
| P-01 | Original 32-byte English BIP39 entropy; full HKDF-SHA256, ASCII salt `autarke/v1/root`, seven exact info strings, 32-byte outputs | Rust/Python intermediate results agree on public fixtures; asymmetric conversions remain pending for later milestones |
| P-02 | Length-prefixed u32be framing, counters from 0, fixed alphabets/profiles, rejection thresholds 216/248/250, full-candidate composition rejection, revision 1..4294967295 | Public traces and synthetic boundary tests pass; M4 adds staged manual rotation confirmation |
| P-03 | Exact ASCII-only domain-v1 grammar, conservative explicit www choice, retained explicit ports, one terminal dot, no implicit Unicode conversion or IP literals | Positive/negative cases and canonical idempotence tested; future autofill origins remain separate |
| P-04 | English BIP39 checksum-validated 24 words; ASCII separators/case import, no PBKDF2/passphrase; exact UTF-8 username up to 1024 bytes without controls | Independent BIP39 round trips and UTF-8 boundaries tested; M4 adds experimental OS-random generation; actual custody passed experimental M4 acceptance |

### Clarifications resolved during M1 review

The owner requested an exact grammar. This review makes CR/LF separators explicit, rejects DEL, restricts the whole domain/URL input to printable ASCII excluding backslash, accepts leading-zero input ports but emits canonical digits, defines dotted-decimal IPv4 exclusion, and rejects an explicit www removal that would produce such an IP literal. Punycode is syntactic ASCII only, not a claim of IDNA validation. Cf/whitespace warnings are advisory. Context lengths are computed from the exact strings: root salt 15 bytes; credential context 21 bytes. Counter exhaustion fails only when another byte is requested after the final block. These details resolve grammar and boundary behavior without changing approved cryptographic strings or algorithms.

## Decisions beyond derivation

| ID | Question / proposal | What closes it |
| --- | --- | --- |
| P-05 | Sovereign history/backup HPKE suites, key bindings and envelopes; avoid ordinary Vault Key decrypting sovereign artifacts | Reviewed permission/key matrix and cross-tool recovery format |
| P-06 | P-06.1–8 approved/implemented; M4 experimentally accepted 2026-12-13 | Real local acceptance passed; not a general security guarantee |
| P-07 | L0 licensing model approved. Rights notices, brand provenance, target-specific dependency review and distribution channel terms remain open. | [Policy](LICENSING.md) · [Release review](docs/licensing/PUBLICATION.md) |
| P-08 | Event sourcing/DAG, certificates, pairing, revocation cutoffs and random epoch recovery | Separate reviewed network protocol and partition/conflict tests, after local milestones |
| P-09 | Deletion versus immutable history and old backups | Explicit retention, key lifecycle, compaction and honest deletion limits |
| P-10 | Permanent compatibility versus insecure legacy algorithms | Version policy retaining explicit recovery with risk warnings and no silent downgrade |
| P-11 | Security reporting and independent review arrangements | A monitored confidential contact and documented review scope before publication |

## Initial architectural findings

1. **Recovery is conditional.** The seed does not contain account metadata, random passwords, notes or random sync epochs. Recovery requires exact parameters or an intact file and all required wrapped epoch material. Store and test those artifacts.
2. **Revocation is limited.** Anyone with Password Key can continue deriving known passwords; rotating sync epochs does not rotate Password Key or service credentials. Seed compromise permits sovereign reauthorization. Use manual password changes and, for root compromise, identity migration.
3. **Write-only history is a later-read property.** Encrypt to a public sovereign recipient and authenticate writers independently. Devices can still keep plaintext they authored; chain links cannot establish archive completeness.
4. **Deletion conflicts with an immutable archive.** Retention and key destruction may improve deletion, but do not erase old exports, copied keys or snapshots. Do not promise both permanent complete history and unconditional erasure.
5. **Offline partitions limit freshness.** A DAG, certificates and signatures cannot deliver unseen revocations or prove the newest global state. Show uncertainty and require explicit reconciliation.
6. **Normalization is part of cryptography.** Platform parser defaults can break recovery. Preserve explicit canonical parameters and versions; separate autofill origins from derivation aliases.
7. **Availability of software is not an audit.** Matching reference outputs and established primitives do not prove a secure composed protocol.

## L0 — licensing and open-source policy · 2026-12-15

The owner approved MIT for the Rust engine, independent implementations, recovery, synchronization, original vectors and website code. Official applications, the full CLI/TUI and official extensions are GPL-3.0-only. Documentation, specifications, Knowledge and Virgil are CC-BY-SA-4.0. Visual identity follows a [separate policy](TRADEMARKS.md). The [founding commitment](LICENSING.md#founding-commitment) keeps official releases free of charge and funded exclusively by voluntary Bitcoin donations while preserving commercial rights under their licenses. Release review remains open in P-07.

## Preliminary licensing and Apple review — 2026-12-10

*Historical record predating L0.*

MIT for reusable components and GPL v3 for applications remain proposals, not adopted licenses. Review the exact versions, dependency graph, static/dynamic linking, source obligations, rights ownership and ability to grant any additional permission. No blanket compatibility conclusion is made.

Apple publishes distinct developer and distribution agreements, which must be reviewed per intended channel: [Apple agreements](https://developer.apple.com/support/terms/). Its [developer account overview](https://developer.apple.com/help/account/basics/about-your-developer-account) demonstrates that developer accounts are part of the platform workflow. Direct macOS distribution, store distribution and iOS distribution require separate assessments. Do not claim identical constraints or unconditional GPL compatibility for all three.

The [GPL v3 text](https://www.gnu.org/licenses/gpl-3.0.html) must be checked against the selected channel's actual conditions, including restrictions on recipients and installation requirements where applicable. Automated retrieval of this GNU page failed during the initial review; this legal comparison is incomplete. No definitive legal determination is recorded.

For local M4 signing the owner explicitly authorized their Apple Developer account, registered Mac and supplied profile/certificate. No external end-user account is required for operation or independent recovery. Public distribution/license choices remain in P-07; this local authorization does not resolve them or eliminate OS-vendor dependencies.

## Future work and evidence

Wallet excluded from MVP. Post-quantum migration, other platforms, optional providers and advanced transports remain future work. M1 derivation is specified and M2 Rust/Python experiments passed 27 fixed vectors, 4875 cross-language cases per implementation and local unit tests under OS-enforced network denial. See [Testing](TESTING.md) and [Milestone report](MILESTONE_REPORT.md). This is reproducible local test evidence, not an independent audit or production recovery rehearsal. P-05 and P-07–P-11 remain open; the local M4 gate of P-06 is closed.

## M3 authorization and implementation decisions — 2026-12-10

The owner provisionally accepted experimental M1/M2 and authorized individual recovery only. Implemented: independent JavaScript with Web Crypto, standalone bilingual dark HTML, embedded English BIP39 dictionary and hash-based CSP; a distinct interactive traceless Python CLI. No production security guarantee or public release is approved. No vault, network, history, native GUI or secret generation was added.

Ordinary recovery derives only Password Key. Browser keys are nonextractable Web Crypto objects; this does not protect against a malicious page using them or a compromised endpoint. No diagnostic trace interface is shipped in the HTML. Developer synthetic tests instrument the source outside the release bundle. CLI reuses Python parsing helpers and has its own traceless stream; it is not claimed to be a fourth independent protocol implementation.

CSP hashes allow only the bundled script/style, with network, remote resources, workers, forms and base URLs denied. Meta CSP cannot enforce `frame-ancestors`; it is not falsely included. The UI also refuses recovery in a frame or non-file origin. These are local defenses, not authenticity checks. A companion SHA-256 and deterministic build help compare known copies; a trusted distribution/signing process remains pending under P-07/P-11.

Local validation passed in Chromium and WebKit, including IP traffic denied by the OS with Unix-domain IPC permitted for browser coordination. Native Safari passed a limited manual local smoke test; full Safari automation was not enabled. Downloaded Playwright Firefox 146.0.1 could not start: sandbox extension permission failure plus SWGL framebuffer error. Firefox compatibility is unverified, not declared failed cryptographic interoperability. Resolve before claiming support.

## Official project domain

**Confirmed by owner:** `autarkeproject.org` is the official project domain, acquired **10 December 2026**. This records the supplied acquisition fact; no registrar, DNS, hosting, email, certificate, website or publication action has been performed. Domain ownership does not authenticate a recovery file or constitute an audit. No security contact address is inferred from it.

## P-06.1–P-06.8 — experimental acceptance, 2026-12-13

Local M4 acceptance is complete on the recorded Mac. This closes the M4 implementation gate of P-06, not a general security guarantee or public-distribution decision. [Acceptance](M4_ACCEPTANCE.md) separates actual OS behavior, owner-assisted tests and simulations.

| Decision | Implemented choice and justification |
| --- | --- |
| P-06.1–2 | DP Keychain, non-synchronizable, WhenUnlockedThisDeviceOnly/userPresence; only two operational keys. System password/Touch ID, silent denial, cancellation and fresh identity-deletion access tested. |
| P-06.3–4 | Strict authenticated file, full HKDF/fresh salt+nonce, 0700/0600, flock/stale ciphertext comparison, fsync/F_FULLFSYNC and atomic rename. Extra lock file prevents incompatible writers; uncertain commits fail closed. |
| P-06.5 | Cancellation/generation tokens and clearing reject late results; bounded timers and pasteboard changeCount avoid clearing replacement content. Real manual/idle/screen/sleep paths tested; physical erasure unclaimed. |
| P-06.6 | Two concrete record kinds, staged confirmed renewal, encrypted previous parameters and reversible trash/confirmed purge. No database/event framework. |
| P-06.7 | Seven-operation C ABI over UniFFI avoids a generator/runtime dependency for this small interface. Bounded borrowed inputs, explicitly owned/zeroized output, fixed statuses and unwind containment; manual ownership still requires review. Swift owns OS services, Rust crypto; no IPC/child-process crypto or Swift crypto duplication. Trace feature excluded from production. |
| P-06.8 | OS CSPRNG and rejection sampling, independent group mask, 8..128/default 24. No deterministic protocol change. |

Two real integration defects were corrected: the profile lives in Contents, not Resources; CFEqual on persisted/constructed opaque ACL objects is not semantic policy verification. Creation flags were not weakened. Public metadata and protected SecItem retrieval are used; actual negative/positive tests supplement them. Text-editor accessibility labels were added in both languages.

Developer-account use for this local signed M4 build was explicitly authorized by the owner. P-07 licenses/public channels, P-05 sovereign backup, independent review and the missing original centaur asset remain open. No M5 or release permission follows from acceptance.

## M5 implementation decisions · 2026-12-14

- P-05.1–3, P-05.7. Reuse separate HKDF sectors. Use library RFC 9180 Base HPKE, RFC 8032 Ed25519 and independent random certified device keys. Bind type and suite to the header and authenticate the exact JSON octets.
- P-05.4–6, P-09. Commit encrypted vault and ledger together, record external publication intent, and require seed authorization to cut historical prefixes. Start with credential history disabled. A limited policy requires an explicit seed-authorized cut.
- P-05.8–9. Implement Rust and Python independently. Keep the existing HTML for individual recovery. Sovereign browser recovery remains deferred pending review of an offline library and bundling approach. Split ciphertext with fixed 2-of-3 GF(256) interpolation and uniform coefficients.
- Use an isolated, provisioned test target with separate local paths and Keychain service for signed fictional restoration. Acceptance remains pending.

## M5 acceptance decisions

Keep the existing wire and local limits. Show exact committed state usage, decoded frame bytes and event count, warning at 80% of any of the three. Reject an oversized write before publication and require explicit deferral or authorized compaction. Named signed QA slots isolate their records and device keys. Keep the upstream gf256 documentation failure visible in the shipping feature set. [Acceptance evidence](M5_ACCEPTANCE.md).

## M5 interrupted enrollment and reconciliation

Use a locally encrypted v2 candidate under the existing vault lock before custody changes. Resume only after explicit selection, phrase verification and attributable protected checks. Existing protected entries are never deleted during repair. Compare external outputs by digest in a read-only preview and verify them again before atomically recording publication. [Closure evidence](M5_ACCEPTANCE.md).

## M6.1 review decisions

**2026-12-15.** M5 experimentally accepted. The owner authorized design of P-08.1–P-08.14. The rules below are proposals awaiting explicit approval. Earlier statuses in this register are historical.

| Requirement | Proposed choice |
| --- | --- |
| P-08.1, P-08.7, P-08.9 | Pinned M5 manifest, independent device keys, immutable certified identities, exact signed cut, union of known retirements and new keys after revocation |
| P-08.2, P-08.3 | 120 s single-use QR, full TLS mutual roster pins, HPKE proof, local TCP, measured Apple P2P, manual fallback |
| P-08.4, P-08.14 | Link-scoped rotating HMAC beacons, literal endpoints, no Internet/relay fallback, disable leaking or unenforceable adapters |
| P-08.5, P-08.6, P-09 | Bounded per-record DAG, credential-group conflicts, explicit resolution, owner-approved snapshot/epoch cut, keep historic password material out of new snapshots |
| P-08.8 | Independent random epoch keys, individual HPKE distribution and optional separate sovereign companion |
| P-08.10–12 | Automatic/manual/isolated Network modes, separate system-enforced Offline build, AirDrop only as optional file hand-off |
| P-08.13 | Three aesthetic official-centaur QR variants, ordinary alternative, deliver art in Web and verify in M6.4 |

Owner approval needed before implementation:

1. Adopt the versioned CBOR/object grammar, one X.509 Ed25519 wrapper and roster-pinning TLS design. Validate provider/Keychain integration with a prototype only after approval. Keep phrase out of device communications.
2. Adopt explicit cut/rebase semantics, fail-closed fork union, per-record conflict grouping and bounded checkpoint policy, including paused shared writes when limits are reached. Approve an encrypted local state extension compatible with the M5 recovery contract before its storage is implemented.
3. Approve the separate `.autarkesync` package and optional `.autarkeepoch` recovery companion. M5 artifacts remain readable unchanged. Decide whether to enable sovereign epoch companion export and its retention defaults.
4. Approve the planned Network entitlements and bootstrap/paired consent policy. Require tested local path enforcement and allow disabling Bonjour/P2P when privacy/routing fails. Give M6.2 and later phases separate go-aheads.

[Complete protocol](NETWORK_PROTOCOL.md) · [Acceptance plan](NETWORK_TEST_PLAN.md).

## W4.1 owner-approved specification alignment

- **W4-D01, resolved.** The original backup specification implied that a Ledger object always carried `anchor`. Rust and Python read authenticated fictional backups with omission and explicit null. Swift's actual `SovereignLedger` decodes both to nil and emits `{"frames":[]}` for an empty unanchored Ledger. To preserve legitimate backups, the owner requires `frames` and makes `anchor` optional. Compatible readers accept both representations of absence. Writers may use either. The top-level `ledger` remains required and may be null. Existing structural, signature and continuity checks apply to a present anchor and to the chain. Cross-implementation tests cover valid chains and authenticated rejections, including loss of an anchor required by a retained suffix. Swift checks cover Codable only. A trusted external head is still required to establish completeness against truncation.
- **W4-D02, resolved.** The historical Spanish paragraph described a path and digest. The English specification, local v2 and Swift `ExportIntent` describe generated file names and SHA-256 digests of the encrypted outputs. The owner approved correcting the Spanish paragraph to match the persisted fields and existing recovery behavior. Absolute paths are excluded from the intent. Review compared the two languages and the `names` and `digests` fields of `ExportIntent`. Destination selection remains part of resolving an interrupted export.
