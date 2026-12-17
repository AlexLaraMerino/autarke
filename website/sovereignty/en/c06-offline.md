# Offline operation

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Advanced

Temporary disconnection, a LAN with no internet and physical isolation address different threats. Define which communications your operation permits and how to check them.

## Learning objectives {#objectives}

Distinguish types of disconnection and design an end-to-end test including input and output files.

## How it works {#concepts}

Disconnecting internet can leave channels such as Wi-Fi, Bluetooth and attached devices. A LAN can share files without internet and still expose internal services. An air gap separates systems with no network link between them; data can still cross through media, images or people. Use designated media, disable autoplay where relevant and verify format, provenance and integrity before opening.

## Practical exercise {#exercise}

Rehearse with fictional data on a test device. Document allowed interfaces and disconnect cables and radios. Include a cold start, complete operation, save and reopen. When using OS network controls, verify they block a known connection from the test environment. Record any need for activation, sync, remote fonts or online help.

## Risks, limits and common mistakes {#limits}

Observed silence is not proof of no communications in every situation or protection from hostile firmware. USB media can fail or expose unexpected interfaces. Avoid mixing daily-use media and sensitive operations without a transfer plan.

## Frequently asked question {#faq}

**Can I update an isolated device?** Authenticated packages and documentation can be transported through a defined process and updates tested separately. The transfer process becomes part of the risk.

## References {#references}

- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)
- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)
- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)

## Related chapters {#related}

- [Verifying software](c05-verification.md)
- [Long-term maintenance](c07-maintenance.md)
- [Bilingual glossary](glossary.md)
