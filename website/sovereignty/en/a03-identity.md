# Digital identity

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

**Reviewed** 2026-12-15 · **Version** 1.1 · CC BY-SA 4.0 · **Level** Introductory

Distinguish claimed identity, proof at sign-in and actions a session permits. A display name does not reliably identify who controls an account.

## Learning objectives {#objectives}

Distinguish identity, authentication and authorization. Trace accounts sharing a recovery mechanism.

## How it works {#concepts}

A password proves knowledge. A cryptographic authenticator proves control of a key by responding to a challenge. A second factor adds a different category, such as possession. WebAuthn binds the response to the expected service. Decentralized identifiers may distribute registration and custody while relying on resolvers, wallets or recovery processes. Federated sign-in concentrates recovery at the identity provider.

## Practical exercise {#exercise}

With a test account, enroll a primary and backup authenticator. Simulate losing your phone, check recovery methods and record who can revoke sessions. Keep recovery codes separately.

## Risks, limits and common mistakes {#limits}

Recovery email can unlock many accounts. Two passwords are one type of factor. A robust key offers less protection if support allows resets that are easy to impersonate.

## Frequently asked question {#faq}

**Does a one-time code stop all phishing?** It reduces some reuse. A relay can forward the code to a legitimate site; an origin-bound method addresses that risk differently.

## References {#references}

- [NIST SP 800-63B-4 · Authentication and authenticator management](https://pages.nist.gov/800-63-4/sp800-63b.html)
- [W3C · Web Authentication Level 2](https://www.w3.org/TR/webauthn-2/)

## Related chapters {#related}

- [Building a personal strategy](a06-strategy.md)
- [Threat models](e03-threats.md)
- [Bilingual glossary](glossary.md)
