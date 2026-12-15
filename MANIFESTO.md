# Manifesto

[Español](docs/es/MANIFESTO.md) · [Index](README.md)

Status: foundational draft · Updated: 2026-12-10

Autarké puts custody in the user's hands. A provider's disappearance must not make documented password derivation impossible. This is a commitment to publish a reproducible protocol and independent tools, not a guarantee already delivered.

## Confirmed principles

The project is free, private and independent. There are no subscriptions, advertisements, paid tiers, telemetry, accounts with Autarké or required Internet services. Funding is restricted to voluntary Bitcoin donations; no address is configured and no wallet is included.

The source, protocol and recovery instructions are intended to remain publicly available under licenses still to be selected. English and Spanish documentation and interfaces must carry the same warnings. Technical identifiers and code remain in English.

The user controls the identity and recovery material. Autarké cannot reset a lost mnemonic, undo a stolen secret or force an external service to change its password.

## Independence with honest limits

Offline use does not mean isolation from malware. Open code does not establish an audit. Encryption does not protect an unlocked compromised endpoint. Deterministic generation does not remove the need for metadata and backups.

Operating systems, hardware, software distribution and external services remain dependencies. Whether the prohibition on external accounts also covers developer signing and distribution accounts is unresolved. We must not hide this tension behind a claim of absolute independence.

## Engineering policy

Implement the smallest correct solution for the current milestone. Reuse established cryptographic libraries; do not invent primitives. Explain each additional component through a current requirement or material risk. Preserve compatibility through explicit protocol versions, without silently reproducing known vulnerabilities. Publish limitations before making security claims.

## What comes later

Local device networking, migration, extensions and other platforms follow independently verified derivation and recovery. A Bitcoin wallet and post-quantum migration are outside the initial scope.
