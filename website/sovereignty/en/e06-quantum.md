# Post-quantum cryptography

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Advanced

Plan migrations around data lifetime and current evidence. Avoid dating the arrival of a quantum computer capable of breaking deployed systems or assigning quantum resistance to Autarké.

## Learning objectives {#objectives}

Distinguish Shor from Grover and identify data and cryptographic uses to prioritize in migration.

## How it works {#concepts}

On a sufficiently capable quantum computer, Shor threatens factoring and discrete logarithms, which underpin RSA and elliptic-curve cryptography. Grover offers an ideal quadratic advantage for generic search; physical cost and symmetric parameters require analysis, and its effect differs from Shor's. Current machines have not demonstrated breaking those deployed systems at cryptographic sizes. Harvest-now-decrypt-later matters if captured data remains sensitive. NIST published FIPS 203 for ML-KEM, FIPS 204 for ML-DSA and FIPS 205 for SLH-DSA. Final IR 8547 provides transition guidance, not a prediction date.

## Practical exercise {#exercise}

Inventory a fictional system: where it establishes keys, where it signs and how long the information matters. Mark implementations and formats that can migrate. Define interoperability, rotation and rollback tests that avoid downgrades. Prioritize long-lived data and hard-to-update dependencies.

## Risks, limits and common mistakes {#limits}

Adding new algorithms without support, testing or downgrade protection can introduce failures. Changing one component's encryption does not cover signatures, protocols, backups or migration labor.

## Frequently asked question {#faq}

**What does cryptographic agility mean?** The ability to change algorithms, keys, parameters and formats using an inventory and tests, without losing data or accepting unsafe downgrades.

## References {#references}

- [NIST · Post-quantum cryptography project](https://www.nist.gov/pqcrypto)
- [NIST FIPS 203 · ML-KEM](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.203.pdf)
- [NIST FIPS 204 · ML-DSA](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.204.pdf)
- [NIST FIPS 205 · SLH-DSA](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.205.pdf)
- [NIST IR 8547 · Transition to post-quantum cryptography standards](https://nvlpubs.nist.gov/nistpubs/ir/2026/NIST.IR.8547.pdf)

## Related chapters {#related}

- [Modern cryptography](e05-cryptography.md)
- [Security as a process](e07-process.md)
- [Bilingual glossary](glossary.md)
