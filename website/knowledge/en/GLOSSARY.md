# Operational glossary

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Frase de recuperación · Recovery phrase {#phrase}

24 English BIP39 words encoding entropy and checksum.

## Dominio canónico · Canonical domain {#domain}

domain-v1 result used for derivation, which may differ from displayed URL.

## Revisión · Revision {#revision}

Positive u32 derivation parameter that changes the derived password.

## Perfil · Profile {#profile}

v1 identifier for alphabet, length and composition.

## Bóveda · Vault {#vault}

Encrypted local record store including conventional values and parameters.

## Contenedor · Envelope {#envelope}

Encrypted, signed M5 portable file recoverable with the matching phrase.

## Parte · Share {#share}

One evaluation in a 2-of-3 split of ciphertext, identified by set and index.

## Manifiesto soberano · Sovereign manifest {#manifest}

M5 public keys and signature linking identity authority, backup and history.

## Ledger · Ledger {#ledger}

Authenticated chain of encrypted events, without old passwords.

## Intención pendiente · Pending intent {#intent}

Local encrypted record of expected names and digests during export.

## Llavero · Keychain {#keychain}

macOS custody of operational material with user-presence authorization.

## Compactación · Compaction {#compaction}

Phrase-authorized cut removing a prefix of retained events.

## Suma SHA-256 · SHA-256 digest {#digest}

Compares bytes to a reference without establishing provenance by itself.

## Retroceso · Rollback {#rollback}

Substitution with older state that may verify without a freshness expectation.
