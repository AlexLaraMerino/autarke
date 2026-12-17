# Open formats and reproducibility

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Preserving data requires knowing how to interpret its bytes and keeping what is needed to do so. A public specification makes it easier to write another reader and compare behavior.

## Learning objectives {#objectives}

Separate a file's syntax from its meaning and design a check between two readers.

## How it works {#concepts}

Distinguish format, version, profile and options. CSV needs conventions for delimiters, encoding, dates and quoting. Proprietary formats may have readers, but risk rises if documentation or export depends on one provider. A reproducible build lets independent parties reconstruct identical artifacts from documented inputs and environment. Calculations likewise depend on versions, parameters and test vectors.

## Practical exercise {#exercise}

Export a fictional inventory containing accents, dates and commas. Open it in two readers, compare records and save a column schema alongside it. Retain the original and validate the converted copy before discarding any format.

## Risks, limits and common mistakes {#limits}

A valid file can lose meaning during migration. Reproducing a binary establishes a match with build inputs, not that the source is secure. Avoid treating the file extension as proof of compatibility.

## Frequently asked question {#faq}

**Should I always keep the original?** When conversion loses information or has an uncertain future, retaining it alongside an open version makes migration easier to correct.

## References {#references}

- [Library of Congress · Sustainability of digital formats](https://www.loc.gov/preservation/digital/formats/)
- [Reproducible Builds · Definition](https://reproducible-builds.org/docs/definition/)

## Related chapters {#related}

- [Ownership in the digital world](a02-ownership.md)
- [Verifying software](c05-verification.md)
- [Bilingual glossary](glossary.md)
