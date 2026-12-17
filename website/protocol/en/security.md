# Security architecture

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Implemented.** Password and Vault are separate operational keys on macOS. M5 stores a separate device signing seed under authorization. Root mnemonic, entropy, PRK and sovereign private keys must not persist. Data Protection Keychain uses `WhenUnlockedThisDeviceOnly`, user presence and no synchronization. The implementation establishes neither unextractability nor direct Secure Enclave storage. System authentication gates access to custodial material; wire-format cryptography is independent of Touch ID.

## Session and memory {#session}

Manual locking, inactivity, screen lock and sleep invalidate pending work and clear application state on a best-effort basis. OS copies, memory, terminals and other clipboard managers can retain data. The operational path exposes no traces and trace adapters are for fictional cases only. M3 standalone HTML uses local CSP; a substituted file can change both code and policy.

## Private disclosure {#disclosure}

Report version, platform, impact and fictional reproduction to [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Keep sensitive details, phrases, keys, files and unredacted screenshots out of GitHub Issues. See [threats](threats.md) and [risks](risks.md).
