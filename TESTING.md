# Testing M1/M2/M3

**Current M4 status — 2026-12-13:** experimental acceptance passed on the recorded Mac with fictional data only. See [real/simulated evidence](M4_ACCEPTANCE.md). No production use, publication or M5 authorization.

[Español](docs/es/TESTING.md) · [Index](README.md)

Status: experimental public test data only · 2026-12-10

## Safety and independence

The adapters expose fictional entropy, PRK, every sector key, candidate passwords and intermediate traces. They require `--public-test-vectors`. Never provide real mnemonics. This is a derivation experiment, not a production password manager or recovery release. No secure secret erasure is provided.

Rust and Python share specifications and public JSON fixtures, not protocol implementation code. Rust uses RustCrypto HKDF/HMAC/SHA-256 and bip39. Python uses cryptography HKDF, standard hashlib/hmac and independently implemented BIP39 encoding/validation with the official bundled English dictionary. No hash, cipher, HMAC or HKDF primitive is handwritten. Libraries are dependencies, not an assurance of independent underlying cryptographic backends.

## Preparation — network may be needed

Run from the repository root with Python and Rust/Cargo available. Tested here: macOS arm64, rustc/cargo 1.100.1, Python 3.14.7, cryptography 51.0.1, Python Unicode 16.0.0. Cargo.lock pins all resolved Rust versions; Python requirements pin direct and installed transitive packages. [Third-party notices](THIRD_PARTY_NOTICES.md) records metadata and the bundled wordlist source/checksum.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r reference/python/requirements.txt
cargo fetch --manifest-path core/Cargo.toml --locked
cargo build --manifest-path core/Cargo.toml --offline --locked
```

In this workspace Rust was absent and was installed in an isolated cache with the official rustup installer, minimal profile and `--no-modify-path`. No shell startup file was changed. To use that tested local installation in a terminal, set these variables for that terminal session:

```sh
export CARGO_HOME="$HOME/.cache/autarke-m2/cargo"
export RUSTUP_HOME="$HOME/.cache/autarke-m2/rustup"
export PATH="$CARGO_HOME/bin:$PATH"
```

The Python virtual environment is local `.venv/`. Compilers, crates and Python wheels are not vendored in the repository. A fresh machine needs preparation downloads or a pre-provisioned toolchain/cache. Do not equate offline execution with a source checkout being a self-contained offline build kit. Build/test preparation is not product telemetry.

## Interoperability

```sh
cargo test --manifest-path core/Cargo.toml --offline --locked
.venv/bin/python -m unittest discover -s tests -p test_reference.py -v
.venv/bin/python tests/verify.py
```

`tests/verify.py` reads frozen fixtures without rewriting them, runs both adapters and compares decoded JSON field by field, including canonical domain, username bytes via framing, mnemonic, entropy, PRK, seven sector keys, exact prefix, each counter/message/HMAC block, rejected byte offsets, candidate texts/boundaries, consumed bytes and final password. Warning strings are advisory, not derivation inputs; classification of newly assigned Cf characters may depend on the Unicode runtime.

The 27 fixtures include all four profiles for zero/FF/sequential public entropy, explicit ports/www choices, empty and Unicode usernames, maximum revision/domain/username, actual composition rejection in all three constrained profiles, a leading-zero PIN and defaults. `derivation-v1.json` SHA-256: `ce69a9c351093a3337f7184ecf984c0ee11abd6ca987f2cfb7c83b88384a6db3`.

Fixture provenance is explicit: Python generated the expected values, then the separate Rust implementation checked every field. Fixed layout, RFC 5869 case 1, RFC 4231 HMAC case 1 and public BIP39 zero/FF known answers provide independent anchors. Agreement is not a security proof. The suite also exercises all 2048 BIP39 first-word indices in independent encoding/decoding and a deterministic 256-identity fictional corpus.

## Limits and invalid inputs

Unit tests exercise all 256 byte values under every profile, every C0/C1/DEL control, UTF-8 byte lengths, normalization boundaries, ambiguous framing, leading zeros, whole-candidate rejection, current-stream continuity and counter 4294967295 exhaustion without traversing billions of blocks. Cross-language negative cases cover invalid checksums/counts/words, malformed UTF-8/surrogates, revisions, profiles, URL authorities, ports, IPs, hostname lengths, unknown fields/versions, JSON duplicates and oversized lines. The oversized-input check also confirms the adapter can recover at the next request boundary. Empty object `{}` is structurally valid JSON but fails with `invalid_domain`, not a JSON syntax error.

## Offline execution

On this macOS host, the following OS policy denies networking to the suite and its child processes. The verification command first tries a numeric loopback connection and requires EPERM/EACCES, proving the restriction is enforced rather than merely relying on an unavailable endpoint. It then executes both implementations. Cargo uses cached dependencies with `--offline --locked`.

```sh
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' .venv/bin/python tests/verify.py --require-network-denied
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' cargo test --manifest-path core/Cargo.toml --offline --locked
/usr/bin/sandbox-exec -p '(version 1)(allow default)(deny network*)' .venv/bin/python -m unittest discover -s tests -p test_reference.py -v
```

On other platforms use an equivalent OS network-denial mechanism; no cross-platform offline-isolation result is claimed here. The successful Rust unit run also compiled the updated test code while networking was denied.

## Adapter contract

One UTF-8 JSON object per line, at most 65536 bytes including terminal LF when present. Output is exactly one JSON object per line. `derive` (default operation) requires `mnemonic`, `domain`, `username`; `revision` defaults to 1, `profile` to `standard-v1`, `strip_www` to false and `protocol` to `autarke/v1`. Explicit null is invalid. No automatic alternative protocol/profile. Operations `normalize` (domain/optional strip_www), `decode` (mnemonic), and `from_entropy` (exact 64 hex digits) are public-test helpers only. Unknown fields fail. Pass input on stdin; do not put mnemonics in command arguments or environment variables.

Every success has `{"ok":true,"result":...}`; every failure has `{"ok":false,"error":"class"}` with no echoed input. Derivation results intentionally reveal all intermediates. `rejected_offsets` and `end_offset` are absolute positions in the concatenated HMAC stream: zero-based byte offsets and exclusive consumed-byte counts respectively. `blocks` includes every generated block, including its unused suffix. No future block is generated before needed. `candidates` lists rejected whole candidates and the accepted final one.

To regenerate fixtures intentionally, use `.venv/bin/python tests/build_vectors.py --public-test-vectors`, inspect the changed expectations, rerun Rust/Python verification and update the recorded digest. Ordinary tests never regenerate expected answers.

## M3 entrypoints and usage

**Unreleased experiment: use public fictional seeds only.** Open `recovery.html` directly as a file in a compatible browser. It needs no server, neighboring script, package, CDN or connection. The language selector changes all interface messages between English and Spanish without persistence. Enter the mnemonic and exact parameters, review the canonical domain/www choice, recover, and explicitly show or copy. Clear fields before leaving. Clearing fields does not clear clipboard history. No intermediate keys are displayed.

For the separate terminal tool, from the repository with the prepared Python environment: `.venv/bin/python recovery_cli.py --lang en` or `--lang es`. The terminal, Python/cryptography, `recovery/cli_core.py` and reference parsing/wordlist files are dependencies; the CLI is independent of the original application but not a single-file binary. It rejects redirection, secret arguments and trace flags. Seed and username are entered without echo; supply each answer on one line. The SHOW/MOSTRAR confirmation reveals the result once. Terminal scrollback cannot be undone reliably.

## M3 build and development tools

`python3 tools/build_recovery.py` deterministically bundles `recovery/layout.html`, `engine.js`, `ui.js`, `style.css`, the English dictionary and its MIT notice into the root HTML, computes CSP hashes and writes `recovery.html.sha256`. `--check` compares both generated files without rewriting. Neither build nor execution downloads resources. A checksum is useful only when its expected value comes from a trusted source; the neighboring checksum cannot authenticate a malicious replacement by itself.

Browser automation is a development dependency, installed separately from release files. Test setup used the following downloads (not part of offline runtime):

```sh
npm install --prefix "$HOME/.cache/autarke-m3" playwright@1.58.2
"$HOME/.cache/autarke-m3/node_modules/.bin/playwright" install firefox webkit
```

The browser script defaults to the tested local cache. Override `AUTARKE_BROWSER_TOOLS` with another npm-prefix directory if needed. Chromium testing used `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome` in a temporary automation profile; adapt that test path on other platforms. No user browser profile or Safari automation preference was changed. The default browser test tries all engines and will currently fail on this host's Firefox startup; select `chromium webkit` to reproduce completed tests.

## M3 interoperability and invalid-input checks

```sh
python3 tools/build_recovery.py --check
shasum -a 256 -c recovery.html.sha256
node tests/js_recovery.cjs
.venv/bin/python -m unittest discover -s tests -p test_recovery.py -v
node tests/browser_recovery.cjs chromium webkit
/usr/bin/sandbox-exec -f tests/offline.sb .venv/bin/python -u tests/offline_recovery.py --browser chromium --browser webkit
```

`tests/js_recovery.cjs` evaluates the independent release engine and compares its ordinary result (password and seven metadata/warning fields) with all 27 frozen fixtures and both existing Rust/Python adapters. It also compares 128 further derivations across the three languages, exercises all 256 byte values under each of four profiles (1024 synthetic cases), whole-candidate continuation, exact framing, final-counter exhaustion and completion on the final byte, 102 invalid-input cases, cancellation, Unicode distinctions and damaged-wordlist failure. JavaScript does not return diagnostic sector keys or traces. Developer tests add private exports to an evaluated source copy only; the bundled HTML contains no test export interface.

`tests/test_recovery.py` has eight tests with subcases: all 27 CLI-core vectors, verification that trace paths are not called, negative inputs, non-TTY/secret-argument refusal, actual pseudoterminal English reveal and Spanish discard, invalid seed with no echo/traceback, plus standalone bundle/CSP/static-resource checks. `getpass` behavior is tested with a real TTY, not only mocked input. The original 4875-case Rust/Python regression suite also passed again with IP traffic blocked.

`tests/browser_recovery.cjs` opens the actual `file://` HTML, selects both languages, drives all 27 vectors through the form, checks canonical previews and clears/masking, then exercises clipboard success or its explicit fallback, invalid fields, newline rejection without silent sanitization, invalidation of prior output, idle/re-hide timers through a browser clock, pagehide cleanup, empty/unavailable web storage and mobile overflow. It never uses real secrets. Screenshots of cleared/empty forms live only in the local test-tool cache.

