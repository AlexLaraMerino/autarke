# What preserving a secret means

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Introductory

A preserved secret stays available to those who need it and out of others' reach. Confidentiality, availability, integrity and authenticity can require different measures.

## Learning objectives {#objectives}

Apply confidentiality, availability, integrity and authenticity to a loss or exposure scenario.

## How it works {#concepts}

Confidentiality restricts reading; availability enables timely access; integrity preserves bytes; authenticity helps establish their origin. Encryption can protect a stolen copy, while a lost key makes it inaccessible. More copies reduce some failure risks and create more places from which content can leak.

## Practical exercise {#exercise}

Draw four columns for a fictional document. Mark where it is stored, who can access it, how you detect changes and what happens if it will not open. Simulate flood and key loss separately. Assign a review checkpoint to each control.

## Risks, limits and common mistakes {#limits}

A secret unreadable after ten years has failed even if nobody leaked it. A backup readable by anyone has also failed. Avoid revealing labels or storing all media and keys together.

## Frequently asked question {#faq}

**How many copies do I need?** It depends on the independent failures you want to withstand and how you limit exposure. A rehearsal offers more than a universal count.

## References {#references}

- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)
- [EFF · Your security plan](https://ssd.eff.org/module/your-security-plan)

## Related chapters {#related}

- [Physical media](d02-media.md)
- [Encrypted backups](d03-backups.md)
- [Bilingual glossary](glossary.md)
