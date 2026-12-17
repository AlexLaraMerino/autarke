# Recovery drills

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

A drill turns a backup promise into recovery evidence. Use a separate environment with fictional files and credentials.

## Learning objectives {#objectives}

Rehearse isolated recovery, check expected files and document timing and observed failures.

## How it works {#concepts}

**Prepare.** Create two fictional files and store a manifest of their hashes. Inventory copy, reader, version and fictional access materials. **Simulate loss.** Set aside the original environment and declare one medium unavailable. **Restore.** Use another machine or VM without write access to the original. Follow a documented recovery route. **Validate.** Compare hashes, counts, relevant permissions and readability. **Close.** Record timing, issues, the weakest dependency and the next rehearsal date.

## Practical exercise {#exercise}

Repeat with an older backup and then another compatible reader. Record date, scenario, objective, time, result and correction. Update instructions and rehearse again after changes.

## Risks, limits and common mistakes {#limits}

Opening one file does not establish full recovery. A drill can overwrite real data if it shares access with the original. Never use real passwords, seeds or files in an educational exercise.

## Frequently asked question {#faq}

**How do I know the drill passed?** The expected files open and match, the scenario boundaries were respected and you can explain what version was restored and how long it took.

## References {#references}

- [NIST SP 800-34 Rev. 1 · Contingency planning](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication800-34r1.pdf)
- [CISA · StopRansomware guide](https://www.cisa.gov/stopransomware/ransomware-guide)

## Related chapters {#related}

- [Encrypted backups](d03-backups.md)
- [Building a personal strategy](a06-strategy.md)
- [Bilingual glossary](glossary.md)