## M3 enforced CSP and offline checks

For Chromium 158.0.8127.108 and Playwright WebKit 26.0, all 27 vectors and interface checks passed both normally and with IP network access denied by macOS. The OS policy in `tests/offline.sb` denies network operations, permitting only Unix-domain sockets needed for browser process/profile IPC. TCP loopback is independently probed and must fail with EPERM/EACCES before tests run; inability to reach an endpoint is insufficient. A stricter deny-all-network policy also passed non-browser JS/CLI tests but prevented Chromium binding its local Unix singleton socket, so the browser policy explicitly allows only that IPC class. This is process-scoped IP isolation, not a claim about all OS services.

CSP tests actually attempt unauthorized inline script/style, remote image, base URL, fetch and form submission, require the corresponding browser security-policy violations, and confirm the application still derives normally with the authorized script/style hashes. A separate local copy with altered script bytes and unchanged hash stays disabled. Tests inspect no ordinary-output PRK or sector values because none are returned. The absence of remote calls in source is supplemented by browser request monitoring and OS denial.

Native Safari 27.0.1 passed a limited manual local smoke test of public vector `root-0-standard-v1`, canonical preview, seed clearing, masked/revealed result and explicit cleanup. Full native Safari automation was unavailable because Allow Remote Automation was disabled; that setting was left unchanged. This is not a full Safari suite or IP-isolated native Safari result. WebKit engine testing does not substitute for every Safari version.

