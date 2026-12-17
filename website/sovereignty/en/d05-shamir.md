# Shamir Secret Sharing

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Advanced

A threshold scheme reconstructs data with a minimum number of shares. In 2 of 3, any valid pair suffices and a single share alone reveals no data under the correct model.

## Learning objectives {#objectives}

Explain 2 of 3, enumerate valid pairs and distinguish reconstruction from decryption in M5.

## How it works {#concepts}

Shamir represents a secret as a polynomial's constant term over a finite field. For 2 of 3 it uses a line with a random slope: two points determine the line, one leaves many possibilities. Manual cutting discloses literal fragments; multisignature combines approvals from separate keys without reconstructing one key. Basic Shamir does not authenticate shares. Format, identifiers, field, version, good randomness and validation must be compatible. **Autarké M5** shares **the encrypted container**, not the phrase or root key. The corresponding phrase is still needed to decrypt the reconstructed container.

## Practical exercise {#exercise}

Use cards A, B and C labeled only with a fictional backup identifier. Enumerate pairs AB, AC and BC. In a practice tool verify that each pair restores the same fictional container, one share is insufficient and reading content after reconstruction still needs unlocking. Use no real secrets.

## Risks, limits and common mistakes {#limits}

Two stolen shares can meet the threshold. Two lost shares can prevent access. A faulty implementation or mixing generations may fail. Avoid mixing formats or replacing a full drill with counting cards.

## Frequently asked question {#faq}

**Is a share a decryption key?** That depends on what the scheme shares. In M5 a share belongs to the encrypted container, and its phrase is still needed after reconstruction.

## References {#references}

- [Adi Shamir · How to share a secret](https://cdn.nakamotoinstitute.org/docs/how-to-share-a-secret.pdf)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)

## Related chapters {#related}

- [Geographic distribution](d04-geography.md)
- [Custody models](b04-custody.md)
- [Recovery drills](d07-drills.md)
- [Bilingual glossary](glossary.md)
