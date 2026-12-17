# Security as a process

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Security is maintained through recurring decisions: update, review risks, respond to incidents and check that recovery still works.

## Learning objectives {#objectives}

Design a verifiable response to a fictional incident and list what a useful private report needs.

## How it works {#concepts}

Internal review corrects visible issues and independent audit evaluates a defined scope and version. Neither guarantees future releases. Separate preparation, detection, response and recovery. Decide who receives incidents, prioritize by impact and coordinate communication without exposing sensitive data. Inventory dependencies and retire unsupported versions with a migration plan.

## Practical exercise {#exercise}

Rehearse a fictional report of a corrupted copy. Record version, symptoms and impact without attaching secrets. Assign coordination, containment and recovery. Verify from a separate copy and create one concrete recurrence-prevention task. Report project vulnerabilities through authorized private channels.

## Risks, limits and common mistakes {#limits}

A plan that lives only in the failed service can be useless. Putting vulnerability details in a public issue may increase harm before repair. Avoid restoring service without verifying its environment is acceptable.

## Frequently asked question {#faq}

**When can an incident be closed?** When it is contained, critical functions are verified and follow-up improvements have owners. Record remaining uncertainty.

## References {#references}

- [NIST SP 800-61 Rev. 3 · Incident response](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-61r3.pdf)
- [CISA · Vulnerability Disclosure Policy](https://www.cisa.gov/sites/default/files/bod-20-01.pdf)
- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)

## Related chapters {#related}

- [Recovery drills](d07-drills.md)
- [Threat models](e03-threats.md)
- [Bilingual glossary](glossary.md)
