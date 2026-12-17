# Recovery phrases

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Intermediate

Distinguish random entropy, mnemonic phrase, binary seed and private key. People informally call all of them a seed, although they occur at different steps.

## Learning objectives {#objectives}

Put entropy, checksum, mnemonic and binary seed in order, and explain why words must not be hand-picked.

## How it works {#concepts}

BIP39 appends checksum bits to entropy, splits the result into eleven-bit groups and indexes a 2,048-word list. For example, 256 bits and an eight-bit checksum produce 24 words. PBKDF2-HMAC-SHA-512 processes the phrase and an optional passphrase into a 512-bit seed. A wallet can use it in a derivation such as BIP32. The checksum catches some transcription errors and contributes no extra secrecy.

## Practical exercise {#exercise}

Use blank cards to represent randomness, checksum, words, derivation and keys. Mark where a passphrase is used and which parameters you would preserve. Use placeholders only, without generating a real phrase.

## Risks, limits and common mistakes {#limits}

Hand-picked words create predictable patterns. Checking real phrases on websites can expose them. A forgotten passphrase can produce a different, apparently empty wallet. Keep different phrases for Bitcoin and Autarké to limit cross-system damage.

## Frequently asked question {#faq}

**Does a valid phrase prove it is the right one?** The checksum proves limited consistency. Verify known public accounts or addresses in a controlled recovery.

## References {#references}

- [Bitcoin BIPs · BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
- [Bitcoin BIPs · BIP32](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki)

## Related chapters {#related}

- [Recovery and independence](b06-recovery.md)
- [What preserving a secret means](d01-secret.md)
- [Bilingual glossary](glossary.md)