Firefox: Playwright Firefox 146.0.1 was downloaded for testing but failed to launch, reporting `sandbox_extension_issue_file_to_process ... Operation not permitted` and `RenderCompositorSWGL failed mapping default framebuffer`, followed by launch timeout. `node tests/browser_recovery.cjs firefox` reproduces the attempted check. No Firefox compatibility or crypto failure is inferred; testing there remains pending. Do not silently skip this limitation in support claims.

## M3 memory and exposure review

Release code has no persistence/network APIs or logging. The browser derives only the HMAC Password Key as nonextractable Web Crypto material, overwrites transient byte buffers where practical and drops key references; no PRK/other-sector output is produced. Seed field clearing, result masking, cancellation and event/timer cleanup are tested at the DOM level. This does not verify physical memory erasure, BFCache internals, swap/crash snapshots or hostile extensions. Immutable JavaScript/Python strings and native crypto internals remain outside guaranteed control.

Clipboard tests observed successful explicit writes in the tested Chromium/WebKit file contexts, followed by explicit overwrite with empty text. No attempt is made to inspect the user's earlier clipboard or prove history deletion; permission denial has a bilingual manual-copy message. A terminal result can remain in scrollback once explicitly revealed. Browser textarea CRLF-to-LF normalization is harmless only because either line break is invalid for domain/username and equivalent as an allowed mnemonic separator. These are documented limits, not security guarantees.

