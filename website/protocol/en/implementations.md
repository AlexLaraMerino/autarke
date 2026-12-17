# Implementations and conformance

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

This matrix describes code and test scope, without external certification. “Reference” means test or verification capabilities rather than a production application.

## Conformance matrix {#matrix}

| Implementation | Root, derivation and profiles | Local vault | Backup / Shamir / Ledger | Evidence and platform |
| --- | --- | --- | --- | --- |
| Rust Core | BIP39 and all seven sectors in test adapter; domain-v1 and four profiles | v1/v2 with applicable features | M5 implementation under sovereign feature | Cargo on arm64 macOS, fixtures and Rust/Python |
| Python | v1 reference; interactive non-tracing M3 CLI | Partial test oracle, no vault client | M5 reference and read-only CLI without application import | Prepared Python on arm64 macOS |
| M3 HTML JavaScript | BIP39, Password sector, domain-v1 and four profiles | — | — | Local HTML tested in Chromium/WebKit; limited Safari, no full Firefox result |
| Experimental macOS app | M4/M5 enrollment and operation through Core | v1/v2, Keychain and transactions | Enabled M5 reads, exports and restores to empty destination | Signed arm64 Mac; minimum target and Intel untested |

**Proposed documentary profiles:** v1 derivation reproduces outputs and rejections of the v1 contract; M5 read verifies identity, signatures and schema before exposing plaintext; M5 reconstruction checks share consistency and produces ciphertext. Partial implementations declare scope and do not claim authentication from reconstructing bytes.

A Ledger object requires `frames` (an array of lowercase hex ledger frames). The optional `anchor` may be omitted or set to `null`; both mean no anchor. Compatible readers must accept both, and writers may emit either. A non-null `anchor` must satisfy the existing structural, signature and chain continuity checks. The backup must still contain the top-level `ledger` field, which may be `null`.

## Tools, inputs and outputs {#tools}

- `recovery.html` opens via local `file://` with Web Crypto. Check its digest against an authentic reference. It derives one deterministic result from a fictional phrase and exact parameters. Missing Web Crypto blocks operation. This HTML cannot read M5 containers.
- `recovery_cli.py --lang en` needs Python with M3 requirements and an interactive terminal. Do not pass the phrase as an argument. `SHOW` displays the result; Enter discards it. A terminal or system may retain visible output.
- `sovereign_recovery_cli.py --lang en` needs a separate Python environment with M5 requirements. Supply a whole file, a matching pair with distinct indices or three shares checked for consistency. Authentication with the phrase yields date and counts; `SHOW` displays JSON without writing files or installing a vault. Keep secret material out of pipes and chats.
- Rust/Python `--public-test-vectors` adapters expose intermediates and are for fictional cases only. The native app needs valid signing and permissions for Keychain; ad hoc previews cannot establish working authentication.

[Verification and setup](verification.md) · [Formats](formats.md).
