# Why Bitcoin is relevant

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Introductory

Bitcoin illustrates how a network can verify authorizations without checking a custodian's account. This chapter covers technology and responsibilities and offers no investment advice.

## Learning objectives {#objectives}

Identify who authorizes, who validates and what someone can verify without relying on a custodian.

## How it works {#concepts}

The network follows rules for validating transactions spending previous outputs. Spending conditions may require signatures and other checks. A key may satisfy a condition, while legal ownership and signer identity are different questions. Software, networks, devices and compatible rules still matter.

## Practical exercise {#exercise}

Draw a fictional output locked by a condition and two spending proposals. Mark who creates a proof, who verifies it and what a recipient must check. Compare this with an internal balance that a provider can freeze.

## Risks, limits and common mistakes {#limits}

Direct access shifts protection and recovery duties to whoever controls the keys. A valid signature does not establish that the person understood the operation. Avoid equating independence from a custodian with independence from the ecosystem.

## Frequently asked question {#faq}

**Does Autarké use this network?** Password derivation needs no Bitcoin network. The relationship is in custody and verifiability principles.

## References {#references}

- [Satoshi Nakamoto · Bitcoin white paper](https://bitcoin.org/bitcoin.pdf)
- [Bitcoin Developer Guide · Transactions](https://developer.bitcoin.org/devguide/transactions.html)

## Related chapters {#related}

- [Public and private keys](b02-keys.md)
- [What Autarké learns from Bitcoin](b07-autarke.md)
- [Bilingual glossary](glossary.md)
