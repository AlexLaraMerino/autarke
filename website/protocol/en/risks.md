# Risks and cryptographic agility

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

The central register is `RISKS.md` in the Protocol Kit. The operating scope remains M0–M5 and fictional data. A passing fixture verifies observed behavior; it does not demonstrate security against all adversaries or establish an independent audit.

## Migration and preservation {#migration}

Version documentation independently of `autarke/v1`, `domain-v1`, local vault v1/v2, and M5 v1 envelopes, shares and Ledger. Changing context, serialization, alphabet or canonicalization can yield different passwords. Preserve tools and vectors by format, check fictional interoperability and demonstrate restoration before migrating. Reject unknown versions. The kit introduces no suite or post-quantum claim. Review dependencies and retain the decision log `DECISIONS.md`. [Threat model](threats.md).
