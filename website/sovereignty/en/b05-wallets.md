# Wallets and dedicated devices

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Separate the program displaying information, the device signing and the tool observing. Key location and clarity of verification matter more than the product label.

## Learning objectives {#objectives}

Draw flows among wallet, observer and signer and decide what to check before authorizing.

## How it works {#concepts}

A software wallet can store keys and sign on one connected machine. A dedicated device can retain a key in a separate environment. A watch-only wallet uses public data to monitor or prepare operations without signing. Exporting broad public data can reveal relationships between addresses. A trusted display helps if it shows recipient, amount, network and details relevant to your policy.

## Practical exercise {#exercise}

On a fictional diagram, separate connected computer, signer and destination. Mark what crosses each boundary. Before approving, compare the destination using an independent channel and compare the signer's display with your intent.

## Risks, limits and common mistakes {#limits}

Firmware, shipping, device authenticity, interface and backups remain failure points. Disconnected devices still receive data from elsewhere. Avoid devices shipped with pre-generated phrases and avoid approving transactions you cannot inspect.

## Frequently asked question {#faq}

**Is a watch-only wallet harmless?** It cannot sign if it contains only public information, but that information can be privacy-sensitive.

## References {#references}

- [Bitcoin Developer Guide · Wallets](https://developer.bitcoin.org/devguide/wallets.html)
- [Bitcoin BIPs · BIP380 output script descriptors](https://github.com/bitcoin/bips/blob/master/bip-0380.mediawiki)
- [NIST SP 800-193 · Platform firmware resiliency](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-193.pdf)

## Related chapters {#related}

- [Custody models](b04-custody.md)
- [Offline operation](c06-offline.md)
- [Bilingual glossary](glossary.md)
