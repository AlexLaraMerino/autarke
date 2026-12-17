# What a sovereign computer is

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Introductory

A sovereign computer is an environment you can maintain, verify and recover under an explicit threat model. It may be your regular machine with basic controls, a dedicated machine or an isolated one.

## Learning objectives {#objectives}

Identify boundaries between tasks of different risk and decide when logical separation suffices.

## How it works {#concepts}

Separating activities limits which applications and data sources coincide with a sensitive operation. A regular machine shares browsing, messaging and everyday work. A dedicated one restricts those tasks and may connect to the internet under controls. An isolated machine separates networks and needs a transfer process. Firmware, hardware failure and human decisions remain in all three.

## Practical exercise {#exercise}

Draw the flows for a fictional rehearsal: where software comes from, how the backup enters and how you verify the result. Identify interfaces and people crossing the boundary. Choose the smallest separation you can maintain and rehearse it.

## Risks, limits and common mistakes {#limits}

A dedicated machine can become a single point of failure if nobody knows how to reinstall it. Sovereign is not a certification. Avoid assuming that a separate user profile offers the same separation as distinct machines.

## Frequently asked question {#faq}

**Can I start with my current computer?** Yes. Updates, fewer browser extensions, storage encryption and rehearsed backups may be enough for everyday risks.

## References {#references}

- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)
- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)

## Related chapters {#related}

- [Threat models](e03-threats.md)
- [Three reference configurations](c08-configurations.md)
- [Bilingual glossary](glossary.md)