## M4 closing results — 2026-12-13

[Acceptance ledger](M4_ACCEPTANCE.md) and [build/checklist](MACOS_BUILD.md) separate real OS/owner-assisted checks from simulations. Real: signed profile/certificate/device/entitlements, actual DP retrieval, password/Touch ID, silent denial, cancel/restart, wrong/correct seed and missing-key repair, staged revisions, trash/restore/purge, authenticated deletion and canceled deletion preserving exact ciphertext/both protected accounts. Actual sleep/screen each observed locked within about 40 seconds, below 300s idle; actual shortened inactivity passed and defaults restored. Native keyboard/EN/ES labels checked; owner confirmed a limited VoiceOver review.

Passed regression: 14 Rust tests (8 historical+6 runtime), 4875 exact Rust/Python cases per implementation, 27 fixed+128 additional three-language derivations, 102 invalid JS cases/1024 sampler cases, eight recovery tests, actual Chromium/WebKit file/CSP/clipboard suites, 41 native assertions, seven independent vault tests and fifteen reference tests. IP denial was required by the existing harnesses. Native model suites use supplied fictional keys and explicitly simulated Keychain fault cases; they do not prove OS authentication. The unsigned probe's -34018 is an expected negative control, not the signed application's outcome.

The same-entitlement signed acceptance probe proved actual IPv4/IPv6 EPERM/EACCES then retrieved real protected keys and reopened the actual file in the same process. Its encrypted fixture bytes were independently decrypted by Python under IP denial; the real UI output matched Rust/Python/JavaScript. Nested external sandbox execution trapped the signed helper in libsecinit before main; its own App Sandbox stayed enabled and supplied the signed-process IP-denial evidence. No global OS-offline claim is made.

Logs: known fictional mnemonic/password patterns absent from the bounded Autarke/KeychainProbe unified-log scan; no all-artifact erasure claim. RNG/write interruption faults were injected, not real hardware failures. Detailed local logs and encrypted pre-cleanup fixture remain in ignored build/acceptance. Historic Safari/Firefox limits remain unchanged. The recovery HTML/vector hashes are unchanged; no expectations were regenerated.

## M5 test run

Prepare the isolated Python environment as shown in [Sovereign Recovery](SOVEREIGN_RECOVERY.md). Run `build/m5-python/bin/python tools/test_sovereignty.py` from the project root on macOS. It runs Rust unit tests, builds the native filesystem probe, verifies IP denial and runs Python/Rust interoperability and Swift transaction checks. Use `tests/vectors/sovereign-m5-v1.json` only with its public fictional phrase. Native filesystem/FFI checks do not represent physical Keychain interaction. The [M5 report](MILESTONE_REPORT.md) records real and pending cases.

## M5 signed acceptance cases

The [acceptance matrix](M5_ACCEPTANCE.md) identifies signed, owner-assisted, automated and fault-injected cases separately. The offline Swift probe now commits a state close to 16 MiB, rejects expansion past the limit and verifies seed-authorized compaction and operational integrity. Check the upstream-generated doctest normally and compare it with the diagnostic `--features sovereign,gf256/thread-rng` run. The latter enables the default upstream implementation solely for diagnosis.

## M5 final closure tests

The M5 runner includes interrupted enrollment, nonmatching and cancelled protected reads using a simulated custodian, partial digest recognition, schedule boundary checks, and AppModel lock tests with an injected sleep notification. Use the signed probe for real Keychain, interruption and re-open evidence. See [macOS build](MACOS_BUILD.md) and the [acceptance record](M5_ACCEPTANCE.md).
