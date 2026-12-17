# Frequently asked questions

<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
<!-- SPDX-FileCopyrightText: 2026 Alex Lara -->

Version 1.0.0 · 2026-12-15 · W3

## Where are my passwords kept? {#storage}

Conventional values live in the encrypted local vault. Deterministic values are computed on demand from operational material and saved parameters.

## Does Autarké receive my phrase? {#phrase}

There is no project server receiving it. Local tools process it for derivation or recovery; do not share it over the network or with assistants.

## Do I need Bitcoin or internet? {#bitcoin}

Prepared derivation and recovery work offline without Bitcoin. Obtaining sources and preparing dependencies may require connectivity. Keep wallet and Autarké phrases separate.

## What if I lose or want to change the 24 words? {#lost}

A different phrase is a different identity. Use R05 if operational access remains and R06 if it does not. Migrate into a separate installation and verify accounts and backups.

## Can I reconstruct all passwords from the words? {#all}

Only deterministic credentials with exact parameters. Conventional passwords and metadata do not regenerate. R07–R10 explain which material to recover.

## Why do username and domain matter? {#inputs}

Exact bytes and canonical domain are inputs. Subdomain, port, spaces and www choice can change derivation. Retrieve retained metadata if username is lost instead of guessing at live services.

## Does Autarké change passwords automatically? {#external}

You perform the change at the service. Verify first and then confirm the local revision.

## What if someone steals a backup? {#theft}

The envelope is encrypted, but size and dates may be visible. Assess phrase and key exposure. I07 and I08 distinguish whole files from shares.

## Why do I need two shares and a phrase? {#threshold}

Two compatible shares reconstruct ciphertext. The phrase authenticates and enables decryption; a single share does not reconstruct.

## Can I open an older backup? {#old}

Yes if format and identity are compatible and authenticate. Its date and contents may predate important changes. An internal M4 vault needs M4/M5 reading or migration rather than the M5 envelope reader.

## What if Autarké disappears? {#continuity}

Keep specifications, tools, dependencies, vectors and authentic copies; use the portability drills and R15–R17.

## Is it quantum resistant or independently audited? {#assurance}

No post-quantum resistance is claimed, and experimental tests do not constitute an independent audit.

## Why is it free and what licenses apply? {#license}

Official releases are intended to be free and funded by voluntary Bitcoin donations. MIT covers original engine, recovery tools and website code; GPL-3.0-only covers official apps; CC BY-SA 4.0 covers documentation. Commercial uses are permitted subject to the licenses. Branding and third-party material have their own terms.

## Can I compile it? {#build}

Yes, keep the sources and follow MACOS_BUILD.md for a signed development installation with an authorized profile. An ad hoc preview does not validate Keychain.

## Multiple devices, Linux, Windows, mobile or browser extension? {#platforms}

M5 can restore to a fresh compatible installation with new device certification. M6 sync and approved additional native, browser-extension or mobile clients are unavailable. Independent references are not those products.

## Does Virgil recover passwords and can I use a local model? {#virgil}

Virgil explains rather than running recovery. You can use a compatible local model or read without AI. Share version, platform, case ID and fictional symptoms; keep phrases, passwords, shares and actual backups out.

## Where to read more {#navigation}

[User guide](USER_GUIDE.md) · [Recovery](RECOVERY_GUIDE.md) · [Status](FEATURE_STATUS.md) · [Virgil](VIRGIL_PROMPT.md).
