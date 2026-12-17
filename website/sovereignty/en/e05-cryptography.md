# Modern cryptography

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Advanced

Choose primitives for the property they provide. A digest, signature and encrypted message solve different problems even though each is represented in bytes.

## Learning objectives {#objectives}

Match primitives to properties and identify the role of each key, hash, signature and encryption step.

## How it works {#concepts}

Entropy describes uncertainty, not printed length. A hash summarizes bytes without a secret; use it as a fingerprint for comparison, not a signature. HMAC uses a shared key to authenticate a message. HKDF extracts and expands key material with context to separate uses; it cannot make a weak password a strong source. Symmetric encryption uses shared keys, and authenticated encryption also checks changes and associated data. Asymmetric cryptography uses key pairs. Signatures permit public verification; agreement or encapsulation establishes shared key material and may require authenticating the parties.

## Practical exercise {#exercise}

Draw a fictional shipment with an envelope, destination label and seal. Associate confidentiality with the envelope and authentication with checking the seal, then identify the analogy's limit: anyone can print a visual seal, whereas a cryptographic verifier uses a particular key and data. For Autarké consult its specification for parameters and usage choices.

## Risks, limits and common mistakes {#limits}

Nonce repetition under one key can break some modes; a fast password hash alone permits many guesses. Avoid assembling algorithm names into a protocol without specifying keys, context, authentication, failure and recovery.

## Frequently asked question {#faq}

**Can I use a hash to store passwords?** Password verification uses purpose-built schemes with suitable salts and cost. A fast hash without that design makes many guesses cheap to check.

## References {#references}

- [NIST FIPS 180-4 · Secure Hash Standard](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.180-4.pdf)
- [RFC 2104 · HMAC](https://www.rfc-editor.org/rfc/rfc2104.html)
- [RFC 5869 · HKDF](https://www.rfc-editor.org/rfc/rfc5869.html)
- [RFC 5116 · Authenticated encryption](https://www.rfc-editor.org/rfc/rfc5116.html)
- [RFC 9180 · HPKE](https://www.rfc-editor.org/rfc/rfc9180.html)

## Related chapters {#related}

- [Public and private keys](b02-keys.md)
- [Post-quantum cryptography](e06-quantum.md)
- [Bilingual glossary](glossary.md)
