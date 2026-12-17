# Security guide

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Local protection and limits {#local}

Keep the device updated, use verified installations and rehearse with fictional data. On macOS the encrypted vault uses operational material held under Data Protection Keychain with access while unlocked on this device only, user presence and no synchronization. The method depends on macOS and Touch ID. There is no claim of unextractable keys or direct Secure Enclave storage. Malware or active session access can reach data while in use. Clipboard expiry applies only while the app owns the copy; third-party clipboard history, recordings, memory and logs may retain data.

## Separation and authentication {#separation}

Root, operational keys and sovereign keys have different scopes. [I06](INCIDENT_RESPONSE.md#i06) describes sector-specific consequences. Checking a digest does not replace phrase authentication and verifying identity, signatures and format. A valid older envelope can still pass without an external freshness reference. No independent audit has taken place and no quantum resistance is claimed. M6 is paused and does not provide remote revocation in M0–M5.

## Private reporting {#report}

Send private reports to [alejandro.lara@almadomum.com](mailto:alejandro.lara@almadomum.com). Keep sensitive details out of GitHub Issues. Provide version, platform, impact and fictional reproduction. Keep full and partial phrases, passwords, keys, shares, real backups, unchecked screenshots and codes out of messages. If you already shared something, see [I11](INCIDENT_RESPONSE.md#i11).
