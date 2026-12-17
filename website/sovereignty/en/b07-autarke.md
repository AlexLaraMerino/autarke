# What Autarké learns from Bitcoin

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

The main lesson is being able to check and recover using another tool. A publicly described protocol and multiple implementations make comparisons possible when the application changes.

## Learning objectives {#objectives}

Distinguish guarantees of a verifiable protocol from those of the product implementing it.

## How it works {#concepts}

Bitcoin validates transactions and spending conditions in a network. Autarké began with an experimental manager deriving credentials from a seed and metadata under its own protocol. Experimental recovery work includes documented formats and independent tests. Neither system should be assumed to share the other's key structure, signatures, consensus or secrets.

## Practical exercise {#exercise}

In a product-neutral exercise, choose an expected result for a fictional format. Ask two people to implement it independently and compare against a public vector. Remove the original tool and identify which documentation you still need.

## Risks, limits and common mistakes {#limits}

A vector checks one case and cannot rule out bugs. Losing critical metadata can make the algorithm alone insufficient. Avoid inferring that a shared word convention makes phrases interchangeable.

## Frequently asked question {#faq}

**Do I need Autarké to practice?** No. Separation between protocol, tool and recovery applies to any exportable workflow, using fictional data.

## References {#references}

- [Satoshi Nakamoto · Bitcoin white paper](https://bitcoin.org/bitcoin.pdf)
- [Bitcoin BIPs · BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)

## Related chapters {#related}

- [Why Bitcoin is relevant](b01-bitcoin.md)
- [Open formats and reproducibility](a05-formats.md)
- [Shamir Secret Sharing](d05-shamir.md)
- [Bilingual glossary](glossary.md)
