# Feature status

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## M0–M7 and W3 register {#register}

| ID | Milestone | Status | Feature and verified scope | Evidence | Guide |
| --- | --- | --- | --- | --- | --- |
| F00 | M0 | Documented | Scope and threat-model documentation | SPECIFICATION.md / THREAT_MODEL.md | [F00](DATA_PORTABILITY.md#checklist) |
| F01 | M1–M2 | Experimental, verified | v1 derivation, domain-v1 and Rust/Python references; 4,875 cases per implementation | SPECIFICATION.md / TESTING.md | [F01](USER_GUIDE.md#deterministic) |
| F03 | M3 | Experimental, verified | Deterministic HTML and CLI recovery, Chromium/WebKit and macOS terminal; Firefox launch limitation, limited Safari | TESTING.md / SPECIFICATION.md | [F03](RECOVERY_GUIDE.md#r17) |
| F04 | M4 | Experimental, verified | Vault, credentials, rotation, trash and Keychain; signed macOS 27.0.1 arm64, minimum target and Intel untested | M4_ACCEPTANCE.md / MACOS_BUILD.md | [F04](USER_GUIDE.md#maintenance) |
| F05 | M5 | Experimental, verified | Envelope, 2-of-3 pairs, Ledger and restore on arm64 Mac and M5 Python; new device key per installation | M5_ACCEPTANCE.md / SOVEREIGN_RECOVERY.md | [F05](BACKUP_GUIDE.md#contents) |
| F051 | M5 | Experimental, verified | Schedule after unlock, POSIX permissions and digest reconciliation checked on signed Mac; no daemon | M5_ACCEPTANCE.md § Interactive acceptance | [F051](BACKUP_GUIDE.md#schedule) |
| F052 | M5 | Partially verified | Physical external USB and bookmark token revocation were not tested; permission denial differs from token revocation | M5_ACCEPTANCE.md § Interactive acceptance | [F052](BACKUP_GUIDE.md#manual) |
| F06 | M6 | Planned | Networking, discovery, sync and revocation planned, paused; unavailable in M0–M5 | ROADMAP.md / NETWORK.md | [F06](SECURITY_GUIDE.md#separation) |
| F07 | M7 | Planned | Additional clients and full CLI/TUI planned; not started | ROADMAP.md | [F07](RECOVERY_GUIDE.md#r16) |
| F08 | — | Unavailable | Operational Linux/Windows/mobile clients and browser extension unavailable in M0–M5 | ROADMAP.md / MACOS_BUILD.md | [F08](RECOVERY_GUIDE.md#r16) |
| F09 | W3 | Documented | Virgil is documentary configuration, with no API, custody, hosted chatbot or cryptographic recovery | VIRGIL_PROMPT.md / W3 | [F09](VIRGIL_PROMPT.md#setup) |

## Reading the evidence {#evidence}

Experimental, verified means it passed the stated acceptance scope using fictional data only. The minimum macOS target is not evidence of execution there. Current M5 conclusions are under December 15 interactive acceptance. Earlier sections retain historical records.
