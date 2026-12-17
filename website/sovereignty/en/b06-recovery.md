# Recovery and independence

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Test a complete recovery and record the parameters it needs. Two applications can accept the same words and produce different results.

## Learning objectives {#objectives}

List recovery parameters and select a public result you can verify.

## How it works {#concepts}

Alongside the phrase, passphrase, derivation, network, output type, account and signature policy may matter. Descriptors describe spending and derivation rules, although they can contain sensitive information. Record the standard and compatible versions. A useful spare device should let you verify results without unexpected dependencies.

## Practical exercise {#exercise}

In a test environment, restore fictional materials using a different compatible implementation. Compare two expected public addresses and account context. Record mismatches without writing real words. For fictional multisig, include the required sets and rehearse a missing key.

## Risks, limits and common mistakes {#limits}

An apparently empty restored wallet can mean the wrong network, account or passphrase. Avoid solving it by entering real words in random tools. Avoid testing on your only copy.

## Frequently asked question {#faq}

**Can I preserve only the words?** A specific application sometimes implies all parameters. For independence, document how to interpret the words and verify it with another implementation.

## References {#references}

- [Bitcoin BIPs · BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
- [Bitcoin BIPs · BIP32](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki)
- [Bitcoin BIPs · BIP380 output script descriptors](https://github.com/bitcoin/bips/blob/master/bip-0380.mediawiki)

## Related chapters {#related}

- [Recovery phrases](b03-seeds.md)
- [Recovery drills](d07-drills.md)
- [Bilingual glossary](glossary.md)
