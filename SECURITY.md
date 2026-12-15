# Security policy

## M6.1 proposed controls · 2026-12-15

M5 remains the current verified offline scope. Network peer authorization is pinned to the current sovereign roster and requires a separate communications consent for live sync. Independent epoch rotation, causal cuts and monotonic known revocations limit future access without invalidating old copies. A network target will need explicit approval and measured interface/route controls. The Offline target retains system-level denial of networking. [Protocol](NETWORK_PROTOCOL.md) · [Threats and limits](NETWORK_THREAT_MODEL.md).

## Historical material

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/SECURITY.md) · [Index](README.md)

Status: M4 experimentally accepted · Updated: 2026-12-13

## Supported versions and verified guarantees

No supported production version or general security guarantee exists. M1 is owner-approved; M2 has experimental Rust/Python implementations and passing offline tests documented in [Testing](TESTING.md). Local review and cross-language agreement are not an independent audit. Use fictional identities and public test data exclusively. The adapters deliberately expose entropy, PRK, sector keys and passwords behind `--public-test-vectors`; they are not production recovery tools, do not provide secure memory erasure, and must never receive real roots.

## Development requirements

- Use maintained cryptographic libraries and OS randomness, never custom primitives or handwritten HPKE constructions.
- Do not persist or log mnemonics, entropy, PRK, sovereign private keys or deterministic passwords. Error reports and fixtures must contain public fictional data only.
- Minimize secret lifetime and copies; clear buffers where possible. Managed runtimes, swap, crash dumps, backups and compromised systems prevent an absolute memory-erasure guarantee.
- Bind operational secrets to local OS access controls. Validate actual Keychain storage, access groups, cloud synchronization exclusions and lock behavior on macOS before claiming protection. Biometrics are an OS-mediated local gate, not extra root entropy.
- Authenticate ciphertext before using plaintext; bound all imported data and reject unknown versions. Write changes atomically and preserve recoverable state after interruption.
- Audit nonce uniqueness per AES-GCM key, including restored backups and multiple devices. Device signatures require certificate and revocation checks; encryption alone is insufficient.
- No runtime telemetry, analytics, remote fonts, CDNs, online domain lookups or mandatory update checks. Test with networking disabled. Build-time downloads and distribution dependencies must be documented separately.

## Permission boundaries

Ordinary: view, generate and edit credentials. Sensitive: rotate, resolve conflicts, delete and confirm delicate changes; local reauthentication/confirmation is proposed. Sovereign: authorize or revoke devices, read sovereign history, decrypt sovereign backups and manage identities; require fresh mnemonic entry and transient private keys.

A compromised authorized device can fabricate ordinary operations and observe credentials. A user-interface prompt is not a cryptographic defense against malware. A device also knows history it observed or cached while operating; sovereign encryption cannot erase that knowledge.

## Reporting a vulnerability

