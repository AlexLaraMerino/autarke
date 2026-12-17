# Public and private keys

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

A private key can produce certain signatures. A public key lets others verify them without receiving the secret.

## Learning objectives {#objectives}

Distinguish signing key, verification key and message. Describe consequences of loss and compromise.

## How it works {#concepts}

A signature binds a key to data under an algorithm and its encoding rules. Changing the recipient or another signed field invalidates the corresponding verification. Proving key control does not require disclosure: sign a fresh challenge with context and verify the response. Who is entitled to sign also depends on the protocol and policy.

## Practical exercise {#exercise}

On paper, compare a fictional signed test receipt with one whose recipient changed. Mark the fields to inspect before signing and the key identifier a verifier would use.

## Risks, limits and common mistakes {#limits}

Losing the private key without an alternative can remove the ability to authorize. Compromise lets another person sign. A public key copy cannot replace a private backup. Avoid signing messages whose purpose you do not understand.

## Frequently asked question {#faq}

**Does a signature encrypt the message?** The message is generally still readable. The signature verifies integrity and the relationship to the key; confidentiality needs a different mechanism.

## References {#references}

- [Bitcoin Developer Guide · Transactions](https://developer.bitcoin.org/devguide/transactions.html)
- [Satoshi Nakamoto · Bitcoin white paper](https://bitcoin.org/bitcoin.pdf)

## Related chapters {#related}

- [Recovery phrases](b03-seeds.md)
- [Modern cryptography](e05-cryptography.md)
- [Bilingual glossary](glossary.md)
