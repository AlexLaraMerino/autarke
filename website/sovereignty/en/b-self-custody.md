# Bitcoin and self-custody

W2 · v1.0 · 2026-12-15

## Objective {#objective}

Understand what a key controls and what you must retain to recover a wallet.

## Core concepts {#concepts}

A private key authorizes signatures. In delegated custody the custodian controls the keys and access depends on its service. Technical signing ability does not settle legal ownership.

## Plain-language explanation {#explanation}

A BIP39-compatible mnemonic represents entropy with a checksum and derives a seed with an optional passphrase. Other standards exist. An application password and a BIP39 passphrase serve different purposes.

## Technical application {#technical}

Keep recovery context including format, network, key scheme and any parameters your wallet requires. A different passphrase derives a different seed. Autarké takes inspiration from Bitcoin’s principle of independent recovery. Use entirely independent seeds for each system and never enter a Bitcoin seed into Autarké or vice versa.

## Fictional example {#example}

Nora rehearses recovery with a test wallet holding nothing of value and follows her tool’s documentation to verify that the expected addresses return.

## Risks {#risks}

Copying the phrase to an external service can give others signing ability. Losing the passphrase, parameters or required keys can prevent recovery.

## Common mistakes {#mistakes}

Using public examples as secrets, confusing a device PIN with a backup or assuming all wallets interpret a phrase the same way.

## Frequently asked questions {#faq}

**Are the words enough?** It depends on the standard and wallet. You may need additional context, especially when several keys are involved.

## References {#references}

- [BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki)