Report vulnerabilities privately to the official Autarké Project security contact at [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Keep vulnerability details out of GitHub Issues. Describe the affected version, impact and reproduction steps using fictional data. Keep real seeds, keys and other secrets out of the report. The project makes no response-time or bounty commitment.

The Git author and committer use a GitHub `noreply` identity for privacy. Use the security mailbox above for vulnerability reports.

## Release gate

Require reviewed protocol bytes, matching independent vectors, negative tests, dependency/license review, offline recovery rehearsal, key lifecycle tests and bilingual risk notices. Independent security review is a separate requirement before presenting the product as suitable for real credentials. Passing tests is not an audit. See [Threat model](THREAT_MODEL.md) and [Risks](RISKS.md).

## M3 local recovery defenses and limits

Use `recovery.html` directly as a local file, not a hosted copy, and only with public fictional data at this stage. All resources are embedded. Recovery is disabled if Web Crypto or dictionary integrity checks fail. The nonextractable HMAC key is used only in the transient recovery scope. The HTML has no debug/trace interface, storage API calls, console logging, remote imports, fetches or telemetry. Plaintext mnemonic entry is visible on screen; browser/OS input services and extensions are outside the tool's control. Autocomplete/spellcheck/correction are disabled as hints, not guarantees that software obeys them.

The first substantive head element after charset is the restrictive meta CSP. `default-src`, `connect-src`, images/fonts/media, objects/frames/workers/manifest, base URI and form actions are denied; inline JS/CSS require exact SHA-256 hashes, with no unsafe-inline/eval. Actual browsers tested blocked unauthorized script/style, image, fetch, base and form probes and rejected an altered script with an unchanged hash. Meta policy cannot supply all HTTP-header protections, notably frame-ancestors. See [MDN CSP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy). A malicious replacement can change its CSP and checksum too; trusted file provenance and an independent review remain essential.

Clear removes DOM values and invalidates pending output. The mnemonic clears on submit; password is initially masked, automatically re-masked after 30 seconds, and all fields clear on hidden/pagehide/pageshow-restored events or two minutes without interaction. Best-effort byte-buffer overwrites and dropping key references do not prove erasure from garbage-collected strings, native CryptoKeys, browser caches, snapshots, swap or crash dumps. Cleanup events may not execute after a crash. Textareas ensure forbidden pasted line breaks are rejected rather than silently removed.

Clipboard writes happen only on explicit copy/erase actions; no reads or automatic timeout erasure. Copy can be denied on local files or require browser permission. Manual show/select/copy remains possible. Clear clipboard overwrites the current system clipboard, including anything copied since, and cannot erase history/managers/synchronized copies. These limitations are shown in both languages. API requirements differ by browser: [MDN clipboard](https://developer.mozilla.org/en-US/docs/Web/API/Clipboard/writeText).

The CLI refuses non-TTY use, secret arguments and trace options, uses hidden seed/username input and explicit reveal, and suppresses input-bearing tracebacks. Its library returns only password and parameters. Once revealed, terminal scrollback/recordings are outside its control. Python immutable buffers cannot be guaranteed erased. Enter one line per prompt; multiline pastes are unsupported and pending terminal input is flushed only best effort. No production-readiness or independent audit claim follows from these controls.

## M4 actual custody and remaining limits

Experimental acceptance on 2026-12-13 does not permit real credentials or publication. DP Keychain items use WhenUnlockedThisDeviceOnly/userPresence, synchronizable=false; no legacy/plaintext key storage or weaker fallback exists. Real signed retrieval, password/Touch ID, silent denial, cancellation, restart, key repair and authenticated deletion passed. See [scoped evidence](M4_ACCEPTANCE.md).

Only Password/Vault keys are persisted in OS custody. Authorized retrieval makes symmetric keys process-readable; they are not inextractable or directly stored in Secure Enclave. Seed entry on a compromised device or manipulated app/recovery file can expose the identity. Source review, actual ciphertext checks and a bounded unified-log scan found no known fictional mnemonic/password persistence in clear; this does not prove absence from all OS artifacts.

Lock discards state/results/auth and invalidates pending work. Rust result buffers are zeroized on explicit release; Swift Data/string/COW, library/OS copies, swap, crash snapshots, screenshots and clipboard managers prevent physical-erasure guarantees. Clipboard expiry only clears still-owned content. Real screen/sleep and shortened inactivity plus a limited owner-assisted VoiceOver review passed; this is not comprehensive accessibility certification or independent audit.

The app is left locked with an empty public-fictional identity for the canceled-deletion test, ES/300-second inactivity/30-second clipboard settings. Encrypted QA snapshot/logs remain in ignored build/acceptance; purge cannot erase old copies. Never turn this public test identity into real use.

## M5 key separation and data exposure

Operational custody and device signing use Data Protection Keychain with WhenUnlockedThisDeviceOnly, userPresence and non-synchronizable items. The seed and sovereign private keys are operation-local. Clearing fields and zeroizing selected buffers reduce lifetime. Copies in Swift, Python and native libraries can survive until memory is reclaimed. An unlocked or compromised device can observe its operational vault and sign with its certified device key. Refer to the [permissions matrix](SOVEREIGN_BACKUP_FORMAT.md#identity-and-permissions) and the [threat model](THREAT_MODEL.md).

## M5 acceptance review

The four named QA restores use separate Keychain services and no weaker ACL. Signed artifact authentication, shown in the acceptance record, used an independent reader. The normal UI does not disclose private sovereign material, and source review found no deliberate persistence of it. System-level copies and transient memory are outside that result. The Python backup reader checks the exact signed UTF-8 bytes for the embedded vault bound. [Acceptance evidence](M5_ACCEPTANCE.md).

## Repair after interrupted enrollment

The staged v2 file uses the existing vault encryption and contains a public manifest and certificate. The private device key is exclusively protected by Keychain after its add. Resume verifies the selected vault or backup, matching operational keys, and the signing public key before allowing final publication. Unattributable keys remain protected. No format or access-control downgrade is part of repair.
