# Technical threat model

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Informational reading of M0–M5.** Each row combines asset and attacker capability, control and assumption, residual risk and a user action. The central reference, included unchanged with the kit, is `RISKS.md`.

## Assets, adversaries and controls {#matrix}

| Threat / asset | Capability, controls, assumptions, limits and action |
| --- | --- |
| Loss of phrase and parameters | Operator loses materials; portability and backups assume preservable identity and exact tuple; without them recovery may be impossible. Rehearse separate copies. |
| Phrase or key theft | Holder can derive or decrypt within scope; sector separation limits an isolated key, not a stolen root. Isolate exposure, migrate identity and rotate affected assets. |
| Locked or unlocked device | Physical attacker; Keychain, encryption and locking assume trusted OS and authentication. Active sessions increase exposure. Preserve backups and review service sessions. |
| Malware, keystrokes and memory | Privileged code or extensions observe inputs, sessions or buffers; best-effort clearing and CSP do not cover a compromised OS. Stop sensitive work and use a trusted environment. |
| Stolen backups and shares | An adversary copies envelopes or media; AEAD and Shamir assume a secret root and sound randomness. Sizes and set IDs remain visible; two shares reveal ciphertext. Separate locations and phrase. |
| Tampering and corruption | An attacker who can write files may destroy them; format checks, AEAD and signatures reject unauthenticated changes. They cannot recover lost bytes. Work on copies and preserve verified versions. |
| Rollback and omitted events | Attacker restores an old file or removes a suffix; the chain checks present events; without an external head old state may verify. Keep a separate trusted reference. |
| Supply chain | A compromised distributor or dependency can replace code and checksums; lockfiles pin versions assuming authentic inputs. Verify provenance and rerun vectors. |
| Human error and physical damage | Deletion, premature rotation or failure can remove access; confirmations and atomic replacement reduce some failures on a working filesystem. Rehearse restore and avoid a single medium for all copies. |
| Quantum computing | A sufficiently capable future adversary threatens X25519 and Ed25519; this contract has no approved post-quantum design. Plan version review and preservation. |
| Project disappearance | Loss of site, source or tooling; formats and vectors permit reimplementation if preserved. Keep compilers, dependencies and independent verified copies. |
