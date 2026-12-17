# Verification, vectors and preservation

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Fictional data only.** Keep the ZIP, manifest, sources, tool versions and external prerequisites for future offline builds. Open the Protocol Kit `START.md`. The external digest and `MANIFEST.sha256` check bytes against a reference. Obtain that reference through a trusted channel; the ZIP itself does not prove its origin.

## Vectors and comparison {#vectors}

| File in `tests/vectors/` | Scope |
| --- | --- |
| `derivation-v1.json` | 27 cases: fictional phrase, parameters and results, hex intermediates, candidates/errors and test output. Compare fields under the same version. |
| `sovereign-m5-v1.json` | Hex envelope and shares, manifest and expected result. Check whole and AB, AC and BC; test limits and rejections. |
| `hkdf-hmac-autarke.json` | Original G0.3 PRK, OKM and tag cases, OpenSSL/CryptoKit. |
| `hpke-autarke-base-x25519-chacha.json` | Two original L0.2 cases, PyHPKE and Rust. |

Original vectors carry MIT. Preserve BIP39 and Ed25519 credits in `THIRD_PARTY_NOTICES.md`. The former external HPKE extract and cases replaced in G0.3 stay excluded. Agreement does not show general security.

## Setup and build {#build}

From the extracted root: Rust/Cargo (experimental record 1.100.1), Python 3 with venv/pip and Node 20+ for JS tests. Native M5 tests need arm64 macOS, Xcode/Swift, AppKit, Security and sandbox-exec. A signed application additionally needs an authorized profile, signing identity and entitlements under `MACOS_BUILD.md`. The native runner below uses a test executable and cannot substitute for signed acceptance. Prepare Cargo sources and pinned Python packages online or from verified copies. Requirements installation uses the network unless already prepared. Keep M3 and M5 environments separate. Standalone HTML needs a compatible browser only. Toolchains, wheels, profiles and third-party libraries are excluded.

```sh
cargo fetch --manifest-path core/Cargo.toml --locked
cargo test --manifest-path core/Cargo.toml --offline --locked
cargo build --manifest-path core/Cargo.toml --offline --locked
python3 -m venv .venv
.venv/bin/python -m pip install -r reference/python/requirements.txt
.venv/bin/python tests/verify.py
node tests/js_recovery.cjs
python3 -m venv build/m5-python
build/m5-python/bin/python -m pip install -r reference/python/requirements-m5.txt
build/m5-python/bin/python tools/test_sovereignty.py
```

`tools/test_sovereignty.py` runs Sovereign unit tests, builds the library and runs Python/Rust plus native Swift under its local sandbox policy. The upstream `sovereign::interpolation` doctest fails with E0433 under `--features sovereign` and passes with `--features sovereign,gf256/thread-rng` for diagnosis only. Keep the production feature configuration. [Tools](implementations.md#tools).

## License boundaries and versions {#licenses}

Core, references, recovery and original vectors use MIT; official application sources and app-specific scripts use GPL-3.0-only; documentation and specifications use CC BY-SA 4.0. Preserve `LICENSES/`, `LICENSING.md` and notices. Review dependency licenses before redistribution. W4 1.0.0 integrates existing contracts: deterministic v1, M3 BIP39/HTML/CLI, M4 vault and M5 sovereign formats. Algorithms and formats retain their existing versions.
